import CryptoKit
import Foundation
import TideCore

/// FP 書込経路のオーケストレーション（M5 Phase 5-2・「拡張 = 第 3 のデバイス」方式）。
/// **S3 とマニフェスト（+ 自世代ログ）だけを書く** — アプリの DB / syncRoot / tmp には一切
/// 触れない（[pull/restore 直列化] [mtime 不変条件] に影響しないための境界。docs/08）。
/// マニフェスト書込はアプリと同一チョークポイント（`ManifestUpdater`）を通り、並行更新は
/// If-Match RMW + `decideUpload`/ベースガードが裁く（2 台目 Mac と同型）。
struct ExtensionWriter: Sendable {
    let s3: TideS3Client
    let cache: ManifestGenerationCache
    let updater: ManifestUpdater
    let deviceId: String
    /// アップロードの上限と帯域を読む（Issue #178）。**書込のたびに呼ぶ** — 拡張のプロセスは
    /// 何日も生き続けるので、構築時の値で固定すると設定画面の変更が効かない。
    let uploadSettings: @Sendable () -> UploadWriteSettings
    /// アップロード帯域制御（PR #58 レビュー #7）。プロセス内の書込で 1 つを共有し、
    /// レートは書込のたびに `uploadSettings` から反映する。<=0 は無制限。
    let uploadLimiter: RateLimiter

    enum ModifyOutcome {
        /// 書込成功（または別書き手が同一内容を確定済み）。entry は正規パスの確定 identity。
        case written(ManifestFileEntry)
        /// createItem（base nil）の冪等リプレイ: ツリー現行 entry と同一内容だったため
        /// **S3 もマニフェストも書かず**既存 identity を返した（fileproviderd の再取り込みの問い直し・
        /// 見限られた書込の送り直し〈#151〉・クラッシュ後の再送が該当。2026-08-25 ユーザ確定）。呼び出し側はアップロード系の
        /// イベントを記録しないこと（実際には何も書いていない）。
        case unchanged(ManifestFileEntry)
        /// 並行更新と競合: ローカル編集は copyPath へ退避済み・リモートが正規パスで勝つ
        /// （FSEvents 側 `resolveUploadConflict` と対称）。
        case conflict(remote: ManifestFileEntry, copyPath: String, copyEntry: ManifestFileEntry)
    }

    enum PackageWriteOutcome {
        /// 書込成功。ノードは書いた直後の中身から作ったもの（ツリーの次の世代と同じ版）。
        case written(ManifestTree.Node)
        /// マニフェストが同じ中身を既に持っていた = 何も書いていない（イベントを記録しないこと）。
        case unchanged(ManifestTree.Node)
        /// 競合: ローカルの中身は `copyPath` のパッケージとして上げ済み・正規パスはリモートが勝つ。
        case conflict(copyPath: String, copyNode: ManifestTree.Node)
        /// 丸ごと除外する（シンボリックリンク・通常のファイルでない中身・同期できない名前・上限超え）。
        case excluded(PackageScanner.Exclusion)
        /// 上げる中身が無い（空・全部機密網に当たった）= マニフェストに表せない。
        case empty
        /// 同じパスにフォルダがある。
        case kindCollision
    }

    /// 書類の形式の切り替え（#140・`replacePackageWithFile` / `replaceFileWithPackage`）の結果。
    enum FormatChangeOutcome {
        /// 新しい形式で書き、旧い形式の entry を消した（または既に新しい形式だった）。ノードは新しい形式。
        case changed(ManifestTree.Node)
        /// ベースの後でリモートが変わっていた = ローカルの内容は `copyPath` に上げ済み・正規パスは
        /// リモートのまま（`remote` = 今のツリーのノード。無ければ nil）。新しい形式を書いた後に、
        /// 旧い形式を消す段でリモートの更新に気づいたときも、新しい形式を正規パスから外してこれで返す
        /// （PR #152 レビュー指摘 4: 再試行に任せると収まらず、他の端末の版が陰に隠れたままになる）。
        case conflict(remote: ManifestTree.Node?, copyPath: String)
        /// パッケージにしようとしたが書けない（除外・空・フォルダ衝突）。`PackageWriteOutcome` を運ぶ。
        case packageNotWritable(PackageWriteOutcome)
    }

    enum DeleteOutcome {
        case removed
        /// マニフェスト除去は確定・marker も発行済みだが index 反映が未完（Issue #91 の部分完了）。
        /// 呼び出し側はエラーで返し、fileproviderd の再試行（`.alreadyGone` 収束時の突合修復）に
        /// stale index の治癒を委ねる。孤児オブジェクトは生まれない（marker 発行済み）。
        case removedIndexStale(detail: String)
        case alreadyGone
        /// リモートがベースより進んでいた = 削除拒否（呼び出し側が最新 item を添えて返す）。
        case rejected(ManifestFileEntry)
    }

    enum DirectoryDeleteOutcome {
        /// 配下の追跡ファイルをすべて除去した（`count` = マニフェストから除去した件数）。
        case removed(count: Int)
        /// 除去確定分（`count` 件）の marker は発行済みだが index 反映が未完で中断（Issue #91）。
        /// 呼び出し側はエラーで返し、再試行に残分の削除と stale index の治癒を委ねる。
        case removedIndexStale(count: Int, detail: String)
        /// `path` の権威 entry がベースより進んでいた = 中断（「拒否で即中断」・M5 Phase 5-3）。
        /// 呼び出し側は `DirectoryNotEmpty` を返し、システムに dir と残存分を復元させる。
        case rejected(path: String, remote: ManifestFileEntry)
    }

