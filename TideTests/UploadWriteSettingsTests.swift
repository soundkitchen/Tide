import XCTest
import TideCore

/// FP 拡張が書込のたびに読み直すアップロードの上限と帯域（Issue #178）。
/// 拡張は何日も生き続けるので、構築時の値で固定すると設定の変更が効かない。
final class UploadWriteSettingsTests: XCTestCase {
    private func makeStore() -> ConfigStore {
        let suite = "tide-tests-\(UUID().uuidString)"
        addTeardownBlock {
            UserDefaults.standard.removePersistentDomain(forName: suite)
        }
        return ConfigStore(defaults: UserDefaults(suiteName: suite)!)
    }

    /// 同じ ConfigStore から読み直すと、あとから書いた値が見える（書き手は 1 つの ConfigStore を使い回す）。
    func testCurrentReflectsLaterChanges() {
        let config = makeStore()
        let gib: Int64 = 1024 * 1024 * 1024
        XCTAssertEqual(
            UploadWriteSettings.current(config),
            UploadWriteSettings(sizeLimitBytes: ConfigStore.defaultUploadSizeLimitBytes, bandwidthBytesPerSec: -1))

        config.uploadSizeLimitBytes = 2 * gib
        config.uploadBandwidthBytesPerSec = 5_000_000
        XCTAssertEqual(
            UploadWriteSettings.current(config),
            UploadWriteSettings(sizeLimitBytes: 2 * gib, bandwidthBytesPerSec: 5_000_000))
    }

    /// 帯域は共有のリミッタへ反映する（無制限 ⇄ 制限の切替を含む）。
    func testApplyBandwidthUpdatesSharedLimiter() async {
        let limiter = RateLimiter(ratePerSec: -1)
        await UploadWriteSettings(sizeLimitBytes: 0, bandwidthBytesPerSec: 5_000_000).applyBandwidth(to: limiter)
        let limited = await limiter.ratePerSec
        XCTAssertEqual(limited, 5_000_000)
        await UploadWriteSettings(sizeLimitBytes: 0, bandwidthBytesPerSec: -1).applyBandwidth(to: limiter)
        let unlimited = await limiter.ratePerSec
        XCTAssertEqual(unlimited, 0)
    }
}
