import TideCore
import Foundation

/// ユーザに OS 通知で知らせるべき同期イベント。
/// 通知を出すのは「ユーザの介入が要る／取りこぼし（未バックアップ）が起きうる」**確定的な**事象だけに絞る。
/// ネットワーク瞬断のように自己回復する一過性エラーは出さない（オフラインのたびに通知が溢れるのを避ける）。
enum NotificationEvent: Equatable, Sendable {
    /// 競合でローカル版を別名コピーへ退避し、リモート版を採用した（手動マージが要る）。
    case conflictCopyCreated(path: String, localCopyPath: String)
    /// アップロードサイズ上限を超過し、恒久的に未バックアップ（Settings で上限調整が要る）。
    case fileTooLarge(path: String)
    /// 規定回数リトライしても失敗し、未バックアップのまま give-up した。
    case uploadGaveUp(path: String)
    /// 読込中に変化し続けて安定せず、まだバックアップされていない（L6 A-detect の延期）。
    case fileKeepsChanging(path: String)
    /// fpOnly: FP 拡張がシステム設定でユーザ OFF にされ**全同期が停止**した（ON に戻す介入が
    /// 要る確定的事象・Issue #103）。発火は signaler のエッジ検出のみ = 連発しない。
    /// 復帰エッジで配達済み通知は撤去される（`NotificationManager.removeDelivered`）。
    case fileProviderDisabled
    /// fpOnly: 同期できない名前・symlink・同期しない名前への改名で、ファイルがこの Mac にだけ
    /// 残りバックアップされない（Issue #147）。FP 拡張が `FPEventLog` に印を付けたイベントを
    /// `FPEventNoticeWatcher` が拾って発火する。`path` は表示用のパス（改名は新しい名前）。
    case notBackedUp(path: String, reason: FPEventNotice)
    /// fpOnly: 名前で判定できないパッケージの種類を台帳に記録できず、パッケージごとこの Mac にだけ
    /// 残った（Issue #169）。中身の問題ではないので、原因（台帳の上限 / 保存の失敗）で本文を出し分ける。
    case packageKindNotRecorded(path: String, cause: FPEventNoticeCause)
    /// fpOnly: パッケージの種類を台帳に記録できなかったが、書込は受理してバックアップした（Issue #175・
    /// 競合コピー・改名や移動の先・パッケージの名前のフォルダの作成）。Finder で 2 つに見えたり、
    /// フォルダに見えたりすることがある。原因で本文の結びを出し分ける（#169 と同じ）。
    case packageKindMayLookWrong(path: String, cause: FPEventNoticeCause)
    /// `packageKindMayLookWrong` が 1 回の確認で多数出るときに、個別に出した残りの件数をまとめる 1 件
    /// （Issue #175・PR #177 レビュー指摘 2）。
    case packageKindMayLookWrongMore(count: Int)
    /// `notBackedUp` が 1 回の確認で多数出るとき（symlink を多く含むフォルダを入れた等）に、
    /// 個別に出した残りの件数をまとめる 1 件（Issue #147・PR #149 レビュー指摘 1）。
    case notBackedUpMore(count: Int)
    /// fpOnly: 同じファイルの書込（作成・更新・移動・削除）が一過性でないエラーで続けて
    /// `FPEventNoticeWatcher.failureThreshold` 回失敗した（folderSync の `uploadGaveUp` に当たる・Issue #148）。
    /// FP では fileproviderd が再試行を続けるので「諦めた」ではなく「失敗が続いている」と知らせる。
    case writeKeepsFailing(path: String)
    /// `writeKeepsFailing` が 1 回の確認で多数出るときに、個別に出した残りの件数をまとめる 1 件（Issue #148）。
    case writeKeepsFailingMore(count: Int)
}

/// OS 通知 1 件分の表示内容。`NotificationManager` が `UNMutableNotificationContent` へ詰め替える。
struct NotificationContent: Equatable, Sendable {
    /// 通知の一意 ID。**同一 (path, 種別) は同じ識別子**にして、UNUserNotificationCenter の
    /// 「同じ識別子は置換」仕様で重複通知を 1 件に畳む（同種イベントの連発でバナーを溢れさせない）。
    let identifier: String
    let title: String
    let body: String
}