    enum MoveOutcome {
        /// move 成功。`newEntry` は新 path の確定 identity（dir move では未使用）。
        case moved(newEntry: ManifestFileEntry?)
        /// 改名と同時に内容も変わった move で、旧 path が他の端末で変わっていた（ベースと合わない・
        /// ベースが無い）= 新しい path へこの Mac の内容を書き、旧 path は消さずに残した（他の端末の版が
        /// 旧 path に残る・PR #152 レビュー指摘 7）。`newEntry` は新 path の確定 identity。
        case movedKeepingSource(newEntry: ManifestFileEntry)
        /// 移動先に別内容の entry が実在 = 衝突（呼び出し側 = `FilenameCollision` で
        /// システムに名前バウンスさせる）。
        case destinationOccupied(path: String)
        /// 移動元がベースから進んでいた = 中断・新旧両存のまま（自動 rollback しない）。
        /// 呼び出し側は一時エラーを返す — リモート変化がシステムへ届いて baseVersion が
        /// 追いつけば、再試行の move は「進んだ後の内容」を対象に自己回復する
        /// （copy は毎試行ツリー現行 entry から引き直すため stale 内容を運ばない）。
        case sourceChanged(path: String, remote: ManifestFileEntry)
    }

    /// move 経路のエラー（fileproviderd はどのエラーも一時扱いで再試行する。
    /// completion へ渡す前に呼び出し側が SDK 規約ドメインへ包むこと）。
    enum MoveError: Error {
        /// 宣言版（s3VersionId）のコピー元が消えていて（旧版失効等）、最新版にも切り替えられなかった。
        /// 最新版へ切り替えるのは ETag とサイズが entry と一致するときだけ（#130・
        /// `FileProviderWritePolicy.copySourceFallbackVersion`）— コピーは内容検証ができず、
        /// 宣言 sha と実体が乖離した entry を作るとマニフェスト真実が壊れるため（`S3Client.copyObject` の規約）。
        case sourceVersionMissing(path: String)
        /// コピー元が CopyObject の単発上限（5 GiB）を超える。設定のアップロード上限（`SyncError.fileTooLarge`）とは
        /// 別のエラーにする — 設定を変えても直らないので「上限を調整して」の通知に回さない（#148・PR #160 レビュー指摘 1）。
        case copyTooLarge(path: String, size: Int64)
    }

    /// ファイル内容の書込（modifyItem の .contents、および createItem = `baseSha: nil`・M5 Phase 5-3）。
    /// - Parameters:
    ///   - contentsURL: 新しい内容。nil = 内容なしの createItem（空ファイルとして PUT する）。
    ///   - baseSha: システムが最後に見た itemVersion 由来の sha（3-way ベース）。新規作成は nil —
    ///     `decideUpload(base: nil)` が「リモート不在 = 作成 / 同一 sha = 冪等 / 別内容 = 競合」を裁く。
    ///   - contentModified: システム提供の contentModificationDate（無ければ now）。
    ///   - permissions: 保存する権限の旗（#162）。nil = 指定なし（`changedFields` に旗が無い内容の変更）=
    ///     ツリーの今の entry の旗を引き継ぐ（無ければ旗なし）。
    func modifyFileContents(
        path: String, contentsURL: URL?, baseSha: String?, contentModified: Date?,
        permissions: ManifestFilePermissions? = nil
    ) async throws -> ModifyOutcome {
        try PathValidator.validateRelativePath(path)
        // createItem（base nil）の同一 sha ファストパス（#93・2026-08-25 ユーザ確定）:
        // ツリー現行 entry が同一パスに同一内容を既に宣言しているなら、アップロードも RMW も
        // せず既存 identity を返す。該当ケースは再取り込みの問い直し（createItem
        // (mayAlreadyExist)。#93 の版スタンプ治癒は #151 でやめた）・見限られた書込の送り直しとクラッシュ後リプレイ — 従来は同一バイトを
        // PUT してから `.alreadyUpToDate` で識別しており、orphan version と紛らわしい
        // 「Created」イベントを量産していた。
        // - 判定はキャッシュ済みツリー（stale の可能性）だが安全側: 一致 = 「宣言済み内容の
        //   再提示」なので、返す identity はその時点の正規 identity。読み違えても新規データは
        //   失われない（リモートが進んでいれば通常のリモート更新として次の enumerateChanges が
        //   届く）。不一致・ハッシュ失敗・entry 不在は従来どおり upload → RMW（競合検出は
        //   権威シャード側で従来どおり働く）。
        // - modifyItem（base あり）はこの分岐を通らない — 「同一バイト書き戻し」の実証済み
        //   治癒ランブック（modifyItem 往復）の挙動を変えない。
        // - ハッシュは `sha256NoFollow`（O_NOFOLLOW・ストリーミング・定数メモリ）。通常の
        //   新規作成（ツリーに entry 無し）はガードで即抜ける = 追加読取なし。
        // - snapshot ロードも非致命（`try?`）: 失敗はファストパスを諦めて従来の upload → RMW へ
        //   フォールスルー。機会的最適化なので、従来 snapshot ロードなしで到達できた base nil
        //   書込（modifyItem .contents / move noop）に新しい失敗面を作らない（RMW は権威シャード
        //   1 枚しか読まないため、無関係シャードの持続故障を致命化しない。PR #113 レビュー #1）。
        // 権限の旗（#162）が違う再作成はファストパスに乗せない（PR #164 再レビュー A）: 旗を保存しないまま
        // マニフェストの旗の item を返すと、システムがそれをディスクに書いてローカルの chmod を戻す。
        // 旗の指定が無い（nil）ときは旗を見ない（引き継ぐ側なので食い違わない）。
        if baseSha == nil, let contentsURL,
           case .file(_, let current)? = (try? await cache.current())?.tree.node(at: path),
           permissions == nil || permissions == current.permissions,
           let localSha = try? HashCalculator.sha256NoFollow(of: contentsURL),
           localSha == current.sha256 {
            return .unchanged(current)
        }
        // 権限の旗（#162）: 指定が無ければツリーの今の entry から引き継ぐ（キャッシュが古くても、
        // 読み違えるのは旗だけ = 次の chmod で直る）。取得の失敗は旗なしに倒す（書込を止めない）。
        let resolvedPermissions: ManifestFilePermissions
        if let permissions {
            resolvedPermissions = permissions
        } else if case .file(_, let current)? = (try? await cache.current())?.tree.node(at: path) {
            resolvedPermissions = current.permissions
        } else {
            resolvedPermissions = .none
        }
        let entry = try await uploadObject(
            path: path, contentsURL: contentsURL, contentModified: contentModified,
            permissions: resolvedPermissions
        )
        do {
            let outcome = try await updater.updateFileEntry(for: path, base: baseSha, newEntry: entry)
            // .wrote / .alreadyUpToDate いずれも S3 は確定済み。キャッシュを無効化して次の列挙が
            // S3 から読み直す（局所世代構築は撤去。PR #58 レビュー #2/#3）。
            // 同一内容の保存し直し（sha が権威 entry と同じ）は、版 ID を今回の PUT へ向け直して
            // .wrote になる（#130・`ManifestUpdater.mustRepointVersion`）。.alreadyUpToDate は
            // 自分の前回書込の再試行など、権威 entry が今回の版を既に指しているときだけ。
            // .alreadyUpToDate でも invalidate する（sha 同一なので itemVersion は不変 = 実質 no-op に
            // 収束・無害。PR #58 再レビュー参考 1 への意図的据え置き）。
            await cache.invalidateAfterLocalWrite()
            switch outcome {
            case .wrote:
                return .written(entry)
            case .alreadyUpToDate(let remote):
                return .written(remote)
            }
        } catch let SyncError.uploadConflict(_, remoteEntry) {
            // 競合解決（FSEvents 側と対称・回復可能順序）: ローカル編集内容を conflict copy の
            // 別 path として上げ直し（tmp はコールバック中は生存）、正規パスはリモート版が勝つ。
            // 自分が直前に PUT した正規キーの版は orphan version として版履歴に残る（無害・
            // docs/04 のアップロード競合と同じ扱い）。
            let copyPath = ConflictNamer.localCopyRelativePath(for: path)
            try PathValidator.validateRelativePath(copyPath)
            let copyEntry = try await uploadObject(
                path: copyPath, contentsURL: contentsURL, contentModified: contentModified,
                permissions: resolvedPermissions
            )
            let copyOutcome = try await updater.updateFileEntry(
                for: copyPath, base: nil, newEntry: copyEntry
            )
            guard case .wrote = copyOutcome else {
                // conflict copy 名は秒精度タイムスタンプ付きで衝突は実質ない。万一衝突したら
                // 退避を諦めて競合を伝播（リトライは fileproviderd が担う。ローカル編集内容は
                // 正規キーの orphan version として S3 に残っており消失はしない）。
                throw SyncError.uploadConflict(path: path, remoteEntry: remoteEntry)
            }
            await cache.invalidateAfterLocalWrite()
            return .conflict(remote: remoteEntry, copyPath: copyPath, copyEntry: copyEntry)
        }
    }

