# OpenRung 兼容性与构建审计

## 当前唯一支持目标

| 项目 | 目标 |
|---|---|
| 固件 | OpenWrt 24.10.3 r28872-daca7c049b |
| LuCI | openwrt-24.10 / 25.250.61039~923f8d9 |
| CPU | x86_64 / amd64 |
| SDK | x86/64，GCC 13.3.0，musl |
| 包管理器 | opkg |
| 包格式 | IPK |
| 客户端包架构 | x86_64 |
| LuCI 包架构 | all |

主路由、旁路由、PVE LXC、x86_64 实体机共用同一组 IPK，不因部署角色拆分。

## 明确排除

ARM、ARM64、ARMv7、APK、OpenWrt 其他版本，以及 ImmortalWrt、iStoreOS、LEDE、KWRT、X-WRT 均不属于当前构建、安装器或正式支持范围。历史 Release 中仍存在的旧资产仅供历史追溯，不构成当前兼容承诺。

## 固定构建输入

- OpenWrt SDK：`openwrt-sdk-24.10.3-x86-64_gcc-13.3.0_musl.Linux-x86_64.tar.zst`
- SDK SHA256：`5e189d938c2320c4c86a9565133970436a7ddf684ef8d01ee1c18c561c4ed643`
- 官方 x86/64 rootfs：`openwrt-24.10.3-x86-64-rootfs.tar.gz`
- rootfs SHA256：`7567e55ec5b6b834b2a0f27215bd6679c86fd3505c8a48398216626b586e3164`
- 唯一构建工作流：`.github/workflows/build.yml`

## 必须通过的自动化检查

1. Go 单元测试。
2. Linux VLESS TCP 实际 Socket `SO_MARK=0xff`。
3. UDP 打洞实际 Socket `SO_MARK=0xff`。
4. SO_MARK 设置失败时 Fail Closed。
5. DNS 环境变量正确传递。
6. IPK 结构、架构、SHA256 检查。
7. 官方 OpenWrt 24.10.3 x86/64 rootfs 中安装和原位升级测试。

CI 容器测试不能替代主路由、旁路由、PVE LXC、实体机的真实设备验收。任何未实际验证的环境不得标记为实机通过。

## 发布策略

只有 `Build OpenRung OpenWrt IPK` 工作流成功后，才可手动运行 `Publish OpenWrt 24.10.3 x86_64 IPK Release`。发布器只接受成功的 main 分支构建 Run，拒绝重复 tag/release，并只发布 x86_64 客户端 IPK、架构无关 LuCI IPK 和校验清单。

安装器从 GitHub `/releases/latest` 读取最新正式 Release，并严格限制 tag 前缀为 `openrung-openwrt-24.10.3-x86_64-`。
