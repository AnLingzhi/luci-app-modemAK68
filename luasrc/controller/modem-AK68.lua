module("luci.controller.modem-AK68", package.seeall)
function index()
	entry({"admin", "modem-AK68"}, firstchild(), _("ATSD蜂窝"), 25).dependent = false
	local file = io.open("/tmp/modconf-AK68.conf", "r")
	local template_name = "zmode-AK68/net_status-AK68"
	local modem_cbi = "modem5700-AK68"  -- 默认设置为 modem5700-AK68
	if file then
		local content = file:read("*all")
		file:close()
		if content and string.find(content, "RM520") then
			template_name = "zmode-AK68/net_status_RM520-AK68"
			modem_cbi = "modem-AK68"
		elseif content and string.find(content, "MT5700") then
			template_name = "zmode-AK68/net_status_MT5700-AK68"
			modem_cbi = "modem5700-AK68" 
		end
	end
    entry({"admin", "modem-AK68", "nets"}, template(template_name), _("信号状态"), 97)
    entry({"admin", "modem-AK68", "at"}, template("zmode-AK68/at"), _("调试工具"), 98)
    entry({"admin", "modem-AK68", "modem"}, cbi(modem_cbi), _("模块设置"), 98) 
    entry({"admin", "modem-AK68", "get_csq"}, call("action_get_csq"))
    entry({"admin", "modem-AK68", "nets-788"}, template("zmode-AK68/net_status_MT5700-788"), _("信号状态-788"), 97)
    entry({"admin", "modem-AK68", "at-788"}, template("zmode-AK68/at-788"), _("调试工具-788"), 98)
    entry({"admin", "modem-AK68", "modem-788"}, template("zmode-AK68/modem-788"), _("模块设置-788"), 98)
    entry({"admin", "modem-AK68", "get_csq_788"}, call("action_get_csq_788"))
    entry({"admin", "modem-AK68", "exec_788"}, call("action_exec_788"))
end

function action_get_csq()
    -- 读取配置文件
    local conf_file_path = "/tmp/modconf-AK68.conf"
    local conf_file = io.open(conf_file_path, "r")
    local modem_type = nil

    if conf_file then
        modem_type = conf_file:read("*line") -- 假设需要的信息在第一行
        conf_file:close()
    else
        error("Unable to open configuration file: " .. conf_file_path)
    end

    -- 根据配置文件内容决定执行哪个脚本
    if modem_type:find("RM520") then
        io.popen("/usr/share/modem-AK68/zinfo-AK68.sh")
    elseif modem_type:find("MT5700") then
        io.popen("/usr/share/modem-AK68/zinfo5700-AK68.sh")
    else
        error("Unsupported modem type")
    end

    local file, file2
    local stat = "/tmp/cpe_cell-AK68.file"
    local stat2 = "/tmp/stsss.file"

    file = io.open(stat, "r")
    file2 = io.open(stat2, "r")

    if not file or not file2 then
        error("Error opening status files.")
    end

    local rv = {}
    rv["stsss"] = file2:read("*line")
    rv["modem"] = file:read("*line")
    rv["conntype"] = file:read("*line")
    rv["firmware"] = file:read("*line")
    rv["temper"] = file:read("*line")
    rv["date"] = file:read("*line")
	--------------------------------
	rv["simsel"] = file:read("*line")
	rv["cops"] = file:read("*line")
	rv["imei"] = file:read("*line")
	rv["imsi"] = file:read("*line")
	rv["iccid"] = file:read("*line")
	rv["phone"] = file:read("*line")
	--------------------------------
	rv["mode"] = file:read("*line")
	rv["per"] = file:read("*line")
	rv["rssi"] = file:read("*line")
	rv["rsrq"] = file:read("*line")
	rv["rscp"] = file:read("*line")
	rv["sinr"] = file:read("*line")
	-------------------------------
	rv["mcc"] = file:read("*line")
	rv["lac"] = file:read("*line")
	rv["cid"] = file:read("*line")
	rv["band"] = file:read("*line")
	rv["rfcn"] = file:read("*line")
	rv["pci"] = file:read("*line")
	rv["apn"] = file:read("*line")
	rv["down"] = file:read("*line")
	rv["up"] = file:read("*line")
	--------------------------------
	file:close()
    file2:close()
	luci.http.prepare_content("application/json")
	luci.http.write_json(rv)
end

function action_exec_788()
    local cmd = luci.http.formvalue("cmd") or "ATI"
    local p = io.popen("python3 /usr/bin/wsproxy.py --host 192.168.66.1 --port 8765 --cmd '" .. cmd .. "'", "r")
    local out = p:read("*a")
    p:close()
    luci.http.prepare_content("text/plain")
    luci.http.write(out or "")
end

