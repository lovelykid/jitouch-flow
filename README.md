# Jitouch Flow

Jitouch Flow is an Apple Silicon continuation of [Jitouch 2.82.1](https://github.com/JitouchApp/Jitouch) for MacBook trackpads, Magic Trackpad, and Magic Mouse. It brings responsive window movement and resizing to the classic Jitouch gestures and opens settings from the menu bar.

[简体中文](README.zh-CN.md) · [Download for Apple Silicon](https://github.com/lovelykid/jitouch-flow/releases/latest)

## Install

1. Quit any running copy of Jitouch or Jitouch Classic Test. If the old preference pane starts Jitouch again at login, turn it off there.
2. Download and unzip `Jitouch-Flow-1.0.0-arm64.zip`. Move **Jitouch Flow.app** to **Applications** and open it.
3. Allow Jitouch Flow under **System Settings → Privacy & Security → Accessibility**. If gesture input is still unavailable, use **Check Permissions…** in the menu bar and check **Input Monitoring**. Quit and reopen the app after granting access.
4. Select **Open Preferences…** from the menu bar to edit gestures. To start it at login, add the app under **System Settings → General → Login Items & Extensions**.

The first release is an arm64 build with a macOS 12.0 deployment target, tested on an M1 Max running macOS 27. It is ad-hoc signed and has no Apple notarization. If macOS blocks the first launch, review the alert and use **Open Anyway** under **Privacy & Security** if you choose to trust the download.

Jitouch Flow uses the same settings domain as the 282109 test build so existing test profiles carry over. macOS may ask you to authorize the renamed app again.

## Move or resize a window

In Preferences, set **One-Fix One-Slide** to **Move / Resize** on the **Trackpad** tab. Hold one finger on the left and slide a second finger on the right down to enter move mode or up to enter resize mode. Lift the second finger, then move the remaining finger to adjust the window. Tap to exit.

Window control depends on what the target app exposes through macOS Accessibility. The menu bar lets you control **Show Window Gesture Icon** and **Show Character Strokes** independently.

## Build from source

On a Mac with Xcode, run:

```sh
bash scripts/build-local.sh
```

The script builds an ad-hoc signed Apple Silicon app at `build/local/Build/Products/Release/Jitouch Flow.app` with the settings helper embedded. The two Xcode projects contain the gesture engine and the original preference pane. The release archive includes a license copy, and the matching source is available from the release tag.

## Credits and license

Original work copyright © Supasorn Suwajanakorn and Sukolsak Sakshuwong. Modified work copyright © Aaron Kollasch. Jitouch Flow is based on the GPL-licensed [JitouchApp/Jitouch](https://github.com/JitouchApp/Jitouch) project and is distributed under the [GNU General Public License v3.0](LICENSE).
