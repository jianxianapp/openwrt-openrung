#!/bin/sh
# OpenRung 七固件统一正式版安装器
# 仅安装本 Release 已构建的 x86_64、ARM64 和 ARMv7 目标；不跨 ABI 猜测安装。
set -eu

REPO="mengxianbo/openwrt-openrung"
TAG="openrung-x86_64-universal-v1.0.0"
BASE="https://github.com/${REPO}/releases/download/${TAG}"
WORK="/tmp/openrung-install"
PORT="44025"

say() { printf '%s\n' "[OpenRung] $*"; }
die() { printf '%s\n' "[OpenRung] 错误：$*" >&2; exit 1; }
read_value() {
  sed -n "s/^$1=//p" /etc/openwrt_release 2>/dev/null | head -n 1 | tr -d "'\""
}
lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

[ "$(id -u)" = "0" ] || die "请使用 root 用户执行。"
[ -r /etc/openwrt_release ] || die "找不到 /etc/openwrt_release；本安装器仅适用于 OpenWrt 系列固件。"
ID="$(read_value DISTRIB_ID)"
DESC="$(read_value DISTRIB_DESCRIPTION)"
RELEASE="$(read_value DISTRIB_RELEASE)"
CPU_ARCH="$(uname -m)"
if command -v apk >/dev/null 2>&1; then
  PM="apk"
elif command -v opkg >/dev/null 2>&1; then
  PM="opkg"
else
  die "未检测到 apk 或 opkg 包管理器。"
fi

# ARM 包目前仅发布 IPK：必须同时匹配 CPU 类型和 opkg 软件包架构。
case "$CPU_ARCH" in
  aarch64|arm64)
    [ "$PM" = "opkg" ] || die "检测到 ARM64，但当前包管理器为 $PM；本次 ARM64 正式包为 IPK。"
    OPKG_ARCHES="$(opkg print-architecture 2>/dev/null || true)"
    printf '%s\n' "$OPKG_ARCHES" | grep -Eq '(^|[[:space:]])aarch64_generic([[:space:]]|$)' ||
      die "CPU 为 ARM64，但 opkg 未声明 aarch64_generic；拒绝安装不匹配的软件包。"
    FW="arm64"
    CLIENT="openrung-client-arm64.ipk"
    LUCI="luci-app-openrung-arm64.ipk"
    CHECKSUMS="ARM-SHA256SUMS"
    EXPECT_PM="opkg"
    ARCH="aarch64_generic"
    ;;
  armv7l|armv7|arm)
    [ "$PM" = "opkg" ] || die "检测到 ARMv7，但当前包管理器为 $PM；本次 ARMv7 正式包为 IPK。"
    OPKG_ARCHES="$(opkg print-architecture 2>/dev/null || true)"
    printf '%s\n' "$OPKG_ARCHES" | grep -Eq '(^|[[:space:]])arm_cortex-a7([[:space:]]|$)' ||
      die "CPU 为 ARM32，但 opkg 未声明 arm_cortex-a7；本包仅适用于 ARMv7 Cortex-A7 ABI。"
    FW="armv7"
    CLIENT="openrung-client-arm32.ipk"
    LUCI="luci-app-openrung-arm32.ipk"
    CHECKSUMS="ARM-SHA256SUMS"
    EXPECT_PM="opkg"
    ARCH="arm_cortex-a7"
    ;;
  x86_64|amd64)
    [ -r /etc/openwrt_release ] || die "找不到 /etc/openwrt_release；本安装器仅适用于 OpenWrt 系列固件。"
    ;;
  *)
    die "暂不支持 CPU 架构：$CPU_ARCH。当前正式版仅包含 x86_64、ARM64(aarch64_generic) 和 ARMv7(arm_cortex-a7)。"
    ;;
esac

for cmd in wget sha256sum uci sed awk grep; do
  command -v "$cmd" >/dev/null 2>&1 || die "缺少命令：$cmd"
done