    /// 権限の旗だけの書込（chmod の modifyItem・#162）。内容は PUT せず、マニフェストの entry の旗だけを
    /// 書き換える（`ManifestUpdater.updateFilePermissions`・ガードは RMW 内の sha 一致）。
    func updatePermissions(
        path: String, baseSha: String?, permissions: ManifestFilePermissions
    ) async throws -> PermissionsUpdateOutcome {
        try PathValidator.validateRelativePath(path)
        let outcome = try await updater.updateFilePermissions(
            for: path, base: baseSha, permissions: permissions)
        if case .wrote = outcome {
            await cache.invalidateAfterLocalWrite()
        }
        return outcome
    }

    /// パッケージの書込（createItem = `baseDigest: nil` / modifyItem の .contents・#140）。
    /// 中身はファイルごとに S3 とマニフェストへ置く（今の `.xcodeproj` と同じ形）。
    ///
    /// 1. 中身を走査する（`PackageScanner`: シンボリックリンク等・上限超えは丸ごと除外・機密網は黙って飛ばす）。
    /// 2. 中身の sha256 から版（digest）を出し、ツリーの今のノードと 3-way で判定する
    ///    （`FileProviderWritePolicy.packageWriteDecision`）。
    /// 3. 変わった中身だけ上げ（限定並列 4・SSE は `uploadObject` が付ける）、`writeFileEntries` で
    ///    「全部書き足してから消す」。中身ごとのベースはツリーの今の sha（ツリーの版がベースと一致した
    ///    とき、または新規作成でリモートが同じ内容の書きかけのときだけここへ来る）。RMW の中で中身が 1 件でもリモートで進んでいたら、ローカルの中身を
    ///    競合コピーの名前のパッケージとして上げ直す（正規パスはリモートが勝つ = ファイルと同じ）。
    ///    シャードをまたぐので、そのときまでに書いたシャードの分は正規パスに残る（データは失われない）。
    /// - Parameter replacingFileSha: 書類の形式の切り替え（単一ファイル → パッケージ）で置き換える旧い
    ///   ファイルの sha（`FileProviderWritePolicy.packageWriteDecision` 参照）。それ以外は nil。
    func writePackage(
        path: String, contentsURL: URL, baseDigest: String?, replacingFileSha: String? = nil
    ) async throws -> PackageWriteOutcome {
        try PathValidator.validateRelativePath(path)
        let members: [PackageScanner.Member]
        switch try PackageScanner.scan(root: contentsURL, packagePath: path) {
        case .excluded(let reason):
            return .excluded(reason)
        case .members(let scanned):
            members = scanned
        }
        guard !members.isEmpty else { return .empty }
        var localShas: [String: String] = [:]
        for member in members {
            localShas[member.relativePath] = try HashCalculator.sha256NoFollow(of: member.url)
        }
        let tree = try await cache.current().tree
        let remote = tree.node(at: path)
        switch FileProviderWritePolicy.packageWriteDecision(
            localShas: localShas, base: baseDigest, remote: remote, replacingFileSha: replacingFileSha)
        {
        case .unchanged:
            return .unchanged(remote!)
        case .kindCollision:
            return .kindCollision
        case .conflict:
            return try await writePackageConflictCopy(path: path, members: members)
        case .write(let remoteMembers):
            let changed = members.filter { remoteMembers[$0.relativePath]?.sha256 != localShas[$0.relativePath] }
            let uploaded = try await uploadMembers(changed, packagePath: path)
            let upserts = changed.map { member in
                ManifestFileUpsert(
                    path: path + "/" + member.relativePath,
                    base: remoteMembers[member.relativePath]?.sha256,
                    newEntry: uploaded[member.relativePath]!)
            }
            var removing: [String: String] = [:]
            for (relative, entry) in remoteMembers where localShas[relative] == nil {
                removing[path + "/" + relative] = entry.sha256
            }
            switch try await updater.writeFileEntries(upserting: upserts, removing: removing) {
            case .written(let removedPaths):
                await emitDeleteMarkers(paths: removedPaths)
                await cache.invalidateAfterLocalWrite()
                var written: [String: ManifestFileEntry] = [:]
                for member in members {
                    written[member.relativePath] = uploaded[member.relativePath] ?? remoteMembers[member.relativePath]
                }
                return .written(ManifestTree.packageNode(path: path, members: written))
            case .conflict(let conflictPath, _):
                AppLogger.fileProvider.notice("writePackage: member changed remotely: \(conflictPath, privacy: .private)")
                await cache.invalidateAfterLocalWrite()
                return try await writePackageConflictCopy(path: path, members: members)
            case .removalRejected(let rejectedPath, _, let removedPaths):
                AppLogger.fileProvider.notice("writePackage: member to remove changed remotely: \(rejectedPath, privacy: .private)")
                await emitDeleteMarkers(paths: removedPaths)
                await cache.invalidateAfterLocalWrite()
                return try await writePackageConflictCopy(path: path, members: members)
            case .removedIndexStale(let removedPaths, let detail):
                // 除去確定分の marker を発行して孤児を作らず、エラーで再試行に委ねる（Issue #91 と同じ）。
                await emitDeleteMarkers(paths: removedPaths)
                await cache.invalidateAfterLocalWrite()
                throw SyncError.indexUpdateFailedAfterCommit(detail)
            }
        }
    }

