local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local Camera = workspace.CurrentCamera

-- ==========================================
-- CONFIGURATION
-- ==========================================
local Config = {
    api_url = "https://radius-key-api.swiftexploit2011.workers.dev",
    key_file = "RadiusKey.txt",
    hwid_file = "RadiusHWID.txt",
    config_file = "RadiusConfig.txt",
    heartbeat_interval = 5,
    toasts = true,
    save_key = true,
    auto_close_on_load = true,
    theme = "cyan",
    window_pos = nil,
    floating_pos = nil,
}

pcall(function()
    if isfile and isfile(Config.config_file) then
        local raw = readfile(Config.config_file)
        if raw and #raw > 0 then
            local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
            if ok and type(data) == "table" then
                for k, v in pairs(data) do
                    if Config[k] ~= nil then Config[k] = v end
                end
            end
        end
    end
end)

local function saveConfig()
    pcall(function()
        if writefile then
            local s = {}
            for k, v in pairs(Config) do
                if k ~= "config_file" then s[k] = v end
            end
            writefile(Config.config_file, HttpService:JSONEncode(s))
        end
    end)
end

-- ==========================================
-- DESIGN TOKENS & THEMES
-- ==========================================
local THEMES = {
    cyan = Color3.fromRGB(0, 240, 255),
    emerald = Color3.fromRGB(16, 185, 129),
    violet = Color3.fromRGB(168, 85, 247),
    coral = Color3.fromRGB(255, 94, 58),
    amber = Color3.fromRGB(245, 158, 11),
}

local C = {
    bg = Color3.fromRGB(7, 9, 14),
    topbar = Color3.fromRGB(11, 14, 22),
    surface = Color3.fromRGB(15, 19, 30),
    surface_hi = Color3.fromRGB(22, 28, 44),
    well = Color3.fromRGB(6, 8, 13),
    border = Color3.fromRGB(30, 38, 56),
    border_hi = Color3.fromRGB(52, 64, 92),
    accent = THEMES[Config.theme] or THEMES.cyan,
    success = Color3.fromRGB(16, 185, 129),
    warning = Color3.fromRGB(245, 158, 11),
    danger = Color3.fromRGB(244, 63, 94),
    cyan = Color3.fromRGB(56, 189, 248),
    text = Color3.fromRGB(248, 250, 252),
    text_sub = Color3.fromRGB(160, 172, 194),
    text_muted = Color3.fromRGB(98, 112, 138),
}

-- ==========================================
-- RUNTIME STATE
-- ==========================================
local State = {
    alive = true,
    key = "",
    authenticated = false,
    expires_at = 0,
    clock_offset = 0,
    initial_remaining = 1,
    tier = "Standard",
    note = "",
    edge = "EDGE",
    device_count = 1,
    max_devices = 1,
    username = LocalPlayer and LocalPlayer.Name or "Player",
    user_id = LocalPlayer and LocalPlayer.UserId or 0,
    session_start = 0,
    last_ping = 0,
    ping_history = {},
    check_count = 0,
    heartbeat_token = 0,
    hwid = nil,
    minimised = false,
    visible = true,
    net_failures = 0,
    connection = "online",
    admin_msg = nil,
    last_seen_msg = nil,
    motd = nil,
    last_seen_motd = nil,
    last_game = "Unknown Game",
    active_tab = "Overview",
    script_filter = "all",
    scripts = nil,
    logs = {},
}

local function serverNow()
    return os.time() + (State.clock_offset or 0)
end

-- ==========================================
-- LIFECYCLE & UI HELPERS
-- ==========================================
local connections = {}
local function bind(signal, fn)
    local c = signal:Connect(fn)
    table.insert(connections, c)
    return c
end

local accentHooks = {}
local function regAccent(obj, prop)
    table.insert(accentHooks, { obj = obj, prop = prop })
    obj[prop] = C.accent
end

local function make(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do inst[k] = v end
    if parent then inst.Parent = parent end
    return inst
end

local function corner(p, r)
    return make("UICorner", { CornerRadius = UDim.new(0, r or 8) }, p)
end

local function stroke(p, col, t)
    return make("UIStroke", { Color = col or C.border, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, p)
end

local function pad(p, l, r, t, b)
    return make("UIPadding", {
        PaddingLeft = UDim.new(0, l or 0),
        PaddingRight = UDim.new(0, r or l or 0),
        PaddingTop = UDim.new(0, t or l or 0),
        PaddingBottom = UDim.new(0, b or t or l or 0),
    }, p)
end

local function tween(obj, props, dur, style)
    local tw = TweenService:Create(obj, TweenInfo.new(dur or 0.2, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function fmtDuration(sec)
    sec = math.max(0, math.floor(sec))
    local d = math.floor(sec / 86400)
    local h = math.floor((sec % 86400) / 3600)
    local m = math.floor((sec % 3600) / 60)
    local s = sec % 60
    if d > 3000 then return "Lifetime" end
    if d > 0 then return string.format("%dd %dh %dm", d, h, m) end
    if h > 0 then return string.format("%dh %dm %ds", h, m, s) end
    if m > 0 then return string.format("%dm %02ds", m, s) end
    return string.format("%ds", s)
end

local function fmtShort(sec)
    sec = math.max(0, math.floor(sec))
    local d = math.floor(sec / 86400)
    local h = math.floor((sec % 86400) / 3600)
    local m = math.floor((sec % 3600) / 60)
    local s = sec % 60
    if d > 3000 then return "LIFETIME" end
    if d > 0 then return string.format("%dd %dh", d, h) end
    if h > 0 then return string.format("%dh %dm", h, m) end
    if m > 0 then return string.format("%dm %02ds", m, s) end
    return string.format("%ds", s)
end

local function fmtClock(sec)
    sec = math.max(0, math.floor(sec))
    return string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
end

local function fmtDate(unix)
    local ok, d = pcall(function() return os.date("%Y-%m-%d %H:%M", unix) end)
    return ok and d or "—"
end

local function timeColor(remaining)
    if remaining < 3600 then return C.danger end
    if remaining < 86400 then return C.warning end
    return C.success
end

local function hexToColor3(hex)
    if type(hex) ~= "string" then return nil end
    hex = hex:gsub("#", "")
    if #hex ~= 6 then return nil end
    local r, g, b = tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
    return (r and g and b) and Color3.fromRGB(r, g, b) or nil
end

local function setClipboard(text)
    pcall(function()
        if setclipboard then setclipboard(text)
        elseif toclipboard then toclipboard(text)
        elseif syn and syn.set_clipboard then syn:set_clipboard(text) end
    end)
end

local function getClipboard()
    local text = ""
    pcall(function()
        if getclipboard then text = getclipboard()
        elseif syn and syn.get_clipboard then text = syn:get_clipboard() end
    end)
    return text
end

local function getExecutorName()
    local name = "Unknown"
    pcall(function()
        if identifyexecutor then name = tostring(identifyexecutor())
        elseif getexecutorname then name = tostring(getexecutorname())
        elseif syn then name = "Synapse"
        elseif fluxus then name = "Fluxus" end
    end)
    return name
end

local function httpRequest(opts)
    local ok, res
    if syn and syn.request then ok, res = pcall(syn.request, opts)
    elseif http and http.request then ok, res = pcall(http.request, opts)
    elseif request then ok, res = pcall(request, opts)
    elseif fluxus and fluxus.request then ok, res = pcall(fluxus.request, opts)
    else return false, nil end
    return ok and res ~= nil, res
end

local function decodeBody(res)
    if not res or not res.Body then return nil end
    local ok, data = pcall(HttpService.JSONDecode, HttpService, res.Body)
    return ok and data or nil
end

-- ==========================================
-- GAME TELEMETRY & HWID
-- ==========================================
local function getGameName()
    if State.last_game and State.last_game ~= "Unknown Game" then return State.last_game end
    local name = "Unknown Game"
    pcall(function()
        local info = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
        if info and info.Name and #info.Name > 0 then name = info.Name end
    end)
    if name == "Unknown Game" then name = "Place " .. tostring(game.PlaceId) end
    State.last_game = name
    return name
end

local function getHWID()
    if State.hwid then return State.hwid end
    local hwid = nil
    pcall(function()
        if isfile and isfile(Config.hwid_file) then
            local saved = readfile(Config.hwid_file)
            if saved and #saved >= 4 then hwid = saved end
        end
    end)
    if not hwid then
        pcall(function()
            if gethwid then hwid = gethwid()
            elseif syn and syn.get_hwid then hwid = syn:get_hwid()
            else hwid = game:GetService("RbxAnalyticsService"):GetClientId() end
        end)
    end
    if not hwid or hwid == "" then
        hwid = "RADIUS-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(os.time())
    end
    hwid = string.gsub(tostring(hwid), "[^%w%-_]", "")
    if #hwid < 4 then hwid = "RADIUS-" .. tostring(math.random(100000, 999999)) end
    State.hwid = hwid
    pcall(function() if writefile then writefile(Config.hwid_file, hwid) end end)
    return hwid
end

-- ==========================================
-- SERVER API CALLS
-- ==========================================
local function apiCall(method, path, payload)
    local t0 = os.clock()
    local opts = { Url = Config.api_url .. path, Method = method, Headers = { ["Content-Type"] = "application/json" } }
    if payload then opts.Body = HttpService:JSONEncode(payload) end
    local ok, res = httpRequest(opts)
    local ping = math.floor((os.clock() - t0) * 1000)
    if not ok or not res then return false, 0, { message = "Cannot connect to server" }, ping end
    local code = res.StatusCode or res.Status or 0
    local data = decodeBody(res)
    if not data then return false, code, { message = "Invalid server response" }, ping end
    return (data.success == true or data.ok == true), code, data, ping
end

local function checkHealth()
    local ok, code, data, ping = apiCall("GET", "/health", nil)
    return {
        ok = ok,
        code = code,
        ping = ping,
        edge = data.edge or "EDGE",
        maintenance = data.maintenance == true,
        maintenance_msg = data.maintenance_msg,
    }
end

local function checkKey(key)
    local ok, code, data, ping = apiCall("POST", "/check", {
        key = key,
        hwid = getHWID(),
        username = LocalPlayer and LocalPlayer.Name or "Player",
        user_id = LocalPlayer and LocalPlayer.UserId or 0,
        last_game = getGameName(),
        place_id = game.PlaceId,
        job_id = tostring(game.JobId or ""),
        executor = getExecutorName(),
    })
    State.check_count = State.check_count + 1
    table.insert(State.ping_history, ping)
    if #State.ping_history > 14 then table.remove(State.ping_history, 1) end

    if data.server_time and tonumber(data.server_time) then
        State.clock_offset = tonumber(data.server_time) - os.time()
    end

    return {
        success = ok and data.success == true,
        code = code,
        message = data.message or "Unknown",
        reason = data.reason,
        expires_at = data.expires_at,
        admin_msg = data.admin_msg,
        motd = data.motd,
        tier = data.tier,
        note = data.note,
        device_count = data.device_count,
        max_devices = data.max_devices,
        scripts = data.scripts,
        edge = data.edge,
        ping = ping,
        deleted = (code == 404),
        kicked = (data.message == "KICKED"),
        paused = (data.message == "PAUSED"),
        maintenance = (data.message == "MAINTENANCE"),
        expired = (data.message == "EXPIRED"),
        deviceLimit = (data.message and string.find(tostring(data.message), "Device limit") ~= nil) or false,
    }
end

local function ackAdminMessage()
    if not State.key or State.key == "" then return end
    task.spawn(function()
        apiCall("POST", "/client/ack_message", { key = State.key, hwid = getHWID(), username = State.username })
    end)
end

-- ==========================================
-- CLEANUP PREVIOUS INSTANCES
-- ==========================================
local cleanupFns = {}
if _G.RadiusCleanup then pcall(_G.RadiusCleanup) end

_G.RadiusCleanup = function()
    State.alive = false
    State.authenticated = false
    State.heartbeat_token = State.heartbeat_token + 1
    for i = #connections, 1, -1 do pcall(function() connections[i]:Disconnect() end) end
    connections = {}
    for i = #cleanupFns, 1, -1 do pcall(cleanupFns[i]) end
    cleanupFns = {}
end

_G.RadiusRegisterCleanup = function(fn)
    if type(fn) == "function" then table.insert(cleanupFns, fn) end
end

if CoreGui:FindFirstChild("RadiusKeySystem") then
    CoreGui.RadiusKeySystem:Destroy()
end

-- ==========================================
-- GUI ROOT & FLOATING TOASTS
-- ==========================================
local ScreenGui = make("ScreenGui", {
    Name = "RadiusKeySystem",
    Parent = CoreGui,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    DisplayOrder = 9999,
})

bind(ScreenGui.Destroying, function()
    State.alive = false
    State.heartbeat_token = State.heartbeat_token + 1
    for i = #connections, 1, -1 do pcall(function() connections[i]:Disconnect() end) end
    connections = {}
end)

local toastContainer = make("Frame", {
    Parent = ScreenGui,
    Size = UDim2.new(0, isMobile and 248 or 295, 1, -56),
    Position = UDim2.new(1, isMobile and -258 or -310, 0, 28),
    BackgroundTransparency = 1,
    ZIndex = 40,
})
make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 8) }, toastContainer)

local toastOrder = 0
local function toast(msg, kind)
    if not Config.toasts or not State.alive then return end
    local accent = C.accent
    if kind == "success" then accent = C.success
    elseif kind == "error" then accent = C.danger
    elseif kind == "warn" then accent = C.warning end
    toastOrder = toastOrder + 1

    local item = make("Frame", {
        Parent = toastContainer, Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = C.surface, BackgroundTransparency = 1, LayoutOrder = toastOrder, ClipsDescendants = true,
    })
    corner(item, 9)
    local st = stroke(item, C.border_hi, 1); st.Transparency = 1
    local bar = make("Frame", { Parent = item, Size = UDim2.new(0, 3, 1, -14), Position = UDim2.new(0, 8, 0, 7), BackgroundColor3 = accent, BorderSizePixel = 0 })
    corner(bar, 2)
    local lbl = make("TextLabel", {
        Parent = item, Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 18, 0, 0),
        BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = tostring(msg),
        TextColor3 = C.text, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, TextTransparency = 1,
    })

    tween(item, { BackgroundTransparency = 0.03 }, 0.2)
    tween(st, { Transparency = 0 }, 0.2)
    tween(lbl, { TextTransparency = 0 }, 0.2)
    task.delay(2.8, function()
        if item and item.Parent then
            tween(item, { BackgroundTransparency = 1 }, 0.2)
            tween(st, { Transparency = 1 }, 0.2)
            tween(lbl, { TextTransparency = 1 }, 0.2)
            task.delay(0.22, function() pcall(function() item:Destroy() end) end)
        end
    end)
