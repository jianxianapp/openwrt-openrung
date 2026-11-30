# OpenRung 七固件统一正式版 v1.0.0（x86_64 + ARM64 + ARMv7）

**唯一推荐下载入口：** 本 Release 页面。保留原 x86_64 七固件正式版的全部安装包和校验文件，不删除、不覆盖原有 x86_64 资产；在同一 Release 中新增 ARM64、ARMv7 IPK 及独立校验清单。

## 一、支持架构与安装包

### 原有 x86_64 七固件（原资产保持不变）

| 固件 | 核心客户端 | LuCI 管理界面 | 格式 |
|---|---|---|---|
| OpenWrt 25.12.6 | `openrung-client-openwrt-25.12.6.apk` | `luci-app-openrung-openwrt-25.12.6.apk` | APK |
| OpenWrt 24.10.8 | `openrung-client-openwrt-24.10.8.ipk` | `luci-app-openrung-openwrt-24.10.8.ipk` | IPK |
| ImmortalWrt 25.12.2 | `openrung-client-immortalwrt-25.12.2.apk` | `luci-app-openrung-immortalwrt-25.12.2.apk` | APK |
| LEDE | `openrung-client-lede.ipk` | `luci-app-openrung-lede.ipk` | IPK |
| iStoreOS | `openrung-client-istoreos.apk` | `luci-app-openrung-istoreos.apk` | APK |
| KWRT | `openrung-client-kwrt.apk` | `luci-app-openrung-kwrt.apk` | APK |
| X-WRT | `openrung-client-x-wrt.apk` | `luci-app-openrung-x-wrt.apk` | APK |

### 新增 ARM 架构

| CPU / OpenWrt package arch | 核心客户端 | LuCI 管理界面 | 格式 |
|---|---|---|---|
| ARM64 / `aarch64_generic` | `openrung-client-arm64.ipk` | `luci-app-openrung-arm64.ipk` | IPK |
| ARMv7 / `arm_cortex-a7` | `openrung-client-arm32.ipk` | `luci-app-openrung-arm32.ipk` | IPK |

ARM 构建只发布 IPK。ARM32 使用 Go `GOARM=7`，仅对应 `arm_cortex-a7`；不包含 ARMv5、ARMv6 或其他 ARM32 ABI。ARM64 当前目标为 `aarch64_generic`，不代表所有 ARM64 package architecture。

## 二、一键自动安装

SSH 登录路由器，以 root 执行：

```sh
wget -O /tmp/openrung-install.sh https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/install.sh
chmod 755 /tmp/openrung-install.sh
sh /tmp/openrung-install.sh
```

安装器检查 `uname -m`、固件信息、包管理器及 `opkg print-architecture`。x86_64 继续按原七种固件选择 APK/IPK；ARM64 只在 `aarch64_generic` + opkg 匹配时安装 ARM64 IPK；ARMv7 只在 `arm_cortex-a7` + opkg 匹配时安装 ARMv7 IPK。未知架构、包管理器或 ABI 不匹配会停止。

## 三、校验清单

- x86_64：继续使用原有 `SHA256SUMS`，内容和对应资产不变。
- ARM64 / ARMv7：使用新增的 `ARM-SHA256SUMS`。不要与 x86_64 的清单混用。

## 四、安装后初始化与状态检查

```sh
uci set openrung.main.enabled='1'
uci set openrung.main.mode='proxy'
uci set openrung.main.proxy_port='44025'
uci set openrung.main.passwall_guard='1'
uci commit openrung
/etc/init.d/openrung enable
/etc/init.d/openrung restart
sleep 5
/etc/init.d/openrung status
ubus call service list '{"name":"openrung"}'
ss -lntp 2>/dev/null | grep ':44025' || netstat -lntp 2>/dev/null | grep ':44025'
logread -e openrung | tail -80
```

默认代理地址为 `127.0.0.1:44025`。本地端口监听不等于远端节点连接成功，请实际测试代理流量。

## 五、停止与卸载

```sh
/etc/init.d/openrung stop
/etc/init.d/openrung disable
cp /etc/config/openrung /root/openrung.config.backup 2>/dev/null || true
```

APK 固件：

```sh
apk del luci-app-openrung openrung-client
```

IPK 固件（包括 ARM）：

```sh
opkg remove luci-app-openrung
opkg remove openrung-client
```

## 六、旧版本与兼容性说明

原有 x86_64 七固件正式版资产全部保留，旧 Release 数据也不删除。当前唯一推荐下载入口仍是本 Release；Release 页面仅保留可安装包、校验清单和构建元数据。固件版本、CPU ABI、软件包架构或包管理器不匹配时不要强制安装。完整逐固件说明、详细安装命令和卸载命令见仓库文件[《七固件安装使用说明》](https://github.com/mengxianbo/openwrt-openrung/blob/main/七固件安装使用说明.md)。安装脚本源码：[install.sh](https://github.com/mengxianbo/openwrt-openrung/blob/main/install.sh)。这些说明文件不作为 Release 附件发布。
