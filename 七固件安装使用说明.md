# OpenRung 七固件统一正式版 v1.0.0：中文安装与使用说明

唯一推荐下载入口：https://github.com/mengxianbo/openwrt-openrung/releases/tag/openrung-x86_64-universal-v1.0.0

旧 Release 和附件保留作历史追溯，不再作为推荐下载入口。本版只包含以下七种 x86_64 固件构建，不包含 ARM、MIPS、RISC-V，也不承诺其他版本无条件兼容。

## 1. 固件与安装包对应表

| 固件 | 核心客户端 | LuCI 管理界面 | 格式 |
|---|---|---|---|
| OpenWrt 25.12.6 x86_64 | `openrung-client-openwrt-25.12.6.apk` | `luci-app-openrung-openwrt-25.12.6.apk` | APK |
| OpenWrt 24.10.8 x86_64 | `openrung-client-openwrt-24.10.8.ipk` | `luci-app-openrung-openwrt-24.10.8.ipk` | IPK |
| ImmortalWrt 25.12.2 x86_64 | `openrung-client-immortalwrt-25.12.2.apk` | `luci-app-openrung-immortalwrt-25.12.2.apk` | APK |
| LEDE x86_64 | `openrung-client-lede.ipk` | `luci-app-openrung-lede.ipk` | IPK |
| iStoreOS x86_64 | `openrung-client-istoreos.apk` | `luci-app-openrung-istoreos.apk` | APK |
| KWRT x86_64 | `openrung-client-kwrt.apk` | `luci-app-openrung-kwrt.apk` | APK |
| X-WRT x86_64 | `openrung-client-x-wrt.apk` | `luci-app-openrung-x-wrt.apk` | APK |

不要把 APK 当 IPK 安装，也不要跨固件家族混装。版本、架构或包管理器不匹配时应停止安装。

## 2. 推荐：一键自动识别安装

### 2.1 SSH 登录

电脑终端执行（将 IP 换成路由器管理地址）：

```sh
ssh root@192.168.1.1
```

确认设备架构和系统信息：

```sh
uname -m
cat /etc/openwrt_release
cat /etc/os-release 2>/dev/null
```

本版要求 `uname -m` 为 `x86_64`。

### 2.2 下载并运行

在路由器 SSH 终端以 root 执行：

```sh
wget -O /tmp/openrung-install.sh https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/install.sh
chmod 755 /tmp/openrung-install.sh
sh /tmp/openrung-install.sh
```

安装器自动识别固件、选择对应的核心包和 LuCI 包、下载 SHA256SUMS、校验安装包、使用原生包管理器安装、写入默认配置、启用服务并检查端口。未知系统或包格式不匹配会停止，不会回退到旧 Release，也不会强制安装。

### 2.3 自动识别失败时

先查看：

```sh
cat /etc/openwrt_release
cat /etc/os-release 2>/dev/null
uname -m
```

确认设备型号后，允许使用以下精确标识手动指定：

- `openwrt-25.12.6`
- `openwrt-24.10.8`
- `immortalwrt-25.12.2`
- `lede`
- `istoreos`
- `kwrt`
- `x-wrt`

例如，确认设备确实为 LEDE x86_64、且包管理器为 opkg：

```sh
OPENRUNG_FIRMWARE=lede sh /tmp/openrung-install.sh
```

手动指定不能绕过架构和包格式检查。

## 3. 手动下载安装命令

以下示例均在路由器 SSH 终端、root 用户下执行。每个示例都会下载该固件的两个包和统一校验清单，先校验再安装。

### 3.1 OpenWrt 25.12.6 x86_64（APK）

```sh
cd /tmp
wget -O openrung-client-openwrt-25.12.6.apk https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/openrung-client-openwrt-25.12.6.apk
wget -O luci-app-openrung-openwrt-25.12.6.apk https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/luci-app-openrung-openwrt-25.12.6.apk
wget -O SHA256SUMS https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/SHA256SUMS
grep -E '  (openrung-client-openwrt-25\.12\.6\.apk|luci-app-openrung-openwrt-25\.12\.6\.apk)$' SHA256SUMS | sha256sum -c -
apk add --allow-untrusted ./openrung-client-openwrt-25.12.6.apk ./luci-app-openrung-openwrt-25.12.6.apk
```

### 3.2 OpenWrt 24.10.8 x86_64（IPK）

```sh
cd /tmp
wget -O openrung-client-openwrt-24.10.8.ipk https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/openrung-client-openwrt-24.10.8.ipk
wget -O luci-app-openrung-openwrt-24.10.8.ipk https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/luci-app-openrung-openwrt-24.10.8.ipk
wget -O SHA256SUMS https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/SHA256SUMS
grep -E '  (openrung-client-openwrt-24\.10\.8\.ipk|luci-app-openrung-openwrt-24\.10\.8\.ipk)$' SHA256SUMS | sha256sum -c -
opkg update
opkg install ./openrung-client-openwrt-24.10.8.ipk
opkg install ./luci-app-openrung-openwrt-24.10.8.ipk
```