end

-- ==========================================
-- MAIN WINDOW FRAME
-- ==========================================
local vp = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
local WINDOW_W = isMobile and math.clamp(vp.X - 20, 314, 386) or 460
local WINDOW_H = isMobile and math.clamp(vp.Y - 38, 420, 495) or 525
local HEADER_H = 50

local posX = math.max(8, math.floor((vp.X - WINDOW_W) / 2))
local posY = math.max(8, math.floor((vp.Y - WINDOW_H) / 2))
if Config.window_pos and type(Config.window_pos) == "table" then
    local sx, sy = tonumber(Config.window_pos.X), tonumber(Config.window_pos.Y)
    if sx and sy then
        posX = math.clamp(sx, 0, math.max(0, vp.X - WINDOW_W))
        posY = math.clamp(sy, 0, math.max(0, vp.Y - HEADER_H))
    end
end

local Window = make("Frame", {
    Parent = ScreenGui,
    Size = UDim2.new(0, WINDOW_W, 0, WINDOW_H),
    Position = UDim2.new(0, posX, 0, posY),
    AnchorPoint = Vector2.new(0, 0),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
corner(Window, 14)
local WindowStroke = stroke(Window, C.border_hi, 1.2)

-- Top subtle accent highlight line
local topGlowLine = make("Frame", {
    Parent = Window, Size = UDim2.new(0.6, 0, 0, 2), Position = UDim2.new(0.2, 0, 0, 0),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 10,
})
regAccent(topGlowLine, "BackgroundColor3")
make("UIGradient", {
    Parent = topGlowLine,
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.15),
        NumberSequenceKeypoint.new(1, 1),
    }),
})

-- ==========================================
-- HEADER BAR
-- ==========================================
local Header = make("Frame", {
    Parent = Window, Size = UDim2.new(1, 0, 0, HEADER_H), BackgroundColor3 = C.topbar, BorderSizePixel = 0, ZIndex = 5,
})
make("Frame", { Parent = Header, Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = C.border, BorderSizePixel = 0 })

local LogoSq = make("Frame", {
    Parent = Header, Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(0, 12, 0.5, -14), BackgroundColor3 = C.accent, BorderSizePixel = 0,
})
corner(LogoSq, 8); regAccent(LogoSq, "BackgroundColor3")
make("TextLabel", { Parent = LogoSq, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, Text = "R", TextColor3 = Color3.new(0, 0, 0), TextSize = 15 })

make("TextLabel", {
    Parent = Header, Size = UDim2.new(1, -235, 0, 16), Position = UDim2.new(0, 48, 0, 9),
    BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "RADIUS", TextColor3 = C.text, TextSize = 13.5, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
})
local HeaderSub = make("TextLabel", {
    Parent = Header, Size = UDim2.new(1, -235, 0, 13), Position = UDim2.new(0, 48, 0, 27),
    BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = "Access Gateway", TextColor3 = C.text_muted, TextSize = 9.5, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
})

