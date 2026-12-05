local sys = require "luci.sys"

local m = Map("openrung", translate("OpenRung"),
    translate("固定本地 SOCKS5 代理：127.0.0.1:44025。不会修改 PassWall、防火墙、NAT 或默认路由。"))
local s = m:section(NamedSection, "main", "openrung", translate("服务设置"))
s.addremove = false

local enabled = s:option(Flag, "enabled", translate("启用服务"))
enabled.rmempty = false
enabled.default = "1"

local deployment = s:option(ListValue, "deployment_mode", translate("网络部署模式"))
deployment:value("auto", translate("自动识别"))
deployment:value("main_router", translate("主路由"))
deployment:value("bypass_router", translate("旁路由"))
deployment.default = "auto"
deployment.rmempty = false
deployment.description = translate("仅识别网络环境，不修改防火墙、NAT、策略路由或 PassWall 规则。")

local dns = s:option(DynamicList, "dns_server", translate("手动 DNS 服务器"))
dns.datatype = "ipaddr"
dns.rmempty = false
dns.default = { "223.5.5.5", "223.6.6.6", "119.29.29.29", "119.28.28.28" }
dns:value("223.5.5.5", "阿里 DNS 主")
dns:value("223.6.6.6", "阿里 DNS 备")
dns:value("119.29.29.29", "DNSPod 主")
dns:value("119.28.28.28", "DNSPod 备")
dns.description = translate("仅供 OpenRung 使用，按列表顺序进行 DNS 故障切换；支持 IPv4/IPv6。不会修改系统 DNS 或 PassWall。")

local status = s:option(DummyValue, "_status", translate("实际监听状态"))
status.rawhtml = false
function status.cfgvalue()
    local listening = sys.call("awk 'NR > 1 && toupper($2) == \"0100007F:ABF9\" && $4 == \"0A\" { found=1 } END { exit(found ? 0 : 1) }' /proc/net/tcp >/dev/null 2>&1") == 0
    if listening then
        return translate("运行中：127.0.0.1:44025（内核 TCP LISTEN）")
    end

    local process = sys.call("pidof openrung-client.bin >/dev/null 2>&1") == 0
    local recent = sys.exec("logread -e openrung 2>/dev/null | tail -n 4")
    if process then
        if recent and recent ~= "" then
            return translate("进程已启动，但尚未建立 TCP 监听。最近日志：") .. recent
        end
        return translate("进程已启动，但尚未建立 TCP 监听；请执行 logread -e openrung")
    end
    if recent and recent ~= "" then
        return translate("服务进程未运行。最近日志：") .. recent
    end
    return translate("未监听：127.0.0.1:44025；服务进程未运行。请执行 /etc/init.d/openrung restart，然后查看 logread -e openrung")
end

local endpoint = s:option(DummyValue, "_endpoint", translate("PassWall 手动添加"))
endpoint.rawhtml = false
function endpoint.cfgvalue()
    return "SOCKS5 | 127.0.0.1 | 44025"
end

local protection = s:option(DummyValue, "_protection", translate("网络保护"))
protection.rawhtml = false
function protection.cfgvalue()
    return translate("上游 TCP、DNS、UDP/QUIC 使用 SO_MARK=0xff 直连保护；不暂停 PassWall，不读取或修改 PassWall 规则、防火墙、NAT 和默认路由。")
end

local log = s:option(DummyValue, "_log", translate("日志命令"))
log.rawhtml = false
function log.cfgvalue()
    return "logread -e openrung"
end

return m