### 3.3 ImmortalWrt 25.12.2 x86_64（APK）

```sh
cd /tmp
wget -O openrung-client-immortalwrt-25.12.2.apk https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/openrung-client-immortalwrt-25.12.2.apk
wget -O luci-app-openrung-immortalwrt-25.12.2.apk https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/luci-app-openrung-immortalwrt-25.12.2.apk
wget -O SHA256SUMS https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/SHA256SUMS
grep -E '  (openrung-client-immortalwrt-25\.12\.2\.apk|luci-app-openrung-immortalwrt-25\.12\.2\.apk)$' SHA256SUMS | sha256sum -c -
apk add --allow-untrusted ./openrung-client-immortalwrt-25.12.2.apk ./luci-app-openrung-immortalwrt-25.12.2.apk
```

### 3.4 LEDE x86_64（IPK）

```sh
cd /tmp
wget -O openrung-client-lede.ipk https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/openrung-client-lede.ipk
wget -O luci-app-openrung-lede.ipk https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/luci-app-openrung-lede.ipk
wget -O SHA256SUMS https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/SHA256SUMS
grep -E '  (openrung-client-lede\.ipk|luci-app-openrung-lede\.ipk)$' SHA256SUMS | sha256sum -c -
opkg update
opkg install ./openrung-client-lede.ipk
opkg install ./luci-app-openrung-lede.ipk
```

### 3.5 iStoreOS x86_64（APK）

```sh
cd /tmp
wget -O openrung-client-istoreos.apk https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/openrung-client-istoreos.apk
wget -O luci-app-openrung-istoreos.apk https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/luci-app-openrung-istoreos.apk
wget -O SHA256SUMS https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/SHA256SUMS
grep -E '  (openrung-client-istoreos\.apk|luci-app-openrung-istoreos\.apk)$' SHA256SUMS | sha256sum -c -
apk add --allow-untrusted ./openrung-client-istoreos.apk ./luci-app-openrung-istoreos.apk
```

### 3.6 KWRT x86_64（APK）

```sh
cd /tmp
wget -O openrung-client-kwrt.apk https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/openrung-client-kwrt.apk
wget -O luci-app-openrung-kwrt.apk https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/luci-app-openrung-kwrt.apk
wget -O SHA256SUMS https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/SHA256SUMS
grep -E '  (openrung-client-kwrt\.apk|luci-app-openrung-kwrt\.apk)$' SHA256SUMS | sha256sum -c -
apk add --allow-untrusted ./openrung-client-kwrt.apk ./luci-app-openrung-kwrt.apk
```

### 3.7 X-WRT x86_64（APK）

```sh
cd /tmp
wget -O openrung-client-x-wrt.apk https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/openrung-client-x-wrt.apk
wget -O luci-app-openrung-x-wrt.apk https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/luci-app-openrung-x-wrt.apk
wget -O SHA256SUMS https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/SHA256SUMS
grep -E '  (openrung-client-x-wrt\.apk|luci-app-openrung-x-wrt\.apk)$' SHA256SUMS | sha256sum -c -
apk add --allow-untrusted ./openrung-client-x-wrt.apk ./luci-app-openrung-x-wrt.apk
```

## 4. 安装后初始化（所有固件通用）

```sh
uci set openrung.main.enabled='1'
uci set openrung.main.mode='proxy'
uci set openrung.main.proxy_port='44025'
uci set openrung.main.passwall_guard='1'
uci commit openrung

/etc/init.d/openrung enable
/etc/init.d/openrung restart
sleep 5
```

## 5. 检查安装和运行状态

```sh
/etc/init.d/openrung status
ubus call service list '{"name":"openrung"}'
ss -lntp 2>/dev/null | grep ':44025' || netstat -lntp 2>/dev/null | grep ':44025'
logread -e openrung | tail -80
```

判断：
- init 状态正常：服务脚本可以执行。
- ubus 显示实例运行：procd 已启动进程。
- 44025 端口监听：本地代理入口已建立。
- 实际通过代理访问网络成功：才进一步证明转发链路可用。

服务运行或端口监听不等于远端节点连接成功，必须结合实际流量测试。默认监听 `127.0.0.1:44025`，不向 LAN 暴露无认证代理。

## 6. LuCI 网页使用

登录路由器管理页面，在菜单中打开 **OpenRung**。可查看服务状态、修改本地监听端口和节点筛选条件。默认端口 44025；修改端口后保存并应用，再重启服务。

节点筛选支持国家代码、Relay ID、Relay Label；全部留空时由官方引擎自动选择。修改节点筛选后保存，按当前项目流程重启 OpenWrt，让新配置在启动时生效。首次连接请预留建立时间。

## 7. 常见故障

**下载失败：** 检查 DNS、HTTPS 和 GitHub 连通性。

**SHA256 校验失败：** 立即停止安装；重新从同一个正式版下载两个包和 SHA256SUMS，不能混用其他 Release 的校验清单。