    /// ローカルの中身を競合コピーの名前のパッケージとして上げる（`writePackage` の競合）。
    private func writePackageConflictCopy(
        path: String, members: [PackageScanner.Member]
    ) async throws -> PackageWriteOutcome {
        let copyPath = ConflictNamer.localCopyRelativePath(for: path)
        try PathValidator.validateRelativePath(copyPath)
        let uploaded = try await uploadMembers(members, packagePath: copyPath)
        let upserts = members.map {
            ManifestFileUpsert(
                path: copyPath + "/" + $0.relativePath, base: nil, newEntry: uploaded[$0.relativePath]!)
        }
        let outcome = try await updater.writeFileEntries(upserting: upserts, removing: [:])
        await cache.invalidateAfterLocalWrite()
        guard case .written = outcome else {
            // 競合コピーの名前は秒精度のタイムスタンプ付きで衝突は実質ない。万一衝突したら競合を伝播
            // （再試行は fileproviderd が担う。上げた中身は版履歴に残る）。
            throw CocoaError(.fileWriteFileExists, userInfo: [NSFilePathErrorKey: copyPath])
        }
        return .conflict(copyPath: copyPath, copyNode: ManifestTree.packageNode(path: copyPath, members: uploaded))
    }

    /// パッケージ → 単一ファイルの形式の切り替え（#140・`k:` の item に単一ファイルの中身が届いた）。
    /// 同じパスにファイルを書いてから、パッケージの中身をツリーの sha をベースに消す（書いてから消す =
    /// 途中で止まっても旧いパッケージが残る側。それまではツリーでパッケージが勝つ）。
    func replacePackageWithFile(
        path: String, contentsURL: URL, baseDigest: String?, contentModified: Date?
    ) async throws -> FormatChangeOutcome {
        try PathValidator.validateRelativePath(path)
        let remote = try await cache.current().tree.node(at: path)
        switch FileProviderWritePolicy.fileReplacingPackageDecision(baseDigest: baseDigest, remote: remote) {
        case .kindCollision:
            return .packageNotWritable(.kindCollision)
        case .conflict:
            let copyPath = ConflictNamer.localCopyRelativePath(for: path)
            try PathValidator.validateRelativePath(copyPath)
            let copyEntry = try await uploadObject(
                path: copyPath, contentsURL: contentsURL, contentModified: contentModified)
            guard case .wrote = try await updater.updateFileEntry(for: copyPath, base: nil, newEntry: copyEntry) else {
                throw CocoaError(.fileWriteFileExists, userInfo: [NSFilePathErrorKey: copyPath])
            }
            await cache.invalidateAfterLocalWrite()
            // 前の試行がファイルを書いたところで止まっていれば、同じ内容のファイルの entry がパッケージの
            // 陰に残っている（ツリーには見えない）。同じ sha のときだけ消す（違えば他の端末のもの = 触らない）。
            switch try await deleteFile(path: path, baseSha: copyEntry.sha256) {
            case .removed, .alreadyGone, .rejected:
                break
            case .removedIndexStale(let detail):
                // marker は発行済み。エラーで返して再試行に stale index の治癒を委ねる（Issue #91・
                // PR #152 再レビュー）
                throw SyncError.indexUpdateFailedAfterCommit(detail)
            }
            return .conflict(remote: remote, copyPath: copyPath)
        case .writeNew, .replaceFile:
            switch try await modifyFileContents(
                path: path, contentsURL: contentsURL, baseSha: nil, contentModified: contentModified)
            {
            case .written(let entry), .unchanged(let entry):
                return .changed(.file(path: path, entry: entry))
            case .conflict(let remoteEntry, let copyPath, _):
                return .conflict(remote: .file(path: path, entry: remoteEntry), copyPath: copyPath)
            }
        case .replacePackage(let members):
            let entry: ManifestFileEntry
            switch try await modifyFileContents(
                path: path, contentsURL: contentsURL, baseSha: nil, contentModified: contentModified)
            {
            case .written(let written), .unchanged(let written):
                entry = written
            case .conflict(_, let copyPath, _):
                // パッケージの陰に別の内容のファイルの entry があった（他の端末も形式を変えた）。
                // ローカルの内容は競合コピーに上がっている。正規パスは今のツリー（パッケージ）のまま。
                return .conflict(remote: remote, copyPath: copyPath)
            }
            var expected: [String: String] = [:]
            for (relative, member) in members {
                expected[path + "/" + relative] = member.sha256
            }
            switch try await deleteDirectory(expecting: expected) {
            case .removed:
                return .changed(.file(path: path, entry: entry))
            case .removedIndexStale(_, let detail):
                throw SyncError.indexUpdateFailedAfterCommit(detail)
            case .rejected(let rejectedPath, _):
                // ファイルを書いた後に、他の端末がパッケージを更新していた = リモートが正規パスで勝つ
                // （PR #152 レビュー指摘 4）。書いたファイルを競合コピーの名前へ上げ直してから、正規パスの
                // ファイルの entry を消す（パッケージが見えるように戻す）。
                AppLogger.fileProvider.notice("replacePackageWithFile: member changed remotely: \(rejectedPath, privacy: .private)")
                let copyPath = ConflictNamer.localCopyRelativePath(for: path)
                try PathValidator.validateRelativePath(copyPath)
                let copyEntry = try await uploadObject(
                    path: copyPath, contentsURL: contentsURL, contentModified: contentModified)
                guard case .wrote = try await updater.updateFileEntry(for: copyPath, base: nil, newEntry: copyEntry) else {
                    throw CocoaError(.fileWriteFileExists, userInfo: [NSFilePathErrorKey: copyPath])
                }
                switch try await deleteFile(path: path, baseSha: entry.sha256) {
                case .removed, .alreadyGone, .rejected:
                    // rejected = 正規パスのファイルも他の端末が書き換えた = その版はそのまま
                    break
                case .removedIndexStale(let detail):
                    throw SyncError.indexUpdateFailedAfterCommit(detail)
                }
                await cache.invalidateAfterLocalWrite()
                return .conflict(remote: try await cache.current().tree.node(at: path), copyPath: copyPath)
            }
        }
    }