if [ "$CPU_ARCH" = "x86_64" ] || [ "$CPU_ARCH" = "amd64" ]; then
  ARCH="$(read_value DISTRIB_ARCH)"
  OS_TEXT="$(lower "$ID $DESC $RELEASE")"

  FW="${OPENRUNG_FIRMWARE:-}"
  if [ -z "$FW" ]; then
    case "$OS_TEXT" in
      *istoreos*) FW="istoreos" ;;
      *immortalwrt*) FW="immortalwrt-25.12.2" ;;
      *x-wrt*|*xwrt*) FW="x-wrt" ;;
      *kwrt*) FW="kwrt" ;;
      *lede*) FW="lede" ;;
      *openwrt*)
        case "$RELEASE" in
          25.12.6*) FW="openwrt-25.12.6" ;;
          24.10.8*) FW="openwrt-24.10.8" ;;
          *) die "OpenWrt 版本 $RELEASE 不在本正式版已验证列表中。" ;;
        esac
        ;;
      *) die "无法自动识别 x86_64 固件；请核对系统信息。" ;;
    esac
  fi

  case "$FW" in
    openwrt-25.12.6)
      CLIENT="openrung-client-openwrt-25.12.6.apk"; LUCI="luci-app-openrung-openwrt-25.12.6.apk"; EXPECT_PM="apk" ;;
    openwrt-24.10.8)
      CLIENT="openrung-client-openwrt-24.10.8.ipk"; LUCI="luci-app-openrung-openwrt-24.10.8.ipk"; EXPECT_PM="opkg" ;;
    immortalwrt-25.12.2)
      CLIENT="openrung-client-immortalwrt-25.12.2.apk"; LUCI="luci-app-openrung-immortalwrt-25.12.2.apk"; EXPECT_PM="apk" ;;
    lede)
      CLIENT="openrung-client-lede.ipk"; LUCI="luci-app-openrung-lede.ipk"; EXPECT_PM="opkg" ;;
    istoreos)
      CLIENT="openrung-client-istoreos.apk"; LUCI="luci-app-openrung-istoreos.apk"; EXPECT_PM="apk" ;;
    kwrt)
      CLIENT="openrung-client-kwrt.apk"; LUCI="luci-app-openrung-kwrt.apk"; EXPECT_PM="apk" ;;
    x-wrt)
      CLIENT="openrung-client-x-wrt.apk"; LUCI="luci-app-openrung-x-wrt.apk"; EXPECT_PM="apk" ;;
    *) die "不支持的 x86_64 固件标识：$FW。" ;;
  esac
  [ "$ARCH" = "x86_64" ] || die "DISTRIB_ARCH=$ARCH，不是 x86_64；为避免 ABI 不匹配已停止。"
  CHECKSUMS="SHA256SUMS"
fi

[ "$PM" = "$EXPECT_PM" ] || die "当前包管理器 $PM 与所选包要求的 $EXPECT_PM 不一致。"

say "正式版标签：$TAG"
say "识别固件：$FW"
say "系统版本：$RELEASE"
say "系统架构：$ARCH"
say "包管理器：$PM"
say "核心包：$CLIENT"
say "LuCI 包：$LUCI"

mkdir -p "$WORK"
cd "$WORK"
rm -f "$CLIENT" "$LUCI" SHA256SUMS ARM-SHA256SUMS selected.sha256

fetch() {
  file="$1"
  say "下载：$file"
  wget -q -O "$file" "$BASE/$file" || die "下载失败：$file。请检查网络或正式版附件。"
  [ -s "$file" ] || die "下载文件为空：$file"
}

fetch "$CHECKSUMS"
fetch "$CLIENT"
fetch "$LUCI"

# 从统一清单中只抽取当前两份安装包，避免因未下载其他固件包而误报校验失败。
awk -v a="$CLIENT" -v b="$LUCI" '
  $2 == a || $2 == "*" a || $2 == b || $2 == "*" b { print; found[$2]=1 }
  END { if (!found[a] && !found["*" a]) exit 2; if (!found[b] && !found["*" b]) exit 2 }
' "$CHECKSUMS" > selected.sha256 || die "SHA256SUMS 中缺少当前固件对应的校验记录。"

say "校验安装包 SHA256"
sha256sum -c selected.sha256 || die "SHA256 校验失败，已停止安装。"

say "开始安装"
if [ "$PM" = "apk" ]; then
  apk add --allow-untrusted "./$CLIENT" "./$LUCI" || die "APK 安装失败。请检查软件源、依赖和磁盘空间。"
else
  opkg install "./$CLIENT" || die "核心 IPK 安装失败。请先执行 opkg update，并检查依赖源。"
  opkg install "./$LUCI" || die "LuCI IPK 安装失败。请检查 luci-base 和核心包依赖。"
fi

[ -x /etc/init.d/openrung ] || die "安装后未找到 /etc/init.d/openrung；请勿认为安装成功。"

uci set openrung.main.enabled='1'
uci set openrung.main.mode='proxy'
uci set openrung.main.proxy_port="$PORT"
uci set openrung.main.passwall_guard='1'
uci commit openrung

/etc/init.d/openrung enable
/etc/init.d/openrung restart
sleep 5

say "检查服务状态"
/etc/init.d/openrung status || true
ubus call service list '{"name":"openrung"}' 2>/dev/null || true

if command -v ss >/dev/null 2>&1; then
  LISTEN="$(ss -lntp 2>/dev/null | grep ":$PORT" || true)"
elif command -v netstat >/dev/null 2>&1; then
  LISTEN="$(netstat -lntp 2>/dev/null | grep ":$PORT" || true)"
else
  LISTEN=""
fi

if [ -n "$LISTEN" ]; then
  say "安装完成：已检测到本地代理端口 $PORT 正在监听。"
  printf '%s\n' "$LISTEN"
else
  say "软件包已安装，但未检测到端口 $PORT 监听。不能判定为运行成功。"
  say "请执行：logread -e openrung | tail -80"
  exit 2
fi

say "请登录 LuCI，在 OpenRung 菜单查看配置。默认代理地址为 127.0.0.1:$PORT。"
say "注意：本地端口监听不等于远端节点连接成功，请再进行实际网络访问测试。"
