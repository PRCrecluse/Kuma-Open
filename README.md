# Kuma Open

[![MIT](https://img.shields.io/badge/license-MIT-146456)](LICENSE)
![macOS](https://img.shields.io/badge/macOS-14%2B-263c44)
![Swift](https://img.shields.io/badge/Swift-6-e65b36)
[![Version](https://img.shields.io/badge/version-0.2.0-146456)](Resources/Info.plist)

[简体中文](README.zh-CN.md) · [Website](https://trykuma.app) · By [Yiwei / 怡玮](https://x.com/Yiwei_growth) · [Credits](NOTICE.md)

View iPhone screens side by side on macOS, select a device and switch to a focused view. Kuma Open uses USB for the display and supports Bluetooth keyboard and mouse input. A local MCP server is available on demand.

## Web demo · 17 seconds

[![Open Single device from the Dashboard, view three screens and focus on one iPhone](docs/kuma-open.gif)](docs/kuma-open.mp4)

[Watch the MP4](docs/kuma-open.mp4) · [Walkthrough](docs/demo.md) · [Web demo files](Panel)

Open [Panel/index.html](Panel/index.html) locally in your browser. Choose **单机面板** (Single device) to see the grid, then click a screen to focus on it. All three phones are samples. The web demo runs offline and sends no device input.

## Try the Mac app without a phone

On macOS 14 or later with Swift 6, run these commands from the repository root.

```sh
swift build -j 5
.build/debug/iphone-use --offline --devices 3 --en
```

Select **iPhone 2**, choose **Focus**, then switch to **iPhone 1** in the sidebar. Choose **Grid** to return to all three devices. Offline mode starts before device discovery, Bluetooth and the local API. Add `--empty` for the first-connection screen or omit `--en` for Chinese.

## Connect your iPhone

1. Close the preview and run `.build/debug/iphone-use`. Connect an unlocked iPhone over a data-capable USB cable, trust the Mac and allow camera access for USB capture.
2. Check the device name and live screen. The inspector shows display and input status separately.
3. For a first session, choose **Bluetooth**, enable AssistiveTouch on the iPhone and pair the devices. Verify pointer movement on a harmless screen before clicking. This route requires no Apple Developer account or app installation on the phone.
4. On iOS 17.3 and later the app may preselect experimental USB Touch for new devices. Your manual selection is remembered. USB Touch requires compatible hardware, Developer Mode and a compatible developer disk image. Read the [setup and recovery guide](docs/USB_DDI_MANAGEMENT.md) before enabling it.

## Local MCP and HTTP

The control API is off by default. To enable it, quit the app and start the workbench with `.build/debug/iphone-use --local-api`. In another terminal, list devices with `curl -fsS http://127.0.0.1:17494/devices`. For MCP, configure a trusted stdio client with the absolute path to the executable and the argument `mcp`.

Local processes can access this port. Never forward it. Check the full device ID and current screen before sending input. A connected client may receive device details and screenshots. Quit and relaunch normally to turn off the API. If you set `KUMA_OPEN_PORT`, use the same value in both processes.

## Test and package

Run with Xcode selected. The MCP check verifies the protocol and tool list without sending input.

```sh
swift test -j 5
./scripts/check-input-routing.sh
./scripts/check-ddi-recovery.sh
./scripts/build-app.sh
python3 scripts/check-mcp.py
```

The build creates `build/Kuma-Open-macOS.zip` with an ad-hoc signed, unnotarized Mac app. Tests that need downloads, device configuration or external fixtures are opt-in. See the [demo and verification notes](docs/demo.md) for what was tested.

## Scope and credits

This repository contains the [native workspace](Sources/iPhoneUse/UI), [device tools](Sources/iPhoneUse), [tests](Tests) and optional [web presentation assets](Panel). Cloud connectors, billing and team services belong to the commercial edition and are excluded here.

Kuma Open is released under [MIT](LICENSE). It builds on [YueChen’s iPhone Use](https://github.com/YueChen-C/iPhone-use) and includes contributions adapted from [Sunghyun Kim’s iphone-use](https://github.com/sunghyun-k/iphone-use). See [NOTICE](NOTICE.md) for revisions and font licenses. No developer disk image is bundled.
