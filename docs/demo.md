# Kuma · 网页工作台演示

[![Kuma Dashboard → 单机面板 → 设备平铺 → 聚焦](kuma-open.gif)](kuma-open.mp4)

[播放视频 · Watch the MP4](kuma-open.mp4) · [中文说明](../README.zh-CN.md) · [English README](../README.md)

下载并解压仓库，在浏览器中打开 [Panel/index.html](../Panel/index.html)。演示使用三台虚拟设备，不需要账号或真机。点击「重置演示」可清空当前页面的记录和选择。

Open [Panel/index.html](../Panel/index.html) from a local copy of the repository. The web demo uses three sample devices and runs offline. Choose **重置演示** to clear the session.

| 时间 | 操作 | What to look for |
| --- | --- | --- |
| 00:00 | 在 Dashboard 查看在线设备、投屏数量和当前设备。 | Check the three connected sample screens. |
| 00:03 | 点击「单机面板」，先进入设备平铺。 | **Single device** opens the grid. |
| 00:06 | 点击 iPhone 02 的画面，进入聚焦。 | Select the middle phone to inspect it. |
| 00:09 | 在左侧切换到 iPhone 03。 | The screen and device details change together. |
| 00:12 | 点击「返回设备平铺」，第三台仍保持选中。 | Return to the grid with iPhone 03 selected. |
| 00:15 | 回到 Dashboard，核对当前设备。 | The Dashboard now shows iPhone 03. |

## Mac 应用 · Native app

视频录制的是网页交互。Mac 应用 v0.2.0 的离线预览直接从设备平铺开始，可在平铺与聚焦之间切换。

The video shows the web demo. Version 0.2.0 of the native Mac app opens directly in the grid. To try its offline preview, run the following commands from the repository root.

```sh
swift build -j 5
.build/debug/iphone-use --offline --devices 3 --en
```

## Checks for 0.2.0 · 验证范围

On an Apple silicon Mac with Swift 6.1, XCTest reported 897 passes, 7 opt-in skips and 0 failures. The simulated input routing checks, six recovery scenarios and MCP handshake with 24 tools passed. Live downloads, external image fixtures and a configured device were outside this run.

本次在 Apple 芯片 Mac 上使用 Swift 6.1 测试。897 项通过，7 项需额外配置的测试跳过，0 项失败。模拟输入切换、6 项恢复场景和 MCP 的 24 个工具清单检查均通过。未验证真机控制、在线映像下载或外部映像样本。
