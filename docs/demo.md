# Kuma Open demo · 工作台演示

[![Kuma Open offline preview](kuma-open.gif)](kuma-open.mp4)

[Watch the 19-second MP4 · 播放视频](kuma-open.mp4) · [English](../README.md) · [中文](../README.zh-CN.md)

The recording uses native offline preview frames with a pointer and captions added to show each action. The app draws the sample screens locally. No physical iPhone or network service is needed.

视频采用原生离线预览画面，后期添加了指针和操作提示。设备画面由应用在本地绘制，全程未连接真机。

| Time | Try it in the English UI | 中文操作 |
| --- | --- | --- |
| 00:00 | Compare the three sample screens and their input status. | 查看三台示例设备的画面和输入状态。 |
| 00:02.5 | Select **iPhone 2**. Check the device name in the right panel. | 选择第二台设备，核对右侧设备名称。 |
| 00:05 | Choose **Focus** to view just the selected phone. | 切到聚焦视图，单独查看第二台手机。 |
| 00:07.5 | Select **iPhone 1** without leaving Focus. | 在聚焦视图下切回第一台手机。 |
| 00:10 | Choose **Grid** to restore the three cards. | 切回平铺视图。 |
| 00:12.5 | Open **Scripts & API**. The guide shows example requests and leaves the API off. | 查看脚本与 API 说明。打开说明不会启用服务。 |
| 00:16.5 | Close the guide and return to the workbench. | 关闭说明，回到工作台。 |

## Reproduce · 本地体验

```sh
swift build -j 5
.build/debug/iphone-use --offline --devices 3 --en
```

Omit `--en` for Chinese. Remove the device count and add `--empty` to see the first-connection guide.

去掉 `--en` 可使用中文。将 `--devices 3` 替换为 `--empty` 可查看首次接入引导。

## Checks for 0.2.0 · 验证范围

On an Apple silicon Mac with Swift 6.1, XCTest reported 897 passes, 7 opt-in skips and 0 failures. The simulated input routing checks, six recovery scenarios and MCP handshake with 24 tools passed. Live downloads, external image fixtures and a configured device were outside this run.

本次在 Apple 芯片 Mac 上使用 Swift 6.1 测试。897 项通过，7 项需额外配置的测试跳过，0 项失败。模拟输入切换、6 项恢复场景和 MCP 的 24 个工具清单检查均通过。未验证真机控制、在线映像下载或外部映像样本。