**包格式不匹配：** APK 使用 apk，IPK 使用 opkg。不要使用强制架构参数。

**依赖缺失：** IPK 执行 `opkg update`，检查固件软件源；不要使用 `--force-depends` 或 `--force-architecture`。

**服务未监听：**

```sh
logread -e openrung | tail -100
ubus call service list '{"name":"openrung"}'
ss -lntp
```

**开机未启动：**

```sh
/etc/init.d/openrung enable
/etc/init.d/openrung restart
/etc/init.d/openrung status
```

## 8. 停止、禁用开机启动和卸载

停止：

```sh
/etc/init.d/openrung stop
```

禁用开机启动：

```sh
/etc/init.d/openrung disable
```

卸载前备份配置并停止服务：

```sh
cp /etc/config/openrung /root/openrung.config.backup 2>/dev/null || true
/etc/init.d/openrung stop
/etc/init.d/openrung disable
```

APK：

```sh
apk del luci-app-openrung openrung-client
```

IPK：

```sh
opkg remove luci-app-openrung
opkg remove openrung-client
```

需要保留配置时，不要删除 `/root/openrung.config.backup`。

## 9. 兼容性边界

本版是七种已列出的 x86_64 构建组合，不是所有固件版本、所有 CPU 架构无条件兼容。固件的 libc、ABI、依赖和包管理器可能不同。安装器只在识别到已列出的组合且包格式匹配时继续；未知组合安全停止。

---

## 10. ARM64 / ARMv7 统一正式版支持

本仓库的七固件统一正式版在保留原有 x86_64 七种固件安装包及原有校验清单 `SHA256SUMS` 的基础上，新增以下 ARM IPK：

| 设备架构 | OpenWrt 软件包架构 | 核心包 | LuCI 包 | 包格式 |
|---|---|---|---|---|
| ARM64 | `aarch64_generic` | `openrung-client-arm64.ipk` | `luci-app-openrung-arm64.ipk` | IPK |
| ARMv7 / Cortex-A7 | `arm_cortex-a7` | `openrung-client-arm32.ipk` | `luci-app-openrung-arm32.ipk` | IPK |

ARM 包通过独立的 `ARM-SHA256SUMS` 校验，不能与 x86_64 的 `SHA256SUMS` 混用。ARM 目前只构建 IPK；没有发布 ARM APK。

### ARM 自动安装

统一安装器会读取 `uname -m` 和 `opkg print-architecture`，并同时校验 CPU 与软件包架构。匹配后才会下载对应包：

```sh
wget -O /tmp/openrung-install.sh https://raw.githubusercontent.com/mengxianbo/openwrt-openrung/main/install.sh
chmod 755 /tmp/openrung-install.sh
sh /tmp/openrung-install.sh
```

也可直接运行上方正式版中的 `install.sh`。ARM 设备必须使用 opkg；架构不匹配时安装器会停止，不会强制安装。

### 手动安装 ARM64

```sh
mkdir -p /tmp/openrung-arm && cd /tmp/openrung-arm
BASE="https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0"
wget -O ARM-SHA256SUMS "$BASE/ARM-SHA256SUMS"
wget -O openrung-client-arm64.ipk "$BASE/openrung-client-arm64.ipk"
wget -O luci-app-openrung-arm64.ipk "$BASE/luci-app-openrung-arm64.ipk"
grep -E '  (openrung-client-arm64\.ipk|luci-app-openrung-arm64\.ipk)$' ARM-SHA256SUMS | sha256sum -c -
opkg install ./openrung-client-arm64.ipk
opkg install ./luci-app-openrung-arm64.ipk
```

### 手动安装 ARMv7

```sh
mkdir -p /tmp/openrung-arm && cd /tmp/openrung-arm
BASE="https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0"
wget -O ARM-SHA256SUMS "$BASE/ARM-SHA256SUMS"
wget -O openrung-client-arm32.ipk "$BASE/openrung-client-arm32.ipk"
wget -O luci-app-openrung-arm32.ipk "$BASE/luci-app-openrung-arm32.ipk"
grep -E '  (openrung-client-arm32\.ipk|luci-app-openrung-arm32\.ipk)$' ARM-SHA256SUMS | sha256sum -c -
opkg install ./openrung-client-arm32.ipk
opkg install ./luci-app-openrung-arm32.ipk
```

安装后按本说明第 4、5 节执行初始化和状态检查。卸载命令仍为：

```sh
/etc/init.d/openrung stop
/etc/init.d/openrung disable
opkg remove luci-app-openrung
opkg remove openrung-client
```

**兼容性边界：** ARM32 构建仅针对 Go `GOARM=7` 与 OpenWrt `arm_cortex-a7`，不是 ARMv5、ARMv6 或所有 32 位 ARM。ARM64 当前验证目标为 `aarch64_generic`，不能据此承诺适配所有 ARM64 子架构。安装器只对明确匹配的目标放行。
