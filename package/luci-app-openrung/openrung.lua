local sys = require "luci.sys"
local json = require "luci.jsonc"

local function load_directory()
    local raw = sys.exec("/usr/bin/openrung-client list 2>/dev/null")
    if not raw or raw == "" then
        return nil, translate("无法读取节点目录；请检查服务、DNS 和 logread -e openrung")
    end
    local ok, data = pcall(json.parse, raw)
    if not ok or type(data) ~= "table" or type(data.relays) ~= "table" then
        return nil, translate("节点目录响应无效，请检查客户端版本")
    end
    return data
end

local data, directory_error = load_directory()
local relays = data and data.relays or {}

local m = Map("openrung", translate("OpenRung"),
    translate("真实签名节点目录、延迟排序与本地代理管理。固定监听 127.0.0.1:44025。"))
local s = m:section(NamedSection, "main", "openrung", translate("连接与节点"))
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
deployment.description = translate("仅检测网络环境，不修改防火墙、NAT、策略路由或 PassWall 规则。")

local country = s:option(ListValue, "relay_country", translate("节点国家 / 地区"))
country:value("", translate("全部国家（自动选择）"))
local countries = {}
for _, r in ipairs(relays) do
    local code = (r.country_code or ""):upper()
    if code:match("^[A-Z][A-Z]$") then
        countries[code] = r.country or code
    end
end
local codes = {}
for code in pairs(countries) do codes[#codes + 1] = code end
table.sort(codes)
for _, code in ipairs(codes) do
    country:value(code, code .. " - " .. countries[code])
end
country.description = translate("按签名目录中的国家代码筛选可用节点。")

local node = s:option(ListValue, "relay_id", translate("指定节点"))
node:value("", translate("自动选择（按 TCP 延迟排序）"))
node.rmempty = true
local filter_country = (m.uci:get("openrung", "main", "relay_country") or ""):upper()
local count = 0
for _, r in ipairs(relays) do
    local code = (r.country_code or ""):upper()
    if filter_country == "" or code == filter_country then
        local location = r.city or r.country or code or translate("位置未知")
        local label = r.label or location
        local latency = r.probe_ms and (tostring(r.probe_ms) .. " ms") or translate("未测得延迟")
        local endpoint = tostring(r.host or "?") .. ":" .. tostring(r.port or "?")
        node:value(r.id, string.format("%s | %s | %s | %s", label, location, endpoint, latency))
        count = count + 1
    end
end
local saved_id = m.uci:get("openrung", "main", "relay_id") or ""
if saved_id ~= "" then
    local found = false
    for _, r in ipairs(relays) do
        if r.id == saved_id then found = true break end
    end
    if not found then node:value(saved_id, translate("当前目录中未返回的已保存节点：") .. saved_id) end
end
node.description = translate("目录筛选结果：") .. tostring(count) .. translate(" 个节点；列表按 TCP 探测延迟排序。")

local directory_status = s:option(DummyValue, "_directory_status", translate("真实节点目录"))
directory_status.rawhtml = false
function directory_status.cfgvalue()
    if not data then return directory_error end
    return string.format(translate("已加载 %d 个签名节点；目录更新时间：%s"),
        tonumber(data.count) or #relays, data.fetched_at or translate("未知"))
end

local status = s:option(DummyValue, "_status", translate("实际监听状态"))
status.rawhtml = false
function status.cfgvalue()
    local listening = sys.call("awk 'NR > 1 && toupper($2) == \"0100007F:ABF9\" && $4 == \"0A\" { found=1 } END { exit(found ? 0 : 1) }' /proc/net/tcp >/dev/null 2>&1") == 0
    if listening then
        return translate("运行中：127.0.0.1:44025（内核 TCP LISTEN）")
    end
    return translate("未监听：127.0.0.1:44025；请检查 logread -e openrung")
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
