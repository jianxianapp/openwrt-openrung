# OpenRung 安装指南

当前仅支持官方 OpenWrt 24.10.3 r28872-daca7c049b、x86_64/amd64、opkg/IPK。

## 一键安装

以 root 登录设备，直接执行：

```sh
wget -O /tmp/openrung-install.sh https://raw.githubusercontent.com/mengxianbo/openwrt-openrung/main/install.sh && sh /tmp/openrung-install.sh
```

安装器自动检查固件 ID、版本、CPU 架构和 opkg ABI，从 GitHub 最新正式 Release 下载两个 IPK 与 SHA256 清单，校验通过后安装并启动服务。

完整安装、检查、升级、卸载步骤见：[OpenWrt 24.10.3 x86_64 安装使用说明](./OpenWrt-24.10.3-x86_64-安装使用说明.md)。

主路由、旁路由、PVE LXC、x86_64 实体机共用同一组 IPK。SOCKS5 固定为 `127.0.0.1:44025`。

ARM、APK 和其他固件版本不受支持。
