# MLX-VLM Benchmark

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-Hant.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Tiếng Việt](README.vi.md)

MLX-VLM Benchmark は、Apple Silicon Mac 上で MLX ビジョン言語モデルの
ローカル推論性能を比較するためのネイティブ SwiftUI アプリです。固定ベンチマーク
スイートには、架空の IAA ゲーム／業務スクリーンショット 5 点と、架空の
ユーザー獲得スプレッドシート 5 点が含まれ、すべての Mac で同じ 10 入力を
使用します。

フェーズ 1 では、ネイティブのベンチマーク画面、管理されたローカル MLX 環境、
モデルのダウンロードと再利用、リアルタイム進捗、検証可能なモデル出力、
比較可能な Profile ID、JSON 結果、再現可能な標準スイートを提供します。

バージョン 1.6 では、一つの常駐 Python ワーカーで Standard Suite 全体を
実行します。選択したモデルは統合メモリへ一度だけ読み込まれ、残り 9 サンプルで
再利用され、スイート完了後に解放されます。各サンプルのウォームアップ、計測、
スコア、モデル出力、JSON 結果は引き続き個別に記録されます。

## ダウンロード

[現在のビルド済み App（v1.5、Apple Silicon Mac 用）をダウンロード](https://github.com/distillationcompany/MLX_Benchmark/releases/download/v1.5/MLX-VLM-Benchmark-1.5.dmg)

最新ソースは **v1.6** です。v1.6 DMG が公開されるまでは、以下の常駐モデル型
Standard Suite を利用する場合、ソースからビルドしてください。既存の v1.5
DMG は、以前のビルド済みプレビューとして引き続き提供されます。

DMG を開き、**MLX-VLM Benchmark** を **Applications** へドラッグして、
アプリケーションフォルダから起動してください。このフェーズ 1 プレビューは
ad-hoc 署名済みですが、プロジェクトに Developer ID 認証情報がないため、
まだ Apple の公証を受けていません。macOS の
**システム設定 > プライバシーとセキュリティ**で明示的な許可が必要になる場合が
あります。未公証 App を許可したくない場合は、ソースからビルドするか、
公証済みリリースをお待ちください。

## このツールを作った理由

世界中で、従業員に文書作成を加速させ、仕事の進め方や失敗から得た学び、
長年培った判断を会社のサーバー、ナレッジベース、業務システムへ蓄積するよう
求める企業が増えています。その目的は多くの場合、退職前に知識を残し、
個人の判断を組織の記憶へ変え、最終的には再利用可能なワークフローや
Agent Skill へ蒸留することだと説明されます。

知識共有そのものが問題なのではありません。問題は、知識が一方向にしか流れない
ときに始まります。ある人の経験は複製され、整理され、いつまでも再利用される
一方で、その経験を生み出した本人は、文脈、評価、主体性、そして自らの成長から
利益を得る機会を少しずつ失っていきます。あらゆる成果を記憶しながら、それを
生み出した人を忘れる仕組みには、大切な何かが欠けています。

そこで私たちのチームは、**働く人の視点からのリバース・ディスティレーション**
を探究し始めました。自分が所有する、または利用を明示的に許可された知識を、
自分の管理下にあるハードウェアで、ローカルかつプライベートに整理・理解・再利用
できるツールを作りたいと考えています。他者のものを持ち去るためではありません。
組織が人の経験を再利用可能な方法へ蒸留していく時代に、働く人自身も自らの経験を
理解し、育て続ける力を持てるようにするためです。

Agent CLI を使えば、Feishu／Lark などの業務システムから、利用を許可された
資料をローカルワークスペースへ書き出せます。しかし、ディスク上に保存された
だけではナレッジベースにはなりません。そこにあるのは、スクリーンショット、
スプレッドシート、文書、ダッシュボード、文脈の断片が散在したファイル群です。
これらのオフライン資料を検索し、結び付け、個人のワークフローとして再利用する
には、まず内容を理解する必要があります。MLX-VLM は Apple Silicon ユーザーに、
機密性の高いファイルをすべてリモートモデルへ送ることなく、できる限りローカルで
分析する現実的な手段を提供します。

そこから、ひとつの素朴な疑問が生まれました。**ローカル蒸留を始める前に、
手元の Mac は、これから頼ろうとしているモデルをどの程度動かせるのか？**
MLX-VLM Benchmark は、その問いに答えるために作られました。再現可能な入力、
一つずつ確認できる結果、そして実際の文書・視覚ナレッジ処理に近い指標を提供します。

これはベンチマークであると同時に、小さな意思表示でもあります。未来のナレッジ
ツールは、組織だけを強くするものであってはなりません。一人ひとりにも、よりよい
記憶、より強い主体性、そして自分の学びを未来へ持っていく公平な機会を与える
べきだと私たちは考えています。

> **責任ある利用の境界：**自分が所有する、または明示的な利用許可を得た
> ファイルだけを分析してください。適用法令、雇用契約、守秘義務、プライバシー、
> 著作権、業務システムのアクセス制御を遵守してください。本プロジェクトは、
> 会社情報の無断取得やセキュリティ制御の回避を推奨・支援しません。

## 基本ワークフロー

### 1. ローカルモデルと固定テストスイートを選択

アプリは完全なローカルモデルのスナップショットを検出し、再ダウンロードが
不要な場合は明確に表示します。標準スイートは、すべての Mac で同じ画像 5 点と
スプレッドシート 5 点を実行します。

![ローカル Qwen2-VL 2B モデルを検出し実行準備が整った MLX-VLM Benchmark](docs/images/mlx-vlm-benchmark-overview.png)

### 2. 10 サンプルすべての結果を比較

スイート概要には、総合スコア、画像／スプレッドシート別スコア、10 サンプル
すべてのスコア、決定論的な Suite Profile ID が表示されます。

![10 サンプルすべてを完了した MLX-VLM Benchmark 標準スイート](docs/images/mlx-vlm-benchmark-results.png)

### 3. モデルが実際に理解した内容を確認

各結果では、MLX-VLM に実際に入力されたラスター画像と、モデルの出力原文を
並べて表示します。モデルの解釈は検証可能な証拠として扱われ、確認済みの事実
として提示されることはありません。

![ベンチマーク入力画像と MLX-VLM の出力原文](docs/images/mlx-vlm-benchmark-understanding.png)

これらのスクリーンショットは、2026-07-26 に Apple M2 Max、32 GB
ユニファイドメモリ、ローカル導入済みの Qwen2-VL 2B 4-bit モデルを使用した
実際の Standard Suite 実行から取得しました。モデルを再ダウンロードすることなく、
10 サンプルと 30 回の計測を完了しています。性能値は参考例です。デバイスを
比較する際は、表示される Profile ID が一致する場合に限ってください。

## システム要件

| 要件 | 最小条件 | 備考 |
| --- | --- | --- |
| Mac | Apple Silicon | Intel Mac はサポート対象外 |
| macOS | macOS 14.0 | パッケージの最小デプロイ対象でもあります |
| メモリ | 16 GB ユニファイドメモリ | 大規模モデルにはより多くのメモリが必要 |
| Xcode | **Xcode 15.0 以降** | Swift tools 5.9 と macOS 14 SDK に必要 |
| ネットワーク | インターネット接続 | 開発ヘルパー、エンジン、不足モデルの初回取得に必要 |

現在のソースは **Xcode 26.6**、Apple Swift 6.3.3、macOS 26.5 SDK で
ビルド検証済みです。`Package.swift` が Swift tools 5.9 を使用し、
macOS 14 を対象としているため、Xcode 15.0 を最小バージョンとしています。

## リポジトリをクローン

```sh
git clone https://github.com/distillationcompany/MLX_Benchmark.git
cd MLX_Benchmark
```

モデルを手動でダウンロードしたり Git にコミットしたりしないでください。
モデルと専用 Python 環境は、実行時にリポジトリ外へ作成されます。

## Xcode でビルド

本プロジェクトは Swift Package であるため、生成済みの `.xcodeproj` は
含まれていません。Xcode で `Package.swift` を直接開きます。

1. ターミナルで、チェックサム検証済みの開発ヘルパーを導入します。

   ```sh
   ./Scripts/bootstrap_dev.sh
   ```

2. Xcode でパッケージを開きます。

   ```sh
   open -a Xcode Package.swift
   ```

3. `MLXVLMWorkbench` スキームと、実行先の **My Mac** を選択します。
4. **Product > Build** を選択するか、<kbd>⌘B</kbd> を押します。

### Xcode から実行

ソースビルドは、リポジトリルートを基準に `Vendor/uv`、`Backend/`、
`samples/` を探します。初回実行前に作業ディレクトリを設定してください。

1. **Product > Scheme > Edit Scheme** を選択します。
2. **Run > Options** を開きます。
3. **Use custom working directory** を有効にし、クローンした
   `MLX_Benchmark` フォルダを選択します。
4. <kbd>⌘R</kbd> を押します。

アプリが開いたら **Prepare Engine** をクリックします。専用の管理された
Python 3.12 環境と `mlx-vlm==0.6.3` が次の場所にインストールされます。

```text
~/Library/Application Support/MLX_Benchmark/
```

システム Python やシェル設定は変更されません。最初のベンチマーク実行時に
選択したモデルをダウンロードし、以後は完全なローカルスナップショットを再利用します。

## テストを実行

Xcode で **Product > Test** を選択するか、<kbd>⌘U</kbd> を押します。
同等のコマンドライン検証は次のとおりです。

```sh
swift test
xcodebuild \
  -scheme MLXVLMWorkbench \
  -destination 'platform=macOS' \
  test
```

## 単体 App をビルド

パッケージングスクリプトは Release ビルドを行い、固定サンプルと Python
バックエンドを組み込み、アイコンを生成し、検証済みの `uv` ヘルパーを追加して、
ローカルテスト用の ad-hoc 署名を行います。

```sh
./Scripts/build_app.sh
./Scripts/verify_bundle.sh
```

生成される App：

```text
Artifacts/MLX-VLM Benchmark.app
```

`Artifacts/` は意図的に Git の対象外です。

## ローカル DMG をビルド

```sh
./Scripts/build_dmg.sh
./Scripts/verify_dmg.sh
```

生成されるディスクイメージ：

```text
Artifacts/MLX-VLM-Benchmark-1.6.dmg
```

デフォルトビルドの ad-hoc 署名はローカルテスト専用です。インターネットで
一般公開するには、Apple Developer ID Application 証明書と Apple の公証が
必要です。

```sh
DEVELOPER_ID_APPLICATION="Developer ID Application: COMPANY (TEAMID)" \
  ./Scripts/build_app.sh

DEVELOPER_ID_APPLICATION="Developer ID Application: COMPANY (TEAMID)" \
NOTARY_PROFILE="notarytool-keychain-profile" \
  ./Scripts/build_dmg.sh

REQUIRE_NOTARIZATION=1 ./Scripts/verify_dmg.sh
```

## リポジトリ構成

```text
MLX_Benchmark/
├── AppBundle/                 # パッケージ App 用 Info.plist
├── Backend/                   # Python MLX-VLM ベンチマークバックエンド
├── Scripts/                   # 初期化、ビルド、パッケージ、検証
├── Sources/MLXVLMWorkbench/   # ネイティブ SwiftUI アプリ
├── Tests/                     # Swift 単体テスト
├── Tools/                     # アイコン／サンプル生成ツール
├── docs/images/               # README 用公開スクリーンショット
├── samples/                   # 固定の合成ベンチマークスイート
├── Package.swift              # Swift Package マニフェスト
├── README.md                  # 英語
├── README.zh-CN.md            # 簡体字中国語
├── README.zh-Hant.md          # 繁体字中国語
├── README.ja.md               # 日本語
├── README.ko.md               # 韓国語
└── README.vi.md               # ベトナム語
```

次のローカル／生成コンテンツは `.gitignore` で除外されます。

- `.build/`、`DerivedData/`、Xcode ユーザー状態、`.DS_Store`
- `Artifacts/`、すべての `.app` バンドルと `.dmg` イメージ
- `Vendor/` のダウンロード物とアーカイブ
- `model/` と実際のユーザーモデルキャッシュ
- `outputs/`、Python キャッシュ、仮想環境、ログ、`node_modules/`

公開前に候補ファイルを検証してください。

```sh
./Scripts/verify_repository.sh
git status --short --ignored
git ls-files
```

モデル重み、Python 環境、ベンチマーク結果、App バンドル、DMG を
Git で追跡しないでください。

## 標準ベンチマークと結果

デフォルトの **Standard Suite · 10** は、画像入力 5 点に続いて
スプレッドシートのダッシュボード入力 5 点を実行します。XLSX は元データとして
保持され、決定論的に生成されたダッシュボード PNG がビジョンモデルへ実際に
提示されるラスター画像です。

各サンプルは、モデル読み込み時間、Prefill スループット、Decode スループット、
最初の Token までの時間、総計測時間、MLX ピークメモリ、MLX Work Index 1.1
を報告します。結果画面にはモデルの出力原文も検証可能な証拠として保持され、
確認済みの事実として扱われることはありません。

v1.6 では、スイート全体を一つの Python プロセスで実行します。最初の結果には
実際のモデル読み込み時間が記録され、サンプル 2〜10 の常駐モデル重みには
**Reused** と表示されます。スイート JSON は schema 2 を使用し、モデル読み込み
1 回と再利用 9 回を記録します。この実行プロトコルにより Suite Profile ID が
変わるため、表示された Profile ID が一致する端末のみを比較してください。

結果とモデルはリポジトリ外に保存されます。

```text
~/Library/Application Support/MLX_Benchmark/Results/
~/Library/Application Support/MLX_Benchmark/model/
```

フェーズ 1 の受け入れ記録は [ACCEPTANCE.md](ACCEPTANCE.md)、
サードパーティ通知は [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)
を参照してください。

## ライセンス

ソースコードライセンスはまだ選択されていません。公開リポジトリを
オープンソースと呼ぶ、または外部での再利用を認める前に `LICENSE` を
追加してください。
