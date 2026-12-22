<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="アプリアイコン"></p>

<h1 align="center">Mac用マクロキーボード設定ツール</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://mini-kb.hobbyworker.me/ja/">ウェブサイト</a> · <a href="https://hobbyworker.me/ja/projects/minikeyboard/">ブログ</a> · <a href="mailto:support@hobbyworker.me">お問い合わせ</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <b>日本語</b> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

小さなUSBマクロキーボードにキー設定を書き込むmacOSアプリです。ノブが1つだけのものからキーが21個あるものまで、ノブは最大4つという構成で売られているキーボードが対象です。キーとノブの操作（反時計回りに回す・押す・時計回りに回す）ごとに、レイヤー1–3にキー入力・マルチメディアキー・マウス操作を割り当て、キーボードのライティングも設定します。

<p align="center"><img src="../.github/devices.png" width="560" alt="小さなUSBマクロキーボード2台 — キー6個とノブ1つ、キー12個とノブ2つ"></p>

| キーボード | 配列 | 読み込み | 遅延 | ライティング | 実機での確認 |
|---|---|---|---|---|---|
| `1189:8890` | ユーザーが決める：キー（最大12個）・1列のキー数・ノブ（最大2個） | 不可 | なし | モード3つ | 済み（キー6個・ノブ1つ） |
| ベンダー`1189`または`514C`、製品`8840`・`8842`・`8830`–`8833`・`8850`・`8851`、新しいファームウェア | キーボードが知らせるとおり（26種類） | 接続時にすぐ | 入力ごと | モード1つとキー1–16の色 | 済み（`514C:8850`、キー12個・ノブ2つ） |
| 同じキーボード、旧ファームウェア | キーボードが知らせるとおり | 接続時にすぐ | キーごとに1つ | 色とモード | 未確認 |
| 同じキーボードで、種類を知らせないもの | ユーザーが選ぶ（26種類） | 不可 | なし | 色とモード | 未確認 |

`1189:8890`はメーカーのWindows用設定ツール「MINI KeyBoard」が扱うキーボードで、それ以外はメーカーのマルチプラットフォームアプリ「MINI_KEYBOARD」が探すキーボードです。このアプリは両方のツールのコマンドを使います。2つ目のグループのキーボードはたいてい、キーとノブの数やファームウェアの種類を知らせてくるので、メーカーのアプリが描く配列をそのまま描きます。知らせてこないキーボードには、それらの配列の中からユーザーが選んだものを使います。`1189:8890`はメーカーのアプリが知らないキーボードで、専用のツールも形を描かないため、実際の形はわかりません。そこで、キーとノブの数と1列のキー数を決めると、アプリがそのとおりに整った形で描きます。

アプリは22の言語で表示されます：英語・韓国語・日本語・中国語（簡体字・繁体字）・ドイツ語・スペイン語（スペイン・中南米）・フランス語・イタリア語・オランダ語・ポルトガル語（ブラジル・ポルトガル）・ポーランド語・ロシア語・スウェーデン語・トルコ語・インドネシア語・ベトナム語・タイ語・ヒンディー語・アラビア語。macOSの言語設定に従い、それ以外の言語では英語で表示されます。

このリポジトリのソースはMITライセンスです。配布しているアプリの一部（名前とアイコン）は、このソースに含まれていません。冒頭のアイコンは紹介のために置いた画像で、MITライセンスの対象外です。このリポジトリからビルドしたアプリにも含まれません。

## macOS・Windows・Linux・Web

MINIKeyboardには、同じルールで作られた4つの版があります。コマンドも、22の言語も同じです。3つのアプリは同じキーボードに対応し、ブラウザで動くWeb版は、そのうち`1189:8890`を除くキーボードに対応します。