    /// 単一ファイル → パッケージの形式の切り替え（#140・`f:` の item にパッケージの中身が届いた）。
    /// 同じパスにパッケージの中身を書いてから（ツリーではパッケージが勝つ）、旧いファイルの entry を
    /// sha をベースに消す。
    func replaceFileWithPackage(
        path: String, contentsURL: URL, baseSha: String?
    ) async throws -> FormatChangeOutcome {
        try PathValidator.validateRelativePath(path)
        let remote = try await cache.current().tree.node(at: path)
        let oldSha: String?
        switch FileProviderWritePolicy.packageReplacingFileDecision(baseSha: baseSha, remote: remote) {
        case .kindCollision:
            return .packageNotWritable(.kindCollision)
        case .conflict:
            switch try PackageScanner.scan(root: contentsURL, packagePath: path) {
            case .excluded(let reason):
                return .packageNotWritable(.excluded(reason))
            case .members(let members):
                guard !members.isEmpty else { return .packageNotWritable(.empty) }
                let copied = try await writePackageConflictCopy(path: path, members: members)
                guard case .conflict(let copyPath, _) = copied else { return .packageNotWritable(copied) }
                return .conflict(remote: remote, copyPath: copyPath)
            }
        case .writeNew, .replacePackage:
            oldSha = nil
        case .replaceFile(let sha):
            oldSha = sha
        }
        let outcome = try await writePackage(
            path: path, contentsURL: contentsURL, baseDigest: nil, replacingFileSha: oldSha)
        let node: ManifestTree.Node
        switch outcome {
        case .written(let written), .unchanged(let written):
            node = written
        case .conflict(let copyPath, _):
            return .conflict(remote: try await cache.current().tree.node(at: path), copyPath: copyPath)
        case .excluded, .empty, .kindCollision:
            return .packageNotWritable(outcome)
        }
        guard let oldSha else { return .changed(node) }
        switch try await deleteFile(path: path, baseSha: oldSha) {
        case .removed, .alreadyGone:
            return .changed(node)
        case .removedIndexStale(let detail):
            throw SyncError.indexUpdateFailedAfterCommit(detail)
        case .rejected(let remoteFile):
            // パッケージを書いた後に、他の端末が旧いファイルを更新していた = リモートが正規パスで勝つ
            // （PR #152 レビュー指摘 4）。書いた中身を競合コピーの名前のパッケージへ上げ直してから、正規
            // パスの中身を消す（陰に隠れていた他の端末のファイルが見えるように戻す）。
            AppLogger.fileProvider.notice("replaceFileWithPackage: old file changed remotely: \(path, privacy: .private)")
            guard case .package(_, let written, _, _) = node else { return .changed(node) }
            guard case .members(let members) = try PackageScanner.scan(root: contentsURL, packagePath: path),
                  !members.isEmpty
            else {
                // 書いた直後に中身が除外の条件に当たった・空になった = 上げ直せない。新旧両方を残して再試行させる。
                throw SyncError.uploadConflict(path: path, remoteEntry: remoteFile)
            }
            let copied = try await writePackageConflictCopy(path: path, members: members)
            guard case .conflict(let copyPath, _) = copied else { return .packageNotWritable(copied) }
            var expected: [String: String] = [:]
            for (relative, entry) in written { expected[path + "/" + relative] = entry.sha256 }
            switch try await deleteDirectory(expecting: expected) {
            case .removed, .rejected:
                // rejected = 書いたパッケージの中身も他の端末が書き換えた = その版はそのまま
                break
            case .removedIndexStale(_, let detail):
                throw SyncError.indexUpdateFailedAfterCommit(detail)
            }
            return .conflict(remote: try await cache.current().tree.node(at: path), copyPath: copyPath)
        }
    }

    /// 転送（PUT・copyObject・取得）を同時に走らせる数。
    static let transferConcurrency = 4

    /// `items` を限られた数（`limit`）だけ並行に `transform` へ通し、結果を入力の順で返す
    /// （パッケージの中身の上げ下ろし・フォルダの移動のコピー・delete marker の発行が共有する）。
    /// 1 件でも throw したら新しい項目には着手せず、残りの子タスクを取り消して最初のエラーを投げる。
    static func mapConcurrently<Item: Sendable, Output: Sendable>(
        _ items: [Item], limit: Int = transferConcurrency,
        _ transform: @escaping @Sendable (Item) async throws -> Output
    ) async throws -> [Output] {
        try await withThrowingTaskGroup(of: (Int, Output).self) { group in
            var outputs = [Output?](repeating: nil, count: items.count)
            var next = 0
            func start() {
                let index = next
                next += 1
                let item = items[index]
                group.addTask { (index, try await transform(item)) }
            }
            while next < items.count, next < limit { start() }
            while let (index, output) = try await group.next() {
                outputs[index] = output
                if next < items.count { start() }
            }
            return outputs.map { $0! }
        }
    }

