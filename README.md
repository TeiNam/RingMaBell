<div align="center">

<img src="docs/assets/logo.png" alt="RingMaBell logo" width="96">

# RingMaBell

**Turn any part of a song into an iPhone ringtone, right on your Mac.**

[![Release build](https://github.com/TeiNam/RingMaBell/actions/workflows/release.yml/badge.svg)](https://github.com/TeiNam/RingMaBell/actions/workflows/release.yml)
[![Latest release](https://img.shields.io/github/v/release/TeiNam/RingMaBell)](https://github.com/TeiNam/RingMaBell/releases/latest)
[![License: CC BY-NC-SA 4.0](https://img.shields.io/badge/license-CC%20BY--NC--SA%204.0-lightgrey)](LICENSE)
[![Platform: macOS 15+, Apple Silicon](https://img.shields.io/badge/platform-macOS%2015%2B%20%7C%20Apple%20Silicon-black?logo=apple&logoColor=white)](#quick-start)

![Swift](https://img.shields.io/badge/Swift-6.2-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-0D96F6?logo=swift&logoColor=white)

[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20A%20Coffee-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/teinam)

[Download](https://github.com/TeiNam/RingMaBell/releases/latest) · [Quick Start](#quick-start) · [How it works](#from-song-to-ringtone) · [Development](docs/development.md)

**English** · [한국어](README.ko.md) · [日本語](README.ja.md)

<img src="docs/assets/demo.gif" alt="The selection moves to the chorus of a song, is trimmed to 22.8 seconds, gets fade in and fade out, is previewed, and becomes Summer Night.m4r" width="800">

</div>

RingMaBell is a small macOS app that cuts the part you like out of an audio file and saves it as an iPhone ringtone (`.m4r`).
Drop in a song, drag two handles, listen, and save. There is no file to rename and no format to convert by hand.

## Why RingMaBell

- **See where the good part is.** The whole song is drawn as a loudness waveform. Click anywhere to jump there.
- **Trim by hand or to a tenth of a second.** Drag the yellow handles as in QuickTime, slide the whole selection without changing its length, or type the start and end in seconds.
- **Stay within the ringtone limit.** The handles stop at 40 seconds, and a longer typed range is rejected before you export.
- **Hear it before you make it.** Preview the selection with the fade-in and fade-out you chose, up to 2 seconds each.
- **Drag the result out.** Drop the finished file on Finder or the Music app, or save it with ⌘S.
- **Your music stays on your Mac.** The app has no networking code and leaves the original file unchanged.

It opens mp3, m4a, wav, aiff, and other audio that macOS can play, and does not change your default audio app. The interface is in Korean on Korean systems and in English everywhere else.

## Quick Start

You need macOS 15 or later on an Apple Silicon Mac (M1 or later). Intel Macs are not supported.

1. Download `RingMaBell-x.y.z.dmg` from the [latest release](https://github.com/TeiNam/RingMaBell/releases/latest) and open it.
2. Drag `RingMaBell` onto `Applications`.
3. Open RingMaBell from the Applications folder.

> [!IMPORTANT]
> The app is not notarized by Apple, so macOS blocks the first launch.
> Close the alert, go to System Settings → Privacy & Security, scroll down, and click **Open Anyway**.

When it works, you see a window that says "Drop an audio file here".

<details>
<summary>Build from source</summary>

This needs the Xcode Command Line Tools with Swift 6.2 or later, not the full Xcode. An app you build yourself opens without the warning above.

```bash
git clone https://github.com/TeiNam/RingMaBell.git
cd RingMaBell
./build.sh
open build/RingMaBell.app
```

`build.sh` runs the tests, then creates `build/RingMaBell.app` and `build/RingMaBell.dmg`.

</details>

## From song to ringtone

<img src="docs/assets/workflow.en.svg" alt="In RingMaBell you drop in a song, pick a part of up to 40 seconds, and preview it with fades. If it is not right you pick again; if it sounds good you make the .m4r file. Then you save the file, drop it on your iPhone in Finder, and choose it as the ringtone in Sounds &amp; Haptics." width="800">

1. Drop an audio file on the window or the Dock icon, or press ⌘O.
2. Drag the yellow handles to choose the part. **Current Time** sets the start or end to the playback position.
3. Turn on **Fade In** or **Fade Out** if you want them, then click **Preview Selection**.
4. Click **Make Ringtone** and play the result, then drag the file icon to Finder or click **Save…** (⌘S).
5. Connect your iPhone, select it in the Finder sidebar, and drop the `.m4r` file on that window.
6. On the iPhone, open Settings → Sounds & Haptics → Ringtone and choose it.

If the selection is shorter than 4 seconds, each fade uses half of its length.

## Documentation and feedback

- [Development guide](docs/development.md) (in Korean): build steps, automatic releases, and project structure
- [Issues](https://github.com/TeiNam/RingMaBell/issues): bug reports and ideas

## License

Copyright © 2026 TeiNam. Licensed under [CC BY-NC-SA 4.0](LICENSE): give credit, do not use it commercially, and share modified versions under the same license.