local HeaderTimePill = make("Frame", {
    Parent = Header, Size = UDim2.new(0, isMobile and 84 or 100, 0, 24), Position = UDim2.new(1, -74, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
    BackgroundColor3 = C.surface, BorderSizePixel = 0, Visible = false,
})
corner(HeaderTimePill, 7)
local HeaderPillStroke = stroke(HeaderTimePill, C.border, 1)
local HeaderConnDot = make("Frame", { Parent = HeaderTimePill, Size = UDim2.new(0, 6, 0, 6), Position = UDim2.new(0, 8, 0.5, -3), BackgroundColor3 = C.success, BorderSizePixel = 0 })
corner(HeaderConnDot, 3)
local HeaderTimeText = make("TextLabel", {
    Parent = HeaderTimePill, Size = UDim2.new(1, -20, 1, 0), Position = UDim2.new(0, 18, 0, 0),
    BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "—", TextColor3 = C.success, TextSize = 9.5, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
})

local function makeHeaderBtn(posX, isClose)
    local btn = make("TextButton", { Parent = Header, Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(1, posX, 0.5, -13), BackgroundColor3 = C.surface, BorderSizePixel = 0, Text = "", AutoButtonColor = false })
    corner(btn, 7)
    local bStroke = stroke(btn, C.border, 1)
    if isClose then
        local c1 = make("Frame", { Parent = btn, Size = UDim2.new(0, 10, 0, 1.5), Position = UDim2.new(0.5, -5, 0.5, -0.75), BackgroundColor3 = C.text_sub, BorderSizePixel = 0, Rotation = 45 })
        local c2 = make("Frame", { Parent = btn, Size = UDim2.new(0, 10, 0, 1.5), Position = UDim2.new(0.5, -5, 0.5, -0.75), BackgroundColor3 = C.text_sub, BorderSizePixel = 0, Rotation = -45 })
        bind(btn.MouseEnter, function() tween(bStroke, { Color = C.danger }, 0.12); c1.BackgroundColor3 = C.danger; c2.BackgroundColor3 = C.danger end)
        bind(btn.MouseLeave, function() tween(bStroke, { Color = C.border }, 0.12); c1.BackgroundColor3 = C.text_sub; c2.BackgroundColor3 = C.text_sub end)
    else
        local m1 = make("Frame", { Parent = btn, Size = UDim2.new(0, 10, 0, 1.5), Position = UDim2.new(0.5, -5, 0.5, -0.75), BackgroundColor3 = C.text_sub, BorderSizePixel = 0 })
        bind(btn.MouseEnter, function() tween(bStroke, { Color = C.accent }, 0.12); m1.BackgroundColor3 = C.accent end)
        bind(btn.MouseLeave, function() tween(bStroke, { Color = C.border }, 0.12); m1.BackgroundColor3 = C.text_sub end)
    end
    return btn
end

local MinBtn = makeHeaderBtn(-66, false)
local CloseBtn = makeHeaderBtn(-36, true)

-- ==========================================
-- FLOATING PILL & WINDOW DRAG
-- ==========================================
local floatX, floatY = 16, math.floor(vp.Y * 0.5 - 22)
if Config.floating_pos and type(Config.floating_pos) == "table" then
    local fx, fy = tonumber(Config.floating_pos.X), tonumber(Config.floating_pos.Y)
    if fx and fy then floatX = math.clamp(fx, 4, math.max(4, vp.X - 48)); floatY = math.clamp(fy, 4, math.max(4, vp.Y - 48)) end
end

local FloatPill = make("TextButton", {
    Parent = ScreenGui, Size = UDim2.new(0, 44, 0, 44), Position = UDim2.new(0, floatX, 0, floatY),
    BackgroundColor3 = C.topbar, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 30,
})
corner(FloatPill, 22)
local floatStroke = stroke(FloatPill, C.accent, 1.6); regAccent(floatStroke, "Color")
local floatLbl = make("TextLabel", { Parent = FloatPill, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, Text = "R", TextColor3 = C.accent, TextSize = 17 })
regAccent(floatLbl, "TextColor3")

local function toggleGuiVisibility()
    State.visible = not State.visible
    if State.visible then
        FloatPill.Visible = false; Window.Visible = true
        tween(Window, { Size = UDim2.new(0, WINDOW_W, 0, State.minimised and HEADER_H or WINDOW_H), BackgroundTransparency = 0 }, 0.22)
    else
        tween(Window, { Size = UDim2.new(0, WINDOW_W, 0, HEADER_H), BackgroundTransparency = 1 }, 0.18)
        task.delay(0.19, function()
            if not State.visible and Window and Window.Parent then Window.Visible = false; FloatPill.Visible = true end
        end)
    end
end

local fDrag, fStart, fOrigin, fMoved = false, nil, nil, false
bind(FloatPill.InputBegan, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        fDrag = true; fMoved = false; fStart = i.Position; fOrigin = FloatPill.Position
    end
end)
bind(UserInputService.InputChanged, function(i)
    if fDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - fStart
        if d.Magnitude > 6 then fMoved = true end
        local cvp = Camera and Camera.ViewportSize or vp
        FloatPill.Position = UDim2.new(0, math.clamp(fOrigin.X.Offset + d.X, 4, math.max(4, cvp.X - 48)), 0, math.clamp(fOrigin.Y.Offset + d.Y, 4, math.max(4, cvp.Y - 48)))
    end
end)
bind(UserInputService.InputEnded, function(i)
    if fDrag and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
        fDrag = false
        if fMoved then Config.floating_pos = { X = FloatPill.Position.X.Offset, Y = FloatPill.Position.Y.Offset }; saveConfig()
        else toggleGuiVisibility() end
    end
end)

bind(UserInputService.InputBegan, function(input, processed)
    if not processed and (input.KeyCode == Enum.KeyCode.RightControl or input.KeyCode == Enum.KeyCode.Insert) then toggleGuiVisibility() end
end)

bind(MinBtn.MouseButton1Click, function()
    State.minimised = not State.minimised
    tween(Window, { Size = UDim2.new(0, WINDOW_W, 0, State.minimised and HEADER_H or WINDOW_H) }, 0.24)
end)
bind(CloseBtn.MouseButton1Click, toggleGuiVisibility)

local wDrag, wStart, wOrigin = false, nil, nil
bind(Header.InputBegan, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        wDrag = true; wStart = i.Position; wOrigin = Window.Position
    end
end)
bind(UserInputService.InputChanged, function(i)
    if wDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - wStart
        local cvp = Camera and Camera.ViewportSize or vp
        Window.Position = UDim2.new(0, math.clamp(wOrigin.X.Offset + d.X, 0, math.max(0, cvp.X - WINDOW_W)), 0, math.clamp(wOrigin.Y.Offset + d.Y, 0, math.max(0, cvp.Y - HEADER_H)))
    end
end)
bind(UserInputService.InputEnded, function(i)
    if wDrag and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
        wDrag = false
        Config.window_pos = { X = Window.Position.X.Offset, Y = Window.Position.Y.Offset }
        saveConfig()
    end
end)

-- ==========================================
-- CONTENT AREA
-- ==========================================
local contentArea = make("Frame", {
    Parent = Window, Size = UDim2.new(1, 0, 1, -HEADER_H), Position = UDim2.new(0, 0, 0, HEADER_H),
    BackgroundTransparency = 1, ZIndex = 2, ClipsDescendants = true,
})

-- ==========================================
-- VIEW 1: REDESIGNED LOGIN SCREEN
-- ==========================================
local LoginView = make("ScrollingFrame", {
    Parent = contentArea, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 2, ScrollBarImageColor3 = C.border_hi, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0),
})
pad(LoginView, 16, 16, 16, 16)
make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 12) }, LoginView)

-- Hero Header Card
local loginHero = make("Frame", { Parent = LoginView, Size = UDim2.new(1, 0, 0, 114), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = 1 })
corner(loginHero, 12); stroke(loginHero, C.border, 1)
make("UIGradient", {
    Parent = loginHero, Rotation = 135,
    Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 22, 36)), ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 14, 22)) }),
})

local crest = make("Frame", { Parent = loginHero, Size = UDim2.new(0, 38, 0, 38), Position = UDim2.new(0.5, -19, 0, 14), BackgroundColor3 = C.accent, BorderSizePixel = 0 })
corner(crest, 10); regAccent(crest, "BackgroundColor3")
make("TextLabel", { Parent = crest, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, Text = "R", TextColor3 = Color3.new(0, 0, 0), TextSize = 18 })

make("TextLabel", { Parent = loginHero, Size = UDim2.new(1, -24, 0, 18), Position = UDim2.new(0, 12, 0, 58), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "Radius License Gateway", TextColor3 = C.text, TextSize = 14 })

local serverHealthBtn = make("TextButton", {
    Parent = loginHero, Size = UDim2.new(0, 168, 0, 22), Position = UDim2.new(0.5, -84, 0, 82),
    BackgroundColor3 = C.well, BorderSizePixel = 0, AutoButtonColor = false,
    Font = Enum.Font.Code, Text = "● Check Server Status", TextColor3 = C.cyan, TextSize = 9.5,
})
corner(serverHealthBtn, 11); stroke(serverHealthBtn, C.border, 1)

-- Auth Card
local loginCard = make("Frame", { Parent = LoginView, Size = UDim2.new(1, 0, 0, 176), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = 2 })
corner(loginCard, 12); stroke(loginCard, C.border, 1)

make("TextLabel", { Parent = loginCard, Size = UDim2.new(1, -24, 0, 14), Position = UDim2.new(0, 12, 0, 12), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "LICENSE KEY", TextColor3 = C.text_muted, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left })

local inputRow = make("Frame", { Parent = loginCard, Size = UDim2.new(1, -24, 0, 42), Position = UDim2.new(0, 12, 0, 30), BackgroundTransparency = 1 })
local loginInputBg = make("Frame", { Parent = inputRow, Size = UDim2.new(1, -68, 1, 0), BackgroundColor3 = C.well, BorderSizePixel = 0 })
corner(loginInputBg, 9)
local loginInputStroke = stroke(loginInputBg, C.border, 1)

local loginInput = make("TextBox", {
    Parent = loginInputBg, Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 10, 0, 0),
    BackgroundTransparency = 1, Font = Enum.Font.Code, PlaceholderText = "RAD-XXXX-XXXX", PlaceholderColor3 = C.text_muted,
    TextColor3 = C.text, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Text = "",
})

local pasteBtn = make("TextButton", {
    Parent = inputRow, Size = UDim2.new(0, 60, 1, 0), Position = UDim2.new(1, -60, 0, 0),
    BackgroundColor3 = C.surface_hi, BorderSizePixel = 0, AutoButtonColor = false,
    Font = Enum.Font.GothamBold, Text = "PASTE", TextColor3 = C.accent, TextSize = 10,
})
corner(pasteBtn, 9); stroke(pasteBtn, C.border, 1); regAccent(pasteBtn, "TextColor3")
bind(pasteBtn.MouseButton1Click, function()
    local clip = getClipboard()
    if clip and #clip > 0 then loginInput.Text = clip:gsub("%s+", ""); toast("Key pasted", "info")
    else toast("Clipboard is empty", "warn") end
end)

