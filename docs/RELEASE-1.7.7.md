# 旅迹 iOS 1.7.7

旅迹 iOS 1.7.7（build 25）适用于 iOS 14 及以上。下载 `TravelRecorder-1.7.7.ipa`，使用 TrollStore 覆盖安装（保留已有旅程与日记数据）。

- 全新设计 iOS 桌面图标（暖沙底色 + 浅翠地貌折纸地图 + 深钴蓝轨迹与定位标），强化小尺寸下的折纸层级与地图辨识度。
- 分享海报页脚 Logo（`ShareBranding.swift`）同步更新为新版浅翠地貌折图风格。
- `scripts/generate_project.py` 默认保留自定义 `AppIcon.appiconset`，不再覆盖为旧几何图标。
- 若 TrollStore 覆盖安装后桌面图标仍显示旧缓存，请在 TrollStore 设置中执行 Refresh App Registrations / Respring 或重启手机。
- 已通过 144 项 IPA 审计检查（`scripts/audit_ipa.py`）；桌面图标与分享海报效果仍待真机最终确认。

Android 安装包见 [1.4.1 发布页](https://github.com/hanry123123/travel-recorder/releases/tag/v1.4.1)。
