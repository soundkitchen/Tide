import CryptoKit
import Foundation

/// FP 拡張のサービスをプロセスで共有するときの、作り直す段の判定（Issue #151）。
///
/// fileproviderd は同じプロセスの中で拡張のインスタンスを作り直し、見限った古いインスタンスが
/// 処理中の書込を抱えたまま新しいインスタンスと同居することがある。サービスを作り直すと、同じ
/// プロセスにコアレッサやレジストリが 2 つずつでき、index.json の奪い合い・同じ JSON の上書きが
/// 起きる。そこでサービスを 2 段に分け、変わった値に応じて必要な段だけを作り直す:
///
/// - 段 ① 状態（`StateKey`）: レジストリ 5 本・実体化の観測・イベントログ。ドメイン・epoch・
///   バケットが同じ限り作り直さない（レジストリの予約を上書きで落とさない）。
/// - 段 ② 接続（`ConnectionKey`）: S3 クライアント・マニフェストのキャッシュ・書込の
///   `ManifestUpdater`（= `IndexUpdateCoalescer`）・`.syncignore` のキャッシュ・書き手。リージョン・
///   deviceId・認証情報が変わったときだけ作り直す。
///
/// 上の段を作り直すときは、下の段も作り直す（段 ② は段 ① のドメインへ signal する）。
/// アップロードの上限・帯域はキーに入れない — 書き手が書込のたびに読み直す（Issue #178・
/// `UploadWriteSettings`。以前は段 ③ として構築時の値で固定し、拡張が生きている間は
/// 設定の変更が効かなかった）。
public enum FileProviderServiceSharing {
    public struct StateKey: Equatable, Sendable {
        public let domainIdentifier: String
        public let domainEpoch: String?
        public let bucket: String

        public init(domainIdentifier: String, domainEpoch: String?, bucket: String) {
            self.domainIdentifier = domainIdentifier
            self.domainEpoch = domainEpoch
            self.bucket = bucket
        }
    }

    public struct ConnectionKey: Equatable, Sendable {
        public let region: String
        public let deviceId: String
        /// 認証情報の比較用の値（`credentialsDigest`）。シークレットを平文で持たない。
        public let credentialsDigest: String

        public init(region: String, deviceId: String, credentialsDigest: String) {
            self.region = region
            self.deviceId = deviceId
            self.credentialsDigest = credentialsDigest
        }
    }

    public struct Key: Equatable, Sendable {
        public let state: StateKey
        public let connection: ConnectionKey

        public init(state: StateKey, connection: ConnectionKey) {
            self.state = state
            self.connection = connection
        }
    }

    /// どの段を使い回すか。上の段を作り直すときは下の段も使い回さない。
    public struct Plan: Equatable, Sendable {
        public let reuseState: Bool
        public let reuseConnection: Bool

        public init(reuseState: Bool, reuseConnection: Bool) {
            self.reuseState = reuseState
            self.reuseConnection = reuseConnection
        }
    }

    public static func plan(cached: Key?, new: Key) -> Plan {
        let reuseState = cached?.state == new.state
        let reuseConnection = reuseState && cached?.connection == new.connection
        return Plan(reuseState: reuseState, reuseConnection: reuseConnection)
    }

    /// 認証情報の比較用の値 = アクセスキー ID + シークレットの SHA-256。シークレットの入れ替えも
    /// 見分けつつ、共有の置き場にシークレットを平文で持たない（PR #157 レビュー指摘 6）。
    public static func credentialsDigest(_ credentials: AWSCredentials) -> String {
        let secretHash = SHA256.hash(data: Data(credentials.secretAccessKey.utf8))
        return credentials.accessKeyId + ":" + secretHash.map { String(format: "%02x", $0) }.joined()
    }
}
