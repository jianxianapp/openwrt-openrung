# OpenRung 发布说明

## 当前正式发布目标

OpenRung 当前只发布官方 OpenWrt 24.10.3 r28872-daca7c049b 的 x86_64/amd64 IPK 组合。

### 正式 Release 资产

- `openrung-client_x86_64.ipk`：客户端，架构 x86_64。
- `luci-app-openrung_all.ipk`：LuCI 管理界面，架构无关。
- `IPK-SHA256SUMS`：两个 IPK 及构建版本文件的 SHA256 校验清单。

主路由、旁路由、PVE LXC、x86_64 实体机共用相同资产。

## 旧版本说明

历史 Release `openrung-x86_64-universal-v1.1.0` 曾包含多个固件版本、ARM 和 APK 资产。它们仅保留作历史记录，不再代表当前支持范围，也不应被新安装器选择。

新版本发布前必须先通过唯一构建工作流中的 Go、Socket 标记、Fail Closed、IPK 结构、SHA256、OpenWrt 24.10.3 rootfs 安装与升级测试。CI 通过不代表四种真实部署场景都已完成实机验收。
