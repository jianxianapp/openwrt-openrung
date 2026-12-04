local sys = require "luci.sys"

local m = Map("openrung", translate("OpenRung"), translate("管理 OpenRung 本地 SOCKS5 代理。固定监听 127.0.0.1:44025。"))
local s = m:section(NamedSection, "main", "openrung", translate("连接设置"))
s.addremove = false

local e = s:option(Flag, "enabled", translate("启用服务"))
e.rmempty = false
e.default = "1"

local mode = s:option(ListValue, "mode", translate("客户端运行模式"))
mode:value("proxy", "本地 HTTP / SOCKS5 代理")
mode.default = "proxy"
mode.description = translate("当前提供本地代理模式，监听地址固定为 127.0.0.1:44025。")

local deployment = s:option(ListValue, "deployment_mode", translate("网络部署模式"))
deployment:value("auto", translate("自动识别（只检测网络，不改防火墙/路由）"))
deployment:value("main_router", translate("主路由模式"))
deployment:value("bypass_router", translate("旁路由模式"))
deployment.default = "auto"
deployment.rmempty = false
deployment.description = translate("记录部署模式并检测 LAN/WAN/默认路由。44025 只供本机 PassWall 连接；OpenRung 自身上游连接使用 Linux SO_MARK=0xff 防止代理回环，不暂停 PassWall，也不改写其分流规则。")

local country = s:option(Value, "relay_country", translate("节点国家代码"))
country.placeholder = "DE"
country.description = translate("两位国家代码，例如 DE、US、SG。留空表示自动选择。")

local rid = s:option(Value, "relay_id", translate("指定 Relay ID"))
rid.placeholder = "relay_xxxxx"
rid.description = translate("填写后优先按精确 Relay ID 连接；留空则不限制 ID。")

local label = s:option(Value, "relay_label", translate("节点标签"))
label.placeholder = "Germany"
label.description = translate("可选筛选条件；建议 Relay ID、国家代码、标签三者只设置一个。")

local status = s:option(DummyValue, "_status", translate("实际监听状态"))
status.rawhtml = false
function status.cfgvalue(self, section)
    local command = "ss -H -lnt 2>/dev/null | awk '$4 ~ /:44025$/ {print $4}'"
    local listening_address = sys.exec(command)
    if not listening_address or listening_address == "" then
        command = "netstat -lnt 2>/dev/null | awk '$4 ~ /:44025$/ {print $4}'"
        listening_address = sys.exec(command)
    end
    if listening_address and listening_address ~= "" then
        return translate("正在监听：") .. (listening_address:gsub("%s+$", "")) .. "（固定端口 44025）"
    end
    return translate("服务未监听；固定地址 127.0.0.1:44025")
end

local endpoint = s:option(DummyValue, "_manual_endpoint", translate("PassWall 手动添加参数"))
endpoint.rawhtml = false
function endpoint.cfgvalue(self, section)
    return "SOCKS5；地址：127.0.0.1；端口：44025；认证：默认无（如自行启用认证则填写对应凭据）"
end

local pw_note = s:option(DummyValue, "_passwall_note", translate("PassWall 配置说明"))
pw_note.rawhtml = false
function pw_note.cfgvalue(self, section)
    return translate("请在 PassWall / PassWall 2 中手动新增 SOCKS5 节点。OpenRung 上游 TCP、DNS、UDP/QUIC 套接字使用 SO_MARK=0xff 绕过本机透明代理，避免回环；不会暂停 PassWall，也不会读取、创建、修改或切换节点或分流规则。")
end

local network_status = s:option(DummyValue, "_network_status", translate("网络检测摘要"))
network_status.rawhtml = false
function network_status.cfgvalue(self, section)
    local value = sys.exec("cat /var/run/openrung-network.status 2>/dev/null")
    value = value and value:gsub("%s+$", "") or ""
    return value ~= "" and value or translate("服务启动后检测 LAN/WAN 与默认路由")
end

local log = s:option(DummyValue, "_log", translate("日志查看命令"))
log.rawhtml = false
function log.cfgvalue(self, section) return "logread -e openrung" end

return m
