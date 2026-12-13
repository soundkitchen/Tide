import Foundation

/// FP 拡張が書込のたびに読み直すアップロードの上限と帯域（Issue #178）。
///
/// 拡張のプロセスは何日も生き続けるので、構築時に読んだ値で固定すると、設定画面で上限や帯域を
/// 変えても効かない（2GiB に上げても 1GiB 超のファイルを拒否し続けた）。アプリの `Uploader` が
/// 周回ごとに `config` を読み直すのと同じく、拡張は書込のたびにここで読む。
public struct UploadWriteSettings: Equatable, Sendable {
    /// 1 ファイルあたりのアップロード上限（`ConfigStore.uploadSizeLimitBytes`）。`≤ 0` は無制限。
    public let sizeLimitBytes: Int64
    /// アップロードの帯域（`ConfigStore.uploadBandwidthBytesPerSec`）。`≤ 0` は無制限。
    public let bandwidthBytesPerSec: Int64

    public init(sizeLimitBytes: Int64, bandwidthBytesPerSec: Int64) {
        self.sizeLimitBytes = sizeLimitBytes
        self.bandwidthBytesPerSec = bandwidthBytesPerSec
    }

    /// 今の設定を読む。
    public static func current(_ config: ConfigStore) -> UploadWriteSettings {
        UploadWriteSettings(
            sizeLimitBytes: config.uploadSizeLimitBytes,
            bandwidthBytesPerSec: config.uploadBandwidthBytesPerSec)
    }

    /// 帯域を共有のリミッタへ反映する（同じ値なら実質なにも変わらない）。
    public func applyBandwidth(to limiter: RateLimiter) async {
        await limiter.setRate(Double(bandwidthBytesPerSec))
    }
}
