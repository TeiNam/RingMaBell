<div align="center">

<img src="docs/assets/logo.png" alt="RingMaBell のロゴ" width="96">

# RingMaBell

**曲の好きな部分を、Mac だけで iPhone の着信音に**

[![Release build](https://github.com/TeiNam/RingMaBell/actions/workflows/release.yml/badge.svg)](https://github.com/TeiNam/RingMaBell/actions/workflows/release.yml)
[![Latest release](https://img.shields.io/github/v/release/TeiNam/RingMaBell)](https://github.com/TeiNam/RingMaBell/releases/latest)
[![License: CC BY-NC-SA 4.0](https://img.shields.io/badge/license-CC%20BY--NC--SA%204.0-lightgrey)](LICENSE)
[![Platform: macOS 15+, Apple Silicon](https://img.shields.io/badge/platform-macOS%2015%2B%20%7C%20Apple%20Silicon-black?logo=apple&logoColor=white)](#quick-start)

![Swift](https://img.shields.io/badge/Swift-6.2-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-0D96F6?logo=swift&logoColor=white)

[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20A%20Coffee-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/teinam)

[ダウンロード](https://github.com/TeiNam/RingMaBell/releases/latest) · [Quick Start](#quick-start) · [使い方の流れ](#曲から着信音まで) · [開発ガイド](docs/development.md)

[English](README.md) · [한국어](README.ko.md) · **日本語**

<img src="docs/assets/demo.gif" alt="曲の選択範囲をサビに移して 22.8 秒に縮め、フェードイン・アウトを付けて試聴し、Summer Night.m4r を作るまでの流れ" width="800">

</div>

RingMaBell は、オーディオファイルから好きな部分を切り出して iPhone の着信音（`.m4r`）として保存する、小さな macOS アプリです。
曲をドロップし、2 つのハンドルを動かし、聴いて、保存するだけ。拡張子の変更や手作業での形式変換は要りません。

## RingMaBell の良いところ

- **聴かせどころが見える。** 曲全体の音量を波形で表示します。クリックするとその位置へ移動します。
- **手でも、0.1 秒単位でも切り出せる。** QuickTime のように黄色いハンドルをドラッグするほか、長さを保ったまま区間を動かしたり、開始と終了を秒で入力したりできます。
- **着信音の長さ制限を超えない。** ハンドルは 40 秒で止まり、それより長い区間を入力すると作成前に知らせます。
- **作る前に聴ける。** 選んだ区間を、フェードイン・フェードアウト（それぞれ最長 2 秒）をかけた状態で試聴できます。
- **できたファイルをそのままドラッグ。** Finder やミュージックアプリにドロップするか、⌘S で保存します。
- **音楽は Mac の外に出ない。** アプリに通信のコードはなく、元のファイルも変更しません。

mp3、m4a、wav、aiff など、macOS で再生できるオーディオを開けます。オーディオファイルの既定のアプリは変わりません。画面はシステム言語が韓国語なら韓国語、それ以外は英語で表示されます（日本語表示はありません）。

## Quick Start

macOS 15 以降と Apple シリコン搭載 Mac（M1 以降）が必要です。Intel Mac には対応していません。

1. [最新リリース](https://github.com/TeiNam/RingMaBell/releases/latest)から `RingMaBell-x.y.z.dmg` をダウンロードして開きます。
2. `RingMaBell` を `Applications` にドラッグします。
3. アプリケーションフォルダから RingMaBell を開きます。

> [!IMPORTANT]
> Apple の公証を受けていないアプリなので、初回の起動は macOS にブロックされます。
> 警告を閉じ、システム設定 → プライバシーとセキュリティ の下の方にある **このまま開く** をクリックしてください。

正しく開くと「Drop an audio file here」と書かれたウインドウが表示されます。

<details>
<summary>ソースからビルドする</summary>

Swift 6.2 以降を含む Xcode Command Line Tools が必要です。Xcode 本体は要りません。自分でビルドしたアプリは、上の警告なしで開けます。

```bash
git clone https://github.com/TeiNam/RingMaBell.git
cd RingMaBell
./build.sh
open build/RingMaBell.app
```

`build.sh` はテストを実行してから `build/RingMaBell.app` と `build/RingMaBell.dmg` を作成します。

</details>

## 曲から着信音まで

<img src="docs/assets/workflow.ja.svg" alt="RingMaBell に曲を入れ、最長 40 秒の区間を選び、フェード込みで試聴する。気に入らなければ選び直し、良ければ .m4r ファイルを作成する。ファイルを保存し、Finder で iPhone にドロップして、サウンドと触覚で着信音に設定する。" width="800">

1. オーディオファイルをウインドウか Dock アイコンにドロップするか、⌘O を押します。
2. 黄色いハンドルをドラッグして区間を選びます。**Current Time** を押すと、再生位置が開始または終了に入ります。
3. 必要なら **Fade In**・**Fade Out** をオンにして、**Preview Selection** を押します。
4. **Make Ringtone** を押して結果を聴き、ファイルのアイコンを Finder にドラッグするか、**Save…**（⌘S）を押します。
5. iPhone を接続して Finder のサイドバーで選び、そのウインドウに `.m4r` ファイルをドロップします。
6. iPhone の 設定 → サウンドと触覚 → 着信音 で選びます。

区間が 4 秒より短い場合、フェードはそれぞれ区間の半分の長さになります。

## ドキュメントとフィードバック

- [開発ガイド](docs/development.md)（韓国語）: ビルド手順、自動リリース、プロジェクト構成
- [Issues](https://github.com/TeiNam/RingMaBell/issues): 不具合の報告と提案

## ライセンス

Copyright © 2026 TeiNam. [CC BY-NC-SA 4.0](LICENSE) で提供します。クレジットを表示すること、商用利用しないこと、改変版は同じライセンスで共有することが条件です。
