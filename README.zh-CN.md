# Kuma Open · 库玛开源版

[![MIT](https://img.shields.io/badge/license-MIT-146456)](LICENSE)
![macOS](https://img.shields.io/badge/macOS-14%2B-263c44)
![Swift](https://img.shields.io/badge/Swift-6-e65b36)
[![Version](https://img.shields.io/badge/version-0.2.0-146456)](Resources/Info.plist)

[English](README.md) · [官网](https://trykuma.app) · 作者 [怡玮 Yiwei](https://x.com/Yiwei_growth) · [第三方声明](NOTICE.md)

在 Mac 上并排查看 iPhone 画面，选中一台后切到聚焦视图。通过 USB 查看画面，用蓝牙键鼠操作，也可以按需启用本机 MCP。开源版在本地运行，不含商业版的云端连接器、团队服务或计费系统。

## 17 秒看网页工作台

[![从 Dashboard 进入单机面板，平铺查看三台设备，再聚焦其中一台](docs/kuma-open.gif)](docs/kuma-open.mp4)

[播放 MP4](docs/kuma-open.mp4) · [分步演示](docs/demo.md) · [网页演示文件](Panel)

下载仓库后，用浏览器打开 [Panel/index.html](Panel/index.html)。在 Dashboard 点击「单机面板」，先平铺查看三台设备，再点一台进入聚焦。网页使用离线示例，不连接真机。

## Mac 应用离线预览

需要 macOS 14 或更高版本及 Swift 6 工具链。从仓库根目录运行以下命令。

```sh
swift build -j 5
.build/debug/iphone-use --offline --devices 3
```

离线模式使用内置绘制的三个测试画面，可以切换设备、搜索、聚焦以及查看接入说明。它在设备服务、蓝牙和本机 HTTP 服务启动前进入预览。加上 `--empty` 可以检查首次连接流程。加上 `--en` 可以查看英文界面。关闭窗口即可退出。

## 连接自己的手机

1. 退出离线预览，运行 `.build/debug/iphone-use`。使用能传数据的 USB 线，解锁 iPhone，确认信任本机。按系统提示允许 Mac 访问相机，用于读取 USB 画面。
2. 核对设备名称和当前画面。画面连接和输入就绪分别显示。多机使用时，右侧面板只对应当前选择。
3. 第一次使用建议在「输入后端」选蓝牙，打开 iPhone「辅助功能」里的辅助触控，完成配对，先在无敏感信息的页面验证指针。这个流程无需 Apple Developer 账号，也无需给 iPhone 安装或续签应用。
4. 既有设备选择逻辑会优先记住手动选择，新设备在 iOS 17.3 及以上可能预选 USB Touch。该实验通道受机型、系统、开发者模式及兼容映像限制。使用前阅读 [映像管理与恢复](docs/USB_DDI_MANAGEMENT.md)。USB 投屏和 USB Touch 是两个独立能力。

## 本机脚本与 MCP

正常打开工作台时，本机 HTTP 控制接口关闭。仅在需要脚本或本地 MCP 时，退出应用后显式启动。

```sh
.build/debug/iphone-use --local-api
```

只在可信 Mac 上启用。控制接口只监听 `127.0.0.1:17494`，本机其他进程也可调用。不要转发端口。结束使用后退出应用，正常启动即可关闭。自定义端口时，给工作台与 MCP 进程设置相同的 `KUMA_OPEN_PORT`。

| 用途 | 入口 |
| --- | --- |
| 在另一个终端查看设备清单 | `curl -fsS http://127.0.0.1:17494/devices` |
| 本机 stdio MCP | 客户端指定可执行文件的绝对路径，参数为 `mcp` |
| 只检查 MCP 协议和工具清单 | `python3 scripts/check-mcp.py -- .build/debug/iphone-use mcp` |

调用设备工具前核实完整设备 ID 和屏幕内容。向外部客户端开放本机工具时，设备信息与截图可能进入该客户端。按实际授权范围使用。本仓库只提供本机工具，未打包平台账号、云端连接器或团队服务。

## 构建与测试

```sh
swift test -j 5
./scripts/check-input-routing.sh
./scripts/check-ddi-recovery.sh
./scripts/build-app.sh
python3 scripts/check-mcp.py
```

完整测试需要安装 Xcode。两个额外检查使用模拟设备。

本机测试包输出到 `build/Kuma-Open-macOS.zip`，包含 `Kuma Open.app` 和许可文件。默认使用 macOS 本机临时签名，未做公证。需要网络下载或特定测试材料的检查默认跳过。单元测试、离线预览和工具清单检查均不能代替真机验证。

## 工程目录

| 路径 | 范围 |
| --- | --- |
| [Panel](Panel) | 可选的网页界面样式与模板，独立于原生应用。 |
| [App](Sources/iPhoneUse/App) · [UI](Sources/iPhoneUse/UI) | 原生窗口、设备列表、首次连接、离线预览与本机服务启动条件 |
| [Capture](Sources/iPhoneUse/Capture) · [Devices](Sources/iPhoneUse/Devices) | 设备识别、USB 画面、截图、录制、OCR |
| [Bluetooth](Sources/iPhoneUse/Bluetooth) · [Input](Sources/iPhoneUse/Input) | 蓝牙键鼠、指针校准、输入路由与实验性 USB 触控 |
| [Accessibility](Sources/iPhoneUse/Accessibility) · [AppManagement](Sources/iPhoneUse/AppManagement) | 受设备条件限制的界面结构读取、应用查询与管理 |
| [API](Sources/iPhoneUse/API) · [MCP](Sources/iPhoneUse/MCP) | 回环 HTTP 和本机 stdio 工具 |
| [Tests](Tests/iPhoneUseTests) | Swift 测试与合成样例 |

## 许可与来源

本工程沿用 [MIT 许可](LICENSE)，原始项目为 YueChen 的 [iPhone Use](https://github.com/YueChen-C/iPhone-use)。署名与基线见 [NOTICE](NOTICE.md)。`docs` 中的历史硬件记录来自原工程，其适用范围以各文件中的测试条件为准。仓库不附带开发者磁盘映像。