    /// パッケージの中身を限定並列で上げる。返値は中身の相対パス → 上げた entry。
    /// 中身はスキャン時にも sha を取っているが、上げるときは `uploadObject` が同じ FD から読み直して
    /// sha を出す（送った内容と entry の sha を一致させる = TOCTOU の不変条件・CLAUDE.md §3）。
    private func uploadMembers(
        _ members: [PackageScanner.Member], packagePath: String
    ) async throws -> [String: ManifestFileEntry] {
        let uploaded = try await Self.mapConcurrently(members) { member in
            let entry = try await self.uploadObject(
                path: packagePath + "/" + member.relativePath,
                contentsURL: member.url, contentModified: member.modified)
            return (member.relativePath, entry)
        }
        return Dictionary(uniqueKeysWithValues: uploaded)
    }

    /// ディレクトリ再帰削除（deleteItem の dir 版・M5 Phase 5-3）。
    /// - マニフェスト除去は `ManifestUpdater.removeFileEntries` のシャード単位バッチ RMW
    ///   （往復はファイル数ではなくシャード数で有界 ≤256 = deleteItem の「数秒以内」契約に収める）。
    /// - ベースガードは RMW 内・「拒否で即中断」（部分シャードを作らない）。拒否時も先行シャードの
    ///   除去分は確定済み（ベース一致 = 未変更ファイルのみなので安全）なので marker は発行する。
    /// - 順序 = マニフェスト除去 → deleteObject（marker）は単発 `deleteFile` と同じ
    ///   （権威判定点が RMW 内・marker 失敗は削除成功扱い）。
    /// - Parameter expectedByPath: 配下の相対パス → 期待 sha256（呼び出し側がキャッシュ済み
    ///   ツリーから取る。ツリー由来 = リモート由来なので S3 キー組み立て前に全件検証する）。
    func deleteDirectory(expecting expectedByPath: [String: String]) async throws -> DirectoryDeleteOutcome {
        for path in expectedByPath.keys {
            try PathValidator.validateRelativePath(path)
        }
        let outcome = try await updater.removeFileEntries(expecting: expectedByPath)
        let removedPaths: [String]
        let result: DirectoryDeleteOutcome
        switch outcome {
        case .removed(let paths):
            removedPaths = paths
            result = .removed(count: paths.count)
        case .removedIndexStale(let paths, let detail):
            // 除去確定分は marker を発行する（下の共通ブロック）= 孤児を作らない（Issue #91）。
            removedPaths = paths
            result = .removedIndexStale(count: paths.count, detail: detail)
        case .rejected(let path, let remote, let partial):
            removedPaths = partial
            result = .rejected(path: path, remote: remote)
        }
        if !removedPaths.isEmpty {
            // marker 発行（限定並列・失敗はログのみ = 単発 deleteFile と同じ規約）
            await emitDeleteMarkers(paths: removedPaths)
            // マニフェストを実際に書いた（= 世代が進むべき）ときだけ無効化 + 自己 signal
            await cache.invalidateAfterLocalWrite()
        }
        return result
    }

    private static func emitDeleteMarker(s3: TideS3Client, path: String) async {
        do {
            try await s3.deleteObject(key: "files/\(path)")
        } catch {
            AppLogger.fileProvider.error("deleteObject after manifest removal failed (invisible live object remains): \(String(describing: error), privacy: .private)")
        }
    }

    /// ファイル 1 件の move（rename/reparent・M5 Phase 5-4）。sha 不変の path 移動。
    /// 順序 = ① copyObject（**ツリー現行 entry の versionId に固定**・本体転送なし）→
    /// ② `ManifestUpdater.moveFileEntries`（add → remove の二相・ベースガードは RMW 内）→
    /// ③ 旧キーへ delete marker。中間クラッシュはどの点でも「新旧両存（重複）」側に倒れる。
    ///
    /// remove のベースは **itemVersion ではなくツリー現行 entry の sha**（dir move と同じ方式）:
    /// ① rebind（一度 move した item）の次操作は baseVersion が sha 形で来ない（実機確定 =
    /// baseUnknown で move が恒久失敗するリトライループになる）② move は「同一内容の add」と
    /// 対の remove なので、ツリーベースでもデータ損失は構造的に起きない（copy はツリー現行版・
    /// remove は同じ entry へのガード付き・失敗 = 両存側。リモートが並行編集していれば RMW の
    /// 再評価が `.sourceChanged` で弾く）。
    /// - Parameters:
    ///   - entry: ツリー現行の旧 entry（copy 元 versionId / 新 entry の sha/size/mtime /
    ///     remove ガードの出所）。
    ///   - contentsURL: 非 nil なら「内容変更 + 改名」の複合 modifyItem — copy ではなく
    ///     新内容を新 path へアップロードする（filename と contents は同時同期が SDK の推奨）。
    ///   - baseSha: システムが最後に見た旧 path の sha（複合のときだけ使う）。
    ///
    /// 複合（rename + contents）で、旧 path が他の端末で変わっていた（`baseSha` がツリーの sha と合わない・
    /// `baseSha` が無い）ときは、新しい path へこの Mac の内容を新規作成として書き、旧 path は消さない
    /// （`.movedKeepingSource`・PR #152 レビュー指摘 7: ツリーの sha で消すと、この Mac が見ていない他の端末の
    /// 編集が競合コピーにもならずに消える）。旧 path を消す段で他の端末の更新に気づいたときも同じ。
    func moveFile(
        from: String, to: String,
        entry: ManifestFileEntry, contentsURL: URL?, baseSha: String?, contentModified: Date?
    ) async throws -> MoveOutcome {
        try PathValidator.validateRelativePath(from)
        try PathValidator.validateRelativePath(to)

        let newEntry: ManifestFileEntry
        if let contentsURL {
            // 複合（rename + contents）: 新内容を新 path へ直接アップロード（権限の旗は元の entry から・#162）
            newEntry = try await uploadObject(
                path: to, contentsURL: contentsURL, contentModified: contentModified,
                permissions: entry.permissions)
            guard FileProviderWritePolicy.moveMayRemoveSource(baseSha: baseSha, current: entry.sha256) else {
                AppLogger.fileProvider.notice("moveFile: source changed since base; keeping it: \(from, privacy: .private)")
                return try await writeKeepingSource(to: to, newEntry: newEntry)
            }
        } else {
            newEntry = try await copyEntry(from: from, to: to, entry: entry)
        }
        let outcome = try await commitMoves(
            [ManifestFileMove(fromPath: from, toPath: to, base: entry.sha256, newEntry: newEntry)]
        )
        if contentsURL != nil, case .sourceChanged = outcome {
            // 新しい path は書き済み（全 add → remove）。旧 path は他の端末の版のまま残す。
            AppLogger.fileProvider.notice("moveFile: source changed while moving; keeping it: \(from, privacy: .private)")
            return .movedKeepingSource(newEntry: newEntry)
        }
        return outcome
    }

