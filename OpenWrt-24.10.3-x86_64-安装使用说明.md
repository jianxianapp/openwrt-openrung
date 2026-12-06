# OpenWrt 24.10.3 x86_64 安装与使用说明

本说明只适用于官方 OpenWrt 24.10.3 r28872-daca7c049b、x86_64/amd64、opkg/IPK。

## 1. 安装前确认

```sh
cat /etc/openwrt_release
uname -m
opkg print-architecture
command -v opkg
```

必须满足：`DISTRIB_ID=OpenWrt`、`DISTRIB_RELEASE=24.10.3`、CPU `x86_64`、opkg 声明 `x86_64`。不符合时安装器会拒绝安装。

## 2. 一键安装

```sh
wget -O /tmp/openrung-install.sh https://raw.githubusercontent.com/mengxianbo/openwrt-openrung/main/install.sh
chmod 755 /tmp/openrung-install.sh
sh /tmp/openrung-install.sh
```

安装器从 GitHub `/releases/latest` 获取最新正式版本，下载 `openrung-client_x86_64.ipk`、`luci-app-openrung_all.ipk` 和 `IPK-SHA256SUMS`，先校验再安装。不存在对应资产或摘要校验失败时会停止。

## 3. 四种部署环境

主路由、旁路由、PVE LXC、x86_64 实体机使用同一个客户端 IPK 与 LuCI IPK。部署角色不改变 CPU ABI，不需要分别编译或下载不同包。

## 4. 固定代理端口与网络隔离

- SOCKS5：`127.0.0.1:44025`，不可配置。
- VLESS TCP、UDP 打洞 Socket：`SO_MARK=0x4f52`（十进制 20306）。
- DNS 环境变量由 `/etc/init.d/openrung` 传递。
- VLESS TCP 实际 Socket 标记为 `0xff`。
- UDP 打洞实际 Socket 标记为 `0xff`。
- SO_MARK 失败时拒绝建立未保护连接。
- 只在 PassWall 的两个 OUTPUT 链添加带专属 comment 的 `meta mark 0x4f52 return` 规则，自动恢复；不修改网关、DHCP、NAT 或策略路由，也不停止 PassWall。

## 5. 启动与检查

```sh
/etc/init.d/openrung enable
/etc/init.d/openrung restart
/etc/init.d/openrung status
ubus call service list '{"name":"openrung"}'
ss -lntp | grep ':44025'
logread -e openrung | tail -100
```

监听端口存在不等于远端节点连通。还需通过 `127.0.0.1:44025` 进行实际 SOCKS5 访问测试。

## 6. 升级

再次执行第 2 节的一键安装命令。opkg 会对已安装包进行原位升级，配置文件 `/etc/config/openrung` 应保留。升级后重复第 5 节检查。

## 7. 卸载

```sh
cp -p /etc/config/openrung /root/openrung.config.backup
/etc/init.d/openrung stop
/etc/init.d/openrung disable
opkg remove luci-app-openrung openrung-client
```

默认保留配置备份。确认不再需要后，才手动删除 `/etc/config/openrung` 和备份文件。

## 8. 不支持的目标

ARM、ARM64、ARMv7、APK、OpenWrt 23.05、24.10 其他补丁版本、25.12，以及 ImmortalWrt、iStoreOS、LEDE、KWRT、X-WRT 均不属于当前目标。旧 Release 资产只作为历史记录，不代表仍受支持。

## 9. 验收边界

CI 负责验证 Go 单元测试、TCP/UDP Socket SO_MARK、Fail Closed、IPK 结构与校验、24.10.3 rootfs 安装和升级。CI 通过仍不等于四种真实部署环境均已实机验收；需要逐台验证服务、端口和实际网络访问。
