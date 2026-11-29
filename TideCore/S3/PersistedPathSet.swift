import Foundation

/// FP 拡張の小さな相対パス集合を永続化する汎用レジストリ（M5 Phase 5-4・actor）。
/// 用途は構築側がファイル名で分ける（`ExtensionServices` 参照）:
///
/// 1. **仮想フォルダ**（createItem で仮想受理した = マニフェスト非表現の空フォルダ）の温存範囲。
///    `item(for:)` / enumerator が合成 dir を返してよいのを登録済みパスだけに限定する —
///    無条件合成だと dir move の reconcile 中の照会で、消えたはずの旧 dir が空フォルダとして
///    ローカル復活する（5-4 実機 PoC で確定・2026-07-09）。
/// 2. **除外後始末（exclusion cleanup）の予約**。`ExcludedFromSync` を返した path を登録し、
///    システムが後追いで発行する deleteItem（その baseVersion は sha 形でないことを実機観測 =
///    ローカル保留変更の版スタンプとみられる）を「ツリー現行 sha をベースにした RMW ガード付き
///    削除」として受理する根拠にする。除外の後始末以外の deleteItem は従来どおり
///    itemVersion 由来ベースで裁く（「根拠なしに消さない」の維持）。
///
/// - 置き場: App Group Caches（世代ログと同格・bucket キー・factoryReset / `make reset` の
///   掃除範囲）。書き手は FP 拡張プロセスのみ（アクター直列化・atomic 書出・保存失敗は
///   ベストエフォート = ログのみ）。
/// - 読込時にも `validateRelativePath` を再適用する（ディスク上のファイルはプロセス外で
///   改ざん/破損しうる = 世代ログと同じ規約・security/low.md L16）。壊れ / bucket 不一致 /
///   不正パス混入は**全体破棄** = 空集合。失うのは空フォルダの温存保証だけで、同期の正しさ
///   には影響しない（デーモンに掃除され得るのは未実体化の空フォルダのみ）。
/// - **ドメイン epoch 不一致も全体破棄**（Issue #104）: レジストリの内容は「いまのレプリカ」に
///   紐づく保証であり、ドメイン作り直し（レプリカ破棄）を跨いで生き残ると害にしかならない
///   （報告済みバッジの永久不点灯・消えた dir の空フォルダ合成・無意味な削除受理予約）。
///   アプリがドメイン除去のたびに group defaults の epoch（`ConfigStore.fileProviderDomainEpoch`）
///   を進め、本レジストリは**構築時に capture した epoch** で payload をスタンプする。
///   capture 意味論が load-bearing: アプリの bump 後に旧拡張プロセスが遅延 persist しても
///   旧 epoch でスタンプされるため、次回読込で自動破棄される（別プロセス間の削除レースを
///   ファイル削除なしで構造的に解消する）。
/// 3. **実体化バッジの報告済み集合**（Issue #65）。Finder へ最後に報告した「実体化済みファイル
///    パス」の集合。live（fileproviderd の実体化セット）との差分が enumerateChanges の didUpdate に
///    合流してバッジの点灯/消灯を届ける。失っても再報告でバッジが付き直るだけ（cosmetic）。
///
/// 4. **パッケージの種類の台帳**（Issue #163・`PackageKindLedger` が 2 本持つ）。システムの持つ種類が
///    名前の判定と違うパス。失っても名前で畳むだけで、S3 の中身は変わらない。
///
/// - 上限 `maxEntries`（init 注入・既定 1000）: 超過 add は無視（notice ログ）。溢れた分は
///   温存保証/バッジを失うだけ（安全側）。
/// - 保存の失敗はログのみで、`add` した分は集合に残る（プロセス生存中は効く）。再起動を跨ぐ
///   保証が要る用途（フォルダ単位除外の予約）は `addDurably` で保存の成否を確かめる（#120 F1）。
public actor PersistedPathSet {
    public static let maxEntries = 1_000
    // v2: epoch フィールド追加（Issue #104）。v1 payload は schemaVersion 不一致で一度だけ
    // 全体破棄される = 既存環境の stale レジストリ（#104 の固着）がアプリ更新だけで自己治癒する。
    private static let currentSchemaVersion = 2

    struct Payload: Codable {
        var schemaVersion: Int
        var bucket: String
        var epoch: String?
        var paths: [String]
    }

    private let bucket: String
    private let fileURL: URL?
    /// 構築時に capture したドメイン epoch（Issue #104）。persist はこの値でスタンプする —
    /// 現行値の再読込にしないこと（bump 後の遅延 persist が新 epoch を名乗って stale 内容を
    /// 復活させる = レース解消の要）。
    private let epoch: String?
    private let maxEntries: Int
    private var paths: Set<String> = []
    private var loaded = false

    /// - Parameter fileURL: nil = 永続化なし（構築失敗時の縮退。プロセス生存中のみ有効）。
    /// - Parameter epoch: ドメイン世代 epoch（`ConfigStore.fileProviderDomainEpoch` を構築時に
    ///   読んで渡す。Issue #104）。payload の値と不一致なら読込時に全体破棄。nil 同士は一致扱い
    ///   （クリーンインストール = 一度もドメイン除去していない環境）。
    /// - Parameter maxEntries: エントリ数の安全弁（既定 = `Self.maxEntries`。実体化バッジ用は
    ///   実体化ファイル数が既定 1000 を普通に超えるため引き上げる・2026-07-14 ユーザ確定）。
    public init(
        bucket: String, fileURL: URL?, epoch: String?,
        maxEntries: Int = PersistedPathSet.maxEntries
    ) {
        self.bucket = bucket
        self.fileURL = fileURL
        self.epoch = epoch
        self.maxEntries = maxEntries
    }

    /// 永続ファイルの既定 URL（App Group コンテナ内 `Library/Caches/Tide/`・用途別ファイル名）。
    public static func defaultURL(filename: String) throws -> URL {
        let dir = try TideAppGroup.cachesDirectoryURL()
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent(filename)
    }

    public func contains(_ path: String) -> Bool {
        loadIfNeeded()
        return paths.contains(path)
    }

    public func add(_ path: String) {
        loadIfNeeded()
        guard !paths.contains(path) else { return }
        guard paths.count < maxEntries else {
            AppLogger.fileProvider.notice("persisted path set full; new entry dropped (preservation/cleanup guarantee lost for it)")
            return
        }
        paths.insert(path)
        persist()
    }

    /// `path` のエントリだけを外す（配下・祖先には触れない）。
    public func remove(_ path: String) {
        loadIfNeeded()
        if paths.remove(path) != nil {
            persist()
        }
    }

    /// `path` を加え、ディスクにも保存できたときだけ true を返す（#120 F1・フォルダ単位除外の
    /// 予約用）。拡張の再起動を跨いで効く保証が要る用途のための `add`:
    /// - 上限超過・保存先の無い縮退時（fileURL nil）は加えずに false
    /// - 保存に失敗したら**加えた分をメモリからも取り消して** false（呼び出し側は除外せず受理
    ///   するので、メモリにだけ残ると受理したフォルダに予約が残留する = F2 と同じ害になる）
    /// - 既に入っている path は true（取り消さない = 先行する除外の後始末がまだ届いていない
    ///   予約を消さない）。このレジストリへの追加を `addDurably` だけで行う限り、メモリにある
    ///   path は読込由来か保存に成功した追加のどちらかで、ディスクにも載っている（後の保存が
    ///   失敗しても `.atomic` 書出なのでディスクには前の集合が残る・PR #127 レビュー N1）。
    public func addDurably(_ path: String) -> Bool {
        tryAddDurably(path) == .added
    }

    /// `addDurably` の結果（Issue #169）。失敗の理由を呼び出し側が利用者へ伝え分けるために使う。
    public enum DurableAddResult: Sendable, Equatable {
        /// 加えてディスクまで保存した（既に入っていた場合も含む）
        case added
        /// 上限に達していて加えなかった
        case full
        /// ディスクに保存できなかった（保存先の無い縮退時を含む）。加えた分は取り消し済み
        case notSaved
    }

    /// `addDurably` と同じ振る舞いで、失敗の理由まで返す（Issue #169）。
    public func tryAddDurably(_ path: String) -> DurableAddResult {
        loadIfNeeded()
        guard fileURL != nil else { return .notSaved }
        guard !paths.contains(path) else { return .added }
        guard paths.count < maxEntries else {
            AppLogger.fileProvider.notice("persisted path set full; new entry dropped (preservation/cleanup guarantee lost for it)")
            return .full
        }
        paths.insert(path)
        guard persist() else {
            paths.remove(path)
            return .notSaved
        }
        return .added
    }

    /// 現在の集合のスナップショット（実体化バッジ・Issue #65: フラグ判定の一括参照用）。
    public func snapshot() -> Set<String> {
        loadIfNeeded()
        return paths
    }

    /// 集合を丸ごと差し替える（実体化バッジ・Issue #65:「報告済み集合」の前進）。
    /// 上限超過分は**パス昇順の prefix で決定的に**切り詰める — `MaterializedBadge.cappedReport`
    /// と同一規則。報告した集合と永続化した集合が食い違うと、溢れた分が毎回 didUpdate に
    /// 再送されるチャーンになるため、規則の一致が本質。
    public func replace(with newPaths: Set<String>) {
        loadIfNeeded()
        var capped = newPaths
        if capped.count > maxEntries {
            AppLogger.fileProvider.notice("persisted path set replace over cap; keeping first \(self.maxEntries) sorted entries")
            capped = Set(capped.sorted().prefix(maxEntries))
        }
        guard capped != paths else { return }
        paths = capped
        persist()
    }

    /// path 自身と配下のエントリをまとめて外す（dir 削除 / 除外化）。
    public func removeSubtree(at path: String) {
        loadIfNeeded()
        let prefix = path + "/"
        let next = paths.filter { $0 != path && !$0.hasPrefix(prefix) }
        if next.count != paths.count {
            paths = next
            persist()
        }
    }

    /// subtree ごと rename（仮想フォルダ自身の rename と、実体 dir move に巻き込まれた
    /// 仮想サブフォルダの追従の両方をこれで賄う）。
    public func renameSubtree(from: String, to: String) {
        loadIfNeeded()
        let prefix = from + "/"
        var changed = false
        var next: Set<String> = []
        for p in paths {
            if p == from {
                next.insert(to)
                changed = true
            } else if p.hasPrefix(prefix) {
                next.insert(to + "/" + p.dropFirst(prefix.count))
                changed = true
            } else {
                next.insert(p)
            }
        }
        if changed {
            paths = next
            persist()
        }
    }

    /// subtree の記録を新しいパスへ写す（元も残す）。移動の途中で止まっても、元の記録が失われない
    /// ようにするための `renameSubtree` の前半（パッケージの種類の台帳・Issue #163）。上限は `add` と同じ。
    ///
    /// 戻り値（Issue #175）: 写すものが無い・すべて写してディスクに保存できたときは `.added`。
    /// 上限で 1 件でも落としたら `.full`（写せた分は保存する）。保存に失敗したら `.notSaved` で、
    /// 写した分をメモリからも取り消す（`tryAddDurably` と同じ。メモリに残すと、同じ処理の後の保存
    /// 〈旧パスの記録を消す等〉が集合ごと書き直して記録がディスクに載り、「記録できなかった」の
    /// 通知と食い違う・PR #177 レビュー指摘 1）。
    @discardableResult
    public func copySubtree(from: String, to: String) -> DurableAddResult {
        loadIfNeeded()
        let prefix = from + "/"
        var next = paths
        var dropped = false
        for p in paths {
            let mapped: String
            if p == from {
                mapped = to
            } else if p.hasPrefix(prefix) {
                mapped = to + "/" + p.dropFirst(prefix.count)
            } else {
                continue
            }
            guard next.contains(mapped) || next.count < maxEntries else {
                AppLogger.fileProvider.notice("persisted path set full; new entry dropped (preservation/cleanup guarantee lost for it)")
                dropped = true
                break
            }
            next.insert(mapped)
        }
        var saved = true
        if next != paths {
            let previous = paths
            paths = next
            saved = persist()
            if !saved { paths = previous }
        }
        if dropped { return .full }
        return saved ? .added : .notSaved
    }

    /// ファイル実体化に伴う祖先の掃除: `filePath` にファイルが書かれた = 祖先 dir は
    /// マニフェストの合成 dir になった（レジストリ保護が不要になった）ので外す。
    /// 残しておくと「実体化後にリモートで削除された dir」を空フォルダとして復活させてしまう。
    public func removeAncestors(of filePath: String) {
        loadIfNeeded()
        var ancestor = ""
        var changed = false
        for component in filePath.split(separator: "/").dropLast() {
            ancestor = ancestor.isEmpty ? String(component) : "\(ancestor)/\(component)"
            if paths.remove(ancestor) != nil { changed = true }
        }
        if changed { persist() }
    }

    private func loadIfNeeded() {
        guard !loaded else { return }
        loaded = true
        guard let fileURL,
              let data = try? Data(contentsOf: fileURL),
              let payload = try? JSONDecoder().decode(Payload.self, from: data),
              payload.schemaVersion == Self.currentSchemaVersion,
              payload.bucket == bucket
        else { return }
        guard payload.epoch == epoch else {
            // ドメイン作り直し跨ぎの stale（Issue #104）。設計どおりの全体破棄だが、事後調査で
            // 「意図した破棄」と「意図せぬ epoch 伝播不良（stale capture）」を切り分けられるよう
            // notice（永続）で残す（PR #106 レビュー指摘 5）。ファイル名は固定のレジストリ名・
            // epoch はローカル生成のランダム UUID でどちらも機密性なし（.public で相関可能に）。
            AppLogger.fileProvider.notice("persisted path set discarded (\(fileURL.lastPathComponent, privacy: .public)): domain epoch mismatch (stored \(payload.epoch ?? "none", privacy: .public), current \(self.epoch ?? "none", privacy: .public))")
            return
        }
        var validated: Set<String> = []
        for path in payload.paths {
            guard (try? PathValidator.validateRelativePath(path)) != nil else {
                // 1 件でも不正なら全体破棄（世代ログと同じ姿勢。失うのは温存保証のみ）
                AppLogger.fileProvider.error("persisted path set rejected: unsafe persisted path")
                return
            }
            validated.insert(path)
        }
        paths = validated
    }

    /// 集合をディスクへ書き出す。戻り値は保存できたか（fileURL が nil の縮退時は false）。
    /// 失敗はログのみ — 呼び出し側の多くは「プロセス生存中は効く」ベストエフォートで足りる
    /// （再起動を跨ぐ保証が要るのは `addDurably` だけ）。
    @discardableResult
    private func persist() -> Bool {
        guard let fileURL else { return false }
        let payload = Payload(
            schemaVersion: Self.currentSchemaVersion, bucket: bucket, epoch: epoch,
            paths: paths.sorted())
        do {
            try JSONEncoder().encode(payload).write(to: fileURL, options: .atomic)
            return true
        } catch {
            // どのレジストリの失敗かを切り分けられるようファイル名を出す（PR #127 レビュー N3 —
            // 予約の除去が保存できないと、拡張の再起動で予約が復活する）。ファイル名は固定の
            // レジストリ名で機密性なし。
            AppLogger.fileProvider.error("persisted path set save failed (\(fileURL.lastPathComponent, privacy: .public)): \(String(describing: error), privacy: .private)")
            return false
        }
    }
}