| リポジトリ | GitHub |
|---|---|
| **MINIKeyboardApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardApple](https://github.com/hobbyworker/MINIKeyboardApple) |
| **MINIKeyboardWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardWin](https://github.com/hobbyworker/MINIKeyboardWin) |
| **MINIKeyboardLinux**<br><img alt="Linux" src="https://img.shields.io/badge/Linux-GTK%204%20·%20libadwaita-4A86CF?logo=linux&logoColor=white"> <img alt="Flatpak: x86_64 · aarch64" src="https://img.shields.io/badge/Flatpak-x86__64%20·%20aarch64-4A90D9?logo=flatpak&logoColor=white"> <img alt="Rust" src="https://img.shields.io/badge/Rust-2024-B7410E?logo=rust&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardLinux](https://github.com/hobbyworker/MINIKeyboardLinux) |
| **MINIKeyboardWeb**<br><img alt="Chrome · Edge" src="https://img.shields.io/badge/Chrome%20·%20Edge-WebHID-4285F4?logo=googlechrome&logoColor=white"> <img alt="Windows · macOS · Linux" src="https://img.shields.io/badge/Windows%20·%20macOS%20·%20Linux-5E5CE6"> <img alt="TypeScript · Svelte 5" src="https://img.shields.io/badge/TypeScript-Svelte%205-3178C6?logo=typescript&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/MINIKeyboardWeb](https://github.com/hobbyworker/MINIKeyboardWeb) |

## ダウンロード

署名と公証を済ませたアプリは[Releases](https://github.com/hobbyworker/MINIKeyboardApple/releases)にあります。`MINIKeyboard-<バージョン>.dmg`を開き、MINIKeyboardを「アプリケーション」フォルダにドラッグします。アプリは自動でアップデートを確認します（設定 ▸ 一般）。アプリメニューから手動で確認することもできます（**アップデートを確認…**）。

## 動作環境

- macOS 14.0（Sonoma）以降
- `1189:8890`には、許可が必要なアクセス権はありません。アプリはこのキーボードの設定用インターフェイスにUSBで直接書き込み、入力した内容は読み取りません。**キーボードで入力**がオンの間だけは例外です。
- それ以外のキーボードは、メーカーのアプリと同じく1つ目のUSBインターフェイスで設定します。macOSがそのインターフェイスをキーボードとみなす場合、入力監視を許可したアプリにしかそれを開かせません。許可されるまでは、アプリがその旨を知らせ、「プライバシーとセキュリティ」を開けるようにします。
- アクセシビリティの権限は必須ではありません。**キーボードで入力**で、⌘Tabや⌘SpaceなどmacOSが自分で使うショートカットも受け取るためだけに使います。アプリから要求することはなく、許可の方法は**設定 ▸ アクセス権限**に、お使いのmacOSでの名前で表示されます。

## ビルド

```sh
make build          # Xcodeでビルド（警告はエラー扱い）
make package-test   # パッケージのテスト — アプリは起動しない
make test           # アプリのテスト — アプリがテストホスト
make check          # プロジェクトファイルにチームIDが入っていたら失敗
```

Xcode 27.2でビルドとテストを確認しています。

署名と識別情報の設定はリポジトリにありません。最初にビルドする前にサンプルをコピーし、自分のApple DeveloperチームID・アプリ名・バンドルIDを記入してください。このファイルがないと、ビルドは`Unable to open base configuration reference file ... Signing.xcconfig`で止まります。

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

アイコン名は入れなくてもかまいません。アイコンの画像がなければ、アプリはシステムの汎用アイコンでビルドされます。

アップデートも任意です。アプリは[Sparkle](https://sparkle-project.org)をSwift Package Managerでリンクしますが（初回のビルドでXcodeが取得します）、`Signing.xcconfig`にフィード（`BRAND_FEED_URL`）とそのEdDSA公開鍵（`BRAND_FEED_PUBLIC_KEY`）の両方があるときだけアップデートを確認します。ない場合、アップデートの項目はどこにも表示されません。

Xcodeでプロジェクトを開くと、共有スキーム（`MINIKeyboard.xcodeproj/xcshareddata/xcschemes/`）内の製品名がXcodeによって自分のものに書き換えられます。これは正常な動作で、コミットする必要はありません。

アプリのテストのホストはアプリ自身です。テスト中、アプリはいつもどおりキーボードを探して接続します。パッケージのテストはフェイクとシミュレートしたキーボードを使い、キーボードを開きません。

**シミュレータ**メニューで、対象のキーボードがなくてもアプリを試せます。`1189:8890`、新しいファームウェアの配列、種類を知らせないキーボードのいずれかを選ぶと、アプリは接続されているかのように同じコマンドで動作し、USBには何も送りません。使っている間はウインドウ上部のオレンジ色の帯がそのことを知らせ、**USB に接続したキーボードに戻る**で元に戻ります。Debugビルドではすべての種類（`1189:8890`のほかのレポートID、古いファームウェア）を選べます。**ウインドウ ▸ デバイスログ**で、書き込んだレポートと受け取った応答をすべて確認できます。

## 使い方

1. キーボードをUSBで接続します。アプリがキーボードを見つけ、2つ目のグループのキーボードには種類を問い合わせます。種類を知らせてきた場合は、すぐに設定を読み込みます。
2. 形を知らせないキーボードでは、最初に配列（メーカーのアプリの配列のいずれか。`1189:8890`ではキー・1列のキー・ノブの数）と、手前に置いた向きを決めます。アプリはUSB IDごとにこれを記憶します。あとから**形…**、**回転**（⌘T）で変更できます。形を知らせたキーボードは回転だけができます。
3. レイヤーを選び、キーボードの図でキーやノブの操作を選びます。キーやノブの操作を別のものにドラッグすると、2つの設定が入れ替わります。空いている所からドラッグすると複数を選択でき、そのうちの1つをドラッグするとまとめて移動します。
4. 操作を割り当てます。
   - **キー**：修飾キー（⌃ ⌥ ⇧ ⌘と右側のもの）を押したままキーをクリックします。クリックするたびに入力が1つずつ追加されます。**修飾キーのみ**は、そのキーを修飾キーにします。**QWERTY**はキーをフルサイズキーボードのように、**ABC**はグループごとに並べます。クリックできるのは、キーボードが受け付けるキーだけです。
   - **キーボードで入力**（**QWERTY**・**ABC**の横）：画面のキーをクリックする代わりに、お使いのキーボードで入力します。押している修飾キーも一緒に入り、修飾キーだけを押して離すと修飾キーになります。オンの間、ショートカットはアプリではなく選択中のキーに入ります。アクセシビリティの権限があれば（「動作環境」を参照）、⌘Tabや⌘SpaceなどmacOSが自分で使うショートカットも入ります。
   - **マルチメディア**・**マウス**：キーにあった操作を置き換えます。
   - **LED**：レイヤーのライティングです。新しいファームウェアでは、キー1–16のいずれかを選んで色を付けます。
   - **遅延**：遅延を記憶するファームウェアで使えます。
5. **保存**（⌘S）で変更を書き込みます。**読み込む**（⌘R）は、読み込みに対応したキーボードから現在の設定を取得します。

**設定**（⌘,）では、表示言語（22言語のいずれか、またはシステムの言語）とライト・ダークを選び、「情報」でバージョンとオープンソースライセンスを確認できます。アップデートのフィードがある場合（上記）、アプリメニューの「設定…」のすぐ下に **アップデートを確認…** があります。

**設定 ▸ キーボード**には、接続したことのあるキーボードごとのオプションがあります。同じ情報を伝えるキーボード同士は、オプションを共有します。

**設定 ▸ キーボード ▸ ファームウェアの不具合への対処**の**ライティング変更後のキーの連続入力を防ぐ**は、初期状態でオンです。`1189:8890` のファームウェアには、ライティングを保存するとキーの最初の文字が止まらずに繰り返されるバグがあるため（メーカーのソフトウェアでも同じです）、アプリはライティングのあとにキーを含まない保存コマンドをもう一度送ります。オフにすると、メーカーのソフトウェアと同じ内容だけを送ります。このキーボードは、抜き差しするとライティングが消えます。

`1189:8890`では、**F13–F24**と**その他のマルチメディアキー**で、メーカーのソフトウェアにないキーを追加できます。レポートID 3のキーボードでテスト済みで、その場合は最初からオンです。レポートID 0または2ではF13–F24をテストしておらず、最初はオフです。また、その他のマルチメディアキーは追加できません。

種類を伝えるキーボードでは、**通信方式**でアプリとキーボードの通信の方法を決めます。**自動**は伝えられた種類に従い、まだテストしていない種類には両方の方式で問い合わせます。**旧方式**と**標準方式**は一方に固定します。キーを正しく読み込めない、または保存できない場合は、別の方式を試してください。**キーボード情報**（ⓘ）でも変更できます。

## 構成

ルールはローカルのSwiftパッケージにあります。3つのモジュールの依存関係は内側にだけ向かい、外側に手を伸ばすレイヤーはコンパイルできません。

```
Packages/MINIKeyboardKit/
├── Sources/Domain/        キーボード・操作・配列のコントロール・キーボードごとに保持できるもの、リポジトリプロトコル、ユースケース（Foundationのみ）
├── Sources/DataLayer/     キーボードごとのコマンドとコントロールの番号、キーボードの検出とUSB（IOUSBHost）・HID（IOHIDDevice）での書き込み、シミュレータのキーボード
├── Sources/Presentation/  ビューモデルと画面が描く値 — 配列の図形、キー・色の表（Observation、SwiftUIなし）
└── Tests/                 Swift Testing — すべてのコマンドのバイト列、配列、編集、エディタ
MINIKeyboard/
├── App/                   アプリのエントリポイント・メニュー、組み立て（composition root — DomainとDataLayerを知る唯一のファイル）、アップデート（Sparkle）、ライセンス
├── Views/                 SwiftUI（Presentationだけをimport）— 置かれたとおりのキーボード、操作ページ、配列シート、デバイスログ、Settings/
├── Resources/Licenses/    設定 ▸ 情報に表示するオープンソースライセンス
└── Localizable.xcstrings  en（原文）・ar・de・es・es-419・fr・hi・id・it・ja・ko・nl・pl・pt-BR・pt-PT・ru・sv・th・tr・vi・zh-Hans・zh-Hant
MINIKeyboard-Info.plist    Xcodeが生成できないInfo.plistのキー — Sparkleのフィードと鍵、著作権表示
MINIKeyboardTests/         アップデートのスイッチ・ライセンス・アプリメニュー
```

Swift 6で警告ゼロが基準です。警告は抑制せずに修正します。

## 制限事項

- 書き込みはこれまで2台のキーボードで確認しました。キー6個・ノブ1つの`1189:8890`（レイヤーが1つしかないため、どのレイヤーに書き込んでも同じところに入ります）と、新しいファームウェアのキー12個・ノブ2つの`514C:8850`です。それ以外のキーボードには、メーカーのアプリと同じように書き込みます。テストでバイト列を守っていますが、実機ではまだ確認できていません。
- `1189:8890`と種類を知らせないキーボードは現在の設定を知らせないため、アプリで設定したものだけが表示されます。
- 一度に開くキーボードは1台です。複数接続すると、接続状態の横のボタンで選びます。アプリは前回選んだものを、なければ最初に見つけたもの（`1189:8890`が優先）を開きます。
- キーにマウスの移動やドラッグを割り当てることはできません。