bind(loginInput.Focused, function() tween(loginInputStroke, { Color = C.accent }, 0.16) end)
bind(loginInput.FocusLost, function() tween(loginInputStroke, { Color = C.border }, 0.16) end)

local statusBanner = make("Frame", { Parent = loginCard, Size = UDim2.new(1, -24, 0, 28), Position = UDim2.new(0, 12, 0, 80), BackgroundColor3 = C.well, BorderSizePixel = 0 })
corner(statusBanner, 7); stroke(statusBanner, C.border, 1)
local loginStatus = make("TextLabel", {
    Parent = statusBanner, Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 8, 0, 0),
    BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = "Ready to authenticate", TextColor3 = C.text_sub, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
})

local verifyBtn = make("TextButton", {
    Parent = loginCard, Size = UDim2.new(1, -24, 0, 44), Position = UDim2.new(0, 12, 0, 118),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, AutoButtonColor = false,
    Font = Enum.Font.GothamBold, Text = "AUTHENTICATE", TextColor3 = Color3.new(0, 0, 0), TextSize = 12.5,
})
corner(verifyBtn, 10); regAccent(verifyBtn, "BackgroundColor3")
local spinner = make("ImageLabel", { Parent = verifyBtn, Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(0.5, -9, 0.5, -9), BackgroundTransparency = 1, Image = "rbxassetid://4965945816", ImageColor3 = Color3.new(0, 0, 0), Visible = false })
bind(RunService.RenderStepped, function() if spinner and spinner.Visible then spinner.Rotation = (spinner.Rotation + 10) % 360 end end)

-- Login Footer Card (HWID + Remember Key — NO Copy URL)
local loginMetaCard = make("Frame", { Parent = LoginView, Size = UDim2.new(1, 0, 0, 74), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = 3 })
corner(loginMetaCard, 12); stroke(loginMetaCard, C.border, 1)

make("TextLabel", { Parent = loginMetaCard, Size = UDim2.new(0, 46, 0, 24), Position = UDim2.new(0, 12, 0, 10), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "HWID:", TextColor3 = C.text_muted, TextSize = 9.5, TextXAlignment = Enum.TextXAlignment.Left })
make("TextLabel", { Parent = loginMetaCard, Size = UDim2.new(1, -132, 0, 24), Position = UDim2.new(0, 54, 0, 10), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = getHWID(), TextColor3 = C.text_sub, TextSize = 9.5, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
local copyHwidBtn = make("TextButton", { Parent = loginMetaCard, Size = UDim2.new(0, 62, 0, 24), Position = UDim2.new(1, -74, 0, 10), BackgroundColor3 = C.well, BorderSizePixel = 0, Font = Enum.Font.GothamBold, Text = "COPY ID", TextColor3 = C.text_sub, TextSize = 9 })
corner(copyHwidBtn, 6); stroke(copyHwidBtn, C.border, 1)
bind(copyHwidBtn.MouseButton1Click, function() setClipboard(getHWID()); toast("HWID copied", "success") end)

local saveKeyCheckBtn = make("TextButton", {
    Parent = loginMetaCard, Size = UDim2.new(1, -24, 0, 24), Position = UDim2.new(0, 12, 0, 42),
    BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = Config.save_key and "☑ Remember license key on this device" or "☐ Remember license key on this device",
    TextColor3 = C.text_muted, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
})
bind(saveKeyCheckBtn.MouseButton1Click, function()
    Config.save_key = not Config.save_key; saveConfig()
    saveKeyCheckBtn.Text = Config.save_key and "☑ Remember license key on this device" or "☐ Remember license key on this device"
end)

bind(serverHealthBtn.MouseButton1Click, function()
    serverHealthBtn.Text = "● Checking..."
    task.spawn(function()
        local h = checkHealth()
        if h.ok then
            if h.maintenance then
                serverHealthBtn.Text = "● MAINTENANCE"
                serverHealthBtn.TextColor3 = C.warning
                loginStatus.Text = "Maintenance: " .. tostring(h.maintenance_msg or "Offline")
                loginStatus.TextColor3 = C.warning
            else
                serverHealthBtn.Text = "● " .. h.edge .. " • " .. h.ping .. "ms"
                serverHealthBtn.TextColor3 = C.success
                toast("Gateway online (" .. h.edge .. " " .. h.ping .. "ms)", "success")
            end
        else
            serverHealthBtn.Text = "● OFFLINE"
            serverHealthBtn.TextColor3 = C.danger
            toast("Gateway unreachable", "error")
        end
    end)
end)

-- ==========================================
-- VIEW 2: DASHBOARD NAVIGATION SHELL
-- ==========================================
local DashContainer = make("Frame", { Parent = contentArea, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false })

local tabBar = make("Frame", { Parent = DashContainer, Size = UDim2.new(1, -24, 0, 36), Position = UDim2.new(0, 12, 0, 10), BackgroundColor3 = C.surface, BorderSizePixel = 0 })
corner(tabBar, 10); stroke(tabBar, C.border, 1)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4) }, tabBar)
pad(tabBar, 4, 4, 4, 4)

local function makeScrollPage()
    local sf = make("ScrollingFrame", {
        Parent = DashContainer, Size = UDim2.new(1, 0, 1, -54), Position = UDim2.new(0, 0, 0, 54),
        BackgroundTransparency = 1, Visible = false, BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.border_hi, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0),
    })
    pad(sf, 12, 12, 6, 14)
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }, sf)
    return sf
end

local OverviewTab = makeScrollPage(); OverviewTab.Visible = true
local ScriptsTab = makeScrollPage()
local RadarTab = makeScrollPage()
local SettingsTab = makeScrollPage()

local tabButtons = {}
local tabPages = { Overview = OverviewTab, Scripts = ScriptsTab, Radar = RadarTab, Settings = SettingsTab }

local function switchDashTab(name)
    State.active_tab = name
    for k, page in pairs(tabPages) do page.Visible = (k == name) end
    for k, info in pairs(tabButtons) do
        local on = (k == name)
        tween(info.btn, { BackgroundColor3 = on and C.surface_hi or C.surface, TextColor3 = on and C.accent or C.text_muted }, 0.14)
        tween(info.st, { Transparency = on and 0 or 1 }, 0.14)
    end
end

for _, name in ipairs({ "Overview", "Scripts", "Radar", "Settings" }) do
    local b = make("TextButton", {
        Parent = tabBar, Size = UDim2.new(0.25, -3, 1, 0),
        BackgroundColor3 = name == "Overview" and C.surface_hi or C.surface, BorderSizePixel = 0, AutoButtonColor = false,
        Font = Enum.Font.GothamBold, Text = name, TextColor3 = name == "Overview" and C.accent or C.text_muted, TextSize = 10.5,
    })
    corner(b, 7)
    local st = stroke(b, C.accent, 1); st.Transparency = name == "Overview" and 0 or 1
    tabButtons[name] = { btn = b, st = st }
    bind(b.MouseButton1Click, function() switchDashTab(name) end)
end

-- ==========================================
-- TAB 1: OVERVIEW (MOTD, ADMIN DM, HERO CARD, BENTO STATS)
-- ==========================================
local motdBanner = make("Frame", { Parent = OverviewTab, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.fromRGB(16, 22, 36), BorderSizePixel = 0, LayoutOrder = 1, Visible = false })
corner(motdBanner, 10); stroke(motdBanner, C.border_hi, 1)
pad(motdBanner, 12, 40, 8, 8)
local motdText = make("TextLabel", { Parent = motdBanner, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = "", TextColor3 = C.cyan, TextSize = 10.5, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true })
local motdClose = make("TextButton", { Parent = motdBanner, Size = UDim2.new(0, 22, 0, 22), Position = UDim2.new(1, 28, 0, 0), BackgroundColor3 = C.well, BorderSizePixel = 0, Font = Enum.Font.GothamBold, Text = "×", TextColor3 = C.text_muted, TextSize = 13 })
corner(motdClose, 6)
bind(motdClose.MouseButton1Click, function() motdBanner.Visible = false end)

local msgBanner = make("Frame", { Parent = OverviewTab, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.fromRGB(16, 21, 35), BorderSizePixel = 0, LayoutOrder = 2, Visible = false })
corner(msgBanner, 11)
local msgBannerStroke = stroke(msgBanner, C.accent, 1.4); regAccent(msgBannerStroke, "Color")
pad(msgBanner, 12, 58, 10, 10)
local msgTitle = make("TextLabel", { Parent = msgBanner, Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "OPERATOR MESSAGE", TextColor3 = C.accent, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left })
regAccent(msgTitle, "TextColor3")
local msgBannerText = make("TextLabel", { Parent = msgBanner, Size = UDim2.new(1, 0, 0, 0), Position = UDim2.new(0, 0, 0, 16), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = Enum.Font.Gotham, Text = "", TextColor3 = C.text, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true })
local msgDismissBtn = make("TextButton", { Parent = msgBanner, Size = UDim2.new(0, 44, 0, 24), Position = UDim2.new(1, 48, 0, 2), BackgroundColor3 = C.well, BorderSizePixel = 0, Font = Enum.Font.GothamBold, Text = "ACK", TextColor3 = C.accent, TextSize = 9.5 })
corner(msgDismissBtn, 6); stroke(msgDismissBtn, C.border, 1); regAccent(msgDismissBtn, "TextColor3")

