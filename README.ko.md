<div align="center">

<img src="docs/assets/logo.png" alt="RingMaBell 로고" width="96">

# RingMaBell

**노래에서 좋아하는 부분만 골라 iPhone 벨소리로**

[![Release build](https://github.com/TeiNam/RingMaBell/actions/workflows/release.yml/badge.svg)](https://github.com/TeiNam/RingMaBell/actions/workflows/release.yml)
[![Latest release](https://img.shields.io/github/v/release/TeiNam/RingMaBell)](https://github.com/TeiNam/RingMaBell/releases/latest)
[![License: CC BY-NC-SA 4.0](https://img.shields.io/badge/license-CC%20BY--NC--SA%204.0-lightgrey)](LICENSE)
[![Platform: macOS 15+, Apple Silicon](https://img.shields.io/badge/platform-macOS%2015%2B%20%7C%20Apple%20Silicon-black?logo=apple&logoColor=white)](#quick-start)

![Swift](https://img.shields.io/badge/Swift-6.2-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-0D96F6?logo=swift&logoColor=white)

[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20A%20Coffee-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/teinam)

[다운로드](https://github.com/TeiNam/RingMaBell/releases/latest) · [Quick Start](#quick-start) · [사용 흐름](#노래에서-벨소리까지) · [개발 안내](docs/development.md)

[English](README.md) · **한국어** · [日本語](README.ja.md)

<img src="docs/assets/demo.gif" alt="노래에서 구간을 후렴으로 옮기고 22.8초로 줄인 뒤, 페이드 인·아웃을 켜고 미리 들어 보고 Summer Night.m4r 파일을 만드는 과정" width="800">

</div>

RingMaBell 은 오디오 파일에서 마음에 드는 부분을 잘라 iPhone 벨소리(`.m4r`)로 저장하는 작은 macOS 앱이다.
노래를 끌어다 놓고, 손잡이 두 개를 움직이고, 들어 보고, 저장하면 끝난다. 확장자를 바꾸거나 형식을 직접 변환할 필요가 없다.

## 무엇이 좋은가

- **어디가 좋은 부분인지 보인다.** 곡 전체의 음량을 파형으로 그린다. 파형을 클릭하면 그 위치로 이동한다.
- **손으로도, 0.1초 단위로도 자른다.** QuickTime 처럼 노란 손잡이를 끌거나, 길이는 그대로 두고 구간만 옮기거나, 시작과 끝을 초로 입력한다.
- **벨소리 길이 제한을 넘지 않는다.** 손잡이는 40초에서 멈추고, 더 긴 구간을 입력하면 만들기 전에 알려 준다.
- **만들기 전에 들어 본다.** 고른 구간을 페이드 인·아웃(각각 최대 2초)까지 적용해 들려준다.
- **결과를 바로 끌어낸다.** 완성된 파일을 Finder 나 음악 앱에 끌어다 놓거나 ⌘S 로 저장한다.
- **음악이 Mac 밖으로 나가지 않는다.** 앱에 네트워크 코드가 없고 원본 파일도 바꾸지 않는다.

mp3, m4a, wav, aiff 등 macOS 가 재생할 수 있는 오디오를 열고, 오디오 파일의 기본 앱은 바꾸지 않는다. 화면은 시스템 언어가 한국어면 한국어로, 그 밖에는 영어로 나온다.

## Quick Start

macOS 15 이상과 Apple Silicon Mac(M1 이상)이 필요하다. Intel Mac 은 지원하지 않는다.

1. [최신 릴리스](https://github.com/TeiNam/RingMaBell/releases/latest)에서 `RingMaBell-x.y.z.dmg` 를 내려받아 연다.
2. `RingMaBell` 을 `Applications` 로 끌어다 놓는다.
3. 응용 프로그램 폴더에서 RingMaBell 을 연다.

> [!IMPORTANT]
> Apple 공증을 받지 않은 앱이라 처음 실행할 때 macOS 가 막는다.
> 경고창을 닫고 시스템 설정 → 개인정보 보호 및 보안 아래쪽에서 **그래도 열기**를 누른다.

제대로 열리면 "오디오 파일을 끌어다 놓으세요"라고 적힌 창이 나온다.

<details>
<summary>소스에서 빌드하기</summary>

Swift 6.2 이상이 든 Xcode Command Line Tools 가 필요하다. Xcode 전체는 없어도 된다. 직접 빌드한 앱은 위의 경고 없이 열린다.

```bash
git clone https://github.com/TeiNam/RingMaBell.git
cd RingMaBell
./build.sh
open build/RingMaBell.app
```

`build.sh` 는 테스트를 돌린 뒤 `build/RingMaBell.app` 과 `build/RingMaBell.dmg` 를 만든다.

</details>

## 노래에서 벨소리까지

<img src="docs/assets/workflow.ko.svg" alt="RingMaBell 에 노래를 넣고 최대 40초 구간을 고른 뒤 페이드까지 적용해 미리 듣는다. 마음에 들지 않으면 다시 고르고, 마음에 들면 .m4r 파일을 만든다. 파일을 저장해 Finder 에서 iPhone 에 놓고, 사운드 및 햅틱에서 벨소리로 선택한다." width="800">

1. 오디오 파일을 창이나 Dock 아이콘에 끌어다 놓거나 ⌘O 를 누른다.
2. 노란 손잡이를 끌어 구간을 고른다. **현재 위치**를 누르면 재생 위치가 시작이나 끝으로 들어간다.
3. 필요하면 **페이드 인**·**페이드 아웃**을 켜고 **구간 미리듣기**를 누른다.
4. **벨소리 만들기**를 눌러 결과를 들어 본 뒤, 파일 아이콘을 Finder 로 끌어내거나 **저장…**(⌘S)을 누른다.
5. iPhone 을 연결해 Finder 사이드바에서 선택하고, 그 창에 `.m4r` 파일을 놓는다.
6. iPhone 의 설정 → 사운드 및 햅틱 → 벨소리에서 고른다.

구간이 4초보다 짧으면 페이드는 각각 구간 길이의 절반만 쓴다.

## 문서와 의견

- [개발 안내](docs/development.md): 빌드 과정, 자동 릴리스, 프로젝트 구조
- [Issues](https://github.com/TeiNam/RingMaBell/issues): 버그 신고와 제안

## 라이선스

Copyright © 2026 TeiNam. [CC BY-NC-SA 4.0](LICENSE) 을 따른다. 출처를 밝혀야 하고, 상업적으로 쓸 수 없으며, 고친 버전은 같은 라이선스로 공유해야 한다.