    /// 複合 move で旧 path を残すときの新しい path の書込（新規作成 = ベース無し）。
    private func writeKeepingSource(to: String, newEntry: ManifestFileEntry) async throws -> MoveOutcome {
        do {
            let outcome = try await updater.updateFileEntry(for: to, base: nil, newEntry: newEntry)
            await cache.invalidateAfterLocalWrite()
            if case .alreadyUpToDate(let authoritative) = outcome {
                return .movedKeepingSource(newEntry: authoritative)
            }
            return .movedKeepingSource(newEntry: newEntry)
        } catch SyncError.uploadConflict {
            // 新しい path に別の内容がある = 移動先の衝突（システムに名前をずらさせる）
            return .destinationOccupied(path: to)
        }
    }

    /// ディレクトリの move（rename/reparent・M5 Phase 5-4）。子孫を限定並列（4）で
    /// copyObject → 全 add → 全 remove（`moveFileEntries`）→ 旧キー群へ marker。
    /// ベース = キャッシュ済みツリーの各ファイル sha（5-3 の再帰削除と同源）。
    /// path=id のため子孫 item は「旧 id 削除 + 新 id 出現」となり、materialize 済みは
    /// dataless に戻る（既知の癖・docs/09）。
    /// - Parameter descendants: (旧相対パス, 新相対パス, ツリー現行 entry) の全子孫。
    func moveDirectory(
        descendants: [(from: String, to: String, entry: ManifestFileEntry)]
    ) async throws -> MoveOutcome {
        for d in descendants {
            try PathValidator.validateRelativePath(d.from)
            try PathValidator.validateRelativePath(d.to)
        }
        // copy フェーズ（限定並列・1 件でも失敗したら throw = マニフェスト非接触のまま。
        // 出来かけのコピー先オブジェクトは未参照 orphan 版としてライフサイクル失効に委ねる）
        let copied = Dictionary(uniqueKeysWithValues: try await Self.mapConcurrently(descendants) { d in
            (d.from, try await self.copyEntry(from: d.from, to: d.to, entry: d.entry))
        })
        let moves = descendants.compactMap { d -> ManifestFileMove? in
            guard let newEntry = copied[d.from] else { return nil }
            return ManifestFileMove(
                fromPath: d.from, toPath: d.to, base: d.entry.sha256, newEntry: newEntry)
        }
        return try await commitMoves(moves)
    }

    /// copyObject 1 件（versionId 固定・sha/size/mtime 維持・identity はコピー結果）。
    private func copyEntry(
        from: String, to: String, entry: ManifestFileEntry
    ) async throws -> ManifestFileEntry {
        // CopyObject の単発上限（5 GiB）事前拒否。既定のアップロード上限（1 GiB）内なら
        // 非顕在・UploadPartCopy は実需が出るまで不採用（設計プラン確定事項）。
        // 5 GiB 超 entry の rename は恒久保留になる既知の制限（docs/09・PR #60 レビュー #3）。
        let copyLimit: Int64 = 5 * 1024 * 1024 * 1024
        guard entry.size <= copyLimit else {
            throw MoveError.copyTooLarge(path: from, size: entry.size)
        }
        // versionId 不明の entry は copy しない（PR #60 レビュー #2）: nil のまま copyObject へ
        // 渡すと「最新版コピー」= 内容検証不能で宣言 sha と実体が乖離しうる形そのもの。
        // バージョニング必須運用では実質非発生だが、規約を構造的に守る。
        guard let versionId = entry.s3VersionId else {
            throw MoveError.sourceVersionMissing(path: from)
        }
        let copied: TideS3Client.PutObjectResult
        if let pinned = try await s3.copyObject(
            fromKey: "files/\(from)", versionId: versionId, toKey: "files/\(to)")
        {
            copied = pinned
        } else {
            // 宣言版が失効していた（#130: 同一内容の再 PUT で宣言版が「最新ではない版」になり、
            // ライフサイクルで消えた）。最新版の ETag とサイズが entry と一致するときだけ、その版に
            // 固定してコピーする（HEAD と copy の間に最新版が変わっても、確かめた版を使う）。
            guard
                let head = try await s3.headObject(key: "files/\(from)"),
                let fallback = FileProviderWritePolicy.copySourceFallbackVersion(
                    entry: entry, latestEtag: head.etag,
                    latestVersionId: head.versionId, latestSize: head.size),
                let latest = try await s3.copyObject(
                    fromKey: "files/\(from)", versionId: fallback, toKey: "files/\(to)")
            else {
                AppLogger.fileProvider.error("moveFile: pinned source version missing: \(from, privacy: .private)")
                throw MoveError.sourceVersionMissing(path: from)
            }
            AppLogger.fileProvider.notice("moveFile: pinned source version missing; copied latest version with matching ETag: \(from, privacy: .private)")
            copied = latest
        }
        // 内容不変 = size / mtime / sha256 は元 entry を維持（[mtime 不変条件] と整合）— ファクトリ側の契約
        return ManifestFileEntry.copied(from: entry, copy: copied, deviceId: deviceId)
    }