local function addLog(kind, msg)
    table.insert(State.logs, 1, string.format("[%s] %s: %s", os.date("%H:%M:%S"), kind, msg))
    if #State.logs > 30 then table.remove(State.logs) end
end

bind(msgDismissBtn.MouseButton1Click, function()
    msgBanner.Visible = false
    ackAdminMessage()
    addLog("MSG", "Acknowledged admin message")
    toast("Message acknowledged", "info")
end)

local function updateAdminMessage(msg)
    if msg and msg ~= "" then
        if msg ~= State.last_seen_msg then
            State.admin_msg = msg; State.last_seen_msg = msg
            msgBannerText.Text = msg; msgBanner.Visible = true
            addLog("MSG", msg); toast("New operator message!", "warn")
        end
    else
        State.admin_msg = nil; State.last_seen_msg = nil; msgBanner.Visible = false
    end
end

local function updateMotd(motd)
    if motd and motd ~= "" then
        if motd ~= State.last_seen_motd then
            State.motd = motd; State.last_seen_motd = motd
            motdText.Text = "📢 " .. motd; motdBanner.Visible = true
            addLog("MOTD", motd)
        end
    else
        State.motd = nil; State.last_seen_motd = nil; motdBanner.Visible = false
    end
end

-- Hero License Card
local heroCard = make("Frame", { Parent = OverviewTab, Size = UDim2.new(1, 0, 0, 96), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = 3 })
corner(heroCard, 12); stroke(heroCard, C.border, 1)
local cardAccentLine = make("Frame", { Parent = heroCard, Size = UDim2.new(0, 3, 1, -18), Position = UDim2.new(0, 9, 0, 9), BackgroundColor3 = C.success, BorderSizePixel = 0 })
corner(cardAccentLine, 2)

local tierBadge = make("TextLabel", { Parent = heroCard, Size = UDim2.new(0, 76, 0, 18), Position = UDim2.new(0, 20, 0, 10), BackgroundColor3 = C.well, Font = Enum.Font.GothamBold, Text = "STANDARD", TextColor3 = C.accent, TextSize = 8.5 })
corner(tierBadge, 5); stroke(tierBadge, C.border, 1); regAccent(tierBadge, "TextColor3")
local noteLabel = make("TextLabel", { Parent = heroCard, Size = UDim2.new(1, -210, 0, 18), Position = UDim2.new(0, 104, 0, 10), BackgroundTransparency = 1, Font = Enum.Font.Gotham, Text = "", TextColor3 = C.text_muted, TextSize = 9.5, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
local bannerPingText = make("TextLabel", { Parent = heroCard, Size = UDim2.new(0, 96, 0, 18), Position = UDim2.new(1, -12, 0, 10), AnchorPoint = Vector2.new(1, 0), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "EDGE • 0ms", TextColor3 = C.cyan, TextSize = 9.5, TextXAlignment = Enum.TextXAlignment.Right })

local bannerTimeText = make("TextLabel", { Parent = heroCard, Size = UDim2.new(1, -34, 0, 24), Position = UDim2.new(0, 20, 0, 34), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "—", TextColor3 = C.success, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left })
local bannerExpText = make("TextLabel", { Parent = heroCard, Size = UDim2.new(1, -34, 0, 13), Position = UDim2.new(0, 20, 0, 60), BackgroundTransparency = 1, Font = Enum.Font.Gotham, Text = "Expires: —", TextColor3 = C.text_sub, TextSize = 9.5, TextXAlignment = Enum.TextXAlignment.Left })

local progTrack = make("Frame", { Parent = heroCard, Size = UDim2.new(1, -30, 0, 5), Position = UDim2.new(0, 20, 1, -13), BackgroundColor3 = C.well, BorderSizePixel = 0 })
corner(progTrack, 3)
local progFill = make("Frame", { Parent = progTrack, Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = C.success, BorderSizePixel = 0 })
corner(progFill, 3)

-- 2x2 Bento Stat Grid
local bentoGrid = make("Frame", { Parent = OverviewTab, Size = UDim2.new(1, 0, 0, 114), BackgroundTransparency = 1, LayoutOrder = 4 })
make("UIGridLayout", { CellSize = UDim2.new(0.5, -5, 0, 52), CellPadding = UDim2.new(0, 10, 0, 10) }, bentoGrid)

local function makeStatTile(title, initialVal, col)
    local tile = make("Frame", { Parent = bentoGrid, BackgroundColor3 = C.surface, BorderSizePixel = 0 })
    corner(tile, 10); stroke(tile, C.border, 1)
    make("TextLabel", { Parent = tile, Size = UDim2.new(1, -18, 0, 12), Position = UDim2.new(0, 10, 0, 8), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = title, TextColor3 = C.text_muted, TextSize = 8.5, TextXAlignment = Enum.TextXAlignment.Left })
    local val = make("TextLabel", { Parent = tile, Size = UDim2.new(1, -18, 0, 18), Position = UDim2.new(0, 10, 0, 24), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = initialVal, TextColor3 = col or C.text, TextSize = 11.5, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
    return val
end

local tileDevicesVal = makeStatTile("DEVICES BOUND", "1 / 1", C.text)
local tileEdgeVal = makeStatTile("EDGE NODE", "EDGE", C.cyan)
local tileExecVal = makeStatTile("EXECUTOR", getExecutorName(), C.text)
local tileGameVal = makeStatTile("ACTIVE PLACE", getGameName(), C.accent)
regAccent(tileGameVal, "TextColor3")

local launchHubBtn = make("TextButton", {
    Parent = OverviewTab, Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.accent, BorderSizePixel = 0, AutoButtonColor = false, LayoutOrder = 5,
    Font = Enum.Font.GothamBold, Text = "Browse Available Scripts →", TextColor3 = Color3.new(0, 0, 0), TextSize = 12,
})
corner(launchHubBtn, 10); regAccent(launchHubBtn, "BackgroundColor3")
bind(launchHubBtn.MouseButton1Click, function() switchDashTab("Scripts") end)

local hubActsRow = make("Frame", { Parent = OverviewTab, Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, LayoutOrder = 6 })
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }, hubActsRow)
local recheckBtn = make("TextButton", { Parent = hubActsRow, Size = UDim2.new(0.34, -5, 1, 0), BackgroundColor3 = C.surface, BorderSizePixel = 0, Font = Enum.Font.GothamBold, Text = "Recheck", TextColor3 = C.cyan, TextSize = 10.5 })
corner(recheckBtn, 8); stroke(recheckBtn, C.border, 1)
local copyKeyBtn = make("TextButton", { Parent = hubActsRow, Size = UDim2.new(0.33, -5, 1, 0), BackgroundColor3 = C.surface, BorderSizePixel = 0, Font = Enum.Font.GothamBold, Text = "Copy Key", TextColor3 = C.text, TextSize = 10.5 })
corner(copyKeyBtn, 8); stroke(copyKeyBtn, C.border, 1)
local logoutBtn = make("TextButton", { Parent = hubActsRow, Size = UDim2.new(0.33, -5, 1, 0), BackgroundColor3 = C.surface, BorderSizePixel = 0, Font = Enum.Font.GothamBold, Text = "Sign Out", TextColor3 = C.danger, TextSize = 10.5 })
corner(logoutBtn, 8); stroke(logoutBtn, C.border, 1)

bind(copyKeyBtn.MouseButton1Click, function()
    if State.key ~= "" then setClipboard(State.key); toast("License key copied", "success") end
end)

-- ==========================================
-- TAB 2: SCRIPTS (CLEAN CARDS — ZERO COPY URL BUTTONS)
-- ==========================================
local scriptFilterRow = make("Frame", { Parent = ScriptsTab, Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 1 })
local scriptSearchBox = make("Frame", { Parent = scriptFilterRow, Size = UDim2.new(1, -98, 1, 0), BackgroundColor3 = C.well, BorderSizePixel = 0 })
corner(scriptSearchBox, 9); stroke(scriptSearchBox, C.border, 1)
local scriptSearchInput = make("TextBox", {
    Parent = scriptSearchBox, Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 10, 0, 0),
    BackgroundTransparency = 1, Font = Enum.Font.Gotham, PlaceholderText = "Search scripts...", PlaceholderColor3 = C.text_muted,
    TextColor3 = C.text, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Text = "",
})
local gameFilterBtn = make("TextButton", {
    Parent = scriptFilterRow, Size = UDim2.new(0, 90, 1, 0), Position = UDim2.new(1, -90, 0, 0),
    BackgroundColor3 = C.surface, BorderSizePixel = 0, Font = Enum.Font.GothamBold, Text = "All Games", TextColor3 = C.text_sub, TextSize = 10,
})
corner(gameFilterBtn, 9); stroke(gameFilterBtn, C.border, 1)

local scriptsContainer = make("Frame", { Parent = ScriptsTab, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 })
make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 9) }, scriptsContainer)

local DEFAULT_SCRIPTS = {
    { id = "wog", name = "Wing Of Glory", desc = "Main Wing Of Glory Script", url = "https://raw.githubusercontent.com/zunixontop-ui/patch/refs/heads/main/wog.lua", tag = "Stable", tagColor = C.success, icon = "W", iconColor = C.accent, place_id = 0 },
    { id = "rivals", name = "Rivals", desc = "Amethyst Hub V2", url = "https://raw.githubusercontent.com/zunixontop-ui/patch/refs/heads/main/index.lua", tag = "Beta", tagColor = C.warning, icon = "R", iconColor = C.warning, place_id = 0 },
}

