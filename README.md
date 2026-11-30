# OpenRung for OpenWrt（x86_64 / ARM64 / ARMv7）

![Open Source](https://img.shields.io/badge/Open%20Source-Public%20Repository-blue?logo=github)
![Platform](https://img.shields.io/badge/Platform-OpenWrt%20x86__64%20%7C%20ARM64%20%7C%20ARMv7-blue)
![Build](https://img.shields.io/badge/Build-GitHub%20Actions-success)

面向 OpenWrt 系列固件的 OpenRung CLI + 中文 LuCI 管理包。项目提供 x86_64 七固件安装包，以及 ARM64、ARMv7 对应架构的软件包和自动识别安装逻辑。

> **当前正式版：** [OpenRung 七固件统一正式版 v1.1.0（x86_64 + ARM64 + ARMv7）](https://github.com/mengxianbo/openwrt-openrung/releases/tag/openrung-x86_64-universal-v1.1.0)。旧版 v1.0.0 保留用于回滚，不再作为当前推荐安装版本。

> **许可证：** 本项目自编写的代码采用 **GNU GPL-3.0-or-later**。集成的 OpenRung 客户端及第三方组件仍遵守各自上游许可证与版权声明，详见 [LICENSE](./LICENSE) 和 [OpenRung 上游许可证](https://github.com/openrung/openrung/blob/main/LICENSE)。

## 一键安装（推荐）

适用于已列入本项目支持范围的设备。请使用 root 用户通过 SSH 执行：

```sh
rm -f /tmp/openrung-install.sh
wget -O /tmp/openrung-install.sh https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.1.0/install.sh
chmod 755 /tmp/openrung-install.sh
sh /tmp/openrung-install.sh
```

安装器固定使用 v1.1.0 正式版，先检查 Release 状态，再依据设备 CPU 架构、固件 ID/版本/系统描述、ABI 和实际包管理器选择匹配的软件包，并执行 SHA256 校验。校验失败或找不到匹配包时会停止，不会跳过校验强行安装。

**注意：** 通用识别不代表兼容所有 OpenWrt 衍生固件或所有 x86_64/ARM 设备。请以本页列出的构建目标和完整说明为准。

## v1.1.0 x86_64 固件包

| 固件目标 | 核心客户端 | LuCI 管理界面 |
|---|---|---|
| OpenWrt 23.05.6（IPK） | `openrung-client-openwrt-23.05.6.ipk` | `luci-app-openrung-openwrt-23.05.6.ipk` |
| OpenWrt 24.10.8（IPK） | `openrung-client-openwrt-24.10.8.ipk` | `luci-app-openrung-openwrt-24.10.8.ipk` |
| OpenWrt 25.12.6（APK） | `openrung-client-openwrt-25.12.6.apk` | `luci-app-openrung-openwrt-25.12.6.apk` |
| ImmortalWrt 25.12.2（APK） | `openrung-client-immortalwrt-25.12.2.apk` | `luci-app-openrung-immortalwrt-25.12.2.apk` |
| LEDE x86_64（IPK） | `openrung-client-lede.ipk` | `luci-app-openrung-lede.ipk` |
| iStoreOS x86_64（APK） | `openrung-client-istoreos.apk` | `luci-app-openrung-istoreos.apk` |
| KWRT x86_64（APK） | `openrung-client-kwrt.apk` | `luci-app-openrung-kwrt.apk` |
| X-WRT x86_64（APK） | `openrung-client-x-wrt.apk` | `luci-app-openrung-x-wrt.apk` |

以上列出的是当前 Release 的具体构建目标；不要将 IPK 与 APK 混用，也不要把未列出的固件版本视为已验证支持。

## ARM 架构支持

| 架构 | OpenWrt package arch | 包格式 | 说明 |
|---|---|---|---|
| ARM64 | `aarch64_generic` | IPK | ARM64 构建目标 |
| ARMv7 | `arm_cortex-a7` | IPK | Cortex-A7，GOARM=7 |

ARM 包使用独立的 `ARM-SHA256SUMS`。安装器会检查 CPU 架构、包管理器和包架构；不匹配即停止。ARMv5/v6、其他未验证的 ARM32 ABI，以及未列出的 ARM64 package arch 不在当前支持范围内。

## 安装后初始化与检查

安装完成后，可按需初始化并启动服务：

```sh
uci set openrung.main.enabled='1'
uci set openrung.main.mode='proxy'
uci set openrung.main.proxy_port='44025'
uci set openrung.main.passwall_guard='1'
uci commit openrung
/etc/init.d/openrung enable
/etc/init.d/openrung restart
```

检查服务和本地监听：

```sh
/etc/init.d/openrung status
ubus call service list '{"name":"openrung"}'
ss -lntp 2>/dev/null | grep ':44025' || netstat -lntp 2>/dev/null | grep ':44025'
logread -e openrung | tail -50
```

- LuCI 页面菜单名称为 **OpenRung**，提供中文配置界面。
- 默认本地代理监听地址为 `127.0.0.1:44025`，仅绑定回环地址，不向 LAN 暴露无认证代理。
- 可在 LuCI 页面修改本地监听端口，保存后重启服务生效。
- 节点筛选支持国家代码、Relay ID、Relay Label；全部留空时由官方引擎自动选择。
- 进程运行或本地端口监听只证明本地服务已启动，不能单独证明远端节点已连接；还需进行实际网络访问测试。

## 卸载

卸载前建议先备份配置。以下命令会停止服务并移除程序包，默认保留 `/etc/config/openrung`：

**APK 固件：**
```sh
/etc/init.d/openrung stop
/etc/init.d/openrung disable
apk del luci-app-openrung
apk del openrung-client
```

**IPK 固件：**
```sh
/etc/init.d/openrung stop
/etc/init.d/openrung disable
opkg remove luci-app-openrung
opkg remove openrung-client
```

完整的一键安装、逐固件手动下载、SHA256 校验、升级、自动识别卸载、配置备份与可选清理步骤，请查看[《七固件安装使用说明》](./七固件安装使用说明.md)。

## 项目实现与安全说明

- `openrung-client`：从 OpenRung 上游源码构建的 Linux 客户端。
- `luci-app-openrung`：中文 LuCI 管理界面。
- 使用 procd 管理后台服务并配置开机启动和进程异常重启。
- 默认使用无 TUN 的本地代理模式。
- LuCI 状态检查实际 TCP 监听地址/端口，并区分进程状态与监听状态。
- PassWall 联动检查会在检测前后恢复原有运行状态。
- 每次构建记录打包仓库与上游源码的精确 commit，并随包提供 `SOURCE-INFO.txt`、许可证及第三方声明文件。

## 运行验收清单

1. LuCI 状态栏显示实际监听地址和端口。
2. `ubus call service list '{"name":"openrung"}'` 显示服务实例正在运行。
3. `ss -lntp` 或 `netstat -lntp` 显示配置端口正在监听。
4. 修改端口后，旧端口停止监听，新端口开始监听。
5. 重启路由器后服务能够自动启动。
6. 使用本地代理完成实际网络访问，确认远端连接可用。

**构建验证不等于所有实体设备安装验证。** 设备最终是否可用，还取决于固件差异、依赖、网络环境和实际运行测试。

## 相关链接

- [v1.1.0 正式版下载](https://github.com/mengxianbo/openwrt-openrung/releases/tag/openrung-x86_64-universal-v1.1.0)
- [七固件完整安装与卸载说明](./七固件安装使用说明.md)
- [GitHub Actions 构建记录](https://github.com/mengxianbo/openwrt-openrung/actions)
- [问题反馈](https://github.com/mengxianbo/openwrt-openrung/issues)

---

<div align="center">

**⚡ OPENWRT × OPENRUNG — BUILT FOR THE COMMUNITY**

[⭐ Star this project](https://github.com/mengxianbo/openwrt-openrung) · [View Repository](https://github.com/mengxianbo/openwrt-openrung)

</div>
