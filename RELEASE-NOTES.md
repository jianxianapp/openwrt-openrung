# OpenRung x86_64 七固件统一正式版 v1.0.0

**唯一推荐下载入口：** 本 Release 页面。旧 Release 和附件全部保留作历史版本及源码追溯，不再作为普通用户推荐入口。

## 一、七种固件与安装包

| 固件 | 核心客户端 | LuCI 管理界面 | 格式 |
|---|---|---|---|
| OpenWrt 25.12.6 x86_64 | `openrung-client-openwrt-25.12.6.apk` | `luci-app-openrung-openwrt-25.12.6.apk` | APK |
| OpenWrt 24.10.8 x86_64 | `openrung-client-openwrt-24.10.8.ipk` | `luci-app-openrung-openwrt-24.10.8.ipk` | IPK |
| ImmortalWrt 25.12.2 x86_64 | `openrung-client-immortalwrt-25.12.2.apk` | `luci-app-openrung-immortalwrt-25.12.2.apk` | APK |
| LEDE x86_64 | `openrung-client-lede.ipk` | `luci-app-openrung-lede.ipk` | IPK |
| iStoreOS x86_64 | `openrung-client-istoreos.apk` | `luci-app-openrung-istoreos.apk` | APK |
| KWRT x86_64 | `openrung-client-kwrt.apk` | `luci-app-openrung-kwrt.apk` | APK |
| X-WRT x86_64 | `openrung-client-x-wrt.apk` | `luci-app-openrung-x-wrt.apk` | APK |

## 二、一键安装（推荐）

SSH 登录路由器，以 root 身份执行：

```sh
uname -m
cat /etc/openwrt_release
wget -O /tmp/openrung-install.sh https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.0.0/install.sh
chmod 755 /tmp/openrung-install.sh
sh /tmp/openrung-install.sh
```

安装器会检查 x86_64、识别固件、选择正确 APK/IPK、下载 SHA256SUMS、校验两个安装包、调用系统包管理器安装、启用服务并检查 44025 端口。未知固件或包格式不匹配会停止，不会回退到旧 Release 或强制安装。

## 三、安装后初始化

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

## 四、状态检查

```sh
/etc/init.d/openrung status
ubus call service list '{"name":"openrung"}'
ss -lntp 2>/dev/null | grep ':44025' || netstat -lntp 2>/dev/null | grep ':44025'
logread -e openrung | tail -80
```

默认代理地址为 `127.0.0.1:44025`。本地端口监听不等于远端节点连接成功，请实际测试代理流量。

## 五、LuCI 使用

登录路由器网页管理界面，打开 **OpenRung** 菜单。默认监听端口 44025，可修改后保存并应用。节点筛选支持国家代码、Relay ID、Relay Label；全部留空时由官方引擎自动选择。修改筛选条件后，按当前项目流程重启 OpenWrt。

## 六、停止和卸载

```sh
/etc/init.d/openrung stop
/etc/init.d/openrung disable
cp /etc/config/openrung /root/openrung.config.backup 2>/dev/null || true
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

## 七、故障排查

- SHA256 失败：停止安装，重新下载同一 Release 的包和校验清单。
- 依赖缺失：IPK 执行 `opkg update`，检查软件源；不要强制架构或依赖安装。
- 服务未监听：查看 `logread -e openrung | tail -100`、ubus 状态及 `ss -lntp`。
- 端口监听不代表远端节点已连接，请结合实际网络访问结果判断。

完整逐固件下载命令、SHA256 校验、安装、升级、卸载和排障步骤见附件 **INSTALL-GUIDE.md**（正文为完整中文说明）。

## 八、兼容性边界

本正式版仅覆盖上表列出的七种 x86_64 构建组合，不包含 ARM、MIPS、RISC-V，也不承诺同一固件家族的所有版本无条件兼容。旧 Release 和附件继续保留，只有本版作为唯一推荐下载入口。