local isLaunchingScript = false
local function renderScriptList()
    for _, ch in ipairs(scriptsContainer:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end
    local q = string.lower(scriptSearchInput.Text or "")
    local list = (type(State.scripts) == "table" and #State.scripts > 0) and State.scripts or DEFAULT_SCRIPTS
    local rendered = 0

    for idx, sc in ipairs(list) do
        local sName, sDesc = tostring(sc.name or "Script"), tostring(sc.desc or "")
        local sPlace = tonumber(sc.place_id) or 0
        local matchPlace = (State.script_filter == "all") or (sPlace == 0 or sPlace == game.PlaceId)
        local matchSearch = (q == "") or string.find(string.lower(sName), q, 1, true) or string.find(string.lower(sDesc), q, 1, true)

        if matchPlace and matchSearch then
            rendered = rendered + 1
            local iconCol = typeof(sc.iconColor) == "Color3" and sc.iconColor or (hexToColor3(sc.iconColor) or C.accent)
            local tagCol = typeof(sc.tagColor) == "Color3" and sc.tagColor or (hexToColor3(sc.tagColor) or C.cyan)
            local isCurrentPlace = (sPlace > 0 and sPlace == game.PlaceId)

            local card = make("Frame", { Parent = scriptsContainer, Size = UDim2.new(1, 0, 0, 68), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = idx })
            corner(card, 11)
            local cStroke = stroke(card, isCurrentPlace and C.accent or C.border, isCurrentPlace and 1.2 or 1)

            local iconBox = make("Frame", { Parent = card, Size = UDim2.new(0, 38, 0, 38), Position = UDim2.new(0, 12, 0.5, -19), BackgroundColor3 = iconCol, BackgroundTransparency = 0.85, BorderSizePixel = 0 })
            corner(iconBox, 9); stroke(iconBox, iconCol, 1.2)
            make("TextLabel", { Parent = iconBox, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, Text = tostring(sc.icon or "S"):sub(1, 2), TextColor3 = iconCol, TextSize = 15 })

            make("TextLabel", { Parent = card, Size = UDim2.new(1, -196, 0, 18), Position = UDim2.new(0, 60, 0, 13), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = sName, TextColor3 = C.text, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
            make("TextLabel", { Parent = card, Size = UDim2.new(1, -148, 0, 15), Position = UDim2.new(0, 60, 0, 35), BackgroundTransparency = 1, Font = Enum.Font.Gotham, Text = sDesc, TextColor3 = C.text_sub, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })

            local tagPill = make("TextLabel", { Parent = card, Size = UDim2.new(0, 50, 0, 18), Position = UDim2.new(1, -140, 0, 13), BackgroundColor3 = C.well, Font = Enum.Font.GothamBold, Text = isCurrentPlace and "MATCH" or tostring(sc.tag or "Ready"), TextColor3 = isCurrentPlace and C.success or tagCol, TextSize = 8.5 })
            corner(tagPill, 5); stroke(tagPill, isCurrentPlace and C.success or tagCol, 1)

            local loadBtn = make("TextButton", { Parent = card, Size = UDim2.new(0, 72, 0, 34), Position = UDim2.new(1, -84, 0.5, -17), BackgroundColor3 = C.well, BorderSizePixel = 0, AutoButtonColor = false, Font = Enum.Font.GothamBold, Text = "LOAD", TextColor3 = C.accent, TextSize = 10.5 })
            corner(loadBtn, 8)
            local lStroke = stroke(loadBtn, C.accent, 1.1)

            bind(loadBtn.MouseEnter, function() tween(loadBtn, { BackgroundColor3 = C.accent, TextColor3 = Color3.new(0, 0, 0) }, 0.14); tween(cStroke, { Color = C.border_hi }, 0.14) end)
            bind(loadBtn.MouseLeave, function() if not isLaunchingScript then tween(loadBtn, { BackgroundColor3 = C.well, TextColor3 = C.accent }, 0.14) end; tween(cStroke, { Color = isCurrentPlace and C.accent or C.border }, 0.14) end)

            bind(loadBtn.MouseButton1Click, function()
                if isLaunchingScript then return end
                isLaunchingScript = true
                loadBtn.Text = "..."; loadBtn.BackgroundColor3 = C.well; loadBtn.TextColor3 = C.warning
                tween(lStroke, { Color = C.warning }, 0.14)
                addLog("LOAD", "Loading " .. sName)
                task.spawn(function()
                    local ok, result = pcall(function() return game:HttpGet(sc.url) end)
                    if not ok or not result or #result < 20 then
                        isLaunchingScript = false; loadBtn.Text = "LOAD"; loadBtn.TextColor3 = C.accent
                        tween(lStroke, { Color = C.accent }, 0.14)
                        toast("Failed to fetch " .. sName, "error")
                        return
                    end
                    loadBtn.Text = "OK"; loadBtn.TextColor3 = C.success
                    tween(lStroke, { Color = C.success }, 0.14)
                    toast(sName .. " loaded!", "success")
                    if Config.auto_close_on_load then
                        task.wait(0.24)
                        pcall(function() ScreenGui:Destroy() end)
                    else
                        isLaunchingScript = false
                    end
                    local runOk, runErr = pcall(function() loadstring(result)() end)
                    if not runOk then warn("[Radius] Execution error: " .. tostring(runErr)) end
                end)
            end)
        end
    end

    if rendered == 0 then
        make("TextLabel", { Parent = scriptsContainer, Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, Font = Enum.Font.Gotham, Text = "No matching scripts found", TextColor3 = C.text_muted, TextSize = 11 })
    end
end

bind(scriptSearchInput:GetPropertyChangedSignal("Text"), renderScriptList)
bind(gameFilterBtn.MouseButton1Click, function()
    State.script_filter = (State.script_filter == "all") and "match" or "all"
    gameFilterBtn.Text = (State.script_filter == "all") and "All Games" or "This Game"
    gameFilterBtn.TextColor3 = (State.script_filter == "all") and C.text_sub or C.accent
    renderScriptList()
end)
renderScriptList()

-- ==========================================
-- TAB 3: RADAR (TELEMETRY & EVENT LOGS)
-- ==========================================
local radarMetrics = make("Frame", { Parent = RadarTab, Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, LayoutOrder = 1 })
make("UIGridLayout", { CellSize = UDim2.new(0.25, -6, 1, 0), CellPadding = UDim2.new(0, 8, 0, 0) }, radarMetrics)

local function makeMiniMetric(lbl)
    local box = make("Frame", { Parent = radarMetrics, BackgroundColor3 = C.surface, BorderSizePixel = 0 })
    corner(box, 9); stroke(box, C.border, 1)
    make("TextLabel", { Parent = box, Size = UDim2.new(1, -8, 0, 12), Position = UDim2.new(0, 4, 0, 8), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = lbl, TextColor3 = C.text_muted, TextSize = 8 })
    local val = make("TextLabel", { Parent = box, Size = UDim2.new(1, -8, 0, 18), Position = UDim2.new(0, 4, 0, 24), BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "—", TextColor3 = C.text, TextSize = 11 })
    return val
end

local rmPing = makeMiniMetric("PING")
local rmUptime = makeMiniMetric("UPTIME")
local rmChecks = makeMiniMetric("CHECKS")
local rmDevs = makeMiniMetric("DEVICES")

local pingChartCard = make("Frame", { Parent = RadarTab, Size = UDim2.new(1, 0, 0, 78), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = 2 })
corner(pingChartCard, 10); stroke(pingChartCard, C.border, 1)
make("TextLabel", { Parent = pingChartCard, Size = UDim2.new(1, -20, 0, 14), Position = UDim2.new(0, 10, 0, 7), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "LATENCY SPARKLINE (MS)", TextColor3 = C.text_muted, TextSize = 8.5, TextXAlignment = Enum.TextXAlignment.Left })
local pingBarsWrap = make("Frame", { Parent = pingChartCard, Size = UDim2.new(1, -20, 0, 44), Position = UDim2.new(0, 10, 0, 25), BackgroundTransparency = 1 })
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 4) }, pingBarsWrap)

local teleCard = make("Frame", { Parent = RadarTab, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = 3 })
corner(teleCard, 10); stroke(teleCard, C.border, 1)
pad(teleCard, 12, 12, 10, 10)
local teleInfoText = make("TextLabel", { Parent = teleCard, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "Loading telemetry...", TextColor3 = C.text_sub, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true })

local teleBtnRow = make("Frame", { Parent = RadarTab, Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 4 })
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }, teleBtnRow)
local copyRejoinBtn = make("TextButton", { Parent = teleBtnRow, Size = UDim2.new(0.5, -4, 1, 0), BackgroundColor3 = C.surface, BorderSizePixel = 0, Font = Enum.Font.GothamBold, Text = "Copy Rejoin Script", TextColor3 = C.text, TextSize = 10 })
corner(copyRejoinBtn, 8); stroke(copyRejoinBtn, C.border, 1)
bind(copyRejoinBtn.MouseButton1Click, function()
    setClipboard(string.format('game:GetService("TeleportService"):TeleportToPlaceInstance(%d, "%s")', game.PlaceId, tostring(game.JobId or "")))
    toast("Rejoin script copied", "success")
end)
local copyTeleHwidBtn = make("TextButton", { Parent = teleBtnRow, Size = UDim2.new(0.5, -4, 1, 0), BackgroundColor3 = C.surface, BorderSizePixel = 0, Font = Enum.Font.GothamBold, Text = "Copy HWID", TextColor3 = C.accent, TextSize = 10 })
corner(copyTeleHwidBtn, 8); stroke(copyTeleHwidBtn, C.border, 1); regAccent(copyTeleHwidBtn, "TextColor3")
bind(copyTeleHwidBtn.MouseButton1Click, function() setClipboard(getHWID()); toast("HWID copied", "success") end)

