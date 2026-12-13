import TideCore
import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct SettingsWindow: View {
    @Environment(AppEnvironment.self) private var env
    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismissWindow) private var dismissWindow

    /// 診断エクスポートの結果メッセージ（成功/失敗の一過性表示）。
    @State private var exportMessage: String?

    /// 設定 export/import（#29）の結果メッセージ（成功/失敗の一過性表示）。
    @State private var settingsMessage: String?

    /// factoryReset がスキップされたときの案内（九次レビュー指摘 1・成功時はウィンドウが閉じるので不要）。
    @State private var resetMessage: String?

    /// 1 ファイルあたりのアップロード上限（ConfigStore は @Observable ではないので @State で持つ）。
    /// スライダで GB 単位（1〜100GB）を柔軟に設定。`noLimit` が true のときは無制限（-1 センチネル）。
    @State private var noLimit: Bool = false
    @State private var limitGB: Double = 1

    private static let oneGiB: Int64 = 1 * 1024 * 1024 * 1024
    private static let maxLimitGB: Double = 100

    /// 帯域上限（サブ E・MB/s、decimal=1,000,000 bytes/s）。No limit トグルが true のとき無制限（-1 センチネル）。
    /// ConfigStore は @Observable でないので upload-size-limit と同じく @State + onAppear/onChange の write-through。
    @State private var noUploadBwLimit: Bool = true
    @State private var uploadBwMBps: Double = 10
    @State private var noDownloadBwLimit: Bool = true
    @State private var downloadBwMBps: Double = 10

    /// 通知トグル（既定 on）。ConfigStore は @Observable でないので他の設定と同じ @State write-through。
    @State private var notificationsEnabled: Bool = true

    /// ログイン時自動起動（Issue #116）。真の状態はシステム側（`SMAppService`）なので、表示のたびに
    /// `LoginItemController.status()` から読み直す（システム設定で外された場合に追随）。
    @State private var launchAtLogin: Bool = false
    @State private var loginItemStatus: LoginItemController.Status = .notRegistered
    @State private var loginItemMessage: String?

    /// FP ドメインの状態（#82 / #103）。nil = 取得中 or 取得失敗（不明）。
    @State private var fileProviderStatus: FileProviderController.DomainStatus?
    @State private var fileProviderMessage: String?

    private static let bytesPerMBps: Int64 = 1_000_000
    private static let maxBwMBps: Double = 100

    /// 現在の選択をバイトに直す（無制限は -1）。
    private var currentLimitBytes: Int64 {
        noLimit ? -1 : Int64(limitGB.rounded()) * Self.oneGiB
    }

    private var currentUploadBwBytes: Int64 {
        noUploadBwLimit ? -1 : Int64(uploadBwMBps.rounded()) * Self.bytesPerMBps
    }
    private var currentDownloadBwBytes: Int64 {
        noDownloadBwLimit ? -1 : Int64(downloadBwMBps.rounded()) * Self.bytesPerMBps
    }
    private func persistBandwidth() {
        env.config.uploadBandwidthBytesPerSec = currentUploadBwBytes
        env.config.downloadBandwidthBytesPerSec = currentDownloadBwBytes
    }

    /// 既定（1GB）より大きい、または無制限を選んでいるとき課金注意を出す。
    private var showsCostAttention: Bool {
        noLimit || limitGB > 1
    }

    /// 選択値を ConfigStore に書く（次回キュー周回で Uploader が、次の書込で FP 拡張が読み直す＝即反映）。
    /// 上限が上がったときは、上限で拒否済みのファイルを FP に送り直させる（Issue #178）。
    private func persistLimit() {
        let oldLimit = env.config.uploadSizeLimitBytes
        let newLimit = currentLimitBytes
        env.config.uploadSizeLimitBytes = newLimit
        if PartPlan.isUploadLimitRaised(from: oldLimit, to: newLimit) {
            FileProviderController.signalUploadLimitRaised()
        }
    }

    var body: some View {
        Form {
            Section("Sync") {
                LabeledContent("Bucket", value: env.config.bucketName ?? "—")
                LabeledContent("Region", value: env.config.region ?? "—")
                LabeledContent("Device ID", value: env.config.deviceId)
                Toggle("No upload size limit", isOn: $noLimit)
                if !noLimit {
                    LabeledContent("Upload size limit") {
                        Text("\(Int(limitGB.rounded())) GB")
                    }
                    Slider(value: $limitGB, in: 1...Self.maxLimitGB, step: 1)
                }
                if showsCostAttention {
                    Text("A larger limit can increase your AWS storage and data-transfer (egress) costs.")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
            Section("Bandwidth") {
                Toggle("No upload bandwidth limit", isOn: $noUploadBwLimit)
                if !noUploadBwLimit {
                    LabeledContent("Upload limit") {
                        Text("\(Int(uploadBwMBps.rounded())) MB/s")
                    }
                    Slider(value: $uploadBwMBps, in: 1...Self.maxBwMBps, step: 1)
                }
                Toggle("No download bandwidth limit", isOn: $noDownloadBwLimit)
                if !noDownloadBwLimit {
                    LabeledContent("Download limit") {
                        Text("\(Int(downloadBwMBps.rounded())) MB/s")
                    }
                    Slider(value: $downloadBwMBps, in: 1...Self.maxBwMBps, step: 1)
                }
                Text("Limits throttle file transfers in the background. Leave off for full speed.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Section("Notifications") {
                Toggle("Notify about conflicts and backup problems", isOn: $notificationsEnabled)
                Text("Shows a notification when a sync conflict happens or a file can’t be backed up. macOS notification settings still apply.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Section("Startup") {
                Toggle("Launch at login", isOn: $launchAtLogin)
                switch loginItemStatus {
                case .requiresApproval:
                    // 登録はしたがユーザ承認待ち: アプリ内では完了できないためシステム設定へ誘導。
                    Text("Approval required — turn on Tide under Login Items in System Settings.")
                        .textSelection(.enabled)
                        .font(.caption)
                        .foregroundStyle(.orange)
                    Button("Open System Settings") { LoginItemController.openSystemSettings() }
                case .notFound:
                    // 登録記録はあるがバンドル不在（リポジトリ移動 / build/ 削除）: 現在地から再登録を促す。
                    // この状態ではトグルは既に OFF 表示なので「オンにする」だけを案内する（PR #117 指摘 2）。
                    Text("The login item points to a Tide.app that no longer exists. Turn the switch on to re-register from the current location.")
                        .textSelection(.enabled)
                        .font(.caption)
                        .foregroundStyle(.orange)
                case .enabled, .notRegistered:
                    EmptyView()
                }
                if let loginItemMessage {
                    Text(loginItemMessage)
                        .textSelection(.enabled)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Text("Starts Tide when you log in so the menu bar status, notifications, and remote change checks are available right away. macOS runs the File Provider extension on its own, so files keep syncing even while the app is closed.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Section("Excluded patterns (built-in)") {
                ForEach(Array(HardcodedIgnoreRules.exactNames).sorted(), id: \.self) { name in
                    Text(name).font(.system(.body, design: .monospaced))
                }
                ForEach(HardcodedIgnoreRules.prefixPatterns, id: \.self) { p in
                    Text("\(p)* (prefix)").font(.system(.body, design: .monospaced))
                }
                ForEach(HardcodedIgnoreRules.suffixPatterns, id: \.self) { s in
                    Text("*\(s) (suffix)").font(.system(.body, design: .monospaced))
                }
                Text("Matched against every folder and file name in the path, ignoring upper and lower case.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Section(".syncignore") {
                // #97: パターン一覧は撤去（ソースが engine.activeIgnorePatterns = fpOnly では
                // engine 恒常 nil のため常に空表示 = パターンが実効なのに空という誤情報だった）。
                // 実効は FP createItem 側（ManifestIgnoreCache）で維持。一覧表示の復権が必要に
                // なったら別 Issue（docs/09 v0.3.0 節）。
                Text("Exclusion patterns are managed in the .syncignore file inside the Tide folder (Locations in the Finder sidebar). They apply to newly added files only.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button("Open Tide in Finder") {
                    Task { await FileProviderController.openUserVisibleFolderInFinder() }
                }
                // メニューバー行（MenuBarContent.secondaryActions）と同じ活性条件（PR #101
                // 再レビュー指摘 5）: 既知の不活性（未登録 / ユーザ OFF = レプリカ不可視・#103）
                // だけ disable — 直下の FP セクションが停止を示している状態で素の CloudStorage が
                // 開く矛盾を防ぐ。不明（nil）は活性のまま（MenuBar 側と同じ倒し方・述語共有 =
                // `DomainStatus.isInactive`・PR #109 レビュー指摘 7）。
                .disabled(fileProviderStatus?.isInactive == true)
            }
            Section("Settings file") {
                Button("Export Settings…") { exportSettings() }
                Button("Import Settings…") { importSettings() }
                if let settingsMessage {
                    Text(settingsMessage)
                        .textSelection(.enabled)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Text("Export saves your bucket, region, and preferences (no AWS credentials) to a JSON file. Import restores preferences immediately; bucket/region changes open the Setup Wizard.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Section("Diagnostics") {
                Button("Export Diagnostics…") { exportDiagnostics() }
                if let exportMessage {
                    Text(exportMessage)
                        .textSelection(.enabled)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Text("Saves a .zip with app logs, settings, and the local database — includes file names/paths and the bucket name, but no AWS credentials.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Section("File Provider") {
                switch fileProviderStatus {
                case .enabled:
                    Text("Domain is enabled.")
                        .textSelection(.enabled)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                case .notRegistered:
                    Text("Domain is not enabled.")
                        .textSelection(.enabled)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                case .userDisabled:
                    // システム設定でユーザ OFF（#103）: この画面の Enable/Disable では直せない
                    // ため、専用文言 + システム設定への誘導（設計確定 2026-08-15）。
                    Text("The Tide File Provider extension is turned off in System Settings — nothing is syncing.")
                        .textSelection(.enabled)
                        .font(.caption)
                        .foregroundStyle(.red)
                    Button("Open System Settings") { openLoginItemsAndExtensionsSettings() }
                case nil:
                    EmptyView()
                }
                // env のラッパ経由（七次レビュー指摘 3）: 素の FileProviderController.enable/disable を
                // 直接叩くと bootstrap の in-flight migrate と交錯する（ドメイン変更前の migrate
                // ドレインは completeSetup / factoryReset と共通の規約）。
                Button("Enable File Provider") {
                    runFileProviderAction(
                        env.enableFileProviderDomain,
                        successMessage: String(localized: "Enabled — check “Tide” under Locations in Finder (~/Library/CloudStorage)."))
                }
                Button("Disable File Provider") {
                    runFileProviderAction(
                        env.disableFileProviderDomain,
                        successMessage: String(localized: "File Provider domain removed."))
                }
                if let fileProviderMessage {
                    Text(fileProviderMessage)
                        .textSelection(.enabled)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Text("Shows synced files in Finder (Locations → Tide) as cloud placeholders and downloads them when opened. Files you add, edit, or delete there sync directly to S3. This is how Tide syncs — disabling stops all syncing and removes the local replica (placeholders and downloaded copies); data in S3 is kept.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Section {
                Button("Open Setup Wizard") {
                    NSApp.activate(ignoringOtherApps: true)
                    openWindow(id: "setup")
                }
                Button("Factory reset…", role: .destructive) {
                    Task {
                        // スキップ（他のライフサイクル操作進行中）を「リセット完了」と誤認させない
                        // （九次レビュー指摘 1）: 成功時のみ閉じる。
                        if await env.factoryReset() {
                            dismissWindow(id: "settings")
                        } else {
                            resetMessage = String(localized: "Factory reset was skipped — another operation is in progress. Try again in a moment.")
                        }
                    }
                }
                if let resetMessage {
                    Text(resetMessage)
                        .textSelection(.enabled)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .formStyle(.grouped)
        .padding()
        .onAppear { loadStateFromConfig() }
        // ウィザード（completeSetup）が enable / ドメイン作り直しをするようになったため、
        // 開きっぱなしの Settings が stale にならないよう変更カウンタで再取得する
        // （PR #101 四次レビュー指摘 4。id 変化時に加えて初回出現時も走る = 従来の .task を包含）。
        .task(id: env.fileProviderStateVersion) {
            let status = await FileProviderController.domainStatus()
            // キャンセル検査（十次レビュー指摘 4）: 連続バンプ時の逆順 resume で旧値の書き戻しを防ぐ
            guard !Task.isCancelled else { return }
            fileProviderStatus = status
        }
        .onChange(of: notificationsEnabled) { _, newValue in
            env.config.notificationsEnabled = newValue
        }
        .onChange(of: launchAtLogin) { _, newValue in
            applyLaunchAtLogin(newValue)
        }
        // ログイン項目の真の状態はシステム側にあり、単一・常駐 Window は閉じても @State が生存して
        // `.onAppear` の再発火に頼れない（#102 実踏）。Settings の再表示 / システム設定から戻って
        // きた瞬間（= ウィンドウがキーになる）に読み直して stale 表示（システム設定側で OFF /
        // 承認済みなのに旧表示）を解消する（PR #117 指摘 1）。`status()` はローカル読みで安価・
        // 書き戻しは `applyLaunchAtLogin` の同値 guard で XPC に到達しない。
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in
            loadLoginItemState()
        }
        .onChange(of: noLimit) { _, _ in persistLimit() }
        .onChange(of: limitGB) { _, _ in persistLimit() }
        .onChange(of: noUploadBwLimit) { _, _ in persistBandwidth() }
        .onChange(of: uploadBwMBps) { _, _ in persistBandwidth() }
        .onChange(of: noDownloadBwLimit) { _, _ in persistBandwidth() }
        .onChange(of: downloadBwMBps) { _, _ in persistBandwidth() }
    }

    /// File Provider の有効化/無効化ボタン共通処理（成功文言と await する操作だけが差分）。
    private func runFileProviderAction(
        _ action: @escaping @MainActor () async throws -> Void,
        successMessage: String
    ) {
        Task {
            do {
                try await action()
                fileProviderMessage = successMessage
            } catch {
                fileProviderMessage = String(describing: error)
            }
            // 状態の再取得はラッパが進める変更カウンタ → `.task(id:)` に一本化（八次レビュー
            // 指摘 6 — ここで明示 fetch すると同じ isEnabled XPC が二重に走る）
        }
    }

    /// ConfigStore の現値を @State へ読み込む（初回表示と import 反映後の再読込で共用）。
    private func loadStateFromConfig() {
        let bytes = env.config.uploadSizeLimitBytes
        if bytes < 0 {
            noLimit = true
        } else {
            noLimit = false
            limitGB = min(Self.maxLimitGB, max(1, Double(bytes / Self.oneGiB)))
        }
        loadBandwidth()
        notificationsEnabled = env.config.notificationsEnabled
        loadLoginItemState()
    }

    /// ログイン項目の状態をシステムから読み直して @State へ反映する（Issue #116）。
    private func loadLoginItemState() {
        loginItemStatus = LoginItemController.status()
        launchAtLogin = loginItemStatus.isEnabled
    }

    /// トグル変更をシステムへ適用する。`loadLoginItemState()` による同期書き戻し（現状と同値）は
    /// no-op にする（さもないと表示のたびに register の XPC が走る）。失敗時はメッセージを出して
    /// 状態をシステム値へ戻す（トグルとシステムの乖離を作らない）。
    private func applyLaunchAtLogin(_ enabled: Bool) {
        let current = LoginItemController.status()
        guard enabled != current.isEnabled else {
            loginItemStatus = current
            return
        }
        do {
            if enabled {
                try LoginItemController.register()
            } else {
                try LoginItemController.unregister()
            }
            loginItemMessage = nil
        } catch {
            loginItemMessage = String(describing: error)
        }
        loadLoginItemState()
    }

    /// config のバイト/秒値を (無制限フラグ, MB/s クランプ値) に変換する（`<= 0` = 無制限）。
    /// 無制限時の MB/s は呼び出し側で未使用（@State の現値を温存する）。
    private static func decodeBandwidth(_ bytes: Int64) -> (noLimit: Bool, mbps: Double) {
        guard bytes > 0 else { return (true, 0) }
        return (false, min(maxBwMBps, max(1, Double(bytes / bytesPerMBps))))
    }

    /// 帯域上限を config から @State へ読み込む（`<= 0` = 無制限）。
    private func loadBandwidth() {
        let up = Self.decodeBandwidth(env.config.uploadBandwidthBytesPerSec)
        noUploadBwLimit = up.noLimit
        if !up.noLimit { uploadBwMBps = up.mbps }

        let down = Self.decodeBandwidth(env.config.downloadBandwidthBytesPerSec)
        noDownloadBwLimit = down.noLimit
        if !down.noLimit { downloadBwMBps = down.mbps }
    }

    /// 診断 zip の保存先を NSSavePanel で選ばせ、`DiagnosticsExporter` で書き出す。
    /// LSUIElement アプリなので panel を前面に出すため NSApp.activate を前置する。
    private func exportDiagnostics() {
        NSApp.activate(ignoringOtherApps: true)
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "Tide-Diagnostics.zip"
        panel.allowedContentTypes = [.zip]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        exportMessage = nil  // 前回の結果メッセージを消してから走らせる（2 回目以降に古い表示が残らない）
        Task {
            do {
                try await DiagnosticsExporter.export(to: url, env: env)
                exportMessage = String(localized: "Saved diagnostics.")
                NSWorkspace.shared.activateFileViewerSelecting([url])
            } catch {
                AppLogger.ui.error("Diagnostics export failed: \(String(describing: error), privacy: .private)")
                exportMessage = String(localized: "Export failed.")
            }
        }
    }

    // MARK: - 設定 export / import（#29）

    /// 非機密設定を JSON で書き出す。保存先は NSSavePanel でユーザが選んだ場所のみ。
    /// LSUIElement アプリなので panel を前面に出すため NSApp.activate を前置する。
    private func exportSettings() {
        NSApp.activate(ignoringOtherApps: true)
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "Tide-Settings.json"
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        settingsMessage = nil
        do {
            try SettingsTransfer.export(to: url, config: env.config)
            settingsMessage = String(localized: "Saved settings.")
            NSWorkspace.shared.activateFileViewerSelecting([url])
        } catch {
            AppLogger.ui.error("Settings export failed: \(String(describing: error), privacy: .private)")
            settingsMessage = String(localized: "Export failed.")
        }
    }

    /// JSON から設定を読み込む。tunables（サイズ上限/帯域/通知/ポーリング）は即適用し、
    /// 接続設定（bucket/region/folder）が現設定と異なるときだけ、ローカル DB がバケットに紐づく安全のため
    /// ホットスワップせずセットアップウィザードへ事前充填して誘導する。
    private func importSettings() {
        NSApp.activate(ignoringOtherApps: true)
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        settingsMessage = nil
        do {
            let payload = try SettingsTransfer.read(from: url)
            let oldLimit = env.config.uploadSizeLimitBytes
            SettingsTransfer.applyTunables(payload, to: env.config)
            // 取り込みで上限が上がったら、拒否済みのファイルを FP に送り直させる（Issue #178）。
            // この後の loadStateFromConfig → persistLimit は同じ値を書くだけなので、ここで判定する。
            if PartPlan.isUploadLimitRaised(from: oldLimit, to: env.config.uploadSizeLimitBytes) {
                FileProviderController.signalUploadLimitRaised()
            }
            loadStateFromConfig()  // 反映を即座に UI へ
            if connectionDiffers(from: payload) {
                env.pendingImportedSettings = payload
                NSApp.activate(ignoringOtherApps: true)
                openWindow(id: "setup")
                settingsMessage = String(localized: "Preferences imported. Opening Setup Wizard to apply bucket/region changes.")
            } else {
                settingsMessage = String(localized: "Settings imported.")
            }
        } catch {
            AppLogger.ui.error("Settings import failed: \(String(describing: error), privacy: .private)")
            settingsMessage = (error as? LocalizedError)?.errorDescription ?? String(localized: "Import failed.")
        }
    }

    /// import payload の接続設定が現在の config と異なるか（前後空白を無視して比較）。
    /// `syncRootPath` は比較しない（#97: fpOnly にローカル同期フォルダは無い。旧 export の
    /// 死にキー値との差分で不要なウィザード誘導を出さない）。
    private func connectionDiffers(from payload: SettingsTransfer.Payload) -> Bool {
        func norm(_ s: String?) -> String {
            (s ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return norm(payload.bucketName) != norm(env.config.bucketName)
            || norm(payload.region) != norm(env.config.region)
    }
}