    /// move の共通テール: 二相 RMW → marker → キャッシュ無効化。
    private func commitMoves(_ moves: [ManifestFileMove]) async throws -> MoveOutcome {
        let outcome = try await updater.moveFileEntries(moves)
        switch outcome {
        case .moved(let removedPaths):
            await emitDeleteMarkers(paths: removedPaths)
            await cache.invalidateAfterLocalWrite()
            return .moved(newEntry: moves.count == 1 ? moves[0].newEntry : nil)
        case .destinationOccupied(let path, _):
            // 単一 move なら未書込 = 世代不変だが、複数シャードの dir move では先行 add が
            // 確定していることがある → 一律 invalidate（余分でも 1 リロードで無害）。
            await cache.invalidateAfterLocalWrite()
            return .destinationOccupied(path: path)
        case .sourceChanged(let path, let remote, let removedPaths):
            await emitDeleteMarkers(paths: removedPaths)
            await cache.invalidateAfterLocalWrite()
            return .sourceChanged(path: path, remote: remote)
        case .movedIndexStale(let removedPaths, let detail):
            // remove フェーズの部分完了（Issue #91）: add は全完了・除去確定分の marker を発行して
            // 孤児を作らず、エラーで返して再試行（add 冪等再入 + remove 続行 + 突合修復）に委ねる。
            await emitDeleteMarkers(paths: removedPaths)
            await cache.invalidateAfterLocalWrite()
            throw SyncError.indexUpdateFailedAfterCommit(detail)
        }
    }

    private func emitDeleteMarkers(paths: [String]) async {
        guard !paths.isEmpty else { return }
        let s3 = self.s3
        // emitDeleteMarker は失敗をログに残して戻る（throw しない）= 全件に打つ
        _ = try? await Self.mapConcurrently(paths) { path in
            await Self.emitDeleteMarker(s3: s3, path: path)
        }
    }

    /// ファイル削除（deleteItem）。順序 = マニフェスト除去（ベースガードは RMW 内）→
    /// deleteObject（delete marker）。marker 発行の失敗は削除成功扱い（マニフェスト = 真実は
    /// 除去済み・他デバイスは削除に収束・不可視 live は版履歴で回復可）。
    func deleteFile(path: String, baseSha: String?) async throws -> DeleteOutcome {
        try PathValidator.validateRelativePath(path)
        let outcome = try await updater.removeFileEntry(for: path, base: baseSha)
        switch outcome {
        case .removed:
            do {
                try await s3.deleteObject(key: "files/\(path)")
            } catch {
                AppLogger.fileProvider.error("deleteObject after manifest removal failed (invisible live object remains): \(String(describing: error), privacy: .private)")
            }
            await cache.invalidateAfterLocalWrite()
            return .removed
        case .removedIndexStale(let detail):
            // entry 除去はマニフェスト真実として確定済み → marker を発行して孤児を作らない
            //（Issue #91。#83 実測の削除側 44 件 = このケースで marker 未発行だった）。
            // その上でエラー返却は維持し、fileproviderd の再試行に stale index 治癒を委ねる。
            await Self.emitDeleteMarker(s3: s3, path: path)
            await cache.invalidateAfterLocalWrite()
            return .removedIndexStale(detail: detail)
        case .alreadyGone:
            // 別デバイスが先に削除済み等でエントリが既に無い帰結。invalidate は無駄ではない —
            // キャッシュがまだそのファントムを持っていれば読み直しで消える（有益。PR #58 再レビュー
            // 参考 1: この帰結で発火を絞ると、絞った側がファントム除去の機会を失う）。
            await cache.invalidateAfterLocalWrite()
            return .alreadyGone
        case .rejectedRemoteChanged(let remote):
            // 除去していない = 世代を触らない（キャッシュはそのまま = 最新版の item を保持）。
            return .rejected(remote)
        }
    }

    /// S3 への本体アップロード 1 回分（アプリ側 `Uploader.processUpload` の S3 レグと対称・
    /// DB 簿記なし）。fileproviderd 提供の tmp は静止が契約だが `NoFollowFileReader` で開く
    /// （多層防御）。サイズ上限・SSE-S3（putObject/MPU 内で明示）・sha256 は同一規約。
    /// `contentsURL == nil` は内容なしの createItem = 空ファイルを単発 PUT（M5 Phase 5-3）。
    private func uploadObject(
        path: String, contentsURL: URL?, contentModified: Date?,
        permissions: ManifestFilePermissions = .none
    ) async throws -> ManifestFileEntry {
        guard let contentsURL else {
            let put = try await s3.putObject(key: "files/\(path)", data: Data())
            return ManifestFileEntry.uploaded(
                size: 0,
                sha256: HashCalculator.hex(SHA256.hash(data: Data())),
                mtime: contentModified ?? Date(),
                put: put,
                deviceId: deviceId,
                permissions: permissions
            )
        }
        let reader = try NoFollowFileReader(path: contentsURL.path)
        defer { reader.close() }
        let info = try reader.info()
        // 上限と帯域は書込のたびに読み直す（Issue #178）
        let settings = uploadSettings()
        guard PartPlan.isWithinUploadLimit(size: info.size, limitBytes: settings.sizeLimitBytes) else {
            throw SyncError.fileTooLarge(path: path, size: info.size)
        }
        await settings.applyBandwidth(to: uploadLimiter)
        let key = "files/\(path)"
        let put: TideS3Client.PutObjectResult
        let sha256: String
        if PartPlan.shouldUseMultipart(fileSize: info.size) {
            let plan = PartPlan.plan(forFileSize: info.size)
            let result = try await MultipartUploader(s3: s3).upload(
                key: key, reader: reader, partSize: plan.partSize, limiter: uploadLimiter
            )
            put = result.put
            sha256 = result.sha256
        } else {
            let (data, hash) = try HashCalculator.readAllAndHash(reader)
            // 単発 PUT は Data 一括なので、送出前に本体サイズぶんを取得して平均レートを律速する
            // （アプリ側 Uploader と同じ規約）。無制限（rate<=0）なら即返る。
            await uploadLimiter.acquire(data.count)
            put = try await s3.putObject(key: key, data: data)
            sha256 = hash
        }
        return ManifestFileEntry.uploaded(
            size: info.size,
            sha256: sha256,
            mtime: contentModified ?? Date(),
            put: put,
            deviceId: deviceId,
            permissions: permissions
        )
    }
}