local logCard = make("Frame", { Parent = RadarTab, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.well, BorderSizePixel = 0, LayoutOrder = 5 })
corner(logCard, 10); stroke(logCard, C.border, 1)
pad(logCard, 10, 10, 8, 8)
local logBoxText = make("TextLabel", { Parent = logCard, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = Enum.Font.Code, Text = "No events recorded.", TextColor3 = C.text_muted, TextSize = 9.5, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true })

local function refreshTelemetryUI()
    if not State.alive then return end
    local uptime = State.session_start > 0 and (os.time() - State.session_start) or 0
    rmPing.Text = tostring(State.last_ping) .. "ms"
    rmPing.TextColor3 = State.last_ping < 200 and C.success or (State.last_ping < 450 and C.warning or C.danger)
    rmUptime.Text = fmtClock(uptime)
    rmChecks.Text = tostring(State.check_count)
    rmDevs.Text = string.format("%d/%d", State.device_count, State.max_devices)

    teleInfoText.Text = string.format(
        "User: %s (%d)\nExecutor: %s  |  Edge: %s\nPlace: %s (%d)\nTier: %s\nHWID: %s",
        State.username, State.user_id, getExecutorName(), tostring(State.edge), getGameName(), game.PlaceId, tostring(State.tier), getHWID()
    )
    for _, ch in ipairs(pingBarsWrap:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
    local maxP = 100
    for _, p in ipairs(State.ping_history) do if p > maxP then maxP = p end end
    for _, p in ipairs(State.ping_history) do
        local col = p < 200 and C.success or (p < 450 and C.warning or C.danger)
        local b = make("Frame", { Parent = pingBarsWrap, Size = UDim2.new(1 / 14, -4, math.clamp(p / maxP, 0.15, 1), 0), BackgroundColor3 = col, BorderSizePixel = 0 })
        corner(b, 3)
    end
    logBoxText.Text = #State.logs > 0 and table.concat(State.logs, "\n") or "No events recorded."
end

-- ==========================================
-- TAB 4: REDESIGNED SETTINGS (SWITCH KNOBS + SEGMENTED HB)
-- ==========================================
local swatchRings = {}
local function applyAccentTheme(name)
    local col = THEMES[name] or THEMES.cyan
    C.accent = col; Config.theme = name; saveConfig()
    for _, hook in ipairs(accentHooks) do if hook.obj and hook.obj.Parent then pcall(function() hook.obj[hook.prop] = col end) end end
    for tName, ring in pairs(swatchRings) do ring.Transparency = (tName == name) and 0 or 1 end
    switchDashTab(State.active_tab)
    toast("Theme: " .. string.upper(name), "info")
end

local themeCard = make("Frame", { Parent = SettingsTab, Size = UDim2.new(1, 0, 0, 68), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = 1 })
corner(themeCard, 10); stroke(themeCard, C.border, 1)
make("TextLabel", { Parent = themeCard, Size = UDim2.new(1, -20, 0, 14), Position = UDim2.new(0, 12, 0, 8), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "ACCENT THEME", TextColor3 = C.text_muted, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left })
local swatchRow = make("Frame", { Parent = themeCard, Size = UDim2.new(1, -24, 0, 30), Position = UDim2.new(0, 12, 0, 28), BackgroundTransparency = 1 })
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10) }, swatchRow)
for _, tName in ipairs({ "cyan", "emerald", "violet", "coral", "amber" }) do
    local sw = make("TextButton", { Parent = swatchRow, Size = UDim2.new(0, 30, 0, 30), BackgroundColor3 = THEMES[tName], BorderSizePixel = 0, Text = "" })
    corner(sw, 15)
    local ring = stroke(sw, Color3.new(1, 1, 1), 2); ring.Transparency = (Config.theme == tName) and 0 or 1
    swatchRings[tName] = ring
    bind(sw.MouseButton1Click, function() applyAccentTheme(tName) end)
end

local function makeSwitchSetting(title, getVal, onToggle, order)
    local row = make("TextButton", { Parent = SettingsTab, Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.surface, BorderSizePixel = 0, AutoButtonColor = false, Text = "", LayoutOrder = order })
    corner(row, 10); stroke(row, C.border, 1)
    make("TextLabel", { Parent = row, Size = UDim2.new(1, -72, 1, 0), Position = UDim2.new(0, 12, 0, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = title, TextColor3 = C.text, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left })
    local track = make("Frame", { Parent = row, Size = UDim2.new(0, 40, 0, 22), Position = UDim2.new(1, -52, 0.5, -11), BackgroundColor3 = getVal() and C.accent or C.well, BorderSizePixel = 0 })
    corner(track, 11); stroke(track, C.border, 1)
    local knob = make("Frame", { Parent = track, Size = UDim2.new(0, 16, 0, 16), Position = getVal() and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8), BackgroundColor3 = getVal() and Color3.new(0, 0, 0) or C.text_sub, BorderSizePixel = 0 })
    corner(knob, 8)
    bind(row.MouseButton1Click, function()
        local nv = not getVal(); onToggle(nv); saveConfig()
        tween(track, { BackgroundColor3 = nv and C.accent or C.well }, 0.16)
        tween(knob, { Position = nv and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8), BackgroundColor3 = nv and Color3.new(0, 0, 0) or C.text_sub }, 0.16)
    end)
end

makeSwitchSetting("Toast Notifications", function() return Config.toasts end, function(v) Config.toasts = v end, 2)
makeSwitchSetting("Auto-Save License Key", function() return Config.save_key end, function(v) Config.save_key = v end, 3)
makeSwitchSetting("Close UI After Script Load", function() return Config.auto_close_on_load end, function(v) Config.auto_close_on_load = v end, 4)

-- Segmented Heartbeat Selector
local hbCard = make("Frame", { Parent = SettingsTab, Size = UDim2.new(1, 0, 0, 68), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = 5 })
corner(hbCard, 10); stroke(hbCard, C.border, 1)
make("TextLabel", { Parent = hbCard, Size = UDim2.new(1, -20, 0, 14), Position = UDim2.new(0, 12, 0, 8), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "HEARTBEAT INTERVAL", TextColor3 = C.text_muted, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left })
local hbBar = make("Frame", { Parent = hbCard, Size = UDim2.new(1, -24, 0, 30), Position = UDim2.new(0, 12, 0, 28), BackgroundColor3 = C.well, BorderSizePixel = 0 })
corner(hbBar, 8); stroke(hbBar, C.border, 1); pad(hbBar, 3, 3, 3, 3)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4) }, hbBar)

local hbBtns = {}
for _, sec in ipairs({ 5, 10, 15, 30 }) do
    local b = make("TextButton", {
        Parent = hbBar, Size = UDim2.new(0.25, -3, 1, 0),
        BackgroundColor3 = (Config.heartbeat_interval == sec) and C.surface_hi or C.well, BorderSizePixel = 0, AutoButtonColor = false,
        Font = Enum.Font.Code, Text = tostring(sec) .. "s", TextColor3 = (Config.heartbeat_interval == sec) and C.accent or C.text_muted, TextSize = 10.5,
    })
    corner(b, 6)
    hbBtns[sec] = b
    bind(b.MouseButton1Click, function()
        Config.heartbeat_interval = sec; saveConfig()
        for v, btn in pairs(hbBtns) do
            tween(btn, { BackgroundColor3 = (v == sec) and C.surface_hi or C.well, TextColor3 = (v == sec) and C.accent or C.text_muted }, 0.14)
        end
        toast("Heartbeat: " .. sec .. "s", "info")
    end)
end

local resetPosBtn = make("TextButton", { Parent = SettingsTab, Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = 6, Font = Enum.Font.GothamBold, Text = "Reset Window Position", TextColor3 = C.warning, TextSize = 11 })
corner(resetPosBtn, 10); stroke(resetPosBtn, C.border, 1)
bind(resetPosBtn.MouseButton1Click, function()
    Config.window_pos = nil; Config.floating_pos = nil; saveConfig()
    local cvp = Camera and Camera.ViewportSize or vp
    Window.Position = UDim2.new(0, math.max(8, math.floor((cvp.X - WINDOW_W) / 2)), 0, math.max(8, math.floor((cvp.Y - WINDOW_H) / 2)))
    toast("Window centered", "success")
end)

-- ==========================================
-- HEARTBEAT & AUTH LOGIC
-- ==========================================
local function setConnection(kind)
    State.connection = kind
    local col = kind == "unstable" and C.warning or (kind == "offline" and C.danger or C.success)
    if HeaderConnDot and HeaderConnDot.Parent then HeaderConnDot.BackgroundColor3 = col end
    if HeaderPillStroke and HeaderPillStroke.Parent then tween(HeaderPillStroke, { Color = col }, 0.2) end
end

local function killClient(reason)
    if not State.authenticated then return end
    State.authenticated = false
    State.heartbeat_token = State.heartbeat_token + 1
    setConnection("offline")
    toast("Session ended: " .. tostring(reason), "error")
    pcall(function() if _G.RadiusCleanup then _G.RadiusCleanup() end end)
    task.wait(0.35)
    pcall(function() LocalPlayer:Kick(tostring(reason)) end)
end

