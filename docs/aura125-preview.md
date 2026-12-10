# 125 AURA 手把选择模式

版本标识：`v1.1.1-125aura.1`（源码预览，iOS 应用构建号 26）。基于 [xmz28/CarWithin v1.1.1](https://github.com/xmz28/CarWithin/releases/tag/v1.1.1)，参考 [150 AURA 车友版的手把设计](https://github.com/liningy123/carwithin-150aura/blob/main/source/App/CarPlayControls.swift#L280-L297)。遵循上游 AGPL-3.0-only 与保留的第三方许可、署名。与春风、Apple 和上游项目无隶属关系。

## 这个预览做了什么

- 复用已经跑通画面的「春风 6.2 寸」档位，不改仪表投屏、Wi-Fi、配对、固件或车辆控制。不会获取车机按键包。
- 默认关闭。只在该档位且本机 CarPlay 正在运行时，可在「设置 → 车把按键（实验）」启用「125 AURA 选择模式」。需要 iPhone 当前确实有蓝牙音频输出；是否来自该车辆不能由音量事件本身确定。
- 普通模式下按键仍是原来的音量或媒体动作。停车时从设置点「进入选择模式」，或在音量未触及边界时连按 ▲▼▲▼。选择模式里单按 ▲/▼ 移焦点，双击 ▲ 确认，双击 ▼ 做 CarPlay 返回。没有左右方向专用键。
- **可选「试用 SET 确认」**，默认关闭。开启后只在选择模式尝试临时成为 iOS 的正在播放 App；若仪表把 SET 送作播放/暂停且 iOS 转交该事件，单击确认、双击回 CarPlay 主页、三击退出。可能暂停音乐，退出后不承诺自动续播。音频模式不适合、出现系统中断或 SET 收不到时，使用音量键路线；物理 BACK 仍可能退出仪表投屏。
- 停止投屏、断开所选蓝牙音频、手动退出或 30 秒无操作会关闭选择模式，清理媒体回调。关闭开关即可退回上游的映射。音量键可能短暂触发系统音量；在两端边界时应先调到中间，再测试。**首次联调请停车。**

## 构建和验证边界

这里是源代码，不含 MFi 配件身份、签名材料和 IPA。用 Mac 上的 Xcode 编译：`python3 Tools/generate_project.py`，然后用 `TDSCarKit` scheme 构建。项目默认采用不同 Bundle ID `org.yulid.carwithin.aura125` 和 URL scheme `carwithin-aura125`，不要覆盖能用的原版。真机投屏需要合法授权的 CarPlay 配件身份以及你自己的 iOS 签名；它们不在本仓库。详见[上游构建文档](https://github.com/xmz28/CarWithin/blob/v1.1.1/SOURCE-BUILD.md)。

本地回归：`bash Tools/test_aura125.sh`（Swift 手势、点击去重、超时和清状态），`python3 Tools/verify_legacy62.py`（沿用上游基线）。Linux 能跑逻辑测试，但不能验证 iOS 音频回调或 Xcode 链接。另提供 macOS CI 做未签名构建；即使构建通过，不代表真车接收到 SET，也不代表行驶中可用。

建议的实车验收：停车逐项检查普通模式音量、选择模式焦点、双击确认/返回、可选 SET、断开蓝牙清状态和原版地图语音。没有收到按键信号时不换 IP，不刷车机，不用 150 专版覆盖。

## 后续预览

[自适应画布](aura125-adaptive-canvas.md)说明画面尺寸如何跟随仪表，独立于手把选择功能。