local function wsrun(cmd)
    local p = io.popen("python3 /usr/bin/wsproxy.py --host 192.168.66.1 --port 8765 --cmd '" .. cmd .. "'", "r")
    local out = p:read("*a") or ""
    p:close()
    return out
end

local function trim(s)
    if not s then return "" end
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function split(line, sep)
    local t = {}
    sep = sep or ","
    for part in string.gmatch(line, "[^" .. sep .. "]+") do
        table.insert(t, part)
    end
    return t
end

function action_get_csq_788()
    local rv = {}
    local ati = wsrun("ATI")
    local lines = {}
    for s in ati:gmatch("[^\r\n]+") do table.insert(lines, s) end
    rv["stsss"] = "AK68-788"
    rv["modem"] = trim(lines[2])
    rv["conntype"] = trim(lines[3])
    rv["firmware"] = trim((lines[4] or "")):gsub(".*:", "")
    local temp = wsrun("AT^CHIPTEMP?")
    local tline = temp:match("CHIPTEMP[^\n]*") or ""
    local parts = split(tline, ",")
    local ox = tonumber(parts[9] or "0") or 0
    rv["temper"] = tostring(math.floor(ox/10))
    rv["date"] = os.date("%Y-%m-%d %H:%M:%S")
    local eons = wsrun("AT^EONS=2")
    local code = eons:match(",%s*(%d+)") or ""
    local isp = "未知运营商"
    if code == "46000" or code == "46002" or code == "46004" or code == "46007" or code == "46008" or code == "46020" then isp = "中国移动" end
    if code == "46001" or code == "46006" or code == "46009" then isp = "中国联通" end
    if code == "46003" or code == "46005" or code == "46011" then isp = "中国电信" end
    if code == "46015" then isp = "中国广电" end
    rv["cops"] = isp
    rv["imei"] = trim(wsrun("AT+CGSN"):match("[^\r\n]+") or "")
    rv["imsi"] = trim(wsrun("AT+CIMI"):match("[^\r\n]+") or "")
    local iccid = wsrun("AT^ICCID?")
    rv["iccid"] = iccid:match("[-0-9]+") or ""
    local cnum = wsrun("AT+CNUM")
    local ph = cnum:match(",%s*\"([^\"]+)\"")
    rv["phone"] = ph or ""
    local mon = wsrun("AT^MONSC")
    local mline = mon:match("MONSC[^\n]*") or ""
    local mparts = split(mline, ",")
    local mode = "-"
    if mline:find("NR") then mode = "NR-5G" elseif mline:find("LTE") then mode = "LTE-4G" end
    rv["mode"] = mode
    local rscp_idx = mode == "NR-5G" and 9 or 8
    local rssi_idx = 10
    rv["rscp"] = tostring(tonumber(mparts[rscp_idx] or "0") or 0)
    rv["rssi"] = tostring(tonumber(mparts[rssi_idx] or "0") or 0)
    rv["rsrq"] = ""
    rv["sinr"] = trim(mparts[11] or "")
    rv["mcc"] = trim(mparts[2] or "")
    rv["lac"] = trim((mode == "NR-5G") and (mparts[8] or "") or (mparts[7] or ""))
    rv["cid"] = trim((mode == "NR-5G") and (mparts[6] or "") or (mparts[5] or ""))
    local hf = wsrun("AT^HFREQINFO?")
    local hline = hf:match("HFREQINFO[^\n]*") or ""
    local hparts = split(hline, ",")
    local band = hparts[3] or ""
    local dl = tonumber(hparts[6] or "0") or 0
    local ul = tonumber(hparts[9] or "0") or 0
    dl = math.floor(dl/1000)
    ul = math.floor(ul/1000)
    rv["band"] = (mode == "NR-5G" and ("N"..band) or ("B"..band)) .. (mode == "NR-5G" and " (Bandwidth "..dl.." MHz Down | "..ul.." MHz Up)" or "-(Bandwidth "..dl.." MHz Down | "..ul.." MHz Up)")
    rv["rfcn"] = trim(mparts[4] or "")
    local pci = (mode == "NR-5G") and (mparts[7] or "") or (mparts[6] or "")
    local pciv = tonumber(pci, 16) or 0
    rv["pci"] = tostring(pciv)
    local ambr = wsrun("AT^DSAMBR=8")
    local aline = ambr:match("DSAMBR[^\n]*") or ""
    local aparts = split(aline, ",")
    local apn = (aparts[4] or ""):gsub('\"', "")
    rv["apn"] = apn
    local down = tonumber(aparts[2] or "0") or 0
    local up = tonumber(aparts[3] or "0") or 0
    rv["down"] = tostring(math.floor(down/1000))
    rv["up"] = tostring(math.floor(up/1000))
    rv["per"] = ""
    rv["simsel"] = "-"
    luci.http.prepare_content("application/json")
    luci.http.write_json(rv)
end