local function applyServerPayload(r)
    if r.expires_at then State.expires_at = r.expires_at end
    if r.tier then State.tier = r.tier; tierBadge.Text = string.upper(tostring(r.tier)) end
    if r.note and r.note ~= "" then State.note = tostring(r.note); noteLabel.Text = "• " .. State.note else State.note = ""; noteLabel.Text = "" end
    if r.edge then State.edge = tostring(r.edge); tileEdgeVal.Text = State.edge end
    if r.device_count then State.device_count = tonumber(r.device_count) or 1 end
    if r.max_devices then State.max_devices = tonumber(r.max_devices) or 1 end
    tileDevicesVal.Text = string.format("%d / %d", State.device_count, State.max_devices)
    if r.scripts and type(r.scripts) == "table" and #r.scripts > 0 then
        State.scripts = r.scripts
        renderScriptList()
    end
    if r.ping then
        State.last_ping = r.ping
        bannerPingText.Text = State.edge .. " • " .. r.ping .. "ms"
        bannerPingText.TextColor3 = r.ping < 200 and C.cyan or (r.ping < 450 and C.warning or C.danger)
    end
    updateAdminMessage(r.admin_msg)
    updateMotd(r.motd)
end

local function startHeartbeat()
    State.heartbeat_token = State.heartbeat_token + 1
    local token = State.heartbeat_token
    task.spawn(function()
        while State.alive and State.authenticated and token == State.heartbeat_token do
            task.wait(Config.heartbeat_interval)
            if not State.alive or not State.authenticated or token ~= State.heartbeat_token then break end
            local r = checkKey(State.key)
            if not State.alive or token ~= State.heartbeat_token then break end
            if r.success then
                State.net_failures = 0; setConnection("online"); applyServerPayload(r)
            elseif r.code == 0 or r.code >= 500 then
                State.net_failures = State.net_failures + 1
                if State.net_failures >= 2 then setConnection("unstable") end
                addLog("NET", "Retry " .. State.net_failures .. "/6")
                if State.net_failures >= 6 then killClient("Lost connection to server"); return end
            else
                local reason = tostring(r.reason or r.message)
                if r.deleted then reason = "Key deleted by admin"
                elseif r.kicked then reason = "Kicked: " .. tostring(r.reason or "Violation")
                elseif r.paused then reason = "License paused by admin"
                elseif r.maintenance then reason = "Maintenance: " .. tostring(r.reason or "Offline")
                elseif r.expired then reason = "Key expired" end
                killClient(reason); return
            end
            refreshTelemetryUI()
        end
    end)
end

local function onKeyValidated(res)
    if State.authenticated then return end
    State.authenticated = true
    State.session_start = os.time()
    applyServerPayload(res or {})
    State.initial_remaining = math.max(1, (State.expires_at or serverNow()) - serverNow())
    setConnection("online")

    tween(LoginView, { Position = UDim2.new(-1, 0, 0, 0) }, 0.22)
    task.delay(0.22, function()
        if not State.alive then return end
        LoginView.Visible = false
        DashContainer.Position = UDim2.new(1, 0, 0, 0)
        DashContainer.Visible = true
        tween(DashContainer, { Position = UDim2.new(0, 0, 0, 0) }, 0.24)
    end)

    HeaderSub.Text = "Verified • " .. State.username
    HeaderTimePill.Visible = true
    tileGameVal.Text = getGameName()
    addLog("AUTH", "Verified (" .. tostring(State.tier) .. ") via " .. tostring(State.edge))
    refreshTelemetryUI()
    startHeartbeat()
    toast("Welcome, " .. State.username, "success")
end

local function doLogout(silent)
    State.authenticated = false; State.heartbeat_token = State.heartbeat_token + 1; State.key = ""; State.expires_at = 0
    setConnection("unstable")
    if not silent then pcall(function() if delfile then delfile(Config.key_file) end end) end

    tween(DashContainer, { Position = UDim2.new(1, 0, 0, 0) }, 0.22)
    task.delay(0.22, function()
        if not State.alive then return end
        DashContainer.Visible = false
        LoginView.Position = UDim2.new(-1, 0, 0, 0)
        LoginView.Visible = true
        tween(LoginView, { Position = UDim2.new(0, 0, 0, 0) }, 0.24)
    end)

    HeaderTimePill.Visible = false
    HeaderSub.Text = "Access Gateway"
    loginInput.Text = ""; loginStatus.Text = "Ready to authenticate"; loginStatus.TextColor3 = C.text_sub
end

bind(recheckBtn.MouseButton1Click, function()
    toast("Rechecking key...", "info")
    task.spawn(function()
        local r = checkKey(State.key)
        if r.success then
            State.net_failures = 0; setConnection("online"); applyServerPayload(r)
            addLog("CHECK", "Manual check OK (" .. (r.ping or 0) .. "ms)")
            toast("Key valid • " .. (r.ping or 0) .. "ms", "success")
            refreshTelemetryUI()
        else
            toast(tostring(r.reason or r.message), "error")
        end
    end)
end)

bind(logoutBtn.MouseButton1Click, function() doLogout(false); toast("Signed out", "warn") end)

local verifying = false
local function doLogin()
    if verifying then return end
    local key = loginInput.Text:gsub("%s+", "")
    if key == "" or #key < 4 then loginStatus.Text = "Please enter a valid key"; loginStatus.TextColor3 = C.danger; return end

    verifying = true; loginStatus.Text = "Verifying key..."; loginStatus.TextColor3 = C.warning
    verifyBtn.Text = ""; spinner.Visible = true

    task.spawn(function()
        local r = checkKey(key)
        verifying = false; spinner.Visible = false; verifyBtn.Text = "AUTHENTICATE"
        if r.success then
            State.key = key; State.expires_at = r.expires_at or 0
            loginStatus.Text = "Key valid — launching..."; loginStatus.TextColor3 = C.success
            if Config.save_key then pcall(function() if writefile then writefile(Config.key_file, key) end end) end
            task.wait(0.2)
            onKeyValidated(r)
            return
        end

        local msg = tostring(r.message)
        if r.deleted then msg = "Key not found or deleted"
        elseif r.kicked then msg = "Suspended: " .. tostring(r.reason or "Contact admin")
        elseif r.paused then msg = "Paused: " .. tostring(r.reason or "Paused by admin")
        elseif r.maintenance then msg = "Maintenance: " .. tostring(r.reason or "Try again later")
        elseif r.expired then msg = "Key expired" end
        loginStatus.Text = msg; loginStatus.TextColor3 = C.danger

        tween(loginInputStroke, { Color = C.danger, Thickness = 1.6 }, 0.1)
        task.delay(0.6, function()
            if loginInputStroke and loginInputStroke.Parent then
                tween(loginInputStroke, { Color = C.border, Thickness = 1 }, 0.25)
            end
        end)
    end)
end

bind(verifyBtn.MouseButton1Click, doLogin)
bind(loginInput.FocusLost, function(enter) if enter then doLogin() end end)

-- ==========================================
-- REAL-TIME SERVER-SYNCED COUNTDOWN LOOP
-- ==========================================
task.spawn(function()
    while State.alive and ScreenGui and ScreenGui.Parent do
        task.wait(1)
        if not State.alive then break end
        if State.authenticated and State.expires_at > 0 then
            local remaining = math.max(0, State.expires_at - serverNow())
            local col = timeColor(remaining)
            if HeaderTimeText and HeaderTimeText.Parent then HeaderTimeText.Text = fmtShort(remaining); HeaderTimeText.TextColor3 = col end
            if bannerTimeText and bannerTimeText.Parent then bannerTimeText.Text = fmtDuration(remaining); bannerTimeText.TextColor3 = col end
            if cardAccentLine and cardAccentLine.Parent then cardAccentLine.BackgroundColor3 = col end
            if progFill and progFill.Parent then
                progFill.Size = UDim2.new(math.clamp(remaining / math.max(1, State.initial_remaining), 0.02, 1), 0, 1, 0)
                progFill.BackgroundColor3 = col
            end
            if bannerExpText and bannerExpText.Parent then
                bannerExpText.Text = (remaining > 86400 * 3000) and "Expires: Never (Lifetime)" or ("Expires: " .. fmtDate(State.expires_at))
            end
            if State.active_tab == "Radar" then refreshTelemetryUI() end
            if State.expires_at <= serverNow() then killClient("Key expired"); return end
        end
    end
end)

-- ==========================================
-- AUTO-LOGIN ON BOOT
-- ==========================================
task.spawn(function()
    local saved = nil
    pcall(function()
        if isfile and isfile(Config.key_file) then
            saved = readfile(Config.key_file)
            if saved then saved = string.gsub(saved, "%s+", "") end
        end
    end)
    if saved and #saved >= 4 then
        loginStatus.Text = "Auto-authenticating saved key..."; loginStatus.TextColor3 = C.cyan
        local r = checkKey(saved)
        if not State.alive then return end
        if r.success then
            State.key = saved; State.expires_at = r.expires_at or 0
            onKeyValidated(r)
            return
        end
        if r.deleted or r.expired then pcall(function() if delfile then delfile(Config.key_file) end end) end
        loginInput.Text = saved
        if r.kicked then loginStatus.Text = "Suspended: " .. tostring(r.reason or "Contact admin"); loginStatus.TextColor3 = C.danger
        elseif r.paused then loginStatus.Text = "Paused by admin"; loginStatus.TextColor3 = C.warning
        elseif r.maintenance then loginStatus.Text = "Maintenance: " .. tostring(r.reason or "Try again later"); loginStatus.TextColor3 = C.warning
        elseif r.deviceLimit then loginStatus.Text = tostring(r.message); loginStatus.TextColor3 = C.danger
        else loginStatus.Text = "Ready to authenticate"; loginStatus.TextColor3 = C.text_sub end
    end
end)
