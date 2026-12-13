# Tide — 既知の据え置き項目 / バックログ

このファイルは旧 `CLAUDE.md` 第 8 節を分離したもの。未対応の将来タスク・解消済み項目の記録を集約する。
解消済み（✅）の項目も、なぜそう直したかの経緯として残す。

---

## v0.2.0 タスクとして GitHub Issue 化（2026-06-19）

下記の据え置き項目は v0.2.0（自分用ソース反復）のタスクとして GitHub Issue に登録した。実装の追跡は Issue 側で行い、本ファイルは経緯の記録として残す。スコープ確定の経緯は `~/.claude/plans/version-0-2-0-*.md`（会話で確定した方針）参照。

- **A（最重要）= [#25]**: アップロード側の並行更新検出（last-writer-wins 解消）。✅ **解消済み（2026-06-23）**。本ファイル「アップロード側の並行更新検出」項。解決方向は **リモート版を正規パスに残す**（自分の編集を `(local copy …)` へ退避＝pull 側と対称）。
- **B = [#26]**: C3 後半 — HTTPS 強制バケットポリシー。✅ **解消済み（2026-06-23）**。`enforceTLSBucketPolicy()` で `aws:SecureTransport=false` を Deny するポリシーを冪等適用（純粋 `BucketPolicyBuilder` + セットアップ時＋起動時の非致命適用）。`security/critical.md` C3 / `docs/06` IAM 参照。
- **C1 = [#27]**: ネスト `.syncignore`。✅ **解消済み（2026-06-25）**。下方「ネスト `.syncignore`」項参照。
- **C2 = [#28]**: 復元 UI — 同期一覧からのファイル選択。✅ **解消済み（2026-06-26）**。下方「M4 復元 UI の据え置き」(e) 参照。「Versions」タブのチューザを、ローカル DB `files` の同期済みパスのインライン一覧（インクリメンタル絞り込み + 行クリックで版読込）に置き換え。入力欄 1 本が絞り込み検索と任意パス手入力（Enter で直接読込）を兼ね、重複していた `NSOpenPanel`（Choose…）は撤去。
- **C3 = [#29]（ストレッチ）**: 残りの復元 UI 拡張（同 (a) CopyObject / (b) 削除一覧の増分化 / 設定 export）。**設定 export/import は解消済み（2026-07-01）**＝`SettingsTransfer`（非機密設定のみの JSON 往復・認証情報/deviceId は構造的に非混入）+ Settings / セットアップウィザード両導線。docs/08「設定 export / import」項参照。**(b) 削除一覧のコスト削減も解消済み（2026-07-01）**＝`DeletedFilesCache`（直近フル列挙のスナップショットを `Caches/Tide/deleted-files-cache.json` に bucket キーで永続化・タブを開いた瞬間に即表示・Refresh で再列挙）。増分インデックス（削除伝播 hook）ではなく削除系コードに触れない軽量キャッシュを選択（user 選択）。docs/08「削除済みファイル一覧の軽量キャッシュ」項参照。**残りは (a) CopyObject 巨大復元のみ**だったが、**v0.2.0 では対応しないと決定（2026-07-01・user 判断）し Issue #29 をクローズ**（"not planned"）。理由: 過去版 sha256 がどこにも保存されておらず（`Uploader.swift` の意図的判断でオブジェクトメタデータ非搭載・マニフェストは最新版のみ）CopyObject 後のマニフェスト整合が成立しない＝マニフェスト形式の再設計（版ごと sha256 の保存）が前提で最大規模、かつ得られる恩恵は「巨大ファイル復元の上り転送を省く」程度で狭い（ローカルに実体が要るなら結局ダウンロードは要る）。個人用・中規模バケットでは ROI が低い。**再開する場合は本項と下方「M4 復元 UI の据え置き」(a) を起点に Issue を再オープン**する。
- **D1 = [#30]（✅ 解消済み 2026-06-27）**: reconcile/削除/scan 配線の結合テスト整備。下方「reconcile/削除/scan の配線部が未結合テスト」項参照。
- **D2 = [#31]（✅ 解消済み 2026-06-27）**: ローカル hash 経路の NoFollow 一括化。下方「ローカル hash 経路の symlink 追従の一括 NoFollow 化」項参照。
- **D3 = [#32]（✅ 解消済み 2026-06-27）**: `recentIssues` の (path, category) dedupe（PR #17 nit-4）。下方「PR #17 レビューの据え置き（nit-4）」項参照。
- **D4 = [#33]（✅ 解消済み 2026-06-25）**: マルチパートの stale UploadId 回復（NoSuchUpload を成功扱い・サブ D PR #4 レビュー (a)）。下方の「サブD PR #4 レビューの据え置き」(a) 参照。
- **D5 = [#34]（✅ 解消済み 2026-06-30）**: `RestoreService` と pull の直列化。下方「`RestoreService` / 復元 UI の reconcile 競合」項参照。pull と restore を 1 本の `RemoteOpGate`（`@MainActor` 非再入 async ロック）で排他。

[#25]: https://github.com/soundkitchen/Tide/issues/25
[#26]: https://github.com/soundkitchen/Tide/issues/26
[#27]: https://github.com/soundkitchen/Tide/issues/27
[#28]: https://github.com/soundkitchen/Tide/issues/28
[#29]: https://github.com/soundkitchen/Tide/issues/29
[#30]: https://github.com/soundkitchen/Tide/issues/30
[#31]: https://github.com/soundkitchen/Tide/issues/31
[#32]: https://github.com/soundkitchen/Tide/issues/32
[#33]: https://github.com/soundkitchen/Tide/issues/33
[#34]: https://github.com/soundkitchen/Tide/issues/34

## 実地 soak 受け入れ（v0.2.0 完了後・唯一コピー化の前提ゲート）= [#40]

上記 v0.2.0 Issue（#28 / #29 / #30 / #31 / #32 / #34）が**すべて完了したら**実施する、実環境での耐久（soak）受け入れテスト。**GitHub Issue 化済み（[#40]）+ 本メモで経緯を保持**（ユーザ方針 2026-06-25・記録先は「Issue + docs/09 両方」）。実施フェーズ（重要ファイルの投入と Keep Downloaded の運用）は #171 で追跡する（2026-11-05）。

- **背景**: ユニットテスト（294 件）は**フェイク S3** に対するもので堅固だが、**実 S3・実 FSEvents・複数台・長時間**でしか出ない問題（状態のじわじわ蓄積／タイミング依存のレース／メモリ・FD 等のリソース枯渇）は原理的にユニットでは捕まらない。同期/バックアップは「実環境で長く回して初めて信用できる」性質が強いため、これを通すまで **Tide を「唯一のバックアップ」にしない**運用を前提ゲートとして明文化する。
- **位置づけ**: v0.2.0 の**機能タスクではなくリリース受け入れゲート**。一方で「実施したら終わる具体タスク」であり #28–#34 と同じ追跡面に載せたいので、将来マイルストーン（M5 = docs のみ）とは別扱いで Issue 化した。
- **前提**: できれば #30（reconcile / 削除 / scan 配線の結合テスト整備）完了後に着手（配線欠陥を soak 前に単体側で潰す）。
- **やること（加速 soak）**: 実 S3 × Mac 2 台で数日〜1〜2 週間の双方向同期を回す。自然な速度で待つ必要はなく、ポーリング間隔短縮・大量ファイル一括投入・編集→削除→復元の反復・転送中 kill・ネット切断/復帰・スリープ復帰を**能動注入**して回数を圧縮。「両端のファイル一覧 + ローカル DB + マニフェスト（`.tide/index.json` + `shards/`）」の一致を定期突合するスクリプトで常時観測。
- **観測項目**: 整合維持／メモリ・FD リーク無し／tmp 残骸（`dl-*.part` / `restore-*.part`）・`transfer_state` 宙ぶらりん行・`shard_state` ドリフトの残留無し／`recentIssues` 異常無し／毎起動再アップロードループ非再発。
- **完了条件 / 運用**: 観測期間中に整合が崩れず蓄積・取り残しが無いこと。受け入れチェックリストは運用ルールどおり `tmp/` に書き出し、全項目消化後に削除する。
- **1 台先行整備（2026-07-13・PR #62）**: 常時観測の核となる**整合性突合スクリプト = `tools/soak/consistency_check.py`**（`make soak-check`）を先行構築。「ローカル同期フォルダ ↔ ローカル DB ↔ S3 マニフェスト ↔ S3 実体（files/ 現行版）」の 4 面突合 + index↔shards 構造整合（dangling 宣言 / etag ドリフト / ghost シャード / シャード誤配置）+ 残骸（tmp `*.part`・`transfer_state` 宙ぶらりん・`upload_queue` 滞留）+ リソース観測（本体/拡張の RSS・FD。`--watch` で JSONL 時系列）。**アプリと独立の別実装**（パース・シャード計算を再実装 = 同じバグで見逃さない）・全読み取り専用・認証は aws CLI（Keychain 非接触）。同期進行中の過渡状態は「`--recheck-delay` 後の再パスとの積集合 + `upload_queue` 掲載 path の INFO 落とし」で誤検出を抑制。実環境（dev-tide・19 件）で整合 OK / `--deep`（全 sha 再計算）OK / 意図的改変コピーでの DRIFT 検出 + exit 1 を検証済み。**M5 Phase 5 完了により FP 拡張 = 第 3 の書き手が 1 台内に居るため、1 台でも「2 書き手の交錯 soak」が可能**（起票時より 1 台 soak の価値が上昇）。**負荷注入（churn）スクリプト整備済み（2026-07-18）** = `tools/soak/churn.py`（`make soak-churn`・`make soak-watch` と併走）: FSEvents 側 × FP 側の 4 面（専用 2 + 共有 2 = 台帳共有で同一相対パスへの交錯書込）へ create/edit/delete（30% 即再作成）/rename/move/mkdir/dir move（#67 実地回帰）/dir delete（FP 側 deleteItem 再帰 = `removeFileEntries` シャードバッチのカバレッジ・PR #73 レビュー提案）/read（materialize 誘発）を seed 固定 + JSONL で再現可能に注入。20MB マルチパート定期投入 + 直後 kill 優先・duty cycle（毎時静穏窓で DRIFT 判定確定）・ネット断は opt-in・スリープは手動。詳細は `tools/soak/README.md`。~~**2 台目が当面用意できないため、FP 一本化（FP-only 稼働モード切替）の代替ゲートとして「1 台加速 soak の条件付き合格」を先行させる方針（ユーザ確定 2026-07-18）**~~ → **方針再更新（ユーザ確定 2026-07-22）: 切替前の 1 台加速 soak ゲートを撤廃し、「Track B 実装 → 即切替 → 切替後の監視付きライブ soak」へ変更**。判断根拠 = 現時点でバケットに重要ファイルが無く消失を許容できる・モード可逆（FSEvents コード温存）・S3 バージョニング 90 日で復旧可。ただし「バグが出たら都度対応」は**無エラー乖離**（静かに上がらない/消える）には成立しないため、観測係は必須として残す — **切替後に `consistency_check.py --fp-only`（Track B スコープ）を定期実行（`--watch` / cron・**B-3 実装済み 2026-07-24** = `make soak-check-fp` / `soak-watch-fp`・`docs/08` B-3 節）し、persistent DRIFT ゼロの無事故実績を事後ゲートとする。重要ファイルの投入はその実績を積んでから**。**切替実施済み 2026-07-25**（B-4 ランブック全項目パス・B-1 持ち越し 2 項目込み・`soak-watch-fp` 常駐開始 = ライブ soak 進行中。実施記録 = `docs/08` B-4 節）。churn（`make soak-churn`）による事前負荷検証は任意（やりたくなったら dev バケットで後日実施可能・スクリプトは整備済み）。「Tide を唯一のバックアップにしない」ルールは切替後も継続。合格レポートの記録先は従来どおり本 Issue（**クローズしない**・正式合格判定は 2 台のまま据え置き）。残 = 切替後ライブ soak の実績積み上げと 2 台での正式合格判定。**検出実績（2026-07-24・B-2 受け入れ中）**: `soak-check` が**実 DRIFT を初検出** — シャード 79 の index 宣言 etag/count が実体より古いまま 2 日間残存（2026-07-22 churn 期の同一秒 2 連続書込で 2 本目の updateIndex 未反映 = PR #56 記録の既知残余クラス・当該シャード無変化で自己治癒不発。実害 = 宣言 etag キャッシュ読者に 1 ファイル不可視・データ損失なし）。治癒 = 対象シャードへ落ちるパスの小ファイル作成 → アップロードの `commitShardWrite` が宣言修復 → 削除で原状復帰（手順詳細 = `docs/08` B-2 節）。「無エラー乖離を観測係が拾う」という切替後ライブ soak の設計意図の実地実証。
- **1 週間ライブ soak の判定（2026-08-03・ユーザ確定 = 合格 → 重要ファイル投入フェーズへ）**: 2026-07-25 の fpOnly 切替から 1 週間・414 周回（`soak.jsonl`）を判定。DRIFT は 07-26 未明の 6 周回 × etag-drift 2 件（シャード 44/55）のみで、これは #83 受け入れバーストテストで踏んだ **#91（バースト RMW 競合）のバグそのもの**＝同日起票 → PR #92 マージ → 07-27 受け入れ「バースト再発なし」で完結済み。**#91 修正後の persistent DRIFT はゼロ**。WARN 313 件中 308 件は同テストの一過性孤児、残り 5 件もアップロード窓の一過性（次周回で自然解消）。DB 凍結見張りは無反応（mtime 不変）。**発覚した運用欠陥 = 観測空白**: AWS 認証セッション失効（profile の `login_session` ≈ 12 時間）で watch が無通知のまま失敗し続け、**7 日中約 7 割が観測空白**（07-28〜30 全日 + 07-31 15:21〜08-03）→ **Issue #94 起票・watch 健全性通知で対処**（`docs/08`「watch 健全性通知」項）。空白期間中もファイル数は 979 → 990 と増えつつ再開後チェックで全件整合＝同期自体は無事故で継続していた間接証拠。判定 = **合格**（観測空白は認証運用起因で同期品質の問題ではない・観測できた全周回で #91 修正後 DRIFT ゼロ・空白期間も結果整合、が根拠）。以後 = **重要ファイル投入 + Keep Downloaded 運用**。「唯一のバックアップ化」は投入後の実績を積んでから・本 Issue は**クローズしない**・soak 常駐監視は継続。詳細記録 = Issue #40 コメント（2026-08-03）。
- **常駐 soak 監視の終了（2026-09-19・ユーザ確定）**: 合格判定（08-03）以降も `soak.jsonl` 1,980 周回で **persistent DRIFT ゼロ**（DRIFT は 4 周回のみ・すべて次周回で自然解消する一過性・最終 = 08-18 の size 不一致 1 件）を確認したうえで、launchd 常駐 watch（#84）の運用を**終了**した。根拠: ① 合格基準を 1 か月以上余分に満たし続けた / ② soak 監視は「唯一のバックアップ化」判断までの**フェーズ限定の足場**（#94 で合意済み）で、約 12 時間ごとの `aws login` 運用がコストに見合わない（08-18 以降は常駐が停止したまま誰も観測しておらず、実質すでに運用されていなかった。なお同期自体は FP 拡張のイベントログで継続稼働を確認済み = 観測空白は品質問題ではない）/ ③ DB 凍結見張りは #98 で凍結 DB 自体が消滅済みのため監視対象が無い。**以後の運用** = `make soak-check-fp` の**手動スポットチェックのみ**（ドメイン作り直し・大量操作・アプリ更新・受け入れテスト後などの節目で 1 回）。`~/Library/Logs/TideSoak/`（`soak.jsonl` / `agent.*.log`）は実績記録として温存。launchd 常駐（`make soak-agent-*`）と churn 注入はツールとして温存し、再 soak が要るとき（2 台 soak・大規模変更後）に再導入する。**「Tide を唯一のバックアップにしない」ルールは soak の有無と独立に継続**。#40 はクローズしない（記録先）。

[#40]: https://github.com/soundkitchen/Tide/issues/40

## M5 / Files On-Demand（File Provider）— 0.3.0 以降の独立マイルストーン（Issue 化せず本メモで追跡）

> **v0.3.0 リリースとの関係**: v0.3.0 の**リリーステーマ**は本節（機能マイルストーン = Files-On-Demand）
> ではなく、下記「**v0.3.0: ユーザー目線からの folderSync 削除**」節（#96 / #97 / #98）。
> リリースの完了条件はそちらを参照（PR #99 レビュー指摘 8）。

**進捗（2026-07-02〜・実装着手）**: PoC 先行の 7 フェーズで進行。**Phase 1 = `TideCore` framework 分離 完了**（`Tide/{S3,Storage,Models}/` 全ファイルと `Tide/Core/` の純粋型 17 を、app と拡張が共有する `TideCore` framework へ移設。`APPLICATION_EXTENSION_API_ONLY=YES` で拡張安全ビルドを確認＝aws-sdk-swift + GRDB が app-extension で動く最大リスクを実ビルドで解消。344 tests green、実 S3(dev)でアップロード→削除同期を確認。branch `feature/m5-tidecore-extraction`）。`SyncEngine`/`RemoteOpGate`/`FileWatcher`/`DebounceQueue` 等の MainActor/駆動層は `Tide/Core/` に残置。**Phase 2（App Group / 共有ストレージ基盤）完了**: ① App Group 移設（DB → group container・設定 → group suite・Keychain access group 明示・`LegacyStateMigrator` による一度きり移行。非サンドボックスのまま＝2 段コミット移行戦略の前段。実機で移行＋実 S3 同期を確認済み）→ ② App Sandbox ON + L1 security-scoped bookmark（セットアップ時発行・起動時解決・欠落時は再許可パネル。security L1 解消）。詳細は `docs/08` の「App Group への状態移設」「App Sandbox / security-scoped bookmark」。**Phase 3（読み取り materialize PoC）完了（2026-07-03・実機受け入れ済み）**: `TideFileProvider.appex`（`NSFileProviderReplicatedExtension`）で `~/Library/CloudStorage/Tide-Tide` にマニフェスト由来のプレースホルダを列挙し、開いた瞬間に S3 から取得（dataless 0 ブロック → materialize・SHA-256 検証込み）を実機で実証。**サンドボックス拡張内で aws-sdk-swift + 共有 Keychain + App Group が完全動作＝Phase 0 の全リスク解消**。列挙は DB 非依存の `ManifestSnapshotLoader`（全シャード読み・書込ゼロ）+ `ManifestTree`、書込系コールバックは全拒否。実機デバッグで得た知見: ① `group.` 形式 App Group は macOS では TCC 保護され UI の無い拡張が containermanagerd に拒否される → **チーム ID プレフィックス形式へ切替**（`docs/08` 参照）。② 拡張の Info.plist には `NSExtensionFileProviderDocumentGroup` + `NSExtensionFileProviderSupportsEnumeration` が必須（無いと `-2014 applicationExtensionNotFound`）。③ 初回はシステム設定 → ログイン項目と機能拡張 → ファイルプロバイダでの手動有効化が必要。**PoC の既知の癖**: ~~変更追跡（`enumerateChanges`）未実装＝リフレッシュはドメイン作り直しのみ~~（Phase 4 で解消） / **identifier スキーマ・ドメイン属性（`supportsSyncingTrash` 等）・item capabilities を変えたビルドへ切り替えた時は必ず Disable → Enable でドメインを作り直す**（capabilities は Phase 5-3 受け入れで実機確定: 既存レプリカのキャッシュ済み capabilities は自動更新されず、特に root は working set 非掲載 + itemVersion 不変で恒久 stale。作り直しの正規手順はアプリ設定の Disable/Enable ボタン = `removeAllDomains()`。システム設定のトグルはレプリカを消さない）（有効化済みドメインには旧形式 identifier のプレースホルダが残り、fetch が noSuchItem → item 削除の経路に入り得る — PR #50 再レビュー #2。**Phase 5-1 の `p:`→`f:`/`d:` 移行で実機確定**: 世代ログ削除 → `.syncAnchorExpired` 全再列挙による無再作成移行では、旧 id item が新 id item との名前衝突で**「名前 2」リネームされ恒久残存**する — デーモンは未知 id の既存 item を全再列挙でも削除しない。id スキーマ変更は必ず作り直しで行う） / ドメインフォルダ名が `Tide-Tide`（アプリ名 + displayName 連結。**Phase 4 調査で「変更不可・現状維持」で確定** — POSIX 名は fileproviderd 合成で制御 API 無し、Finder 表示は既に「Tide」に解決済み。`docs/08` 参照） / ~~root への新規作成はローカル孤児として残る（`createItem` 拒否で S3 は無傷・`rm` で除去可。**macOS は拒否をモーダルで通知せず**、Finder のバッジ（!）のみ＝気づきにくい。Phase 5 の書込実装で解消される UX 課題・実機確認 2026-07-04）~~（**Phase 5-3 で解消 2026-07-09** = createItem 実装。既存孤児も pending 再試行の createItem 到達で取り込まれる。除外対象＝機密網/`.syncignore`/symlink は `ExcludedFromSync` でローカル温存） / ~~ディレクトリの mtime 表示が 1970（合成ディレクトリに mtime が無い）~~（Phase 4 で解消 = 配下最大 mtime の畳み込み） / ~~拡張内のユーザ向けエラーメッセージが英語ハードコード~~（Phase 4 で解消 = 拡張ターゲットに Localizable.xcstrings を追加 — PR #50 レビュー任意指摘）。汎用 public 名（`ISO8601` 等）のリネームは拡張の import で実衝突が起きなかったため引き続きバックログ。**Phase 4（増分列挙 + リモート追従）完了（2026-07-04・実機受け入れ済み）**: 受け入れ結果 = 無再作成移行（旧 anchor → `.syncAnchorExpired` 自己回復）/ 追加・編集・削除の追従（signal → 反映 0.2 秒・増分 diff）/ materialize 済みの再取得 / ディレクトリ実日付 / 拒否文言の日本語化（fileproviderd ログで確認。root 新規作成はモーダル無しの孤児残留 = 既知の癖どおり）/ 定常時の拡張活動ゼロ（9 時間）を実機確認。機会的自己 signal のみ #40 soak へ委譲。種別変化エッジはコア修正（Issue #52/#54）後の 2026-07-05 に再テスト済み＝**同一 identifier の kind 変化 update は fileproviderd が受理しない**（item 単位のゾンビ化・該当 item の削除で解消。恒久対処 = 拡張 diff で delete+update 分解、Phase 5 で実施。詳細は下方「ファイル → 同名ディレクトリ置換」節の FP 側残課題）。 世代モデル（`NSFileProviderSyncAnchor` = 世代 UUID・直近 8 世代を App Group Caches の `ManifestGenerationLog` に永続化・未知 anchor は `.syncAnchorExpired` で全再列挙に自己回復）+ 増分ロード（`ManifestSnapshotLoader.load(previous:)` = shard etag 差分で変化シャードのみ GET）+ working set をドメイン全 item に変更（macOS の replicated 拡張ではリモート変更が届く唯一の経路が working set の enumerateChanges・個別コンテナへの signal は無視される）+ 通知は折衷案（主経路 = アプリの pull 後/アップロード成功バッチ後の `signalEnumerator(.workingSet)`・補完 = 拡張のブラウズ契機の機会的自己 signal・拡張内タイマーポーリング不採用）。ディレクトリ合成 mtime（1970 解消）と拡張エラー文言ローカライズも同梱。設計詳細は `docs/08`、at-rest 境界は `security/low.md` L16。~~**Phase 5 への持ち越し（PR #51 レビュー #4）**: アップロード側 signal のバッチ集約（`anySucceeded`）による 1 バッチ分の signal 漏れ窓~~（**✅ Phase 5-0 で解消 2026-07-05**: signal を `ManifestUpdater.onManifestDidWrite`＝putShard+updateIndex 成功の確定点へ移設。書き先も `ManifestStore` プロトコルへ抽象化し `InMemoryManifestStore` + `ManifestUpdaterTests` で発火/非発火の全分岐を回帰固定。**PR #56 レビューで既存バグも発見・同 PR で修正**＝putShard 成功 → updateIndex リトライ尽きの分断が、外側 RMW リトライの文字列誤分類 → `.alreadyUpToDate` 短絡で「index 恒久 stale の静かな成功」に化けていた（対処 = `withConditionalRetry` の SyncError 素通し + `.alreadyUpToDate`/no-op 再入時の index 突合修復（CAS 付き）+ 削除伝播クラスの残余窓 2 つの閉鎖。詳細は `docs/08` Phase 4 節の通知項参照）。**既知の残余レース（記録・実害小・PR #56 再々レビュー (c) ほか）**: ① redeclare 修復（宣言の書き直し側）には観測前窓が残る — 並行書き手の宣言を一時的に旧 etag へ巻き戻しうるが、**除去はしない**ため削除伝播にはならず、余分な再取得と次のシャード書込での自己治癒止まり。② `deleteObject` / `deleteShard` は無条件 DELETE のため、並行書き手が再作成した直後のオブジェクトを消しうる（S3 の条件付き削除の対応状況に依存）。いずれも **Phase 5-2（拡張書込 = 同一マシン第 3 の書き手）の設計時に再評価**する。**Phase 5（双方向書込）着手（2026-07-05・設計確定）**: 書き手アーキテクチャは**「拡張 = 第 3 のデバイス」方式**をユーザ承認で採用 — 拡張が S3 へ直接書き（`ManifestUpdater` の If-Match RMW + `decideUpload` を共有チョークポイントとして流用・3-way ベースは FP の `baseVersion` = sha256 から取得）、拡張の DB 非接触は維持、アプリは既存 pull で追従（2 台目 Mac と同型・プロセス間ロック不要）。**旧構想の「拡張 = 単一書き手化」（DB 書き手の拡張への移管 = 旧 Phase 6）は撤回**（将来必要になったら再検討）。サブ PR 5 段階: 5-0 signal チョークポイント（✅ PR #56 マージ済み）→ 5-1 kind 変化対応（✅ 2026-07-06 実機受け入れ済み・**item identifier への kind 織り込み `f:`/`d:` で解消**。経緯と移行知見は上方 Phase 3 既知の癖・下方 FP 側残課題の各項参照。既存ドメインは Disable → Enable で作り直し済み）→ 5-2 書込 PoC（✅ 2026-07-06 実機受け入れ済み・**deleteItem + 既存ファイルの modifyItem**。`ExtensionWriter`＝S3 とマニフェストのみ書く・DB/syncRoot 非接触、`ManifestUpdater.removeFileEntry`＝RMW 内ベースガード、自世代 append + stale ロード破棄＝bounce 防止。編集/削除の往復・削除拒否 + 復元（`fileProviderErrorForRejectedDeletion` 受理）・編集競合の両方保持（`shouldFetchContent` 受理・データ損失ゼロ）を実機確認。既知の残余レースは再評価済み＝同一チョークポイント経由のため新しい窓は増えない。詳細は `docs/08`「FP 双方向書込」節）→ 5-3 createItem + dir 再帰削除（**✅ 2026-07-09 実機受け入れ済み**: createItem = base nil の書込で `decideUpload` 三分岐に合流（衝突は conflict copy と対称・kind 衝突は `FilenameCollision` でシステムにバウンスさせる・root 孤児解消）、空フォルダ = ローカル仮想受理（S3 非接触・2026-07-09 ユーザ確定・`item(for:)`/enumerator が仮想 dir を温存）、除外 = 機密網/symlink/ユーザ `.syncignore` を `ExcludedFromSync` でローカル温存（`.syncignore` の FP 適用は案 B = FSEvents と同挙動・2026-07-09 ユーザ確定。`ManifestIgnoreCache` が versionId 固定 + 全バイト sha 検証 + 世代キー/sha メモ化で構築）、dir 再帰削除 = `ManifestUpdater.removeFileEntries` のシャード単位バッチ RMW（≤256 往復・ベース = キャッシュ済みツリー sha・**拒否で即中断** → `DirectoryNotEmpty`・2026-07-09 ユーザ確定）、dir メタデータ modify 受理 + capabilities 解放（dir に `.allowsAddingSubItems`/`.allowsDeleting`・root は削除不可）。詳細は `docs/08`「FP 双方向書込」節の 5-3 項。**実機受け入れ結果（2026-07-09・dev バケット）**: 通常/空/ターミナル各種の作成と pull 反映・20MB マルチパートの SHA-256 往復一致・空フォルダ仮想受理と実体化収束・除外 4 種（`.env` / `.aws` subtree 単発 / symlink / `*.pyc` = `ManifestIgnoreCache` 実動作）の非同期 + ローカル温存 + バッジなし表示・ターミナル `rm -r` と Finder 削除の両方で `deleteItem(dir)` シャードバッチ → 全デバイス伝播・⌘D 複製（dataless → materialize → createItem 複合）・materialize/リモート追従の回帰・**受け入れ全期間の sync_log エラー 0**。**受け入れで得た運用知見 3 件**: ① **capabilities 変更は既存レプリカへ自動反映されない** — root item は working set 列挙に載らず itemVersion（"dir"）も不変のため、デーモンのキャッシュ済み capabilities が永遠に更新されず Finder の新規フォルダ/ドラッグが UI レベルで拒否され続ける（ターミナル mkdir は通る = SDK 契約どおり FS 直接変更はゲートされない）。対処 = ドメイン作り直し。**5-4 の rename capability 解放でも再発する**ので同じ手当てが要る。② **作り直しの正規手順はアプリ設定の「Disable File Provider」→「Enable File Provider」ボタン**（記録当時の表記は「Enable File Provider (PoC)」）（`removeAllDomains()` = レプリカごと削除・再列挙）。システム設定 → ファイルプロバイダのトグルは**拡張の実行可否を切り替えるだけでレプリカを消さない**（OFF にしても `Tide-Tide` フォルダは残る・60 秒監視で確認）。③ **フォルダ改名はローカル表示名だけ変わり同期パスは旧名のまま**（5-4 境界の UX）— Finder の「名称未設定フォルダ」→ リネームは modifyItem(.filename) が拒否され、ローカル名と item id（= 同期パス）が乖離したまま保留になる。配下に作ったファイルは**旧名パスで S3 へ上がる**（実機で `名称未設定フォルダ/h1.txt` として同期されるのを確認）。5-4 で解消。付随の既知事項: ~~削除伝播後の空ディレクトリ殻はアプリ側に残る（既存仕様 = マニフェストに dir エントリが無く空 dir は同期外。5-3 の回帰ではない）~~（**Issue #67 で解消 2026-07-18** = pull 側 `removeEmptyAncestors`・下方バッジ節知見 3 参照）。**PR #59 レビューの記録 3 件（対応不要・実害ほぼゼロの挙動差として記録）**: (a) modifyItem / deleteItem は `HardcodedIgnoreRules` を再評価しない — 機密網ルール追加**前**に同期済みの entry が manifest に残っている場合、FSEvents モードは tracked でもハードコード除外でアップロードしないが FP 拡張は上げ直す（既存 entry の上書きのみ = 漏洩面の拡大ほぼゼロ）。(b) `ManifestIgnoreCache` の全バイト SHA-256 検証は `.syncignore` の実体サイズ分ストリームする — 異常に巨大な `.syncignore` が manifest に載ると拡張が世代ごとに全量 DL（アプリ側はローカル読みの 256KB 打ち切りで済む）。`entry.size` の早期ガードを足す余地はあるが現実的にほぼ起きない。(c) contentType が nil の symlink は `ExcludedFromSync` 温存経路に乗らずファイル扱い → `NoFollowFileReader` の ELOOP で拒否 → 一時エラー再試行ループ（S3 に上がることはなく安全側・多層防御は機能）。(d) `ManifestIgnoreCache` のキャッシュ確定は「最後に要求された anchor が勝つ」— 新世代 B の in-flight 中にさらに旧世代 A' が来る発生順では B が非キャッシュのまま終わり得る（次の B 要求が再構築 1 回・fetch ゼロ・正しさに影響なし。再レビューで確認・対応不要）。）→ 5-4 rename/reparent（**✅ 2026-07-11 実装 + 実機受け入れ済み・Phase 5 の書込系はこれで全対応**: `S3Client.copyObject` 新設（versionId 固定・SSE-S3 明示・最新版フォールバック禁止 = 宣言 sha と実体の乖離防止・5 GiB 事前拒否）+ `ManifestUpdater.moveFileEntries`（二相シャードバッチ RMW = 全 add 完了 → remove 開始・中間状態は常に両存側・dest 衝突 = FilenameCollision バウンス・source 先行 = 一時エラーで base 追いつき後に自己回復）。**PoC 最大の未知点 = modifyItem 応答での id 変更（rebind）は fileproviderd が受理**（SDK の merge 機構・materialized 温存・bounce ゼロ・実機確定 2026-07-09 = フォールバック不要）。**実機で発見・修正した設計不備 2 件**: ① 5-3 の「マニフェスト外 dir id へ無条件に合成 dir を返す」は dir move の reconcile 照会で旧 dir を空フォルダとして復活させる → 合成 dir の温存を **`PersistedPathSet`（仮想フォルダレジストリ・App Group Caches・bucket キー・読込時再検証・上限 1000）** 登録済みパスに限定して解消。② 除外名への改名で先にマニフェストから entry を除去すると dataless item が materialize できない殻になる（SDK は「内容 DL → deleteItem」の順で後始末する契約）→ **後始末予約方式**へ修正 = ExcludedFromSync 時に path を予約登録し、システムの後始末 deleteItem（**baseVersion が sha 形でない**ことを実機観測 = ローカル保留変更の版スタンプ）を「ツリー現行 sha ベースの RMW ガード付き削除」として受理。**実機で発見・修正した追加不備 2 件（2026-07-11）**: ③ rebind item への次操作は baseVersion.contentVersion がローカル版スタンプに差し替わる（sha 形でない）→ 削除は拒否 → 復元ループ・move は baseUnknown で恒久リトライループ・編集は base nil → 全編集が競合コピー化、が全滅する。対処 = **metadataVersion フォールバック**（`FileProviderWritePolicy.baseSha(contentVersion:metadataVersion:)` — file item の metadataVersion == sha 発行は load-bearing）+ **ファイル move の remove ベースをツリー現行 sha へ変更**（dir move と同方式・move は同一内容 add と対のためデータ損失は構造的に不能）。④ 規約外エラードメイン（SyncError 等）の素通しで fileproviderd が CRIT fault → `wrapForCompletion`（NSXPCConnectionReplyInvalid + underlying）を全 catch に適用。受け入れ = ファイル rename（ターミナル/Finder）・reparent（mv/ドラッグ）・dir rename（旧 dir 非復活）・除外名 rename（予約 → 受理 → 温存・非復元）・仮想フォルダ rename（レジストリ追従）・**rebind 後の削除/再 move/編集の正常化**・全伝播・sync_log エラー 0。**PR #60 レビューの記録 2 件（対応不要の残余/既知の制限）**: (e) 除外後始末予約の残留（後始末 deleteItem が発行されないままドメイン作り直し等）は、読み替えを **baseSha 復元不能（nil）時に限定**することで「有効な base を運ぶ正当な deleteItem のガードを弱めない」形に縮小済み — 残るのは「残留予約 + base 不明 delete」の重なりのみ（発生極小・版履歴 90 日で回復可）。(f) **5 GiB 超 entry の rename は恒久保留になる**（copyEntry の事前拒否 → fileproviderd が一時エラーとして再試行し続ける。アップロード上限を無制限設定にした場合のみ到達可・UploadPartCopy は実需が出るまで据え置き）。版履歴上の見え方は `docs/02`、設計詳細は `docs/08`「rename / reparent」節）。移行方針は既存 FSEvents モードを残して File Provider を **opt-in 並走**（未ソークの新モードが既存バックアップ経路を汚さない）。**並走 UI の本実装化 完了（2026-07-12）**: Phase 5 完了を受けて PoC 世代の UI/命名を正式化 — 設定画面の FP セクションから experimental / PoC 表記を除去し説明文を双方向同期の実態（FP 側の書込は S3 へ直接同期・無効化はレプリカ削除のみ）へ是正、`FileProviderPoC` → `FileProviderController` リネーム、ドメイン identifier `"poc"` → `"main"`（ユーザ確定・`migrateStaleDomainsIfNeeded` が bootstrap で旧 identifier ドメインを検出したら自動作り直し = 「有効化済み」意図を引き継ぐ。PR #61 レビューで堅牢化: stale は per-domain `remove` = 共存する現行レプリカを巻き込まない / remove 前に pending フラグ = 「remove 成功 → add 失敗」でも次回起動が add を再開・意図喪失窓を閉鎖 / 自動移行は旧ドメインの S3 未到達保留書込を破棄する点を docs/08 に記録）。**PR #61 再レビューの記録 2 件（対応不要・発生条件極小）**: (a) 移行 in-flight 中の手動 Disable との競合 — migrate の `domains()` 読取り〜フラグ set のサブ秒窓に Disable が完了すると、フラグ set が消去を追い越し resume が明示的な無効化に反して再有効化し得る（stale 存在時の一度きり・再度 Disable で確定）。(b) factoryReset で `disable()` 自体が失敗した場合の pending フラグ残置 — その場合はドメインも残っている（`removeAllDomains` 失敗）ので挙動として整合・`make reset` は group container ごと消すため届く。**実機受け入れ完了（2026-07-13・dev バケット・全項目パス）**: 旧 `"poc"` 有効状態からの自動移行（`Migrated stale…` ログ・レプリカ作り直し・旧 id ゾンビなし・fileproviderd で `poc` 除去 → `main` 追加を確認）/ pending フラグ経路（Disable → フラグ手動セット → 再起動で `Resumed…(add completed)` = add 再開・フラグ掃除）/ Enable・Disable 往復 / 定常起動 no-op / 設定画面文言 ja・en / 書込回帰（作成・編集・rename・**rebind 後削除の非復元** = metadataVersion フォールバック回帰・全伝播・sync_log エラー 0）/ factoryReset でのドメイン・設定・DB 全消去。受け入れ知見 = 自動移行直後の Finder サイドバー項目の取りこぼし（`killall Finder` で復帰・docs/08 記録）。詳細は `docs/08`「並走 UI の本実装化」節。**FP 一本化プラン確定（2026-07-18・ユーザ承認）**: 既定化判断を超えて **FP-only 稼働モードへの切替**を決定（2 台 soak 当面不可 → 1 台加速 soak を代替ゲートに。FSEvents コードは温存・可逆。撤去は FP-only 無事故実績 + 2 台 soak 後の将来段階）。**Track A（切替前の前提整備 = #69 修正 PR #71 / #67 修正 PR #72 / churn 整備 PR #73）完了 2026-07-21**。**M5 の残（順序更新 2026-07-22・切替前 soak ゲート撤廃 = 上方 #40 節参照）= ① Track B = FP-only 稼働モード実装（`ConfigStore.syncMode` + `RemoteChangeSignaler`〈`.tide/index.json` の HEAD ETag 比較・**DB/shard_state 非接触** = folderSync 復帰時の増分検出を守る〉+ S3 内復元〈`S3RestoreService` = tmp DL → 現行版 PUT → `ManifestUpdater` 合流・切替前に実装 = ユーザ確定〉+ UI 縮退 + soak-check --fp-only。モード切替は FP ドメイン非破壊 = 保留書込を破棄しない。**B-0 = `syncMode` + bootstrap 分岐 + `RemoteChangeSignaler` 実装済み（PR #75 マージ済み）・B-1 = モード切替 UI + fpOnly 表示縮退 実装済み、いずれも 2026-07-22**〈`docs/08`「FP-only 稼働モード B-0 / B-1」節。モード適用は次回起動から = ユーザ確定・fpOnly は DB を開かず凍結温存・ポップオーバーは fpOnly 専用表示（Starting… 恒久表示の解消 = PR #75 レビュー低 1）〉・**B-2 = S3 内復元 実装済み 2026-07-23（PR #77 マージ済み）・実機受け入れ済み 2026-07-24 全項目パス**〈`S3RestoreService` = tmp DL → 現行版 PUT → `ManifestUpdater` 合流・entry mtime = 復元時刻 = now・現行と同一 sha は no-op（版チャーン防止）・競合は `decideUpload` → `uploadConflict` で安全中断。UI = fpOnly でも Version History を復権（パス一覧はマニフェスト読み = `ManifestSnapshotLoader`・版列挙/削除済み一覧は元々 S3 直参照・復元だけ S3 内復元へ分岐。Sync Activity は DB 由来のため engine のみ）。**受け入れで B-1 起源のバグ 2 件を発見・修正**（`getUserVisibleURL` の security scope 欠落 = Open in Finder が LS 拒否 / fpOnly のメニューバーアイコン恒久「？＋波」→ `fpOnlyHeadline` 新設）+ **soak-check が実 DRIFT（シャード 79 の stale index 宣言・2026-07-22 churn 期由来の既存事象）を初検出 → heal ファイル方式で治癒**。詳細 = `docs/08`「FP-only 稼働モード B-2」節（受け入れ・インシデント記録含む）・`security/README.md` M4 復元レビュー節の追記〉・**B-3 = soak-check --fp-only 実装済み 2026-07-24**〈突合面を S3 側（index↔shards 構造整合 / マニフェスト↔実体）へ縮退・DB 凍結見張り（`db.sqlite`/`-wal` の mtime 前進 WARN・保存モード fpOnly 時のみ武装）・突合ガード（保存モード fpOnly なのにフラグ無し = exit 2 で偽 DRIFT の cron 誤発報を構造的に防ぐ・予行 = フラグ有り × folderSync は WARN 続行）・`make soak-check-fp` / `soak-watch-fp` 新設・tmp 残骸検出へ `s3restore-*.part` 追加（両モード共通）。詳細 = `docs/08`「FP-only 稼働モード B-3」節〉= **Track B 全実装完了**）→ ② 切替ランブック実施（**✅ 実施済み 2026-07-25 全項目パス** = B-1 持ち越し 2 項目〈ja/en 文言・FP ドメイン無効時の橙警告〉込み・書込スモーク往復 OK・実施記録 = `docs/08` B-4 節。Keep Downloaded 運用 = 重要ファイル投入後にルートを「ダウンロードを保持」はゲート通過後に適用）→ ③ 切替後ライブ soak（**開始 2026-07-25・進行中** = `soak-watch-fp` 常駐・persistent DRIFT ゼロの実績を事後ゲートに。**観察項目に「非ピン実体化ファイルがディスク圧迫時に OS に自動 evict されるか」を含める**（未検証・Keep Downloaded 運用の要否根拠）。重要ファイル投入はその後）**。**FP-only 期間の運用 UI バックログ（2026-07-23 方針検討で追記・切替の前提ではない）**: fpOnly では Sync Activity / エラー履歴が縮退する（DB 非接触のため）— 将来、拡張側イベントを App Group 共有ストアへ軽量ログして FP 版 Sync Activity を復権する案を据え置き（folderSync の運用 UI の「良いとこどり」吸収先・**Issue #83 で追跡** = 2026-07-25 登録 → ✅ **実装済み 2026-07-26（PR #90）** = 拡張イベント（書込 / materialize 成功 / エラー / 除外・拒否 = info）を `FPEventLog`（App Group Caches の追記型 JSONL・2MB × 現行+1 世代・書き手 = 拡張のみ）へ記録し、既存 Sync Activity ウィンドウのソース差替（fpOnly = 共有ストア / folderSync = 従来 DB）で表示・`SyncLogEventType.move` 新設・詳細 = `docs/08`「FP 版 Sync Activity」節 / security L19）→ ✅ **実機受け入れ済み 2026-07-26 全項目パス**（導線 / 書込系 / materialize / 除外 / フィルタ・ページング〈245+ 件で Load more 実地〉/ モード切替往復〈folderSync = DB ソース・Moves チップ非表示・fpOnly 復帰でイベント温存〉/ 保持 = 構造確認〈`make reset` は group container ごと削除・実施は省略〉。**受け入れ中の知見 3 件**: ① 100 ファイル一斉作成 + 個別削除のバーストで index.json CAS（`ManifestUpdater` の条件付き更新・5 回上限）が競合枯渇 — 作成側 20 件は fileproviderd 再試行で全量自己回復・削除側 44 件は **shard 書込成功 × index 更新失敗の部分完了**で「孤児オブジェクト + stale index 宣言」化（マニフェスト・レプリカ整合は無傷 = 以後の再試行は alreadyGone 収束で無音ドレイン）。恒久対処（バースト時の index 更新競合緩和）は **Issue #91 で追跡**（2026-07-26 起票）→ **同日実装済み・**PR #92 マージ済み**（2026-07-26・レビュー 2 巡 LGTM・②+③+① 複合・ユーザ確定）**: ① CAS リトライのポリシー化（指数バックオフ + ±25% ジッタ・shard 5 回/上限 1.6s・index 8 回/上限 2s に分離 = `ConditionalRetryPolicy`）② index 更新のプロセス内コアレス（`IndexUpdateCoalescer` actor・flush in-flight 中の transform を 1 回の putIndex に畳む =「shard+index 双方確定時のみ発火」の確定点は不変）③ 部分完了の孤児根絶（シャード確定後の index 失敗 = `indexUpdateFailedAfterCommit` → 削除系は `.removedIndexStale` outcome で除去確定パスを返し、FP 拡張が delete marker を発行**してから**エラー返却 = 孤児クラス根絶・stale index 治癒は再試行の突合修復に委ねる〔治癒ドライバ維持側・ユーザ確定〕）。詳細 = `docs/08`「バースト RMW 競合の恒久対処」節・`docs/02`「リトライポリシー」。案④（能動的自己治癒）は ②③ で発生源が細るため発生頻度を見て判断 = 据え置き。**実機受け入れ済み（2026-07-27・全項目パス）**: #83 同型バースト（レプリカへ 100 ファイル一斉作成 → per-file 個別削除 ×100）で作成・削除とも **30 秒以内に全量収束・枯渇ゼロ**（旧実測: 作成 20 件枯渇・削除 44 件部分完了 → いずれも再発なし）。`soak-check-fp` はベースライン（329/329）→ 作成後（429/429）→ 削除後（329/329）の全時点で warn 0 / info 0 = 孤児・stale index とも非発生。Sync Activity は create/delete 各 100 件を記録（目視確認）。観測エラーは削除直後の `item(for:) noSuchItem` 2 件のみ（削除済み item への照会 = 正常応答・実害なし）。③ の部分完了経路（`.removedIndexStale` + marker 発行）は本番では非発火 = ② がプロセス内競合自体を畳んだためで、経路の正しさはユニットテスト（`ManifestUpdaterTests` #91 節）の回帰固定が担保。② fileproviderd のアイテム単位リトライ backoff は killall・Finder ブラウズ・新規操作でも即時再駆動されない（新規操作は健全に処理される = キュー全体は生存）。③ `soak-check-fp` が孤児 44 件 + stale index（シャード 44/55）を実地検出 = B-3 検出面の実証。治癒 = 孤児は delete marker 手動発行（アプリの `emitDeleteMarker` と同一動作）・stale index は `docs/08` B-2 記載の同シャード書込手順を FP レプリカ経由で実施 → **fp-only 整合 OK（warn 0 / info 0）**）。**TLS 自己修復チェックのノイズ床（2026-07-25 起票 = PR #80 レビュー任意提案・Issue #81）**: 毎起動の `enforceTLSBucketPolicy on launch failed (non-fatal)` は「dev-tide にポリシー適用済み × アプリ IAM に `s3:GetBucketPolicy` 権限なし」の判別不能失敗（実害なし・`docs/08` B-4 節）だが、`.error` レベルの恒常発生はノイズ床を上げ実障害ログの埋没・エラー慣れを招く。恒久対処候補 = ① IAM 資格情報へ `s3:GetBucketPolicy` を付与して自己修復チェックを機能させる / ② 権限不足由来の失敗を判別して info/notice へ降格。✅ **解消済み（2026-07-25・案 ②）**: `getBucketPolicy` の AccessDenied は `TLSPolicyStatus.checkDenied` として返し、起動時/セットアップ時の呼び出し側は `.notice` へ降格（揮発しない既定レベル = soak 事後調査で追える）。`putBucketPolicy` 到達後の AccessDenied は「ポリシー不在を確認したのに直せない」実ドリフトなので従来どおり throw → `.error` 維持。案 ① は任意のインフラ側強化として引き続き可。**運用系タスクの Issue 登録（2026-07-25）**: 上記 2 件に加え、fpOnly × FP 拡張無効の検出（PR #78 記録 (a) の格上げ = 拡張 OFF は soak-check にも映らない盲点）= **Issue #82**（✅ **解消済み 2026-07-25** = `RemoteChangeSignaler` が HEAD と同契機で `isEnabled()` を併観測 → `fpDomainDisabled` をメニューバーアイコンへ合成（`MenuBarPresentation` 専用 case 化 = PR #78 記録 (b) の空文字センチネルも同時廃止）・復帰エッジは catch-up signal で見逃し窓を閉鎖・詳細 = `docs/08` B-2 節の PR #78 記録の項）・soak-watch の launchd 常駐化（任意強化・再起動後の観測空白防止）= **Issue #84**（✅ **解消済み 2026-07-25** = 標準運用へ格上げ〈ユーザ確定〉・`make soak-agent-install` で LaunchAgent 常駐 = 再起動後も自動再開・モード切替後は `make soak-agent-restart`・ターミナル常駐は代替に降格。詳細 = `docs/08` B-4 節 / `tools/soak/README.md`）。**Phase 1 の留意（PR #48 レビュー指摘2）**: public 化で汎用名（`ISO8601` / `ManifestJSON` / `TransferProgressReporter` 等）がモジュール外公開になった。Phase 3 で `TideFileProvider.appex` が `import TideCore` する前に、名前衝突を避けるため `TideISO8601` 等へのリネームを検討する（今回は無害のため未対応）。**evict 解放（Issue #105・2026-08-12 実装 = PR #107・✅ 同日実機受け入れ全項目パス）**: `.allowsEvicting` を file + dir（root 除く・ユーザ確定）へ付与 =「ダウンロードを削除」（オンラインのみ化・Keep Downloaded〈#40 残フェーズ〉の対向操作）。受け入れで確定: 除外温存分/仮想フォルダは dir evict でダエモンが正しくスキップ（dir 付与維持）・追加コールバック不要・evict capability はダエモンが実体化状態でマスク表示・Finder のフォルダメニューは全実体化時のみ evict を出す・#104 epoch 機構の実地初回も全ログ点確認。詳細 = `docs/08`「evict 解放」節。

オンラインのみ実体・ローカルは参照（プレースホルダ）にし、ファイルを開いた瞬間に実体を取得（materialize）する Dropbox / Google Drive 風の挙動。ユーザ要望（「オンラインのみ実態を保存、ローカルは参照のみ」）に対する実現性調査の結論を記録する。**0.2.0 では実装しない。**

- **唯一の正規手段は Apple の File Provider フレームワーク**（`NSFileProviderReplicatedExtension`）。Dropbox / Google Drive / OneDrive が旧 kernel extension 方式から移行した先で、これ以外に dataset を dataless プレースホルダ化する公開 API は無い。
- **現アーキからの作り替えで規模は M1〜M4 全体に匹敵**。今は「普通のユーザフォルダを FSEvents 監視 + フルスキャン + アップロードキュー」。File Provider では OS が管理する**ドメイン**（同期先が `~/Library/CloudStorage/<provider>` に移る）になり、列挙(`enumerator`)・開封時の実体取得(`fetchContents` = materialize)・ローカル変更(`createItem`/`modifyItem`/`deleteItem`)・容量逼迫時の eviction（実体→プレースホルダに戻す）を **OS のコールバックが駆動**する。現在の FSEvents + スキャン + キューの大半は拡張の裏に作り直し。
- **新しい App Extension ターゲットが要り、拡張は別プロセスでサンドボックス必須＝L1（App Sandbox）と密結合**。同期コア（`S3Client` / `Manifest` / `LocalDatabase`）を拡張プロセスから呼べる形に再編が必要。**L1 の security-scoped bookmark 対応もこの版で一度に行う**（arbitrary-folder モデルのまま 0.2.0 で先行サンドボックス化すると、ドメインへ移る本版で作り直しになるため＝二度手間回避。L1 / H3 を 0.2.0 から外した理由）。
- **最小プロトタイプ**＝ドメイン登録 + `enumerator` + `fetchContents` で実現性を確認してから本実装に入る段取り。

### FP の実体化連動バッジ（Finder デコレーション・2026-07-12 試作 → 撤去 → ✅ 実装 2026-07-14・✅ 実機受け入れ 2026-07-15 = Issue #65）

Google Drive 風の「同期済みチェックバッジ」を試作した（`NSExtension` 配下の `NSFileProviderDecorations` +
`FileProviderItem` の `NSFileProviderItemDecorating` 準拠・システム提供 UTI
`com.apple.icon-decoration.badge.checkmark` が利用可能なことを lsregister で実測）。しかし
**静的バッジ（全ファイル常時表示）は dataless のファイルにも付き「ローカルに実体がある」と誤読される**
UX 問題があり撤去（ユーザ判断・Google のチェックは「ピン留め = プロバイダ自身が管理する状態」だから
正確に出し分けられるという構造差）。

**✅ 「実体化されているときだけチェック」で再実装（2026-07-14・Issue #65）**。当初設計の工事 3 点
（①実体化追跡 = `enumeratorForMaterializedItems` + `materializedItemsDidChange` + `PersistedPathSet`
3 本目 ②metadataVersion の複合符号化 = `<sha>|m`・`baseSha` のサフィックス剥がし + 後方互換
③enumerateChanges への実体化差分オーバーレイ = working set 単一報告点・eventual）をそのまま実施し、
ユーザ確定 2 点を追加 — **対象はディレクトリにも**（チェック基準 = 配下 1 ファイル以上かつ全実体化・
空/仮想フォルダは対象外）/ **レジストリ上限は init 注入化してバッジ用のみ 10,000**（#141 で 100,000 へ引き上げ）。
設計詳細は `docs/08`「FP 実体化連動バッジ」節。
バッジ Label の未ローカライズ（Info.plist 値 = en「Downloaded」固定）は残 nit として記録。

**✅ 実機受け入れ完了（2026-07-15・dev バケット・全項目パス）**。設計の最大前提（ファイル単位の
materialize / evict が OS の実体化セット = `enumeratorForMaterializedItems` に現れるか — SDK ヘッダは
dir 中心の記述）は**実機で成立を確認**。ほか、点灯/消灯・dir 集計（一部実体化ではチェックなし・
全実体化で点灯・dataless 到着で消灯）・ツリー変化だけの dir 反転（origin ツリー基準 changedPaths =
PR #66 レビュー指摘 1 の回帰・両方向）・rebind 回帰（rename 後の削除が復元されない = `|m` サフィックス
剥がしの実機裏付け）・rename/move 直後のちらつきゼロ（90 秒監視・観察依頼は手当て不要で確定）・
拡張 kill / Mac 再起動でのバッジ維持・ドメイン作り直しでの全消灯・factoryReset での永続ファイル削除・
受け入れ全期間 sync_log エラー 0（DB は factoryReset で消滅のため OS ログ代替 = 予期しないエラーなし）
を確認。**受け入れで得た知見 4 件**:

1. **Finder のプレビューペイン表示中は「ダウンロードを削除」（evict）が失敗する** — 選択時に
   プレビューがファイルを掴み、fileproviderd の `APFSIOC_PURGE_SINGLE_FILE` が EBUSY
   （「リソースを使用中」）。リスト表示 + プレビュー非表示（Cmd-Shift-P）なら成功。OS 挙動で
   Tide のバグではない。
2. **dir move では配下ファイルの実体化そのものが失われる（dataless 化）** — パスベース item id
   （Phase 5-4）の帰結で、fileproviderd が配下を旧 id 削除 + 新 id 作成として扱うため。バッジは
   実状態を正しく反映して消灯（誤点灯なし・badge-only 反復チャーンなし）。データロスなし
   （S3 から再取得可能）。対比: 単一ファイルの rename/reparent は modifyItem の id rebind で
   実体化ごと維持される。
3. **dir move をアプリ側が pull すると移動元の空 dir が syncRoot に残置される** — マニフェストに
   dir エントリが無く pull は空 dir を掃除しないため（5-3 受け入れの「削除伝播後の空ディレクトリ殻」
   と同根の既存挙動・#66 起因ではない・データロスなし）。**Issue #67 ✅ 解消済み（2026-07-18）**:
   `Downloader.applyRemoteDeletion` の `.deleteLocal` 成功後に `removeEmptyAncestors` が削除 path の
   祖先だけを `rmdir(2)` で浅い方向へ掃除（空でなければ ENOTEMPTY で打ち切り＝ユーザの空 dir を
   巻き込まない・`.DS_Store` 単独残置は一緒に削除 = ユーザ確定・`.tide` 対象外・symlink 非追従・
   syncRoot 不達）。回帰は `RemoteDeletionTests` の掃除節。詳細 = `docs/08`「リモート削除の取り扱い」。
4. **ドメイン作り直し直後の stale reported は約 0.3 秒の過渡を経て自己修復する** — 前レプリカの
   `fileprovider-materialized.json` 残置分が新レプリカ初回 insert 時に deco 付きで載るが、直後の
   badge-only update（live vs reported 差分）が deco を除去（fileproviderd スナップショット変異ログ
   `diffs:itemDecoration` で確認・固着なし＝設計どおりの eventual 収束）。
   **後日訂正（2026-08-12 = Issue #104）**: この自己修復は**消灯方向のみ**だった。stale reported に
   載るパスは再実体化すると live と reported の両方に現れ = 差分に出ず、バッジ ON が新レプリカへ
   一度も配信されない**永久不点灯**で固着する（#97 受け入れの複数回作り直しで顕在化）。
   ✅ **恒久対処済み** = ドメイン epoch リセット（アプリがドメイン除去のたびに epoch を進め、
   レジストリ（当時 3 本・#120 で 4 本・#138 で 5 本・#163 で 7 本）は epoch 不一致で読込時全体破棄。詳細 = `docs/08`「FP レジストリのドメイン
   epoch リセット」節）。

### 除外名への改名の後片付けが来ない（2026-10-27 発見・同日 実機で再現 = Issue #138）

**症状**: FP レプリカで作成して実体化した直後のファイルを除外される名前（例 `Test136.Key`・小文字の `.key` でも同じ）へ改名すると、後片付けの deleteItem が来ず、S3 に旧版が残る。fileproviderd は `update-item(propagated:<f:旧 path>) why:itemChangedRemotely` を `itemNotFound(… structuralVersionMismatch(root/<新名>, expected: root/<旧名>))` で失敗し続け、間隔を広げながら再試行が止まらない。機密網の名前への改名なら秘密の可能性があるファイルが S3 に残り続ける（`security/low.md` L17）。

**原因（実機で確定）**: ローカルの改名から後片付けの deleteItem までの間に、拡張が旧 item の版が変わった `didUpdate` を送ると、fileproviderd はそれをリモートの変更として取り込み、ディスクを旧名に戻そうとして失敗し続ける。送り手は問わない（Issue 本文のケース = 予約後のバッジ点灯の badge-only 配信 / 再現のケース = 自分のアップロードを配るマニフェスト差分）。作成直後に踏みやすいのは、実体化バッジがちらついていたため — 返却 item は無条件に `|m` 付きで、直後の差分配信が `|m` なしで再送していた。再現時は報告済みレジストリが上限 10,000 件に達しており、パス昇順で上限の外のファイルは報告に入らないのに返却 item だけ `|m` 付きだった（上限そのものは #141 = 2026-11-01 に 100,000 へ引き上げて解消・PR #161）。

**✅ 対処（2026-10-27）**: ① 返却 item のフラグを差分配信と揃える（`fitsReport` + 返却分の台帳 `ReturnLedger`）。② 後片付けを予約した path のバッジを伝え済みのまま凍結する（`pinnedReport`・凍結した分は上限より優先して残す）。フォルダを除外名へ改名したときは旧フォルダの path を予約し、配下のファイルもまとめて凍結する（PR #142 レビューで追加）。フォルダの予約はファイルの後片付け予約（受理根拠）と別の集合（凍結予約）に分け、後片付けの削除の完了に加えて、断ったときも外す（PR #142 レビューの注記と PR #143 レビューへの対応）。同じ名前のフォルダを作り直しても凍結は外さない — 後片付けが永久に来なければ、作り直したフォルダの配下のバッジはドメインを作り直すまで凍結されたまま（表示だけの問題・据え置き）。詳細 = `docs/08`「FP 実体化連動バッジ」節の「返却 item と差分配信の版を揃える」と「除外名への改名」節。

**実機で確認（2026-10-27）**: 再現と同じ手順（作成 → アップロードを配る `enumerateChanges: 1 updated` の直後に `.key` へ改名）で 2 通り試し、どちらも改名から約 1.3 秒で後片付けの `delete-item`（`why:itemIgnored`）が届いた。上限の内側の名前（`A138.txt`）は返却 item が `<sha>|m` のまま、上限の外側の名前（`Repro138c.txt`）は `<sha>` のままで、作成直後に版が変わる再送は出なかった。マニフェストから消え、S3 は削除マーカーが最新・`.key` は未アップロード。`make soak-check-fp` は整合 OK（manifest 11666 / s3 11666）。`structuralVersionMismatch` は 2 通りとも 1 回ずつ出たが、fileproviderd 自身の `evictionUrgency` 更新によるもので、直後に `delete-item` へ進んだ（再試行は続かない）。

**実機で確認・フォルダの凍結予約（2026-10-28・PR #143 のマージ後 c465e8f）**: 3 通り試し、すべて期待どおり。どれもマニフェストから消え、S3 は削除マーカーが最新・除外名の側は未アップロード。`make soak-check-fp` は整合 OK（manifest 11666 / s3 11666）。
- フォルダを除外名へ改名（`T143/F/a.txt` を上げてから `F` → `.ssh`）: 凍結予約（`fileprovider-dir-cleanup-freezes.json`）に `T143/F` だけが入り、後片付け予約（`fileprovider-exclusion-cleanups.json`）は空のまま。後片付けの `delete-item`（dir・`why:itemIgnored`）は改名から約 75 秒後に届き、`deleteItem(dir): removed 1 files` のあと凍結予約は空に戻った。
- ファイルを改名した直後に同じ名前のフォルダを作る（`S143` → `S143.key` の直後に `mkdir S143` = PR #143 レビュー指摘 1 の手順）: `mkdir` のあとも後片付け予約に `T143/S143` が残り、約 56 秒後に後片付けの `delete-item`（file）が受理された。作ったフォルダの create-item はそのあとに通った。`structuralVersionMismatch` は 1 回だけ出たが、前日と同じく fileproviderd 自身の `evictionUrgency` 更新によるもので、その間に拡張は差分を配っていない。
- フォルダを除外名へ改名した直後に同じ名前で作り直す（`G` → `.aws` の直後に `mkdir G` = 同 指摘 2）: 作り直したあとも凍結予約に `T143/G` が残り、約 8 秒後の後片付けの `deleteItem(dir)` で外れた。作り直したフォルダの create-item はそのあとに通った。

後片付けまでの時間（約 75 秒・約 56 秒・約 8 秒）の大半は、fileproviderd が後片付けの前に内容を取り込む `materialize-ignored-item`（background の優先度）の待ち。1 つ目は fileproviderd が入れ替わった直後で、既存の除外フォルダの再処理（`ignore-children`）と重なっていた。3 つの差の理由は確かめていない（フォルダの 2 つは、配下のファイルがどちらも 1 件）。後片付けの削除を断る経路（`.rejected` / `.notEmpty`）は、他の端末の変更が要るため試していない。確認中に気づいた別件（作り直した空フォルダのローカルの更新日時が 1970-01-01 になる）は、Issue #144 で追う。

**据え置き（残る窓）**: ① ローカルの改名から modifyItem が予約するまで（実測約 0.15 秒）にバッジの差分配信が入る場合。② 他の端末が同じ時間帯にその file を変え、マニフェストの差分が旧 item を再通知する場合。③ 返却 item を fileproviderd が取り込む前に始まった観測が、その item を含まないまま反映された場合（台帳は返した時点までに始まった観測の数で確認済みにするため）。④ move・削除の前に始まった観測が、そのあとに反映された場合（移動先が live から消える）。③ と ④ は次の観測で戻るちらつきだが、改名の直前に重なれば同じ詰まりになりうる（PR #142 レビュー指摘 5・6。取り込みの時点を拡張から知る手段がなく、据え置き）。どれも起きれば同じ詰まりになる。抜け出す手段は 2 手だけ試した: `fileproviderctl check`（読み取り専用）では詰まった item が `item_throttled_side_b` として出る / ローカルのファイルへの `touch` は効かない（mtime の変更は modifyItem に届いて受理されるが、旧名へ戻す処理は残る）。**ローカルの改名後のファイルを削除すると、fileproviderd が旧 item の deleteItem を送って数秒で収束する**（Issue のコメント・再現の両方で確認）。`fileproviderctl repair` はドメイン全体の DB に手を入れるため未検証。拡張側から抜け出させる手段（`reimportItems` 等）は未調査。

### rename 後に fileproviderd の版スタンプが stale 固着する（2026-07-31 発見・実験で全容確定 = Issue #93）

**現状（2026-10-31）**: 自動治癒（拡張からの `reimportItems`）は #151 で取り除いた（1 件の item への再取り込みで fileproviderd が拡張のセッションを見限り、処理中の書込の返事が届かなくなるため）。症状（表示だけ）は戻り、次に編集するか開くと治る。`docs/08`「rename 後の版スタンプ自動治癒」。

fpOnly 運用中、rename したファイルに実体化チェックバッジ（#65）と Finder のクラウドアイコンが**併存**する
事象をユーザが発見。実機実験（新規ファイルでの再現 + 治癒トリガー総当たり）で全容を確定した。

- **症状**: `fileproviderctl evaluate` で `isMostRecentVersionDownloaded = 0` / `isDownloading = 1` が固着。
  versionIdentifier がダエモン合成の `NSFileProviderEm…` ラッパー形式（118 バイト）のまま
  （正常 = 拡張申告の生 sha256 hex 64 バイト）。ラッパー内の sha はローカル実体の sha と一致 =
  **「クラウドに新しい版」は実在しない**（同じ版の 2 表記をダエモンが不透明比較して食い違うだけ）。
- **再現条件**: **settle 済み**（アップロード完了・生 sha 刻印済み）ファイルの rename / reparent で**毎回**
  発生（実験 2/2 + 実運用 2 件）。作成直後の rename は fileproviderd が最終名で createItem を送るため
  rebind 自体が起きず無事。機序 = パス埋め込み id（`f:<path>`）→ rename = modifyItem の id rebind →
  **fileproviderd が rebind 時にローカル内容の版スタンプを再刻印しない**（OS 側挙動）。
  放置 2 日 + Finder ブラウズ + working set signal では治らない。
- **実害なし（表示のみ）**: 固着中も内容変更は正常に同期・競合化しない（`hasUnresolvedConflicts = 0`）・
  データ無傷を実機確認。
- **治癒（実証済みランブック）**: **内容の modifyItem 往復が走ると治る**（同一バイト書き戻しで実証 =
  内容・sha 不変のまま治癒。往復直後にダエモンが fetchContents して生 sha を再刻印）。ユーザ操作なら
  「開いて保存し直す」だけ（次の通常編集でも自然治癒）。**touch（mtime のみ）はダエモンに握りつぶされ
  拡張へ届かず治らない**。
- **恒久対処 = ① move 後の自動治癒トリガーを実装・実機受け入れ済み（2026-08-25・全項目パス）**: 原案の「アプリが FPEventLog の
  move イベント契機で誘発」ではなく、**拡張の自己ヒール**（modifyItem の move 成功直後に拡張自身が
  `reimportItems(below:)` → ダエモンの createItem(mayAlreadyExist) 問い直しに同一 sha ファストパス
  （S3 非接触）で生 sha 版 item を返し帳簿再構築）へ設計変更（ユーザ確定 2026-08-25 — 拡張が move
  完了点と自己 signal パターンを既に持ち、監視インフラ新設が不要）。**原案第一候補の
  `requestDownloadForItem` は否定的実証で不成立**（実体化済み item へは acknowledge のみで
  fetchContents 不発 = no-op 扱い・実機確定）。対象 = 実体化済みファイルのみ（file + dir move
  両対応）。詳細 = `docs/08`「rename 後の版スタンプ自動治癒」節。② 参考 = 安定 id 化（rename を
  rebind にしない構造対処・大工事）は引き続き据え置き。

### 除外アイテムの再送嵐で新規書込が数十分〜数時間遅れる（2026-09-19 起票 = Issue #120 → 対処実装 2026-10-16）

- **症状**: 書込スモークが S3 到達まで 52 分遅延（#118 受け入れ時）。fileproviderd が除外済みアイテムへ
  createItem を大量に再送し、その後ろに新規書込が並んでいた。
- **調査結果（2026-10-16・記録 = Issue #120 のコメント）**: きっかけは**拡張バイナリの更新**（コード変更なしの
  再署名でも発火）。再送対象は「ローカルのみ」の生存除外アイテム全件で、送り方は fileproviderd 側のペース
  （拡張は律速でない）= 拡張のコールドスタート短縮（スナップショット永続キャッシュ案）は効かないので不採用。
  効くのは除外アイテムの件数を減らすことだけ。フォルダ単位で除外すれば配下は 1 件に畳まれる（実機確認）。
- **対処（方針 A・ユーザ確定 2026-10-16）**: ユーザ `.syncignore` もフォルダそのものに一致すれば、安全条件
  （`!` 無し・配下に追跡済みなし）つきでフォルダ単位に除外する。既存分は一度だけ `touch` で畳む。
  実装の詳細 = `docs/08`「ユーザ `.syncignore` のフォルダ単位除外」節。ドメイン作り直しは**不可**
  （除外されてローカルにしか無いファイル〈`.env` 等〉を消す危険）。#140 では作り直しが避けられず、そのファイルを
  先に退避する手順で作り直した（`docs/08`「パッケージ」節の切り替え）。
- **実機受け入れ（2026-10-16・全項目パス）**: ① 新規フォルダはフォルダ 1 件で除外 ② 既存分は `touch` で
  畳めた（29 フォルダ・約 6.5 万件 → 「ローカルのみ」58 件・S3 非接触・`soak-check-fp` OK）③ 畳んだ後の
  再ビルドで、除外の再送は約 8.5 万件・約 88 分 → **58 件・1 分以内**、新規書込の遅れは約 86 分 → 約 5 分。
  記録 = `docs/08`「ユーザ `.syncignore` のフォルダ単位除外」節。
- **残（据え置き）**: 再ビルド直後の約 5 分の遅れ。除外の再送とは別で、更新直後の fileproviderd がローカルの
  変更を取り込むまでの遅れ（Spotlight の再索引と重なっていたが因果は未確認）。開発中のビルド以外では
  アプリ更新時だけの一過性なので、当面は追わない。
- **据え置き（PR #123 再レビューの非ブロッカー・いずれも安全側・2026-10-16 ユーザ確定 = 記録のみ）**:
  - **F1（予約の永続化失敗）✅ 解消（2026-10-17）**: `PersistedPathSet.addDurably` を追加し、modifyItem は
    予約をディスクに保存できたときだけフォルダ単位で除外する（保存失敗・保存先の無い縮退時は除外せず受理 =
    従来の 1 ファイルずつの判定）。保存に失敗した分はメモリからも取り消す（受理したフォルダに予約が残ると
    F2 と同じ害になる）。縮退時に効かなくなるのは既存フォルダの畳み込み（modifyItem）だけで、新規フォルダの
    フォルダ単位除外（createItem）は予約を使わないので影響しない。逆向きの失敗（`removeSubtree` の保存失敗で
    予約が再起動後に復活）は F2 と同じ残留として残る（保存失敗のログにレジストリのファイル名を出して切り分け
    られるようにした・PR #127 レビュー N3）。実機（2026-10-17・F1 入りのビルド）: 正常系（保存成功）で
    仮想フォルダ `cache2` を `touch` → フォルダ単位で除外 → 約 80 秒後の後始末が S3 非接触で完了・予約は空に
    戻る（従来どおり）。
    以下は解消前の記録。
    modifyItem が予約を積めたかの確認（`dirExclusionHolds.contains`）は
    メモリ上だけ。`PersistedPathSet.add` は保存に失敗してもログだけで、fileURL が nil の縮退時は保存
    自体をしない。保存に失敗し、後始末の deleteItem より前に拡張が再起動すると予約が消え、B1 修正前の
    挙動（後始末がその時点のツリーで S3 削除）に戻る。ただし `persist()` は毎回集合全体を書き出すので、
    実害になるのは「失敗した保存から再起動までの間に、このレジストリの保存が一度も成功しなかった」
    場合に限られる。
    - 逆向きの失敗もある: `removeSubtree` の保存に失敗すると、メモリでは消えた予約がディスクに残り、
      再起動で復活する（F2 と同じ残留になる）。
    - 直し方の案: `add` が永続化の成否を返し、失敗時は除外せずに受理する。トレードオフとして、fileURL が
      nil の縮退中はフォルダ単位の除外が一切効かなくなり、1 ファイルずつの除外 = #120 の再送嵐に戻る
      （安全側だが #120 の効果を失う）。
  - **F2（予約の残留）**: 予約が消えるのは、自身か祖先の deleteItem（dir）（`.localOnly` / `.removed` の
    両分岐で `removeSubtree`）か、epoch リセットのときだけ。後始末が来ないまま次のことが起きると予約が残る。
    - そのフォルダが同期対象に戻る: `.syncignore` からパターンを外した後のメタデータ変更での受理や、
      配下へのファイル作成（ファイル側の createItem）による再追跡
    - そのフォルダを改名する: `handleMove` は `dirExclusionHolds` に触れない（仮想フォルダの改名は
      `virtualDirs.renameSubtree` のみ）ので予約は旧 path に残り、のちに同じ名前で作った無関係な
      フォルダが予約を引き継ぐ

    その後に、そのフォルダか**配下のサブフォルダ**（deleteItem（dir）は祖先の予約も見る）を正当に削除すると、
    `.localOnly` で S3 に伝わらず、追跡済みファイルが再列挙で復活する（データ損失ではない）。
    `docs/08` の「予約が残ったまま後でユーザがフォルダを消しても S3 は温存される側に倒れる（配下は判定時点で
    追跡ゼロ）」は、この再追跡のケースでは前提が崩れる。
    - 直し方の注意: 「受理した時点で予約を消す」は**誤り**。先の除外に対する後始末がまだ届いていない間
      （受け入れで 15〜55 分遅れ）に予約が消え、その間に他端末が配下へ上げたファイルを、遅れて届いた後始末が
      予約なしの `.deleteRemote` で S3 から消す = B1 の再発。予約は「後始末の deleteItem だけが消費する」形
      （世代つき予約など）にする必要がある。そのうえで、同期対象に戻ったことを拾う契機は 3 つある:
      ① ファイルの createItem（祖先の予約が対象。`removeSubtree(at: ファイル path)` では祖先の予約に
      届かない）、② フォルダの createItem（path の予約が対象。`exclusionCleanups.removeSubtree` を
      呼んでいるのはファイル用 createItem の 2 か所だけで、フォルダ用は何もしていない）、③ `handleMove`
      （旧 path の予約が対象）。**これらの契機で予約を消してはならない**（消すと、①なら作ったばかりの
      ファイルと他端末のファイルを、遅れて届いた後始末が S3 から消す = B1 の再発）。契機でするのは、
      予約を「後始末の deleteItem だけに効く」状態へ切り替えること = 後始末が消費するまで効果は残し、
      後始末以外の正当な削除にはもう適用しない（③で予約を新 path へ移すかは、改名後の後始末がどの id で届くかを実機で確かめてから決める）。
    - **調査（2026-10-17・実機）: 後始末とユーザの削除は deleteItem の引数で見分けられない**。`request` を
      ログに出して比べた結果、`touch` で除外したあとの後始末と、ターミナルの `rm -rf` による削除は、
      どちらも `isSystemRequest = true`・`isFileViewerRequest = false`・`requestingExecutable = fileproviderd`・
      `.recursive`・baseVersion（`dir` / `dir-<日時>`）まで同じだった（fileproviderd がローカルの変更を
      取り込んでから送るため、ユーザの削除もシステム発に見える）。世代つきの予約も、「判定から後始末までに
      他端末が上げたファイル」（B1）と「同期対象に戻した後に作ったファイル」（F2）を区別できない。
      → **据え置きを継続（2026-10-17 ユーザ確定）**。実害は「正当な削除が S3 に伝わらずファイルが戻る」
      安全側で、起きるのは「後始末が届かないまま同期対象に戻して削除した」ときに限られる。予約は最初に
      届いた deleteItem（dir）が消費し、実機では後始末は `touch` から 19 秒（F2 調査時の `cache1`・調査用ビルド）/
      約 80 秒（F1 確認時の `cache2`）で届き、いずれも予約は空に戻った。
      期限つき予約（一定時間で失効）は、後始末が期限より遅れると B1 が再発する（危険側）ので採らない。
- **関連（PR #123 レビュー N2 = Issue #124）✅ 解消（2026-10-17）**: rename 経路がフォルダ除外の判定で否定パターン
  （`!`）を見ていなかった（`evaluate(newPath + "/")` のみ）。`IgnoreDecision.shouldExcludeDirectoryOnRename` を
  追加し、効いている層に `!` があれば除外せず改名を受理する形にそろえた（追跡済みの有無は見ない = 改名経路の
  意図を維持）。詳細 = `docs/08`「ユーザ `.syncignore` のフォルダ単位除外」節の「rename 経路の否定パターン」。
  既知の限界（PR #126 レビュー N1 / N2・いずれも PR 前と同じ挙動・ローカルは温存・S3 の版も残る）:
  - 改名するフォルダ自身の `.syncignore` にある `!` は見ない（例: ルートに `build/`、`src/.syncignore` に
    `!keep.txt`、追跡済みの `src/keep.txt` → `src` を `build` へ改名するとフォルダごと除外され、後始末で
    keep.txt が S3 から外れる）。フォルダごと除外したフォルダの中の `.syncignore` を読まない扱いと同じ。
  - フォルダの改名とファイル単体の移動で結果がずれる（`build/` + `!keep.txt` のとき、フォルダ `src` を
    `build` へ改名すると `build/foo.o` は追跡が続くが、追跡済みの `src/foo.o` を単体で `build/foo.o` へ
    移すと新 path では未追跡として除外され、後始末で S3 から外れる）。ファイル単体の移動は既存の挙動。
- **副次の観測**: ① 仮想フォルダの登録簿（`fileprovider-virtual-dirs.json`）が上限 1,000 件で
  飽和していた（大半が `.venv` / `node_modules` 配下）→ 既存分の畳み込みで **61 件に解消**（2026-10-16）。
  ② レプリカ直下の `.Trash/` が `ESTALE` で読めない → **調査済み・対処不要（2026-10-17）**: File Provider が
  ドメインごとに作るゴミ箱コンテナ（`NSFileProviderTrashContainerItemIdentifier`・作成はドメイン作成と同時刻）。
  ドメインは `supportsSyncingTrash = false` で、拡張はゴミ箱の列挙に `noSuchItem` を返すので、fileproviderd が
  中身を作れず `ESTALE` になる（意図した設定 = 宣言しないとダエモンがゴミ箱の列挙を永久に再試行する・
  `FileProviderController.domain`）。ほかのプロセスはこのフォルダに触れておらず実害なし。Finder の
  「ゴミ箱に入れる」がこのドメインでどう扱われるかは未確認（SDK 上はシステム任せ）。
  ③ 拡張起動時に `ignore cache: pinned version missing; falling back to latest` → **原因はマニフェストの
  versionId が古い版のまま残るバグだった = Issue #130**（下の節）。

### 同一内容の保存し直しでマニフェストの versionId が古い版のまま残る（2026-10-17 発見 = Issue #130 → 対処実装 2026-10-17）

- **症状**: アプリが中身を変えずに保存し直すと、拡張は本体を PUT して S3 の最新版を今回の版に変えるが、
  `updateFileEntry` は sha が同じなので `.alreadyUpToDate` でシャードを書かず、マニフェストは前の版を
  指したまま残っていた。前の版は「最新ではない版」としてライフサイクル（90 日）で失効し、失効後は宣言版に
  固定する `copyObject` が `sourceVersionMissing` になって **rename / reparent が失敗し続ける**（その
  ファイルを含むフォルダの改名も全体が失敗）。読み出し（`fetchContents` / `ManifestIgnoreCache`）は最新版へ
  切り替えて sha / ETag で確かめるので無事。データ損失はない（中身が同じ最新版が残る）。
- **規模（2026-10-17・dev-tide の全マニフェスト 40,158 件を版一覧と突合）**: 146 件が最新ではない版を
  指していた（146 件とも最新版と ETag 一致）。うち 29 件は失効済み（7/14 にまとめて保存し直された分・
  ルート `.syncignore` を含む）、117 件はこれから順に失効（最初は 10/19 の 7 件）。7 月から継続して発生。
- **対処（2026-10-17 ユーザ確定）**:
  1. **版 ID の向け直し**: `.alreadyUpToDate` でも、今回の PUT と権威 entry の versionId が違えば自分の
     entry で書き直して `.wrote`（`ManifestUpdater.mustRepointVersion`）。全書き手が通るチョークポイントで
     直すので、拡張の modifyItem / createItem・アプリの Uploader・S3 内復元のすべてに効く。代償は、
     同一内容の保存し直しのたびにシャード書込が 1 回増えること。不採用 = 「同じ中身なら PUT しない」
     （ファストパスを通らない経路で残り、#93 の手動治癒手順の挙動確認も要る）。
  2. **既存分は rename 時に救う**: 宣言版が失効していて、最新版の ETag とサイズが entry と一致するときだけ、
     その最新版の versionId に固定してコピーする（`FileProviderWritePolicy.copySourceFallbackVersion`）。
     マニフェストの一括修復はしない（不採用 = シャードと index を CAS で書き換える修復処理を新設する必要）。
- **残るもの（既知・据え置き）**:
  - 既存 146 件のずれ自体は、次に保存し直されるか改名されるまで残る。読み出しのたびに
    `pinned version missing` のログが出て GET が 1 回増える（ルート `.syncignore` は拡張起動ごと）。
  - 残存レース: 別の書き手が同一内容を自分の PUT の後に PUT して先に宣言していると、向け直しが古い方
    （自分の版）へ戻す。修正前なら最新版のまま残っていたので、この順序では修正前より悪い（PR #133 レビュー 1）。
    ただし同じパスへ別の書き手が PUT と宣言を割り込ませる必要があり、Mac 1 台の運用ではまず起きない。起きても
    読み出しは最新版フォールバック・rename は ETag 一致の救済で通り、次の保存し直しで向け直る。HEAD で今回の版が
    最新かを確かめる案は、RMW 内で S3 往復が 1 回増えるので採らない。
  - 検出: `soak-check-fp` は versionId が最新かを見ない（全版一覧 ≈ 54MB の取得が要る）。必要になったら
    突合を足す。
- **実機確認（2026-10-17・dev-tide・全項目パス）**:
  1. 同じ中身で保存し直す → 同じ ETag の新しい版ができ、マニフェストもその版を指した
     （`Same content re-uploaded; repointing manifest version`）。修正前は前の版のまま残っていた
  2. 宣言版の失効を再現（同じ中身を aws CLI で直接 PUT → 宣言版を削除）してから改名 →
     `moveFile: pinned source version missing; copied latest version with matching ETag` で改名が通り、
     コピー先は中身・ETag・SSE-S3 とも正しかった
  3. `make soak-check-fp` OK。実験データはローカル・S3（全版）とも削除済み

### 列挙を 1 回で全件返していたため、件数が上限を超えるとクラッシュを繰り返して同期が止まる（2026-10-17 発見 = Issue #131 → 対処実装 2026-10-17）

- **症状（2026-10-17・dev-tide）**: 18:45〜19:10 に拡張が約 4 秒おきに abort し（5 分間で起動 70 回）、書込も列挙も
  拡張へ届かず同期が止まった。クラッシュレポートは同日 34 件・すべて `-[FPXItemsObserver didEnumerateItems:]` →
  `__FILEPROVIDER_OBSERVER_TOO_MANY_ITEMS__` → `__assert_rtn`（呼び出し元 = `enumerateItems` の `didEnumerate`）。
- **原因**: working set の `enumerateItems` が全ノード（4.5 万件）を 1 回で返していた。File Provider の上限は
  推奨サイズの 100 倍。anchor の失効（全再列挙）とクラッシュの時刻が一致した: 02:36:24 の失効（#128 で v1 ログを
  捨てた）→ 02:36:31 から落ち、以後は約 2 時間おきに 1 回。18:45:28 の失効 → 18:45:52 から連続。18:45 の失効は、
  Unity が `Library/` を作り直した（17:47・1.4 万件の削除 → 16 件ずつの上げ直し）ことで世代が数秒ごとに進み、
  fileproviderd の anchor が直近 8 世代の外へ押し出されたため。マニフェストの 4.0 万 → 2.6 万件の減少は
  この作り直しの正当な削除（消えたものはすべて `Projects/Unity-Research/UnityCLITest` 配下で、うち 97% は
  ローカルに再作成済み）で、データ損失ではない。
- **対処（ユーザ確定）**: 列挙をページ / バッチに分ける（`enumerateItems` は最初の世代に固定・`enumerateChanges` は
  途中の anchor + `moreComing`）・1 回分は推奨サイズ × 10・世代ログ 8 → 64。詳細 = `docs/08`「File Provider 増分列挙」。
  実機: ページ分割の版に差し替えた時点（19:11）でクラッシュは止まったが、推奨サイズのまま（200 件 × 151 ページ）
  では世代の進みに追いつけず約 45 秒おきに `pageExpired` でやり直していた → × 10 と 64 世代の版に差し替えると、
  200 件の版で始まっていた列挙（19:44 開始・`page size 200`）を新しい版の拡張が引き取って最後まで返し
  （19:48・34,785 件）、以後は差分の列挙が流れている。新しい版は列挙をやり直していない（`working set started`
  を出していない）= 200 件の版が出したページ（固定した anchor + offset）の続きを 2,000 件単位で返した。
  ページの大きさが途中で変わっても、固定した世代と offset で正しく続くことの実地確認になった。
- **× 10 の版での全件列挙の通し確認（2026-10-17 23:59〜10-18 00:01・dev-tide）**: 世代ログを退避して anchor を
  失効させ（`unknown sync anchor (expired)`）、全件列挙を最初から起こした。44,641 件を 1 ページ 2,000 件
  （23 ページ）で返して約 2 分で終わり（`working set finished (44641 items)`）、`pageExpired` もクラッシュも
  出なかった。そのあとは差分の列挙に戻り、`soak-check-fp` も OK。この約 2 分は**書込が止まっているとき**
  （深夜・世代がほぼ進まない）の 1 回の実測。余裕の見積り: Unity の作り直しのときは世代が約 5.6 秒に 1 つ
  進んでいた（約 45 秒で新しい世代が 8 つ足された）。この速さでも 64 世代が入れ替わるまで約 6 分かかるので、
  全件列挙は収まる見込み。ただし**大量書込中の全件列挙は実測していない**: 書込中は、固定した世代が今の
  世代でなくなると毎ページ世代ログからツリーを組み立て直す（fileproviderd はページごとに enumerator を作り
  直すので `pinnedItems` は効かず、#128 の組み立て結果の記憶も新しい世代が足されるたびに消える）ため、
  1 ページあたりの時間は延び得る。
- **失効をわざと起こす手順（次に検証するとき用）**:
  1. 拡張が止まっていることを確かめる（`pgrep -fl TideFileProvider` が何も出さない）。拡張が生きている間に
     退避すると、メモリ上の世代ログが書き戻されて失効が起きないことがある。
  2. 世代ログ（App Group コンテナ内 `Library/Caches/Tide/fileprovider-manifest-log.json`）を退避する
     （キャッシュなので、なくなっても全再列挙で自然に戻る）。
  3. 拡張に signal を出させる。退避だけでは列挙は始まらない — フォルダを見たりファイルを読んだりして拡張が
     起動しても、fileproviderd は列挙を頼まなかった（列挙は signal が来たときに頼まれる。macOS 26.6.2 の
     `fileproviderctl` のコマンドは dump / diagnose / evaluate / check / repair / obfuscate で、signal を
     送るものは無い）。レプリカに小さなファイルを作るなどする。
  4. 後始末は次の順にする: レプリカで消す → マニフェストから外れたのを確かめる（拡張の deleteItem が削除
     マーカーを置く）→ S3 の全版と削除マーカーを消す → `make soak-check-fp`。逆の順で S3 の版を先に消すと、
     マニフェストが実体の無い版を宣言したまま残り、`soak-check-fp` が DRIFT を出す。
- **Unity のキャッシュは同期から外した（2026-10-19・ユーザ確定）**: Unity のプロジェクトを並べた親フォルダの
  `.syncignore` に `/*/Library/`・`/*/Temp/`・`/*/Logs/` を書き、同期済みだった分は一度消して作り直した
  （手順と観測 = `docs/08`「ユーザ `.syncignore` のフォルダ単位除外」節）。マニフェストのファイル数
  （`soak-check-fp` の manifest 件数）は 39,784 →（`Library/` を消した直後・01:17）10,948 →（`Temp/`・`Logs/`
  も消して開き直したあと・02:12）10,933 件。
  以後に作るプロジェクトも、作られた時点でフォルダごと除外されるので、この種の大量書込そのものが起きない。
  - 観測（`Library/` の削除・2.9 万件）: `rm` から S3 で消えきるまで約 15 分、enumerateChanges は 2,000 件ずつの
    `moreComing` で削除を配った（#131 の分割の初の実地の大量削除・クラッシュなし）。
  - 未解明（データの面では問題なし）: このとき enumerateChanges で配った削除（01:00〜01:20 のログの
    `N deleted` の合計）は 25,075 件で、`Library/` を消したことでマニフェストから減ったファイル 28,836 件
    （39,784 − 10,948。フォルダのノードは含まない）より少なかった。`ManifestTreeDiff` は配下をまとめずに
    ノードを 1 件ずつ数えるので、まとめて配ったわけではない。anchor の失効による全再列挙（起点の世代が
    64 世代のログから落ちると、消えたものは `N deleted` に現れない）も、同じ時間帯に
    `unknown sync anchor (expired)` / `enumerateItems: working set started` が出ていないので違う。
    S3・マニフェスト・レプリカは一致している（`soak-check-fp` OK）。残る候補はログの取りこぼしなどで、
    追うなら次に大量削除があったときに、配った件数と世代の差分を突き合わせる。
- **既知の限界（PR #132 レビュー N2・許容）**: 最後のバッチで枠が残っていないときや、報告集合は同じでツリーだけが
  変わった dir の反転は、件数を切らずに配る（バッチの大きさを超えうる）。超える分は dir の数（今は約 4,800）が
  上限で、File Provider の上限（推奨サイズの 100 倍 = バッチの大きさの 10 倍）に届かない。分けるには、配りきれ
  なかった dir を記憶する仕組みが要る（起点 == 目標の再計算では拾えない）。

### 仮想フォルダの日時が 1970 になる（Issue #144・2026-10-31）

原因は、仮想フォルダのメタデータ変更の modifyItem が日時なしで返していたこと（中にファイルを作ると必ず通る・2026-10-31 実機で確定）。modifyItem（メタデータ変更・改名）で、システムが渡した日時を返すように直した（改名は item に日時が入っていないので、baseVersion の metadataVersion に符号化しておいた日時を返す・`docs/08`「空フォルダ = ローカル仮想受理」）。すでに 1970 になった仮想フォルダは版に日時を持たない（`"dir"`）ので、`touch` などで日時を付け直すまでは改名しても 1970 のまま（日時を付け直せば、その日時が返る）。日時は保存していないので、`item(for:)` は日時なしのまま。**未確認**: `item(for:)` の日時なしから 1970 になる経路（再起動のあと・全部を列挙し直すときなど）があるか。`item(for:)` は版 `"dir"` を返すので、modifyItem が返した `dir-<日時>` から版が後退する — fileproviderd がそれを取り込むと、以後の baseVersion も `"dir"` になって改名時の補完（版から日時を取り出す）が効かなくなる（PR #154 レビュー指摘 3。root の「経路で itemVersion が揺れない」固定とは違い、仮想フォルダの版は経路で揺れる）。出たら、仮想フォルダの日時をレジストリ（`PersistedPathSet`）に保存する方へ進める（形式の変更と、既存の登録を捨てない移行が要る = 捨てると `item(for:)` が noSuchItem を返し、fileproviderd がユーザの空フォルダを消す）。

### #140（パッケージ）の受け入れで見つかった別件（2026-10-30・Issue #150 / #151）

- ✅ **中身を全部移し出したフォルダがローカルから消える（Issue #150・決着 = 仕様として受け入れ・2026-10-31）**: フォルダはツリーから合成し、空のフォルダは
  仮想フォルダのレジストリに載せるが、中身が入るとレジストリから外す。その後に中身を移し出すと、ツリーにも
  レジストリにも無くなり、差分配信で削除として伝わって fileproviderd がローカルの空フォルダを消す。
  パッケージに限らずファイルでも同じ既存の振る舞い。
  → **仕様として受け入れ・直さない（2026-10-31 ユーザ確定）**: Tide は S3 にフォルダのオブジェクトを置かず、
  フォルダはファイルのパスから合成する。S3 にバックアップする時点で、使う人はこの挙動を理解している前提とする。
  直すには、この Mac の操作で空になったフォルダをレジストリに戻す手当てがありえたが、他の端末で空になった場合は
  「フォルダを消した」と「中身だけ出した」を見分けられず、端末ごとに振る舞いが分かれる。
  - **実機確認（2026-10-31・dev バケット・PR #153 レビューのブロッカー）**: 中身が追跡中のファイルだけのフォルダは、
    移動でも削除でも消えた。除外したローカルだけのファイル（`.env`・シンボリックリンク・`.syncignore` で外した
    ファイル）が残るフォルダは**消えず、除外したファイルも無傷** — fileproviderd はフォルダの削除を
    `directoryNotEmpty` で失敗し、フォルダを createItem で送り直す（拡張は仮想フォルダとして登録）。
    つまり、この判断で失われるのは空のフォルダだけで、S3 にコピーの無いデータは消えない。
    収束までの約 8 秒、拡張は同じ差分を 5 回配った（害はない）。記録 = `docs/08`「空フォルダ = ローカル仮想受理」。
  - **未確認**: 他の端末で中身が全部消えたフォルダの中に、この Mac で空のサブフォルダ（仮想フォルダ）を作っていた
    場合にそれが残るか。
- **長い改名の直後の移動で fileproviderd と拡張の接続が切れた原因（Issue #151）**: 症状（中身の同じ競合コピー）は
  #140 でシャードの並行化と書きかけ判定によって塞いだ（`docs/08`「パッケージ」節）。接続が切れた原因は未確定で、
  中身数千件の改名・移動では同じ長さに戻りうる。
  **原因を確定（2026-10-31・dev バケットで再現）**: 寿命のログ（`docs/08`「FP 拡張の寿命のログ」・PR #155）を入れて再現させた。
  - 中身 2,000 件の**フォルダ**の改名 → 移動では再現しなかった（改名・移動とも約 90 秒のコールバックで、その間に 2,000 件の
    再取り込みも重なったが、インスタンスは見限られなかった = 「コールバックが長すぎる」は原因ではない）。
  - 中身 2,001 件の**パッケージ**の改名 → 改名の処理中に移動で再現した。改名が終わった 1 秒後に、版スタンプの治癒（#93）が
    パッケージ（`k:`）に `reimportItems(below:)` を頼む → fileproviderd が `invalidating database` → 拡張のセッションを見限る →
    その 1 秒前に始まっていた移動（`writes in flight: 1 = #8 modifyItem(fields: 4)`）の返事が届かない（LifetimeError）。
  - **パッケージに限らない**（PR #156 レビュー指摘 1 を受けて確認）: 300 MB のファイルの改名 → 移動でも、版スタンプの治癒がファイル 1 件に頼んだ再取り込みの直後に `invalidating database` → 拡張のセッションの invalidate が起きた（処理中の書込は 0 件）。一方、移動中のフォルダの配下への 1,394 件の再取り込みでは 1 度も起きなかった（理由は不明）。
  - **対処 1（PR #156）**: 版スタンプの治癒（#93）を取り除いた（ユーザ確定 2026-10-31）。#93 の症状（移動したファイル・パッケージのクラウドアイコンが次に編集するか開くまで残る・表示だけ）が戻る。
  - **見限られたあとの同居（別の対処が要る）**: 見限られた古いインスタンスは、処理中の移動を抱えたまま約 90 秒生き続け、
    同じプロセスに新しいインスタンスが作られた（新旧が同居）。新しいインスタンスが受けた送り直しの createItem は、
    index.json の条件付き更新に 8 回失敗し（`indexUpdateFailedAfterCommit`）、再試行は「同じ内容」で書込をしなかったので、
    **6 シャードの index 宣言が古いまま残った**（`soak-check-fp` の persistent DRIFT・dev バケット）。index の更新をまとめる
    `IndexUpdateCoalescer` を含めて、拡張のサービス（キャッシュ・書き手・レジストリ）はインスタンスごとに別物なので、
    同居すると奪い合う（レジストリは同じ JSON を上書きしうる）。
  - **対処 2**: 拡張のサービスをプロセスで共有した（`docs/08`「拡張のサービスはプロセスで共有」）。dev バケットの実機で、
    同居した新しいインスタンスが共有のサービスを使い回し、送り直しの createItem が成功し、`soak-check-fp` は整合 OK を
    確認した（2026-10-31）。PR #157 のレビューを受けて、サービスを 3 段（状態 / 接続 / 書き手）に分け、変わった段だけを
    作り直すようにした（帯域・上限の変更でコアレッサとレジストリを作り直さない）。のちに #178 で書き手の段を撤去して 2 段に
    した（上限・帯域は書き手が書込のたびに読む。段 ③ は拡張が生きている間は作り直されず、設定の変更が効かなかった）。
  - **残り（Issue #158・対処済み）**: 設定が欠けたときに接続の段を外す経路に、Keychain の読み取りの一時的な失敗も
    入っていた。外すと次のインスタンスがコアレッサを作り直し、書込を抱えた古いインスタンスと同居しうる。
    外すのを未セットアップと認証情報が無いときだけにした（`docs/08`「拡張のサービスはプロセスで共有」・実機での再現は未確認）。

### Tide と fileproviderd でパッケージの判定が食い違う（Issue #163・2026-11-05 実機で確認 → 同日 台帳で対処）

詳しい観察と対処は `docs/08`「パッケージ」節の「fileproviderd の種類の判定との食い違い」。残っていること:

- **作り直しの削除 + 作成はそのまま**（XcodeGen の動き・受け入れ = ユーザ確定 2026-11-05）。
- ✅ **`*.xcodeproj/`（末尾 `/`）がパッケージに効かない**（2026-11-05 実機確認 → 同日 解消 = Issue #166）: `IgnoreDecision.shouldSkipPackage` がパッケージをディレクトリとして照合する（`docs/08`「パッケージ」節）。
- **判定の条件は非公開で、実験は 41 拡張子・この OS のみ**: 台帳はテンプレートの種類に従うので、判定が変わっても追従する。
- **台帳の上限（各 1,000 件）**: 溢れたフォルダは対処前と同じバウンスに、パッケージの作成は除外と通知になる。改名・移動の先・競合コピー・パッケージの名前のフォルダの作成は受理し、見え方がずれうることを通知する（#175）。リモートで消えたパスの記録は残る（害は無く、そのパスに来た item がフォルダのまま見えるだけ）。
- **PR #165 レビューの非ブロッカー（据え置き・各 Issue で追跡）**:
  - **`.framework` の内容なしの再取り込みが `d:` を返しうる（#167）**: `.framework` / `.playgroundbook` は `.package` に適合せず、URL の無いテンプレートはフォルダの分岐へ進む。#151 で拡張から `reimportItems` を頼むのをやめたので、到達するのはシステム側の再取り込みだけ（到達は未確認）。直すなら、`mayAlreadyExist` で URL が無くノードがパッケージのときにそのノードへ束ねる。
  - **移動の失敗時に新しいパスの記録を消す（#168）**: 複数シャードの移動は `sourceChanged` / `destinationOccupied` の時点で新しいパスに add が確定していることがあり、記録を消すと書きかけが別の種類で見える。他の端末の変更が条件なので、1 台運用の今は発生しない。
  - ✅ **台帳に記録できなかったときの通知の文言（#169・2026-11-27 解消）**: `.packageHasUnsyncableItem` の本文は「リンクや同期できない項目を含む」で、上限超過や保存失敗の原因と合わなかった（実際の原因はイベントログの details にあった）。専用の種類 `packageKindNotRecorded` を足し、原因（上限 / 保存の失敗）で本文を出し分けた（`docs/08`「パッケージ」節の「記録に失敗したとき」）。
  - ✅ **競合コピーのパッケージと改名・移動の先で、台帳への記録の失敗を捨てていた（#175・2026-11-27 解消）**: PR #174 レビュー指摘 4。同じく失敗を捨てていたパッケージの名前のフォルダの作成と、改名・移動の配下の記録の写し（`copySubtree`）も合わせて直した。書込は受理し、イベントログに残して `packageKindNotRecordedSynced` で通知する（`docs/08`「パッケージ」節の「受理する経路」）。

### 「拡張子を隠す」の旗と権限の旗の残り（Issue #162・2026-11-03）

本体（旗の明示・実行と読み取り専用のマニフェスト保存・既存分の一括の直し）は PR #164 で実施した（`docs/08`「FP item の fileSystemFlags と権限の旗」節）。残りは次のとおり。

- **パッケージの中身の権限（据え置き・ユーザ確定 2026-11-03）**: パッケージ（`.app` など）の中身の entry は旗を持たず、拡張が実体化で書き出すときも実行ビットを付けない。中身のスクリプト・実行ファイルは、ほかの端末で（この Mac でも退避して読み直すと）実行できなくなりうる。直すなら `PackageScanner` で中身の旗を取り、中身の entry に保存し、実体化で書き出すときに戻す。
- **フォルダとパッケージそのものの権限（据え置き）**: 保存先が無い（フォルダはマニフェストに entry が無い）。旗の変更の modifyItem はシステムが渡した旗をそのまま返すので、配り直されるまでは保たれ、配り直されると `rwx` に戻る。
- **「拡張子を隠す」をユーザが切り替えた場合**: 保存しない（ユーザ確定）。Finder で切り替えると、返す item の旗で元に戻る。
- **既存のレプリカの旗はコードだけでは直らない**: 旗の無い entry の版は変わらない。2026-11-03 にこの Mac のレプリカは `touch` で一括して直した（`docs/08`）。ほかの Mac でドメインを作り直す前のレプリカを持ち込む場合は、同じ一括の直しが要る。
- **新しいプレースホルダでの権限（未確認）**: 旗を持つ entry から作られたプレースホルダが `0700` / `0400` になるか（ユーザの分に反映されるか）は、別の端末が無いので確かめていない。この Mac で退避して読み直したときは、ローカルの `755` / `444` が保たれた。

## v0.3.0: ユーザー目線からの folderSync 削除（設計確定 2026-08-06・✅ **完了 2026-08-17** = #96 / #97 / #98 全実施 + `MARKETING_VERSION` 0.3.0）

fpOnly 切替（2026-07-25）と #40 の 1 週間ライブ soak 合格（2026-08-03）を受け、**v0.3.0 のテーマを
「ユーザー目線から FSEvents（folderSync モード）を消す」に確定**（ユーザ確定 2026-08-06）。
発端は「旧同期フォルダ `~/Tide` を削除できるか」の検討で、削除自体は安全と検証済み
（凍結後の変更ゼロ・全 327 ファイル〈.DS_Store 除く〉が FP レプリカにパス単位で存在・
「旧フォルダにしか無いファイル」ゼロ = 除外扱いの取り残しも無し）だが、folderSync へ戻る経路が
残っている限り下記の事故窓が開くため、**UI 塞ぎ → ウィザード → 実体削除**の 3 段で消す。
本節が設計の原本（設計スレッド 2026-08-06・実装は #96 → #97 → #98 の別スレッドで実施）。
**位置づけ**: M5（上記節）は機能マイルストーン（Files-On-Demand）の追跡・本節は **v0.3.0 リリースの
テーマ**であり、リリースの完了条件 = #96 / #97 / #98 の全マージ + `~/Tide` 削除 +
`MARKETING_VERSION` 0.3.0（M5 側の継続作業〈重要ファイル投入・Keep Downloaded 運用・#93 等〉は
v0.3.0 の完了条件に含めない）。**→ 完了（2026-08-17・#98 実施記録 = `docs/08`「v0.3.0:
ユーザー目線からの folderSync 削除 = 総括 + #98 実施記録」節）**。FSEvents コード本体の物理撤去は
従来ゲート（FP-only 無事故実績 + 2 台 soak 後）のまま**据え置き**（下記方針 3）。
**#98 で判明した重要な事実**: 温存予定だった revert 資産（凍結 DB / `shard_state` /
`syncRootPath`・`syncRootBookmark` キー）は **#97 受け入れ（2026-08-11）の factoryReset →
fpOnly ネイティブ再セットアップで既に消滅していた** — 下記ランブックの「増分復帰」経路は
実行不能となり、folderSync 復帰は**推奨経路（クリーン再セットアップ）のみ**。

### 設計判断の根拠（危険知見・調査 2026-08-06）

- **同名空フォルダ再作成の罠（ガード無し）**: `~/Tide` 不在で folderSync 起動 → bookmark 解決失敗 →
  再許可パネル、までは安全側だが、同一実体判定（`PathValidator.isSameFileSystemObject`）は
  **保存パス `config.syncRootPath` からその場で作った URL との比較**であり、旧フォルダの inode を
  永続していない。`~/Tide` を空で作り直してパネルで選ぶと**受理**され、凍結 DB の全 FileRecord が
  missing 判定 → `enqueueScanDeletions` が全件 delete 投入 → `Uploader.processDelete` が S3 へ一斉
  delete marker（存在再確認・件数しきい値・確認ダイアログはいずれも無い）。「root 列挙失敗 = 全体中断」の
  fail-safe は**正常列挙 0 件には効かない**。
- **ゴミ箱経由も追跡される**: `syncRootBookmark` はファイル ID 追跡のため、フォルダをゴミ箱へ移すと
  `resolveSyncRootAccess` のリネーム追随が `~/.Trash/Tide` を新しい syncRoot として受理し
  `syncRootPath` を書き換えて同期を始める。
- folderSync 分岐に入るのは `launchEngineFromCurrentConfig` 内の `config.syncMode` 読み 1 箇所だが、
  **呼出経路は 2 つ**（起動時の `bootstrap()` と、ウィザード完了時の `completeSetup`）。#96 は
  **関数内部**を塞ぐため両経路とも到達不能になる（PR #99 レビュー指摘 2。呼出側 = bootstrap だけの
  ゲートにしてはならない — #96〜#97 の過渡期間に旧ウィザードで再セットアップすると `completeSetup`
  経由で FSEvents エンジンが起動し、`completeSetup` は同一実体検査なしに新 bookmark を直接発行する
  ため「空の新フォルダ + 既存 DB」で上記と同型の全件 delete に到達し得る）。
- 他の fpOnly/folderSync 分岐 UI は原則 `engine` / `signaler` の実体判定なので boot を塞げば自然死する。
  **例外 2 件**（PR #99 レビュー指摘 6・いずれも #96 で処置）: ① Settings「Sync」セクションの
  `LabeledContent("Sync Folder", …)` 行 = 無条件表示（#98 後は削除済みパスを表示し続ける）
  ② `MenuBarContent.secondaryActions` の else フォールバック = signaler 不在時（bootstrap 失敗等）に
  「Open Sync Folder」を表示（`syncRootPath` キー温存のため活性 → クリックは無音 no-op）。
  **第 3 類 = syncRootPath の Export / Diagnostics 露出**（再レビュー指摘 5・#97 で処置）:
  ③ Export Settings が死にキーの syncRootPath（削除済み `~/Tide`）を書き出し続ける → export 側は
  `nil` を書く（`SettingsTransfer.Payload.syncRootPath` は optional のため schema v1 の decode 互換の
  まま・フィールド自体は温存）④ `DiagnosticsExporter` の「Sync folder:」行が削除済みパスを出力し
  続ける → fpOnly では値を渡さず "—" 表示 ⑤ `connectionDiffers` の syncRootPath 無条件比較 =
  旧 export の import で不要なウィザード誘導（→ #97 既定スコープの「比較を bucket/region のみへ」で
  解消済み）。

### 確定方針

1. **boot は syncMode を読まず常に fpOnly**。`defaults write` の脱出口も残さない（bootstrap の正規化書込で
   上書き）。folderSync へ戻す手段は git revert のみ（**戻す場合は下記「revert 復帰ランブック」必須**）。
2. **セットアップウィザードを fpOnly ネイティブ化**。factoryReset → 再セットアップの全経路が folderSync に
   触れず完結すること = 「ユーザー目線削除」の成立条件（現行ウィザードは syncMode 参照ゼロの完全
   folderSync 前提で、factoryReset すると folderSync に落ちる）。
3. **FSEvents コード本体（SyncEngine / FileWatcher / DebounceQueue / `resolveSyncRootAccess` 等）の
   物理削除はやらない**。到達不能デッドコードとして温存し、撤去は従来ゲート
   （FP-only 無事故実績 + 2 台 soak 後）のまま据え置き。温存デッドコードのテストも将来 revert の
   回帰網として残す。
4. **大量削除ガード（空 root 全件削除のしきい値中断）は作らない・起票もしない**
   （folderSync 到達不能化で論点消滅。コード物理撤去時に自然消滅する論点）。**ただしこの判断は
   下記 revert 復帰ランブックの遵守が前提** — ガード無しの folderSync を再び動かす唯一の経路が
   revert のため、ランブック無しの revert 起動は禁止（PR #99 レビュー指摘 1）。

### revert 復帰ランブック（git revert で folderSync へ戻す場合・#98 実施後は必須）

#98 実施後は `~/Tide` 不在が恒久状態になるため、**ランブック無しの revert 起動は本節冒頭の
危険知見（空フォルダ受理 → 全件 delete）へ直行する**。大量削除ガードを作らない判断（方針 4）は
本ランブックの遵守が前提（PR #99 レビュー指摘 1）。

> **#98 実施時の追記（2026-08-17）**: 下記「増分復帰」経路は**実行不能になった** — 前提資産
> （凍結 DB / `shard_state`・`syncRootPath`・`syncRootBookmark` キー）が #97 受け入れ
> （2026-08-11）の factoryReset → fpOnly ネイティブ再セットアップで消滅済み（新ウィザードは
> folderSync 系キーを書かない）。**復帰方式は「推奨 = factoryReset → folderSync ビルドで
> 再セットアップ」の一択**。増分復帰の手順は、将来 folderSync 稼働実績のある環境で同種の
> 凍結切替を行う場合の参考として残す。bookmark 残骸への注意（末尾補足）も現環境では対象キーが
> 無く死文だが、同種運用の参考として温存。

**共通の前提（復帰方式に依らず最初に行う）**:

- **FP レプリカの保留書込ドレイン確認**（再レビュー指摘 2）: `make soak-check-fp` 整合 OK +
  Sync Activity にエラー / 未同期滞留がないことを確認してから進む。ドメイン削除（factoryReset /
  Disable）は **S3 未到達の保留書込を無警告で破棄する**（PR #61 記録・本節上方の M5 節参照）ため、
  「FP 同期の不調」が revert 動機の場合はまず実体化済みファイルを別所へ退避コピーしてから進める。
- **常駐 watch の切替**（再レビュー指摘 11）: `soak_watch_agent.sh` は `--fp-only` ハードコードのため
  revert 後は毎周回 `mode:config-mismatch` WARN を積み DB/ローカル面の突合が常駐観測から外れる。
  `make soak-agent-uninstall` で常駐を解除し、通常スコープの `make soak-watch` へ切り替える。

復帰方式は 2 つ:

- **推奨 = factoryReset → folderSync ビルドで再セットアップ**（クリーンインストール復旧）。
  空 DB から始まるため罠が構造的に存在しない。凍結 DB / `shard_state` 資産は使わず全量 DL になる。
- **増分復帰**（凍結 DB + `shard_state` の etag 差分を活かす場合のみ。**実利の条件に注意** —
  転送量メリットは FP レプリカが広く実体化済み〈Keep Downloaded 適用後〉の場合のみ。レプリカが
  大部分 dataless の運用では復元コピー自体が全ファイル materialize = S3 全量 DL になり推奨経路と
  転送量が変わらない。迷ったら推奨経路。再レビュー指摘 9）:
  1. revert ビルドの**起動前**に `~/Tide` を FP レプリカ（または S3）から**全量復元**する。
     **空フォルダの再作成は絶対禁止**（そのまま起動すると全件 delete）。
  2. **起動前検証**（再レビュー指摘 3）: レプリカと復元先のファイル一覧・サイズを突合し**差分ゼロ**を
     確認する。部分復元（materialize 失敗・コピーエラー）のまま起動すると欠落分の FileRecord が
     削除検出に乗り S3 へ delete 伝播する = 空フォルダ罠の縮小版。手順 6 の soak-check は起動**後**の
     事後検出にしかならないため、この事前突合が構造的な防御。
  3. **モードを folderSync へ戻す**（再レビュー指摘 1）: git revert はコードだけ戻し defaults は
     戻さない（保存値は #96 正規化の fpOnly のまま）ため、**このままでは revert ビルドも signaler-only
     起動になり folderSync は立ち上がらない**。revert ビルドを一度起動し、設定画面の Sync mode
     （revert で復活している）で Folder sync を選択 → 再起動。UI を経ない場合は group defaults の
     `tide.syncMode` を `folderSync` へ書き換えてから起動する（revert コードに正規化書込は無いため
     保持される）。
  4. folderSync 起動 → 旧 bookmark は通常は解決失敗 → 再許可パネルで復元済み `~/Tide` を選ぶ
     （同一実体判定は保存パス基準なので受理される）。**bookmark のパスフォールバック解決
     （stale 成功）で復元フォルダへ直接解決し、パネル無しでフルスキャンに入る可能性もある**
     （再レビュー指摘 4・PLAUSIBLE）— どちらに転んでも手順 2 の起動前検証済みなら安全側。
     パネルが出ないことを異常と誤認しない。
  5. 凍結時点（2026-07-25）と現在の差分はフルスキャン + pull の 3-way が吸収する
     （sha 一致は no-op 収束・凍結後にリモートで消えたファイルの record は削除検出 → リモート側
     already-gone の no-op）。
  6. 直後に `make soak-check`（通常スコープ。手順 3 で保存値を folderSync へ戻した後なので
     exit 2 にはならない）で 4 面突合し、収束を確認する。
- 補足: 温存している `syncRootBookmark` キーは（手順 4 のフォールバック解決が起きる場合を除き）
  解決不能の死にキーのまま。再許可パネル経由の bookmark 再発行が正規経路。`~/.Trash/Tide` のような
  残骸を bookmark が解決した場合は同期先がゴミ箱に固定されるため、復帰前にゴミ箱残骸が無いことも
  確認する。

### 実施順と Issue（1 タスク 1 Issue。詳細スコープ・受け入れチェックリストは各 Issue 本文）

1. **#96 boot fpOnly 固定 + Sync mode 設定 UI 撤去**（小・✅ 実装・実機受け入れ済み 2026-08-08
   〈全 7 項目パス・PR #100 レビュー 4 巡〉= 実装ノート・受け入れ知見は `docs/08`
   「boot fpOnly 固定 + Sync mode 設定 UI 撤去」節）
   - `launchEngineFromCurrentConfig` を無条件 fpOnly 化。folderSync 側本体は到達不能 private
     `launchFolderSyncEngineFromCurrentConfig()` へ移動（コンパイル維持 = 温存方針と整合）
   - `bootstrap()` に正規化書込（`syncMode != .fpOnly` なら fpOnly を書く）
   - **`ConfigStore.syncMode` は廃止せず「外部ツール契約キー」へ転生**: `tools/soak/consistency_check.py` が
     ① `--fp-only` 無し実行を止める突合ガード（exit 2）② DB 凍結見張り（`DBFreezeWatch`）の武装条件
     ③ `mode:switched` WARN（起動時値とのズレ）④ `mode:config-mismatch` WARN（`--fp-only` × 実モード
     非 fpOnly で毎周回。再レビュー指摘 8）、の 4 箇所で保存値を読む。キー廃止は観測の**静かな縮退**に
     なるため不可。
     正規化書込により保存値は恒久 fpOnly = **スクリプト・Makefile・launchd 常駐 watch は無変更・
     エージェント再インストール不要**（例外 = factoryReset はキーを一時削除する。#97 予定だった
     completeSetup 明示書込は **#96 の PR #100 レビュー指摘 2 で前倒し実装済み**だが
     「factoryReset〜再セットアップ完了」の短い不在窓は残り、watch は
     `mode:switched` / `mode:config-mismatch` WARN を積む → factoryReset を挟んだら
     **再セットアップ完了後に**（= completeSetup が fpOnly を書き戻した後。不在窓の最中に restart
     すると武装判定〈起動時 1 回きり〉が folderSync フォールバックで外れ、その agent 生存期間中
     DB 凍結見張りが無音で非武装化する。再レビュー指摘 6）`make soak-agent-restart` で基準を
     取り直す。PR #99 レビュー指摘 3）
   - UI 残滓 2 件の処置（PR #99 レビュー指摘 6）: Settings「Sync」セクションの「Sync Folder」行を
     削除（Issue #96 本文に既収載）+ `MenuBarContent.secondaryActions` の else フォールバックを
     「Open Tide in Finder」へ一本化（bootstrap 失敗時に削除済み `~/Tide` への「Open Sync Folder」を
     出さない）。一本化の際は **`fileProviderEnabled` の取得（現在は `signaler != nil` 時のみの
     `.task` 内）を signaler 判定の外へ出し、活性条件を `fileProviderEnabled == true` にする** —
     既存行を else 分岐へ移すだけだと bootstrap 失敗時に値が nil のまま = `nil == false` は偽 =
     行が活性 → クリックは `userVisibleURL()` nil の無音 no-op、と除去目標の同型が残る
     （再レビュー指摘 7）
   - **#96 マージ〜#97 マージの間は factoryReset / 再セットアップ禁止**（旧ウィザードがフォルダを
     選ばせるが boot は fpOnly という過渡。データ危険は無いが踏まない）
2. **#97 セットアップウィザードの fpOnly ネイティブ化**（大・✅ 実装・実機受け入れ済み 2026-08-11
   〈全項目パス・PR #101・レビュー 11 巡〉= 実装ノート・受け入れ知見は `docs/08`「ウィザード fpOnly
   ネイティブ化」節。受け入れ発見バグは #102 / #103 として個別解消済み）
   - ステップ: credentials → bucket → provisioning → **fileProvider** → done。「Start syncing」=
     `completeSetup(credentials:bucket:region:)`（シグネチャ置換）が config/Keychain 保存 →
     `FileProviderController.enable()` → signaler 起動を一括保証（保存前 enable は拡張が未設定状態で
     起動するため不可）。config 書込には **`syncMode = .fpOnly` の明示書込を含める**（factoryReset が
     キーを消した後の不在窓を completeSetup が閉じる = #96 正規化書込との二重化。PR #99 レビュー
     指摘 3。**#96 の PR #100 レビュー指摘 2 で現行 completeSetup に前倒し実装済み** — #97 の
     シグネチャ置換時に維持する）。bookmark 発行・`syncRootPath`/`syncRootBookmark` 書込は削除
   - 設定画面「.syncignore」セクション（ソース = `engine.activeIgnorePatterns`・fpOnly では engine が
     恒常 nil のため常に「No .syncignore patterns」表示 = パターンが実効なのに空表示の誤情報）は
     **静的案内へ置換**（ユーザ確定 2026-08-08・PR #99 レビュー指摘 4）: パターン一覧を撤去し
     「除外パターンは **Tide フォルダ（Finder サイドバー「場所」の Tide）**内の `.syncignore` で管理
     （新規ファイルにのみ適用）」の案内 + Finder で開く導線へ（「同期フォルダ / Sync Folder」呼称は
     #96 で廃止するため案内文言に使わない。再レビュー指摘 10）。実効は FP createItem 側（`ManifestIgnoreCache`）で維持・一覧表示の復権が
     必要になったら別 Issue。「Excluded patterns (built-in)」セクションは静的定数ソースのため対象外
   - `.syncignore` seed は **S3 直書きへ変更**（ユーザ確定: 新規バケット〈`getIndex() == nil`〉限定・
     `files/.syncignore` PUT + `ManifestUpdater.updateFileEntry(base: nil)` 合流・best-effort 非致命）
   - ウィザード UI の folder 系コードは物理削除してよい（**温存の線引き** = 温存対象は folderSync 復帰
     資産であるエンジン側。ウィザード UI は git revert で丸ごと戻せる）。再許可パネル文言キーは
     温存デッド経路が参照するため残す
   - security 記録: 新規セットアップは security-scoped bookmark を発行しない旨を `security/low.md` L1 +
     `security/README.md` へ
3. **#98 旧同期フォルダ `~/Tide` 削除 + docs/security の v0.3.0 反映**（ops + docs・✅ 実施済み
   2026-08-17〈実施記録 = `docs/08`「v0.3.0 … #98 実施記録」節〉）
   - **`rm -rf ~/Tide` 一択・ゴミ箱経由禁止** — 温存する `syncRootBookmark` キーがゴミ箱内の実体を
     ファイル ID で追跡し続け、将来の revert 復帰時に `~/.Trash/Tide` への同期再開になるため
     （#98 時点で folderSync boot は到達不能だが、revert 経路を温存する限り現実の危険。
     PR #99 レビュー指摘 7）→ 実施時は当該キー自体が消滅済みだったが防御として手順を維持
   - ~~**温存（触らない）**: App Group の `db.sqlite` / `-wal`・`shard_state`・defaults の
     `syncRootPath` / `syncRootBookmark` キー~~ → **実施時点で全て消滅済みと判明**（#97 受け入れの
     factoryReset 起因。上記「位置づけ」末尾と revert 復帰ランブック追記を参照）。当時の温存理由
     （revert 資産 = FileRecord 群 / etag 差分・DBFreezeWatch は「不在 → 出現」も WARN 対象・
     死にキーの defaults 手術は事故源。PR #99 レビュー指摘 5）は記録として残す
   - `MARKETING_VERSION` → 0.3.0・docs 一式反映（対象と内容の表は #98 本文）→ ✅ 同一 PR で反映

## pull がローカル削除を復活させる（✅ 解消 2026-07-18・Issue #68）

上記バッジ受け入れ（2026-07-15）と同じテストセッションの factoryReset 後クリーンアップで実発生した**既存挙動**（バッジ機能とは無関係）。追跡済みファイルをローカルで削除した直後、その削除がマニフェストへ伝播する**前に**定期 pull（既定 3 分間隔）が走ると、pull がファイルを再ダウンロードして**復活**させていた（02:43 / 02:46 の pull で削除済みテストファイルの再取得を OS ログで確認）。

- **原因**: `ThreeWayMerge.decide` の `(.absent, _?)` 分岐が base を見ず無条件 `.download`。`base == remote`（前回同期からリモート不変・ローカルだけ欠落）は 3-way 的に「ローカル削除の伝播待ち」だが、クリーンインストール復旧（base なし → 取得）に振った判定が削除伝播とのレースを生んでいた。
- **修正**: `local == .absent && remote != nil` を base で分岐。`base == remote` → 新ケース `.awaitLocalDeletePropagation`（pull 側は info ログのみの no-op・**FileRecord は温存** = scan の削除検出が record vs 実ファイルの突合であるため）。`base == nil`（未追跡＝クリーンインストール復旧・再セットアップ）と `base != remote`（削除後にリモート変化＝リモート勝ち）は従来どおり `.download`。オフライン中 / アプリ停止中のローカル削除は起動時フルスキャンが削除検出を担うため取りこぼしは生じない。判定→I/O の配線・意味論は `docs/04`「競合解決」節と判定表を参照。
- **回帰**: `ThreeWayMergeTests`（判定表に `("A", .absent, "A") → .awaitLocalDeletePropagation` ほか）+ `ReconcileWiringTests`（`testAwaitLocalDeletePropagationDoesNotResurrect` = 非取得 + FileRecord 温存 / `testDownloadWhenLocalDeletedButRemoteChanged` = base != remote は取得）。
- **残る相方 = Issue #69 ✅ 解消済み（2026-07-18）**: 再セットアップ直後の**採用未了ウィンドウ**（base 自体がまだ無い）を、event 側「未追跡 ∧ リモート既知（直近 pull の `remoteKnownPaths`・シャード単位マージ）∧ ignore 非該当 → delete enqueue」（`shouldPropagateDeletion`）+ pull 側「record 無し × ローカル不在 × delete 行 pending → 取得しない」（`hasPendingDelete`）の 2 点セットで解消。scan への展開は禁止（復旧中の未 DL ファイル全消し事故）。残余（初回 read() 前の数秒窓・採用途中の再起動後）は「一度復活 → 再削除で収束」として許容（ユーザ確定）。詳細は `docs/08`「リモート削除の取り扱い」・`docs/04a` #68 節末尾。

## ファイル → 同名ディレクトリ置換で FSEvents 同期が壊れる（2026-07-04 発見 = Issue #52・同日修正）

M5 Phase 4 実機受け入れの種別変化エッジテストで発覚した**本体コア（FSEvents モード）の既存バグ**（M1〜M4 から存在。Phase 4 のコードは無関係）。

- **再現**: 同期フォルダで `rm x.txt && mkdir x.txt && echo hi > x.txt/inner.txt`
- **メカニズム**: ① FSEvents イベント処理が置換後のパス（ディレクトリ）を「変更 = アップロード」と分類し、`NoFollowFileReader` の read が **EISDIR（errno 21）で 5 回失敗 → give-up**（ディレクトリは open 自体は成功し、最初の read で EISDIR になることを実測確認）。**旧ファイルの S3 delete が発行されない** → ② マニフェストに `x.txt`（ファイル）と `x.txt/inner.txt` が両立する不整合が残る → ③ 次の pull が「リモート = ファイル / ローカル = ディレクトリ」を競合と判定し、ローカルのディレクトリを `(local copy …)` にリネームしてファイルを復元 → ④ 以降、`x.txt/inner.txt` のダウンロードが「親名がファイルで塞がっている」（NSCocoaError 516 / POSIX 17）で**毎 pull 失敗し続ける無限エラーループ**（自己回復しない。`inner.txt` の `FileRecord` が残存するため未変化シャードでも DB 再合成で毎 pull reconcile に乗る）。
- **データ損失は無い**（③ の競合コピーが中身を保全 = 温存原則は機能）。
- **解消（2026-07-04・Issue #52）**: 三層で修正。詳細は `docs/04a-SYNC-LOGIC-FOLDERSYNC.md`「ファイルが同名ディレクトリへ置換された」節。
  1. **FileWatcher がディレクトリイベントを通す**ようにした（rm+mkdir の合流イベントは FSEvents がフラグを OR 合成するため、IsDir を弾くと検出が timing 依存になる。symlink skip は維持）。
  2. **イベント分類で種別変化を検出**: path が今ディレクトリ ∧ 追跡中なら旧ファイルの delete を `.replace` で enqueue（誤分類 upload 行も潰す）→ フルスキャン発火で配下を拾う（`mv 既存dir path` は子のイベントが出ない）。delete を先に enqueue するのでキュー順序上も delete → 子孫 upload。
  3. **Uploader の防衛**: `NoFollowFileReader` が init の fstat で `FileOpenError.isDirectory` を投げ、`processUpload` が notFound と同様に delete へ変換（スキャン enqueue 済み行・stale 行の救済）。
  - 追加で調査中に発見した **2 台目取り残し**も修正: 不整合（または修正後の正常な伝播窓）で別端末が pull すると、配下 DL の 516 失敗が `createDirectory`（再 arm 付き streaming catch の外）で起きるためシャードキャッシュが「取得済み」のまま残り、`FileRecord` の無い端末では DB 再合成にも乗らず**エラーの無いまま恒久停止**していた。→ `Downloader.download` のローカル適用（親 dir 作成 → move）失敗で tmp/行を破棄 + `invalidateShardCache` で再 arm し、delete 伝播後の次 pull で自己回復するようにした。
  - テスト: `ScanEventWiringTests`（enqueueDelete の .replace 配線）/ `UploaderTypeChangeTests`（upload → delete 変換）/ `NoFollowFileReaderTests`・`HashCalculatorTests`（isDirectory）/ `DownloaderTests`（ローカル適用失敗の再 arm）。
  - **PR #53 レビュー対応（2026-07-05・8 指摘 + nits 2 すべて確認・対応）**: ① 消失フォールバックの delete を追跡中パスに限定（一過性 dir の無条件 delete 防止） ② 再 arm を [prune 順序] と同順化（invalidate 成功 → 行/tmp 破棄） ③ **鏡像 = dir → file 置換も検出**（`enqueueDescendantDeletes`＝PK 範囲比較で配下の追跡行を delete へ） ④ 再 arm をブロック系エラー（EEXIST/ENOTDIR/516/-16 = `isBlockedByPathTypeChange`）に限定（非自己回復失敗の毎 pull フル再 DL 化防止） ⑤ Uploader の delete 変換に ENOTDIR を追加（catch 統合） ⑥ フルスキャンを「削除検出 → upload」の 2 段 enqueue 化 ⑦ 種別変化分岐に再入ガード（delete 行既存なら no-op）+ `triggerFullScan` の coalescing ⑧ DL 適用の removeItem 前にディレクトリ化を再確認（-16 で中断 → 再 arm・新 dir ツリーを再帰削除しない）。詳細は `docs/04a`。再レビュー（全 10 件 FIXED 確認）の残課題 1 + 任意 nit 2 も対応: 鏡像分岐の子孫 delete にも行単位の再入ガード（delete 行既存ならスキップ＝attempts 巻き戻し防止）/ `fetchReadyItems` に id タイブレーク（同時刻 enqueue の delete 先行を形式化）/ 統合 catch のログに理由（`FileOpenError` の記述）を付記（判定は `isPathNoLongerRegularFile` プロパティへ集約）。
- **FP 側の残課題（✅ 再テスト済み 2026-07-05・結果 = 受理されない）**: コア修正（#52/#54）マージ後の実機再テストで確定。**fileproviderd は同一 identifier の kind（file/dir）変化を、単一世代 diff の update としては受理しない**。
  - **dir → file**: 拡張が正しいファイル item（サイズ・dl:fault）を返しても、materialize 契機の `fetch-metadata` を fileproviderd が `FileTreeError 12 "itemKindMismatch"` で拒否 → `materializationFailed` → バックオフ付き再試行（16s/20s/42s…・ホットスピンではない）。ドメイン側プレースホルダは旧 dir のまま残り、配下列挙は "Stale NFS file handle" になる（ゾンビ化）。
  - **file → dir**: エラーは出ないが親 item の update が適用されず旧ファイル表示のまま。新しい子 item の insert は `⧗parentCreation`（親の dir 化待ち）で保留され続ける。実例: 深夜受け入れで kind 変化した `y.txt` は、実同期ルートが dir になった後も FP ドメインでは旧 2 バイトファイル表示のまま約 18 時間滞留していた。
  - **世代を跨いで delete → insert に分かれた場合は正常に収束する**: 同夜の `x.txt` は旧ファイルの delete が先行世代で処理された後、dir 版が `FP snapshot mutation: insert` として取り込まれ、現ドメインで正しく dir 表示。
  - **障害は item 単位に閉じる**: kind 不一致 item が居座っても working set の他 item への追従は継続する。**該当 item をマニフェストから削除すれば delete は正常に受理され、ゾンビはドメイン作り直し不要で解消する**（実機確認: mirror.dir / mirror2.dir / typeflip.txt の 3 ゾンビが削除伝播で全て消滅）。
  - **恒久対処（✅ Phase 5-1 で解消 2026-07-06）**: 採用したのは **item identifier への kind 織り込み**（ファイル = `f:<path>` / ディレクトリ = `d:<path>`。旧 `p:<path>` を置換）。kind 変化 =「旧 kind ノード（旧 id）の delete + 新 kind ノード（新 id）の update」となり、同一 id 合成の余地が構造的に消える。**分解配信は 3 形態すべて実機で不受理と確定**したための最終手段: ① 単一レスポンス内の delete→update（fileproviderd が id 単位で ingest 合成し delete が勝つ = item 消失 + 子の ⧗parentCreation 滞留） ② moreComing ページ分割（全ページが 1 つの reconcile バッチに合成・同結果） ③ 中間 anchor 確定 + 自己 signal の別セッション分割（22ms 差でも合成された。file→dir 方向は 9ms 差で通る場合もあり = タイミング依存で本番不適）。実機受け入れ: 強制単一世代（拡張 STOP/CONT で delete/upload を 1 世代 diff に畳む）での file→dir / dir→file / materialize 済み item の 3 方向すべて収束・エラー 0。移行知見は下方「Phase 3 PoC の既知の癖」の identifier スキーマ項を参照。設計詳細は `docs/08`。

## スキャン走査の symlink `skipDescendants()` 誤用で隣接ディレクトリが走査から脱落（2026-07-05 発見 = Issue #54・同日修正）

Issue #52 の実機受け入れ中に発見した **M1 からの潜在バグ**。同期ルート内に symlink が 1 本あるだけで、走査順（APFS のハッシュ順）次第で無関係な隣のディレクトリのサブツリーが走査から脱落していた。

- **実機発現**: 同期ルート直下の file-symlink 存在下でフルスキャンが走り、ローカルに実在する追跡ファイル `x.txt/inner.txt` が「見つからない」と判定され **S3 へ誤 delete**（他端末には削除として伝播し得る静かなデータ損失系。版履歴からは回復可・ローカルは無傷）。
- **根因（実験 3 本で確定）**: ① deep enumeration は symlink（ディレクトリリンク含む）へ**そもそも再帰しない**＝symlink での `skipDescendants()` は不要 ② 現在 item がファイル（symlink）のときに呼ぶと**無関係な隣接ディレクトリ**への再帰がスキップされる（決定的に再現） ③ ディレクトリ item での正規使用（機密網 dir スキップ）は正常。C2 対策（2026-05-24）当時の「enumerator はディレクトリへの symlink を既定で辿る」という前提が誤りだった（`security/critical.md` C2 の修正注記参照）。
- **解消（2026-07-05・Issue #54）**: `performFullScan` / `loadLayeredIgnore` の symlink 分岐から `skipDescendants()` を除去（`continue` のみ。symlink 非追従の安全性は enumerator の仕様で維持）。回帰テスト `FullScanSymlinkTests` は実 SyncEngine + 実ツリー（file-symlink 12 本 × 子ファイル入り dir 12 個 + **root 外の機密ディレクトリを指す dir-symlink 1 本**）で「全ファイル走査 + 誤 delete ゼロ + 全 `.syncignore` ロード + **dir-symlink 配下が同期対象/層状マッチャに一切乗らない（C2 の非追従挙動のピン留め）**」を固定し、**旧実装では両テストとも赤になることを確認済み**。列挙順（APFS ハッシュ順）依存の事象のため、「symlink の後に未走査ディレクトリが並ぶ＝旧実装が失敗する条件」を前提条件アサーションで検証し、環境変化による回帰ガードの静かな失効も検出できるようにした（PR #55 レビュー ③④）。

## ストレージバックエンド移植性（Cloudflare R2 / Google Cloud Storage）— 将来の任意検討（Issue 化せず本メモで追跡）

現状 `Tide/S3/`（`S3Client`/`Uploader`/`Downloader`/`ManifestReader`）は aws-sdk-swift と AWS S3 の機能に密結合。将来 R2 / GCS へ広げる場合に「すでに塞がっている機能」を 2026-06 時点の公式ドキュメント調査で評価した結論を記録する（**0.2.0 では実装しない**）。

**最 load-bearing な依存 = オブジェクトバージョニング。** 版指定取得（`GetObject(versionId)`）・版列挙（`ListObjectVersions`）・delete marker が、版履歴 UI / 過去版復元（M2・M4）・削除済み復元（M4「Deleted files」）・**アップロード競合解決（#25 = `Downloader.download(versionId:)` で相手版を取り直す不変条件**, CLAUDE.md §7）・削除の非破壊セマンティクス（`DeleteObject`＝delete marker）・ライフサイクル「旧版/marker 失効」に全面的に効いている。`docs` も「S3 versioning mandatory」と明記。

### R2 — 土台が塞がっている（再設計が必要）
R2 は S3 互換 API でも**バージョニングを一切持たない**（公式確認・高確度）。版が無いので版履歴・過去版復元・削除済み復元・#25 の versionId 取得が**成立しない**。`DeleteObject` は即時・完全削除で delete marker が無く「データ損失 < 重複」原則が崩れる。R2 対応 = R2 が版を実装するのを待つか、**Tide 側で版履歴を自前管理（content-addressed キー + tombstone 論理削除 + 版対応の競合解決）する再設計**の二択。なお TLS 強制ポリシー（#26）は R2 に `PutBucketPolicy` が無いが**非致命実装なので実害小**（R2 は HTTPS 可）。

### GCS — 適応レベルで届く見込み（再設計は不要）
GCS は**ネイティブに版（generation）を持ち**、S3 互換 XML API でも `?versions` 列挙・版指定取得が**報告上は可**（generation を versionId 相当に使用・要実証）。ライフサイクルの noncurrent 失効も XML API で可。ただし以下の**ターゲットを絞った適応**が要る:
1. **削除モデル**: GCS に **delete marker 概念が無い**（削除＝noncurrent 化）。`ObjectVersionHistory.deletedFiles`（`isDeleteMarker` 前提）と削除復元経路を GCS 向けに分岐（「live 版が無く noncurrent 版がある」を削除済みと判定）。
2. **`If-None-Match: *`（存在しなければ作成）** を GCS の `x-goog-if-generation-match: 0` 方式へ（SDK の `*` がそのまま通るか要実証）。
3. **aws SDK の checksum 検証**（2025 以降 GCS interop で非互換）を `when_required` 相当に無効化する設定が必須。
4. **エンドポイント/認証/版ID↔generation マッピングの実証**（aws-sdk-swift × GCS は公式未確認）。
ETag は GCS が MD5/`-n` を保証しない（CRC32C）が、**Tide は sha256 を真実とし ETag を不透明値として往復**しているため影響小（条件付き `If-Match` のシャード楽観ロック=#25 も不透明 ETag で動く）。バケットポリシー・SSE は R2 同様に実害小。

### どのバックエンドでも共通して要る土台
`S3Client` の**ストレージバックエンド抽象化**（エンドポイント注入・認証モデル・**バケット初期設定** `CreateBucket`/`PutBucketVersioning`/`PutPublicAccessBlock`/ポリシー/ライフサイクルを「任意・差し替え可」に）。ここが今いちばん AWS の形に貼り付いている部分。条件付きリクエスト・マルチパート（5MiB/16MiB）・Range・メタデータ・`ListObjectsV2` は R2/GCS とも概ね互換。

### 確度と再評価トリガ
高確度: 版が「R2 に無い」「GCS にネイティブで有る」「GCS に delete marker が無い」「GCS ETag が MD5 でない」。中〜要実証: GCS の S3 互換 API 経由 versionId↔generation が aws-sdk-swift でそのまま動くか、`If-None-Match:*` の扱い、aws-sdk-swift × GCS/R2 の実動。**実装着手する場合は最小 PoC（エンドポイント差し替え + 版列挙/版取得/条件付き作成の 4 操作）で要実証項目を潰してから本作業に入る。** 設計含意: 今後さらにバージョニング前提の機能を増やすほど移植コストが上がるので、R2/GCS が視野にあるなら抽象化境界を早めに意識する。

---

- **C3 後半（✅ 解消済み 2026-06-23・Issue #26 / B）**: HTTPS 強制バケットポリシー。`enforceTLSBucketPolicy()` で `aws:SecureTransport=false` を Deny する statement（`Sid: TideDenyInsecureTransport`）を `BucketPolicyBuilder` で冪等にマージし、セットアップ時＋起動時に**非致命**で適用（SDK 既定 HTTPS の多層防御。他 statement は保持・既存バケット/ドリフトは起動時に自己修復）。`PutBucketEncryption` のバケットデフォルト暗号化のみ optional 据置き（per-object SSE-S3 明示済みで実害なし）。`security/critical.md` C3 / `docs/06` IAM。
- **H3**: 静的 AWS キー → STS / IAM Identity Center への構造的置き換え。M3 以降で要検討。
- **M5 / F3 (L9)**: ✅ 解消済み（2026-06-02）。M3 マルチパート対応で `NoFollowFileReader`（`O_NOFOLLOW` の単一 FD）に置換し、ハッシュ計算と本体読込/パート送信を同一 FD 化＝2 回 open の TOCTOU を構造的に解消。`O_NOFOLLOW` は最終コンポーネントのみ有効（祖先 symlink は別レイヤ）。
- **中断・再開（サブタスク D・進行中）**: D1（`transfer_state` + `TransferStateStore`）/ D2（アップロードの再起動またぎ再開）/ D3（ダウンロードの Range 再開）は ✅ 実装済み（2026-06-04）。アップロードは `MultipartUploader.ResumeContext` で UploadId と完了パートを checkpoint。ダウンロードは `Downloader` が決定的 tmp（`dl-<sha(path)>.part`）＋ `transfer_state`（tmp_path/expected_etag）で、永続行が現エントリ etag と一致すれば `streamObject(rangeStart:)` で `Range: bytes=N-` 再開し、既存プレフィクスを読み直して全体 SHA を復元、最後に必ず期待 SHA と突合。ネットワーク失敗は部分 tmp と行を保持して次回再開、etag 不一致/SHA 不一致/サイズ超過/404 は破棄して仕切り直す。D4 進捗 UI（下記「転送進捗 UI」）と D5（`SyncEngine.start()` 冒頭の `pruneOrphanTransfers` で消えたファイル/古い行/宙ぶらりん UploadId を best-effort 掃除 + `security/low.md` L12 レビュー）も ✅ 実装済み。**PR #4 レビュー反映（2026-06-05）**: download 失敗時に `recordDownloadProgress` を配線して `bytes_done`/`updated_at` を前進（prune の stale 判定が実活動を反映）、fresh の tmp 書込を `O_NOFOLLOW|O_EXCL` 化（symlink 追従窓を解消）、空 etag では再開しないガード、`applyProgress` を純粋関数 `TransferProgress.reduce` に切り出して `TransferProgressTests` で out-of-order 耐性を固定。**実機受け入れチェックリストも全項目消化済み（✅ 2026-06-07・チェックリストは運用ルールどおり削除）＝サブタスク D 完了**。消化中に発見した項目は本節下方の 3 項（L6 実害化／DL prune の invalidate 漏れ（✅ 修正済み 2026-06-07）／毎起動再アップロード（✅ 修正済み 2026-06-08））を参照。詳細は `docs/07-M3-IMPLEMENTATION-GUIDE.md` サブタスク D。
- **サブD PR #4 レビューの据え置き（Low/nit）**: (a) **complete 直後クラッシュで stale UploadId 残（✅ 解消済み 2026-06-25・Issue #33）**: `completeMultipartUpload` 成功 → `clearUpload` の間（DB 書込 1 回分の窓）で kill されると、完了済み UploadId の行が残り、次回 resume の `completeMultipartUpload` が `NoSuchUpload` で空振り（旧挙動では 7 日の stale prune or ファイル mtime 変化まで毎周回リトライ）。本体は S3 に安全に上がっているので Low・自己回復。**修正**: `S3ErrorClassifier.isNoSuchUpload(_:)` を新設し、`MultipartUploader.upload()` の complete を inner do/catch で包む。complete が `NoSuchUpload`（=この UploadId は既に消費済み）なら `headObject(key:)` で本体を確認し、存在 & サイズ一致（`head.size == bytesRead`）なら `PutObjectResult(etag/versionId)` を回収して**成功扱い**（checkpoint クリア）。回収不能（本体なし/サイズ不一致＝MPU が本当に失われた）なら checkpoint を破棄して rethrow＝次回フル再開に委ねる。**併せて経路2 も解消**: MPU が完了前に S3 の 7 日ライフサイクルで abort されたまま再開すると `uploadPart` が `NoSuchUpload` になる。旧挙動の外側 catch は「resume あり & fileChanged でない」で checkpoint を保持し、死んだ UploadId を毎周回再開し続け**そのファイルは変更されるまで永久に上がらなかった**。外側 catch に `isNoSuchUpload` 分岐を足し、死んだ MPU の checkpoint を破棄して次回フル再開に委ねる。回収成功の同一性は `head.size == bytesRead` の一致 + 後段マニフェスト RMW（`ThreeWayMerge.decideUpload`）の競合検出が二重の防壁。テストは `MultipartUploaderTests`（complete 回収/回収不能/uploadPart 失効の 3 ケース）と `S3ErrorClassifierTests`。`docs/04` マルチパート節・`docs/08` 参照。(b) **進捗 begin/end 再順序のゴースト**: 最初の `.begin` Task が最後の `.end` Task より後に実行されると 0% エントリが `stop()` まで残る（純粋 reducer では本質的に塞げない Task 順序問題・ほぼ起きない nit）。
- **中断ダウンロードの自動再開（2026-06-05・受け入れテストで発見 → ✅ 修正済み）**: 旧挙動では中断 DL が**再起動だけでは自動再開しなかった**。`Downloader` の Range 再開機構自体は正しいが、それを呼ぶ pull 経路が中断ファイルを見なかった: `ManifestReader.read()` は**シャードを fetch した時点で `shard_state` に「取得済み」を記録**する（DL 完了前）ため、DL が中断されると (1) そのシャードは次回 pull で「未変化」とキャッシュ判定され S3 から再取得されず未変化シャードは**ローカル DB から再構築**されるが、(2) 中断ファイルは DL 未完で**ローカル DB レコードが無い** → reconcile されず → `Downloader.download`（Range 再開）に到達せず、`transfer_state` 行と部分 tmp が取り残された（クリーンインストール復旧が中断すると一部ファイルが永久欠落しうる重大バグ）。**修正（方針④）**: `SyncEngine.pruneOrphanTransfers` で、prune されない（= tmp あり・新しい＝再開可能な）download 行について、その path のシャードの `shard_state` を invalidate する。**行は削除せず etag を空 sentinel に更新する**（PR #9 レビュー ③）: `cached[S] = "" ≠ remote etag` で必ず再 fetch させつつ、S がリモートから丸ごと消えた場合の removed-shard 検出（`removed = cached − remote`）も温存する（行を消すと S が cached から消え、S 配下の削除伝播が永久に飛ぶ）。空 etag は実 S3 etag と衝突しない。起動時 prune は pull の前に走るので、直後の起動 pull がそのシャードを S3 から再取得 → 中断ファイルを reconcile → 既存 tmp で Range 再開、という既存機構をそのまま再利用する（新たな再開コード経路を増やさない）。同シャードの他ファイルは reconcile で localMatchesRemote → no-op で安全。実機で「shard_state 手動クリア無し・再起動のみ」で Range 再開・SHA 一致を確認。
  - **セッション中の再 arm（PR #9 レビュー ②・✅ 修正済み 2026-06-07）**: 旧挙動では再 arm が**起動時 `pruneOrphanTransfers` でのみ**走り、セッション中の DL ネットワーク失敗はシャードがリモートで変化するか再起動するまで取り残された。**修正**: sentinel 化を `LocalDatabase.invalidateShardCache(forPath:)` に共通化し、`Downloader.download` のネットワーク失敗 catch（部分 tmp を保持する resumable 失敗・`recordDownloadProgress` 箇所）からも呼ぶ→次の poll/wake/network-up pull が再取得→reconcile→Range 再開。**破棄系（SHA/実サイズ不一致・tooLarge・404）は再 arm しない**（決定的に再失敗するためリトライストーム回避＝シャード etag 変化による自然回復に委ねる。`reconcileRemoteEntry` の catch 案を採らなかった理由も同じ）。`DownloaderTests` で再 arm／非再 arm 両スコープを回帰固定。
- **手動「S3 から取得」の pull 中サイレントドロップ（PR #9 レビュー ④・✅ 修正済み 2026-06-07）**: pull 進行中の手動押下は `pendingManualPull` で pending 化し、現 pull 終了後にもう 1 周する（coalescing）。UI は `isRemotePulling`（@Observable）で「Pull from S3」→ スピナー + 「Pulling…」に切替（enabled のまま＝押下が coalescing の入口）。詳細は docs/08「リモート pull の単一ゲート化」と `docs/04a-SYNC-LOGIC-FOLDERSYNC.md` のトリガー節。
- **F1 (L8)**: ✅ 解消済み（2026-06-04）。`.syncignore` の照合から `NSRegularExpression` を廃し、グロブをトークン列へコンパイルして reachable-set DP で評価する線形時間照合（`O(パターン長 × パス長)`、バックトラッキング無し）へ置換＝ReDoS を構造的に解消。`parse` の各上限は防御的サニティ上限として保持。意味論は旧 regex 実装との differential fuzz で同値確認（`SyncIgnoreMatcherTests`）。
- **F4 (H2 UI 残)**: ✅ 解消済み（2026-06-11・M4）。UI の `recentErrors` / `.error` の生 SDK エラー文字列表示を、B 案＝「分類サマリ + 詳細はオンデマンド展開/コピー」で是正。`recentIssues: [SyncIssue]` + `SyncIssueClassifier`（docs/08「構造化エラー」参照）。**`VersionHistoryModel.errorMessage` の生エラー表示は別面として残存**（復元 UI は操作直後の文脈でデバッグ実利が大きく据え置き。他人配布前に再評価。`security/README.md` 参照）。
- **アップロード側の並行更新検出（last-writer-wins ギャップ）（✅ 解消済み 2026-06-23・Issue #25 / A）**: M3 サブ C で競合解決を `ThreeWayMerge` に形式化したが、適用は pull/削除側のみだった。同一ベースから 2 台が編集すると後勝ちでマニフェストが上書きされ、先に上げた側は次回 pull で「local == base＝未編集」判定で相手版を取り込み、ローカル編集がワーキングコピーから消えていた（S3 バージョン履歴には残る）。**修正**: 純粋判定 `ThreeWayMerge.decideUpload` を追加し、`Uploader.ManifestUpdater.updateFileEntry` が書込シームのフェッチ済みシャード（追加 GET なし）で並行更新を検出して `SyncError.uploadConflict` を投げる。`SyncEngine.resolveUploadConflict`（pull 側 `.conflictThenDownload` と対称・回復可能順序）がローカル編集を `(local copy …)` へ退避し、リモート版を **versionId 指定**で正規パスへ取得し直す。詳細・残存レース（orphan version / 両者コピー＝いずれも data loss でない）は `docs/04-SYNC-LOGIC.md`「アップロード側の並行更新検出」と `docs/08-IMPLEMENTATION-NOTES.md` を参照。計画立案中に発見した 3 つのデータ安全論点（versionId 取得必須 / リネーム≦キュー行除去 / 解決 download は path 基準キュー削除しない）は `CLAUDE.md` §7 の不変条件として固定。テストは `ThreeWayMergeTests`（`decideUpload` テーブル）+ `UploaderConflictTests`（解決の結合・BUG1/BUG2/RISK3 回帰）。
- **reconcile/削除/scan の配線部が未結合テスト（[#30] / D1・✅ 解消済み 2026-06-27）**: `ThreeWayMerge.decide` / `ChangeDetector.preDecision`/`postHash` の純粋ロジックは全分岐網羅済みだったが、その判定 → 実 I/O（download / DB write / enqueue / 削除）の switch マッピングは結合テストが無く、取り違え（データ損失 / 再アップロードストーム / 無エラー乖離に直結）を回帰検出できなかった。Issue #25 / A が導入した「`nonisolated static`/struct + 依存注入 + 実 temp DB + フェイク S3（`FakeRangedDownloadClient`）」型を 4 配線へ横展開して解消した（PR #3 指摘 2 / PR #12 nit-3。配線テストは PR #11 で実欠陥 `clearUnknownDirections` を掘り当てた前歴あり）。
  - **削除側**: `Downloader.applyRemoteDeletion` は struct メソッドで db/syncRoot 注入済み・S3 アクセス無し＝**プロダクトコード無変更**で `RemoteDeletionTests` を追加（`.deleteLocal`/編集済み温存/未追跡温存/unreadable 温存/symlink 削除拒否/孤児掃除）。
  - **pull 取り込み側**: `SyncEngine.reconcileRemoteEntry` を `resolveUploadConflict` と同型で `nonisolated static` へ純粋移設（@MainActor 固有の通知/recentIssues は注入クロージャ `postConflictCopy`/`recordIssue` で配線・@MainActor 側は薄いラッパ）。`ReconcileWiringTests`（download / 上書き / `.localMatchesRemote` は download せず markSynced・mtime はローカル stat 実値 / `.conflictThenDownload` は退避→通知→取得の順 / reconcileIsNoop ゲート / 除外 / 不正パス）。
  - **scan/event 側**: `performFullScan` / `processEventToQueue` の「per-file 判定 → mtime CAS / enqueue」と削除検出を `nonisolated static`（`classifyLocalChange` / `enqueueUpload(onConflict:)` / `enqueueScanDeletions`）へ純粋移設（ツリー走査・symlink skip・PathValidator・foundPaths 簿記・Task.detached/off-main は元関数に残す）。`ScanEventWiringTests`（preDecision/postHash → CAS の各分岐・CAS の sha 並行更新 no-op・onConflict ignore(scan) vs replace(event) の差・削除集合差分）。
  - **純粋移設の担保**: 各リファクタ直後に既存テスト全通で振る舞い不変を確認し、新規テストはフェイルファースト（分岐を故意誤配線して落ちる）で配線検出力を確認。
  - **残ギャップ（直接駆動面なし＝スコープ外）**: `.syncignore` 変更時の `reloadIgnoreMatcher` + `triggerFullScan` ディスパッチ、event の `.deleted` / file-gone → `enqueueDelete` は @MainActor private に残り未カバー。巨大クロージャ全体の抽出・単一走査リライトも本タスクでは行わない（下記「効率: ツリー二重走査」参照。**走査本体の抽出 + 直接駆動テストは #64 で ✅ 2026-07-21 解消**＝`walkSyncTree` / `classifyAndEnqueue` / `FullScanSinglePassTests`。event の `.syncignore` ディスパッチは patch 化されたが @MainActor ディスパッチ面自体は残存）。`UploaderConflictTests` 冒頭注記の D1 負債 (a)(b) も @MainActor ディスパッチ面として残存。
- **ローカル hash 経路の symlink 追従の一括 NoFollow 化（[#31] / D2・✅ 解消済み 2026-06-27）**: scan / event の SHA ゲートと `Downloader.currentLocalSha`（reconcile 経路）の `HashCalculator.sha256(of:)` は `O_NOFOLLOW` なしで、チェック〜hash の間の symlink 差し替えでリンク先を読みえた（帰結は無害＝hash 一致なら mtime 修復のみ・不一致なら enqueue → Uploader の `NoFollowFileReader` が ELOOP 拒否、だが安全側に寄せる。PR #12 nit-2）。**対応**: ストリーミング SHA を `O_NOFOLLOW` で計算する `HashCalculator.sha256NoFollow(of:)`（`NoFollowFileReader` を 1 回 open しチャンク破棄でメモリ一定）を追加し、ローカル hash 経路を寄せた — ① `SyncEngine.computeHashDetached`（#30 後は scan/event の SHA ゲート + reconcile の localState 判定が共有する 1 箇所）、② `Downloader.currentLocalSha`（reconcile 早期 return）、③ `Downloader.applyRemoteDeletion` の localState（既存 `isSymbolicLink` ガードの後段 TOCTOU 窓も塞ぐ belt-and-suspenders）。symlink は ELOOP で弾かれ、scan/event は `nil → enqueue`、reconcile/削除は `unreadable →`（pull）`conflictThenDownload` /（削除）`keepLocalRemoteDeleted` の安全側へ倒れる。テストは `HashCalculatorTests`（NoFollow が通常ファイルで FOLLOW と同値・空ファイル・symlink 拒否 `FileOpenError.isSymbolicLink`・不在 `notFound`）。**`RestoreService` の localSha（手動復元経路）は対象外**: 既に `!PathValidator.isSymbolicLink` ガードで symlink を hash しない設計＝本件の「ガード無し・O_NOFOLLOW 欠如」パスではなく、Issue のファイルリストにも含めていない（手動操作・別文脈なので据え置き）。`Uploader` は元から `NoFollowFileReader` 単一 FD（M5 / F3 / L9）。
- **L1**: App Sandbox 化。security-scoped bookmark + entitlement の正規対応は M3+。
- **L6（✅ 修正済み 2026-06-09）**: 書込中ファイルの torn upload + in-flight collapse。**2026-06-07 の受け入れテストで実害再現**: 成長中の 1.2GB を watcher が拾い 850MiB 時点の千切れた内容をアップロード、書込完了後の再 enqueue が処理中行との `UNIQUE(path)` collapse で飲み込まれて無エラー乖離になった。**真因は 2 欠陥**（当初疑った `DebounceQueue.fire` の並行は無関係＝`handleDebounced` は `@MainActor`＋GRDB 単一ライタで直列）: ① 完了/失敗処理がキュー行を `path` 基準で削除 → 処理中に置換された新 id 行を巻き込み消去。② 成長中ファイルの torn read。**修正（3 コミット）**: ①→キュー行ライフサイクルを **`item.id` 基準**に統一（新行は巻き込まれず次周回で自己修復）。②→**安定化ゲート（A-detect）**: 単一 FD で読了後に再 `fstat` し size 変化 or mtime 前進なら torn とみなし、シングルパートは PUT 前・マルチパートは complete 前に弾く（`SyncError.fileChangedDuringUpload`、`StabilityCheck`）。安定しないファイルは give-up させず延期＋未バックアップを 1 回可視化（docs/08「torn upload と in-flight collapse の解消」参照）。`security/low.md` L6 / `docs/04a-SYNC-LOGIC-FOLDERSYNC.md`。
- **DL prune の clear 分岐がシャードキャッシュを invalidate しない（2026-06-07 受け入れテスト §6-2 で発見 → ✅ 修正済み 2026-06-07）**: DL 中断後に tmp が消えている（または stale）場合、旧挙動の `pruneOrphanTransfers` は `transfer_state` 行を削除するだけで `invalidateShardCache(forPath:)` を呼ばず → FileRecord 無し + `shard_state` は実 etag のまま → 当該ファイルはシャードがリモートで変化するまで**永久に再 DL されなかった**。**修正**: clear 分岐でも行を落とす**前に** invalidate を実行（resumable 分岐と対称）。invalidate 失敗時は行を消さずに continue（行が残れば次回起動の prune が再試行＝自己回復。先に行を消すと取り残しが再発するため順序が本質）。回帰テストのため prune 本体を `SyncEngine.pruneOrphanTransfers(db:store:syncRoot:now:abortUpload:)`（`nonisolated static`・依存注入）に切り出し、`TransferPruneTests`（実 DB + abort フェイク）で clear（tmp 消失/stale）・resumable・upload 全分岐の「分岐 → 実 I/O」配線を回帰固定（`security/low.md` L12 の「prune 結合テスト未整備」据え置きも同時解消）。**PR #11 レビュー反映**: `default:` 分岐（未知 direction・enum + DB CHECK の二重で到達不能）にも同じ「invalidate 先行・失敗なら行温存」ガードを適用して不変条件「download 行を落とす前に必ず invalidate」を全分岐化（Low-1。テストは `PRAGMA ignore_check_constraints` で破損 DB を模擬）、clear の成否どおりにログを出し分け（nit-2）。テスト追加で旧 `default:` 分岐の潜在欠陥も判明: `clearUpload`/`clearDownload` は direction フィルタ付きのため未知 direction 行にはマッチせず「安全側で除去」が実際には何も消せていなかった → `TransferStateStore.clearUnknownDirections(path:)` を新設して除去を実効化（同一 path の正当な upload/download 行は触らない）。
- **PR #11 レビューの据え置き（nit）**: 「invalidate 失敗 → 行温存」の自己回復経路がテスト未カバー（具象 `LocalDatabase` に失敗注入面が無い）。invalidate を `abortUpload` 同様のクロージャ注入にすれば固定できるが、注入面が増えるコストとの見合いで据え置き（PR #11 nit-4）。stale tmp は invalidate 恒久失敗時に残り続けるが「取り残し防止 > tmp litter」のトレードオフとして許容（nit-3・コード内コメントに明記）。
- **フルスキャンが同期済みファイルを毎起動再アップロードする（✅ 修正済み 2026-06-08）**: 原因は **mtime の精度不一致による自己持続サイクル**: ① Uploader は DB にサブ秒精度の stat mtime を格納、マニフェストは ISO8601 秒精度（fractional なし）。② すべての pull が全 entry を reconcile し、内容一致（`.localMatchesRemote`）でも `Downloader.download` の早期 return → `markSynced`（当時 `updateDBEntryWithoutWrite`）が **DB mtime をマニフェスト由来の秒切捨て値で上書き**（`ManifestReader` は未変化シャードも DB から `ISO8601.format` で再合成するため**毎 pull 汚染**）。③ 次回起動スキャンの `< 0.001` 比較が外れ enqueue（docs/04a 仕様の SHA ゲートが未実装だった）。④ 無条件アップロード → シャード etag 変化 → 次 pull で再汚染。**修正（2 層）**: (1) 根本 = `markSynced`（当時 `updateDBEntryWithoutWrite`）がローカル stat 実値を記録（docs/08「mtime の不変条件と SHA ゲート」参照）。(2) 安全網 = docs/04a 仕様の SHA ゲートを `ChangeDetector` + CAS で実装（汚染済み既存 DB も初回スキャンで自己修復）。回帰テストは `DownloaderTests`（早期 return の stat 記録・fail-first 確認済み）/ `ChangeDetectorTests` / `LocalDatabaseTests`（CAS）。
- **pull が毎回（最短 3 分毎）全ツリーを 2 回 hash + 全行 DB write する（✅ 解消済み 2026-06-16・M4 perf）**: 旧挙動では `performRemotePull` が remoteMap 全 entry（未変化シャードの DB 再合成分も含む）を `reconcileRemoteEntry` に通し、`ThreeWayMerge` 用と `download()` 早期 return 用に**毎 pull 全ファイルをハッシュ**＋内容一致でも `markSynced`（当時 `updateDBEntryWithoutWrite`）で全行 DB write していた（しかも reconcile の hash は `@MainActor` 上でメインスレッドをブロック＝pull 中の UI ジャンク源。`processEventToQueue` だけ `Task.detached` で逃がしていた）。**修正（docs/08「reconcile 入口の stat ゲート」参照）**: ① reconcile 入口に純粋関数 `ChangeDetector.reconcileIsNoop`（preDecision == .skip かつ DB が entry を sha/etag/versionId そのまま反映）で**証明可能な no-op をスキップ**＝steady-state では hash も DB write もしない、② `.localMatchesRemote` を `download()` から分離して専用 `Downloader.markSynced` へ（hash 二度目を排除・実際に修復が要る時だけ DB write）、③ 残る hash を `Task.detached(priority:.utility)` へ逃がしメインブロックを解消。`ChangeDetectorTests` で全分岐固定。**M4 完了**（残りの reconcile/scan 配線結合テスト・per-entry DB read のバッチ化は別項の据え置きのまま）。
- **ネスト `.syncignore`（[#27] / C1・✅ 解消済み 2026-06-25）**: ディレクトリごとの `.syncignore`（git 風の階層的オーバーライド）に対応した。同期ルート配下の全 `.syncignore` を収集し、対象パスの祖先ディレクトリの `.syncignore` を**浅い→深い順**に合成して判定する（深い層が浅い層を上書き＝単一ファイル内の last-match-wins を階層へ拡張）。実装: `SyncIgnoreMatcher.evaluate` を三状態（`unmatched`/`ignored`/`included`）化し、新 `LayeredSyncIgnore`（`[dir 相対パス: SyncIgnoreMatcher]` を束ねる `Sendable` 値型）が層合成を担う。各層には「その層のディレクトリからの相対パス」を渡すのでパターンはそのディレクトリにアンカーされる。`IgnoreDecision.shouldSkip` は `LayeredSyncIgnore` を受け取り、自己保護はネスト `.syncignore`（末尾 `/.syncignore`）にも拡張（`isSyncignoreFile`）。**キャッシュ戦略は「変更時フル再構築」**: in-memory の dir→matcher 辞書がキャッシュ本体で**評価ホットパスは I/O ゼロ**（祖先 dir を辞書引きするだけ）。辞書の再構築（ツリー再走査）は起動時と実際の `.syncignore` 変更時のみ — ローカル `.syncignore` 変更は FSEvents（`isSyncignoreFile`）で、リモート由来は pull が `.syncignore` を触ったときだけ（過大近似で取りこぼし防止）。定常 pull / 通常ファイル編集ではツリーを再走査しない。ツリー走査は symlink 非追従・機密網ディレクトリ丸ごとスキップ・`LayeredSyncIgnore.maxFiles`(1000) で有界。Settings はディレクトリ単位にグルーピング表示（`directoryGroups`）。テスト: `SyncIgnoreMatcherTests`（三状態 + ネスト/オーバーライド/否定/相対アンカー）/ `IgnoreDecisionTests`（ネスト自己保護・機密網優先・深い層再包含）。`docs/07` サブタスク B / `docs/08` 参照。
  - **残課題（従来どおり据え置き）**: 親ディレクトリが除外された配下のファイルを `!` で再包含する gitignore の挙動（「除外ディレクトリ配下は再包含できない」）は本対応でも厳密には再現しない。同一階層・別階層の否定は正しく動く。
  - **効率: `.syncignore` 変更時・起動時のツリー二重走査（PR #39 レビュー指摘・[#64]・✅ 解消済み 2026-07-21）**: 旧構成では `loadLayeredIgnore`（discovery 走査）と `performFullScan`（scan 走査）がどちらも syncRoot 配下を全列挙して `resourceValues`（≒ `stat`）し、①起動時（`start()` の `reloadIgnoreMatcher()` → `triggerFullScan()`）と ②ローカル `.syncignore` 保存時（FSEvents の同）の 2 経路で**同じツリーを 2 回フル走査**していた（flat な `FileManager.enumerator` は子の列挙順不定で「dir の `.syncignore` を配下ファイル評価より先に読む」を保証できない鶏卵があり、単純畳み込み不可だった）。**解消**: `performFullScan` の走査本体を**ディレクトリ再帰下降**（明示スタックの反復 DFS）の 2 フェーズ（`walkSyncTree` = FS 走査 + 層辞書構築・DB 非接触 / `classifyAndEnqueue` = per-file 判定 + 2 段 enqueue。いずれも `nonisolated static` + 依存注入・`Tide/Core/SyncEngine+FullScan.swift`）へ書き換え、各 dir 進入時にその `.syncignore` を読んで層辞書へ加える git モデルで単一走査化した。走査副産物の層辞書は**分類フェーズを待たずフェーズ間で世代ガード付き publish**（起動時・`.syncignore` 変更時の先行 `reloadIgnoreMatcher()` は撤去。起動時の「matcher 空」窓は旧 discovery 相当のまま）。event 経路は**変更された 1 枚だけのインプレース patch**（`patchIgnoreLayer` + `LayeredSyncIgnore.updatingLayer`・走査ゼロ）で「保存直後〜scan 完了の窓」を閉じる（窓を放置すると、ビルド中に `build/` を追記したケースで窓中の生成物が upload → 恒久追跡化し得た）。列挙失敗は root = 全体中断（旧実装の「黙って空 → 全ファイル誤 delete」も封鎖）/ 配下 dir = subtree skip + **削除検出のみ抑止**（`scanIncomplete`・`recordIssue` 可視化）。`.syncignore` 読込の共通ゲート `readSyncignoreLayer` は resolveSafely + lstat 相当の regular file 確認（symlink / FIFO 拒否）+ 256KB。**走査本体のテスタブル化も同時に実施**（#30 の残ギャップ解消）: `FullScanSinglePassTests` + `SyncEngineIgnorePatchTests`。`loadLayeredIgnore` は pull 末尾（リモート由来 `.syncignore` 変化時）専用に残置し、こちらも世代ガード + stale 時はフルスキャンへフォールバック。PR #74（レビュー指摘 高 1 = FIFO 恒久停止回帰・高 2 = 列挙失敗の巻き添え・中 3 = 起動時窓拡大・低 4 = reload の stale 上書き・nit 5 = 空パターン正規化、をすべて反映）。詳細は `docs/08`「フルスキャンの単一走査化」節。
  - **据え置き（PR #74 再レビュー補足・対応不要と合意）**: `readSyncignoreLayer` の「`attributesOfItem`（regular file 確認）→ `Data(contentsOf:)` の間に regular file を FIFO へ差し替えられる」TOCTOU 窓は残存する（旧実装の enumerator prefetch → read と同形＝#64 での後退ではない）。完全に閉じるなら `NoFollowFileReader` 系の `O_NOFOLLOW | O_NONBLOCK` open へ寄せる（Uploader の単一 FD 方式 = M5 / F3 / L9 と同系の将来課題）。
- **M4 復元 UI の据え置き（2026-06-10）**: (a) **S3 内 CopyObject 方式** ⏸ **当面対応しない（2026-07-01・user 判断・#29 クローズ "not planned"）**: 巨大ファイルをローカル往復させない復元。マニフェスト整合（sha256/etag）を別途解決する設計が要るため別タスク（現状は「書き戻し → 再アップロード」一本）。**ブロッカー**: 過去版 sha256 が保存されていない（`Uploader.swift` の意図的判断＝オブジェクトメタデータ非搭載・マニフェストは最新版のみ）ため CopyObject 後の shard エントリ（sha256）を正しく書けない＝マニフェスト形式の再設計が前提。恩恵は上り転送の節約に留まり（ローカル実体が要れば下りは残る）狭い。R2/GCS 移植を見据えた版履歴の自前管理（上方「ストレージ移植」§）を将来やるなら、その設計に相乗りさせるのが筋。(b) **大規模バケットの全削除済み列挙コスト** ✅ **解消済み（2026-07-01・[#29]）**: 直近フル列挙のスナップショットを `DeletedFilesCache`（`Caches/Tide/deleted-files-cache.json`・bucket キー）に永続化し、タブを開いた瞬間に即表示＋「Last updated …」、Refresh で再列挙。増分インデックス（削除伝播 hook）ではなく削除系コードに触れない軽量キャッシュを選択（user 選択）。docs/08「削除済みファイル一覧の軽量キャッシュ」。(c) **マルチパート過去版の etag 整合チェック**: `<md5>-<n>` 形式で MD5 一致しないため整合判定に使っていない（サイズ + 復元後の再ハッシュで担保）。(d) **delete marker の直接削除による「完全削除取り消し」別経路**（CopyObject せず復活）は UI スコープ外。(e) **過去バージョン参照のファイル選択** ✅ **解消済み（2026-06-26・[#28]）**: ローカル DB `files` の同期済みパスをインライン一覧（インクリメンタル絞り込み）で選べるようにした。入力欄 1 本が「一覧の絞り込み検索」と「任意パスの手入力（Enter で直接読込・DB に無いパスも参照可）」を兼ね、同期一覧と重複する `NSOpenPanel`（Choose…）は撤去。なお**削除済みファイルの版履歴ブラウズ**は引き続き「Deleted files」タブ（delete marker 列挙）の管轄＝本タブのスコープ外で未対応のまま。
- **`RestoreService` / 復元 UI の reconcile 競合（[#34] / D5・✅ 解消済み 2026-06-30）**: 復元の atomic move は専用 tmp 名（`restore-<hash>.part`）で `Downloader` の `dl-` tmp とは非衝突だが、復元書込と並行 `triggerRemotePull` の reconcile / 削除反映が同一 path（最終的な remove → move）に同時に触れる窓が厳密には未閉鎖だった（手動操作 + フルスキャン委譲で実害報告は無かったが安全側に寄せる）。**対応**: 旧 pull 単一ゲート（`isRemotePulling` の bool 1 個）を `RemoteOpGate`（`@MainActor` の非再入 async ロック・`Tide/Core/RemoteOpGate.swift`）へ一般化し、pull と restore を **1 本のゲートで排他**した。pull は `tryAcquire`（busy ならドロップ／手動は pending・従来どおり）、restore は `acquire`（FIFO 待機）で取得する＝ restore は in-flight pull / 先行 restore の完了を待ってから書き戻すので、move と reconcile が同一 path に**同時に触れない**。restore 同士も直列化され、同一 path+versionId 復元の `restore-<hash>.part` 衝突も消える。復元中に手動「Pull from S3」が押された場合の pending は restore 完了側で 1 周 drain（pull 中押下の coalescing を restore 経路にも拡張）。`isRemotePulling` は UI 表示専用（pull 中のみ true）に残す。テストは `RemoteOpGateTests`（tryAcquire 排他・acquire 待機→解放で復帰・並行 acquire の同時保持≦1 と全完走）。詳細は `docs/08`「リモート pull の単一ゲート化」項。
- **`bootstrapFailure` / `VersionHistoryModel.errorMessage` の生エラー文字列表示（F4 の残り面・据え置き）**: F4 本体（`recentIssues` / `.error`）は 2026-06-11 に分類サマリ化で解消したが、この 2 面は意図的に生文字列のまま — bootstrapFailure はセットアップ復旧に全文が要り、復元 UI のエラーは操作直後の文脈でデバッグ実利が大きい。露出はメタデータのみ・本人画面のみ（旧 F4 と同評価）。他人配布前に再評価（`security/README.md` 参照）。
- **PR #17 レビューの据え置き（nit-4・[#32] / D3・✅ 解消済み 2026-06-27）**: リトライごとに同一エラーが `recentIssues` に積まれていた（give-up までに同カテゴリ最大 5 件）。上限 50 の FIFO で他カテゴリを押し流す方向に働くため、(path, category) で最新のみ残す dedupe を入れた。純粋関数 `SyncEngine.appendDeduped(_:_:cap:)`（同一 (path, category) の既存を除いてから末尾へ積み、上限 cap の FIFO）に切り出し、`recordIssue` が `recentIssues = Self.appendDeduped(recentIssues, issue)` で通す。「最新が末尾」の不変条件（`MenuBarPresentation.groupIssues` は reversed で新しい順に走査）は保持。path は `String?` で nil 同士も同一キー（path なしの pull 全体失敗等も最新のみ）。`SyncEngineTests` の `appendDeduped` 群で固定（最新のみ保持・path/category 区別・nil path collapse・末尾移動・FIFO 上限）。

## #97 レビュー派生の小型バックログ（2026-08-08・Issue 化した項目は各項に記載）

- **損傷バケット（index.json 欠損 × shards 生存）からの復旧手順**: `getIndex() == nil` を「新規
  バケット」とみなす判定は `ManifestUpdater` の全書き手（FP 拡張 createItem / Uploader /
  S3RestoreService / ウィザード seed）が共有する既存挙動で、この状態のバケットへ書くと
  `IndexUpdateCoalescer` が空 index から始めるため「1 シャードだけ宣言する index」が製造され、
  生存シャード全部が読者から隠れる（stale-index DRIFT。検出は `soak-check-fp` の index↔shards
  突合がカバー）。shards 走査による index 再構築の復旧手順整備は必要になったら着手
  （PR #101 四次レビュー指摘 5）。**ウィザード seed の発火点は八次レビュー指摘 4 で解消済み**
  （seed 前に `.tide/shards/` の空プローブ = 損傷バケットでは seed しない）— 残る書き手
  （FP 拡張 / Uploader / S3RestoreService）の既存挙動と復旧手順整備が本バックログの対象。
- ✅ **`ManifestFileEntry` 生成の共通ファクトリ**（**解消 2026-09-19・Issue #118**: `TideCore/S3/ManifestFileEntryFactory.swift` の `ManifestFileEntry.uploaded(size:sha256:mtime:put:deviceId:uploadedAt:)` / `.copied(from:copy:deviceId:uploadedAt:)` へ 6 箇所〈Uploader / S3RestoreService / ExtensionWriter × 3〈本体 / 空ファイル / copyObject〉/ ウィザード seed〉を集約。`ManifestReader` の DB キャッシュ再構成は S3 書込結果でないため対象外。契約は `ManifestFileEntryFactoryTests` で固定）。**元の問題**: 「PutObjectResult → entry」の
  同型フィールド詰め（sha256 / mtime / versionId / etag / deviceId / uploadedAt）が `Uploader` /
  `S3RestoreService` / `ExtensionWriter` / ウィザード seed に複製されていた（起票時の見立ては 5 箇所・
  実装時の精査で `ExtensionWriter` の copyObject 経路を含む 6 箇所と確定）。entry 契約変更時の手動
  反映漏れ = 無音のマニフェスト乖離になるため、TideCore へファクトリを切って app / core / FP 拡張で
  共用した（PR #101 四次レビュー指摘 6・follow-up 合意 → Issue #118 / PR #119 で実施）。
- **pending-add フラグの宣言的リファクタ（「望ましい FP 状態」+ 単一 reconcile 化）= Issue #170 で追跡（2026-11-05）**:
  `migrationPendingAddKey` の書き手/消し手が `enable()`（add 前 set・成功後 clear）/
  `disableForRecreation()`（remove 前 set）/ `disable()`（remove 前 clear）+ 消費者
  `migrateStaleDomainsIfNeeded`（setupCompleted ゲート付き回収）の 4 箇所に分散し、各所が特定の
  インターリービングへの順序不変条件を個別コメントで担う命令的ステートマシンになっている
  （PR #101 の三次①・四次①・六次⑥とレビューのたびにパッチが積まれた経緯自体が脆さの証拠）。
  次にドメイン変更点を足すとき（pause / 第 2 ドメイン等）に順序を独力で再導出させないため、
  **永続化するのは「望ましい FP 状態」（enabled/disabled の意図）1 本 + 起動時/変更後の単一
  reconcile 関数**へ集約するリファクタを積んでおく（PR #101 七次レビュー指摘 7・本 PR での
  実施は不要と合意）。同リファクタ時に **enabled 観測値の AppEnvironment 集約**（十次レビュー
  指摘 4 — 現状は `.task(id: fileProviderStateVersion)` + `isEnabled()` の同型ブロックが
  MenuBar / Settings / ウィザードの 3 面に複製され、1 バンプで同一事実へ最大 3 本の domains()
  XPC が並走・各ビューが別スナップショットを観測し得る。observable な `fileProviderEnabled` を
  env に 1 本置き各ビューは読むだけにする）も併せて行う。

---

## deviceId のバケット変更時再生成（2026-08-12 起票 → ✅ **解消 2026-09-19・Issue #121**）

> **解消**: `ConfigStore.regenerateDeviceId()` + 純粋判定 `ConfigStore.shouldRotateDeviceId(previousBucket:newBucket:)`
> を追加し、`completeSetup` の Keychain 保存直後・`config.bucketName` 上書きの直前で「旧 bucketName が既知かつ
> 異なる」ときだけ再生成する。留意点 1・2 はそのまま実装。留意点 3（ウィザード表示）は精査の結果、Device ID
> を表示するのは **done 画面のみ**（`completeSetup` 完了後に `env.config.deviceId` を読む）で確認ステップには
> 無く、再生成後の値がそのまま表示されるため追加対応不要。判定は `ConfigStoreTests` で固定。以下は起票時の記録。
> **前提の限界（PR #122 レビュー・Low）**: 「名義がゼロから始まる」は新規バケット移行にしか成立せず、この Mac が
> 既に書いた履歴を持つバケットへ戻す / 往復する場合も ID が刷新されて過去 entry が別デバイス名義に見える（名義の
> 二重化）。deviceId は比較に使われないメタデータなので同期挙動への影響はないが、将来 deviceId を自己書込判定に
> 使うなら要再設計（詳細 = `docs/08` 該当節）。

`ConfigStore.deviceId` は初回アクセス時に「当時のコンピュータ名（`Host.current().localizedName`・
スペースはハイフン化）+ UUID 先頭 8 文字」で一度だけ生成し UserDefaults へ永続保存する
（以降不変・`reset()` でも温存）。このため `scutil --set ComputerName` 等でコンピュータ名を
変えても Settings / マニフェスト上の表示名は旧名のまま残る。途中で変えると S3 マニフェスト上
「別デバイスからの書込」に見えるため、ライフサイクル途中の再生成はしない設計（実害は表示上の
識別のみ・同期ロジックは非依存）。

**改善案（ユーザ合意 2026-08-12）**: バケット変更 = マニフェスト名義がゼロから始まるタイミング
なので、`completeSetup` のバケット変更検知（`probeDomainRecreation` / FP ドメイン作り直し分岐）
に合わせて deviceId キーを削除 → 次アクセスで現行コンピュータ名から再生成する。実装時の留意点:

1. **条件は「バケットが実際に変わった」（`previousBucket != bucket`）に限定**。同一バケットの
   再セットアップ（認証情報の再設定等）で再生成すると同一バケット内に別デバイス名義が生える。
2. **順序**: キー削除は `config.bucketName` 上書きと `seedDefaultSyncIgnoreIfNewBucket`
   （`config.deviceId` を読む）より前。遅いと旧 ID が新バケットの初回書込に使われる。
3. **ウィザードの表示整合**: 確認ステップが Device ID を表示している（`SetupWizardWindow`）ため、
   completeSetup 内で再生成すると表示した ID と実際に使われる ID がずれる。表示側の扱い
   （再生成後の値を表示する等）は実装時に決める。