/// 通知イベント → 表示内容の対応を決める純粋ロジック（副作用ゼロ・`NotificationPolicyTests` で全分岐固定）。
/// UNUserNotificationCenter から切り離してテスト可能にする（`MenuBarPresentation` / `StabilityCheck` と同じ流儀）。
enum NotificationPolicy {
    static func content(for event: NotificationEvent) -> NotificationContent {
        switch event {
        case let .conflictCopyCreated(path, _):
            let name = lastComponent(path)
            return NotificationContent(
                identifier: "conflict:\(path)",
                title: String(localized: "Sync conflict"),
                body: String(localized: "“\(name)” changed on another device. Your local edits were kept as a separate copy.")
            )
        case let .fileTooLarge(path):
            let name = lastComponent(path)
            return NotificationContent(
                identifier: "tooLarge:\(path)",
                title: String(localized: "File not backed up"),
                body: String(localized: "“\(name)” is too large to upload. Adjust the size limit in Settings.")
            )
        case let .uploadGaveUp(path):
            let name = lastComponent(path)
            return NotificationContent(
                identifier: "gaveUp:\(path)",
                title: String(localized: "Upload failed"),
                body: String(localized: "“\(name)” could not be uploaded after several attempts.")
            )
        case let .fileKeepsChanging(path):
            let name = lastComponent(path)
            return NotificationContent(
                identifier: "unstable:\(path)",
                title: String(localized: "File not backed up yet"),
                body: String(localized: "“\(name)” keeps changing and hasn’t been backed up yet.")
            )
        case .fileProviderDisabled:
            // identifier は固定（path なし）= 万一の再発火も UNUserNotificationCenter の
            // 「同じ識別子は置換」で 1 件に畳まれる。復帰エッジの撤去もこの識別子で行う。
            return NotificationContent(
                identifier: "fpDisabled",
                title: String(localized: "Tide is not syncing"),
                body: String(localized: "The Tide File Provider extension is turned off in System Settings. Turn it on to resume syncing.")
            )
        case let .notBackedUp(path, reason):
            // #148 の 3 種は専用の出来事で渡す（`FPEventNoticeWatcher.event`）。型の上ではここにも
            // 来うるので、同じ文面に回す。
            switch reason {
            case .conflictCopyCreated: return content(for: .conflictCopyCreated(path: path, localCopyPath: ""))
            case .fileTooLarge: return content(for: .fileTooLarge(path: path))
            case .writeFailed: return content(for: .writeKeepsFailing(path: path))
            case .packageKindNotRecorded:
                // 原因が分からないときは保存の失敗の文面に倒す（対処 = ディスクの空きの確認）
                return content(for: .packageKindNotRecorded(path: path, cause: .saveFailed))
            case .packageKindNotRecordedSynced:
                // バックアップはできている（Issue #175）= 「バックアップしません」の文面に回さない
                return content(for: .packageKindMayLookWrong(path: path, cause: .saveFailed))
            default: break
            }
            let name = lastComponent(path)
            let body: String
            switch reason {
            case .unsyncableName:
                body = String(localized: "“\(name)” has a name Tide can’t sync, so it stays only on this Mac. Rename it to back it up.")
            case .symbolicLink:
                body = String(localized: "“\(name)” is a symbolic link. Tide doesn’t sync links, so it stays only on this Mac.")
            case .renamedFileExcluded:
                body = String(localized: "“\(name)” was renamed to a name Tide doesn’t sync and is no longer backed up. It stays on this Mac.")
            case .renamedFolderExcluded:
                body = String(localized: "The folder “\(name)” was renamed to a name Tide doesn’t sync, so its files are no longer backed up. They stay on this Mac.")
            case .packageHasUnsyncableItem:
                body = String(localized: "“\(name)” contains a link or an item Tide can’t sync, so Tide doesn’t back it up. It stays only on this Mac.")
            case .packageTooManyFiles:
                body = String(localized: "“\(name)” contains more than \(PackageScanner.memberLimit) files, so Tide doesn’t back it up. It stays only on this Mac.")
            case .conflictCopyCreated, .fileTooLarge, .writeFailed, .packageKindNotRecorded,
                 .packageKindNotRecordedSynced:
                preconditionFailure("handled above")
            }
            return NotificationContent(
                identifier: "notBackedUp:\(reason.rawValue):\(path)",
                title: String(localized: "File not backed up"),
                body: body
            )
        case let .packageKindNotRecorded(path, cause):
            let name = lastComponent(path)
            let body: String
            switch cause {
            case .ledgerFull:
                body = String(localized: "“\(name)” isn’t backed up because Tide has reached the limit of package types it can record. It stays only on this Mac. See Sync Activity for details.")
            case .saveFailed:
                body = String(localized: "“\(name)” isn’t backed up because Tide couldn’t record its type on this Mac. It stays only on this Mac. Check that your disk has free space.")
            }
            // 識別子は notBackedUp と同じ形（同じパスの同じ種類は 1 件に畳む）
            return NotificationContent(
                identifier: "notBackedUp:\(FPEventNotice.packageKindNotRecorded.rawValue):\(path)",
                title: String(localized: "File not backed up"),
                body: body
            )
        case let .packageKindMayLookWrong(path, cause):
            let name = lastComponent(path)
            let body: String
            switch cause {
            case .ledgerFull:
                body = String(localized: "“\(name)” is backed up, but Tide has reached the limit of package types it can record, so it may appear twice or as a folder in Finder. See Sync Activity for details.")
            case .saveFailed:
                body = String(localized: "“\(name)” is backed up, but Tide couldn’t record its type on this Mac, so it may appear twice or as a folder in Finder. Check that your disk has free space.")
            }
            return NotificationContent(
                identifier: "kindMayLookWrong:\(path)",
                title: String(localized: "Item may look wrong in Finder"),
                body: body
            )
        case let .packageKindMayLookWrongMore(count):
            // identifier は固定 = 次のまとめが来たら置き換える（notBackedUpMore と同じ）
            return NotificationContent(
                identifier: "kindMayLookWrong:more",
                title: String(localized: "Item may look wrong in Finder"),
                body: String(localized: "\(count) more items may look wrong in Finder.")
            )
        case let .notBackedUpMore(count):
            // identifier は固定 = 次のまとめが来たら置き換える（まとめ通知が積み上がらない）
            return NotificationContent(
                identifier: "notBackedUp:more",
                title: String(localized: "File not backed up"),
                body: String(localized: "\(count) more files aren’t backed up. They stay only on this Mac.")
            )
        case let .writeKeepsFailing(path):
            let name = lastComponent(path)
            let times = FPEventNoticeWatcher.failureThreshold
            return NotificationContent(
                identifier: "keepsFailing:\(path)",
                title: String(localized: "Sync keeps failing"),
                body: String(localized: "“\(name)” failed to sync \(times) times in a row. Tide will keep trying. See Sync Activity for details.")
            )
        case let .writeKeepsFailingMore(count):
            // identifier は固定 = 次のまとめが来たら置き換える（notBackedUpMore と同じ）
            return NotificationContent(
                identifier: "keepsFailing:more",
                title: String(localized: "Sync keeps failing"),
                body: String(localized: "\(count) more files keep failing to sync.")
            )
        }
    }

    /// 通知本文に出すファイル名（末尾コンポーネント）。POSIX 相対パスなので `/` 区切りの末尾を採る。
    private static func lastComponent(_ path: String) -> String {
        (path as NSString).lastPathComponent
    }
}

/// SyncEngine から OS 通知層への依存を抽象化する（`NotificationManager` が実装）。
/// SyncEngine に UserNotifications / AppKit を持ち込まず、テストでも差し替え可能にする。
@MainActor
protocol SyncNotifying: AnyObject {
    func post(_ event: NotificationEvent) async
}
