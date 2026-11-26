local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local Stats = game:GetService("Stats")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Drawing = Drawing

if not Drawing then warn("[Amethyst] Missing Drawing API"); return end
if not LocalPlayer then warn("[Amethyst] Not in-game"); return end

local CONFIG_FOLDER = "Amethyst_Configs"
pcall(function() if makefolder then makefolder(CONFIG_FOLDER) end end)
_G.AmethystSavedConfigs = _G.AmethystSavedConfigs or {}

local function gui_parent()
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then return cg end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local old = gui_parent():FindFirstChild("Amethyst_UI")
if old then old:Destroy() end
local old2 = gui_parent():FindFirstChild("RSilent_UI")
if old2 then old2:Destroy() end

if _G.AmethystCleanup then pcall(_G.AmethystCleanup) end
if _G.RSilentCleanup then pcall(_G.RSilentCleanup) end

if _G.AmethystDrawings then
    for _, d in pairs(_G.AmethystDrawings) do pcall(function() d:Remove() end) end
end
_G.AmethystDrawings = {}

local ScriptConnections = {}
local function trackConn(conn)
    table.insert(ScriptConnections, conn)
    return conn
end

local function unloadScript()
    if _G.AmethystCleanup then
        local fn = _G.AmethystCleanup
        _G.AmethystCleanup = nil
        pcall(fn)
    end
end

local function makeDrawing(kind)
    local d = Drawing.new(kind)
    table.insert(_G.AmethystDrawings, d)
    return d
end

-- ═══════════════════════════════════════════════════════════
-- THEME PALETTE (LUXURY LIQUID GLASS & AMETHYST ACCENT)
-- ═══════════════════════════════════════════════════════════
local U = {
    BG        = Color3.fromRGB(9, 12, 19),
    BG_GLASS  = Color3.fromRGB(13, 17, 27),
    SIDEBAR   = Color3.fromRGB(12, 16, 25),
    CARD      = Color3.fromRGB(17, 23, 35),
    CARD2     = Color3.fromRGB(22, 29, 44),
    CARD_HOV  = Color3.fromRGB(28, 38, 58),
    BORDER    = Color3.fromRGB(30, 42, 64),
    BORDER_HI = Color3.fromRGB(60, 90, 138),
    ACCENT    = Color3.fromRGB(150, 90, 255),
    ACCENT_H  = Color3.fromRGB(180, 125, 255),
    TEXT      = Color3.fromRGB(230, 238, 248),
    TEXT_DIM  = Color3.fromRGB(140, 152, 172),
    TEXT_MUTE = Color3.fromRGB(85, 96, 116),
    GOOD      = Color3.fromRGB(50, 225, 120),
    BAD       = Color3.fromRGB(235, 65, 65),
    AMBER     = Color3.fromRGB(245, 175, 45),
    SHEEN     = Color3.fromRGB(255, 255, 255),
}

-- ═══════════════════════════════════════════════════════════
-- CONFIGURATION
-- ═══════════════════════════════════════════════════════════
local Config = {
    UI = {
        ToggleKey = Enum.KeyCode.RightControl,
        WindowTransparency = 0.1,
        ShowMetrics = true,
    },
    SilentAim = {
        Enabled = false,
        TargetPart = "Head",
        HitChance = 100,
        FOV = 150,
        ShowFOV = true,
        FOVColor = Color3.fromRGB(150, 90, 255),
        WallCheck = true,
        TeamCheck = true,
    },
    AimMagnet = {
        Enabled = false,
        Distance = 15,        -- Default 15 studs
        MaxRange = 500,       -- Max range
        TeamCheck = true,      -- Team check
        NoWallCheck = false,  -- Ignore wall tắt mặc định (có wall check)
    },
    Watermark = {
        Enabled = true,
        ShowFPS = true,
        ShowPing = true,
        ShowTime = true,
    },
    ESP = {
        Enabled = false,
        ShowWatermark = true,
        ShowEspCount = true,
        ShowAimWarning = true,
        Boxes = false,
        BoxType = "Full Box",
        BoxThickness = 1.4,
        BoxWidthScale = 1.0,
        BoxHeightScale = 1.0,
        BoxFill = false,
        BoxFillColor = Color3.fromRGB(150, 90, 255),
        BoxFillTransparency = 0.75,
        Names = false,
        NameColor = Color3.fromRGB(225, 232, 242),
        NameSize = 11,
        Distance = false,
        DistanceColor = Color3.fromRGB(180, 190, 205),
        DistanceSize = 10,
        HealthBar = false,
        Skeleton = false,
        SkeletonColor = Color3.fromRGB(200, 210, 225),
        Tracers = false,
        TracerOrigin = "Bottom",
        Range = 2000,
        TeamCheck = true,
        WallCheck = false,
    },
    Chams = {
        Enabled = false,
        VisibleFill = Color3.fromRGB(50, 225, 120),
        InvisibleFill = Color3.fromRGB(235, 65, 65),
        FillTransparency = 0.5,
        WallCheck = true,
        TeamCheck = true,
    },
    WeaponMods = {
        NoRecoil      = false,
        NoSpread      = false,
        RapidFire     = false,
        RapidAttack   = false,
        NoMuzzleFlash = false,
        NoScope       = false,
        AntiKatana    = false,
        FastAim       = false,
        AimSpeed      = 300,
    },
    Teleport = {
        Mode = "Behind", -- "Behind" or "Above Head"
        Key  = Enum.KeyCode.T,
    },
    Tweaks = {
        AntiFlashbang  = false,
        Fullbright     = false,
        SmoothTextures = false,
    },
    Misc = {
        Bhop      = false,
        BhopSpeed = 32,
        Spinbot   = false,
        SpinSpeed = 720,
        SpinMode  = "Yaw Spin",
        Noclip    = false,
    },
    ThirdPerson = {
        Enabled     = false,
        Keybind     = nil,
        ShowReplica = false,
        RayCheck    = false,
        X           = 3,
        Y           = 2,
        Z           = 6,
    },
    Ragebot = {
        Enabled                    = false,
        Keybind                    = nil,
        Stability                  = 0.15,
        ShootFrames                = 1,
        PrioritizeHackers          = false,
        UsePrimary                 = true,
        UseSecondary               = true,
        UseMelee                   = true,
        OnEmpty                    = "SwapOrReload", -- "SwapOrReload", "Reload", "Swap"
        EvasionMode                = "Random",       -- "Random", "ProjectileBreaker", "Translocate", "Off"
        AnchorFromCharacter        = false,
        BaseRadius                 = 100,
        RadiusRandomFactor         = 0.5,
        TranslocateOffset          = -5,
        PBRepositionInterval       = 0.3,
        PBDepthForwardMin          = 0,
        PBDepthForwardMax          = 4,
        PBDepthForwardFrequency    = 5,
        PBDepthUpMin               = 0,
        PBDepthUpMax               = 5.5,
        PBDepthUpFrequency         = 5,
        PBFallbackAnchorFromChar   = false,
        PBFallbackBaseRadius       = 100,
        PBFallbackRadiusRandFactor = 0.5,
    },
    Hitsound = {
        Enabled          = false,
        SoundEnabled     = true,
        DisableGameSound = false,
        HeadSound        = "Neverlose",
        BodySound        = "Hitmarker",
        CustomHeadSound  = "",
        CustomBodySound  = "",
        HeadVolume       = 1.0,
        HeadPitch        = 1.0,
        BodyVolume       = 1.0,
        BodyPitch        = 1.0,
        NotifyEnabled    = false,
        NotifyText       = "Hit %DNAME% (%NAME%) for %DMG% in %PART%",
        ChamsEnabled     = false,
        ChamsColor       = Color3.fromRGB(255, 0, 0),
        ChamsTransparency= 0,
        ChamsDuration    = 0.8,
        ChamsMaterial    = "Ghost",
        HitFlashEnabled  = false,
        HitFlashColor    = Color3.fromRGB(90, 170, 255),
        HitFlashDuration = 1.35,
    },
    IdentitySpoofer = {
        NameEnabled          = false,
        Name                 = "Nosniy",
        DisplayNameEnabled   = false,
        DisplayName          = "Nosniy",
        AvatarEnabled        = false,
        AvatarUserId         = "20349956",
        PingEnabled          = false,
        PingMode             = "Low", -- "Low" (150-160ms), "Medium" (60-75ms), "High" (17-25ms)
        KeysEnabled          = false,
        Keys                 = 999,
        EventCurrencyEnabled = false,
        EventCurrency        = 9999,
        WinstreakEnabled     = false,
        Winstreak            = 999,
        LevelEnabled         = false,
        Level                = 999,
        CasualWinsEnabled    = false,
        CasualWins           = 99999,
        RankedWinsEnabled    = false,
        RankedWins           = 9999,
        CasualWinPctEnabled  = false,
        CasualWinPct         = 100,
        RankedWinPctEnabled  = false,
        RankedWinPct         = 100,
        RankedEloEnabled     = false,
        RankedElo            = 3600,
        LeaderboardRankEnabled = false,
        LeaderboardRank      = 1,
        FavoriteMapEnabled   = false,
        FavoriteMap          = "Arena",
        NametagStatusEnabled = false,
        NametagStatus        = "Prime",
        Influencer           = false,
        RobloxEmployee       = false,
        NosniyTeam           = false,
    },
    IdentitySpooferOthers = {
        NameEnabled          = false,
        Name                 = "",
        DisplayNameEnabled   = false,
        DisplayName          = "",
        AvatarEnabled        = false,
        AvatarUserId         = "",
        WinstreakEnabled     = false,
        Winstreak            = 0,
        LevelEnabled         = false,
        Level                = 0,
        CasualWinsEnabled    = false,
        CasualWins           = 0,
        RankedWinsEnabled    = false,
        RankedWins           = 0,
        CasualWinPctEnabled  = false,
        CasualWinPct         = 0,
        RankedWinPctEnabled  = false,
        RankedWinPct         = 0,
        RankedEloEnabled     = false,
        RankedElo            = 0,
        LeaderboardRankEnabled = false,
        LeaderboardRank      = 200,
        FavoriteMapEnabled   = false,
        FavoriteMap          = "",
        NametagStatusEnabled = false,
        NametagStatus        = "Prime",
        Influencer           = false,
        RobloxEmployee       = false,
        NosniyTeam           = false,
    },
}

-- ═══════════════════════════════════════════════════════════
-- CONFIG SERIALIZATION & DISK STORAGE
-- ═══════════════════════════════════════════════════════════
local function isColor(v)
    local ok, t = pcall(function() return typeof(v) end)
    return ok and t == "Color3"
end

local function serializeConfig(cfg)
    local out = {}
    for section, values in pairs(cfg) do
        out[section] = {}
        for k, v in pairs(values) do
            if isColor(v) then
                out[section][k] = {_c = true, r = v.R, g = v.G, b = v.B}
            elseif typeof(v) == "EnumItem" then
                out[section][k] = {_e = tostring(v)}
            else
                out[section][k] = v
            end
        end
    end
    return out
end

local function applySerialized(data)
    if type(data) ~= "table" then return false end
    for section, values in pairs(data) do
        if Config[section] and type(values) == "table" then
            for k, v in pairs(values) do
                if type(v) == "table" and v._c then
                    Config[section][k] = Color3.new(v.r, v.g, v.b)
                elseif type(v) == "table" and v._e then
                    local enumName = tostring(v._e):match("%.([^.]+)$")
                    if enumName and Enum.KeyCode[enumName] then
                        Config[section][k] = Enum.KeyCode[enumName]
                    end
                else
                    Config[section][k] = v
                end
            end
        end
    end
    return true
end

local function listConfigs()
    local out = {}
    if listfiles then
        local ok, files = pcall(listfiles, CONFIG_FOLDER)
        if ok and files then
            for _, f in ipairs(files) do
                local name = tostring(f):match("([^/\\]+)%.json$")
                if name then table.insert(out, name) end
            end
        end
    end
    for k in pairs(_G.AmethystSavedConfigs) do
        local found = false
        for _, n in ipairs(out) do if n == k then found = true; break end end
        if not found then table.insert(out, k) end
    end
    table.sort(out)
    return out
end

local function saveConfigToDisk(name)
    if not name or name == "" then return false end
    local data = serializeConfig(Config)
    local encoded
    local ok = pcall(function() encoded = HttpService:JSONEncode(data) end)
    if not ok then return false end
    _G.AmethystSavedConfigs[name] = encoded
    if writefile then
        pcall(writefile, CONFIG_FOLDER .. "/" .. name .. ".json", encoded)
    end
    return true
end

local function loadConfigFromDisk(name)
    if not name or name == "" then return false end
    local content
    if isfile then
        pcall(function()
            if isfile(CONFIG_FOLDER .. "/" .. name .. ".json") then
                content = readfile(CONFIG_FOLDER .. "/" .. name .. ".json")
            end
        end)
    end
    if not content and _G.AmethystSavedConfigs[name] then
        content = _G.AmethystSavedConfigs[name]
    end
    if not content then return false end
    local ok, data = pcall(function() return HttpService:JSONDecode(content) end)
    if not ok or type(data) ~= "table" then return false end
    return applySerialized(data)
end

local function deleteConfigFromDisk(name)
    if not name or name == "" then return false end
    _G.AmethystSavedConfigs[name] = nil
    if isfile and delfile then
        pcall(function()
            local path = CONFIG_FOLDER .. "/" .. name .. ".json"
            if isfile(path) then delfile(path) end
        end)
    end
    return true
end

-- ═══════════════════════════════════════════════════════════
-- RAYCASTING & WALL CHECK
-- ═══════════════════════════════════════════════════════════
local isInternalRaycast = false

local function isEnemy(p)
    if LocalPlayer.Team and p.Team then
        return p.Team ~= LocalPlayer.Team
    end
    return true
end

local SharedRaycastParams = RaycastParams.new()
SharedRaycastParams.IgnoreWater = true
pcall(function() SharedRaycastParams.FilterType = Enum.RaycastFilterType.Exclude end)

local VisCache = {}
local function isPositionVisible(origin, targetPos, targetChar)
    local now = os.clock()
    if targetChar and VisCache[targetChar] and (now - VisCache[targetChar].time < 0.04) then
        return VisCache[targetChar].vis
    end
    local dir = targetPos - origin
    if dir.Magnitude < 0.1 then return true end
    local filterList = { Camera }
    if LocalPlayer.Character then table.insert(filterList, LocalPlayer.Character) end
    if targetChar then table.insert(filterList, targetChar) end
    SharedRaycastParams.FilterDescendantsInstances = filterList

    local curOrigin, curDir = origin, dir
    isInternalRaycast = true
    local isVis = false
    for _ = 1, 4 do
        if curDir.Magnitude <= 0.1 then isVis = true; break end
        local res = workspace:Raycast(curOrigin, curDir, SharedRaycastParams)
        if not res then isVis = true; break end
        local hit = res.Instance
        if not hit then isVis = true; break end
        if targetChar and (hit:IsDescendantOf(targetChar) or hit == targetChar) then isVis = true; break end
        if (not hit.CanCollide) or hit.Transparency >= 0.7 or hit:IsA("Accessory") or hit:IsA("Tool") then
            table.insert(filterList, hit)
            SharedRaycastParams.FilterDescendantsInstances = filterList
            curOrigin = res.Position + dir.Unit * 0.15
            curDir = targetPos - curOrigin
        else
            isVis = false
            break
        end
    end
    isInternalRaycast = false
    if targetChar then
        VisCache[targetChar] = { vis = isVis, time = now }
    end
    return isVis
end

-- ═══════════════════════════════════════════════════════════
-- SILENT AIM (PERMANENTLY SCREEN-CENTERED FOV, NOT FOLLOWING MOUSE)
-- ═══════════════════════════════════════════════════════════
local CurrentSilentTarget = nil
local lastSilentCheck = 0
local lastSilentRoll = 0
local silentRollOk = true

local function updateSilentAimTarget()
    if not Config.SilentAim.Enabled then
        CurrentSilentTarget = nil
        return nil
    end
    local now = os.clock()
    if now - lastSilentCheck < 0.033 then return CurrentSilentTarget end
    lastSilentCheck = now
    if now - lastSilentRoll > 1.0 then
        lastSilentRoll = now
        silentRollOk = (math.random(1, 100) <= Config.SilentAim.HitChance)
    end
    if not silentRollOk then CurrentSilentTarget = nil; return nil end

    local vp = Camera.ViewportSize
    local screenCenter = Vector2.new(vp.X / 2, vp.Y / 2)
    local bestPart, bestDist = nil, Config.SilentAim.FOV
    local camPos = Camera.CFrame.Position

    for _, p in ipairs(Players:GetPlayers()) do
        if p == LocalPlayer then continue end
        local char = p.Character
        if not char then continue end
        if Config.SilentAim.TeamCheck and not isEnemy(p) then continue end
        if Config.WeaponMods and Config.WeaponMods.AntiKatana and RivalsCore and RivalsCore.AntiKatana and RivalsCore.AntiKatana.IsPlayerDeflecting(p, camPos) then
            continue
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then continue end

        local chosenPart
        if Config.SilentAim.TargetPart == "Random" then
            local cands = {"Head", "UpperTorso", "HumanoidRootPart", "Torso"}
            for _, b in ipairs(cands) do
                local pt = char:FindFirstChild(b)
                if pt then chosenPart = pt; break end
            end
        else
            chosenPart = char:FindFirstChild(Config.SilentAim.TargetPart)
        end
        if not chosenPart then chosenPart = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart") end
        if not chosenPart then continue end

        local sp, onScreen = Camera:WorldToViewportPoint(chosenPart.Position)
        if not onScreen then continue end
        local dist = (Vector2.new(sp.X, sp.Y) - screenCenter).Magnitude
        if dist <= bestDist then
            local canHit = true
            if Config.SilentAim.WallCheck then
                canHit = isPositionVisible(camPos, chosenPart.Position, char)
            end
            if canHit then
                bestDist = dist
                bestPart = chosenPart
            end
        end
    end
    CurrentSilentTarget = bestPart
    return bestPart
end

pcall(function()
    local hook_fn = hookmetamethod or hookfunction
    local check_caller = checkcaller or function() return false end
    local get_namecall = getnamecallmethod or get_namecall_method
    if not hook_fn then return end
    local oldNamecall
    oldNamecall = hook_fn(game, "__namecall", newcclosure(function(self, ...)
        if isInternalRaycast then return oldNamecall(self, ...) end
        local method = get_namecall()
        if (method == "Raycast" or method == "raycast") and (self == workspace or self == game:GetService("Workspace")) then
            if check_caller() then return oldNamecall(self, ...) end
            local args = {...}
            local origin, origDir = args[1], args[2]
            if typeof(origin) ~= "Vector3" or typeof(origDir) ~= "Vector3" then
                return oldNamecall(self, ...)
            end

            if Config.SilentAim and Config.SilentAim.Enabled and CurrentSilentTarget and CurrentSilentTarget.Parent then
                args[2] = (CurrentSilentTarget.Position - origin).Unit * origDir.Magnitude
                return oldNamecall(self, unpack(args))
            end
        end
        return oldNamecall(self, ...)
    end))
end)

local SilentFOVCircle = makeDrawing("Circle")
SilentFOVCircle.NumSides = 64
SilentFOVCircle.Filled = false
SilentFOVCircle.Thickness = 1.2
SilentFOVCircle.Transparency = 0.85
SilentFOVCircle.Visible = false

local function renderSilentFOV()
    if Config.SilentAim.Enabled and Config.SilentAim.ShowFOV then
        local vp = Camera.ViewportSize
        SilentFOVCircle.Position = Vector2.new(vp.X / 2, vp.Y / 2)
        SilentFOVCircle.Radius = Config.SilentAim.FOV
        SilentFOVCircle.Color = Config.SilentAim.FOVColor
        SilentFOVCircle.Visible = true
    else
        SilentFOVCircle.Visible = false
    end
end

-- ═══════════════════════════════════════════════════════════
-- AIM MAGNET (PURGED: ONLY DISTANCE, RANGE, TEAM CHECK, WALL CHECK)
-- ═══════════════════════════════════════════════════════════
local PullTarget = nil
local PullState = nil

local function cleanupPullState()
    if not PullState then return end
    if PullState.hrp and PullState.hrp.Parent then
        pcall(function()
            PullState.hrp.Anchored = PullState.originalAnchored or false
            PullState.hrp.AssemblyLinearVelocity = Vector3.zero
            PullState.hrp.AssemblyAngularVelocity = Vector3.zero
        end)
    end
    PullState = nil
    PullTarget = nil
end

local function findPullTarget()
    local camPos = Camera.CFrame.Position
    local vp = Camera.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local best, bestScore = nil, math.huge

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        local char = plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not (char and hum and root and hum.Health > 0) then continue end
        if Config.AimMagnet.TeamCheck and plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then continue end

        local dist = (root.Position - camPos).Magnitude
        if dist > Config.AimMagnet.MaxRange then continue end

        local sp, onScreen = Camera:WorldToViewportPoint(root.Position)
        if not onScreen then continue end
        local dCenter = (Vector2.new(sp.X, sp.Y) - center).Magnitude

        if not Config.AimMagnet.NoWallCheck then
            if not isPositionVisible(camPos, root.Position, char) then continue end
        end

        if dCenter < bestScore then
            bestScore = dCenter
            best = {plr = plr, char = char, hum = hum, root = root, dist = dist}
        end
    end
    return best
end

local function initPull(target)
    PullTarget = target.plr
    PullState = {
        hrp = target.root,
        char = target.char,
        originalAnchored = target.root.Anchored,
    }
end

local function updateAimPull()
    if not Config.AimMagnet.Enabled then
        if PullState then cleanupPullState() end
        return
    end

    if PullTarget then
        local char = PullTarget.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local camPos = Camera.CFrame.Position
        local invalid = false
        if not (char and hum and hum.Health > 0 and root and root.Parent) then
            invalid = true
        elseif Config.AimMagnet.TeamCheck and PullTarget.Team and LocalPlayer.Team and PullTarget.Team == LocalPlayer.Team then
            invalid = true
        elseif (root.Position - camPos).Magnitude > Config.AimMagnet.MaxRange * 1.5 then
            invalid = true
        elseif not Config.AimMagnet.NoWallCheck and not isPositionVisible(camPos, root.Position, char) then
            invalid = true
        end
        if invalid then cleanupPullState() end
    end

    if not PullTarget then
        local t = findPullTarget()
        if t then initPull(t) end
    end

    if not PullTarget or not PullState then return end

    local camPos = Camera.CFrame.Position
    local targetPos = camPos + Camera.CFrame.LookVector * (Config.AimMagnet.Distance or 15)
    local targetCF = CFrame.new(targetPos, camPos)
    local root = PullState.hrp
    if not (root and root.Parent) then cleanupPullState(); return end

    pcall(function()
        root.CFrame = targetCF
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        local vel = root:FindFirstChild("Velocity")
        if vel then vel.Velocity = Vector3.zero end
    end)
end

-- ═══════════════════════════════════════════════════════════
-- SKELETON RIG & CHAMS BONES
-- ═══════════════════════════════════════════════════════════
local bones = {
    {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"}
}

local CHAM_BONES = {
    "Head", "HumanoidRootPart",
    "UpperTorso", "LowerTorso", "Torso",
    "LeftUpperArm", "LeftLowerArm", "LeftHand", "Left Arm",
    "RightUpperArm", "RightLowerArm", "RightHand", "Right Arm",
    "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "Left Leg",
    "RightUpperLeg", "RightLowerLeg", "RightFoot", "Right Leg"
}

local function worldToScreen(v3)
    local p, on = Camera:WorldToViewportPoint(v3)
    if not on or p.Z <= 0 then return Vector2.new(), false end
    return Vector2.new(p.X, p.Y), true
end

local function healthColor(ratio)
    local r, g
    if ratio < 0.5 then
        r = 1.0; g = ratio * 2.0
    else
        r = (1.0 - ratio) * 2.0; g = 1.0
    end
    return Color3.fromRGB(math.floor(r * 255), math.floor(g * 255), 40)
end

local function computeBox(char, root, head, dist)
    local wScale = (Config.ESP and Config.ESP.BoxWidthScale) or 1.0
    local hScale = (Config.ESP and Config.ESP.BoxHeightScale) or 1.0

    local headPos = head and head.Position or (root.Position + Vector3.new(0, 1.5, 0))
    local rootPos = root.Position

    local topWorld = headPos + Vector3.new(0, 0.85 * hScale, 0)
    local botWorld = rootPos - Vector3.new(0, 3.0 * hScale, 0)

    local sTop, okTop = worldToScreen(topWorld)
    local sBot, okBot = worldToScreen(botWorld)
    local sCenter, okCenter = worldToScreen(rootPos)

    if not (okTop and okBot) then
        if okCenter then
            local fov = Camera.FieldOfView
            local bh = math.clamp((1050 / math.max(dist, 1)) * (70 / math.max(fov, 1)) * hScale, 12, 1200)
            local bw = bh * 0.62 * wScale
            return sCenter.X - bw / 2, sCenter.Y - bh / 2, bw, bh, true
        end
        return 0, 0, 0, 0, false
    end

    local bh = math.abs(sBot.Y - sTop.Y)
    if bh < 10 then
        local fov = Camera.FieldOfView
        bh = math.clamp((1050 / math.max(dist, 1)) * (70 / math.max(fov, 1)) * hScale, 12, 1200)
    end
    local bw = math.max(bh * 0.62 * wScale, 8)
    local x = (sCenter.X or sTop.X) - bw / 2
    local y = math.min(sTop.Y, sBot.Y)
    return x, y, bw, bh, true
end

local function drawCornerBox(lines, TL, TR, BL, BR, size, color, thickness)
    local s = size
    lines[1].From = TL; lines[1].To = TL + Vector2.new(s, 0); lines[1].Color = color; lines[1].Thickness = thickness; lines[1].Visible = true
    lines[2].From = TL; lines[2].To = TL + Vector2.new(0, s); lines[2].Color = color; lines[2].Thickness = thickness; lines[2].Visible = true
    lines[3].From = TR; lines[3].To = TR - Vector2.new(s, 0); lines[3].Color = color; lines[3].Thickness = thickness; lines[3].Visible = true
    lines[4].From = TR; lines[4].To = TR + Vector2.new(0, s); lines[4].Color = color; lines[4].Thickness = thickness; lines[4].Visible = true
    lines[5].From = BL; lines[5].To = BL + Vector2.new(s, 0); lines[5].Color = color; lines[5].Thickness = thickness; lines[5].Visible = true
    lines[6].From = BL; lines[6].To = BL - Vector2.new(0, s); lines[6].Color = color; lines[6].Thickness = thickness; lines[6].Visible = true
    lines[7].From = BR; lines[7].To = BR - Vector2.new(s, 0); lines[7].Color = color; lines[7].Thickness = thickness; lines[7].Visible = true
    lines[8].From = BR; lines[8].To = BR - Vector2.new(0, s); lines[8].Color = color; lines[8].Thickness = thickness; lines[8].Visible = true
end

-- ═══════════════════════════════════════════════════════════
-- ESP DRAWINGS CACHE
-- ═══════════════════════════════════════════════════════════
local ESPCache = {}
local ChamsCache = {}

local function makeESP(plr)
    if ESPCache[plr] then return ESPCache[plr] end
    local d = {}
    d.Box = makeDrawing("Square"); d.Box.Filled = false
    d.BoxFill = makeDrawing("Square"); d.BoxFill.Thickness = 0; d.BoxFill.Filled = true
    d.Corner = {}
    for i = 1, 8 do
        local l = makeDrawing("Line"); l.Thickness = 1.4; table.insert(d.Corner, l)
    end
    d.Tracer = makeDrawing("Line"); d.Tracer.Thickness = 1.3
    d.Name = makeDrawing("Text"); d.Name.Center = true; d.Name.Outline = true
    d.Distance = makeDrawing("Text"); d.Distance.Center = true; d.Distance.Outline = true
    d.HealthBack = makeDrawing("Line"); d.HealthBack.Thickness = 3; d.HealthBack.Color = Color3.fromRGB(30, 35, 45)
    d.HealthFront = makeDrawing("Line"); d.HealthFront.Thickness = 3
    d.Skeleton = {}
    for i = 1, #bones do
        local l = makeDrawing("Line"); l.Thickness = 1.3; table.insert(d.Skeleton, l)
    end
    ESPCache[plr] = d
    return d
end

local function clearESP(plr)
    local d = ESPCache[plr]
    if not d then return end
    for _, obj in pairs(d) do
        if type(obj) == "table" then
            for _, x in pairs(obj) do
                if x and x.Visible ~= nil then x.Visible = false end
            end
        elseif obj and obj.Visible ~= nil then
            obj.Visible = false
        end
    end
end

-- ═══════════════════════════════════════════════════════════
-- CHAMS
-- ═══════════════════════════════════════════════════════════
local function isBoneVisible(camPos, part, targetChar)
    if not part or not part.Parent then return false end
    if isPositionVisible(camPos, part.Position, targetChar) then return true end
    local sz = part.Size * 0.45
    local cf = part.CFrame
    local testPoints = {
        cf.Position + cf.RightVector * sz.X,
        cf.Position - cf.RightVector * sz.X,
        cf.Position + cf.UpVector * sz.Y,
        cf.Position - cf.UpVector * sz.Y,
        cf.Position + cf.LookVector * sz.Z,
        cf.Position - cf.LookVector * sz.Z,
    }
    for _, pt in ipairs(testPoints) do
        if isPositionVisible(camPos, pt, targetChar) then return true end
    end
    return false
end

local function clearChams(plr)
    local existing = ChamsCache[plr]
    if not existing then return end
    if type(existing) == "table" then
        for _, h in pairs(existing) do pcall(function() h:Destroy() end) end
    else
        pcall(function() existing:Destroy() end)
    end
    ChamsCache[plr] = nil
end

local function applyChams(plr, char)
    local c = Config.Chams
    if not c.Enabled or not char or not char.Parent then
        clearChams(plr)
        return
    end

    if c.TeamCheck and LocalPlayer.Team and plr.Team and plr.Team == LocalPlayer.Team then
        clearChams(plr)
        return
    end

    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then
        clearChams(plr)
        return
    end

    local camPos = Camera.CFrame.Position
    local parts = ChamsCache[plr]
    if type(parts) ~= "table" then
        if parts and parts.Destroy then pcall(function() parts:Destroy() end) end
        parts = {}
        ChamsCache[plr] = parts
    end

    for _, boneName in ipairs(CHAM_BONES) do
        local part = char:FindFirstChild(boneName)
        if part and part:IsA("BasePart") and boneName ~= "HumanoidRootPart" then
            local isVis = true
            if c.WallCheck then
                isVis = isBoneVisible(camPos, part, char)
            end

            local h = parts[part]
            if not h or not h.Parent then
                if h and h.Destroy then pcall(function() h:Destroy() end) end
                h = Instance.new("Highlight")
                h.Adornee = part
                h.Parent = char
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                parts[part] = h
            end

            local col = isVis and c.VisibleFill or c.InvisibleFill
            h.FillColor = col
            h.OutlineColor = col
            h.FillTransparency = c.FillTransparency
            h.OutlineTransparency = 1
        end
    end
end

-- ═══════════════════════════════════════════════════════════
-- AIM WARNING & WATERMARK
-- ═══════════════════════════════════════════════════════════
local AimWarningText = makeDrawing("Text")
AimWarningText.Size = 16
AimWarningText.Center = true
AimWarningText.Outline = true
AimWarningText.Color = Color3.fromRGB(255, 50, 50)
AimWarningText.Text = "▲ ENEMY AIMING AT YOU!"
AimWarningText.Visible = false

local AimWarningHeadCircles = {}
local function getAimCircle(plr)
    local c = AimWarningHeadCircles[plr]
    if not c then
        c = makeDrawing("Circle")
        c.Radius = 18
        c.Thickness = 2
        c.Filled = false
        c.Color = Color3.fromRGB(255, 45, 45)
        c.Visible = false
        AimWarningHeadCircles[plr] = c
    end
    return c
end

local function updateAimWarning()
    if not (Config.ESP.Enabled and Config.ESP.ShowAimWarning) then
        AimWarningText.Visible = false
        for _, c in pairs(AimWarningHeadCircles) do c.Visible = false end
        return
    end

    local myChar = LocalPlayer.Character
    local myHead = myChar and myChar:FindFirstChild("Head")
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not (myChar and (myHead or myRoot)) then
        AimWarningText.Visible = false
        for _, c in pairs(AimWarningHeadCircles) do c.Visible = false end
        return
    end

    local myTargetPos = myHead and myHead.Position or myRoot.Position
    local vp = Camera.ViewportSize
    AimWarningText.Position = Vector2.new(math.floor(vp.X / 2), math.floor(vp.Y * 0.32))

    local someoneAiming = false

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        local char = plr.Character
        local head = char and char:FindFirstChild("Head")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local isAiming = false

        if char and head and hum and hum.Health > 0 then
            local isTeam = (Config.ESP.TeamCheck and plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team)
            if not isTeam then
                local toMe = myTargetPos - head.Position
                local dist = toMe.Magnitude
                if dist > 1 and dist < 2000 then
                    local dir = toMe.Unit
                    local enemyLook = head.CFrame.LookVector
                    local dot = enemyLook:Dot(dir)
                    if dot > 0.965 then
                        if isPositionVisible(head.Position, myTargetPos, myChar) then
                            isAiming = true
                            someoneAiming = true
                        end
                    end
                end
            end
        end

        local circle = getAimCircle(plr)
        if isAiming and head then
            local headScrn, onScrn = worldToScreen(head.Position)
            if onScrn then
                circle.Position = headScrn
                circle.Radius = 18
                circle.Visible = true
            else
                circle.Visible = false
            end
        else
            circle.Visible = false
        end
    end

    AimWarningText.Visible = someoneAiming
end

-- ═══════════════════════════════════════════════════════════
-- AMETHYST WATERMARK — MODULAR MULTI-SEGMENT HUD
-- 3 drawing layers: BG glass pill | LED accent top bar | Text row
-- ═══════════════════════════════════════════════════════════
local WatermarkBg     = makeDrawing("Square")
WatermarkBg.Filled = true
WatermarkBg.Transparency = 0.72
WatermarkBg.Color = Color3.fromRGB(8, 11, 20)
WatermarkBg.Visible = false

local WatermarkGlass  = makeDrawing("Square")   -- inner glass sheen layer
WatermarkGlass.Filled = true
WatermarkGlass.Transparency = 0.90
WatermarkGlass.Color = Color3.fromRGB(255, 255, 255)
WatermarkGlass.Visible = false

local WatermarkBorder = makeDrawing("Square")
WatermarkBorder.Filled = false
WatermarkBorder.Thickness = 1
WatermarkBorder.Transparency = 0.4
WatermarkBorder.Color = Color3.fromRGB(80, 110, 160)
WatermarkBorder.Visible = false

local WatermarkBar    = makeDrawing("Square")   -- LED accent top-fill bar
WatermarkBar.Filled = true
WatermarkBar.Transparency = 0
WatermarkBar.Color = Color3.fromRGB(150, 90, 255)
WatermarkBar.Visible = false

-- Individual text segments for per-segment coloring
local WmTxtBrand  = makeDrawing("Text")   -- "AMETHYST"
WmTxtBrand.Size = 12; WmTxtBrand.Outline = true
WmTxtBrand.Color = Color3.fromRGB(220, 200, 255); WmTxtBrand.Visible = false

local WmTxtSep1   = makeDrawing("Text")   -- " | "
WmTxtSep1.Size = 11; WmTxtSep1.Outline = false
WmTxtSep1.Color = Color3.fromRGB(55, 70, 100); WmTxtSep1.Visible = false

local WmTxtFps    = makeDrawing("Text")   -- "000 FPS"
WmTxtFps.Size = 11; WmTxtFps.Outline = true
WmTxtFps.Color = Color3.fromRGB(230, 238, 248); WmTxtFps.Visible = false

local WmTxtSep2   = makeDrawing("Text")   -- " | "
WmTxtSep2.Size = 11; WmTxtSep2.Outline = false
WmTxtSep2.Color = Color3.fromRGB(55, 70, 100); WmTxtSep2.Visible = false

local WmTxtPing   = makeDrawing("Text")   -- "000ms"
WmTxtPing.Size = 11; WmTxtPing.Outline = true
WmTxtPing.Color = Color3.fromRGB(50, 225, 120); WmTxtPing.Visible = false

local WmTxtSep3   = makeDrawing("Text")   -- " | "
WmTxtSep3.Size = 11; WmTxtSep3.Outline = false
WmTxtSep3.Color = Color3.fromRGB(55, 70, 100); WmTxtSep3.Visible = false

local WmTxtTime   = makeDrawing("Text")   -- "HH:MM"
WmTxtTime.Size = 11; WmTxtTime.Outline = false
WmTxtTime.Color = Color3.fromRGB(140, 152, 172); WmTxtTime.Visible = false

local lastFpsUpdate = 0
local frameCount = 0
local currentFps = 60
local currentPing = 30
local MetricsLbl = nil

-- Segment widths (pre-measured in pixels at size 11, monospace estimate)
local SEG_CHAR_W = 6.5   -- px per character, Roblox Drawing "Text" proportional approx
local SEG_BRAND_W = 8 * 7.0   -- "AMETHYST"
local SEG_SEP_W  = 3 * SEG_CHAR_W  -- " | "
local WM_H = 22
local WM_X, WM_Y = 16, 12
local WM_PAD_X = 10

local function updateWatermarkAndMetrics(dt)
    frameCount = frameCount + 1
    local now = os.clock()
    if now - lastFpsUpdate >= 0.5 then
        currentFps = math.floor(frameCount / (now - lastFpsUpdate))
        frameCount = 0
        lastFpsUpdate = now
        pcall(function()
            local pingItem = Stats.Network.ServerStatsItem["Data Ping"]
            if pingItem then
                currentPing = math.floor(tonumber(pingItem:GetValueString():match("%d+")) or 30)
            end
        end)
        if MetricsLbl then
            MetricsLbl.Text = string.format("%d FPS · %dms", currentFps, currentPing)
        end
    end

    local wmEnabled = (Config.Watermark and Config.Watermark.Enabled) or (Config.ESP and Config.ESP.ShowWatermark)
    if wmEnabled then
        -- Dynamic ping color
        local pingCol = (currentPing < 60 and Color3.fromRGB(50, 225, 120))
                     or (currentPing < 110 and Color3.fromRGB(245, 175, 45))
                     or Color3.fromRGB(235, 65, 65)

        -- Accent bar color (ping-reactive)
        local barCol  = (currentPing < 60 and Color3.fromRGB(90, 200, 255))
                     or (currentPing < 110 and Color3.fromRGB(220, 160, 50))
                     or Color3.fromRGB(220, 60, 60)

        -- Build segment strings
        local fpsStr  = string.format("%d FPS", currentFps)
        local pingStr = string.format("%dms", currentPing)
        local timeStr = ""
        if Config.Watermark and Config.Watermark.ShowTime then
            local lt = os.date("*t")
            timeStr = string.format("%02d:%02d", lt.hour, lt.min)
        end

        local sepStr  = "  |  "

        -- Calculate widths
        local w_brand = #"AMETHYST" * 7.1
        local w_sep   = #sepStr * 5.5
        local w_fps   = #fpsStr * 6.5
        local w_ping  = #pingStr * 6.5
        local w_time  = #timeStr * 6.5

        local totalW = WM_PAD_X + w_brand + w_sep + w_fps + w_sep + w_ping
        if timeStr ~= "" then
            totalW = totalW + w_sep + w_time
        end
        totalW = totalW + WM_PAD_X

        -- Background pill
        WatermarkBg.Position = Vector2.new(WM_X, WM_Y)
        WatermarkBg.Size = Vector2.new(totalW, WM_H)
        WatermarkBg.Visible = true

        -- Top glass sheen strip
        WatermarkGlass.Position = Vector2.new(WM_X, WM_Y)
        WatermarkGlass.Size = Vector2.new(totalW, 1)
        WatermarkGlass.Visible = true

        -- Border
        WatermarkBorder.Position = Vector2.new(WM_X, WM_Y)
        WatermarkBorder.Size = Vector2.new(totalW, WM_H)
        WatermarkBorder.Visible = true

        -- LED accent bar: 2px height, full width, sits at BOTTOM of pill
        WatermarkBar.Position = Vector2.new(WM_X, WM_Y + WM_H - 2)
        WatermarkBar.Size = Vector2.new(totalW, 2)
        WatermarkBar.Color = barCol
        WatermarkBar.Visible = true

        -- Text baseline (vertically centered in pill)
        local ty = WM_Y + (WM_H - 2) / 2 - 7  -- approx 14px text height / 2

        local cx = WM_X + WM_PAD_X

        WmTxtBrand.Position = Vector2.new(cx, ty); WmTxtBrand.Text = "AMETHYST"; WmTxtBrand.Visible = true
        cx = cx + w_brand

        WmTxtSep1.Position = Vector2.new(cx, ty); WmTxtSep1.Text = sepStr; WmTxtSep1.Visible = true
        cx = cx + w_sep

        WmTxtFps.Position = Vector2.new(cx, ty); WmTxtFps.Text = fpsStr; WmTxtFps.Visible = true
        cx = cx + w_fps

        WmTxtSep2.Position = Vector2.new(cx, ty); WmTxtSep2.Text = sepStr; WmTxtSep2.Visible = true
        cx = cx + w_sep

        WmTxtPing.Color = pingCol
        WmTxtPing.Position = Vector2.new(cx, ty); WmTxtPing.Text = pingStr; WmTxtPing.Visible = true
        cx = cx + w_ping

        if timeStr ~= "" then
            WmTxtSep3.Position = Vector2.new(cx, ty); WmTxtSep3.Text = sepStr; WmTxtSep3.Visible = true
            cx = cx + w_sep
            WmTxtTime.Position = Vector2.new(cx, ty); WmTxtTime.Text = timeStr; WmTxtTime.Visible = true
        else
            WmTxtSep3.Visible = false
            WmTxtTime.Visible = false
        end
    else
        WatermarkBg.Visible = false
        WatermarkGlass.Visible = false
        WatermarkBorder.Visible = false
        WatermarkBar.Visible = false
        WmTxtBrand.Visible = false
        WmTxtSep1.Visible = false
        WmTxtFps.Visible = false
        WmTxtSep2.Visible = false
        WmTxtPing.Visible = false
        WmTxtSep3.Visible = false
        WmTxtTime.Visible = false
    end
end


-- ═══════════════════════════════════════════════════════════
-- SCREEN GUI & NOTIFICATION SYSTEM
-- ═══════════════════════════════════════════════════════════
local ParentGui = Instance.new("ScreenGui")
ParentGui.Name = "Amethyst_UI"
ParentGui.ResetOnSpawn = false
ParentGui.IgnoreGuiInset = true
ParentGui.DisplayOrder = 9999
ParentGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ParentGui.Parent = gui_parent()

local function corner(parent, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 6); c.Parent = parent
    return c
end

local function stroke(parent, col, th)
    local s = Instance.new("UIStroke"); s.Color = col or U.BORDER; s.Thickness = th or 1; s.Parent = parent
    return s
end

-- Frosted Glass Enemy Count Widget
local EspCountGui = Instance.new("Frame")
EspCountGui.Name = "Amethyst_EspCount"
EspCountGui.BackgroundColor3 = Color3.fromRGB(12, 16, 26)
EspCountGui.BackgroundTransparency = 0.25
EspCountGui.BorderSizePixel = 0
EspCountGui.Size = UDim2.new(0, 115, 0, 26)
EspCountGui.Position = UDim2.new(0.5, -57, 0, 20)
EspCountGui.ZIndex = 8000
EspCountGui.Visible = false
EspCountGui.Parent = ParentGui
corner(EspCountGui, 8)
local countStroke = stroke(EspCountGui, U.BORDER_HI, 1)

local countLabel = Instance.new("TextLabel")
countLabel.BackgroundTransparency = 1
countLabel.Size = UDim2.new(1, 0, 1, 0)
countLabel.Font = Enum.Font.GothamBold
countLabel.TextSize = 11
countLabel.TextColor3 = U.GOOD
countLabel.Text = "ENEMIES: 0"
countLabel.ZIndex = 8001
countLabel.Parent = EspCountGui

local NotifContainer = Instance.new("Frame")
NotifContainer.Name = "AmethystNotifications"
NotifContainer.BackgroundTransparency = 1
NotifContainer.BorderSizePixel = 0
NotifContainer.Size = UDim2.new(0, 300, 1, -50)
NotifContainer.Position = UDim2.new(1, -16, 0, 0)
NotifContainer.AnchorPoint = Vector2.new(1, 0)
NotifContainer.ZIndex = 9999
NotifContainer.Parent = ParentGui

local notifLayout = Instance.new("UIListLayout")
notifLayout.SortOrder = Enum.SortOrder.LayoutOrder
notifLayout.VerticalAlignment = Enum.VerticalAlignment.Top
notifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
notifLayout.Padding = UDim.new(0, 6)
notifLayout.Parent = NotifContainer

local notifPadContainer = Instance.new("UIPadding")
notifPadContainer.PaddingTop = UDim.new(0, 16)
notifPadContainer.Parent = NotifContainer

local function Notify(title, message, notifType, duration)
    duration = duration or 3.5
    notifType = notifType or "info"

    -- Theme colours per type
    local accentCol = Color3.fromRGB(150, 90, 255)   -- info  / purple
    local bgTint    = Color3.fromRGB(20, 14, 38)
    local iconSym   = "ℹ"
    if notifType == "success" then
        accentCol = Color3.fromRGB(50, 225, 120)
        bgTint    = Color3.fromRGB(10, 30, 20)
        iconSym   = "✓"
    elseif notifType == "warning" then
        accentCol = Color3.fromRGB(245, 175, 45)
        bgTint    = Color3.fromRGB(30, 24, 8)
        iconSym   = "⚠"
    elseif notifType == "error" then
        accentCol = Color3.fromRGB(235, 65, 65)
        bgTint    = Color3.fromRGB(32, 10, 10)
        iconSym   = "✕"
    end

    -- Enforce max 4 toasts — dismiss oldest first
    local children = {}
    for _, ch in ipairs(NotifContainer:GetChildren()) do
        if ch:IsA("Frame") then table.insert(children, ch) end
    end
    if #children >= 4 then
        pcall(function() children[1]:Destroy() end)
    end

    -- Layout wrapper so UIListLayout doesn't override card slide animation
    local holder = Instance.new("Frame")
    holder.BackgroundTransparency = 1
    holder.BorderSizePixel = 0
    holder.Size = UDim2.new(1, 0, 0, 62)
    holder.ClipsDescendants = false
    holder.ZIndex = 10000
    holder.Parent = NotifContainer

    -- === ROOT CARD ===
    local card = Instance.new("Frame")
    card.BackgroundColor3 = bgTint
    card.BackgroundTransparency = 0.08
    card.BorderSizePixel = 0
    card.Size = UDim2.new(1, 0, 0, 62)
    card.ClipsDescendants = false
    card.ZIndex = 10001
    card.Parent = holder
    corner(card, 8)

    -- Accent left pill
    local leftPill = Instance.new("Frame", card)
    leftPill.BackgroundColor3 = accentCol
    leftPill.BorderSizePixel = 0
    leftPill.Size = UDim2.new(0, 3, 1, -4)
    leftPill.Position = UDim2.new(0, 0, 0, 2)
    leftPill.ZIndex = 10002
    corner(leftPill, 1.5)

    -- Accent border stroke (subtle)
    local cardStroke = stroke(card, accentCol, 1)
    cardStroke.Transparency = 0.65

    -- Top glass sheen
    local sheen = Instance.new("Frame", card)
    sheen.BackgroundColor3 = Color3.new(1,1,1)
    sheen.BackgroundTransparency = 0.93
    sheen.BorderSizePixel = 0
    sheen.Size = UDim2.new(1, 0, 0, 1)
    sheen.ZIndex = 10002

    -- === ICON ===
    local iconLbl = Instance.new("TextLabel", card)
    iconLbl.BackgroundTransparency = 1
    iconLbl.Size = UDim2.new(0, 22, 0, 22)
    iconLbl.Position = UDim2.new(0, 10, 0, 10)
    iconLbl.Font = Enum.Font.GothamBold
    iconLbl.TextSize = 14
    iconLbl.TextColor3 = accentCol
    iconLbl.Text = iconSym
    iconLbl.ZIndex = 10003

    -- === TITLE ===
    local titleLbl = Instance.new("TextLabel", card)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Size = UDim2.new(1, -68, 0, 16)
    titleLbl.Position = UDim2.new(0, 34, 0, 10)
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 12
    titleLbl.TextColor3 = Color3.fromRGB(230, 238, 248)
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Text = title
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.ZIndex = 10003

    -- === TIMER LABEL (top-right corner) ===
    local timerLbl = Instance.new("TextLabel", card)
    timerLbl.BackgroundTransparency = 1
    timerLbl.Size = UDim2.new(0, 28, 0, 14)
    timerLbl.Position = UDim2.new(1, -34, 0, 10)
    timerLbl.Font = Enum.Font.Code
    timerLbl.TextSize = 9
    timerLbl.TextColor3 = Color3.fromRGB(85, 96, 116)
    timerLbl.TextXAlignment = Enum.TextXAlignment.Right
    timerLbl.Text = string.format("%.0fs", duration)
    timerLbl.ZIndex = 10003

    -- === MESSAGE ===
    local msgLbl = Instance.new("TextLabel", card)
    msgLbl.BackgroundTransparency = 1
    msgLbl.Size = UDim2.new(1, -44, 0, 24)
    msgLbl.Position = UDim2.new(0, 34, 0, 28)
    msgLbl.Font = Enum.Font.Gotham
    msgLbl.TextSize = 10
    msgLbl.TextColor3 = Color3.fromRGB(140, 152, 172)
    msgLbl.TextXAlignment = Enum.TextXAlignment.Left
    msgLbl.TextWrapped = true
    msgLbl.Text = message
    msgLbl.ZIndex = 10003

    -- === PROGRESS BAR (countdown, sits at absolute bottom of card) ===
    -- Background track
    local progTrack = Instance.new("Frame", card)
    progTrack.BackgroundColor3 = Color3.fromRGB(20, 28, 42)
    progTrack.BackgroundTransparency = 0
    progTrack.BorderSizePixel = 0
    progTrack.Size = UDim2.new(1, 0, 0, 2)
    progTrack.Position = UDim2.new(0, 0, 1, -2)
    progTrack.ZIndex = 10004
    corner(progTrack, 1)

    -- Fill
    local progFill = Instance.new("Frame", progTrack)
    progFill.BackgroundColor3 = accentCol
    progFill.BackgroundTransparency = 0
    progFill.BorderSizePixel = 0
    progFill.Size = UDim2.new(1, 0, 1, 0)
    progFill.ZIndex = 10005
    corner(progFill, 1)

    -- === SLIDE IN ===
    card.Position = UDim2.new(1, 320, 0, 0)
    TweenService:Create(card, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 0, 0, 0)
    }):Play()

    -- Countdown progress tween (shrink width from full -> 0)
    local progTween = TweenService:Create(progFill, TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 0, 1, 0)
    })
    progTween:Play()

    -- Live timer label countdown
    local startTime = os.clock()
    local timerConn
    timerConn = RunService.Heartbeat:Connect(function()
        local elapsed = os.clock() - startTime
        local remaining = math.max(0, duration - elapsed)
        timerLbl.Text = string.format("%.0fs", remaining + 0.5)
        if remaining <= 0 then
            timerConn:Disconnect()
        end
    end)

    -- === DISMISS LOGIC ===
    local dismissed = false
    local function dismissToast()
        if dismissed then return end
        dismissed = true
        timerConn:Disconnect()
        progTween:Cancel()
        local slideOut = TweenService:Create(card, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(1, 320, 0, 0),
            BackgroundTransparency = 1,
        })
        TweenService:Create(holder, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = UDim2.new(1, 0, 0, 0),
        }):Play()
        slideOut:Play()
        slideOut.Completed:Connect(function()
            pcall(function() holder:Destroy() end)
        end)
    end

    -- Transparent click overlay for dismiss
    local clickOverlay = Instance.new("TextButton", card)
    clickOverlay.BackgroundTransparency = 1
    clickOverlay.Size = UDim2.new(1, 0, 1, 0)
    clickOverlay.Text = ""
    clickOverlay.AutoButtonColor = false
    clickOverlay.ZIndex = 10009
    clickOverlay.MouseButton1Click:Connect(dismissToast)

    task.delay(duration, dismissToast)
end


-- ═══════════════════════════════════════════════════════════
-- ESP RENDERING LOOP
-- ═══════════════════════════════════════════════════════════
local function renderESP()
    local vp = Camera.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)

    if not Config.ESP.Enabled then
        for plr in pairs(ESPCache) do clearESP(plr) end
        for plr in pairs(ChamsCache) do clearChams(plr) end
        if EspCountGui then EspCountGui.Visible = false end
        return
    end

    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then
        if EspCountGui then EspCountGui.Visible = false end
        return
    end

    local myPos = myRoot.Position
    local tracerFrom = Vector2.new(vp.X / 2, vp.Y)
    if Config.ESP.TracerOrigin == "Middle" then
        tracerFrom = center
    elseif Config.ESP.TracerOrigin == "Top" then
        tracerFrom = Vector2.new(vp.X / 2, 20)
    end

    local espEnemyCount = 0
    local espVisibleCount = 0
    local closestEnemyDist = 99999

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        local char = plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local head = char and char:FindFirstChild("Head")

        if not (char and hum and root and hum.Health > 0) then
            clearESP(plr)
            clearChams(plr)
            continue
        end

        if Config.ESP.TeamCheck and plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then
            clearESP(plr)
            clearChams(plr)
            continue
        end

        local dist = (root.Position - myPos).Magnitude
        if dist > Config.ESP.Range then
            clearESP(plr)
            clearChams(plr)
            continue
        end

        espEnemyCount = espEnemyCount + 1

        local blocked = false
        if Config.ESP.WallCheck then
            blocked = not isPositionVisible(Camera.CFrame.Position, root.Position, char)
        end
        if not blocked then espVisibleCount = espVisibleCount + 1 end
        if dist < closestEnemyDist then closestEnemyDist = dist end

        applyChams(plr, char)

        local d = makeESP(plr)
        local x, y, bw, bh, okBox = computeBox(char, root, head, dist)

        if okBox then
            local TL = Vector2.new(x, y); local TR = Vector2.new(x + bw, y)
            local BL = Vector2.new(x, y + bh); local BR = Vector2.new(x + bw, y + bh)
            local midX = x + bw / 2

            local primary = blocked and Color3.fromRGB(235, 65, 65) or Color3.fromRGB(50, 225, 120)

            -- Bounding Boxes
            if Config.ESP.Boxes then
                if Config.ESP.BoxType == "Full Box" then
                    d.Box.Position = Vector2.new(x, y); d.Box.Size = Vector2.new(bw, bh)
                    d.Box.Color = primary; d.Box.Thickness = Config.ESP.BoxThickness or 1.4; d.Box.Visible = true
                    for _, l in pairs(d.Corner) do l.Visible = false end
                else
                    d.Box.Visible = false
                    drawCornerBox(d.Corner, TL, TR, BL, BR, math.clamp(bw / 4, 3, 14), primary, Config.ESP.BoxThickness or 1.4)
                end
                if Config.ESP.BoxFill then
                    d.BoxFill.Position = Vector2.new(x, y); d.BoxFill.Size = Vector2.new(bw, bh)
                    d.BoxFill.Color = Config.ESP.BoxFillColor or U.ACCENT
                    d.BoxFill.Transparency = Config.ESP.BoxFillTransparency or 0.75
                    d.BoxFill.Visible = true
                else
                    d.BoxFill.Visible = false
                end
            else
                d.Box.Visible = false; d.BoxFill.Visible = false
                for _, l in pairs(d.Corner) do l.Visible = false end
            end

            -- Tracers
            if Config.ESP.Tracers then
                d.Tracer.From = tracerFrom
                d.Tracer.To = Vector2.new(midX, y + bh / 2)
                d.Tracer.Color = primary
                d.Tracer.Visible = true
            else
                d.Tracer.Visible = false
            end

            -- Names
            if Config.ESP.Names then
                d.Name.Text = plr.Name
                d.Name.Size = Config.ESP.NameSize or 11
                d.Name.Position = Vector2.new(midX, y - (Config.ESP.NameSize or 11) - 4)
                d.Name.Color = Config.ESP.NameColor or U.TEXT
                d.Name.Visible = true
            else
                d.Name.Visible = false
            end

            -- Distance
            if Config.ESP.Distance then
                d.Distance.Text = string.format("[%dm]", math.floor(dist))
                d.Distance.Size = Config.ESP.DistanceSize or 10
                d.Distance.Position = Vector2.new(midX, y + bh + 3)
                d.Distance.Color = Config.ESP.DistanceColor or U.TEXT_DIM
                d.Distance.Visible = true
            else
                d.Distance.Visible = false
            end

            -- Health Bar
            local r = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
            if Config.ESP.HealthBar then
                local lx = x - 5
                d.HealthBack.From = Vector2.new(lx, y); d.HealthBack.To = Vector2.new(lx, y + bh); d.HealthBack.Visible = true
                d.HealthFront.From = Vector2.new(lx, y + bh * (1 - r)); d.HealthFront.To = Vector2.new(lx, y + bh)
                d.HealthFront.Color = healthColor(r); d.HealthFront.Visible = true
            else
                d.HealthBack.Visible = false; d.HealthFront.Visible = false
            end

            -- Skeleton
            if Config.ESP.Skeleton then
                for i, pair in ipairs(bones) do
                    local p1 = char:FindFirstChild(pair[1]); local p2 = char:FindFirstChild(pair[2])
                    if p1 and p2 then
                        local v1, o1 = worldToScreen(p1.Position); local v2, o2 = worldToScreen(p2.Position)
                        if o1 and o2 then
                            d.Skeleton[i].From = v1; d.Skeleton[i].To = v2
                            d.Skeleton[i].Color = Config.ESP.SkeletonColor or Color3.fromRGB(200, 210, 225)
                            d.Skeleton[i].Visible = true
                        else
                            d.Skeleton[i].Visible = false
                        end
                    else
                        d.Skeleton[i].Visible = false
                    end
                end
            else
                for _, l in ipairs(d.Skeleton) do l.Visible = false end
            end
        else
            d.Box.Visible = false; d.BoxFill.Visible = false
            for _, l in pairs(d.Corner) do l.Visible = false end
            d.Tracer.Visible = false
            d.Name.Visible = false; d.Distance.Visible = false
            d.HealthBack.Visible = false; d.HealthFront.Visible = false
            for _, l in ipairs(d.Skeleton) do l.Visible = false end
        end
    end

    if Config.ESP.Enabled and Config.ESP.ShowEspCount and EspCountGui then
        EspCountGui.Visible = true
        if espEnemyCount == 0 then
            countLabel.Text = "CLEAR"
            countLabel.TextColor3 = U.GOOD
            countStroke.Color = U.GOOD
        else
            countLabel.Text = "ENEMIES: " .. espEnemyCount
            countLabel.TextColor3 = Color3.fromRGB(255, 75, 75)
            countStroke.Color = Color3.fromRGB(255, 75, 75)
        end
    elseif EspCountGui then
        EspCountGui.Visible = false
    end
end

-- ═══════════════════════════════════════════════════════════
-- MISC: BUNNY HOP AUTO-JUMP + SPEED, SPINBOT, THIRD PERSON, NOCLIP, HEAD LATCH
-- ═══════════════════════════════════════════════════════════
local function updateSpinbot()
    if not (Config.Misc and Config.Misc.Spinbot) then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local mode = Config.Misc.SpinMode or "Yaw Spin"
    local speed = Config.Misc.SpinSpeed or 720
    local clock = os.clock()
    local yaw = math.rad((clock * speed) % 360)
    local pitch = 0
    local roll = 0

    if mode == "Jitter / AA" then
        local jitters = {-120, 120, -170, 170, 90, -90, 180, 0}
        local idx = (math.floor(clock * 16) % #jitters) + 1
        yaw = math.rad(jitters[idx])
        pitch = math.rad(math.sin(clock * 8) * 20)
    elseif mode == "Pitch Down" then
        pitch = math.rad(-75)
    elseif mode == "Hyperspin" then
        yaw = math.rad((clock * math.max(speed, 5400)) % 360)
        pitch = math.rad(math.sin(clock * 16) * 12)
    elseif mode == "Roll Chaos" then
        yaw = math.rad((clock * speed) % 360)
        roll = math.rad(math.sin(clock * 6) * 30)
        pitch = math.rad(math.cos(clock * 5) * 18)
    end

    local curPos = root.Position
    local curVel = root.AssemblyLinearVelocity
    root.CFrame = CFrame.new(curPos) * CFrame.Angles(pitch, yaw, roll)
    root.AssemblyLinearVelocity = curVel
end

-- BUNNY HOP: DI CHUYỂN LÀ AUTO JUMP LIÊN TỤC + TĂNG SPEED
trackConn(RunService.Heartbeat:Connect(function()
    if Config.Misc and Config.Misc.Bhop and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 then
            if hum.MoveDirection.Magnitude > 0 then
                -- Di chuyển là auto jump ngay lập tức khi chạm sàn
                if hum.FloorMaterial ~= Enum.Material.Air then
                    hum.Jump = true
                    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
                end
                hum.WalkSpeed = Config.Misc.BhopSpeed or 32
            else
                hum.WalkSpeed = 16
            end
        end
    end
end))

-- Extra check on RenderStepped to ensure seamless hop timing
trackConn(RunService.RenderStepped:Connect(function()
    if Config.Misc and Config.Misc.Bhop and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 and hum.MoveDirection.Magnitude > 0 then
            if hum.FloorMaterial ~= Enum.Material.Air then
                hum.Jump = true
            end
        end
    end
end))

-- Noclip stepped
trackConn(RunService.Stepped:Connect(function()
    if Config.Misc and Config.Misc.Noclip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end
end))

local TeleportActive = false
local TeleportTarget = nil
local SavedTeleportOrigin = nil

local function findTeleportTarget()
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil end
    local cam = workspace.CurrentCamera
    local halfX = cam.ViewportSize.X * 0.5
    local halfY = cam.ViewportSize.Y * 0.5
    local screenCenter = Vector2.new(halfX, halfY)
    local best, bestDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if not (root and hum and hum.Health > 0) then continue end
        if plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then continue end
        local sp, onScr = cam:WorldToViewportPoint(root.Position)
        local dist2d = onScr and (Vector2.new(sp.X, sp.Y) - screenCenter).Magnitude or math.huge
        if dist2d < bestDist then
            bestDist = dist2d
            best = char
        end
    end
    return best
end

local function applyTeleportPosition()
    if not TeleportActive or not TeleportTarget or not TeleportTarget.Parent then return end
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    local hum = TeleportTarget:FindFirstChildOfClass("Humanoid")
    local tr  = TeleportTarget:FindFirstChild("HumanoidRootPart")
    if not hum or hum.Health <= 0 or not tr then
        TeleportActive = false
        TeleportTarget = nil
        if SavedTeleportOrigin then
            myRoot.CFrame = SavedTeleportOrigin
            SavedTeleportOrigin = nil
        end
        Notify("Teleport", "Target lost/eliminated — Returned to origin", "info", 2)
        return
    end

    local mode = (Config.Teleport and Config.Teleport.Mode) or "Behind"
    if mode == "Head" or mode == "Above Head" then
        local head = TeleportTarget:FindFirstChild("Head") or tr
        local targetLook = tr.CFrame.LookVector
        local headPos = head.Position
        myRoot.CFrame = CFrame.new(headPos + Vector3.new(0, 3.2, 0), headPos + targetLook * 5)
    else -- "Behind"
        local behind = tr.Position + (-tr.CFrame.LookVector * 4.5) + Vector3.new(0, 0.5, 0)
        myRoot.CFrame = CFrame.new(behind, tr.Position)
    end
    myRoot.AssemblyLinearVelocity = Vector3.zero
end

local function toggleTeleport()
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    if TeleportActive then
        TeleportActive = false
        TeleportTarget = nil
        if SavedTeleportOrigin then
            myRoot.CFrame = SavedTeleportOrigin
            SavedTeleportOrigin = nil
        end
        Notify("Teleport", "Disengaged — Returned to original position", "warning", 2)
    else
        local tgt = findTeleportTarget()
        if tgt then
            SavedTeleportOrigin = myRoot.CFrame
            TeleportActive = true
            TeleportTarget = tgt
            applyTeleportPosition()
            local plr = Players:GetPlayerFromCharacter(tgt)
            local mode = (Config.Teleport and Config.Teleport.Mode) or "Behind"
            Notify("Teleport", "Locked (" .. mode .. ") on " .. (plr and plr.DisplayName or "target") .. "!", "success", 2)
        else
            Notify("Teleport", "No target enemy in view!", "warning", 2)
        end
    end
end

trackConn(RunService.Heartbeat:Connect(function()
    if TeleportActive then
        applyTeleportPosition()
    end
end))

trackConn(LocalPlayer.CharacterRemoving:Connect(function()
    TeleportActive = false
    TeleportTarget = nil
    SavedTeleportOrigin = nil
end))

-- ═══════════════════════════════════════════════════════════
-- ETC: WEAPON MODS BACKEND (CombatMods hooks)
-- ═══════════════════════════════════════════════════════════
local CombatMods = {
    RapidFire   = false,
    NoSpread    = false,
    NoRecoil    = false,
    RapidAttack = false,
    NoScope     = false,
    AntiKatana  = false,
    FastAim     = false,
}

task.spawn(function()
    local ok, GunModule = pcall(function()
        return require(LocalPlayer:WaitForChild("PlayerScripts").Modules.ItemTypes.Gun)
    end)
    if ok and GunModule then
        -- Multishot hook
        if GunModule.StartShooting then
            local origGunShoot = GunModule.StartShooting
            GunModule.StartShooting = function(self, p1, p2)
                local oldCD
                if CombatMods.RapidFire then
                    oldCD = self.Info and self.Info.ShootCooldown
                    if self.Info then self.Info.ShootCooldown = 0 end
                end
                local res = {origGunShoot(self, p1, p2)}
                if CombatMods.RapidFire and oldCD ~= nil and self.Info then
                    self.Info.ShootCooldown = oldCD
                end
                return unpack(res)
            end
        end
        -- No Recoil hook
        if GunModule._Recoil then
            local origRecoil = GunModule._Recoil
            GunModule._Recoil = function(self, mult)
                if CombatMods.NoRecoil then return end
                return origRecoil(self, mult)
            end
        end
    end
end)

task.spawn(function()
    local RS2 = game:GetService("ReplicatedStorage")
    local ok, GU = pcall(function()
        return require(RS2:WaitForChild("Modules"):WaitForChild("GameplayUtility"))
    end)
    if ok and GU and GU.GetSpread then
        local origSpread = GU.GetSpread
        GU.GetSpread = function(spread, aimMult, isAiming, isCrouching, pelletIdx, totalPellets, consistent)
            if CombatMods.NoSpread then return CFrame.new() end
            return origSpread(spread, aimMult, isAiming, isCrouching, pelletIdx, totalPellets, consistent)
        end
    end
end)

task.spawn(function()
    local ok, MeleeModule = pcall(function()
        return require(LocalPlayer:WaitForChild("PlayerScripts").Modules.ItemTypes.Melee)
    end)
    if ok and MeleeModule and MeleeModule.StartShooting then
        local origMeleeShoot = MeleeModule.StartShooting
        MeleeModule.StartShooting = function(self, p1, p2)
            local oldCD
            if CombatMods.RapidAttack then
                oldCD = self.Info and self.Info.AttackCooldown
                if self.Info then self.Info.AttackCooldown = 0 end
            end
            local res = {origMeleeShoot(self, p1, p2)}
            if CombatMods.RapidAttack and oldCD ~= nil and self.Info then
                self.Info.AttackCooldown = oldCD
            end
            return unpack(res)
        end
    end
end)

-- No Muzzle Flash helper
local muzzleFlashConn = nil
local function cleanMuzzleFlash()
    local vm = workspace:FindFirstChild("ViewModels")
    if not vm then return end
    local fp = vm:FindFirstChild("FirstPerson")
    if not fp then return end
    for _, model in pairs(fp:GetChildren()) do
        if model:IsA("Model") then
            local iv = model:FindFirstChild("ItemVisual")
            local body = iv and iv:FindFirstChild("Body")
            local bp = body and body:FindFirstChild("BodyPrimary")
            local muzzle = bp and bp:FindFirstChild("_muzzle")
            if muzzle then
                local sl = muzzle:FindFirstChild("SpotLight")
                if sl then sl:Destroy() end
                for _, ch in pairs(muzzle:GetChildren()) do
                    if ch:IsA("ParticleEmitter") then ch:Destroy() end
                end
            end
        end
    end
end

-- ═══════════════════════════════════════════════════════════
-- FULLBRIGHT / SMOOTH TEXTURES HELPERS
-- ═══════════════════════════════════════════════════════════
local origLightingClock = nil
local origLightingBright = nil
local origGlobalShadows = nil
local origAmbient = nil

local function applyFullbright(enable)
    local Lighting = game:GetService("Lighting")
    if enable then
        if origLightingClock == nil then
            origLightingClock  = Lighting.ClockTime
            origLightingBright = Lighting.Brightness
            origGlobalShadows  = Lighting.GlobalShadows
            origAmbient        = Lighting.Ambient
        end
        Lighting.ClockTime    = 14
        Lighting.Brightness   = 2
        Lighting.GlobalShadows= false
        Lighting.Ambient      = Color3.fromRGB(178, 178, 178)
    else
        if origLightingClock ~= nil then
            Lighting.ClockTime    = origLightingClock
            Lighting.Brightness   = origLightingBright
            Lighting.GlobalShadows= origGlobalShadows
            Lighting.Ambient      = origAmbient
            origLightingClock     = nil
        end
    end
end

local smoothTexConn = nil
local smoothTexOrig = {}

local function applySmoothTextures(enable)
    if enable then
        for _, inst in ipairs(game:GetDescendants()) do
            if inst:IsA("Texture") or inst:IsA("Decal") or inst:IsA("SurfaceAppearance") then
                if smoothTexOrig[inst] == nil then
                    smoothTexOrig[inst] = true
                    pcall(function()
                        if inst:IsA("Texture") or inst:IsA("Decal") then
                            inst.Transparency = 1
                        elseif inst:IsA("SurfaceAppearance") then
                            inst.ColorMap = ""
                        end
                    end)
                end
            end
        end
        if smoothTexConn then smoothTexConn:Disconnect() end
        smoothTexConn = game.DescendantAdded:Connect(function(inst)
            if not (Config.Tweaks and Config.Tweaks.SmoothTextures) then return end
            task.wait(0.1)
            if inst:IsA("Texture") or inst:IsA("Decal") or inst:IsA("SurfaceAppearance") then
                if smoothTexOrig[inst] == nil then
                    smoothTexOrig[inst] = true
                    pcall(function()
                        if inst:IsA("Texture") or inst:IsA("Decal") then
                            inst.Transparency = 1
                        elseif inst:IsA("SurfaceAppearance") then
                            inst.ColorMap = ""
                        end
                    end)
                end
            end
        end)
    else
        if smoothTexConn then smoothTexConn:Disconnect(); smoothTexConn = nil end
        -- Note: cannot restore individual texture/decal values once changed in Roblox client;
        -- smoothTexOrig is kept as a marker table only
        smoothTexOrig = {}
    end
end

-- ═══════════════════════════════════════════════════════════
-- ETC: SERVER UTILITIES
-- ═══════════════════════════════════════════════════════════
local TeleportService = game:GetService("TeleportService")

local function fetchServers()
    local placeId = game.PlaceId
    local url = "https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?limit=100"
    local servers = {}
    local cursor = nil
    local maxPages = 3
    local page = 0

    repeat
        page = page + 1
        local reqUrl = url
        if cursor then reqUrl = reqUrl .. "&cursor=" .. cursor end
        local ok, resp = pcall(game.HttpGet, game, reqUrl)
        if not ok or not resp then break end
        local ok2, data = pcall(HttpService.JSONDecode, HttpService, resp)
        if not ok2 or not data or not data.data then break end
        for _, sv in ipairs(data.data) do
            if sv.playing < sv.maxPlayers and sv.id ~= game.JobId then
                table.insert(servers, sv)
            end
        end
        cursor = data.nextPageCursor
    until not cursor or page >= maxPages

    return servers
end

local function doRejoin()
    if game.JobId ~= "" then
        pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, game.JobId, LocalPlayer)
    end
end

local function doServerHop()
    task.spawn(function()
        local servers = fetchServers()
        if #servers == 0 then
            Notify("Server Hop", "No other servers found.", "warning", 3)
            return
        end
        local sv = servers[math.random(#servers)]
        Notify("Server Hop", "Hopping to server (" .. sv.playing .. "/" .. sv.maxPlayers .. " players)…", "info", 3)
        pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, sv.id, LocalPlayer)
    end)
end

-- ═══════════════════════════════════════════════════════════
-- RIVALS CORE BRIDGE (PORTED FROM KICIA REBUILD)
-- ═══════════════════════════════════════════════════════════
local RivalsCore = (function()
    local RivalsCore = {}
    local function getExecFn(name)
        local v
        pcall(function() v = getfenv(0)[name] end)
        if type(v) ~= "function" then pcall(function() v = getfenv()[name] end) end
        if type(v) ~= "function" and getgenv then pcall(function() v = getgenv()[name] end) end
        return type(v) == "function" and v or nil
    end

    local function clonefn(f)
        local c = getExecFn("clonefunction")
        if c and f then
            local ok, r = pcall(c, f)
            if ok and r then return r end
        end
        return f
    end

    RivalsCore.cloneref = getExecFn("cloneref") or function(x) return x end
    RivalsCore.gethui = getExecFn("gethui") or gui_parent
    RivalsCore.getthreadidentity = getExecFn("getthreadidentity") or getExecFn("getidentity") or function() return 8 end
    RivalsCore.setthreadidentity = getExecFn("setthreadidentity") or getExecFn("setidentity") or function() end
    RivalsCore.sethiddenproperty = clonefn(getExecFn("sethiddenproperty"))
    RivalsCore.setfflag = clonefn(getExecFn("setfflag")) or function() end
    RivalsCore.setrawmetatable = clonefn(getExecFn("setrawmetatable")) or setmetatable
    RivalsCore.getrawmetatable = clonefn(getExecFn("getrawmetatable")) or getmetatable
    RivalsCore.compareinstances = getExecFn("compareinstances") or function(a, b) return a == b end

    local tmpReOk, tmpRe = pcall(Instance.new, "RemoteEvent")
    if tmpReOk and tmpRe then
        local okFs, fs = pcall(function() return tmpRe.FireServer end)
        RivalsCore.fireServer = (okFs and fs) and clonefn(fs) or function(re, ...) re:FireServer(...) end
        pcall(function() tmpRe:Destroy() end)
    else
        RivalsCore.fireServer = function(re, ...) re:FireServer(...) end
    end

    local tmpUreOk, tmpUre = pcall(Instance.new, "UnreliableRemoteEvent")
    if tmpUreOk and tmpUre then
        local okFs, fs = pcall(function() return tmpUre.FireServer end)
        RivalsCore.fireServer2 = (okFs and fs) and clonefn(fs) or RivalsCore.fireServer
        pcall(function() tmpUre:Destroy() end)
    else
        RivalsCore.fireServer2 = RivalsCore.fireServer
    end

    local okMt, rawMt = pcall(RivalsCore.getrawmetatable, game)
    rawMt = okMt and rawMt or nil
    RivalsCore.rawNewIndex = (rawMt and rawMt.__newindex) and clonefn(rawMt.__newindex) or function(t, k, v) t[k] = v end
    RivalsCore.rawIndex = (rawMt and rawMt.__index) and clonefn(rawMt.__index) or function(t, k) return t[k] end
    local okFf, ff = pcall(function() return game.FindFirstChildOfClass end)
    RivalsCore.rawFindFirstChildOfClass = (okFf and ff) and clonefn(ff) or function(inst, cls) return inst:FindFirstChildOfClass(cls) end

    local instHandle = nil
    pcall(function() instHandle = getfenv(0).InstanceHandle end)
    if instHandle == nil and getgenv then pcall(function() instHandle = getgenv().InstanceHandle end) end
    RivalsCore.InstanceHandle = instHandle or { new = function(x) return x end }

    -- Lightweight Signal + Trove
    local Signal = {}
    Signal.__index = Signal
    function Signal.new() return setmetatable({ _handlers = {} }, Signal) end
    function Signal:Connect(fn)
        local h = { fn = fn, connected = true }
        table.insert(self._handlers, h)
        local sig = self
        return {
            Connected = true,
            Disconnect = function(c)
                if not h.connected then return end
                h.connected = false
                c.Connected = false
                local idx = table.find(sig._handlers, h)
                if idx then table.remove(sig._handlers, idx) end
            end,
        }
    end
    function Signal:Once(fn)
        local c
        c = self:Connect(function(...) c:Disconnect(); fn(...) end)
        return c
    end
    function Signal:Fire(...)
        local list = table.clone(self._handlers)
        for _, h in ipairs(list) do
            if h.connected then task.spawn(h.fn, ...) end
        end
    end
    function Signal:Destroy() table.clear(self._handlers) end
    RivalsCore.Signal = Signal

    local Trove = {}
    Trove.__index = Trove
    function Trove.new() return setmetatable({ _items = {}, _cleaning = false }, Trove) end
    local function cleanItem(o)
        local t = typeof(o)
        if t == "RBXScriptConnection" then pcall(function() o:Disconnect() end)
        elseif t == "Instance" then pcall(function() o:Destroy() end)
        elseif t == "thread" then pcall(task.cancel, o)
        elseif type(o) == "function" then pcall(o)
        elseif type(o) == "table" then
            local okD, dFn = pcall(function() return o.Destroy end)
            if okD and type(dFn) == "function" then pcall(dFn, o); return end
            local okDc, dcFn = pcall(function() return o.Disconnect end)
            if okDc and type(dcFn) == "function" then pcall(dcFn, o) end
        end
    end
    function Trove:Add(o) table.insert(self._items, o); return o end
    function Trove:Connect(sig, fn)
        if sig == nil then return nil end
        return self:Add(sig:Connect(fn))
    end
    function Trove:Extend() return self:Add(Trove.new()) end
    function Trove:Remove(o, keep)
        local i = table.find(self._items, o)
        if i then
            table.remove(self._items, i)
            if not keep then cleanItem(o) end
        end
    end
    function Trove:Clean()
        local items = self._items
        self._items = {}
        self._cleaning = true
        for i = #items, 1, -1 do cleanItem(items[i]) end
        self._cleaning = false
    end
    Trove.Destroy = Trove.Clean
    RivalsCore.Trove = Trove

    function RivalsCore.callIdentity2(fn, ...)
        local old = RivalsCore.getthreadidentity()
        RivalsCore.setthreadidentity(2)
        local pack = table.pack(pcall(fn, ...))
        RivalsCore.setthreadidentity(old)
        if not pack[1] then error(pack[2], 2) end
        return unpack(pack, 2, pack.n)
    end

    function RivalsCore.connectGameSignal(sig, fn)
        if sig == nil then return nil end
        return sig:Connect(function(...)
            local old = RivalsCore.getthreadidentity()
            RivalsCore.setthreadidentity(8)
            local ok, err = pcall(fn, ...)
            RivalsCore.setthreadidentity(old)
            if not ok then warn("[Amethyst/Rivals]", err) end
        end)
    end

    function RivalsCore.fireGameSignal(sig, ...)
        if sig == nil then return end
        local ok, conns = pcall(getconnections, sig)
        if ok and type(conns) == "table" and #conns > 0 then
            for _, c in ipairs(conns) do
                if type(c) == "table" and type(c.Function) == "function" then
                    pcall(c.Function, ...)
                end
            end
        elseif type(sig) == "table" and type(sig.Fire) == "function" then
            pcall(sig.Fire, sig, ...)
        end
    end

    local function findChildPath(root, path)
        if not root then return nil end
        local cur = root
        if type(path) == "string" then
            return cur:FindFirstChild(path)
        elseif type(path) == "table" then
            for _, seg in ipairs(path) do
                if not cur then return nil end
                cur = cur:FindFirstChild(seg)
            end
            return cur
        end
        return nil
    end

    local function safeRequire(inst)
        if not inst then return nil end
        local ok, mod = pcall(require, inst)
        return ok and mod or nil
    end

    local cachedModules = nil
    function RivalsCore.getModules()
        if cachedModules then return cachedModules end
        local ps = LocalPlayer:FindFirstChild("PlayerScripts")
        local rs = RivalsCore.cloneref(ReplicatedStorage)
        if not ps or not rs then return nil end

        local controllers = findChildPath(ps, "Controllers")
        local modules = findChildPath(rs, "Modules")
        local psModules = findChildPath(ps, "Modules")
        local crc = findChildPath(psModules, "ClientReplicatedClasses")
        local remotes = findChildPath(rs, "Remotes")
        local repRemotes = findChildPath(remotes, "Replication")
        local fighterRemotes = findChildPath(repRemotes, "Fighter")
        local miscRemotes = findChildPath(remotes, "Misc")

        local m = {
            UseItemRemote = findChildPath(fighterRemotes, "UseItem"),
            UpdateStateRemote = findChildPath(fighterRemotes, "UpdateState"),
            UpdateCameraRotationRemote = findChildPath(fighterRemotes, "UpdateCameraRotation"),
            RequestProfileFunction = findChildPath(miscRemotes, "RequestProfile"),
            FighterController = safeRequire(findChildPath(controllers, "FighterController")),
            MechanicsController = safeRequire(findChildPath(controllers, "MechanicsController")),
            PlayerDataController = safeRequire(findChildPath(controllers, "PlayerDataController")),
            LeaderboardController = safeRequire(findChildPath(controllers, "LeaderboardController")),
            CameraController = safeRequire(findChildPath(controllers, "CameraController")),
            DuelController = safeRequire(findChildPath(controllers, "DuelController")),
            ReplicatedController = safeRequire(findChildPath(psModules, "ReplicatedController")),
            EnumLibrary = safeRequire(findChildPath(modules, "EnumLibrary")),
            SeasonLibrary = safeRequire(findChildPath(modules, "SeasonLibrary")),
            ItemLibrary = safeRequire(findChildPath(modules, "ItemLibrary")),
            Utility = safeRequire(findChildPath(modules, "Utility")),
            ClientDueler = safeRequire(findChildPath(crc, "ClientDueler")),
            ClientFighterCharacterJoints = safeRequire(findChildPath(crc, { "ClientFighter", "ClientFighterCharacter", "Joints" })),
            ClientFighterCharacterVisibility = safeRequire(findChildPath(crc, { "ClientFighter", "ClientFighterCharacter", "Visibility" })),
            ClientItem = safeRequire(findChildPath(crc, { "ClientFighter", "ClientItem" })),
            ClientViewModel = safeRequire(findChildPath(crc, { "ClientFighter", "ClientItem", "ClientViewModel" })),
            ItemInterfaceOther = safeRequire(findChildPath(crc, { "ClientFighter", "ClientItem", "ItemInterface", "Other" })),
            Scope = safeRequire(findChildPath(crc, { "ClientFighter", "ClientItem", "ItemInterface", "Mouse", "Scope" })),
            ViewProfile = safeRequire(findChildPath(psModules, { "Pages", "ViewProfile" })),
        }
        if m.FighterController and m.EnumLibrary and m.UseItemRemote then
            cachedModules = m
        end
        return m
    end

    function RivalsCore.encodeEnum(name)
        local m = RivalsCore.getModules()
        local el = m and m.EnumLibrary
        if not el then return nil end
        local toEnum = rawget(el, "_to_enum")
        return toEnum and rawget(toEnum, name) or nil
    end

    function RivalsCore.decodeEnum(byte)
        local m = RivalsCore.getModules()
        local el = m and m.EnumLibrary
        if not el then return nil end
        local fromEnum = rawget(el, "_from_enum")
        return fromEnum and rawget(fromEnum, byte) or nil
    end

    function RivalsCore.encodeCFrame(cf)
        local rx, ry, rz = cf:ToOrientation()
        return { ["\0"] = cf.X, ["\1"] = cf.Y, ["\2"] = cf.Z, ["\3"] = rx, ["\4"] = ry, ["\5"] = rz }
    end

    function RivalsCore.encodePartHit(originCF, part)
        if not part then return nil, nil end
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Include
        rp.FilterDescendantsInstances = { part }
        local hit = workspace:Raycast(originCF.Position, part.Position - originCF.Position, rp)
        local objSpace = hit and part.CFrame:PointToObjectSpace(hit.Position) or nil
        if objSpace == nil or objSpace == Vector3.zero then
            return nil, nil
        end
        return part, RivalsCore.encodeCFrame(CFrame.new(objSpace))
    end

    function RivalsCore.encodeSingleAngle(rad)
        if rad ~= rad then return utf8.char(0) end
        return utf8.char(math.clamp(math.floor((rad % (math.pi * 2)) / (math.pi * 2) * 256 + 0.5), 0, 255))
    end

    function RivalsCore.decodeSingleAngle(ch)
        return utf8.codepoint(ch) * math.pi * 2 / 256
    end

    function RivalsCore.encodeCameraRotation(vec)
        if vec ~= vec then return utf8.char(0) .. utf8.char(0) end
        return RivalsCore.encodeSingleAngle(vec.X) .. RivalsCore.encodeSingleAngle(vec.Y)
    end

    function RivalsCore.getOneWayPing()
        return 0.5 * LocalPlayer:GetNetworkPing()
    end

    function RivalsCore.getEstimatedReplicationDelay()
        return RivalsCore.getOneWayPing() + 0.05
    end

    function RivalsCore.getEstimatedRemoteDelay()
        return RivalsCore.getOneWayPing() + 1 / 60
    end
    return RivalsCore
end)()

-- ═══════════════════════════════════════════════════════════
-- FIGHTER REGISTRY & RIVAL STATE WRAPPERS
-- ═══════════════════════════════════════════════════════════
local FighterSystem = (function()
    local FighterSystem = {}
    local Trove = RivalsCore.Trove
    local Signal = RivalsCore.Signal

    local function makeCharacterContext(plr)
        local tr = Trove.new()
        local charTrove = tr:Extend()
        local ctx = {
            _trove = tr,
            _player = plr,
            State = { Alive = false },
            Created = tr:Add(Signal.new()),
            Died = tr:Add(Signal.new()),
        }
        local function onDied()
            if ctx.State.Alive then
                charTrove:Clean()
                ctx.State = { Alive = false }
                ctx.Died:Fire(ctx.State)
            end
        end
        local function onChar(model)
            task.spawn(function()
                local hum = model:WaitForChild("Humanoid", 15)
                if not hum or hum.Health <= 0 then return end
                local root = model:WaitForChild("HumanoidRootPart", 15)
                local hbHead = model:WaitForChild("HitboxHead", 15)
                local hbBody = model:WaitForChild("HitboxBody", 15)
                if not root or not hbHead then return end
                charTrove:Connect(hum:GetPropertyChangedSignal("Health"), function()
                    if ctx.State.Alive then
                        if hum.Health > 0 then ctx.State.Health = hum.Health else onDied() end
                    end
                end)
                charTrove:Connect(hum:GetPropertyChangedSignal("MaxHealth"), function()
                    if ctx.State.Alive then
                        if hum.MaxHealth > 0 then ctx.State.MaxHealth = hum.MaxHealth else onDied() end
                    end
                end)
                local st = {
                    Alive = true,
                    Health = hum.Health,
                    MaxHealth = hum.MaxHealth,
                    Model = model,
                    Humanoid = hum,
                    RootPart = root,
                    HitboxHead = hbHead,
                    HitboxBody = hbBody,
                }
                ctx.State = st
                ctx.Created:Fire(st)
            end)
        end
        tr:Connect(plr.CharacterAdded, onChar)
        tr:Connect(plr.CharacterRemoving, onDied)
        if plr.Character then onChar(plr.Character) end
        function ctx:Destroy() tr:Destroy() end
        return ctx
    end

    local function makeGunWrapper(inner, idx)
        local info = rawget(inner, "Info") or {}
        local data = rawget(inner, "Data") or {}
        local m = RivalsCore.getModules()
        local itemLib = m and m.ItemLibrary
        local itemsTbl = itemLib and rawget(itemLib, "Items")
        local name = rawget(inner, "Name")
        local libEntry = itemsTbl and rawget(itemsTbl, name)
        local equipCd = libEntry and rawget(libEntry, "EquipCooldown") or 0
        local g = {
            __type = "Gun",
            Index = idx,
            Inner = inner,
            _data = data,
            Info = info,
            _clientFighter = rawget(inner, "ClientFighter"),
            Name = name,
            ObjectId = rawget(data, "ObjectID"),
            IsRaycast = rawget(info, "IsRaycast"),
            MaxAmmo = rawget(info, "MaxAmmo") or 0,
            EquipCooldown = equipCd,
            ShotRequestCount = 0,
            _expectedAmmoRaw = rawget(data, "Ammo") or 0,
            _outstandingAmmoSpend = 0,
            _nextLikelyShotRequestAt = 0,
            _outstandingAmmoSpendDeadline = nil,
            _equipRequestedAt = nil,
        }
        function g:IsEquipped() return rawget(self.Inner, "IsEquipped") == true end
        function g:IsFanFired() return self.Name == "Revolver" end
        function g:GetAmmo() return rawget(self._data, "Ammo") or 0 end
        function g:GetAmmoReserve() return rawget(self._data, "AmmoReserve") or math.huge end
        function g:IsMagFull() return self:GetAmmo() >= self.MaxAmmo end
        function g:GetReloadTimeRemaining()
            local now = tick()
            local r = 0
            local rc = rawget(self.Inner, "_reload_cooldown")
            if rc then r = math.max(rc - now, 0) end
            local scna = rawget(self.Inner, "_shoot_cooldown_no_ammo")
            if scna then r = math.max(r, scna - now) end
            return r
        end
        function g:IsReloading() return self:GetReloadTimeRemaining() > 0 end
        function g:_ClearPendingShots()
            self._expectedAmmoRaw = self:GetAmmo()
            self._nextLikelyShotRequestAt = 0
            self._outstandingAmmoSpend = 0
            self._outstandingAmmoSpendDeadline = nil
        end
        function g:_ReconcilePendingShots(now)
            local ammo = self:GetAmmo()
            local exp = self._expectedAmmoRaw
            if ammo > exp then self:_ClearPendingShots(); return end
            if ammo < exp then
                self._outstandingAmmoSpend = math.max(self._outstandingAmmoSpend - (exp - ammo), 0)
                self._expectedAmmoRaw = ammo
                if self._outstandingAmmoSpend <= 0 then self._outstandingAmmoSpendDeadline = nil end
            end
            if self._outstandingAmmoSpendDeadline and now >= self._outstandingAmmoSpendDeadline then
                self._outstandingAmmoSpend = 0
                self._nextLikelyShotRequestAt = 0
                self._outstandingAmmoSpendDeadline = nil
            end
        end
        function g:_RecordPendingShot()
            local now = os.clock()
            self:_ReconcilePendingShots(now)
            if now < self._nextLikelyShotRequestAt then return end
            local avail = math.max(self._expectedAmmoRaw - self._outstandingAmmoSpend, 0)
            if avail <= 0 then return end
            local burst = math.max(self.Info.ShootBurst or 1, 1)
            self._outstandingAmmoSpend = self._outstandingAmmoSpend + math.min(burst, avail)
            self._outstandingAmmoSpendDeadline = now + RivalsCore.getEstimatedRemoteDelay() + RivalsCore.getEstimatedReplicationDelay()
            local quickCd = self:IsFanFired() and rawget(self.Info, "QuickShotCooldown") or nil
            if quickCd then self._nextLikelyShotRequestAt = now + quickCd; return end
            local bCd = self.Info.ShootBurstCooldown or 0
            self._nextLikelyShotRequestAt = now + (burst - 1) * bCd + math.max(self.Info.ShootCooldown or 0, bCd)
        end
        function g:GetExpectedAmmoAfterPendingShots()
            self:_ReconcilePendingShots(os.clock())
            return math.max(self._expectedAmmoRaw - self._outstandingAmmoSpend, 0)
        end
        function g:Equip()
            if self:IsEquipped() then self._equipRequestedAt = nil; return end
            local now = tick()
            if self._equipRequestedAt and now < self._equipRequestedAt + self.EquipCooldown then return end
            self:_ClearPendingShots()
            self._equipRequestedAt = now
            local cf = self._clientFighter
            if cf and cf.EquipItem then task.spawn(RivalsCore.callIdentity2, cf.EquipItem, cf, self.Index) end
        end
        function g:ShootEncoded(encOrigin, encLook, part, encHit)
            local mod = RivalsCore.getModules()
            local remote = mod and mod.UseItemRemote
            local cmd = RivalsCore.encodeEnum("StartShooting")
            if not remote or not cmd then return end
            local p1 = { ["\0"] = encOrigin, ["\1"] = encLook, ["\2"] = part, ["\3"] = encHit, ["\4"] = self:IsFanFired() or nil }
            local payload = self.IsRaycast and { ["\1"] = p1, ["\2"] = true } or { ["\1"] = p1 }
            RivalsCore.fireServer(remote, self.ObjectId, cmd, payload, nil)
            self.ShotRequestCount = self.ShotRequestCount + 1
            self:_RecordPendingShot()
        end
        function g:Reload()
            if self:IsReloading() or self:GetAmmoReserve() <= 0 or self:IsMagFull() then return false end
            local mod = RivalsCore.getModules()
            local remote = mod and mod.UseItemRemote
            local cmd = RivalsCore.encodeEnum("StartReloading")
            local rel = RivalsCore.encodeEnum("Reload")
            if not remote or not cmd or not rel then return false end
            RivalsCore.fireServer(remote, self.ObjectId, cmd, { ["\1"] = rel, ["\2"] = rel }, nil)
            return true
        end
        function g:Destroy() end
        return g
    end

    local function makeMeleeWrapper(inner, idx)
        local info = rawget(inner, "Info") or {}
        local data = rawget(inner, "Data") or {}
        local ml = {
            __type = "Melee",
            Index = idx,
            Inner = inner,
            _info = info,
            _clientFighter = rawget(inner, "ClientFighter"),
            Name = rawget(inner, "Name"),
            ObjectId = rawget(data, "ObjectID"),
        }
        function ml:IsEquipped() return rawget(self.Inner, "IsEquipped") == true end
        function ml:Equip()
            if self:IsEquipped() then return end
            local cf = self._clientFighter
            if cf and cf.EquipItem then task.spawn(RivalsCore.callIdentity2, cf.EquipItem, cf, self.Index) end
        end
        function ml:AttackEncoded(encOrigin, encLook, part, encHit)
            local mod = RivalsCore.getModules()
            local remote = mod and mod.UseItemRemote
            local cmd = RivalsCore.encodeEnum("StartShooting")
            local anim = RivalsCore.encodeEnum("AttackAnimation1") or RivalsCore.encodeEnum("Attack1")
            if not remote or not cmd then return end
            local payload = { ["\1"] = { ["\0"] = encOrigin, ["\1"] = encLook, ["\2"] = part, ["\3"] = encHit }, ["\2"] = anim }
            RivalsCore.fireServer(remote, self.ObjectId, cmd, payload, nil)
        end
        function ml:HeavyAttackEncoded(encOrigin, encLook, part, encHit)
            local mod = RivalsCore.getModules()
            local remote = mod and mod.UseItemRemote
            local cmd = RivalsCore.encodeEnum("StartAiming")
            local anim = RivalsCore.encodeEnum("HeavyAttackAnimation1") or RivalsCore.encodeEnum("HeavyAttack1")
            if not remote or not cmd then return end
            local payload = { ["\1"] = { ["\0"] = encOrigin, ["\1"] = encLook, ["\2"] = part, ["\3"] = encHit }, ["\2"] = anim }
            RivalsCore.fireServer(remote, self.ObjectId, cmd, payload, nil)
        end
        function ml:Destroy() end
        return ml
    end

    FighterSystem.Registry = nil
    function FighterSystem.init()
        if FighterSystem.Registry then return FighterSystem.Registry end
        local mod = RivalsCore.getModules()
        local fc = mod and mod.FighterController
        if not fc then return nil end

        local tr = Trove.new()
        local reg = {
            _trove = tr,
            LocalState = nil,
            StateByPlayer = {},
            EnemyByPlayer = {},
            LocalStateSet = tr:Add(Signal.new()),
            LocalStateRemoved = tr:Add(Signal.new()),
            RemoteStateAdded = tr:Add(Signal.new()),
            RemoteStateRemoved = tr:Add(Signal.new()),
        }

        local function buildLocalFighter(plr, inner)
            local fTr = Trove.new()
            local data = rawget(inner, "Data") or {}
            local st = {
                _trove = fTr,
                _data = data,
                Inner = inner,
                Player = plr,
                Character = fTr:Add(makeCharacterContext(plr)),
                ObjectId = rawget(data, "ObjectID"),
                EnvironmentId = plr:GetAttribute("EnvironmentID"),
                EnvironmentIdChanged = fTr:Add(Signal.new()),
                _items = {},
                _itemByInner = {},
                _itemByName = {},
            }
            fTr:Connect(plr:GetAttributeChangedSignal("EnvironmentID"), function()
                st.EnvironmentId = plr:GetAttribute("EnvironmentID")
                st.EnvironmentIdChanged:Fire(st.EnvironmentId)
            end)
            function st:GetItemsRaw() return rawget(self.Inner, "Items") or {} end
            function st:GetEquippedItemRaw() return rawget(self.Inner, "EquippedItem") end
            function st:GetCameraRotation()
                local v = self._data and rawget(self._data, "CameraRotation")
                return typeof(v) == "Vector2" and v or Vector2.zero
            end
            function st:RebuildItems()
                local rawItems = self:GetItemsRaw()
                local keep = {}
                for idx, it in pairs(rawItems) do
                    keep[it] = true
                    if not self._itemByInner[it] then
                        local info = rawget(it, "Info")
                        local tp = info and info.Type
                        local wrapped
                        if tp == "Gun" then wrapped = makeGunWrapper(it, idx)
                        elseif tp == "Melee" then wrapped = makeMeleeWrapper(it, idx)
                        else wrapped = { __type = tp or "Other", Index = idx, Inner = it, Name = rawget(it, "Name"), Destroy = function() end }
                        end
                        table.insert(self._items, wrapped)
                        self._itemByInner[it] = wrapped
                        if wrapped.Name then self._itemByName[wrapped.Name] = wrapped end
                    else
                        self._itemByInner[it].Index = idx
                    end
                end
                for i = #self._items, 1, -1 do
                    local w = self._items[i]
                    if not keep[w.Inner] then
                        table.remove(self._items, i)
                        self._itemByInner[w.Inner] = nil
                        if w.Name then self._itemByName[w.Name] = nil end
                        w:Destroy()
                    end
                end
            end
            function st:GetItems()
                self:RebuildItems()
                return self._items
            end
            function st:GetEquipped()
                self:RebuildItems()
                local eq = self:GetEquippedItemRaw()
                return eq and self._itemByInner[eq] or nil
            end
            function st:EquippedGun()
                local eq = self:GetEquipped()
                return (eq and eq.__type == "Gun") and eq or nil
            end
            function st:EquippedMelee()
                local eq = self:GetEquipped()
                return (eq and eq.__type == "Melee") and eq or nil
            end
            function st:FindMeleeByName(n)
                self:RebuildItems()
                local w = self._itemByName[n]
                return (w and w.__type == "Melee") and w or nil
            end
            function st:GetEquippedAmmoState()
                local eq = self:GetEquipped()
                if eq and eq.__type == "Gun" then return eq:GetAmmo() > 0 end
                return nil
            end
            function st:Destroy() fTr:Destroy() end

            local itemAdded = rawget(inner, "ItemAdded")
            local itemRemoved = rawget(inner, "ItemRemoved")
            if itemAdded then fTr:Add(RivalsCore.connectGameSignal(itemAdded, function() st:RebuildItems() end)) end
            if itemRemoved then fTr:Add(RivalsCore.connectGameSignal(itemRemoved, function() st:RebuildItems() end)) end
            st:RebuildItems()

            tr:Add(st)
            reg.LocalState = st
            for _, rem in pairs(reg.StateByPlayer) do rem:SetLocalFighter(st) end
            reg.LocalStateSet:Fire(st)
        end

        local function buildRemoteFighter(plr, inner)
            local fTr = Trove.new()
            local localBindTrove = fTr:Extend()
            local data = rawget(inner, "Data") or {}
            local st = {
                _trove = fTr,
                _data = data,
                Inner = inner,
                Player = plr,
                Character = fTr:Add(makeCharacterContext(plr)),
                EnvironmentId = plr:GetAttribute("EnvironmentID"),
                IsEnemy = false,
                EnemyChanged = fTr:Add(Signal.new()),
            }
            fTr:Connect(plr:GetAttributeChangedSignal("EnvironmentID"), function()
                st.EnvironmentId = plr:GetAttribute("EnvironmentID")
            end)
            function st:SetLocalFighter(lf)
                localBindTrove:Clean()
                local function recompute()
                    local eid = st.EnvironmentId
                    local enemy = false
                    if eid ~= nil and lf and eid == lf.EnvironmentId then
                        local t1 = plr:GetAttribute("TeamID")
                        local t2 = lf.Player:GetAttribute("TeamID")
                        enemy = (t2 == nil) or (t1 ~= t2)
                    end
                    if enemy ~= st.IsEnemy then
                        st.IsEnemy = enemy
                        st.EnemyChanged:Fire(enemy)
                    end
                end
                recompute()
                localBindTrove:Connect(lf.EnvironmentIdChanged, recompute)
                localBindTrove:Connect(lf.Player:GetAttributeChangedSignal("TeamID"), recompute)
                localBindTrove:Connect(plr:GetAttributeChangedSignal("EnvironmentID"), recompute)
                localBindTrove:Connect(plr:GetAttributeChangedSignal("TeamID"), recompute)
            end
            function st:IsInvincible()
                local ent = rawget(self.Inner, "Entity")
                local d = ent and rawget(ent, "Data")
                return d ~= nil and rawget(d, "IsInvincible") == true
            end
            function st:GetCameraRotation()
                local v = self._data and rawget(self._data, "CameraRotation")
                return typeof(v) == "Vector2" and v or Vector2.zero
            end
            function st:GetItemsRaw() return rawget(self.Inner, "Items") or {} end
            function st:GetEquippedGunView()
                local eq = rawget(self.Inner, "EquippedItem")
                if not eq then return nil end
                local info = rawget(eq, "Info")
                if info and info.Type == "Gun" then
                    return { Name = rawget(eq, "Name"), IsRaycast = rawget(info, "IsRaycast") }
                end
                return nil
            end
            function st:IsDeflectingMelee()
                local eq = rawget(self.Inner, "EquippedItem")
                if not eq then return false end
                local info = rawget(eq, "Info")
                if not info or info.Type ~= "Melee" then return false end
                local cd = rawget(eq, "_deflect_cooldown")
                local defCd = rawget(info, "DeflectCooldown")
                return cd ~= nil and defCd ~= nil and tick() < (cd - defCd)
            end
            function st:GetEquippedMeleeName()
                local eq = rawget(self.Inner, "EquippedItem")
                if not eq then return nil end
                local info = rawget(eq, "Info")
                return (info and info.Type == "Melee") and rawget(eq, "Name") or nil
            end
            function st:GetEquippedAmmoState()
                local eq = rawget(self.Inner, "EquippedItem")
                if not eq then return nil end
                local info = rawget(eq, "Info")
                if info and info.Type == "Gun" then
                    local d = rawget(eq, "Data")
                    return (d and rawget(d, "Ammo") or 0) > 0
                end
                return nil
            end
            function st:Destroy() fTr:Destroy() end

            fTr:Connect(st.EnemyChanged, function(en)
                reg.EnemyByPlayer[plr] = en and st or nil
            end)
            tr:Add(st)
            reg.StateByPlayer[plr] = st
            if reg.LocalState then st:SetLocalFighter(reg.LocalState) end
            reg.EnemyByPlayer[plr] = st.IsEnemy and st or nil
            reg.RemoteStateAdded:Fire(st)
        end

        local function onFighterAdded(inner)
            local plr = rawget(inner, "Player")
            if not plr then return end
            if plr == LocalPlayer then
                if reg.LocalState then
                    reg.LocalStateRemoved:Fire(reg.LocalState)
                    tr:Remove(reg.LocalState)
                    reg.LocalState = nil
                end
                buildLocalFighter(plr, inner)
            else
                local old = reg.StateByPlayer[plr]
                if old then
                    reg.RemoteStateRemoved:Fire(old)
                    tr:Remove(old)
                    reg.StateByPlayer[plr] = nil
                    reg.EnemyByPlayer[plr] = nil
                end
                buildRemoteFighter(plr, inner)
            end
        end

        local function onFighterRemoved(inner)
            if reg.LocalState and reg.LocalState.Inner == inner then
                local ls = reg.LocalState
                reg.LocalState = nil
                reg.LocalStateRemoved:Fire(ls)
                tr:Remove(ls)
                return
            end
            local plr = rawget(inner, "Player")
            local old = plr and reg.StateByPlayer[plr]
            if old and old.Inner == inner then
                reg.StateByPlayer[plr] = nil
                reg.EnemyByPlayer[plr] = nil
                reg.RemoteStateRemoved:Fire(old)
                tr:Remove(old)
            end
        end

        local objAdded = rawget(fc, "ObjectAdded")
        local objRemoved = rawget(fc, "ObjectRemoved")
        if objAdded then tr:Add(RivalsCore.connectGameSignal(objAdded, onFighterAdded)) end
        if objRemoved then tr:Add(RivalsCore.connectGameSignal(objRemoved, onFighterRemoved)) end
        local map = rawget(fc, "_player_to_fighter")
        if type(map) == "table" then
            for _, f in pairs(map) do onFighterAdded(f) end
        end

        FighterSystem.Registry = reg
        return reg
    end

    function FighterSystem.destroy()
        if FighterSystem.Registry then
            FighterSystem.Registry._trove:Destroy()
            FighterSystem.Registry = nil
        end
    end
    return FighterSystem
end)()

-- ═══════════════════════════════════════════════════════════
-- RAGEBOT SYSTEM (PORTED FROM KICIA REBUILD jA..jO + gA + cs + cI + g_)
-- ═══════════════════════════════════════════════════════════
local RagebotSystem = (function()
    local RagebotSystem = {}
    local RNG = Random.new()
    local originalFallenHeight = workspace.FallenPartsDestroyHeight
    local enabled = false

    -- Ring generator (jL)
    local Ring = {}
    do
        local function rand32()
            return RNG:NextInteger(0, 65535) * 65536 + RNG:NextInteger(0, 65535)
        end
        local s1, s2, s3, s4 = rand32(), rand32(), rand32(), rand32()
        local function hash2(a, b)
            local x = (bit32.bxor(a, b, s1) + s2) % 4294967296
            local y = (bit32.bxor(x, bit32.lrotate(x, 7)) + s3) % 4294967296
            local z = (bit32.bxor(y, bit32.rrotate(y, 11)) + s4) % 4294967296
            return bit32.bxor(z, bit32.lrotate(z, 17))
        end
        local function makeBand(minV, maxV)
            local yMin = minV + 464
            return {
                Min = minV, Max = maxV, Cells = (maxV - minV) / 2048,
                YMin = yMin, YSpan = maxV - 464 - yMin + 1, Salt = rand32(),
            }
        end
        local normalBand = makeBand(65536, 524288)
        local immuneBand = makeBand(134217728, 1073741824)
        local function cellHash(band, cx, cz, tag)
            return hash2(bit32.bxor(cx, bit32.lshift(cz, 16)), bit32.bxor(tag, band.Salt))
        end
        local function cellPoint(band, cx, cz)
            local base = band.Min + 1024
            local ox = cellHash(band, cx, cz, 324508639) % 1121 - 560
            local oy = cellHash(band, cx, cz, 826366246) % band.YSpan
            local oz = cellHash(band, cx, cz, 610839776) % 1121 - 560
            return Vector3.new(base + cx * 2048 + ox, band.YMin + oy, base + cz * 2048 + oz)
        end
        local function sampleBand(band)
            local maxC = band.Cells - 1
            local center = cellPoint(band, RNG:NextInteger(0, maxC), RNG:NextInteger(0, maxC))
            local r = 200 * (RNG:NextNumber() ^ (1 / 3))
            local cosT = RNG:NextNumber(-1, 1)
            local sinT = math.sqrt(1 - cosT * cosT)
            local phi = RNG:NextNumber(0, math.pi * 2)
            local p = center + Vector3.new(r * sinT * math.cos(phi), r * cosT, r * sinT * math.sin(phi))
            return CFrame.new(p) * CFrame.fromOrientation(
                RNG:NextNumber(-math.pi, math.pi),
                RNG:NextNumber(-math.pi, math.pi),
                RNG:NextNumber(-math.pi, math.pi)
            )
        end
        function Ring.getImmune() return sampleBand(immuneBand) end
        function Ring.getNormal() return sampleBand(normalBand) end
    end

    local function randCircleCF(originPos, minR, maxR)
        local ang = RNG:NextNumber(0, math.pi * 2)
        local r = RNG:NextNumber(minR, maxR)
        local cf = CFrame.new(originPos + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r))
        return cf * CFrame.fromOrientation(RNG:NextNumber(0, math.pi * 2), RNG:NextNumber(0, math.pi * 2), RNG:NextNumber(0, math.pi * 2))
    end

    -- PartGlue (gA)
    local PartGlue = { _glueInfo = {}, _sourceToTarget = {} }
    local glueCF = CFrame.new(math.random(-100000, -10000), 100000, math.random(-100000, 10000))
    local function setPhysicsRef(ourPart, ref)
        if not RivalsCore.sethiddenproperty then return end
        local old = RivalsCore.getthreadidentity()
        RivalsCore.setthreadidentity(8)
        pcall(RivalsCore.sethiddenproperty, ourPart, "PhysicsRepRootRef", ref)
        RivalsCore.setthreadidentity(old)
    end
    local function restoreGlued(targetPart, info)
        local origCF = info.OriginalCFrame
        if info.OriginalPart1 and info.OriginalPart1ToTarget then
            origCF = info.OriginalPart1.CFrame * info.OriginalPart1ToTarget
        end
        if origCF then pcall(RivalsCore.rawNewIndex, targetPart, "CFrame", origCF) end
        if info.Weld and info.OriginalPart1 then pcall(RivalsCore.rawNewIndex, info.Weld, "Part1", info.OriginalPart1) end
        if info.OriginalAnchored ~= nil then pcall(RivalsCore.rawNewIndex, targetPart, "Anchored", info.OriginalAnchored) end
    end
    function PartGlue:Acquire(ourPart, targetPart)
        local info = self._glueInfo[targetPart]
        local ref = info and info.Reference or RivalsCore.InstanceHandle.new(targetPart)
        setPhysicsRef(ourPart, ref)
        local prevTarget = self._sourceToTarget[ourPart]
        if prevTarget ~= targetPart then
            if prevTarget then self:_Release(prevTarget) end
            if not self._glueInfo[targetPart] then
                local wc = RivalsCore.rawFindFirstChildOfClass(targetPart, "WeldConstraint")
                local origCF, origAnch, origP1ToTgt, origP1 = nil, nil, nil, nil
                if wc then
                    origCF = RivalsCore.rawIndex(targetPart, "CFrame") or targetPart.CFrame
                    origAnch = RivalsCore.rawIndex(targetPart, "Anchored")
                    if typeof(origAnch) ~= "boolean" then origAnch = targetPart.Anchored end
                    origP1 = RivalsCore.rawIndex(wc, "Part1") or wc.Part1
                    if origP1 and origCF then
                        origP1ToTgt = origP1.CFrame:ToObjectSpace(origCF)
                        pcall(RivalsCore.rawNewIndex, wc, "Part1", nil)
                    end
                    pcall(RivalsCore.rawNewIndex, targetPart, "Anchored", true)
                end
                self._glueInfo[targetPart] = {
                    RefCount = 1, Reference = ref, Weld = wc,
                    OriginalPart1 = origP1, OriginalPart1ToTarget = origP1ToTgt,
                    OriginalCFrame = origCF, OriginalAnchored = origAnch,
                }
            else
                self._glueInfo[targetPart].RefCount = self._glueInfo[targetPart].RefCount + 1
            end
            self._sourceToTarget[ourPart] = targetPart
        end
        pcall(RivalsCore.rawNewIndex, targetPart, "CFrame", CFrame.new(glueCF.Position))
        return glueCF
    end
    function PartGlue:_Release(targetPart)
        local info = self._glueInfo[targetPart]
        if not info then return end
        info.RefCount = info.RefCount - 1
        if info.RefCount > 0 then return end
        restoreGlued(targetPart, info)
        self._glueInfo[targetPart] = nil
    end
    function PartGlue:Free(ourPart)
        local t = self._sourceToTarget[ourPart]
        if not t then return end
        self._sourceToTarget[ourPart] = nil
        self:_Release(t)
    end
    function PartGlue:DestroyAll()
        for t, info in pairs(self._glueInfo) do restoreGlued(t, info) end
        table.clear(self._glueInfo)
        table.clear(self._sourceToTarget)
    end

    -- RootDesync (cs)
    local RootDesync = { _rootPart = nil, _cframe = nil, _oldCFrame = nil, _boundId = nil }
    function RootDesync:Attach(rootPart)
        self:Detach()
        if not rootPart then return end
        self._rootPart = rootPart
        self._boundId = "Amethyst_RootDesync_" .. HttpService:GenerateGUID(false)
        RunService:BindToRenderStep(self._boundId, Enum.RenderPriority.First.Value, function()
            if self._oldCFrame and self._rootPart and self._rootPart.Parent then
                self._rootPart.CFrame = self._oldCFrame
                self._oldCFrame = nil
            end
        end)
    end
    function RootDesync:SetServerCFrame(cf)
        self._cframe = cf
        if self._oldCFrame and self._rootPart and self._rootPart.Parent then
            self._rootPart.CFrame = cf or self._oldCFrame
        end
    end
    function RootDesync:GetClientCFrame()
        if self._oldCFrame then return self._oldCFrame end
        return self._rootPart and self._rootPart.CFrame or CFrame.new()
    end
    function RootDesync:HeartbeatUpdate()
        if not self._cframe or not self._rootPart or not self._rootPart.Parent then return end
        if not self._oldCFrame then self._oldCFrame = self._rootPart.CFrame end
        self._rootPart.CFrame = self._cframe
    end
    function RootDesync:Detach()
        if self._oldCFrame and self._rootPart and self._rootPart.Parent then
            self._rootPart.CFrame = self._oldCFrame
            self._oldCFrame = nil
        end
        self._cframe = nil
        if self._boundId then
            pcall(function() RunService:UnbindFromRenderStep(self._boundId) end)
            self._boundId = nil
        end
        self._rootPart = nil
    end

    -- ViewAngleDriver (cI)
    local ViewAngles = { _payloadBySlot = {}, _winning = nil, _dirty = false, _jointsRestore = nil, _repRestore = nil, _restoreTask = nil }
    local function encodeAnglePayload(p)
        if p.Kind == "Unnormalized" then
            return utf8.char(math.clamp(p.Pitch, 0, 255)) .. utf8.char(math.clamp(p.Yaw, 0, 255))
        end
        return RivalsCore.encodeSingleAngle(math.rad(p.Pitch)) .. RivalsCore.encodeSingleAngle(math.rad(p.Yaw))
    end
    local function decodeAnglePayload(p)
        if p.Kind == "Unnormalized" then
            return Vector2.new(p.Pitch, p.Yaw) * math.pi * 2 / 256
        end
        local x = RivalsCore.decodeSingleAngle(RivalsCore.encodeSingleAngle(math.rad(p.Pitch)))
        local y = RivalsCore.decodeSingleAngle(RivalsCore.encodeSingleAngle(math.rad(p.Yaw)))
        return Vector2.new(x, y)
    end
    function ViewAngles:LoadHooks()
        local mod = RivalsCore.getModules()
        if not mod then return end
        if not self._jointsRestore and mod.ClientFighterCharacterJoints then
            local joints = mod.ClientFighterCharacterJoints
            local upd = rawget(joints, "Update")
            if type(upd) == "function" then
                self._jointsRestore = upd
                rawset(joints, "Update", function(selfJ, dt, stateTbl)
                    local cfc = rawget(selfJ, "ClientFighterCharacter")
                    local cf = cfc and rawget(cfc, "ClientFighter")
                    if cf and rawget(cf, "IsLocalPlayer") == true and ViewAngles._winning then
                        rawset(stateTbl, "CameraRotationRaw", decodeAnglePayload(ViewAngles._winning))
                    end
                    return upd(selfJ, dt, stateTbl)
                end)
            end
        end
        if not self._repRestore and mod.FighterController and debug and debug.getupvalues and debug.setupvalue then
            local fc = mod.FighterController
            local mt = getmetatable(fc)
            local idx = mt and rawget(mt, "__index")
            local loopFn = type(idx) == "table" and rawget(idx, "_CameraReplicationLoop")
            if type(loopFn) == "function" and mod.Utility then
                for k, uv in pairs(debug.getupvalues(loopFn)) do
                    if type(uv) == "table" then
                        local umt = getmetatable(uv)
                        local uidx = umt and rawget(umt, "__index")
                        if type(uidx) == "table" and type(rawget(uidx, "EncodeCameraRotation")) == "function" then
                            self._repRestore = { Fn = loopFn, Index = k, Orig = uv }
                            debug.setupvalue(loopFn, k, {
                                EncodeCameraRotation = function(_, rot)
                                    if next(ViewAngles._payloadBySlot) ~= nil then
                                        rawset(fc, "_replication_stopped", false)
                                        return rawget(fc, "_last_encoded_camera_rotation") or RivalsCore.encodeCameraRotation(rot)
                                    end
                                    return RivalsCore.encodeCameraRotation(rot)
                                end,
                            })
                            break
                        end
                    end
                end
            end
        end
    end
    function ViewAngles:Send(slot, payload)
        if self._payloadBySlot[slot] == payload then return end
        self._payloadBySlot[slot] = payload
        self._dirty = true
        local bestK, bestP = -math.huge, nil
        for k, v in pairs(self._payloadBySlot) do
            if k > bestK then bestK = k; bestP = v end
        end
        self._winning = bestP
        if self._restoreTask then pcall(task.cancel, self._restoreTask); self._restoreTask = nil end
        if self._winning then self:LoadHooks() end
    end
    function ViewAngles:Flush()
        if not self._dirty then return end
        self._dirty = false
        local mod = RivalsCore.getModules()
        local remote = mod and mod.UpdateCameraRotationRemote
        if not remote then return end
        if not self._winning then
            self._restoreTask = task.delay(0.05 + LocalPlayer:GetNetworkPing(), function()
                if self._winning then return end
                local cam = workspace.CurrentCamera
                if not cam then return end
                local rx, ry = cam.CFrame:ToOrientation()
                RivalsCore.fireServer2(remote, RivalsCore.encodeCameraRotation(Vector2.new(rx, ry)), nil)
            end)
            return
        end
        RivalsCore.fireServer2(remote, encodeAnglePayload(self._winning), nil)
    end
    function ViewAngles:ClearAndRevert()
        if self._restoreTask then pcall(task.cancel, self._restoreTask); self._restoreTask = nil end
        table.clear(self._payloadBySlot)
        self._winning = nil
        self._dirty = false
        local mod = RivalsCore.getModules()
        if self._jointsRestore and mod and mod.ClientFighterCharacterJoints then
            rawset(mod.ClientFighterCharacterJoints, "Update", self._jointsRestore)
            self._jointsRestore = nil
        end
        if self._repRestore and debug and debug.setupvalue then
            pcall(debug.setupvalue, self._repRestore.Fn, self._repRestore.Index, self._repRestore.Orig)
            self._repRestore = nil
        end
    end

    -- StateHook (g_) for forced crouch
    local StateHook = { _forced = {}, _restore = nil, _dummy = Color3.new() }
    do
        local initializedDummy = false
        local function ensureLoaded()
            if StateHook._restore then return true end
            local mod = RivalsCore.getModules()
            if not mod or not mod.MechanicsController or not mod.UpdateStateRemote then return false end
            if not initializedDummy then
                initializedDummy = true
                local proxy = {
                    Replication = {
                        Fighter = {
                            UpdateState = {
                                FireServer = function(_, enumByte, val, ...)
                                    local ov = StateHook._forced[enumByte]
                                    if ov ~= nil then val = ov end
                                    RivalsCore.fireServer(mod.UpdateStateRemote, enumByte, val, ...)
                                end,
                            },
                        },
                    },
                }
                RivalsCore.setrawmetatable(StateHook._dummy, { __index = function() return proxy end })
            end
            local mc = mod.MechanicsController
            local mt = getmetatable(mc)
            local idx = mt and rawget(mt, "__index")
            local fn = type(idx) == "table" and rawget(idx, "_UpdateServerState")
            if type(fn) ~= "function" or not debug or not debug.getupvalues or not debug.setupvalue then return false end
            local rs = game:GetService("ReplicatedStorage")
            for k, uv in pairs(debug.getupvalues(fn)) do
                if typeof(uv) == "Instance" and RivalsCore.compareinstances(uv, rs) then
                    debug.setupvalue(fn, k, StateHook._dummy)
                    StateHook._restore = { Fn = fn, Index = k, Orig = uv }
                    return true
                end
            end
            return false
        end
        function StateHook:SetForced(name, val)
            local b = RivalsCore.encodeEnum(name)
            if not b or self._forced[b] == val then return end
            if not ensureLoaded() then return end
            self._forced[b] = val
            local mod = RivalsCore.getModules()
            if mod and mod.UpdateStateRemote then
                RivalsCore.fireServer(mod.UpdateStateRemote, b, val)
            end
        end
        function StateHook:ClearForced(name)
            local b = RivalsCore.encodeEnum(name)
            if not b or self._forced[b] == nil then return end
            self._forced[b] = nil
            local mod = RivalsCore.getModules()
            if mod and mod.UpdateStateRemote and mod.MechanicsController then
                RivalsCore.fireServer(mod.UpdateStateRemote, b, rawget(mod.MechanicsController, name))
            end
        end
        function StateHook:Destroy()
            table.clear(self._forced)
            if self._restore and debug and debug.setupvalue then
                pcall(debug.setupvalue, self._restore.Fn, self._restore.Index, self._restore.Orig)
                self._restore = nil
            end
        end
    end

    -- RiotShield & Defense Helpers (jy, jz, jN)
    local function getRiotShieldSide(remoteFighter)
        local eqName = nil
        local eq = rawget(remoteFighter.Inner, "EquippedItem")
        if eq then eqName = rawget(eq, "Name") end
        if eqName == "Riot Shield" then
            local deg = math.deg(remoteFighter:GetCameraRotation().X)
            return (deg > 22 and deg < 91) and "Below" or "Above"
        end
        for _, it in pairs(remoteFighter:GetItemsRaw()) do
            if rawget(it, "Name") == "Riot Shield" then
                local deg = math.deg(remoteFighter:GetCameraRotation().X)
                return ((deg > 315 and deg < 360) or (deg > 0 and deg < 91)) and "Above" or "Below"
            end
        end
        return "None"
    end

    local function getLocalRiotShieldState(localState)
        local rs = localState:FindMeleeByName("Riot Shield")
        if not rs then return "None" end
        return rs:IsEquipped() and "Equipped" or "Unequipped"
    end

    local function getDefensiveCFrame(cf, rsState, remoteFighter, enemyRoot)
        if rsState == "Equipped" then
            return CFrame.new(cf.Position, enemyRoot.Position)
        elseif rsState == "Unequipped" then
            return CFrame.new(cf.Position, cf.Position + (cf.Position - enemyRoot.Position))
        elseif remoteFighter:GetEquippedMeleeName() == "Knife" then
            return CFrame.new(cf.Position) * CFrame.fromOrientation(
                RNG:NextNumber(0, math.pi * 2),
                RNG:NextNumber(0, math.pi * 2),
                RNG:NextNumber(0, math.pi * 2)
            )
        end
        return cf
    end

    local function getDefensiveViewAngles(rsState, remoteFighter)
        if rsState == "None" then return nil end
        local pitch = ((rsState == "Equipped") ~= (getRiotShieldSide(remoteFighter) ~= "Below")) and 90 or -90
        return { Kind = "Normalized", Pitch = pitch, Yaw = RNG:NextNumber(0, 360) }
    end

    -- SpatialLimitGate (jJ)
    local SpatialMeas = {}
    local function isPastSpatialLimit(pos)
        return math.abs(pos.X) >= 4194304 or math.abs(pos.Y) >= 4194304 or math.abs(pos.Z) >= 4194304
    end
    local function tickSpatialGate(target)
        local fs = target.FighterState
        local meas = SpatialMeas[fs]
        if not meas then meas = { ExpectedDuration = 1 }; SpatialMeas[fs] = meas end
        local now = os.clock()
        local hasAmmo = fs:GetEquippedAmmoState() ~= false
        if not isPastSpatialLimit(target.AliveState.RootPart.Position) then
            if meas.LimitEntryTime then
                if hasAmmo then meas.ExpectedDuration = now - meas.LimitEntryTime end
                meas.LimitEntryTime = nil
            end
            return false
        end
        if not meas.LimitEntryTime then meas.LimitEntryTime = now end
        if hasAmmo and (meas.ExpectedDuration - Config.Ragebot.Stability <= now - meas.LimitEntryTime) then
            return false
        end
        return true
    end

    -- ProjectileBreaker (jH)
    local PB = { _nextCd = -1, _envId = nil, _pool = {}, _processed = {}, _lastSurface = nil }
    local pbOverlap = OverlapParams.new()
    pbOverlap.FilterType = Enum.RaycastFilterType.Exclude
    pbOverlap.FilterDescendantsInstances = {}
    pcall(function() pbOverlap.BruteForceAllSlow = true end)
    local function isBadSurfacePart(p)
        return p.Name == "Barriers" or p:HasTag("OutOfBoundsPart") or p:HasTag("KillBrick")
    end
    local function closestSurfaceNormal(part, pt)
        local cp = part:GetClosestPointOnSurface(pt)
        local d = pt - cp
        if d.Magnitude < 1e-6 then return cp, nil end
        local dx = part:GetClosestPointOnSurface(pt + Vector3.xAxis * 0.05) - cp
        local dy = part:GetClosestPointOnSurface(pt + Vector3.yAxis * 0.05) - cp
        local dz = part:GetClosestPointOnSurface(pt + Vector3.zAxis * 0.05) - cp
        local n = dy:Cross(dx)
        if n.Magnitude < 1e-6 then n = dy:Cross(dz) end
        if n.Magnitude < 1e-6 then n = dx:Cross(dz) end
        if n.Magnitude < 1e-6 then return cp, nil end
        if n:Dot(d) < 0 then n = -n end
        return cp, n.Unit
    end
    local function tryMakeSurface(part)
        if part.Transparency == 1 then return nil end
        local sz = part.Size
        if sz.X * sz.Y * sz.Z < 64 then return nil end
        local dist = sz.Magnitude + 1000
        local cp, nrm
        for _ = 1, 5 do
            local c, n = closestSurfaceNormal(part, part.Position + RNG:NextUnitVector() * dist)
            if n and n.Y >= 0.98 then cp, nrm = c, n; break end
        end
        if not nrm then
            local c, n = closestSurfaceNormal(part, part.Position + Vector3.yAxis * dist)
            if n and n.Y >= 0.98 then cp, nrm = c, n end
        end
        if not nrm then return nil end
        local up = nrm.Unit
        local toP = part.Position - cp
        local proj = toP - up * toP:Dot(up)
        if proj.Magnitude < 0.0001 then
            local lv = part.CFrame.LookVector
            proj = lv - up * lv:Dot(up)
            if proj.Magnitude < 0.0001 then proj = Vector3.xAxis - up * up:Dot(Vector3.xAxis) end
        end
        local right = proj.Unit:Cross(up).Unit
        return { SurfacePosition = cp, Right = right, Up = up, Forward = up:Cross(right).Unit }
    end
    local function wave(minV, maxV, freq)
        return minV + (maxV - minV) * (math.sin(os.clock() * (math.pi * 2 * freq)) + 1) * 0.5
    end
    local function surfaceCF(surf, depthUp, depthFwd)
        return CFrame.fromMatrix(surf.SurfacePosition - surf.Up * 0.01 - surf.Up * depthUp + surf.Forward * depthFwd, surf.Right, surf.Up, -surf.Forward)
    end
    local function evasionRandomCF(clientCF, anchorFromChar, baseRad, randFactor)
        local pos = clientCF.Position
        local anchor = anchorFromChar and pos or Vector3.new(0, pos.Y, 0)
        local cf = randCircleCF(anchor, baseRad, baseRad + baseRad * randFactor)
        local p = cf.Position
        local axis = RNG:NextInteger(1, 3)
        local x, y, z = p.X, p.Y, p.Z
        if axis == 1 then x = 1073741824 elseif axis == 2 then y = 1073741824 else z = 1073741824 end
        return (cf - p) + Vector3.new(x, y, z)
    end
    function PB:BindEnv(eid)
        if self._envId == eid then return end
        self._envId = eid
        self._pool = {}
        self._processed = {}
        self._lastSurface = nil
        self._nextCd = -1
    end
    function PB:Compute(reg, clientCF)
        local rCfg = Config.Ragebot
        local dUp = wave(rCfg.PBDepthUpMin, rCfg.PBDepthUpMax, rCfg.PBDepthUpFrequency)
        local dFwd = wave(rCfg.PBDepthForwardMin, rCfg.PBDepthForwardMax, rCfg.PBDepthForwardFrequency)
        if os.clock() < self._nextCd and self._lastSurface then
            return surfaceCF(self._lastSurface, dUp, dFwd)
        end
        local hasThreat = false
        for _, rem in pairs(reg.EnemyByPlayer) do
            local gv = rem:GetEquippedGunView()
            if gv and not gv.IsRaycast and gv.Name == "Slingshot" then hasThreat = true; break end
        end
        if not hasThreat then
            self._lastSurface = nil
            return evasionRandomCF(clientCF, rCfg.PBFallbackAnchorFromChar, rCfg.PBFallbackBaseRadius, rCfg.PBFallbackRadiusRandFactor)
        end
        if self._envId and #self._pool < 30 then
            local checked = 0
            local midUp = (rCfg.PBDepthUpMin + rCfg.PBDepthUpMax) * 0.5
            local midFwd = (rCfg.PBDepthForwardMin + rCfg.PBDepthForwardMax) * 0.5
            local function checkPart(p)
                if not p:IsA("BasePart") or self._processed[p] then return end
                self._processed[p] = true
                checked = checked + 1
                local s = tryMakeSurface(p)
                if not s then return end
                local pos = surfaceCF(s, midUp, midFwd).Position
                for _, b in ipairs(workspace:GetPartBoundsInBox(CFrame.new(pos), Vector3.new(5, 5, 5), pbOverlap)) do
                    if isBadSurfacePart(b) then return end
                end
                table.insert(self._pool, s)
            end
            for _, root in ipairs(CollectionService:GetTagged("RaycastWhitelist" .. tostring(self._envId))) do
                if not isBadSurfacePart(root) then
                    checkPart(root)
                    if checked >= 64 or #self._pool >= 30 then break end
                    for _, desc in ipairs(root:GetDescendants()) do
                        if not isBadSurfacePart(desc) then
                            checkPart(desc)
                            if checked >= 64 or #self._pool >= 30 then break end
                        end
                    end
                end
                if checked >= 64 or #self._pool >= 30 then break end
            end
        end
        if #self._pool >= 30 then
            local picked = self._pool[RNG:NextInteger(1, #self._pool)]
            self._lastSurface = picked
            self._nextCd = os.clock() + rCfg.PBRepositionInterval
            return surfaceCF(picked, dUp, dFwd)
        end
        return evasionRandomCF(clientCF, rCfg.PBFallbackAnchorFromChar, rCfg.PBFallbackBaseRadius, rCfg.PBFallbackRadiusRandFactor)
    end

    -- Strategies & Reload Transport (jA, jC, jD, jE, jK, jM, jO)
    local hitscanLockUntil, meleeLockUntil = nil, nil
    local meleeHitboxUntil, meleeCooldownUntil, gluedMeleePart = -1, -1, nil
    local reloadGun, reloadReadyAt, reloadAckDeadline, pendingDepletionAmmo = nil, nil, nil, nil
    local lastDefensiveViewAngles = nil

    local function shouldFireLock(isHitscan, canFire, duration)
        local now = os.clock()
        local cur = isHitscan and hitscanLockUntil or meleeLockUntil
        local locked = (cur ~= nil and now < cur)
        if canFire then
            if isHitscan then hitscanLockUntil = now + duration else meleeLockUntil = now + duration end
        end
        return locked or canFire
    end

    local function lookHorizontalCF(pos, lookTarget)
        local d = Vector3.new(lookTarget.X - pos.X, 0, lookTarget.Z - pos.Z)
        if d.Magnitude < 0.001 then d = Vector3.new(0, 0, -1) end
        return CFrame.lookAt(pos, pos + d, Vector3.new(0, -1, 0))
    end

    local hitAboveOrigin = { ["\0"] = -9e37, ["\1"] = 0, ["\2"] = 0, ["\3"] = -math.pi / 2, ["\4"] = math.pi, ["\5"] = math.pi }
    local hitAboveLook   = { ["\0"] = 0, ["\1"] = -9e7, ["\2"] = 0, ["\3"] = -math.pi / 2, ["\4"] = math.pi, ["\5"] = math.pi }
    local hitBelowOrigin = { ["\0"] = -9e37, ["\1"] = 0, ["\2"] = 0, ["\3"] =  math.pi / 2, ["\4"] = math.pi, ["\5"] = math.pi }
    local hitBelowLook   = { ["\0"] = 0, ["\1"] =  9e7, ["\2"] = 0, ["\3"] =  math.pi / 2, ["\4"] = math.pi, ["\5"] = math.pi }
    local zeroHitCF      = { ["\0"] = 0, ["\1"] = 1, ["\2"] = 0, ["\3"] = 0, ["\4"] = 0, ["\5"] = 0 }

    local function planHitscan(dt, target, gun, ourRoot, canFire)
        local hbHead = target.AliveState.HitboxHead
        local above = getRiotShieldSide(target.FighterState) ~= "Below"
        local off = above and Vector3.new(0, -0.7, 0.05) or Vector3.new(0, -3.85, 0.05)
        local glued = PartGlue:Acquire(ourRoot, hbHead)
        local cf = above and (glued + off) or lookHorizontalCF(glued.Position + off, hbHead.Position)
        if not shouldFireLock(true, canFire, dt * Config.Ragebot.ShootFrames) then
            return CFrame.new(math.random(-1e6, 1e6), math.random(5000, 10000), math.random(-1e6, 1e6)), nil
        end
        local eo = above and hitAboveOrigin or hitBelowOrigin
        local el = above and hitAboveLook or hitBelowLook
        return cf, function() gun:ShootEncoded(eo, el, hbHead, zeroHitCF) end
    end

    local function withAngles(tbl, r3, r4, r5)
        return { ["\0"] = tbl["\0"], ["\1"] = tbl["\1"], ["\2"] = tbl["\2"], ["\3"] = r3, ["\4"] = r4, ["\5"] = r5 }
    end
    local function planMelee(dt, target, melee, ourRoot, canFire)
        local hbHead = target.AliveState.HitboxHead
        local above = getRiotShieldSide(target.FighterState) ~= "Below"
        local off = above and Vector3.new(0, -0.7, 0.05) or Vector3.new(0, -3.85, 0.05)
        local glued = PartGlue:Acquire(ourRoot, hbHead)
        gluedMeleePart = ourRoot
        local cf = above and (glued + off) or lookHorizontalCF(glued.Position + off, hbHead.Position)
        local rx, ry, rz = target.AliveState.RootPart.CFrame:ToOrientation()
        local pitch = above and (-math.pi / 2) or (math.pi / 2)
        local eo = withAngles(above and hitAboveOrigin or hitBelowOrigin, pitch, ry, rz)
        local el = withAngles(above and hitAboveLook or hitBelowLook, pitch, ry, rz)
        local va = { Kind = "Normalized", Pitch = math.deg(rx), Yaw = math.deg(ry) }
        local now = os.clock()
        if now < meleeHitboxUntil then
            return cf, va, function() melee:HeavyAttackEncoded(eo, el, hbHead, zeroHitCF) end
        end
        if not shouldFireLock(false, canFire, dt * Config.Ragebot.ShootFrames) or now < meleeCooldownUntil then
            return CFrame.new(math.random(-1e7, -1e5), math.random(5000, 10000), math.random(-1e7, -1e5)), nil, nil
        end
        if melee.Name == "Knife" then
            meleeHitboxUntil = now + 0.625
            meleeCooldownUntil = now + 1.25
            return cf, va, function() melee:HeavyAttackEncoded(eo, el, hbHead, zeroHitCF) end
        end
        return cf, nil, function() melee:AttackEncoded(eo, el, hbHead, zeroHitCF) end
    end

    local function selectTarget(reg)
        local function valid(fs)
            if not fs.IsEnemy or fs:IsInvincible() then return false end
            if not fs.Character.State.Alive then return false end
            if fs:IsDeflectingMelee() then return false end
            return true
        end
        if Config.Ragebot.PrioritizeHackers then
            for plr, fs in pairs(reg.EnemyByPlayer) do
                if (plr:GetAttribute("AmethystHacker") or plr:GetAttribute("IsHacker")) and valid(fs) then
                    return { FighterState = fs, AliveState = fs.Character.State }
                end
            end
        end
        for _, fs in pairs(reg.EnemyByPlayer) do
            if valid(fs) then
                return { FighterState = fs, AliveState = fs.Character.State }
            end
        end
        return nil
    end

    local function hasAnyTargets(reg)
        for _, fs in pairs(reg.EnemyByPlayer) do
            if fs.IsEnemy and not fs:IsInvincible() and fs.Character.State.Alive and not fs:IsDeflectingMelee() then
                return true
            end
        end
        return false
    end

    local function selectWeaponAction(ls)
        local rCfg = Config.Ragebot
        local enabledMap = { Primary = rCfg.UsePrimary, Secondary = rCfg.UseSecondary, Melee = rCfg.UseMelee }
        local prioMap = { Primary = 1, Secondary = 2, Melee = 3 }
        local onEmpty = rCfg.OnEmpty
        local bestAtk, bestAtkPrio = nil, math.huge
        local bestRel, bestRelPrio = nil, math.huge
        local anyEnabled = false

        for _, item in ipairs(ls:GetItems()) do
            local slot = (item.Index == 1 and "Primary") or (item.Index == 2 and "Secondary") or (item.Index == 3 and "Melee") or nil
            if slot and enabledMap[slot] then
                anyEnabled = true
                local p = prioMap[slot] or math.huge
                if item.__type == "Gun" and item:GetAmmo() == 0 then
                    if item:GetAmmoReserve() > 0 and p < bestRelPrio then
                        if onEmpty == "Reload" then bestAtk = item; bestAtkPrio = p
                        else bestRel = item; bestRelPrio = p end
                    end
                elseif bestAtk == nil or p < bestAtkPrio then
                    bestAtk = item; bestAtkPrio = p
                end
            end
        end

        if not anyEnabled then return nil end
        if bestAtk then
            local emptyGun = (bestAtk.__type == "Gun") and (bestAtk:GetAmmo() == 0)
            if bestAtk:IsEquipped() then
                return { Type = emptyGun and "Reload" or "Attack", Item = bestAtk }
            end
            return { Type = "Swap", Item = bestAtk }
        end
        if onEmpty == "Swap" then return nil end
        if bestRel then
            if bestRel:IsEquipped() then return { Type = "Reload", Item = bestRel } end
            return { Type = "Swap", Item = bestRel }
        end
        return nil
    end

    local function clearReloadTransport()
        reloadGun = nil; reloadReadyAt = nil; reloadAckDeadline = nil; pendingDepletionAmmo = nil
    end

    local function resetState()
        clearReloadTransport()
        lastDefensiveViewAngles = nil
        StateHook:ClearForced("IsCrouching")
        hitscanLockUntil = nil; meleeLockUntil = nil
        meleeHitboxUntil = -1; meleeCooldownUntil = -1
        if gluedMeleePart then PartGlue:Free(gluedMeleePart); gluedMeleePart = nil end
        PartGlue:DestroyAll()
        PB:ResetState()
        RootDesync:SetServerCFrame(nil)
        ViewAngles:Send(20, nil)
    end
    function PB:ResetState() self._nextCd = -1; self._lastSurface = nil end

    local function evadePlan(reg, clientCF, mode)
        if mode == "Off" then return {} end
        if mode == "ProjectileBreaker" then
            return { CFrame = PB:Compute(reg, clientCF), ShouldSkipDefense = true }
        end
        local rCfg = Config.Ragebot
        return { CFrame = evasionRandomCF(clientCF, rCfg.AnchorFromCharacter, rCfg.BaseRadius, rCfg.RadiusRandomFactor) }
    end

    local function translocateCF(clientCF, hasTgt)
        if not hasTgt then return randCircleCF(clientCF.Position, 10000, 1e9) end
        for _, p in ipairs(CollectionService:GetTagged("OutOfBoundsPart")) do
            if p:GetAttribute("KillDelay") == 0 then
                return p.CFrame * CFrame.new(0, -p.Size.Y / 2 + Config.Ragebot.TranslocateOffset, 0)
            end
        end
        return randCircleCF(clientCF.Position, 10000, 1e9)
    end

    local function planReloadTransport(ls, action)
        local now = os.clock()
        if reloadGun then
            if ls:EquippedGun() ~= reloadGun or (action and (action.Type == "Swap" or action.Type == "Attack") and action.Item ~= reloadGun) then
                clearReloadTransport(); return nil
            end
            if reloadGun:IsReloading() then
                reloadReadyAt = nil; pendingDepletionAmmo = nil; reloadAckDeadline = nil
                return { CFrame = Ring.getImmune(), ShouldSkipDefense = true }
            end
            local ammo = reloadGun:GetAmmo()
            if pendingDepletionAmmo ~= nil then
                local ackExpired = (not reloadAckDeadline) or (now >= reloadAckDeadline)
                local refilled = (ammo > 0) or (reloadGun:GetAmmoReserve() <= 0)
                if refilled then
                    if ackExpired or reloadGun:GetExpectedAmmoAfterPendingShots() > 0 then
                        clearReloadTransport(); return nil
                    end
                    return { CFrame = Ring.getImmune(), ShouldSkipDefense = true }
                end
                pendingDepletionAmmo = nil; reloadAckDeadline = nil
            end
            if ammo > 0 or reloadGun:GetAmmoReserve() <= 0 then
                clearReloadTransport(); return nil
            end
            if not reloadReadyAt then reloadReadyAt = now + RivalsCore.getEstimatedReplicationDelay() end
            local p = { CFrame = Ring.getImmune(), ShouldSkipDefense = true }
            if now >= reloadReadyAt and (not reloadAckDeadline or now >= reloadAckDeadline) then
                p.WeaponAction = function()
                    if reloadGun:Reload() then
                        reloadAckDeadline = os.clock() + RivalsCore.getEstimatedRemoteDelay() + RivalsCore.getEstimatedReplicationDelay()
                    end
                end
            end
            return p
        end
        if action and action.Type == "Reload" then
            reloadGun = action.Item; reloadReadyAt = nil; reloadAckDeadline = nil; pendingDepletionAmmo = nil
            return { CFrame = Ring.getImmune(), ShouldSkipDefense = true }
        end
        return nil
    end

    function RagebotSystem.SetEnabled(v)
        if enabled == v then return end
        enabled = v
        pcall(RivalsCore.rawNewIndex, workspace, "FallenPartsDestroyHeight", v and (0/0) or originalFallenHeight)
        pcall(RivalsCore.setfflag, "DFIntS2PhysicsSenderRate", v and "120" or "15")
        pcall(RivalsCore.setfflag, "DFIntAssemblyHistoryBufferSize", v and "2147483648" or "15")
        pcall(RivalsCore.setfflag, "DFIntAssemblyHistorySkipSize", v and "0" or "8")
        if not v then resetState() end
    end

    local attachedRoot = nil
    function RagebotSystem.Heartbeat(dt)
        local reg = FighterSystem.init()
        if not reg then return end
        local ls = reg.LocalState
        if not ls or not ls.Character.State.Alive or ls.EnvironmentId == nil then
            if attachedRoot then RootDesync:Detach(); attachedRoot = nil end
            resetState()
            return
        end
        local root = ls.Character.State.RootPart
        if attachedRoot ~= root then
            attachedRoot = root
            RootDesync:Attach(root)
        end
        PB:BindEnv(ls.EnvironmentId)

        if not Config.Ragebot.Enabled then
            if enabled then RagebotSystem.SetEnabled(false) end
            return
        end
        if not enabled then RagebotSystem.SetEnabled(true) end

        RootDesync:HeartbeatUpdate()
        local clientCF = RootDesync:GetClientCFrame()
        local mode = Config.Ragebot.EvasionMode
        local action = selectWeaponAction(ls)

        if mode == "Translocate" and reloadGun == nil and (action == nil or action.Type ~= "Reload") then
            StateHook:SetForced("IsCrouching", false)
            RootDesync:SetServerCFrame(translocateCF(clientCF, hasAnyTargets(reg)))
            ViewAngles:Flush()
            return
        end

        local target = selectTarget(reg)
        local plan = planReloadTransport(ls, action)
        if not plan then
            if not action then
                plan = evadePlan(reg, clientCF, mode)
            elseif action.Type == "Swap" then
                local it = action.Item
                plan = evadePlan(reg, clientCF, mode)
                plan.WeaponAction = function() it:Equip() end
            elseif action.Type == "Reload" then
                plan = { CFrame = Ring.getImmune(), ShouldSkipDefense = true }
            elseif not target then
                plan = evadePlan(reg, clientCF, mode)
            else
                local canFire = not tickSpatialGate(target)
                local it = action.Item
                if it.__type == "Gun" then
                    if it:IsReloading() then
                        plan = { CFrame = Ring.getImmune(), ShouldSkipDefense = true }
                    else
                        local cf, act = planHitscan(dt, target, it, root, canFire)
                        plan = { CFrame = cf, WeaponAction = act, ShouldForceCrouch = true, IsAimPose = (act ~= nil) }
                    end
                elseif it.__type == "Melee" then
                    local cf, va, act = planMelee(dt, target, it, root, canFire)
                    plan = { CFrame = cf, ViewAngles = va, WeaponAction = act, ShouldSkipDefense = true, ShouldForceCrouch = true }
                else
                    plan = {}
                end
            end
        end

        -- ApplyPlan
        local cf = plan.CFrame
        if cf == nil or target == nil or plan.ShouldSkipDefense then
            RootDesync:SetServerCFrame(cf)
            ViewAngles:Send(20, plan.ViewAngles)
        else
            local rsState = getLocalRiotShieldState(ls)
            local defCF = getDefensiveCFrame(cf, rsState, target.FighterState, target.AliveState.RootPart)
            RootDesync:SetServerCFrame(defCF)
            if plan.IsAimPose then
                lastDefensiveViewAngles = getDefensiveViewAngles(rsState, target.FighterState)
            end
            ViewAngles:Send(20, plan.ViewAngles or lastDefensiveViewAngles)
        end

        if reloadGun and not reloadReadyAt and pendingDepletionAmmo == nil and not reloadGun:IsReloading() then
            reloadReadyAt = os.clock() + RivalsCore.getEstimatedReplicationDelay()
        end
        if plan.ShouldForceCrouch then
            StateHook:SetForced("IsCrouching", true)
        else
            StateHook:ClearForced("IsCrouching")
        end

        local eqGun = ls:EquippedGun()
        local ammoBefore = eqGun and eqGun:GetAmmo() or 0
        local reqBefore = eqGun and eqGun.ShotRequestCount or 0
        if plan.WeaponAction then
            plan.WeaponAction()
            if eqGun and (eqGun.ShotRequestCount - reqBefore) > 0 and eqGun:GetExpectedAmmoAfterPendingShots() <= 0 then
                RootDesync:SetServerCFrame(Ring.getImmune())
                local now = os.clock()
                reloadGun = eqGun
                reloadReadyAt = now + RivalsCore.getEstimatedReplicationDelay()
                pendingDepletionAmmo = ammoBefore
                reloadAckDeadline = now + RivalsCore.getEstimatedRemoteDelay() + RivalsCore.getEstimatedReplicationDelay()
            end
        end
        ViewAngles:Flush()
    end

    function RagebotSystem.GetServerCFrame()
        return RootDesync._cframe or (RootDesync._rootPart and RootDesync._rootPart.CFrame) or nil
    end

    function RagebotSystem.Destroy()
        RagebotSystem.SetEnabled(false)
        RootDesync:Detach()
        attachedRoot = nil
        PartGlue:DestroyAll()
        ViewAngles:ClearAndRevert()
        StateHook:Destroy()
        table.clear(SpatialMeas)
    end
    return RagebotSystem
end)()

-- ═══════════════════════════════════════════════════════════
-- HITSOUND & HIT FEEDBACK SYSTEM (PORTED FROM KICIA PlayerHit gQ/gP/gM/gL/gK/gu/dv)
-- ═══════════════════════════════════════════════════════════
local HitsoundSystem = (function()
    local HitsoundSystem = {}
    HitsoundSystem.Presets = {
        { Name = "AR2 Head", SoundId = "rbxassetid://2062016772" },
        { Name = "AR2 Body", SoundId = "rbxassetid://2062015952" },
        { Name = "AR2 Limb", SoundId = "rbxassetid://6659353525" },
        { Name = "BB HitM", SoundId = "rbxassetid://4645745735" },
        { Name = "BB Kill", SoundId = "rbxassetid://2636743632" },
        { Name = "PD Head", SoundId = "rbxassetid://4585351098" },
        { Name = "PD Body", SoundId = "rbxassetid://4585364605" },
        { Name = "Neverlose", SoundId = "rbxassetid://6607204501" },
        { Name = "Gamesense", SoundId = "rbxassetid://4817809188" },
        { Name = "Baimware", SoundId = "rbxassetid://3124331820" },
        { Name = "Steve", SoundId = "rbxassetid://4965083997" },
        { Name = "Body", SoundId = "rbxassetid://3213738472" },
        { Name = "Ding", SoundId = "rbxassetid://7149516994" },
        { Name = "Mario", SoundId = "rbxassetid://2815207981" },
        { Name = "Mario 2", SoundId = "rbxassetid://5709456554" },
        { Name = "Minecraft", SoundId = "rbxassetid://4018616850" },
        { Name = "Among Us", SoundId = "rbxassetid://5700183626" },
        { Name = "Button", SoundId = "rbxassetid://12221967" },
        { Name = "Oof", SoundId = "rbxassetid://4792539171" },
        { Name = "Sparkle", SoundId = "rbxassetid://132463144859699" },
        { Name = "Osu", SoundId = "rbxassetid://7149919358" },
        { Name = "Osu Combobreak", SoundId = "rbxassetid://3547118594" },
        { Name = "Bambi", SoundId = "rbxassetid://8437203821" },
        { Name = "Click", SoundId = "rbxassetid://8053704437" },
        { Name = "Snow", SoundId = "rbxassetid://6455527632" },
        { Name = "Stone", SoundId = "rbxassetid://3581383408" },
        { Name = "Rust", SoundId = "rbxassetid://5043539486" },
        { Name = "Splat", SoundId = "rbxassetid://12222152" },
        { Name = "Bell", SoundId = "rbxassetid://6534947240" },
        { Name = "Slime", SoundId = "rbxassetid://6916371803" },
        { Name = "Saber", SoundId = "rbxassetid://8415678813" },
        { Name = "Bat", SoundId = "rbxassetid://3333907347" },
        { Name = "Bubble", SoundId = "rbxassetid://6534947588" },
        { Name = "Pick", SoundId = "rbxassetid://1347140027" },
        { Name = "Pop", SoundId = "rbxassetid://18803667669" },
        { Name = "EmptyGun", SoundId = "rbxassetid://203691822" },
        { Name = "Bamboo", SoundId = "rbxassetid://3769434519" },
        { Name = "Stomp", SoundId = "rbxassetid://200632875" },
        { Name = "Bag", SoundId = "rbxassetid://364942410" },
        { Name = "Hitmarker", SoundId = "rbxassetid://1129547534" },
        { Name = "LaserSlash", SoundId = "rbxassetid://199145497" },
        { Name = "RailGunF", SoundId = "rbxassetid://199145534" },
        { Name = "Bruh", SoundId = "rbxassetid://4275842574" },
        { Name = "Crit", SoundId = "rbxassetid://296102734" },
        { Name = "Bonk", SoundId = "rbxassetid://3765689841" },
        { Name = "Clink", SoundId = "rbxassetid://711751971" },
        { Name = "CoD", SoundId = "rbxassetid://160432334" },
        { Name = "Lazer Beam", SoundId = "rbxassetid://130791043" },
        { Name = "Windows", SoundId = "rbxassetid://9066167010" },
        { Name = "HL Med Kit", SoundId = "rbxassetid://4720445506" },
        { Name = "HL Door", SoundId = "rbxassetid://4996094887" },
        { Name = "HL Crowbar", SoundId = "rbxassetid://546410481" },
        { Name = "HL Revolver", SoundId = "rbxassetid://1678424590" },
        { Name = "HL Elevator", SoundId = "rbxassetid://237877850" },
        { Name = "TF2 HitSound", SoundId = "rbxassetid://3455144981" },
        { Name = "TF2", SoundId = "rbxassetid://8255306220" },
        { Name = "TF2 Squasher", SoundId = "rbxassetid://3466981613" },
        { Name = "TF2 Retro", SoundId = "rbxassetid://3466984142" },
        { Name = "TF2 Space", SoundId = "rbxassetid://3466982899" },
        { Name = "TF2 Vortex", SoundId = "rbxassetid://3466980212" },
        { Name = "TF2 Beepo", SoundId = "rbxassetid://3466987025" },
        { Name = "TF2 Bat", SoundId = "rbxassetid://3333907347" },
        { Name = "TF2 Pow", SoundId = "rbxassetid://679798995" },
        { Name = "TF2 You Suck", SoundId = "rbxassetid://1058417264" },
        { Name = "Quake Hitsound", SoundId = "rbxassetid://4868633804" },
        { Name = "Fart", SoundId = "rbxassetid://131314452" },
        { Name = "Fart2", SoundId = "rbxassetid://6367774932" },
        { Name = "FortniteGuns", SoundId = "rbxassetid://3008769599" },
        { Name = "Crickets", SoundId = "rbxassetid://2101148" },
        { Name = "ScreamingKid", SoundId = "rbxassetid://5980352978" },
        { Name = "BitchBot", SoundId = "rbxassetid://5709456554" },
        { Name = "BitchBot Head", SoundId = "rbxassetid://5043539486" },
        { Name = "BitchBot Body", SoundId = "rbxassetid://3744371342" },
        { Name = "Minecraft Experience", SoundId = "rbxassetid://1053296915" },
        { Name = "BameWare", SoundId = "rbxassetid://7898991882" },
        { Name = "Fatality", SoundId = "rbxassetid://7347423703" },
        { Name = "Fatality MKX", SoundId = "rbxassetid://6721975770" },
        { Name = "Fatality Original", SoundId = "rbxassetid://158012252" },
        { Name = "Doublekill 1", SoundId = "rbxassetid://1950547222" },
        { Name = "Doublekill 2", SoundId = "rbxassetid://130819307" },
        { Name = "Killing Spree 1", SoundId = "rbxassetid://723054723" },
        { Name = "Killing Spree 2", SoundId = "rbxassetid://937898383" },
        { Name = "Sit Dog", SoundId = "rbxassetid://7349055654" },
        { Name = "Csgo", SoundId = "rbxassetid://5764885315" },
        { Name = "Bop", SoundId = "rbxassetid://8829676038" },
        { Name = "Grenade Hit", SoundId = "rbxassetid://5684745272" },
        { Name = "KillTrocity", SoundId = "rbxassetid://6818544945" },
        { Name = "Double Kill", SoundId = "rbxassetid://6818527307" },
        { Name = "Triple kill", SoundId = "rbxassetid://6818526855" },
        { Name = "Over Kill", SoundId = "rbxassetid://6818526995" },
        { Name = "Kill Tacular", SoundId = "rbxassetid://6818527070" },
        { Name = "Kill Imanjaro", SoundId = "rbxassetid://6818527258" },
        { Name = "Kill Tastrophe", SoundId = "rbxassetid://6818526916" },
        { Name = "Kill Pocalypse", SoundId = "rbxassetid://6818527144" },
        { Name = "Kill Ionaire", SoundId = "rbxassetid://6818527200" },
        { Name = "Killing Spree", SoundId = "rbxassetid://6822465178" },
        { Name = "Killing Frenzy", SoundId = "rbxassetid://6822465319" },
        { Name = "Carrier Kill", SoundId = "rbxassetid://7139067012" },
        { Name = "Clutch Kill", SoundId = "rbxassetid://7379106527" },
        { Name = "Taco Bell", SoundId = "rbxassetid://5689199277" },
        { Name = "Kombat", SoundId = "rbxassetid://8527433497" },
        { Name = "Headshot", SoundId = "rbxassetid://8418469749" },
        { Name = "Elevator", SoundId = "rbxassetid://8322227967" },
    }
    HitsoundSystem.PresetNames = {}
    local soundIdByName = {}
    for _, entry in ipairs(HitsoundSystem.Presets) do
        table.insert(HitsoundSystem.PresetNames, entry.Name)
        soundIdByName[entry.Name] = entry.SoundId
    end
    table.sort(HitsoundSystem.PresetNames)
    table.insert(HitsoundSystem.PresetNames, 1, "Custom")

    local function normalizeSoundId(v)
        if type(v) ~= "string" then return nil end
        local s = v:match("^%s*(.-)%s*$")
        if s == "" then return nil end
        if s:match("^%d+$") then return "rbxassetid://" .. s end
        return s
    end

    function HitsoundSystem.ResolveSoundId(isHead)
        local cfg = Config.Hitsound
        local name = isHead and cfg.HeadSound or cfg.BodySound
        if name == "Custom" then
            return normalizeSoundId(isHead and cfg.CustomHeadSound or cfg.CustomBodySound)
        end
        return soundIdByName[name]
    end

    function HitsoundSystem.Preload(id)
        if not id then return end
        task.spawn(function()
            local s = Instance.new("Sound")
            s.SoundId = id
            pcall(function() ContentProvider:PreloadAsync({ s }) end)
            s:Destroy()
        end)
    end

    function HitsoundSystem.PlaySound(soundId, volume, pitch)
        if not soundId then return end
        local s = Instance.new("Sound")
        s.Volume = volume or 1
        s.PlaybackSpeed = pitch or 1
        s.SoundId = soundId
        s.PlayOnRemove = true
        s.Parent = SoundService
        s:Destroy()
    end

    -- Hit Chams (gK)
    local activeChams = {}
    local materialMap = {
        Ghost = Enum.Material.SmoothPlastic,
        ForceField = Enum.Material.ForceField,
        Neon = Enum.Material.Neon,
        SmoothPlastic = Enum.Material.SmoothPlastic,
        Glass = Enum.Material.Glass,
    }
    local function spawnHitChams(char, color, transp, dur, matName)
        if not char then return end
        local mat = materialMap[matName] or Enum.Material.ForceField
        local parts = {}
        for _, ch in ipairs(char:GetChildren()) do
            if ch:IsA("BasePart") and ch.Name ~= "HumanoidRootPart" and ch.Transparency < 1 then
                local p = Instance.new("Part")
                p.Material = mat
                p.Color = color
                p.Anchored = true
                p.CanCollide = false
                p.Transparency = transp
                p.CFrame = ch.CFrame
                p.Size = ch.Size
                p.Parent = workspace
                table.insert(parts, p)
            end
        end
        if #parts > 0 then
            table.insert(activeChams, { Parts = parts, Elapsed = 0, Duration = math.max(dur, 0.05), BaseTransp = transp })
        end
    end

    -- Side Gradient Hit Flash (gL)
    local flashGui, leftFlashHolder, rightFlashHolder
    local activeFlashes = {}
    local function ensureFlashGui()
        if flashGui and flashGui.Parent then return end
        flashGui = Instance.new("ScreenGui")
        flashGui.Name = "Amethyst_HitFlash"
        flashGui.IgnoreGuiInset = true
        flashGui.ResetOnSpawn = false
        flashGui.DisplayOrder = 9500
        flashGui.Parent = RivalsCore.gethui()
        local function mkSide(ax, px)
            local f = Instance.new("Frame", flashGui)
            f.BackgroundTransparency = 1
            f.BorderSizePixel = 0
            f.AnchorPoint = Vector2.new(ax, 0.5)
            f.Position = UDim2.fromScale(px, 0.5)
            f.Size = UDim2.fromScale(0, 1)
            return f
        end
        leftFlashHolder = mkSide(0, 0)
        rightFlashHolder = mkSide(1, 1)
    end
    local function playHitFlash(color, dur)
        ensureFlashGui()
        dur = math.clamp(dur or 1.0, 0.1, 3.0)
        while #activeFlashes > 14 do
            local old = table.remove(activeFlashes, 1)
            if old and old.Frame then pcall(function() old.Frame:Destroy() end) end
        end
        local function mkBand(parent, isRight)
            local f = Instance.new("Frame", parent)
            f.AnchorPoint = Vector2.new(isRight and 1 or 0, 0.5)
            f.Position = UDim2.fromScale(isRight and 1 or 0, 0.5)
            f.Size = UDim2.new(0, 140, 1, 0)
            f.BackgroundColor3 = color
            f.BackgroundTransparency = 0.55
            f.BorderSizePixel = 0
            local g = Instance.new("UIGradient", f)
            g.Rotation = isRight and 180 or 0
            g.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.45),
                NumberSequenceKeypoint.new(0.4, 0.78),
                NumberSequenceKeypoint.new(1, 1),
            })
            return f
        end
        table.insert(activeFlashes, { Frame = mkBand(leftFlashHolder, false), Elapsed = 0, Duration = dur })
        table.insert(activeFlashes, { Frame = mkBand(rightFlashHolder, true), Elapsed = 0, Duration = dur })
    end

    local function handleHit(dmg, partName, targetChar)
        local cfg = Config.Hitsound
        if not cfg.Enabled then return end
        local isHead = (partName == "Head")
        if cfg.SoundEnabled then
            local sid = HitsoundSystem.ResolveSoundId(isHead)
            if sid then
                local vol = isHead and cfg.HeadVolume or cfg.BodyVolume
                local pit = isHead and cfg.HeadPitch or cfg.BodyPitch
                HitsoundSystem.PlaySound(sid, vol, pit)
            end
        end
        if cfg.NotifyEnabled and targetChar then
            local plr = Players:GetPlayerFromCharacter(targetChar)
            local uname = plr and plr.Name or targetChar.Name
            local dname = plr and plr.DisplayName or uname
            local dmgStr = tostring(math.round((dmg or 0) * 10) / 10)
            local msg = (cfg.NotifyText or "Hit %DNAME% (%NAME%) for %DMG% in %PART%"):gsub("%%(%w+)%%", {
                NAME = uname, DNAME = dname, PART = partName, DMG = dmgStr
            })
            task.spawn(function() Notify("Hit Feedback", msg, "info", 2.2) end)
        end
        if cfg.HitFlashEnabled then
            playHitFlash(cfg.HitFlashColor, cfg.HitFlashDuration)
        end
        if cfg.ChamsEnabled and targetChar then
            spawnHitChams(targetChar, cfg.ChamsColor, cfg.ChamsTransparency, cfg.ChamsDuration, cfg.ChamsMaterial)
        end
    end

    -- Hooks: NoGameHitsound (gP) + ReplicatedController._ObjectChanged (dv)
    local noGameRestore = nil
    local repHookRestore = nil
    local function syncHooks()
        local mod = RivalsCore.getModules()
        if not mod then return end
        local cfg = Config.Hitsound
        -- DisableGameSound hook
        if mod.ClientViewModel then
            if cfg.Enabled and cfg.DisableGameSound then
                if not noGameRestore then
                    local orig = rawget(mod.ClientViewModel, "PlayHitmarkerSound")
                    if type(orig) == "function" then
                        noGameRestore = orig
                        rawset(mod.ClientViewModel, "PlayHitmarkerSound", function() end)
                    end
                end
            elseif noGameRestore then
                rawset(mod.ClientViewModel, "PlayHitmarkerSound", noGameRestore)
                noGameRestore = nil
            end
        end
        -- ReplicatedController._ObjectChanged hook for DamageNumberEffect
        if mod.ReplicatedController then
            if cfg.Enabled and not repHookRestore then
                local orig = rawget(mod.ReplicatedController, "_ObjectChanged")
                if type(orig) == "function" then
                    repHookRestore = orig
                    rawset(mod.ReplicatedController, "_ObjectChanged", function(selfObj, objId, enumByte, ...)
                        if Config.Hitsound.Enabled and type(objId) == "string" then
                            local enumName = RivalsCore.decodeEnum(enumByte)
                            if enumName == "DamageNumberEffect" then
                                local reg = FighterSystem.init()
                                local ls = reg and reg.LocalState
                                if ls and objId == ls.ObjectId then
                                    local args = table.pack(...)
                                    local targetPart = args[1]
                                    local targetChar = targetPart and targetPart.Parent
                                    if targetChar then
                                        local isHead = (args[3] == true)
                                        task.spawn(handleHit, args[2], isHead and "Head" or "Body", targetChar)
                                    end
                                end
                            end
                        end
                        return coroutine.wrap(orig)(selfObj, objId, enumByte, ...)
                    end)
                end
            elseif not cfg.Enabled and repHookRestore then
                rawset(mod.ReplicatedController, "_ObjectChanged", repHookRestore)
                repHookRestore = nil
            end
        end
    end

    function HitsoundSystem.Refresh()
        syncHooks()
        HitsoundSystem.Preload(HitsoundSystem.ResolveSoundId(true))
        HitsoundSystem.Preload(HitsoundSystem.ResolveSoundId(false))
    end

    function HitsoundSystem.PreRender(dt)
        for i = #activeChams, 1, -1 do
            local c = activeChams[i]
            c.Elapsed = c.Elapsed + dt
            local alpha = math.clamp(c.Elapsed / c.Duration, 0, 1)
            local t = c.BaseTransp + (1 - c.BaseTransp) * alpha
            for _, p in ipairs(c.Parts) do
                if p and p.Parent then p.Transparency = t end
            end
            if alpha >= 1 then
                for _, p in ipairs(c.Parts) do pcall(function() p:Destroy() end) end
                table.remove(activeChams, i)
            end
        end
        for i = #activeFlashes, 1, -1 do
            local f = activeFlashes[i]
            f.Elapsed = f.Elapsed + dt
            local a = math.clamp(f.Elapsed / f.Duration, 0, 1)
            if f.Frame and f.Frame.Parent then
                f.Frame.BackgroundTransparency = 0.55 + 0.45 * a
            end
            if a >= 1 then
                if f.Frame then pcall(function() f.Frame:Destroy() end) end
                table.remove(activeFlashes, i)
            end
        end
    end

    function HitsoundSystem.Destroy()
        local mod = RivalsCore.getModules()
        if noGameRestore and mod and mod.ClientViewModel then
            rawset(mod.ClientViewModel, "PlayHitmarkerSound", noGameRestore)
            noGameRestore = nil
        end
        if repHookRestore and mod and mod.ReplicatedController then
            rawset(mod.ReplicatedController, "_ObjectChanged", repHookRestore)
            repHookRestore = nil
        end
        for _, c in ipairs(activeChams) do
            for _, p in ipairs(c.Parts) do pcall(function() p:Destroy() end) end
        end
        table.clear(activeChams)
        for _, f in ipairs(activeFlashes) do
            if f.Frame then pcall(function() f.Frame:Destroy() end) end
        end
        table.clear(activeFlashes)
        if flashGui then pcall(function() flashGui:Destroy() end); flashGui = nil end
    end
    return HitsoundSystem
end)()

-- ═══════════════════════════════════════════════════════════
-- IDENTITY SPOOFER SYSTEM (PORTED FROM KICIA PlayerSpoofer bL..b6 + jj..jt + d9 + dR)
-- ═══════════════════════════════════════════════════════════
local IdentitySpooferSystem = (function()
    local IdentitySpooferSystem = {}
    local Trove = RivalsCore.Trove
    local rootTrove = nil
    local function getSpoofCfg(plr)
        if plr == LocalPlayer or plr == LocalPlayer.UserId then
            return Config.IdentitySpoofer
        end
        return Config.IdentitySpooferOthers
    end

    -- 1. Name & DisplayName GUI Spoofer (bL + bU + bV + bZ)
    local nameWatchers = {}
    local function replaceLiteral(str, findStr, repStr)
        if findStr == "" or findStr == repStr then return str, 0 end
        local out, pos, count = {}, 1, 0
        while true do
            local s, e = str:find(findStr, pos, true)
            if not s then break end
            if pos < s then table.insert(out, str:sub(pos, s - 1)) end
            table.insert(out, repStr)
            count = count + 1
            pos = e + 1
        end
        if count == 0 then return str, 0 end
        if pos <= #str then table.insert(out, str:sub(pos)) end
        return table.concat(out), count
    end
    local function buildNameCandidates()
        local list = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            local cfg = getSpoofCfg(plr)
            local presName = (cfg.NameEnabled and cfg.Name ~= "") and cfg.Name or plr.Name
            local presDisp = (cfg.DisplayNameEnabled and cfg.DisplayName ~= "") and cfg.DisplayName or plr.DisplayName
            if presDisp ~= plr.DisplayName then
                table.insert(list, { Player = plr, Find = plr.DisplayName, Replace = presDisp })
            end
            if presName ~= plr.Name then
                table.insert(list, { Player = plr, Find = plr.Name, Replace = presName })
            end
        end
        table.sort(list, function(a, b) return #a.Find > #b.Find end)
        return list
    end
    local currentCandidates = {}
    local function applyTextSpoof(lbl)
        local w = nameWatchers[lbl]
        if not w then return end
        local cur = lbl.Text
        if w.SpoofedText and cur == w.SpoofedText then return end
        w.OriginalText = cur
        local txt = cur
        local changed = false
        for _, c in ipairs(currentCandidates) do
            local nextTxt, n = replaceLiteral(txt, c.Find, c.Replace)
            if n > 0 then txt = nextTxt; changed = true end
        end
        if changed and txt ~= cur then
            w.SpoofedText = txt
            lbl.Text = txt
        else
            w.SpoofedText = nil
        end
    end
    local function watchTextObject(obj)
        if not (obj:IsA("TextLabel") or obj:IsA("TextButton")) then return end
        if nameWatchers[obj] then applyTextSpoof(obj); return end
        local entry = { OriginalText = obj.Text, SpoofedText = nil }
        nameWatchers[obj] = entry
        entry.TextConn = obj:GetPropertyChangedSignal("Text"):Connect(function() applyTextSpoof(obj) end)
        entry.DestConn = obj.Destroying:Connect(function()
            if entry.TextConn then entry.TextConn:Disconnect() end
            if entry.DestConn then entry.DestConn:Disconnect() end
            nameWatchers[obj] = nil
        end)
        applyTextSpoof(obj)
    end

    -- 2. GUI Thumbnail Spoofer (b5)
    local imgWatchers = {}
    local function rewriteThumbUrl(url, idMap)
        local key
        if url:sub(1, 11) == "rbxthumb://" then key = "id"
        elseif url:find("roblox%.com/[%w%-]+%-thumbnail", 1, false) then key = "userId"
        else return nil end
        local changed = false
        local out = url:gsub(key .. "=(%d+)", function(d)
            local uid = tonumber(d)
            local rep = uid and idMap[uid]
            if rep then changed = true; return key .. "=" .. tostring(rep) end
            return key .. "=" .. d
        end)
        return changed and out or nil
    end
    local currentAvatarMap = {}
    local function applyThumbSpoof(img)
        local w = imgWatchers[img]
        if not w then return end
        local cur = img.Image
        if w.SpoofedImage and cur == w.SpoofedImage then return end
        w.OriginalImage = cur
        local rep = rewriteThumbUrl(cur, currentAvatarMap)
        if rep and rep ~= cur then
            w.SpoofedImage = rep
            img.Image = rep
        else
            w.SpoofedImage = nil
        end
    end
    local function watchImageObject(obj)
        if not (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) then return end
        if imgWatchers[obj] then applyThumbSpoof(obj); return end
        local entry = { OriginalImage = obj.Image, SpoofedImage = nil }
        imgWatchers[obj] = entry
        entry.ImgConn = obj:GetPropertyChangedSignal("Image"):Connect(function() applyThumbSpoof(obj) end)
        entry.DestConn = obj.Destroying:Connect(function()
            if entry.ImgConn then entry.ImgConn:Disconnect() end
            if entry.DestConn then entry.DestConn:Disconnect() end
            imgWatchers[obj] = nil
        end)
        applyThumbSpoof(obj)
    end

    local function forEachGuiRoot(tr, onRoot)
        local cg = RivalsCore.cloneref(game:GetService("CoreGui"))
        local function hookRoot(inst)
            if not inst then return end
            onRoot(inst)
            tr:Connect(inst.DescendantAdded, onRoot)
            for _, d in ipairs(inst:GetDescendants()) do onRoot(d) end
        end
        tr:Add(task.spawn(function() hookRoot(cg:WaitForChild("RobloxGui", 5)) end))
        tr:Add(task.spawn(function() hookRoot(cg:WaitForChild("ExperienceChat", 5)) end))
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if pg then
            tr:Add(task.spawn(function() hookRoot(pg:WaitForChild("MainGui", 10)) end))
            local function checkSg(sg)
                if not sg:IsA("SurfaceGui") then return end
                if sg.Name == "LeaderboardGui" then
                    local list = sg:FindFirstChild("List")
                    if list then hookRoot(list:FindFirstChild("Container")) end
                elseif sg.Name:match("^QueuePadBoardGuiQueue") then
                    local mf = sg:FindFirstChild("MainFrame")
                    if mf then hookRoot(mf:FindFirstChild("TeamSlotContainer")) end
                end
            end
            for _, c in ipairs(pg:GetChildren()) do checkSg(c) end
            tr:Connect(pg.ChildAdded, checkSg)
        end
        local function hookPlayerChar(p)
            if p.Character then hookRoot(p.Character) end
            tr:Connect(p.CharacterAdded, hookRoot)
        end
        for _, p in ipairs(Players:GetPlayers()) do hookPlayerChar(p) end
        tr:Connect(Players.PlayerAdded, hookPlayerChar)
    end

    local guiRootTrove = nil
    local function syncGuiSpoofers()
        currentCandidates = buildNameCandidates()
        table.clear(currentAvatarMap)
        for _, plr in ipairs(Players:GetPlayers()) do
            local cfg = getSpoofCfg(plr)
            local uid = cfg.AvatarEnabled and tonumber(cfg.AvatarUserId) or nil
            if uid then currentAvatarMap[plr.UserId] = uid end
        end
        local needNames = (#currentCandidates > 0)
        local needThumbs = (next(currentAvatarMap) ~= nil)
        if needNames or needThumbs then
            if not guiRootTrove then
                guiRootTrove = Trove.new()
                forEachGuiRoot(guiRootTrove, function(inst)
                    if #currentCandidates > 0 then watchTextObject(inst) end
                    if next(currentAvatarMap) ~= nil then watchImageObject(inst) end
                end)
            else
                for obj in pairs(nameWatchers) do applyTextSpoof(obj) end
                for obj in pairs(imgWatchers) do applyThumbSpoof(obj) end
            end
        elseif guiRootTrove then
            guiRootTrove:Destroy(); guiRootTrove = nil
            for obj, entry in pairs(nameWatchers) do
                if entry.TextConn then entry.TextConn:Disconnect() end
                if entry.DestConn then entry.DestConn:Disconnect() end
                if entry.SpoofedText and obj.Parent and obj.Text == entry.SpoofedText then
                    obj.Text = entry.OriginalText
                end
            end
            table.clear(nameWatchers)
            for obj, entry in pairs(imgWatchers) do
                if entry.ImgConn then entry.ImgConn:Disconnect() end
                if entry.DestConn then entry.DestConn:Disconnect() end
                if entry.SpoofedImage and obj.Parent and obj.Image == entry.SpoofedImage then
                    obj.Image = entry.OriginalImage
                end
            end
            table.clear(imgWatchers)
        end
    end

    -- 3. 3D Character Avatar Spoof (b_ + b1) + DuelerCloneSpoof (b4)
    local charSpoofs = {}
    local descCache = {}
    local duelerDummy = Color3.new()
    local duelerRestore = nil
    local function applyCharacterAvatar(plr)
        local cfg = getSpoofCfg(plr)
        local desiredId = cfg.AvatarEnabled and tonumber(cfg.AvatarUserId) or nil
        local existing = charSpoofs[plr]
        if existing and existing.UserId == desiredId and existing.Character == plr.Character then return end
        if existing then existing.Restore(); charSpoofs[plr] = nil end
        if not desiredId or not plr.Character then return end

        local char = plr.Character
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        local cancelled = false
        local stashed, added, origColors = {}, {}, {}
        local head = char:FindFirstChild("Head")
        local origHead = head and { Transparency = head.Transparency, MeshId = head:IsA("MeshPart") and head.MeshId or nil, TextureID = head:IsA("MeshPart") and head.TextureID or nil } or nil
        local stashedHeadDecor, addedHeadDecor = {}, {}

        local function restoreChar()
            cancelled = true
            if char.Parent == nil then return end
            for _, a in ipairs(added) do pcall(function() a:Destroy() end) end
            for _, s in ipairs(stashed) do pcall(function() s.Parent = char end) end
            for part, col in pairs(origColors) do
                if part.Parent then pcall(function() part.Color = col end) end
            end
            for _, d in ipairs(addedHeadDecor) do pcall(function() d:Destroy() end) end
            if head and head.Parent then
                for _, d in ipairs(stashedHeadDecor) do pcall(function() d.Parent = head end) end
                if origHead then
                    head.Transparency = origHead.Transparency
                    if head:IsA("MeshPart") and origHead.MeshId then
                        head.MeshId = origHead.MeshId; head.TextureID = origHead.TextureID
                    end
                end
            end
        end
        charSpoofs[plr] = { UserId = desiredId, Character = char, Restore = restoreChar }

        task.spawn(function()
            local desc = descCache[desiredId]
            if not desc then
                local ok, d = pcall(Players.GetHumanoidDescriptionFromUserIdAsync, Players, desiredId)
                if not ok or not d or cancelled then return end
                desc = d; descCache[desiredId] = d
            end
            local okM, model = pcall(Players.CreateHumanoidModelFromDescriptionAsync, Players, desc, hum.RigType)
            if not okM or not model or cancelled or char.Parent == nil then
                if model then pcall(function() model:Destroy() end) end
                return
            end
            for _, ch in ipairs(char:GetChildren()) do
                if ch:IsA("BasePart") then origColors[ch] = ch.Color
                elseif ch:IsA("Accessory") or ch:IsA("Shirt") or ch:IsA("Pants") or ch:IsA("ShirtGraphic") then
                    table.insert(stashed, ch); ch.Parent = nil
                end
            end
            for _, ch in ipairs(model:GetChildren()) do
                if ch:IsA("Accessory") then
                    ch.Parent = nil
                    local h = ch:FindFirstChild("Handle")
                    if h and h:IsA("BasePart") then
                        for _, w in ipairs(h:GetChildren()) do
                            if w:IsA("Weld") or w:IsA("WeldConstraint") or w:IsA("ManualWeld") then w:Destroy() end
                        end
                        local att = h:FindFirstChildOfClass("Attachment")
                        local tgtAtt = att and char:FindFirstChild(att.Name, true)
                        if tgtAtt and tgtAtt:IsA("Attachment") and tgtAtt.Parent and tgtAtt.Parent:IsA("BasePart") then
                            h.Anchored = false
                            local w = Instance.new("Weld")
                            w.Name = "AccessoryWeld"; w.Part0 = h; w.Part1 = tgtAtt.Parent
                            w.C0 = att.CFrame; w.C1 = tgtAtt.CFrame; w.Parent = h
                        end
                    end
                    ch.Parent = char; table.insert(added, ch)
                elseif ch:IsA("Shirt") or ch:IsA("Pants") or ch:IsA("ShirtGraphic") then
                    ch.Parent = char; table.insert(added, ch)
                elseif ch:IsA("BasePart") then
                    local tp = char:FindFirstChild(ch.Name)
                    if tp and tp:IsA("BasePart") then tp.Color = ch.Color end
                end
            end
            local srcHead = model:FindFirstChild("Head")
            if srcHead and head and srcHead:IsA("BasePart") and head:IsA("BasePart") then
                for _, d in ipairs(head:GetChildren()) do
                    if d:IsA("Decal") or d:IsA("SurfaceAppearance") or d:IsA("SpecialMesh") then
                        table.insert(stashedHeadDecor, d); d.Parent = nil
                    end
                end
                for _, d in ipairs(srcHead:GetChildren()) do
                    if d:IsA("Decal") or d:IsA("SurfaceAppearance") or d:IsA("SpecialMesh") then
                        d.Parent = head; table.insert(addedHeadDecor, d)
                    end
                end
                head.Transparency = srcHead.Transparency
                if srcHead:IsA("MeshPart") and head:IsA("MeshPart") then
                    head.MeshId = srcHead.MeshId; head.TextureID = srcHead.TextureID
                end
            end
            model:Destroy()
        end)
    end

    local function syncDuelerSpoof()
        local mod = RivalsCore.getModules()
        if not mod or not mod.ClientDueler or not debug or not debug.getupvalues or not debug.setupvalue then return end
        if next(currentAvatarMap) ~= nil then
            if not duelerRestore then
                local fn = rawget(mod.ClientDueler, "_PreloadCharacterModel")
                if type(fn) == "function" then
                    local proxy = {
                        GetHumanoidDescriptionFromUserIdAsync = function(_, uid)
                            return Players:GetHumanoidDescriptionFromUserIdAsync(currentAvatarMap[uid] or uid)
                        end,
                        CreateHumanoidModelFromDescriptionAsync = function(_, desc, rig, asset)
                            return Players:CreateHumanoidModelFromDescriptionAsync(desc, rig, asset)
                        end,
                    }
                    RivalsCore.setrawmetatable(duelerDummy, { __index = function(_, k) return proxy[k] end })
                    for k, uv in pairs(debug.getupvalues(fn)) do
                        if typeof(uv) == "Instance" and RivalsCore.compareinstances(uv, Players) then
                            debug.setupvalue(fn, k, duelerDummy)
                            duelerRestore = { Fn = fn, Index = k, Orig = uv }
                            break
                        end
                    end
                end
            end
        elseif duelerRestore then
            pcall(debug.setupvalue, duelerRestore.Fn, duelerRestore.Index, duelerRestore.Orig)
            duelerRestore = nil
        end
    end

    -- 4. AttributeSink (ji + jj) & LeaderstatSink (jl + jm)
    local attrGuards = {} -- [plr][attr] = { Orig, Spoofed, IsWriting, Conn }
    local function setGuardedAttr(plr, attr, enable, val)
        attrGuards[plr] = attrGuards[plr] or {}
        local g = attrGuards[plr][attr]
        if not enable then
            if g then
                if g.Conn then g.Conn:Disconnect() end
                if plr.Parent then pcall(function() plr:SetAttribute(attr, g.Orig) end) end
                attrGuards[plr][attr] = nil
            end
            return
        end
        if not g then
            g = { Orig = plr:GetAttribute(attr), IsWriting = false, Spoofed = val }
            g.Conn = plr:GetAttributeChangedSignal(attr):Connect(function()
                if g.IsWriting then return end
                g.Orig = plr:GetAttribute(attr)
                g.IsWriting = true
                if g.Spoofed ~= nil then plr:SetAttribute(attr, g.Spoofed) end
                g.IsWriting = false
            end)
            attrGuards[plr][attr] = g
        end
        g.Spoofed = val
        g.IsWriting = true
        plr:SetAttribute(attr, val)
        g.IsWriting = false
    end

    local eloGuards = {}
    local function setGuardedEloLeaderstat(plr)
        local cfg = getSpoofCfg(plr)
        local g = eloGuards[plr]
        if not cfg.RankedEloEnabled then
            if g then
                if g.Conn then g.Conn:Disconnect() end
                if g.Inst and g.Inst.Parent then pcall(function() g.Inst.Value = g.Orig end) end
                eloGuards[plr] = nil
            end
            return
        end
        if not g then
            task.spawn(function()
                local cl = plr:FindFirstChild("CustomLeaderstats") or plr:WaitForChild("CustomLeaderstats", 5)
                local ce = cl and (cl:FindFirstChild("Current ELO") or cl:WaitForChild("Current ELO", 5))
                if not ce or not plr.Parent then return end
                local curCfg = getSpoofCfg(plr)
                if not curCfg.RankedEloEnabled then return end
                local guard = { Inst = ce, Orig = ce.Value, IsWriting = false, Spoofed = curCfg.RankedElo }
                guard.Conn = ce:GetPropertyChangedSignal("Value"):Connect(function()
                    if guard.IsWriting then return end
                    guard.Orig = ce.Value
                    guard.IsWriting = true
                    if guard.Spoofed ~= nil then ce.Value = guard.Spoofed end
                    guard.IsWriting = false
                end)
                eloGuards[plr] = guard
                guard.IsWriting = true; ce.Value = curCfg.RankedElo; guard.IsWriting = false
            end)
        else
            g.Spoofed = cfg.RankedElo
            g.IsWriting = true
            if g.Inst and g.Inst.Parent then g.Inst.Value = cfg.RankedElo end
            g.IsWriting = false
        end
    end

    -- 5. LocalPingHook (jq + jr), DataHook (dR + jo + js + jt), RequestDataHook (d9 + jn), LeaderboardRankHook (jh + jk)
    local pingRestore = nil
    local pingRanges = { Low = { 150, 160 }, Medium = { 60, 75 }, High = { 17, 25 } }
    local function syncPingHook()
        local mod = RivalsCore.getModules()
        if not mod or not mod.Utility or not debug or not debug.getupvalues or not debug.setupvalue then return end
        local cfg = Config.IdentitySpoofer
        if cfg.PingEnabled then
            if not pingRestore then
                local mt = getmetatable(mod.Utility)
                local idx = mt and rawget(mt, "__index")
                local fn = type(idx) == "table" and rawget(idx, "GetLocalConnectionPing")
                if type(fn) == "function" then
                    local fakePlayers = {
                        LocalPlayer = {
                            GetNetworkPing = function()
                                local r = pingRanges[Config.IdentitySpoofer.PingMode] or pingRanges.Low
                                return math.random(r[1], r[2]) / 1000
                            end,
                        },
                    }
                    for k, uv in pairs(debug.getupvalues(fn)) do
                        if typeof(uv) == "Instance" and RivalsCore.compareinstances(uv, Players) then
                            debug.setupvalue(fn, k, fakePlayers)
                            pingRestore = { Fn = fn, Index = k, Orig = uv }
                            break
                        end
                    end
                end
            end
        elseif pingRestore then
            pcall(debug.setupvalue, pingRestore.Fn, pingRestore.Index, pingRestore.Orig)
            pingRestore = nil
        end
    end

    local dataRestore = nil
    local dataSpoofFields = {}
    local function syncDataHook()
        local mod = RivalsCore.getModules()
        local pdc = mod and mod.PlayerDataController
        if not pdc then return end
        local cfg = Config.IdentitySpoofer
        if cfg.KeysEnabled then dataSpoofFields.WeaponKeys = function() return Config.IdentitySpoofer.Keys end else dataSpoofFields.WeaponKeys = nil end
        if cfg.EventCurrencyEnabled then dataSpoofFields.EventCurrency = function() return Config.IdentitySpoofer.EventCurrency end else dataSpoofFields.EventCurrency = nil end
        if cfg.RankedEloEnabled then
            dataSpoofFields.Seasons = function()
                local orig = dataRestore and rawget(dataRestore.Inner, "Seasons") or nil
                local sl = mod.SeasonLibrary
                local curS = sl and rawget(sl, "CurrentSeason")
                if type(orig) ~= "table" or not curS then return orig end
                local sName = rawget(curS, "Name")
                local uName = rawget(sl, "UNIVERSAL_ELO_NAME")
                local cloned = table.clone(orig)
                local sEntry = rawget(cloned, sName)
                sEntry = sEntry and table.clone(sEntry) or {}
                local rp = rawget(sEntry, "RankedPerformances")
                rp = rp and table.clone(rp) or {}
                local uEntry = rawget(rp, uName)
                uEntry = uEntry and table.clone(uEntry) or {}
                uEntry.CurrentELO = Config.IdentitySpoofer.RankedElo
                rp[uName] = uEntry
                sEntry.RankedPerformances = rp
                cloned[sName] = sEntry
                return cloned
            end
        else
            dataSpoofFields.Seasons = nil
        end

        local curData = rawget(pdc, "CurrentData")
        if curData and not dataRestore and next(dataSpoofFields) ~= nil then
            local inner = rawget(curData, "Data")
            if type(inner) == "table" then
                rawset(curData, "Data", setmetatable({}, {
                    __index = function(_, key)
                        local s = dataSpoofFields[key]
                        if type(s) == "function" then return s() end
                        if s ~= nil then return s end
                        return rawget(inner, key)
                    end,
                    __newindex = function(_, k, v) rawset(inner, k, v) end,
                }))
                dataRestore = { Current = curData, Inner = inner }
            end
        elseif dataRestore and next(dataSpoofFields) == nil then
            rawset(dataRestore.Current, "Data", dataRestore.Inner)
            dataRestore = nil
        end

        if curData then
            local vce = rawget(curData, "_value_changed_events")
            if type(vce) == "table" then
                for _, field in ipairs({ "WeaponKeys", "EventCurrency", "Seasons" }) do
                    if rawget(vce, field) then RivalsCore.fireGameSignal(rawget(vce, field)) end
                end
            end
        end
    end

    local reqDummy, reqRestore = Color3.new(), nil
    local function syncRequestProfileHook()
        local mod = RivalsCore.getModules()
        if not mod or not mod.ViewProfile or not mod.RequestProfileFunction or not debug or not debug.getupvalues or not debug.setupvalue then return end
        local l, o = Config.IdentitySpoofer, Config.IdentitySpooferOthers
        local need = l.LevelEnabled or l.CasualWinsEnabled or l.RankedWinsEnabled or l.CasualWinPctEnabled or l.RankedWinPctEnabled or l.RankedEloEnabled or l.FavoriteMapEnabled
                  or o.LevelEnabled or o.CasualWinsEnabled or o.RankedWinsEnabled or o.CasualWinPctEnabled or o.RankedWinPctEnabled or o.RankedEloEnabled or o.FavoriteMapEnabled
        if need then
            if not reqRestore then
                local mt = getmetatable(mod.ViewProfile)
                local idx = mt and rawget(mt, "__index")
                local fetch = idx and rawget(idx, "Fetch")
                if type(fetch) == "function" then
                    local proxy = {
                        Misc = {
                            RequestProfile = {
                                InvokeServer = function(_, plrArg)
                                    local ok, res = pcall(mod.RequestProfileFunction.InvokeServer, mod.RequestProfileFunction, plrArg)
                                    if not ok then return nil end
                                    if type(res) == "table" then
                                        local cfg = getSpoofCfg(plrArg)
                                        if cfg.LevelEnabled then res.Level = cfg.Level end
                                        if cfg.CasualWinsEnabled then res.CasualWins = cfg.CasualWins end
                                        if cfg.RankedWinsEnabled then res.RankedWins = cfg.RankedWins end
                                        if cfg.CasualWinPctEnabled then res.CasualWinPercent = cfg.CasualWinPct / 100 end
                                        if cfg.RankedWinPctEnabled then res.RankedWinPercent = cfg.RankedWinPct / 100 end
                                        if cfg.RankedEloEnabled then res.RankedCurrentELO = cfg.RankedElo end
                                        if cfg.FavoriteMapEnabled then res.FavoriteMap = cfg.FavoriteMap end
                                    end
                                    return res
                                end,
                            },
                        },
                    }
                    RivalsCore.setrawmetatable(reqDummy, { __index = function() return proxy end })
                    local rs = game:GetService("ReplicatedStorage")
                    for k, uv in pairs(debug.getupvalues(fetch)) do
                        if typeof(uv) == "Instance" and RivalsCore.compareinstances(uv, rs) then
                            debug.setupvalue(fetch, k, reqDummy)
                            reqRestore = { Fn = fetch, Index = k, Orig = uv }
                            break
                        end
                    end
                end
            end
        elseif reqRestore then
            pcall(debug.setupvalue, reqRestore.Fn, reqRestore.Index, reqRestore.Orig)
            reqRestore = nil
        end
    end

    local lbRankRestore, lbSerialsRestore = nil, nil
    local function syncLeaderboardHook()
        local mod = RivalsCore.getModules()
        if not mod or not mod.LeaderboardController or not mod.SeasonLibrary then return end
        local lc, sl = mod.LeaderboardController, mod.SeasonLibrary
        local l, o = Config.IdentitySpoofer, Config.IdentitySpooferOthers
        local needRank = l.LeaderboardRankEnabled or o.LeaderboardRankEnabled
        if needRank then
            if not lbRankRestore and debug and debug.getconstants and debug.setconstant then
                local mt = getmetatable(lc)
                local idx = mt and rawget(mt, "__index")
                local getRank = type(idx) == "table" and rawget(idx, "GetRankingByUserID")
                local getHigh = rawget(sl, "GetHighestELOLeaderboardRanking")
                if type(getRank) == "function" and type(getHigh) == "function" then
                    for k, c in pairs(debug.getconstants(getHigh)) do
                        if c == "GetRankingByUserID" then
                            lbRankRestore = { Fn = getHigh, Index = k, Orig = c }
                            debug.setconstant(getHigh, k, "GetRankingByUserID\0amethyst")
                            rawset(lc, "GetRankingByUserID\0amethyst", function(selfLc, board, uid)
                                if board == "Highest ELO" and uid ~= nil then
                                    local cfg = getSpoofCfg(uid)
                                    if cfg.LeaderboardRankEnabled then return cfg.LeaderboardRank end
                                end
                                return RivalsCore.callIdentity2(getRank, selfLc, board, uid)
                            end)
                            break
                        end
                    end
                end
            end
        elseif lbRankRestore then
            pcall(debug.setconstant, lbRankRestore.Fn, lbRankRestore.Index, lbRankRestore.Orig)
            rawset(lc, "GetRankingByUserID\0amethyst", nil)
            lbRankRestore = nil
        end

        if l.LeaderboardRankEnabled then
            if not lbSerialsRestore then
                local serials = rawget(lc, "LeaderboardSerials")
                if type(serials) == "table" then
                    lbSerialsRestore = serials
                    rawset(lc, "LeaderboardSerials", setmetatable({}, {
                        __index = function(_, k)
                            local v = rawget(serials, k)
                            if k == "Highest ELO" and type(v) == "table" and Config.IdentitySpoofer.LeaderboardRankEnabled then
                                local playersTbl = rawget(v, "Players")
                                if type(playersTbl) == "table" then
                                    local uidStr = tostring(LocalPlayer.UserId)
                                    local cloned = table.clone(playersTbl)
                                    for i = #cloned, 1, -1 do
                                        if type(cloned[i]) == "table" and rawget(cloned[i], "key") == uidStr then
                                            table.remove(cloned, i)
                                        end
                                    end
                                    local eloVal = Config.IdentitySpoofer.RankedEloEnabled and Config.IdentitySpoofer.RankedElo or (tonumber(LocalPlayer:GetAttribute("DisplayELO")) or 0)
                                    table.insert(cloned, math.clamp(Config.IdentitySpoofer.LeaderboardRank, 1, #cloned + 1), { key = uidStr, value = eloVal })
                                    local out = table.clone(v); out.Players = cloned; return out
                                end
                            end
                            return v
                        end,
                        __newindex = function(_, k, v) rawset(serials, k, v) end,
                    }))
                end
            end
        elseif lbSerialsRestore then
            rawset(lc, "LeaderboardSerials", lbSerialsRestore)
            lbSerialsRestore = nil
        end

        local mt = getmetatable(lc)
        local idx = mt and rawget(mt, "__index")
        local getSig = type(idx) == "table" and rawget(idx, "GetLeaderboardRefreshedSignal")
        if type(getSig) == "function" then
            local ok, sig = pcall(RivalsCore.callIdentity2, getSig, lc, "Highest ELO")
            if ok and sig then RivalsCore.fireGameSignal(sig) end
        end
    end

    local function applyPlayerAttributesAndStats(plr)
        local cfg = getSpoofCfg(plr)
        setGuardedAttr(plr, "StatisticDuelsWinStreak", cfg.WinstreakEnabled, cfg.Winstreak)
        setGuardedAttr(plr, "Level", cfg.LevelEnabled, cfg.Level)
        setGuardedAttr(plr, "DisplayELO", cfg.RankedEloEnabled, cfg.RankedElo)
        setGuardedAttr(plr, "PlayerStatus", cfg.NametagStatusEnabled, cfg.NametagStatus)
        setGuardedAttr(plr, "IsInfluencer", cfg.Influencer, true)
        setGuardedAttr(plr, "IsRobloxEmployee", cfg.RobloxEmployee, true)
        setGuardedAttr(plr, "GroupRank", cfg.NosniyTeam, 255)
        setGuardedEloLeaderstat(plr)
        applyCharacterAvatar(plr)
    end

    function IdentitySpooferSystem.Refresh()
        if not rootTrove then
            rootTrove = Trove.new()
            rootTrove:Connect(Players.PlayerAdded, function(plr)
                applyPlayerAttributesAndStats(plr)
                syncGuiSpoofers()
                syncDuelerSpoof()
            end)
            rootTrove:Connect(Players.PlayerRemoving, function(plr)
                if charSpoofs[plr] then charSpoofs[plr].Restore(); charSpoofs[plr] = nil end
                if attrGuards[plr] then
                    for _, g in pairs(attrGuards[plr]) do if g.Conn then g.Conn:Disconnect() end end
                    attrGuards[plr] = nil
                end
                if eloGuards[plr] then
                    if eloGuards[plr].Conn then eloGuards[plr].Conn:Disconnect() end
                    eloGuards[plr] = nil
                end
            end)
            for _, plr in ipairs(Players:GetPlayers()) do
                rootTrove:Connect(plr.CharacterAdded, function() applyCharacterAvatar(plr) end)
            end
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            applyPlayerAttributesAndStats(plr)
        end
        syncGuiSpoofers()
        syncDuelerSpoof()
        syncPingHook()
        syncDataHook()
        syncRequestProfileHook()
        syncLeaderboardHook()
    end

    function IdentitySpooferSystem.Destroy()
        if rootTrove then rootTrove:Destroy(); rootTrove = nil end
        if guiRootTrove then guiRootTrove:Destroy(); guiRootTrove = nil end
        for obj, entry in pairs(nameWatchers) do
            if entry.TextConn then entry.TextConn:Disconnect() end
            if entry.DestConn then entry.DestConn:Disconnect() end
            if entry.SpoofedText and obj.Parent and obj.Text == entry.SpoofedText then obj.Text = entry.OriginalText end
        end
        table.clear(nameWatchers)
        for obj, entry in pairs(imgWatchers) do
            if entry.ImgConn then entry.ImgConn:Disconnect() end
            if entry.DestConn then entry.DestConn:Disconnect() end
            if entry.SpoofedImage and obj.Parent and obj.Image == entry.SpoofedImage then obj.Image = entry.OriginalImage end
        end
        table.clear(imgWatchers)
        for plr, s in pairs(charSpoofs) do s.Restore(); charSpoofs[plr] = nil end
        for plr, map in pairs(attrGuards) do
            for attr, g in pairs(map) do
                if g.Conn then g.Conn:Disconnect() end
                if plr.Parent then pcall(function() plr:SetAttribute(attr, g.Orig) end) end
            end
        end
        table.clear(attrGuards)
        for _, g in pairs(eloGuards) do
            if g.Conn then g.Conn:Disconnect() end
            if g.Inst and g.Inst.Parent then pcall(function() g.Inst.Value = g.Orig end) end
        end
        table.clear(eloGuards)
        if duelerRestore and debug and debug.setupvalue then
            pcall(debug.setupvalue, duelerRestore.Fn, duelerRestore.Index, duelerRestore.Orig); duelerRestore = nil
        end
        if pingRestore and debug and debug.setupvalue then
            pcall(debug.setupvalue, pingRestore.Fn, pingRestore.Index, pingRestore.Orig); pingRestore = nil
        end
        if dataRestore then
            rawset(dataRestore.Current, "Data", dataRestore.Inner); dataRestore = nil
        end
        table.clear(dataSpoofFields)
        if reqRestore and debug and debug.setupvalue then
            pcall(debug.setupvalue, reqRestore.Fn, reqRestore.Index, reqRestore.Orig); reqRestore = nil
        end
        local mod = RivalsCore.getModules()
        if lbRankRestore and mod and mod.LeaderboardController and debug and debug.setconstant then
            pcall(debug.setconstant, lbRankRestore.Fn, lbRankRestore.Index, lbRankRestore.Orig)
            rawset(mod.LeaderboardController, "GetRankingByUserID\0amethyst", nil)
            lbRankRestore = nil
        end
        if lbSerialsRestore and mod and mod.LeaderboardController then
            rawset(mod.LeaderboardController, "LeaderboardSerials", lbSerialsRestore); lbSerialsRestore = nil
        end
    end
    return IdentitySpooferSystem
end)()

-- ═══════════════════════════════════════════════════════════
-- THIRD PERSON SYSTEM (PORTED FROM KICIA gI/gJ/dD/dE/dF/dH/dI/dJ/dK/cZ)
-- ═══════════════════════════════════════════════════════════
RivalsCore.ThirdPerson = (function()
    local TP = {}
    local visMode = "Default"
    local visHookRestore = nil
    local vmHookRestore = nil
    local vmActive = false
    local boundGuid = nil
    local trackedCamera = nil
    local savedCameraType = nil
    local replicaModel = nil
    local replicaRoot = nil
    local replicaRealMotors = nil
    local replicaCloneMotors = nil
    local replicaSourceChar = nil
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Include
    rayParams.IgnoreWater = true
    local fallbackRayParams = RaycastParams.new()
    fallbackRayParams.FilterType = Enum.RaycastFilterType.Exclude
    fallbackRayParams.IgnoreWater = true

    -- ClientFighterCharacterVisibility._Verify hook (dD)
    local function ensureVisHook()
        if visHookRestore then return true end
        local mod = RivalsCore.getModules()
        local cfcv = mod and mod.ClientFighterCharacterVisibility
        if not cfcv then return false end
        local orig = rawget(cfcv, "_Verify")
        if type(orig) ~= "function" then return false end
        visHookRestore = orig
        rawset(cfcv, "_Verify", function(visObj, arg3, arg4)
            local cfc = type(visObj) == "table" and rawget(visObj, "ClientFighterCharacter")
            local cf = cfc and rawget(cfc, "ClientFighter")
            if not (cf and rawget(cf, "IsLocalPlayer") == true) then
                return orig(visObj, arg3, arg4)
            end
            local reg = FighterSystem.init()
            local ls = reg and reg.LocalState
            if not ls or ls.EnvironmentId == nil then
                return orig(visObj, arg3, arg4)
            end
            if visMode == "Shown" then
                arg3 = true
                arg4 = false
            elseif visMode == "Hidden" then
                arg3 = true
                arg4 = true
            end
            local packed = table.pack(orig(visObj, arg3, arg4))
            if visMode == "Hidden" and type(cfc.SetHidden) == "function" then
                pcall(cfc.SetHidden, cfc, false)
            end
            return unpack(packed, 1, packed.n)
        end)
        return true
    end

    local function applyVisModeNow(mode)
        visMode = mode
        if mode ~= "Default" then ensureVisHook() end
        local reg = FighterSystem.init()
        local ls = reg and reg.LocalState
        if not ls or ls.EnvironmentId == nil then return end
        local entity = rawget(ls.Inner, "Entity")
        local visObj = entity and rawget(entity, "Visibility")
        if not visObj or not visHookRestore then return end
        if mode == "Shown" then
            pcall(RivalsCore.callIdentity2, visHookRestore, visObj, true, false)
        elseif mode == "Hidden" then
            pcall(RivalsCore.callIdentity2, visHookRestore, visObj, true, true)
            if type(entity.SetHidden) == "function" then pcall(entity.SetHidden, entity, false) end
        else
            pcall(RivalsCore.callIdentity2, visHookRestore, visObj, true, nil)
        end
    end

    local function runWhileVisible(fn)
        local reg = FighterSystem.init()
        local ls = reg and reg.LocalState
        local entity = ls and rawget(ls.Inner, "Entity")
        local visObj = entity and rawget(entity, "Visibility")
        if not visObj or not ensureVisHook() then
            fn()
            return
        end
        pcall(RivalsCore.callIdentity2, visHookRestore, visObj, true, false)
        fn()
        pcall(RivalsCore.callIdentity2, visHookRestore, visObj, true, nil)
    end

    -- ClientViewModel.Update hook (dI + dJ)
    local function isLocalViewModel(vm)
        local ci = type(vm) == "table" and rawget(vm, "ClientItem")
        local cf = ci and rawget(ci, "ClientFighter")
        return cf ~= nil and rawget(cf, "IsLocalPlayer") == true
    end

    local function setViewModelHookActive(active)
        vmActive = active
        if active and not vmHookRestore then
            local mod = RivalsCore.getModules()
            local cvm = mod and mod.ClientViewModel
            local orig = cvm and rawget(cvm, "Update")
            if type(orig) == "function" then
                vmHookRestore = orig
                rawset(cvm, "Update", function(selfVm, dt, stateTbl, ...)
                    if not vmActive or type(stateTbl) ~= "table" or not isLocalViewModel(selfVm) then
                        return orig(selfVm, dt, stateTbl, ...)
                    end
                    local oldFp = rawget(stateTbl, "IsActuallyFirstPerson")
                    rawset(stateTbl, "IsActuallyFirstPerson", false)
                    local ok, res = pcall(orig, selfVm, dt, stateTbl, ...)
                    rawset(stateTbl, "IsActuallyFirstPerson", oldFp)
                    if not ok then error(res, 2) end
                    return res
                end)
            end
        end
    end

    -- Character Replica (dE + dF + dH)
    local stripClasses = {
        LocalScript = true, Script = true, ModuleScript = true, Animator = true,
        BillboardGui = true, SurfaceGui = true, Beam = true, Trail = true,
        Fire = true, Sparkles = true, ForceField = true, Smoke = true, Light = true,
    }
    local function clearReplica()
        if replicaModel then
            pcall(function() replicaModel:Destroy() end)
            replicaModel = nil
        end
        replicaRoot = nil
        replicaRealMotors = nil
        replicaCloneMotors = nil
        replicaSourceChar = nil
    end

    local function ensureReplica(realChar)
        if replicaModel and replicaSourceChar == realChar and replicaModel.Parent then
            return
        end
        clearReplica()
        if not realChar or not realChar.Parent then return end
        local hum = realChar:FindFirstChildOfClass("Humanoid")
        local hrp = realChar:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp or hum.Health <= 0 then return end

        local cloned = nil
        runWhileVisible(function()
            local arch = realChar.Archivable
            realChar.Archivable = true
            local ok, c = pcall(realChar.Clone, realChar)
            realChar.Archivable = arch
            if ok then cloned = c end
        end)
        if not cloned then return end

        local cloneMotorsByName = {}
        for _, d in ipairs(cloned:GetDescendants()) do
            if stripClasses[d.ClassName] then
                pcall(function() d:Destroy() end)
            elseif d:IsA("BasePart") and d.Transparency < 1 then
                d.Transparency = 0
            elseif d:IsA("Motor6D") then
                cloneMotorsByName[d.Name] = d
            elseif d:IsA("ParticleEmitter") then
                pcall(function() d:Clear(); d:Destroy() end)
            end
        end

        local cHum = cloned:FindFirstChildOfClass("Humanoid")
        local cRoot = cloned:FindFirstChild("HumanoidRootPart")
        if not cHum or not cRoot then
            pcall(function() cloned:Destroy() end)
            return
        end
        cHum.Health = math.huge
        cRoot.Anchored = true
        cRoot.CFrame = hrp.CFrame
        cloned.Name = HttpService:GenerateGUID(false)
        pcall(function() CollectionService:RemoveTag(cloned, "Entity") end)

        local realList, cloneList = {}, {}
        for _, d in ipairs(realChar:GetDescendants()) do
            if d:IsA("Motor6D") and cloneMotorsByName[d.Name] then
                table.insert(realList, d)
                table.insert(cloneList, cloneMotorsByName[d.Name])
            end
        end

        cloned.Parent = workspace
        replicaModel = cloned
        replicaRoot = cRoot
        replicaRealMotors = realList
        replicaCloneMotors = cloneList
        replicaSourceChar = realChar
    end

    local function updateReplicaPreRender()
        if not replicaModel or not replicaRoot or not replicaRealMotors then return end
        local reg = FighterSystem.init()
        local ls = reg and reg.LocalState
        if not ls or ls.EnvironmentId == nil or not ls.Character.State.Alive then
            clearReplica()
            return
        end
        local srvCF = RagebotSystem.GetServerCFrame() or (ls.Character.State.RootPart and ls.Character.State.RootPart.CFrame)
        if srvCF then replicaRoot.CFrame = srvCF end
        for i = 1, #replicaRealMotors do
            local rm = replicaRealMotors[i]
            local cm = replicaCloneMotors[i]
            if rm and cm and rm.Parent and cm.Parent then
                cm.C0 = rm.C0
                cm.C1 = rm.C1
                cm.Transform = rm.Transform
            end
        end
    end

    -- Camera controller check & offset (gI + gJ)
    local function isFirstPersonPov()
        local mod = RivalsCore.getModules()
        local cc = mod and mod.CameraController
        local cs = cc and rawget(cc, "CameraState")
        if cs then
            return rawget(cs, "_pov_state") == "FirstPerson"
        end
        return true
    end

    local function restoreCameraType()
        if trackedCamera and trackedCamera.CameraType == Enum.CameraType.Track and savedCameraType ~= nil then
            pcall(function() trackedCamera.CameraType = savedCameraType end)
        end
        trackedCamera = nil
        savedCameraType = nil
    end

    local function computeOffset(camCF, envId)
        local cfg = Config.ThirdPerson
        if not cfg.Enabled then return nil end
        local reg = FighterSystem.init()
        local ls = reg and reg.LocalState
        if not ls or ls.EnvironmentId == nil or not isFirstPersonPov() then
            return nil
        end
        local vec = Vector3.new(cfg.X or 3, cfg.Y or 2, cfg.Z or 6)
        if cfg.RayCheck then
            local origin = camCF.Position
            local worldDir = camCF:VectorToWorldSpace(vec)
            local hit = nil
            local tagged = envId and CollectionService:GetTagged("RaycastWhitelist" .. tostring(envId)) or nil
            if tagged and #tagged > 0 then
                rayParams.FilterDescendantsInstances = tagged
                hit = workspace:Raycast(origin, worldDir, rayParams)
            else
                local filter = { workspace.CurrentCamera }
                if LocalPlayer.Character then table.insert(filter, LocalPlayer.Character) end
                if replicaModel then table.insert(filter, replicaModel) end
                fallbackRayParams.FilterDescendantsInstances = filter
                hit = workspace:Raycast(origin, worldDir, fallbackRayParams)
            end
            if hit then
                vec = camCF:VectorToObjectSpace(hit.Position - origin)
                local mag = vec.Magnitude
                if mag > 0.2 then
                    vec = vec.Unit * (mag - 0.2)
                end
            end
        end
        return vec
    end

    local function syncBodyMode()
        local cfg = Config.ThirdPerson
        local reg = FighterSystem.init()
        local ls = reg and reg.LocalState
        local inMatch = ls ~= nil and ls.EnvironmentId ~= nil and ls.Character.State.Alive
        if not cfg.Enabled or not inMatch then
            setViewModelHookActive(false)
            if visMode ~= "Default" then applyVisModeNow("Default") end
            clearReplica()
            return
        end
        if cfg.ShowReplica then
            setViewModelHookActive(false)
            applyVisModeNow("Hidden")
            ensureReplica(LocalPlayer.Character)
        else
            clearReplica()
            setViewModelHookActive(true)
            applyVisModeNow("Shown")
        end
    end

    function TP.Init()
        if boundGuid then return end
        boundGuid = "Amethyst_ThirdPerson_" .. HttpService:GenerateGUID(false)
        RunService:BindToRenderStep(boundGuid, Enum.RenderPriority.Camera.Value + 1, function()
            local curCam = workspace.CurrentCamera
            if curCam ~= trackedCamera then restoreCameraType() end
            if not curCam then return end

            syncBodyMode()
            if Config.ThirdPerson.Enabled and Config.ThirdPerson.ShowReplica then
                updateReplicaPreRender()
            end

            local reg = FighterSystem.init()
            local ls = reg and reg.LocalState
            local envId = ls and ls.EnvironmentId or nil
            local camCF = curCam.CFrame
            local offset = computeOffset(camCF, envId)
            if offset then
                if trackedCamera ~= curCam then
                    trackedCamera = curCam
                    savedCameraType = curCam.CameraType
                end
                curCam.CameraType = Enum.CameraType.Track
                curCam.CFrame = camCF * CFrame.new(offset)
            else
                restoreCameraType()
            end
        end)
    end

    function TP.Refresh()
        TP.Init()
        syncBodyMode()
        if not Config.ThirdPerson.Enabled then
            restoreCameraType()
        end
    end

    function TP.Destroy()
        if boundGuid then
            pcall(function() RunService:UnbindFromRenderStep(boundGuid) end)
            boundGuid = nil
        end
        restoreCameraType()
        clearReplica()
        setViewModelHookActive(false)
        local mod = RivalsCore.getModules()
        if vmHookRestore and mod and mod.ClientViewModel then
            rawset(mod.ClientViewModel, "Update", vmHookRestore)
            vmHookRestore = nil
        end
        if visMode ~= "Default" then
            pcall(applyVisModeNow, "Default")
        end
        if visHookRestore and mod and mod.ClientFighterCharacterVisibility then
            rawset(mod.ClientFighterCharacterVisibility, "_Verify", visHookRestore)
            visHookRestore = nil
        end
    end

    TP.Init()
    return TP
end)()

-- ═══════════════════════════════════════════════════════════
-- NO SCOPE SYSTEM (Custom Remove Scope: 2D UI + PlayerGui + ADS Vignette + 3D ViewModel Scope)
-- ═══════════════════════════════════════════════════════════
RivalsCore.NoScope = (function()
    local NS = {}
    local scopeSetActiveRestore = nil
    local vignettePatched = false
    local vignetteOrigConst = 1
    local activeScopes = setmetatable({}, { __mode = "k" })
    local hiddenViewModelParts = setmetatable({}, { __mode = "k" })
    local hiddenGuiObjects = setmetatable({}, { __mode = "k" })

    local function applyToScopeInstance(scopeObj, hide)
        if type(scopeObj) ~= "table" then return end
        local isActive = rawget(scopeObj, "_is_scope_active")
        if not isActive then return end
        local visible = not hide
        for _, key in ipairs({ "CircleFrame", "BlurFrame", "ReticleContainer", "Frame", "ScopeFrame" }) do
            local guiObj = rawget(scopeObj, key)
            if typeof(guiObj) == "Instance" and guiObj:IsA("GuiObject") then
                guiObj.Visible = visible
            end
        end
    end

    local function cleanPlayerGuiScopes(hide)
        if not hide then
            for guiObj in pairs(hiddenGuiObjects) do
                if guiObj and guiObj.Parent then
                    pcall(function() guiObj.Visible = true end)
                end
                hiddenGuiObjects[guiObj] = nil
            end
            return
        end
        local pgui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if not pgui then return end
        for _, desc in ipairs(pgui:GetDescendants()) do
            if desc:IsA("GuiObject") then
                local n = desc.Name
                if n == "CircleFrame" or n == "BlurFrame" or n == "ReticleContainer" then
                    if desc.Visible then
                        hiddenGuiObjects[desc] = true
                        desc.Visible = false
                    end
                elseif (n == "Scope" or n == "ScopeOverlay" or n == "SniperScope") and desc.Parent and desc.Parent.Name ~= "MainGui" then
                    if desc.Visible then
                        hiddenGuiObjects[desc] = true
                        desc.Visible = false
                    end
                end
            end
        end
    end

    local function setAdsVignetteHidden(hide)
        local mod = RivalsCore.getModules()
        local iio = mod and mod.ItemInterfaceOther
        local updateFn = iio and rawget(iio, "Update")
        if type(updateFn) ~= "function" or not (debug and debug.setconstant) then return end
        if hide and not vignettePatched then
            pcall(function()
                if debug.getconstant then
                    local cur = debug.getconstant(updateFn, 2)
                    if type(cur) == "number" and cur ~= 999 then
                        vignetteOrigConst = cur
                    end
                end
                debug.setconstant(updateFn, 2, 999)
                vignettePatched = true
            end)
        elseif not hide and vignettePatched then
            pcall(function()
                debug.setconstant(updateFn, 2, vignetteOrigConst or 1)
                vignettePatched = false
            end)
        end
    end

    local function cleanViewModelScopes(hide)
        if not hide then
            for inst, orig in pairs(hiddenViewModelParts) do
                if inst and inst.Parent then
                    pcall(function()
                        if inst:IsA("BasePart") then
                            inst.LocalTransparencyModifier = orig.LTM or 0
                            inst.Transparency = orig.Trans or 0
                        elseif inst:IsA("Decal") or inst:IsA("Texture") then
                            inst.Transparency = orig.Trans or 0
                        elseif inst:IsA("SurfaceGui") or inst:IsA("BillboardGui") then
                            inst.Enabled = orig.Enabled ~= false
                        end
                    end)
                end
                hiddenViewModelParts[inst] = nil
            end
            return
        end

        local vm = workspace:FindFirstChild("ViewModels")
        local fp = vm and vm:FindFirstChild("FirstPerson")
        if not fp then return end
        for _, model in ipairs(fp:GetChildren()) do
            if model:IsA("Model") then
                local iv = model:FindFirstChild("ItemVisual") or model
                for _, desc in ipairs(iv:GetDescendants()) do
                    local n = desc.Name:lower()
                    local parentName = (desc.Parent and desc.Parent.Name:lower()) or ""
                    if n:find("scope", 1, true) or n:find("reticle", 1, true) or n:find("lens", 1, true) or n:find("sight", 1, true)
                        or parentName:find("scope", 1, true) or parentName:find("reticle", 1, true) or parentName:find("sight", 1, true) then
                        if desc:IsA("BasePart") then
                            if not hiddenViewModelParts[desc] then
                                hiddenViewModelParts[desc] = { LTM = desc.LocalTransparencyModifier, Trans = desc.Transparency }
                            end
                            desc.LocalTransparencyModifier = 1
                        elseif desc:IsA("Decal") or desc:IsA("Texture") then
                            if not hiddenViewModelParts[desc] then
                                hiddenViewModelParts[desc] = { Trans = desc.Transparency }
                            end
                            desc.Transparency = 1
                        elseif desc:IsA("SurfaceGui") or desc:IsA("BillboardGui") then
                            if not hiddenViewModelParts[desc] then
                                hiddenViewModelParts[desc] = { Enabled = desc.Enabled }
                            end
                            desc.Enabled = false
                        end
                    end
                end
            end
        end
    end

    local function ensureScopeHook()
        local mod = RivalsCore.getModules()
        local scopeMod = mod and mod.Scope
        if not scopeMod then return false end
        if scopeSetActiveRestore then return true end
        local origSetActive = rawget(scopeMod, "SetActive")
        if type(origSetActive) ~= "function" then return false end

        scopeSetActiveRestore = origSetActive
        rawset(scopeMod, "SetActive", function(selfScope, active)
            if type(selfScope) == "table" then
                activeScopes[selfScope] = true
            end
            coroutine.wrap(origSetActive)(selfScope, active)
            if not rawget(selfScope, "_is_scope_active") then
                return
            end
            if Config.WeaponMods and Config.WeaponMods.NoScope then
                applyToScopeInstance(selfScope, true)
            end
        end)
        return true
    end

    function NS.Step()
        local enabled = Config.WeaponMods and Config.WeaponMods.NoScope == true
        if not enabled then return end
        for scopeObj in pairs(activeScopes) do
            if rawget(scopeObj, "_is_scope_active") then
                applyToScopeInstance(scopeObj, true)
            end
        end
        cleanPlayerGuiScopes(true)
        cleanViewModelScopes(true)
    end

    function NS.Refresh()
        local enabled = Config.WeaponMods and Config.WeaponMods.NoScope == true
        CombatMods.NoScope = enabled
        if enabled then
            ensureScopeHook()
            setAdsVignetteHidden(true)
            for scopeObj in pairs(activeScopes) do
                applyToScopeInstance(scopeObj, true)
            end
            cleanPlayerGuiScopes(true)
            cleanViewModelScopes(true)
        else
            setAdsVignetteHidden(false)
            for scopeObj in pairs(activeScopes) do
                applyToScopeInstance(scopeObj, false)
            end
            cleanPlayerGuiScopes(false)
            cleanViewModelScopes(false)
            if scopeSetActiveRestore then
                local mod = RivalsCore.getModules()
                if mod and mod.Scope then
                    rawset(mod.Scope, "SetActive", scopeSetActiveRestore)
                end
                scopeSetActiveRestore = nil
            end
        end
    end

    function NS.Destroy()
        setAdsVignetteHidden(false)
        for scopeObj in pairs(activeScopes) do
            applyToScopeInstance(scopeObj, false)
        end
        cleanPlayerGuiScopes(false)
        cleanViewModelScopes(false)
        if scopeSetActiveRestore then
            local mod = RivalsCore.getModules()
            if mod and mod.Scope then
                rawset(mod.Scope, "SetActive", scopeSetActiveRestore)
            end
            scopeSetActiveRestore = nil
        end
    end

    return NS
end)()

-- ═══════════════════════════════════════════════════════════
-- ANTI KATANA SYSTEM (Ported from kixi.lua c9 + da + dm + dn)
-- ═══════════════════════════════════════════════════════════
RivalsCore.AntiKatana = (function()
    local AK = {}
    local DeflectBlockDot = -0.7136558449999999
    local inputHookRestore = nil

    local nonDeflectableGuns = {
        ["Flare Gun"] = true,
        ["Grenade Launcher"] = true,
        RPG = true,
        Exogun = true,
        Distortion = true,
        Flamethrower = true,
        Spray = true,
        Daggers = true,
        Bow = true,
        Crossbow = true,
        Slingshot = true,
    }

    local function buildLookVector(rot)
        local rx, ry = rot.X, rot.Y
        local cosX = math.cos(rx)
        return Vector3.new(-math.sin(ry) * cosX, math.sin(rx), -math.cos(ry) * cosX)
    end

    local function computeLookDot(enemyOrigin, shooterPos, enemyLook)
        local delta = enemyOrigin - shooterPos
        local mag = delta.Magnitude
        if mag <= 1e-4 then return 0 end
        return delta:Dot(enemyLook) / mag
    end

    local function getEnemyServerOrigin(charState, enemyState)
        local isCrouching = enemyState._data and rawget(enemyState._data, "IsCrouching") == true
        return charState.RootPart.Position + Vector3.new(0, isCrouching and 0.25 or 1.75, 0)
    end

    local function decodeCFrame(tbl)
        if type(tbl) ~= "table" then return nil end
        local x, y, z, rx, ry, rz = tbl["\0"], tbl["\1"], tbl["\2"], tbl["\3"], tbl["\4"], tbl["\5"]
        if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number"
            or type(rx) ~= "number" or type(ry) ~= "number" or type(rz) ~= "number" then
            return nil
        end
        return CFrame.new(x, y, z) * CFrame.fromOrientation(rx, ry, rz)
    end

    local function isShieldedByKatana(gunName, enemyState, shooterOriginPos)
        if not enemyState or not enemyState.Character or not enemyState.Character.State.Alive then
            return false
        end
        if gunName and nonDeflectableGuns[gunName] then
            return false
        end
        if not enemyState:IsDeflectingMelee() then
            return false
        end
        local enemyOrigin = getEnemyServerOrigin(enemyState.Character.State, enemyState)
        local enemyLook = buildLookVector(enemyState:GetCameraRotation())
        local dot = computeLookDot(enemyOrigin, shooterOriginPos, enemyLook)
        return dot < DeflectBlockDot
    end

    local function findLocalGunByObjectId(ls, objId)
        if not ls or objId == nil then return nil end
        if type(ls.Guns) == "table" then
            for _, g in ipairs(ls.Guns) do
                if g.ObjectId == objId then return g end
            end
        end
        local items = ls.Inner and rawget(ls.Inner, "Items")
        if type(items) == "table" then
            for _, it in pairs(items) do
                local d = type(it) == "table" and rawget(it, "Data")
                local info = type(it) == "table" and rawget(it, "Info")
                if d and rawget(d, "ObjectID") == objId and info and rawget(info, "Type") == "Gun" then
                    return { __type = "Gun", Name = rawget(it, "Name"), ObjectId = objId }
                end
            end
        end
        return nil
    end

    local function shouldBlockUseItem(objId, encType, argsTbl)
        if not (Config.WeaponMods and Config.WeaponMods.AntiKatana) then
            return false
        end
        if RivalsCore.decodeEnum(encType) ~= "StartShooting" then
            return false
        end
        local reg = FighterSystem.init()
        local ls = reg and reg.LocalState
        if not ls then return false end
        local gun = findLocalGunByObjectId(ls, objId)
        if not gun or gun.__type ~= "Gun" then return false end
        if type(argsTbl) ~= "table" then return false end
        local p1 = argsTbl["\1"]
        if type(p1) ~= "table" then return false end
        local originCF = decodeCFrame(p1["\0"])
        local hitPart = p1["\2"]
        if not originCF or typeof(hitPart) ~= "Instance" or not hitPart:IsA("BasePart") then
            return false
        end
        local targetPlr = Players:GetPlayerFromCharacter(hitPart.Parent)
        if not targetPlr then return false end
        local enemyState = reg.EnemyByPlayer and reg.EnemyByPlayer[targetPlr]
        if not enemyState then return false end
        return isShieldedByKatana(gun.Name, enemyState, originCF.Position)
    end

    local function ensureInputHook()
        if inputHookRestore then return true end
        local mod = RivalsCore.getModules()
        local clientItem = mod and mod.ClientItem
        local useItemRemote = mod and mod.UseItemRemote
        local inputFn = clientItem and rawget(clientItem, "Input")
        if type(inputFn) ~= "function" or not useItemRemote or not (debug and debug.getupvalues) then
            return false
        end
        local rs = game:GetService("ReplicatedStorage")
        for _, upv in pairs(debug.getupvalues(inputFn)) do
            if type(upv) == "table" then
                for k, val in pairs(upv) do
                    if typeof(val) == "Instance" and RivalsCore.compareInstances(val, rs) then
                        upv[k] = {
                            Remotes = {
                                Replication = {
                                    Fighter = {
                                        UseItem = {
                                            FireServer = function(_, objId, encType, argsTbl, ...)
                                                if shouldBlockUseItem(objId, encType, argsTbl) then
                                                    return
                                                end
                                                RivalsCore.fireServer(useItemRemote, objId, encType, argsTbl, ...)
                                            end,
                                        },
                                    },
                                },
                            },
                        }
                        inputHookRestore = { Tbl = upv, Index = k, Original = val }
                        return true
                    end
                end
            end
        end
        return false
    end

    local function revertInputHook()
        if not inputHookRestore then return end
        local r = inputHookRestore
        inputHookRestore = nil
        pcall(function()
            r.Tbl[r.Index] = r.Original
        end)
    end

    function AK.IsPlayerDeflecting(plr, shooterPos)
        local reg = FighterSystem.init()
        local enemyState = reg and reg.EnemyByPlayer and reg.EnemyByPlayer[plr]
        if not enemyState then return false end
        local ls = reg.LocalState
        local eqGun = ls and ls.GetEquippedGun and ls:GetEquippedGun() or nil
        local gunName = eqGun and eqGun.Name or nil
        local originPos = shooterPos or (Camera and Camera.CFrame.Position) or Vector3.zero
        return isShieldedByKatana(gunName, enemyState, originPos)
    end

    function AK.Refresh()
        local enabled = Config.WeaponMods and Config.WeaponMods.AntiKatana == true
        CombatMods.AntiKatana = enabled
        if enabled then
            ensureInputHook()
        else
            revertInputHook()
        end
    end

    function AK.Destroy()
        revertInputHook()
    end

    return AK
end)()

-- ═══════════════════════════════════════════════════════════
-- FAST AIM / AIM SPEED SYSTEM (Ported from kixi.lua go + gm)
-- ═══════════════════════════════════════════════════════════
RivalsCore.FastAim = (function()
    local FA = {}
    local origAimSpeedByInfo = setmetatable({}, { __mode = "k" })
    local appliedMultByInfo = setmetatable({}, { __mode = "k" })
    local origSpringSpeed = setmetatable({}, { __mode = "k" })

    local function applyToItem(rawItem, enabled, mult)
        if type(rawItem) ~= "table" then return end
        local info = rawget(rawItem, "Info")
        if type(info) == "table" then
            local curAimSpeed = rawget(info, "AimSpeed")
            if type(curAimSpeed) == "number" then
                if origAimSpeedByInfo[info] == nil then
                    origAimSpeedByInfo[info] = curAimSpeed
                end
                local baseSpeed = origAimSpeedByInfo[info]
                if enabled then
                    if appliedMultByInfo[info] ~= mult then
                        rawset(info, "AimSpeed", baseSpeed * mult)
                        appliedMultByInfo[info] = mult
                    end
                elseif appliedMultByInfo[info] ~= nil then
                    rawset(info, "AimSpeed", baseSpeed)
                    appliedMultByInfo[info] = nil
                end
            end
        end

        local vm = rawget(rawItem, "ViewModel")
        local aimSpring = type(vm) == "table" and rawget(vm, "_aim_spring") or nil
        if type(aimSpring) == "table" then
            local curS = rawget(aimSpring, "s") or rawget(aimSpring, "Speed")
            if type(curS) == "number" then
                if origSpringSpeed[aimSpring] == nil then
                    origSpringSpeed[aimSpring] = curS
                end
                local baseS = origSpringSpeed[aimSpring]
                local targetS = enabled and (baseS * mult) or baseS
                if rawget(aimSpring, "s") ~= nil then
                    rawset(aimSpring, "s", targetS)
                elseif rawget(aimSpring, "Speed") ~= nil then
                    rawset(aimSpring, "Speed", targetS)
                end
            end
        end
    end

    function FA.Step()
        local enabled = Config.WeaponMods and Config.WeaponMods.FastAim == true
        if not enabled then return end
        local mult = math.clamp((Config.WeaponMods.AimSpeed or 300) / 100, 0.5, 10)
        local reg = FighterSystem.init()
        local ls = reg and reg.LocalState
        if not ls then return end
        for _, rawItem in pairs(ls:GetItemsRaw()) do
            applyToItem(rawItem, true, mult)
        end
    end

    function FA.Refresh()
        local enabled = Config.WeaponMods and Config.WeaponMods.FastAim == true
        CombatMods.FastAim = enabled
        local mult = math.clamp((Config.WeaponMods and Config.WeaponMods.AimSpeed or 300) / 100, 0.5, 10)
        local reg = FighterSystem.init()
        local ls = reg and reg.LocalState
        if ls then
            for _, rawItem in pairs(ls:GetItemsRaw()) do
                applyToItem(rawItem, enabled, mult)
            end
        end
        if not enabled then
            for info, baseSpeed in pairs(origAimSpeedByInfo) do
                pcall(rawset, info, "AimSpeed", baseSpeed)
                appliedMultByInfo[info] = nil
            end
            for sp, baseS in pairs(origSpringSpeed) do
                pcall(function()
                    if rawget(sp, "s") ~= nil then rawset(sp, "s", baseS)
                    elseif rawget(sp, "Speed") ~= nil then rawset(sp, "Speed", baseS) end
                end)
            end
        end
    end

    function FA.Destroy()
        for info, baseSpeed in pairs(origAimSpeedByInfo) do
            pcall(rawset, info, "AimSpeed", baseSpeed)
            appliedMultByInfo[info] = nil
        end
        for sp, baseS in pairs(origSpringSpeed) do
            pcall(function()
                if rawget(sp, "s") ~= nil then rawset(sp, "s", baseS)
                elseif rawget(sp, "Speed") ~= nil then rawset(sp, "Speed", baseS) end
            end)
        end
    end

    return FA
end)()

local function refreshAllPortedSystems()
    pcall(HitsoundSystem.Refresh)
    pcall(IdentitySpooferSystem.Refresh)
    pcall(RivalsCore.ThirdPerson.Refresh)
    pcall(RivalsCore.NoScope.Refresh)
    pcall(RivalsCore.AntiKatana.Refresh)
    pcall(RivalsCore.FastAim.Refresh)
    if not Config.Ragebot.Enabled then pcall(RagebotSystem.SetEnabled, false) end
end

-- ═══════════════════════════════════════════════════════════
-- MAIN WINDOW (HIGH-END LIQUID GLASS & DRAGGING)
-- ═══════════════════════════════════════════════════════════
local Window = Instance.new("Frame")
Window.BackgroundColor3 = U.BG_GLASS
Window.BackgroundTransparency = Config.UI.WindowTransparency or 0.1
Window.BorderSizePixel = 0
Window.Size = UDim2.new(0, 700, 0, 450)
Window.Position = UDim2.new(0.5, -350, 0.5, -225)
Window.Active = true
Window.Visible = false
Window.Parent = ParentGui
corner(Window, 10)
local windowStroke = stroke(Window, U.BORDER, 1)

local winSheen = Instance.new("Frame", Window)
winSheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
winSheen.BackgroundTransparency = 0.94
winSheen.BorderSizePixel = 0
winSheen.Size = UDim2.new(1, 0, 0, 1.5)
winSheen.Position = UDim2.new(0, 0, 0, 0)
winSheen.ZIndex = 5

local windowOpen = false
U.SavedWinPos = UDim2.new(0.5, -350, 0.5, -225)

function U.spawnRipple(btn, col)
    pcall(function()
        local holder = Instance.new("Frame")
        holder.BackgroundTransparency = 1
        holder.BorderSizePixel = 0
        holder.Size = UDim2.new(1, 0, 1, 0)
        holder.ClipsDescendants = true
        holder.ZIndex = (btn.ZIndex or 3) + 1
        holder.Parent = btn
        corner(holder, 6)

        local mPos = UserInputService:GetMouseLocation()
        local bPos = btn.AbsolutePosition
        local bSize = btn.AbsoluteSize
        local rx = math.clamp(mPos.X - bPos.X, 0, math.max(1, bSize.X))
        local ry = math.clamp(mPos.Y - bPos.Y, 0, math.max(1, bSize.Y))
        local targetD = math.max(bSize.X, bSize.Y) * 2.2

        local circle = Instance.new("Frame", holder)
        circle.BackgroundColor3 = col or Color3.new(1, 1, 1)
        circle.BackgroundTransparency = 0.72
        circle.BorderSizePixel = 0
        circle.AnchorPoint = Vector2.new(0.5, 0.5)
        circle.Position = UDim2.new(0, rx, 0, ry)
        circle.Size = UDim2.new(0, 0, 0, 0)
        circle.ZIndex = holder.ZIndex
        corner(circle, 999)

        local tw = TweenService:Create(circle, TweenInfo.new(0.42, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, targetD, 0, targetD),
            BackgroundTransparency = 1,
        })
        tw:Play()
        tw.Completed:Connect(function()
            pcall(function() holder:Destroy() end)
        end)
    end)
end

local function toggleWindow(force)
    if force ~= nil then
        windowOpen = force
    else
        windowOpen = not windowOpen
    end

    local pos = U.SavedWinPos or UDim2.new(0.5, -350, 0.5, -225)
    local closedPos = UDim2.new(pos.X.Scale, pos.X.Offset + 20, pos.Y.Scale, pos.Y.Offset + 20)

    if windowOpen then
        Window.Visible = true
        Window.BackgroundTransparency = 1
        Window.Size = UDim2.new(0, 660, 0, 410)
        Window.Position = closedPos
        TweenService:Create(Window, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            BackgroundTransparency = Config.UI.WindowTransparency or 0.1,
            Size = UDim2.new(0, 700, 0, 450),
            Position = pos,
        }):Play()
    else
        if closeDropdown then pcall(closeDropdown) end
        if closeColorPicker then pcall(closeColorPicker) end
        local closeTween = TweenService:Create(Window, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 660, 0, 410),
            Position = closedPos,
        })
        closeTween:Play()
        task.delay(0.21, function()
            if not windowOpen then Window.Visible = false end
        end)
    end
end

-- Topbar
local Topbar = Instance.new("Frame")
Topbar.BackgroundColor3 = U.SIDEBAR; Topbar.BorderSizePixel = 0
Topbar.Size = UDim2.new(1, -155, 0, 40); Topbar.Position = UDim2.new(0, 155, 0, 0)
Topbar.Parent = Window
Topbar.Active = true

local dragging, dragStart, startPos = false, nil, nil
Topbar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        if closeDropdown then pcall(closeDropdown) end
        if closeColorPicker then pcall(closeColorPicker) end
        dragging = true; dragStart = input.Position; startPos = Window.Position
        TweenService:Create(windowStroke, TweenInfo.new(0.15), {Color = U.ACCENT}):Play()
    end
end)
Topbar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
        U.SavedWinPos = Window.Position
        TweenService:Create(windowStroke, TweenInfo.new(0.2), {Color = U.BORDER}):Play()
    end
end)
trackConn(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 and dragging then
        dragging = false
        U.SavedWinPos = Window.Position
        TweenService:Create(windowStroke, TweenInfo.new(0.2), {Color = U.BORDER}):Play()
    end
end))
trackConn(UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local d = input.Position - dragStart
        Window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        U.SavedWinPos = Window.Position
    end
end))

local TopDiv = Instance.new("Frame", Topbar)
TopDiv.BackgroundColor3 = Color3.new(1, 1, 1); TopDiv.BorderSizePixel = 0
TopDiv.Size = UDim2.new(1, 0, 0, 1.5); TopDiv.Position = UDim2.new(0, 0, 1, -1.5)
U.TopDivGrad = Instance.new("UIGradient", TopDiv)
U.TopDivGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, U.ACCENT),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(110, 210, 255)),
    ColorSequenceKeypoint.new(1, U.ACCENT),
})

U.TopTitleLbl = Instance.new("TextLabel", Topbar)
U.TopTitleLbl.BackgroundTransparency = 1
U.TopTitleLbl.Size = UDim2.new(0, 120, 0, 18)
U.TopTitleLbl.Position = UDim2.new(0, 14, 0, 6)
U.TopTitleLbl.Font = Enum.Font.GothamBold
U.TopTitleLbl.TextSize = 12
U.TopTitleLbl.TextColor3 = U.TEXT
U.TopTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
U.TopTitleLbl.Text = "Combat"

U.TopSubLbl = Instance.new("TextLabel", Topbar)
U.TopSubLbl.BackgroundTransparency = 1
U.TopSubLbl.Size = UDim2.new(0, 220, 0, 12)
U.TopSubLbl.Position = UDim2.new(0, 14, 0, 23)
U.TopSubLbl.Font = Enum.Font.Code
U.TopSubLbl.TextSize = 9
U.TopSubLbl.TextColor3 = U.ACCENT_H
U.TopSubLbl.TextXAlignment = Enum.TextXAlignment.Left
U.TopSubLbl.Text = "◆ SILENT AIM · RAGEBOT · WEAPON MODS"

MetricsLbl = Instance.new("TextLabel")
MetricsLbl.BackgroundTransparency = 1
MetricsLbl.Size = UDim2.new(0, 140, 1, 0); MetricsLbl.Position = UDim2.new(1, -210, 0, 0)
MetricsLbl.Font = Enum.Font.Code; MetricsLbl.TextSize = 10
MetricsLbl.TextColor3 = U.TEXT_MUTE; MetricsLbl.TextXAlignment = Enum.TextXAlignment.Right
MetricsLbl.Text = "60 FPS · 30ms"; MetricsLbl.Parent = Topbar

local MinBtn = Instance.new("TextButton")
MinBtn.BackgroundColor3 = U.CARD; MinBtn.BorderSizePixel = 0
MinBtn.Size = UDim2.new(0, 24, 0, 24); MinBtn.Position = UDim2.new(1, -60, 0.5, -12)
MinBtn.Font = Enum.Font.GothamBold; MinBtn.TextSize = 12
MinBtn.TextColor3 = U.TEXT_DIM; MinBtn.Text = "─"
MinBtn.AutoButtonColor = false; MinBtn.Parent = Topbar
corner(MinBtn, 5); stroke(MinBtn, U.BORDER, 1)

MinBtn.MouseEnter:Connect(function()
    TweenService:Create(MinBtn, TweenInfo.new(0.12), {BackgroundColor3 = U.CARD_HOV, TextColor3 = U.TEXT}):Play()
end)
MinBtn.MouseLeave:Connect(function()
    TweenService:Create(MinBtn, TweenInfo.new(0.12), {BackgroundColor3 = U.CARD, TextColor3 = U.TEXT_DIM}):Play()
end)
MinBtn.MouseButton1Click:Connect(function()
    toggleWindow(false)
    Notify("Amethyst", "UI Minimized. Press RightCtrl to open.", "info", 2)
end)

local CloseBtn = Instance.new("TextButton")
CloseBtn.BackgroundColor3 = U.CARD; CloseBtn.BorderSizePixel = 0
CloseBtn.Size = UDim2.new(0, 24, 0, 24); CloseBtn.Position = UDim2.new(1, -30, 0.5, -12)
CloseBtn.Font = Enum.Font.GothamBold; CloseBtn.TextSize = 14
CloseBtn.TextColor3 = U.TEXT_DIM; CloseBtn.Text = "×"
CloseBtn.AutoButtonColor = false; CloseBtn.Parent = Topbar
corner(CloseBtn, 5); local closeStroke = stroke(CloseBtn, U.BORDER, 1)

CloseBtn.MouseEnter:Connect(function()
    TweenService:Create(CloseBtn, TweenInfo.new(0.15), {BackgroundColor3 = U.BAD, TextColor3 = U.TEXT}):Play()
    TweenService:Create(closeStroke, TweenInfo.new(0.15), {Color = U.BAD}):Play()
end)
CloseBtn.MouseLeave:Connect(function()
    TweenService:Create(CloseBtn, TweenInfo.new(0.15), {BackgroundColor3 = U.CARD, TextColor3 = U.TEXT_DIM}):Play()
    TweenService:Create(closeStroke, TweenInfo.new(0.15), {Color = U.BORDER}):Play()
end)
CloseBtn.MouseButton1Click:Connect(function()
    Notify("Amethyst", "Unloading script...", "warning", 1.5)
    task.delay(0.2, unloadScript)
end)

-- Sidebar (Clean, NO ICONS as requested)
local Sidebar = Instance.new("Frame")
Sidebar.BackgroundColor3 = U.SIDEBAR; Sidebar.BorderSizePixel = 0
Sidebar.Size = UDim2.new(0, 155, 1, 0); Sidebar.Parent = Window
corner(Sidebar, 10)

local sidebarRight = Instance.new("Frame", Sidebar)
sidebarRight.BackgroundColor3 = U.SIDEBAR; sidebarRight.BorderSizePixel = 0
sidebarRight.Size = UDim2.new(0, 16, 1, 0); sidebarRight.Position = UDim2.new(1, -16, 0, 0); sidebarRight.ZIndex = 1

local Brand = Instance.new("TextLabel")
Brand.BackgroundTransparency = 1; Brand.Size = UDim2.new(1, -20, 0, 26)
Brand.Position = UDim2.new(0, 16, 0, 12)
Brand.Font = Enum.Font.GothamBlack; Brand.TextSize = 14
Brand.TextColor3 = U.TEXT; Brand.TextXAlignment = Enum.TextXAlignment.Left
Brand.Text = "Amethyst | Rivals"; Brand.ZIndex = 2; Brand.Parent = Sidebar

local brandDiv = Instance.new("Frame", Sidebar)
brandDiv.BackgroundColor3 = U.BORDER; brandDiv.BorderSizePixel = 0
brandDiv.Size = UDim2.new(1, -26, 0, 1); brandDiv.Position = UDim2.new(0, 13, 0, 42); brandDiv.ZIndex = 2

local navButtons = {}
local function makeNavBtn(name, yoffset)
    local btn = Instance.new("TextButton")
    btn.BackgroundColor3 = U.CARD; btn.BackgroundTransparency = 1
    btn.BorderSizePixel = 0; btn.Size = UDim2.new(1, -18, 0, 32)
    btn.Position = UDim2.new(0, 9, 0, yoffset); btn.Text = ""
    btn.AutoButtonColor = false; btn.ZIndex = 3; btn.Parent = Sidebar
    corner(btn, 6)

    local dot = Instance.new("Frame")
    dot.BackgroundColor3 = U.TEXT_MUTE; dot.BorderSizePixel = 0
    dot.Size = UDim2.new(0, 4, 0, 4); dot.Position = UDim2.new(0, 10, 0.5, -2)
    dot.ZIndex = 4; dot.Parent = btn
    corner(dot, 2)

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -26, 1, 0); lbl.Position = UDim2.new(0, 24, 0, 0)
    lbl.Font = Enum.Font.GothamMedium; lbl.TextSize = 11
    lbl.TextColor3 = U.TEXT_DIM; lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = name; lbl.ZIndex = 4; lbl.Parent = btn

    btn.MouseEnter:Connect(function()
        if btn:GetAttribute("active") then return end
        TweenService:Create(btn, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            BackgroundTransparency = 0.5,
            Position = UDim2.new(0, 12, 0, yoffset),
        }):Play()
        TweenService:Create(lbl, TweenInfo.new(0.15), {TextColor3 = U.TEXT}):Play()
    end)
    btn.MouseLeave:Connect(function()
        if btn:GetAttribute("active") then return end
        TweenService:Create(btn, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 9, 0, yoffset),
        }):Play()
        TweenService:Create(lbl, TweenInfo.new(0.15), {TextColor3 = U.TEXT_DIM}):Play()
    end)
    navButtons[name] = {btn = btn, dot = dot, label = lbl, yoffset = yoffset}
end

local NavIndicator = Instance.new("Frame")
NavIndicator.BackgroundColor3 = U.ACCENT
NavIndicator.BorderSizePixel = 0
NavIndicator.Size = UDim2.new(0, 3, 0, 20)
NavIndicator.Position = UDim2.new(0, 4, 0, 58)
NavIndicator.ZIndex = 5
NavIndicator.Parent = Sidebar
corner(NavIndicator, 1.5)

makeNavBtn("Combat", 52)
makeNavBtn("Visual", 90)
makeNavBtn("Misc", 128)
makeNavBtn("Config", 166)

-- User profile card
local UserCard = Instance.new("Frame")
UserCard.BackgroundColor3 = U.CARD; UserCard.BorderSizePixel = 0
UserCard.Size = UDim2.new(1, -22, 0, 42); UserCard.Position = UDim2.new(0, 11, 1, -52)
UserCard.ZIndex = 2; UserCard.Parent = Sidebar
corner(UserCard, 6); stroke(UserCard, U.BORDER, 1)

local userDot = Instance.new("Frame")
userDot.BackgroundColor3 = U.GOOD; userDot.BorderSizePixel = 0
userDot.Size = UDim2.new(0, 6, 0, 6); userDot.Position = UDim2.new(0, 10, 0.5, -3)
userDot.ZIndex = 3; userDot.Parent = UserCard
corner(userDot, 3)

local userNameLbl = Instance.new("TextLabel")
userNameLbl.BackgroundTransparency = 1
userNameLbl.Size = UDim2.new(1, -26, 0, 14); userNameLbl.Position = UDim2.new(0, 22, 0, 7)
userNameLbl.Font = Enum.Font.GothamBold; userNameLbl.TextSize = 10
userNameLbl.TextColor3 = U.TEXT; userNameLbl.TextXAlignment = Enum.TextXAlignment.Left
userNameLbl.Text = LocalPlayer.DisplayName; userNameLbl.ZIndex = 3; userNameLbl.Parent = UserCard

local userRoleLbl = Instance.new("TextLabel")
userRoleLbl.BackgroundTransparency = 1
userRoleLbl.Size = UDim2.new(1, -26, 0, 12); userRoleLbl.Position = UDim2.new(0, 22, 0, 22)
userRoleLbl.Font = Enum.Font.Code; userRoleLbl.TextSize = 9
userRoleLbl.TextColor3 = U.ACCENT; userRoleLbl.TextXAlignment = Enum.TextXAlignment.Left
userRoleLbl.Text = "● Safe"; userRoleLbl.ZIndex = 3; userRoleLbl.Parent = UserCard

-- Content Frame
local Content = Instance.new("Frame")
Content.BackgroundTransparency = 1
Content.Size = UDim2.new(1, -155, 1, -40); Content.Position = UDim2.new(0, 155, 0, 40)
Content.Parent = Window

local Pages = {}
local function makePage(name)
    local sf = Instance.new("ScrollingFrame")
    sf.BackgroundTransparency = 1; sf.BorderSizePixel = 0
    sf.Size = UDim2.new(1, 0, 1, 0)
    sf.CanvasSize = UDim2.new(0, 0, 0, 0)
    sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sf.ScrollBarThickness = 3; sf.ScrollBarImageColor3 = U.BORDER
    sf.Visible = false; sf.Parent = Content
    local pad = Instance.new("UIPadding", sf)
    pad.PaddingLeft = UDim.new(0, 10); pad.PaddingRight = UDim.new(0, 10)
    pad.PaddingTop = UDim.new(0, 10); pad.PaddingBottom = UDim.new(0, 10)
    local layout = Instance.new("UIListLayout", sf)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 8)
    Pages[name] = sf
end

-- ═══════════════════════════════════════════════════════════
-- UPGRADED WIDGETS WITH ANIMATIONS
-- ═══════════════════════════════════════════════════════════
local function makeSection(parent, title)
    local card = Instance.new("Frame")
    card.BackgroundColor3 = U.CARD
    card.BackgroundTransparency = 0.16
    card.BorderSizePixel = 0
    card.Size = UDim2.new(1, 0, 0, 0); card.AutomaticSize = Enum.AutomaticSize.Y
    card.Parent = parent
    corner(card, 7)
    local cardStroke = stroke(card, U.BORDER, 1)

    local cardLayout = Instance.new("UIListLayout", card)
    cardLayout.SortOrder = Enum.SortOrder.LayoutOrder
    cardLayout.Padding = UDim.new(0, 0)

    local header = Instance.new("TextButton")
    header.LayoutOrder = 1
    header.BackgroundTransparency = 1
    header.AutoButtonColor = false
    header.Text = ""
    header.Size = UDim2.new(1, 0, 0, 28)
    header.Parent = card

    local cSheen = Instance.new("Frame", header)
    cSheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    cSheen.BackgroundTransparency = 0.93
    cSheen.BorderSizePixel = 0
    cSheen.Size = UDim2.new(1, 0, 0, 1)
    cSheen.Position = UDim2.new(0, 0, 0, 0)

    local accentDot = Instance.new("Frame")
    accentDot.BackgroundColor3 = U.ACCENT; accentDot.BorderSizePixel = 0
    accentDot.Size = UDim2.new(0, 3, 0, 12); accentDot.Position = UDim2.new(0, 10, 0.5, -6)
    accentDot.Parent = header
    corner(accentDot, 1.5)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.BackgroundTransparency = 1
    titleLbl.Size = UDim2.new(1, -44, 1, 0); titleLbl.Position = UDim2.new(0, 20, 0, 0)
    titleLbl.Font = Enum.Font.GothamBold; titleLbl.TextSize = 11
    titleLbl.TextColor3 = U.TEXT; titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Text = title; titleLbl.Parent = header

    local chev = Instance.new("TextLabel")
    chev.BackgroundTransparency = 1
    chev.Size = UDim2.new(0, 18, 0, 18); chev.Position = UDim2.new(1, -24, 0.5, -9)
    chev.Font = Enum.Font.GothamBold; chev.TextSize = 10
    chev.TextColor3 = U.TEXT_MUTE; chev.Text = "▾"
    chev.Parent = header

    local container = Instance.new("Frame")
    container.LayoutOrder = 2
    container.BackgroundTransparency = 1
    container.Size = UDim2.new(1, 0, 0, 0)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.Parent = card

    local list = Instance.new("UIListLayout", container)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Padding = UDim.new(0, 3)

    local cpad = Instance.new("UIPadding", container)
    cpad.PaddingLeft = UDim.new(0, 10); cpad.PaddingRight = UDim.new(0, 10); cpad.PaddingBottom = UDim.new(0, 9); cpad.PaddingTop = UDim.new(0, 2)

    local collapsed = false
    header.MouseButton1Click:Connect(function()
        collapsed = not collapsed
        container.Visible = not collapsed
        TweenService:Create(chev, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Rotation = collapsed and -90 or 0,
            TextColor3 = collapsed and U.ACCENT or U.TEXT_MUTE,
        }):Play()
    end)

    card.MouseEnter:Connect(function()
        TweenService:Create(cardStroke, TweenInfo.new(0.18), {Color = U.BORDER_HI}):Play()
        TweenService:Create(accentDot, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            BackgroundColor3 = U.ACCENT_H,
            Size = UDim2.new(0, 3, 0, 16),
            Position = UDim2.new(0, 10, 0.5, -8),
        }):Play()
    end)
    card.MouseLeave:Connect(function()
        TweenService:Create(cardStroke, TweenInfo.new(0.18), {Color = U.BORDER}):Play()
        TweenService:Create(accentDot, TweenInfo.new(0.18), {
            BackgroundColor3 = U.ACCENT,
            Size = UDim2.new(0, 3, 0, 12),
            Position = UDim2.new(0, 10, 0.5, -6),
        }):Play()
    end)

    return container
end

-- ANIMATED TOGGLE ROW (Squish & Spring Bounce Animation)
local function makeToggleRow(parent, label, initial, callback)
    local row = Instance.new("Frame")
    row.BackgroundTransparency = 1
    row.Size = UDim2.new(1, 0, 0, 22); row.Parent = parent

    local lbl = Instance.new("TextLabel"); lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -44, 1, 0); lbl.Position = UDim2.new(0, 0, 0, 0)
    lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11
    lbl.TextColor3 = U.TEXT_DIM; lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = label; lbl.Parent = row

    local track = Instance.new("Frame")
    track.BackgroundColor3 = initial and U.ACCENT or U.CARD2
    track.BorderSizePixel = 0
    track.Size = UDim2.new(0, 28, 0, 13)
    track.Position = UDim2.new(1, -28, 0.5, -6.5)
    track.Parent = row
    corner(track, 6.5)
    local trackStroke = stroke(track, initial and U.ACCENT or U.BORDER, 1)

    local knob = Instance.new("Frame")
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Size = UDim2.new(0, 9, 0, 9)
    knob.Position = initial and UDim2.new(1, -11, 0.5, -4.5) or UDim2.new(0, 2, 0.5, -4.5)
    knob.Parent = track
    corner(knob, 4.5)

    local checked = initial
    local btn = Instance.new("TextButton")
    btn.BackgroundTransparency = 1
    btn.Size = UDim2.new(1, 0, 1, 0); btn.Text = ""
    btn.AutoButtonColor = false; btn.Parent = row

    btn.MouseButton1Click:Connect(function()
        checked = not checked
        local targetPos = checked and UDim2.new(1, -11, 0.5, -4.5) or UDim2.new(0, 2, 0.5, -4.5)
        U.spawnRipple(row, checked and U.ACCENT or U.TEXT_DIM)

        -- Interactive squish effect
        TweenService:Create(knob, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 12, 0, 7),
        }):Play()
        task.delay(0.08, function()
            TweenService:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Position = targetPos,
                Size = UDim2.new(0, 9, 0, 9),
            }):Play()
        end)
        
        TweenService:Create(track, TweenInfo.new(0.18), {BackgroundColor3 = checked and U.ACCENT or U.CARD2}):Play()
        TweenService:Create(trackStroke, TweenInfo.new(0.18), {Color = checked and U.ACCENT or U.BORDER}):Play()
        if callback then callback(checked) end
    end)

    row.MouseEnter:Connect(function()
        TweenService:Create(lbl, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            TextColor3 = U.TEXT,
            Position = UDim2.new(0, 3, 0, 0),
        }):Play()
        TweenService:Create(trackStroke, TweenInfo.new(0.15), {Color = checked and U.ACCENT_H or U.BORDER_HI}):Play()
    end)
    row.MouseLeave:Connect(function()
        TweenService:Create(lbl, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            TextColor3 = U.TEXT_DIM,
            Position = UDim2.new(0, 0, 0, 0),
        }):Play()
        TweenService:Create(trackStroke, TweenInfo.new(0.15), {Color = checked and U.ACCENT or U.BORDER}):Play()
    end)
    return row
end

-- ANIMATED SLIDER ROW (Interactive Thumb & Track Growth)
local function makeSliderRow(parent, label, minv, maxv, initial, callback, fmt)
    local row = Instance.new("Frame")
    row.BackgroundTransparency = 1
    row.Size = UDim2.new(1, 0, 0, 30); row.Parent = parent

    local lbl = Instance.new("TextLabel"); lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(0.6, 0, 0, 13); lbl.Position = UDim2.new(0, 0, 0, 0)
    lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11
    lbl.TextColor3 = U.TEXT_DIM; lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = label; lbl.Parent = row

    local valLbl = Instance.new("TextLabel"); valLbl.BackgroundTransparency = 1
    valLbl.Size = UDim2.new(0.4, 0, 0, 13); valLbl.Position = UDim2.new(0.6, 0, 0, 0)
    valLbl.Font = Enum.Font.Code; valLbl.TextSize = 11
    valLbl.TextColor3 = U.TEXT; valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Text = fmt and fmt(initial) or tostring(initial); valLbl.Parent = row

    local track = Instance.new("Frame")
    track.BackgroundColor3 = U.CARD2; track.BorderSizePixel = 0
    track.Size = UDim2.new(1, 0, 0, 3); track.Position = UDim2.new(0, 0, 0, 20)
    track.Parent = row
    corner(track, 1.5)

    local frac = math.clamp((initial - minv) / math.max(1, maxv - minv), 0, 1)
    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = U.ACCENT; fill.BorderSizePixel = 0
    fill.Size = UDim2.new(frac, 0, 1, 0)
    fill.Parent = track
    corner(fill, 1.5)

    local thumb = Instance.new("Frame")
    thumb.BackgroundColor3 = Color3.new(1, 1, 1); thumb.BorderSizePixel = 0
    thumb.Size = UDim2.new(0, 9, 0, 9)
    thumb.Position = UDim2.new(frac, -4.5, 0.5, -4.5)
    thumb.Parent = track
    corner(thumb, 4.5)

    local drag = false
    local moveConn, upConn
    local function upd(posX)
        local tW = math.max(track.AbsoluteSize.X, 1)
        local rel = math.clamp((posX - track.AbsolutePosition.X) / tW, 0, 1)
        local val = math.floor(minv + rel * (maxv - minv) + 0.5)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        thumb.Position = UDim2.new(rel, -4.5, 0.5, -4.5)
        valLbl.Text = fmt and fmt(val) or tostring(val)
        valLbl.TextColor3 = U.ACCENT_H
        if callback then callback(val) end
    end

    local function stopDrag()
        if not drag then return end
        drag = false
        if moveConn then moveConn:Disconnect(); moveConn = nil end
        if upConn then upConn:Disconnect(); upConn = nil end
        TweenService:Create(thumb, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 9, 0, 9),
            Position = UDim2.new(thumb.Position.X.Scale, -4.5, 0.5, -4.5),
        }):Play()
        TweenService:Create(track, TweenInfo.new(0.2), {Size = UDim2.new(1, 0, 0, 3)}):Play()
        TweenService:Create(fill, TweenInfo.new(0.2), {BackgroundColor3 = U.ACCENT}):Play()
        TweenService:Create(valLbl, TweenInfo.new(0.2), {TextColor3 = U.TEXT}):Play()
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = true
            upd(input.Position.X)
            TweenService:Create(thumb, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size = UDim2.new(0, 13, 0, 13),
                Position = UDim2.new(thumb.Position.X.Scale, -6.5, 0.5, -6.5),
            }):Play()
            TweenService:Create(track, TweenInfo.new(0.15), {Size = UDim2.new(1, 0, 0, 5)}):Play()
            TweenService:Create(fill, TweenInfo.new(0.15), {BackgroundColor3 = U.ACCENT_H}):Play()

            if moveConn then moveConn:Disconnect() end
            if upConn then upConn:Disconnect() end
            moveConn = UserInputService.InputChanged:Connect(function(inp)
                if drag and inp.UserInputType == Enum.UserInputType.MouseMovement then
                    upd(inp.Position.X)
                end
            end)
            upConn = UserInputService.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                    stopDrag()
                end
            end)
        end
    end)

    row.MouseEnter:Connect(function()
        TweenService:Create(lbl, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            TextColor3 = U.TEXT,
            Position = UDim2.new(0, 3, 0, 0),
        }):Play()
        if not drag then
            TweenService:Create(track, TweenInfo.new(0.15), {Size = UDim2.new(1, 0, 0, 4)}):Play()
        end
    end)
    row.MouseLeave:Connect(function()
        TweenService:Create(lbl, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            TextColor3 = U.TEXT_DIM,
            Position = UDim2.new(0, 0, 0, 0),
        }):Play()
        if not drag then
            TweenService:Create(track, TweenInfo.new(0.15), {Size = UDim2.new(1, 0, 0, 3)}):Play()
        end
    end)
    return row
end

-- ANIMATED DROPDOWN BAR (Rotating Chevron, Smart Clamping, Live Search Filter)
local OpenDropdown = nil
local OpenDropdownArrow = nil

local function closeDropdown()
    if U.DropdownOutsideConn then
        pcall(function() U.DropdownOutsideConn:Disconnect() end)
        U.DropdownOutsideConn = nil
    end
    U.OpenDropdownBtn = nil
    if OpenDropdownArrow then
        TweenService:Create(OpenDropdownArrow, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Rotation = 0}):Play()
        OpenDropdownArrow = nil
    end
    if OpenDropdown then
        local p = OpenDropdown; OpenDropdown = nil
        local t = TweenService:Create(p, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = UDim2.new(p.Size.X.Scale, p.Size.X.Offset, 0, 0)
        })
        t:Play()
        t.Completed:Connect(function() pcall(function() p:Destroy() end) end)
    end
end

local function makeDropdownRow(parent, label, options, initial, callback)
    local row = Instance.new("Frame")
    row.BackgroundTransparency = 1
    row.Size = UDim2.new(1, 0, 0, 24); row.Parent = parent

    local lbl = Instance.new("TextLabel"); lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(0.45, 0, 1, 0); lbl.Position = UDim2.new(0, 0, 0, 0)
    lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11
    lbl.TextColor3 = U.TEXT_DIM; lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = label; lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.BackgroundColor3 = U.CARD2; btn.BorderSizePixel = 0
    btn.Size = UDim2.new(0, 160, 0, 20); btn.Position = UDim2.new(1, -160, 0.5, -10)
    btn.Font = Enum.Font.Gotham; btn.TextSize = 11
    btn.TextColor3 = U.TEXT; btn.Text = tostring(initial or options[1] or "")
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.TextTruncate = Enum.TextTruncate.AtEnd
    btn.AutoButtonColor = false; btn.Parent = row
    corner(btn, 4)
    local btnStroke = stroke(btn, U.BORDER, 1)
    local pad = Instance.new("UIPadding", btn)
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 18)

    local arrow = Instance.new("TextLabel")
    arrow.BackgroundTransparency = 1
    arrow.Size = UDim2.new(0, 14, 1, 0); arrow.Position = UDim2.new(1, 2, 0, 0)
    arrow.Font = Enum.Font.GothamBold; arrow.TextSize = 10
    arrow.TextColor3 = U.TEXT_DIM; arrow.Text = "▾"
    arrow.Parent = btn

    local function buildPopup()
        if OpenDropdown then closeDropdown() end
        U.OpenDropdownBtn = btn

        local hasSearch = (#options > 8)
        local searchH = hasSearch and 26 or 0
        local listH = math.min(#options * 22 + 4, 160)
        local targetSize = searchH + listH

        local ax = btn.AbsolutePosition.X - Window.AbsolutePosition.X
        local ay = btn.AbsolutePosition.Y - Window.AbsolutePosition.Y + 22
        local winH = Window.AbsoluteSize.Y > 0 and Window.AbsoluteSize.Y or 450
        if ay + targetSize > winH - 8 then
            ay = math.max(44, (btn.AbsolutePosition.Y - Window.AbsolutePosition.Y) - targetSize - 4)
        end

        local popup = Instance.new("Frame")
        popup.BackgroundColor3 = U.CARD
        popup.BackgroundTransparency = 0.03
        popup.BorderSizePixel = 0
        popup.Size = UDim2.new(0, 160, 0, 0)
        popup.Position = UDim2.new(0, ax, 0, ay)
        popup.ZIndex = 100; popup.ClipsDescendants = true
        popup.Active = true
        popup.Parent = Window
        corner(popup, 6); stroke(popup, U.BORDER_HI, 1)

        TweenService:Create(arrow, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Rotation = 180}):Play()
        OpenDropdownArrow = arrow

        local searchBox = nil
        if hasSearch then
            searchBox = Instance.new("TextBox", popup)
            searchBox.BackgroundColor3 = U.CARD2
            searchBox.BorderSizePixel = 0
            searchBox.Size = UDim2.new(1, -8, 0, 20)
            searchBox.Position = UDim2.new(0, 4, 0, 4)
            searchBox.Font = Enum.Font.Gotham
            searchBox.TextSize = 10
            searchBox.TextColor3 = U.TEXT
            searchBox.PlaceholderText = "Search..."
            searchBox.PlaceholderColor3 = U.TEXT_MUTE
            searchBox.TextXAlignment = Enum.TextXAlignment.Left
            searchBox.ClearTextOnFocus = false
            searchBox.Text = ""
            searchBox.ZIndex = 102
            corner(searchBox, 4)
            stroke(searchBox, U.BORDER, 1)
            local spad = Instance.new("UIPadding", searchBox)
            spad.PaddingLeft = UDim.new(0, 6)
        end

        local scroll = Instance.new("ScrollingFrame")
        scroll.BackgroundTransparency = 1
        scroll.BorderSizePixel = 0
        scroll.Size = UDim2.new(1, 0, 1, -searchH)
        scroll.Position = UDim2.new(0, 0, 0, searchH)
        scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        scroll.ScrollBarThickness = 3
        scroll.ScrollBarImageColor3 = U.ACCENT
        scroll.ZIndex = 101
        scroll.Parent = popup

        local sLayout = Instance.new("UIListLayout", scroll)
        sLayout.SortOrder = Enum.SortOrder.LayoutOrder
        sLayout.Padding = UDim.new(0, 1)
        local sPad = Instance.new("UIPadding", scroll)
        sPad.PaddingTop = UDim.new(0, 2); sPad.PaddingBottom = UDim.new(0, 2)
        sPad.PaddingLeft = UDim.new(0, 2); sPad.PaddingRight = UDim.new(0, 4)

        local optButtons = {}
        for i, opt in ipairs(options) do
            local optStr = tostring(opt)
            local optBtn = Instance.new("TextButton")
            optBtn.LayoutOrder = i
            optBtn.BackgroundColor3 = U.CARD; optBtn.BackgroundTransparency = 1
            optBtn.BorderSizePixel = 0
            optBtn.Size = UDim2.new(1, 0, 0, 21)
            optBtn.Font = Enum.Font.Gotham; optBtn.TextSize = 11
            optBtn.TextColor3 = (optStr == btn.Text) and U.ACCENT_H or U.TEXT
            optBtn.Text = optStr
            optBtn.TextXAlignment = Enum.TextXAlignment.Left
            optBtn.TextTruncate = Enum.TextTruncate.AtEnd
            optBtn.AutoButtonColor = false; optBtn.ZIndex = 102; optBtn.Parent = scroll
            corner(optBtn, 3)
            local opad = Instance.new("UIPadding", optBtn); opad.PaddingLeft = UDim.new(0, 8)

            optBtn.MouseEnter:Connect(function()
                TweenService:Create(optBtn, TweenInfo.new(0.12), {BackgroundTransparency = 0, BackgroundColor3 = U.CARD_HOV}):Play()
                TweenService:Create(opad, TweenInfo.new(0.12), {PaddingLeft = UDim.new(0, 12)}):Play()
            end)
            optBtn.MouseLeave:Connect(function()
                TweenService:Create(optBtn, TweenInfo.new(0.12), {BackgroundTransparency = 1}):Play()
                TweenService:Create(opad, TweenInfo.new(0.12), {PaddingLeft = UDim.new(0, 8)}):Play()
            end)
            optBtn.MouseButton1Click:Connect(function()
                btn.Text = optStr
                if callback then callback(opt) end
                closeDropdown()
            end)
            table.insert(optButtons, { Btn = optBtn, Lower = optStr:lower() })
        end

        if searchBox then
            searchBox:GetPropertyChangedSignal("Text"):Connect(function()
                local q = searchBox.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
                for _, item in ipairs(optButtons) do
                    item.Btn.Visible = (q == "") or (item.Lower:find(q, 1, true) ~= nil)
                end
            end)
        end

        OpenDropdown = popup
        TweenService:Create(popup, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 160, 0, targetSize)
        }):Play()

        U.DropdownOutsideConn = UserInputService.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                if not OpenDropdown then return end
                local mx, my = inp.Position.X, inp.Position.Y
                local px, py = popup.AbsolutePosition.X, popup.AbsolutePosition.Y
                local pw, ph = popup.AbsoluteSize.X, popup.AbsoluteSize.Y
                local bx, by = btn.AbsolutePosition.X, btn.AbsolutePosition.Y
                local bw, bh = btn.AbsoluteSize.X, btn.AbsoluteSize.Y
                local inPopup = (mx >= px and mx <= px + pw and my >= py and my <= py + ph)
                local inBtn = (mx >= bx and mx <= bx + bw and my >= by and my <= by + bh)
                if not inPopup and not inBtn then
                    task.defer(closeDropdown)
                end
            end
        end)
    end

    btn.MouseButton1Click:Connect(function()
        if OpenDropdown and U.OpenDropdownBtn == btn then
            closeDropdown()
        else
            buildPopup()
        end
    end)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = U.CARD_HOV}):Play()
        TweenService:Create(btnStroke, TweenInfo.new(0.15), {Color = U.ACCENT}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = U.CARD2}):Play()
        TweenService:Create(btnStroke, TweenInfo.new(0.15), {Color = U.BORDER}):Play()
    end)
    row.MouseEnter:Connect(function()
        TweenService:Create(lbl, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            TextColor3 = U.TEXT,
            Position = UDim2.new(0, 3, 0, 0),
        }):Play()
    end)
    row.MouseLeave:Connect(function()
        TweenService:Create(lbl, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            TextColor3 = U.TEXT_DIM,
            Position = UDim2.new(0, 0, 0, 0),
        }):Play()
    end)
    return row
end

-- ═══════════════════════════════════════════════════════════
-- BÀN DI MÀU HSV ĐẦY ĐỦ VÀ HIỆN ĐẠI (MODERN 2D HSV TRACKPAD)
-- ═══════════════════════════════════════════════════════════
local OpenColorPicker = nil
local PickerConnections = {}

local function closeColorPicker()
    for _, c in ipairs(PickerConnections) do
        if typeof(c) == "RBXScriptConnection" then
            pcall(function() c:Disconnect() end)
        elseif type(c) == "table" and c.Disconnect then
            pcall(function() c:Disconnect() end)
        end
    end
    PickerConnections = {}
    if OpenColorPicker then
        local cp = OpenColorPicker
        OpenColorPicker = nil
        local t = TweenService:Create(cp, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            BackgroundTransparency = 1,
            Position = UDim2.new(cp.Position.X.Scale, cp.Position.X.Offset, cp.Position.Y.Scale, cp.Position.Y.Offset + 12),
        })
        t:Play()
        t.Completed:Connect(function()
            pcall(function() cp:Destroy() end)
        end)
    end
end

local function safeHex(c)
    local r = math.clamp(math.floor(c.R * 255 + 0.5), 0, 255)
    local g = math.clamp(math.floor(c.G * 255 + 0.5), 0, 255)
    local b = math.clamp(math.floor(c.B * 255 + 0.5), 0, 255)
    return string.format("%02X%02X%02X", r, g, b)
end

local function openColorPicker(anchorX, anchorY, initial, callback)
    if OpenColorPicker then closeColorPicker() end

    local h0, s0, v0 = initial:ToHSV()
    local curH, curS, curV = h0, s0, v0

    local padW = 264
    local padH = 328

    local winW = Window.AbsoluteSize.X > 0 and Window.AbsoluteSize.X or 700
    local winH = Window.AbsoluteSize.Y > 0 and Window.AbsoluteSize.Y or 450
    anchorX = math.clamp(anchorX, 10, math.max(10, winW - padW - 10))
    anchorY = math.clamp(anchorY, 10, math.max(10, winH - padH - 10))

    local picker = Instance.new("Frame")
    picker.Name = "Amethyst_HSVPad"
    picker.Active = true
    picker.BackgroundColor3 = Color3.fromRGB(12, 16, 26)
    picker.BackgroundTransparency = 0.04
    picker.BorderSizePixel = 0
    picker.Size = UDim2.new(0, padW, 0, padH)
    picker.Position = UDim2.new(0, anchorX, 0, anchorY + 10)
    picker.ZIndex = 600
    picker.ClipsDescendants = false
    picker.Parent = Window
    corner(picker, 10)
    stroke(picker, U.BORDER_HI, 1.2)
    OpenColorPicker = picker

    -- Smooth entrance animation
    TweenService:Create(picker, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, anchorX, 0, anchorY)
    }):Play()

    -- Top subtle neon glow line
    local topGlow = Instance.new("Frame", picker)
    topGlow.Active = false
    topGlow.BackgroundColor3 = U.ACCENT
    topGlow.BackgroundTransparency = 0.3
    topGlow.BorderSizePixel = 0
    topGlow.Size = UDim2.new(1, -20, 0, 1.5)
    topGlow.Position = UDim2.new(0, 10, 0, 0)
    topGlow.ZIndex = 601
    corner(topGlow, 1)

    -- HEADER: Title + Close Button
    local header = Instance.new("Frame", picker)
    header.BackgroundTransparency = 1
    header.Size = UDim2.new(1, -20, 0, 24)
    header.Position = UDim2.new(0, 10, 0, 6)
    header.ZIndex = 601

    local headerIcon = Instance.new("TextLabel", header)
    headerIcon.BackgroundTransparency = 1
    headerIcon.Size = UDim2.new(0, 16, 1, 0)
    headerIcon.Font = Enum.Font.GothamBold
    headerIcon.TextSize = 12
    headerIcon.TextColor3 = U.ACCENT_H
    headerIcon.Text = "❖"
    headerIcon.ZIndex = 602

    local headerLbl = Instance.new("TextLabel", header)
    headerLbl.BackgroundTransparency = 1
    headerLbl.Size = UDim2.new(1, -44, 1, 0)
    headerLbl.Position = UDim2.new(0, 18, 0, 0)
    headerLbl.Font = Enum.Font.GothamBold
    headerLbl.TextSize = 11
    headerLbl.TextColor3 = U.TEXT
    headerLbl.TextXAlignment = Enum.TextXAlignment.Left
    headerLbl.Text = "BÀN DI MÀU HSV"
    headerLbl.ZIndex = 602

    local closeBtn = Instance.new("TextButton", header)
    closeBtn.BackgroundTransparency = 1
    closeBtn.Size = UDim2.new(0, 20, 0, 20)
    closeBtn.Position = UDim2.new(1, -20, 0.5, -10)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 12
    closeBtn.TextColor3 = U.TEXT_MUTE
    closeBtn.Text = "✕"
    closeBtn.AutoButtonColor = false
    closeBtn.ZIndex = 602

    closeBtn.MouseEnter:Connect(function()
        TweenService:Create(closeBtn, TweenInfo.new(0.12), {TextColor3 = Color3.fromRGB(255, 90, 90)}):Play()
    end)
    closeBtn.MouseLeave:Connect(function()
        TweenService:Create(closeBtn, TweenInfo.new(0.12), {TextColor3 = U.TEXT_MUTE}):Play()
    end)
    closeBtn.MouseButton1Click:Connect(closeColorPicker)

    -- ═══════════════════════════════════════════════════════════
    -- 1. BÀN DI 2D (SATURATION - VALUE CANVAS TRACKPAD)
    -- ═══════════════════════════════════════════════════════════
    local svPad = Instance.new("TextButton", picker)
    svPad.Name = "SVTrackpad"
    svPad.Text = ""
    svPad.AutoButtonColor = false
    svPad.Active = true
    svPad.BackgroundColor3 = Color3.fromHSV(curH, 1, 1)
    svPad.BorderSizePixel = 0
    svPad.Size = UDim2.new(1, -20, 0, 130)
    svPad.Position = UDim2.new(0, 10, 0, 32)
    svPad.ClipsDescendants = true
    svPad.ZIndex = 602
    corner(svPad, 6)
    stroke(svPad, U.BORDER_HI, 1)

    -- Horizontal gradient (White -> Transparent: Saturation 0 to 1)
    local whiteOverlay = Instance.new("Frame", svPad)
    whiteOverlay.Active = false
    whiteOverlay.BackgroundColor3 = Color3.new(1, 1, 1)
    whiteOverlay.BorderSizePixel = 0
    whiteOverlay.Size = UDim2.new(1, 0, 1, 0)
    whiteOverlay.ZIndex = 603
    local wGrad = Instance.new("UIGradient", whiteOverlay)
    wGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(1, 1)
    })

    -- Vertical gradient (Transparent -> Black: Value 1 to 0)
    local blackOverlay = Instance.new("Frame", svPad)
    blackOverlay.Active = false
    blackOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
    blackOverlay.BorderSizePixel = 0
    blackOverlay.Size = UDim2.new(1, 0, 1, 0)
    blackOverlay.ZIndex = 604
    local bGrad = Instance.new("UIGradient", blackOverlay)
    bGrad.Rotation = 90
    bGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(1, 0)
    })

    -- Bàn di Reticle / Aim Cursor (Con trỏ bàn di 2 lớp hiện đại)
    local svCursor = Instance.new("Frame", svPad)
    svCursor.Active = false
    svCursor.BackgroundTransparency = 1
    svCursor.BorderSizePixel = 0
    svCursor.Size = UDim2.new(0, 12, 0, 12)
    svCursor.Position = UDim2.new(curS, -6, 1 - curV, -6)
    svCursor.ZIndex = 605
    corner(svCursor, 6)
    stroke(svCursor, Color3.new(0, 0, 0), 2)

    local svCursorInner = Instance.new("Frame", svCursor)
    svCursorInner.Active = false
    svCursorInner.BackgroundTransparency = 1
    svCursorInner.BorderSizePixel = 0
    svCursorInner.Size = UDim2.new(1, 0, 1, 0)
    svCursorInner.ZIndex = 606
    corner(svCursorInner, 6)
    stroke(svCursorInner, Color3.new(1, 1, 1), 1)

    local svDot = Instance.new("Frame", svCursor)
    svDot.Active = false
    svDot.BackgroundColor3 = Color3.new(1, 1, 1)
    svDot.BorderSizePixel = 0
    svDot.Size = UDim2.new(0, 2, 0, 2)
    svDot.Position = UDim2.new(0.5, -1, 0.5, -1)
    svDot.ZIndex = 607
    corner(svDot, 1)

    -- ═══════════════════════════════════════════════════════════
    -- 2. THANH DẢI MÀU CẦU VỒNG (HUE SPECTRUM SLIDER)
    -- ═══════════════════════════════════════════════════════════
    local hueBar = Instance.new("TextButton", picker)
    hueBar.Name = "HueBar"
    hueBar.Text = ""
    hueBar.AutoButtonColor = false
    hueBar.Active = true
    hueBar.BackgroundColor3 = Color3.new(1, 1, 1)
    hueBar.BorderSizePixel = 0
    hueBar.Size = UDim2.new(1, -20, 0, 14)
    hueBar.Position = UDim2.new(0, 10, 0, 168)
    hueBar.ZIndex = 602
    corner(hueBar, 5)
    stroke(hueBar, U.BORDER_HI, 1)

    local hueGrad = Instance.new("UIGradient", hueBar)
    hueGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
        ColorSequenceKeypoint.new(1/6, Color3.fromRGB(255, 255, 0)),
        ColorSequenceKeypoint.new(2/6, Color3.fromRGB(0, 255, 0)),
        ColorSequenceKeypoint.new(3/6, Color3.fromRGB(0, 255, 255)),
        ColorSequenceKeypoint.new(4/6, Color3.fromRGB(0, 0, 255)),
        ColorSequenceKeypoint.new(5/6, Color3.fromRGB(255, 0, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
    })

    local hueThumb = Instance.new("Frame", hueBar)
    hueThumb.Active = false
    hueThumb.BackgroundColor3 = Color3.new(1, 1, 1)
    hueThumb.BorderSizePixel = 0
    hueThumb.Size = UDim2.new(0, 6, 1, 2)
    hueThumb.Position = UDim2.new(curH, -3, 0, -1)
    hueThumb.ZIndex = 605
    corner(hueThumb, 2)
    stroke(hueThumb, Color3.fromRGB(15, 20, 30), 1.2)

    -- ═══════════════════════════════════════════════════════════
    -- 3. HÀNG PRESET MÀU TACTICAL NEON
    -- ═══════════════════════════════════════════════════════════
    local presetRow = Instance.new("Frame", picker)
    presetRow.BackgroundTransparency = 1
    presetRow.Size = UDim2.new(1, -20, 0, 16)
    presetRow.Position = UDim2.new(0, 10, 0, 189)
    presetRow.ZIndex = 602

    local presets = {
        Color3.fromRGB(56, 130, 255),  -- Neon Blue
        Color3.fromRGB(0, 235, 255),   -- Cyber Cyan
        Color3.fromRGB(60, 250, 160),  -- Mint Green
        Color3.fromRGB(70, 240, 70),   -- Lime
        Color3.fromRGB(255, 200, 40),  -- Gold / Amber
        Color3.fromRGB(255, 125, 30),  -- Hyper Orange
        Color3.fromRGB(255, 60, 60),   -- Crimson Red
        Color3.fromRGB(255, 80, 180),  -- Hot Pink
        Color3.fromRGB(180, 85, 255),  -- Royal Purple
        Color3.fromRGB(245, 250, 255), -- Ice White
    }

    -- ═══════════════════════════════════════════════════════════
    -- 4. HIỂN THỊ THÔNG SỐ ĐẦY ĐỦ (READOUTS & CONTROLS)
    -- ═══════════════════════════════════════════════════════════
    local infoCard = Instance.new("Frame", picker)
    infoCard.BackgroundColor3 = U.CARD2
    infoCard.BackgroundTransparency = 0.5
    infoCard.BorderSizePixel = 0
    infoCard.Size = UDim2.new(1, -20, 0, 52)
    infoCard.Position = UDim2.new(0, 10, 0, 211)
    infoCard.ZIndex = 602
    corner(infoCard, 6)
    stroke(infoCard, U.BORDER, 1)

    -- Split preview: Cũ vs Mới
    local previewBox = Instance.new("Frame", infoCard)
    previewBox.BorderSizePixel = 0
    previewBox.Size = UDim2.new(0, 42, 0, 36)
    previewBox.Position = UDim2.new(0, 8, 0, 8)
    previewBox.ClipsDescendants = true
    previewBox.ZIndex = 603
    corner(previewBox, 4)
    stroke(previewBox, U.BORDER_HI, 1)

    local oldHalf = Instance.new("Frame", previewBox)
    oldHalf.BackgroundColor3 = initial
    oldHalf.BorderSizePixel = 0
    oldHalf.Size = UDim2.new(0.5, 0, 1, 0)
    oldHalf.Position = UDim2.new(0, 0, 0, 0)
    oldHalf.ZIndex = 604

    local newHalf = Instance.new("Frame", previewBox)
    newHalf.BackgroundColor3 = initial
    newHalf.BorderSizePixel = 0
    newHalf.Size = UDim2.new(0.5, 0, 1, 0)
    newHalf.Position = UDim2.new(0.5, 0, 0, 0)
    newHalf.ZIndex = 604

    -- HEX & RGB & HSV Readouts
    local hexLbl = Instance.new("TextLabel", infoCard)
    hexLbl.BackgroundColor3 = U.CARD
    hexLbl.BorderSizePixel = 0
    hexLbl.Size = UDim2.new(0, 72, 0, 18)
    hexLbl.Position = UDim2.new(0, 56, 0, 8)
    hexLbl.Font = Enum.Font.Code
    hexLbl.TextSize = 10
    hexLbl.TextColor3 = U.TEXT
    hexLbl.Text = "#" .. safeHex(initial)
    hexLbl.ZIndex = 603
    corner(hexLbl, 3)
    stroke(hexLbl, U.BORDER, 1)

    local copyBtn = Instance.new("TextButton", infoCard)
    copyBtn.BackgroundColor3 = U.CARD
    copyBtn.BorderSizePixel = 0
    copyBtn.Size = UDim2.new(0, 42, 0, 18)
    copyBtn.Position = UDim2.new(0, 133, 0, 8)
    copyBtn.Font = Enum.Font.GothamBold
    copyBtn.TextSize = 9
    copyBtn.TextColor3 = U.TEXT_DIM
    copyBtn.Text = "COPY"
    copyBtn.AutoButtonColor = false
    copyBtn.ZIndex = 603
    corner(copyBtn, 3)
    stroke(copyBtn, U.BORDER, 1)

    copyBtn.MouseEnter:Connect(function()
        TweenService:Create(copyBtn, TweenInfo.new(0.12), {BackgroundColor3 = U.CARD_HOV, TextColor3 = U.TEXT}):Play()
    end)
    copyBtn.MouseLeave:Connect(function()
        TweenService:Create(copyBtn, TweenInfo.new(0.12), {BackgroundColor3 = U.CARD, TextColor3 = U.TEXT_DIM}):Play()
    end)

    -- Full RGB Display
    local rgbLbl = Instance.new("TextLabel", infoCard)
    rgbLbl.BackgroundTransparency = 1
    rgbLbl.Size = UDim2.new(1, -60, 0, 11)
    rgbLbl.Position = UDim2.new(0, 56, 0, 28)
    rgbLbl.Font = Enum.Font.Code
    rgbLbl.TextSize = 9
    rgbLbl.TextColor3 = U.TEXT_MUTE
    rgbLbl.TextXAlignment = Enum.TextXAlignment.Left
    rgbLbl.Text = string.format("RGB: %d, %d, %d", math.floor(initial.R * 255 + 0.5), math.floor(initial.G * 255 + 0.5), math.floor(initial.B * 255 + 0.5))
    rgbLbl.ZIndex = 603

    -- Full HSV Display (Đặc trưng của Bàn di HSV)
    local hsvLbl = Instance.new("TextLabel", infoCard)
    hsvLbl.BackgroundTransparency = 1
    hsvLbl.Size = UDim2.new(1, -60, 0, 11)
    hsvLbl.Position = UDim2.new(0, 56, 0, 39)
    hsvLbl.Font = Enum.Font.Code
    hsvLbl.TextSize = 9
    hsvLbl.TextColor3 = U.ACCENT_H
    hsvLbl.TextXAlignment = Enum.TextXAlignment.Left
    hsvLbl.Text = string.format("HSV: %d°, %d%%, %d%%", math.floor(h0 * 360 + 0.5), math.floor(s0 * 100 + 0.5), math.floor(v0 * 100 + 0.5))
    hsvLbl.ZIndex = 603

    -- ═══════════════════════════════════════════════════════════
    -- 5. BOTTOM ACTIONS: RESET & DONE
    -- ═══════════════════════════════════════════════════════════
    local bottomRow = Instance.new("Frame", picker)
    bottomRow.BackgroundTransparency = 1
    bottomRow.Size = UDim2.new(1, -20, 0, 26)
    bottomRow.Position = UDim2.new(0, 10, 0, 271)
    bottomRow.ZIndex = 602

    local resetBtn = Instance.new("TextButton", bottomRow)
    resetBtn.BackgroundColor3 = U.CARD
    resetBtn.BorderSizePixel = 0
    resetBtn.Size = UDim2.new(0, 68, 1, 0)
    resetBtn.Font = Enum.Font.GothamBold
    resetBtn.TextSize = 10
    resetBtn.TextColor3 = U.TEXT_DIM
    resetBtn.Text = "LÀM LẠI"
    resetBtn.AutoButtonColor = false
    resetBtn.ZIndex = 603
    corner(resetBtn, 4)
    stroke(resetBtn, U.BORDER, 1)

    resetBtn.MouseEnter:Connect(function()
        TweenService:Create(resetBtn, TweenInfo.new(0.12), {BackgroundColor3 = U.CARD_HOV, TextColor3 = U.TEXT}):Play()
    end)
    resetBtn.MouseLeave:Connect(function()
        TweenService:Create(resetBtn, TweenInfo.new(0.12), {BackgroundColor3 = U.CARD, TextColor3 = U.TEXT_DIM}):Play()
    end)

    local doneBtn = Instance.new("TextButton", bottomRow)
    doneBtn.BackgroundColor3 = U.ACCENT
    doneBtn.BorderSizePixel = 0
    doneBtn.Size = UDim2.new(1, -76, 1, 0)
    doneBtn.Position = UDim2.new(0, 76, 0, 0)
    doneBtn.Font = Enum.Font.GothamBold
    doneBtn.TextSize = 11
    doneBtn.TextColor3 = Color3.new(1, 1, 1)
    doneBtn.Text = "ÁP DỤNG"
    doneBtn.AutoButtonColor = false
    doneBtn.ZIndex = 603
    corner(doneBtn, 4)

    doneBtn.MouseEnter:Connect(function()
        TweenService:Create(doneBtn, TweenInfo.new(0.12), {BackgroundColor3 = U.ACCENT_H}):Play()
    end)
    doneBtn.MouseLeave:Connect(function()
        TweenService:Create(doneBtn, TweenInfo.new(0.12), {BackgroundColor3 = U.ACCENT}):Play()
    end)
    doneBtn.MouseButton1Click:Connect(closeColorPicker)

    local function updateColor()
        local col = Color3.fromHSV(curH, curS, curV)
        svPad.BackgroundColor3 = Color3.fromHSV(curH, 1, 1)
        newHalf.BackgroundColor3 = col
        hexLbl.Text = "#" .. safeHex(col)
        rgbLbl.Text = string.format("RGB: %d, %d, %d", math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5))
        hsvLbl.Text = string.format("HSV: %d°, %d%%, %d%%", math.floor(curH * 360 + 0.5), math.floor(curS * 100 + 0.5), math.floor(curV * 100 + 0.5))
        if callback then callback(col) end
    end

    local function applyHSV(h, s, v)
        curH = math.clamp(h, 0, 1)
        curS = math.clamp(s, 0, 1)
        curV = math.clamp(v, 0, 1)
        svCursor.Position = UDim2.new(curS, -6, 1 - curV, -6)
        hueThumb.Position = UDim2.new(curH, -3, 0, -1)
        updateColor()
    end

    resetBtn.MouseButton1Click:Connect(function()
        applyHSV(h0, s0, v0)
    end)

    copyBtn.MouseButton1Click:Connect(function()
        local hexStr = "#" .. safeHex(Color3.fromHSV(curH, curS, curV))
        pcall(function()
            if setclipboard then setclipboard(hexStr) end
        end)
        Notify("Bàn di màu", "Đã copy " .. hexStr .. " vào clipboard!", "success", 2)
    end)

    for i, col in ipairs(presets) do
        local pbtn = Instance.new("TextButton", presetRow)
        pbtn.BackgroundColor3 = col
        pbtn.BorderSizePixel = 0
        pbtn.Size = UDim2.new(0, 20, 0, 16)
        pbtn.Position = UDim2.new(0, (i - 1) * 24.8, 0, 0)
        pbtn.Text = ""
        pbtn.AutoButtonColor = false
        pbtn.ZIndex = 603
        corner(pbtn, 3)
        stroke(pbtn, U.BORDER_HI, 1)
        pbtn.MouseButton1Click:Connect(function()
            local ph, ps, pv = col:ToHSV()
            applyHSV(ph, ps, pv)
        end)
    end

    -- ═══════════════════════════════════════════════════════════
    -- INTERACTIVE 2D PAD & SLIDER DRAGGING SYSTEM
    -- ═══════════════════════════════════════════════════════════
    local isDraggingPad = false
    local isDraggingHue = false

    local function updatePadPos(posX, posY)
        local padSizeX = math.max(svPad.AbsoluteSize.X, 1)
        local padSizeY = math.max(svPad.AbsoluteSize.Y, 1)
        local relX = math.clamp((posX - svPad.AbsolutePosition.X) / padSizeX, 0, 1)
        local relY = math.clamp((posY - svPad.AbsolutePosition.Y) / padSizeY, 0, 1)
        curS = relX
        curV = 1 - relY
        svCursor.Position = UDim2.new(relX, -6, relY, -6)
        updateColor()
    end

    local function updateHuePos(posX)
        local hueSizeX = math.max(hueBar.AbsoluteSize.X, 1)
        local relX = math.clamp((posX - hueBar.AbsolutePosition.X) / hueSizeX, 0, 1)
        curH = relX
        hueThumb.Position = UDim2.new(relX, -3, 0, -1)
        updateColor()
    end

    svPad.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDraggingPad = true
            TweenService:Create(svCursor, TweenInfo.new(0.12), {Size = UDim2.new(0, 16, 0, 16)}):Play()
            updatePadPos(input.Position.X, input.Position.Y)
        end
    end)

    hueBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDraggingHue = true
            TweenService:Create(hueThumb, TweenInfo.new(0.12), {Size = UDim2.new(0, 8, 1, 4), Position = UDim2.new(curH, -4, 0, -2)}):Play()
            updateHuePos(input.Position.X)
        end
    end)

    table.insert(PickerConnections, UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            if isDraggingPad then
                updatePadPos(input.Position.X, input.Position.Y)
            elseif isDraggingHue then
                updateHuePos(input.Position.X)
            end
        end
    end))

    table.insert(PickerConnections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if isDraggingPad then
                isDraggingPad = false
                TweenService:Create(svCursor, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Size = UDim2.new(0, 12, 0, 12)
                }):Play()
            end
            if isDraggingHue then
                isDraggingHue = false
                TweenService:Create(hueThumb, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Size = UDim2.new(0, 6, 1, 2),
                    Position = UDim2.new(curH, -3, 0, -1)
                }):Play()
            end
        end
    end))

    -- Clean Outside Click Detection
    table.insert(PickerConnections, UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            if OpenColorPicker and not isDraggingPad and not isDraggingHue then
                local px = picker.AbsolutePosition.X
                local py = picker.AbsolutePosition.Y
                local pw = picker.AbsoluteSize.X
                local ph = picker.AbsoluteSize.Y
                local mx = input.Position.X
                local my = input.Position.Y
                if mx < px or mx > px + pw or my < py or my > py + ph then
                    task.defer(function()
                        if OpenColorPicker == picker and not isDraggingPad and not isDraggingHue then
                            closeColorPicker()
                        end
                    end)
                end
            end
        end
    end))
end

-- COLOR ROW (Opens Full Modern HSV Trackpad Color Picker)
local function makeColorRow(parent, label, initial, callback)
    local row = Instance.new("Frame")
    row.BackgroundTransparency = 1
    row.Size = UDim2.new(1, 0, 0, 24)
    row.Parent = parent

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(0.65, 0, 1, 0)
    lbl.Position = UDim2.new(0, 0, 0, 0)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 11
    lbl.TextColor3 = U.TEXT_DIM
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = label
    lbl.Parent = row

    local swatch = Instance.new("TextButton")
    swatch.BackgroundColor3 = initial
    swatch.BorderSizePixel = 0
    swatch.Size = UDim2.new(0, 36, 0, 16)
    swatch.Position = UDim2.new(1, -36, 0.5, -8)
    swatch.Text = ""
    swatch.AutoButtonColor = false
    swatch.Parent = row
    corner(swatch, 4)
    local swatchStroke = stroke(swatch, U.BORDER_HI, 1)

    -- Inner gloss highlight on swatch
    local swatchGlow = Instance.new("Frame", swatch)
    swatchGlow.Active = false
    swatchGlow.BackgroundColor3 = Color3.new(1, 1, 1)
    swatchGlow.BackgroundTransparency = 0.85
    swatchGlow.BorderSizePixel = 0
    swatchGlow.Size = UDim2.new(1, 0, 0.45, 0)
    corner(swatchGlow, 3)

    swatch.MouseEnter:Connect(function()
        TweenService:Create(swatch, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 40, 0, 18),
            Position = UDim2.new(1, -38, 0.5, -9),
        }):Play()
        TweenService:Create(swatchStroke, TweenInfo.new(0.15), {Color = U.ACCENT_H}):Play()
    end)
    swatch.MouseLeave:Connect(function()
        TweenService:Create(swatch, TweenInfo.new(0.15), {
            Size = UDim2.new(0, 36, 0, 16),
            Position = UDim2.new(1, -36, 0.5, -8),
        }):Play()
        TweenService:Create(swatchStroke, TweenInfo.new(0.15), {Color = U.BORDER_HI}):Play()
    end)

    swatch.MouseButton1Click:Connect(function()
        local winPos = Window.AbsolutePosition
        local swPos = swatch.AbsolutePosition
        local ax = swPos.X - winPos.X - 140
        local ay = swPos.Y - winPos.Y + 24
        openColorPicker(ax, ay, swatch.BackgroundColor3, function(c)
            swatch.BackgroundColor3 = c
            if callback then callback(c) end
        end)
    end)

    row.MouseEnter:Connect(function()
        TweenService:Create(lbl, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            TextColor3 = U.TEXT,
            Position = UDim2.new(0, 3, 0, 0),
        }):Play()
    end)
    row.MouseLeave:Connect(function()
        TweenService:Create(lbl, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            TextColor3 = U.TEXT_DIM,
            Position = UDim2.new(0, 0, 0, 0),
        }):Play()
    end)
    return row
end

-- ANIMATED ACTION BUTTON ROW
local function makeButtonRow(parent, label, btnText, callback)
    local row = Instance.new("Frame")
    row.BackgroundTransparency = 1
    row.Size = UDim2.new(1, 0, 0, 26); row.Parent = parent

    local lbl = Instance.new("TextLabel"); lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(0.55, 0, 1, 0); lbl.Position = UDim2.new(0, 0, 0, 0)
    lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11
    lbl.TextColor3 = U.TEXT_DIM; lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = label; lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.BackgroundColor3 = U.ACCENT; btn.BorderSizePixel = 0
    btn.Size = UDim2.new(0, 140, 0, 22); btn.Position = UDim2.new(1, -140, 0.5, -11)
    btn.Font = Enum.Font.GothamBold; btn.TextSize = 10
    btn.TextColor3 = Color3.new(1, 1, 1); btn.Text = btnText
    btn.AutoButtonColor = false; btn.Parent = row
    corner(btn, 4)

    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            BackgroundColor3 = U.ACCENT_H,
            Size = UDim2.new(0, 142, 0, 24),
            Position = UDim2.new(1, -141, 0.5, -12),
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = U.ACCENT,
            Size = UDim2.new(0, 140, 0, 22),
            Position = UDim2.new(1, -140, 0.5, -11),
        }):Play()
    end)
    btn.MouseButton1Click:Connect(function()
        U.spawnRipple(btn)
        if callback then callback() end
    end)
    return row
end

-- ANIMATED KEYBIND ROW (Press Escape or Backspace to Clear to None)
local function makeKeybindRow(parent, label, initialKey, callback)
    local row = Instance.new("Frame")
    row.BackgroundTransparency = 1
    row.Size = UDim2.new(1, 0, 0, 24); row.Parent = parent

    local lbl = Instance.new("TextLabel"); lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(0.55, 0, 1, 0); lbl.Position = UDim2.new(0, 0, 0, 0)
    lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11
    lbl.TextColor3 = U.TEXT_DIM; lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = label; lbl.Parent = row

    local keyBtn = Instance.new("TextButton")
    keyBtn.BackgroundColor3 = U.CARD2; keyBtn.BorderSizePixel = 0
    keyBtn.Size = UDim2.new(0, 110, 0, 20); keyBtn.Position = UDim2.new(1, -110, 0.5, -10)
    keyBtn.Font = Enum.Font.Code; keyBtn.TextSize = 10; keyBtn.TextColor3 = U.ACCENT_H
    keyBtn.Text = "[" .. (initialKey and initialKey.Name or "None") .. "]"
    keyBtn.AutoButtonColor = false; keyBtn.Parent = row
    corner(keyBtn, 4); local kStroke = stroke(keyBtn, U.BORDER, 1)

    local listening = false
    keyBtn.MouseButton1Click:Connect(function()
        if listening then return end
        listening = true
        keyBtn.Text = "[...]"
        TweenService:Create(kStroke, TweenInfo.new(0.15), {Color = U.ACCENT}):Play()
        local conn
        conn = UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Keyboard then
                conn:Disconnect()
                listening = false
                TweenService:Create(kStroke, TweenInfo.new(0.15), {Color = U.BORDER}):Play()
                if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
                    keyBtn.Text = "[None]"
                    if callback then callback(nil) end
                else
                    keyBtn.Text = "[" .. input.KeyCode.Name .. "]"
                    if callback then callback(input.KeyCode) end
                end
            end
        end)
    end)
    return row
end

-- TEXTBOX INPUT ROW
local function makeTextBoxRow(parent, label, initial, placeholder, callback)
    local row = Instance.new("Frame")
    row.BackgroundTransparency = 1
    row.Size = UDim2.new(1, 0, 0, 24); row.Parent = parent

    local lbl = Instance.new("TextLabel"); lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(0.45, 0, 1, 0); lbl.Position = UDim2.new(0, 0, 0, 0)
    lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11
    lbl.TextColor3 = U.TEXT_DIM; lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = label; lbl.Parent = row

    local box = Instance.new("TextBox")
    box.BackgroundColor3 = U.CARD2; box.BorderSizePixel = 0
    box.Size = UDim2.new(0, 160, 0, 20); box.Position = UDim2.new(1, -160, 0.5, -10)
    box.Font = Enum.Font.Code; box.TextSize = 10
    box.TextColor3 = U.TEXT; box.PlaceholderColor3 = U.TEXT_MUTE
    box.PlaceholderText = placeholder or ""
    box.Text = tostring(initial or "")
    box.ClearTextOnFocus = false
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.Parent = row
    corner(box, 4)
    local bStroke = stroke(box, U.BORDER, 1)
    local pad = Instance.new("UIPadding", box); pad.PaddingLeft = UDim.new(0, 8); pad.PaddingRight = UDim.new(0, 6)

    box.Focused:Connect(function()
        TweenService:Create(bStroke, TweenInfo.new(0.15), {Color = U.ACCENT}):Play()
    end)
    box.FocusLost:Connect(function()
        TweenService:Create(bStroke, TweenInfo.new(0.15), {Color = U.BORDER}):Play()
        if callback then callback(box.Text) end
    end)
    row.MouseEnter:Connect(function()
        TweenService:Create(lbl, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            TextColor3 = U.TEXT, Position = UDim2.new(0, 3, 0, 0),
        }):Play()
    end)
    row.MouseLeave:Connect(function()
        TweenService:Create(lbl, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            TextColor3 = U.TEXT_DIM, Position = UDim2.new(0, 0, 0, 0),
        }):Play()
    end)
    return row
end

-- ═══════════════════════════════════════════════════════════
-- BUILD PAGES
-- ═══════════════════════════════════════════════════════════

-- 1. COMBAT PAGE
local function buildCombatPage(sf)
    -- Silent Aim
    local b_silent = makeSection(sf, "Silent Aim")
    makeToggleRow(b_silent, "Enable Silent Aim", Config.SilentAim.Enabled, function(v)
        Config.SilentAim.Enabled = v
        Notify("Silent Aim", v and "Silent Aim Enabled" or "Silent Aim Disabled", v and "success" or "warning", 2)
    end)
    makeDropdownRow(b_silent, "Target Part", {"Head", "UpperTorso", "HumanoidRootPart", "Torso", "Random"}, Config.SilentAim.TargetPart, function(v)
        Config.SilentAim.TargetPart = v
    end)
    makeSliderRow(b_silent, "FOV Radius", 10, 600, Config.SilentAim.FOV, function(v) Config.SilentAim.FOV = v end)
    makeSliderRow(b_silent, "Hit Chance", 1, 100, Config.SilentAim.HitChance, function(v) Config.SilentAim.HitChance = v end, function(v) return v .. "%" end)
    makeToggleRow(b_silent, "Wall Check", Config.SilentAim.WallCheck, function(v) Config.SilentAim.WallCheck = v end)
    makeToggleRow(b_silent, "Team Check", Config.SilentAim.TeamCheck, function(v) Config.SilentAim.TeamCheck = v end)
    makeToggleRow(b_silent, "Show FOV Circle", Config.SilentAim.ShowFOV, function(v) Config.SilentAim.ShowFOV = v end)
    makeColorRow(b_silent, "FOV Color", Config.SilentAim.FOVColor, function(v) Config.SilentAim.FOVColor = v end)

    -- Aim Magnet (Purged: only distance, max range, team check, ignore wall)
    local b_mag = makeSection(sf, "Aim Magnet")
    makeToggleRow(b_mag, "Enable Magnet", Config.AimMagnet.Enabled, function(v)
        Config.AimMagnet.Enabled = v
        if not v then cleanupPullState() end
        Notify("Aim Magnet", v and "Magnet Enabled" or "Magnet Disabled", v and "success" or "warning", 2)
    end)
    makeSliderRow(b_mag, "Hold Distance", 2, 40, Config.AimMagnet.Distance, function(v) Config.AimMagnet.Distance = v end, function(v) return v .. " studs" end)
    makeSliderRow(b_mag, "Max Range", 50, 2000, Config.AimMagnet.MaxRange, function(v) Config.AimMagnet.MaxRange = v end, function(v) return v .. " studs" end)
    makeToggleRow(b_mag, "Team Check", Config.AimMagnet.TeamCheck, function(v) Config.AimMagnet.TeamCheck = v end)
    makeToggleRow(b_mag, "Ignore Walls", Config.AimMagnet.NoWallCheck, function(v) Config.AimMagnet.NoWallCheck = v end)

    -- Weapon Modifications (Moved to Combat)
    local b_weap = makeSection(sf, "Weapon Modifications")
    makeToggleRow(b_weap, "No Recoil", Config.WeaponMods.NoRecoil, function(v)
        Config.WeaponMods.NoRecoil = v
        CombatMods.NoRecoil = v
        Notify("No Recoil", v and "No Recoil ON" or "No Recoil OFF", v and "success" or "warning", 2)
    end)
    makeToggleRow(b_weap, "No Spread", Config.WeaponMods.NoSpread, function(v)
        Config.WeaponMods.NoSpread = v
        CombatMods.NoSpread = v
        Notify("No Spread", v and "No Spread ON" or "No Spread OFF", v and "success" or "warning", 2)
    end)
    makeToggleRow(b_weap, "Multishot", Config.WeaponMods.RapidFire, function(v)
        Config.WeaponMods.RapidFire = v
        CombatMods.RapidFire = v
        Notify("Multishot", v and "Multishot ON" or "Multishot OFF", v and "success" or "warning", 2)
    end)
    makeToggleRow(b_weap, "Fast Attack", Config.WeaponMods.RapidAttack, function(v)
        Config.WeaponMods.RapidAttack = v
        CombatMods.RapidAttack = v
        Notify("Fast Attack", v and "Fast Attack ON" or "Fast Attack OFF", v and "success" or "warning", 2)
    end)
    makeToggleRow(b_weap, "No Muzzle Flash", Config.WeaponMods.NoMuzzleFlash, function(v)
        Config.WeaponMods.NoMuzzleFlash = v
        if v then
            cleanMuzzleFlash()
            if muzzleFlashConn then muzzleFlashConn:Disconnect() end
            muzzleFlashConn = RunService.RenderStepped:Connect(cleanMuzzleFlash)
            if muzzleFlashConn then trackConn(muzzleFlashConn) end
        else
            if muzzleFlashConn then muzzleFlashConn:Disconnect(); muzzleFlashConn = nil end
        end
        Notify("Muzzle Flash", v and "No Muzzle Flash ON" or "Muzzle Flash Restored", v and "success" or "warning", 2)
    end)
    makeToggleRow(b_weap, "No Scope", Config.WeaponMods.NoScope, function(v)
        Config.WeaponMods.NoScope = v
        CombatMods.NoScope = v
        pcall(RivalsCore.NoScope.Refresh)
        Notify("No Scope", v and "No Scope ON" or "No Scope OFF", v and "success" or "warning", 2)
    end)
    makeToggleRow(b_weap, "Anti Katana", Config.WeaponMods.AntiKatana, function(v)
        Config.WeaponMods.AntiKatana = v
        CombatMods.AntiKatana = v
        pcall(RivalsCore.AntiKatana.Refresh)
        Notify("Anti Katana", v and "Anti Katana ON" or "Anti Katana OFF", v and "success" or "warning", 2)
    end)
    makeToggleRow(b_weap, "Fast Aim (Scope Speed)", Config.WeaponMods.FastAim, function(v)
        Config.WeaponMods.FastAim = v
        CombatMods.FastAim = v
        pcall(RivalsCore.FastAim.Refresh)
        Notify("Fast Aim", v and "Fast Aim ON" or "Fast Aim OFF", v and "success" or "warning", 2)
    end)
    makeSliderRow(b_weap, "Aim Speed", 50, 500, Config.WeaponMods.AimSpeed or 300, function(v)
        Config.WeaponMods.AimSpeed = v
        pcall(RivalsCore.FastAim.Refresh)
    end, function(v) return v .. "%" end)

    -- Teleport (Behind / Head Latch)
    local b_tele = makeSection(sf, "Backfire")
    makeDropdownRow(b_tele, "Teleport Position", {"Behind", "Head"}, Config.Teleport.Mode, function(v)
        Config.Teleport.Mode = v
        Notify("Teleport Position", "Set to " .. v, "info", 2)
    end)
    makeButtonRow(b_tele, "Latch / Disengage Target", "Toggle Teleport", function()
        toggleTeleport()
    end)
    makeKeybindRow(b_tele, "Teleport Keybind", Config.Teleport.Key, function(k)
        Config.Teleport.Key = k
        Notify("Keybind", "Teleport key set to " .. k.Name, "info", 2)
    end)

    -- Ragebot (Ported from Kicia Rebuild)
    local b_rage = makeSection(sf, "Ragebot")
    makeToggleRow(b_rage, "Enable Ragebot", Config.Ragebot.Enabled, function(v)
        Config.Ragebot.Enabled = v
        pcall(RagebotSystem.SetEnabled, v)
        Notify("Ragebot", v and "Ragebot Enabled" or "Ragebot Disabled", v and "success" or "warning", 2)
    end)
    makeKeybindRow(b_rage, "Ragebot Keybind", Config.Ragebot.Keybind, function(k)
        Config.Ragebot.Keybind = k
        Notify("Keybind", "Ragebot key set to " .. k.Name, "info", 2)
    end)
    makeDropdownRow(b_rage, "Evasion Mode", {"Random", "ProjectileBreaker", "Translocate", "Off"}, Config.Ragebot.EvasionMode, function(v)
        Config.Ragebot.EvasionMode = v
    end)
    makeSliderRow(b_rage, "Stability", 5, 100, math.floor(Config.Ragebot.Stability * 100 + 0.5), function(v)
        Config.Ragebot.Stability = v / 100
    end, function(v) return string.format("%.2fs", v / 100) end)
    makeSliderRow(b_rage, "Shoot Frames", 1, 10, Config.Ragebot.ShootFrames, function(v)
        Config.Ragebot.ShootFrames = v
    end)
    makeToggleRow(b_rage, "Prioritize Hackers", Config.Ragebot.PrioritizeHackers, function(v)
        Config.Ragebot.PrioritizeHackers = v
    end)
    makeToggleRow(b_rage, "Use Primary", Config.Ragebot.UsePrimary, function(v) Config.Ragebot.UsePrimary = v end)
    makeToggleRow(b_rage, "Use Secondary", Config.Ragebot.UseSecondary, function(v) Config.Ragebot.UseSecondary = v end)
    makeToggleRow(b_rage, "Use Melee", Config.Ragebot.UseMelee, function(v) Config.Ragebot.UseMelee = v end)
    makeDropdownRow(b_rage, "On Empty", {"SwapOrReload", "Reload", "Swap"}, Config.Ragebot.OnEmpty, function(v)
        Config.Ragebot.OnEmpty = v
    end)
    makeToggleRow(b_rage, "Anchor From Character", Config.Ragebot.AnchorFromCharacter, function(v)
        Config.Ragebot.AnchorFromCharacter = v
    end)
    makeSliderRow(b_rage, "Evasion Base Radius", 20, 500, Config.Ragebot.BaseRadius, function(v)
        Config.Ragebot.BaseRadius = v
    end, function(v) return v .. " studs" end)
    makeSliderRow(b_rage, "Translocate Offset", -20, 20, Config.Ragebot.TranslocateOffset, function(v)
        Config.Ragebot.TranslocateOffset = v
    end)
    makeSliderRow(b_rage, "PB Reposition Interval", 5, 200, math.floor(Config.Ragebot.PBRepositionInterval * 100 + 0.5), function(v)
        Config.Ragebot.PBRepositionInterval = v / 100
    end, function(v) return string.format("%.2fs", v / 100) end)
end

-- 2. VISUAL PAGE
local function buildVisualPage(sf)
    local b_esp = makeSection(sf, "ESP Settings")
    makeToggleRow(b_esp, "Enable ESP", Config.ESP.Enabled, function(v)
        Config.ESP.Enabled = v
        Notify("ESP", v and "ESP Enabled" or "ESP Disabled", v and "success" or "warning", 2)
    end)
    makeToggleRow(b_esp, "Show Watermark", Config.ESP.ShowWatermark, function(v)
        Config.ESP.ShowWatermark = v
        Config.Watermark.Enabled = v
        Notify("Watermark", v and "Watermark ON" or "Watermark OFF", v and "success" or "warning", 1.5)
    end)
    makeToggleRow(b_esp, "Enemy Counter Box", Config.ESP.ShowEspCount, function(v)
        Config.ESP.ShowEspCount = v
        if EspCountGui then EspCountGui.Visible = v end
    end)
    makeToggleRow(b_esp, "Aim Warning", Config.ESP.ShowAimWarning, function(v)
        Config.ESP.ShowAimWarning = v
    end)
    makeSliderRow(b_esp, "Max Render Distance", 100, 5000, Config.ESP.Range, function(v) Config.ESP.Range = v end, function(v) return v .. "m" end)
    makeToggleRow(b_esp, "Boxes", Config.ESP.Boxes, function(v) Config.ESP.Boxes = v end)
    makeDropdownRow(b_esp, "Box Style", {"Full Box", "Corner Box"}, Config.ESP.BoxType, function(v) Config.ESP.BoxType = v end)
    makeSliderRow(b_esp, "Box Width Scale", 50, 200, math.floor(((Config.ESP.BoxWidthScale or 1.0) * 100) + 0.5), function(v)
        Config.ESP.BoxWidthScale = v / 100
    end, function(v) return v .. "%" end)
    makeSliderRow(b_esp, "Box Height Scale", 50, 200, math.floor(((Config.ESP.BoxHeightScale or 1.0) * 100) + 0.5), function(v)
        Config.ESP.BoxHeightScale = v / 100
    end, function(v) return v .. "%" end)
    makeToggleRow(b_esp, "Box Fill", Config.ESP.BoxFill, function(v) Config.ESP.BoxFill = v end)
    makeColorRow(b_esp, "Box Fill Color", Config.ESP.BoxFillColor, function(v) Config.ESP.BoxFillColor = v end)
    makeToggleRow(b_esp, "Names", Config.ESP.Names, function(v) Config.ESP.Names = v end)
    makeColorRow(b_esp, "Name Color", Config.ESP.NameColor, function(v) Config.ESP.NameColor = v end)
    makeToggleRow(b_esp, "Distance", Config.ESP.Distance, function(v) Config.ESP.Distance = v end)
    makeColorRow(b_esp, "Distance Color", Config.ESP.DistanceColor, function(v) Config.ESP.DistanceColor = v end)
    makeToggleRow(b_esp, "Health Bar", Config.ESP.HealthBar, function(v) Config.ESP.HealthBar = v end)
    makeToggleRow(b_esp, "Skeleton", Config.ESP.Skeleton, function(v) Config.ESP.Skeleton = v end)
    makeColorRow(b_esp, "Skeleton Color", Config.ESP.SkeletonColor, function(v) Config.ESP.SkeletonColor = v end)
    makeToggleRow(b_esp, "Tracers", Config.ESP.Tracers, function(v) Config.ESP.Tracers = v end)
    makeDropdownRow(b_esp, "Tracer Origin", {"Bottom", "Middle", "Top"}, Config.ESP.TracerOrigin, function(v) Config.ESP.TracerOrigin = v end)
    makeToggleRow(b_esp, "Team Check", Config.ESP.TeamCheck, function(v) Config.ESP.TeamCheck = v end)
    makeToggleRow(b_esp, "Wall Check", Config.ESP.WallCheck, function(v) Config.ESP.WallCheck = v end)

    local b_chams = makeSection(sf, "Chams")
    makeToggleRow(b_chams, "Enable Chams", Config.Chams.Enabled, function(v)
        Config.Chams.Enabled = v
        Notify("Chams", v and "Chams Enabled" or "Chams Disabled", v and "success" or "warning", 2)
    end)
    makeToggleRow(b_chams, "Team Check", Config.Chams.TeamCheck, function(v) Config.Chams.TeamCheck = v end)
    makeToggleRow(b_chams, "Wall Check", Config.Chams.WallCheck, function(v) Config.Chams.WallCheck = v end)
    makeColorRow(b_chams, "Visible Color", Config.Chams.VisibleFill, function(v) Config.Chams.VisibleFill = v end)
    makeColorRow(b_chams, "Invisible Color", Config.Chams.InvisibleFill, function(v) Config.Chams.InvisibleFill = v end)
    makeSliderRow(b_chams, "Fill Transparency", 0, 100, math.floor(Config.Chams.FillTransparency * 100), function(v) Config.Chams.FillTransparency = v / 100 end, function(v) return v .. "%" end)

    -- Third Person (Ported from Kicia Rebuild gI/gJ/dD/dH/dJ/dK)
    local b_tp = makeSection(sf, "Third Person")
    makeToggleRow(b_tp, "Enable Third Person", Config.ThirdPerson.Enabled, function(v)
        Config.ThirdPerson.Enabled = v
        pcall(RivalsCore.ThirdPerson.Refresh)
        Notify("Third Person", v and "Third Person Enabled" or "Third Person Disabled", v and "success" or "warning", 2)
    end)
    makeKeybindRow(b_tp, "Third Person Keybind", Config.ThirdPerson.Keybind, function(k)
        Config.ThirdPerson.Keybind = k
        Notify("Keybind", "Third Person key set to " .. (k and k.Name or "None"), "info", 2)
    end)
    makeToggleRow(b_tp, "Show Server Replica", Config.ThirdPerson.ShowReplica, function(v)
        Config.ThirdPerson.ShowReplica = v
        pcall(RivalsCore.ThirdPerson.Refresh)
    end)
    makeToggleRow(b_tp, "Camera Wall RayCheck", Config.ThirdPerson.RayCheck, function(v)
        Config.ThirdPerson.RayCheck = v
    end)
    makeSliderRow(b_tp, "Camera Offset X", -15, 15, Config.ThirdPerson.X, function(v)
        Config.ThirdPerson.X = v
    end, function(v) return v .. " studs" end)
    makeSliderRow(b_tp, "Camera Offset Y", -10, 10, Config.ThirdPerson.Y, function(v)
        Config.ThirdPerson.Y = v
    end, function(v) return v .. " studs" end)
    makeSliderRow(b_tp, "Camera Offset Z", -5, 25, Config.ThirdPerson.Z, function(v)
        Config.ThirdPerson.Z = v
    end, function(v) return v .. " studs" end)

    -- Game Tweaks
    local b_tweak = makeSection(sf, "Game Tweaks")
    makeToggleRow(b_tweak, "Anti Flashbang", Config.Tweaks.AntiFlashbang, function(v)
        Config.Tweaks.AntiFlashbang = v
        if v then
            task.spawn(function()
                local RS3 = game:GetService("ReplicatedStorage")
                local ok, itemLib = pcall(function()
                    return require(RS3:WaitForChild("Modules"):WaitForChild("ItemLibrary"))
                end)
                if ok and itemLib and itemLib.Items and itemLib.Items.Flashbang then
                    local fb = itemLib.Items.Flashbang
                    fb.BlindDuration = 0
                    if fb.Info then fb.Info.BlindDuration = 0 end
                end
            end)
        end
        Notify("Anti Flashbang", v and "Anti Flashbang ON" or "Anti Flashbang OFF", v and "success" or "warning", 2)
    end)
    makeToggleRow(b_tweak, "Fullbright", Config.Tweaks.Fullbright, function(v)
        Config.Tweaks.Fullbright = v
        applyFullbright(v)
        Notify("Fullbright", v and "Fullbright ON" or "Fullbright OFF", v and "success" or "warning", 2)
    end)
    makeToggleRow(b_tweak, "FPS Boost", Config.Tweaks.SmoothTextures, function(v)
        Config.Tweaks.SmoothTextures = v
        applySmoothTextures(v)
        Notify("Smooth Textures", v and "Textures hidden — better FPS" or "Smooth Textures OFF", v and "success" or "warning", 2)
    end)

    -- Hitsound & Hit Feedback (Ported from Kicia PlayerHit)
    local b_hit = makeSection(sf, "Hitsound & Hit Feedback")
    makeToggleRow(b_hit, "Enable Hit Feedback", Config.Hitsound.Enabled, function(v)
        Config.Hitsound.Enabled = v
        pcall(HitsoundSystem.Refresh)
        Notify("Hitsound", v and "Hit Feedback Enabled" or "Hit Feedback Disabled", v and "success" or "warning", 2)
    end)
    makeToggleRow(b_hit, "Play Custom Hitsound", Config.Hitsound.SoundEnabled, function(v)
        Config.Hitsound.SoundEnabled = v
    end)
    makeToggleRow(b_hit, "Disable Game Hitsound", Config.Hitsound.DisableGameSound, function(v)
        Config.Hitsound.DisableGameSound = v
        pcall(HitsoundSystem.Refresh)
    end)
    makeDropdownRow(b_hit, "Head Sound", HitsoundSystem.PresetNames, Config.Hitsound.HeadSound, function(v)
        Config.Hitsound.HeadSound = v
        pcall(HitsoundSystem.Refresh)
    end)
    makeTextBoxRow(b_hit, "Custom Head Sound ID", Config.Hitsound.CustomHeadSound, "rbxassetid://...", function(v)
        Config.Hitsound.CustomHeadSound = v
        pcall(HitsoundSystem.Refresh)
    end)
    makeSliderRow(b_hit, "Head Volume", 0, 500, math.floor(Config.Hitsound.HeadVolume * 100 + 0.5), function(v)
        Config.Hitsound.HeadVolume = v / 100
    end, function(v) return string.format("%.2fx", v / 100) end)
    makeSliderRow(b_hit, "Head Pitch", 25, 300, math.floor(Config.Hitsound.HeadPitch * 100 + 0.5), function(v)
        Config.Hitsound.HeadPitch = v / 100
    end, function(v) return string.format("%.2fx", v / 100) end)
    makeDropdownRow(b_hit, "Body Sound", HitsoundSystem.PresetNames, Config.Hitsound.BodySound, function(v)
        Config.Hitsound.BodySound = v
        pcall(HitsoundSystem.Refresh)
    end)
    makeTextBoxRow(b_hit, "Custom Body Sound ID", Config.Hitsound.CustomBodySound, "rbxassetid://...", function(v)
        Config.Hitsound.CustomBodySound = v
        pcall(HitsoundSystem.Refresh)
    end)
    makeSliderRow(b_hit, "Body Volume", 0, 500, math.floor(Config.Hitsound.BodyVolume * 100 + 0.5), function(v)
        Config.Hitsound.BodyVolume = v / 100
    end, function(v) return string.format("%.2fx", v / 100) end)
    makeSliderRow(b_hit, "Body Pitch", 25, 300, math.floor(Config.Hitsound.BodyPitch * 100 + 0.5), function(v)
        Config.Hitsound.BodyPitch = v / 100
    end, function(v) return string.format("%.2fx", v / 100) end)
    makeButtonRow(b_hit, "Preview Head Hitsound", "Play Head", function()
        HitsoundSystem.PlaySound(HitsoundSystem.ResolveSoundId(true), Config.Hitsound.HeadVolume, Config.Hitsound.HeadPitch)
    end)
    makeButtonRow(b_hit, "Preview Body Hitsound", "Play Body", function()
        HitsoundSystem.PlaySound(HitsoundSystem.ResolveSoundId(false), Config.Hitsound.BodyVolume, Config.Hitsound.BodyPitch)
    end)
    makeToggleRow(b_hit, "Hit Notification", Config.Hitsound.NotifyEnabled, function(v)
        Config.Hitsound.NotifyEnabled = v
    end)
    makeTextBoxRow(b_hit, "Notify Template", Config.Hitsound.NotifyText, "Hit %DNAME% (%NAME%) for %DMG% in %PART%", function(v)
        Config.Hitsound.NotifyText = v
    end)
    makeToggleRow(b_hit, "Hit Chams", Config.Hitsound.ChamsEnabled, function(v)
        Config.Hitsound.ChamsEnabled = v
    end)
    makeDropdownRow(b_hit, "Hit Chams Material", {"Ghost", "ForceField", "Neon", "SmoothPlastic", "Glass"}, Config.Hitsound.ChamsMaterial, function(v)
        Config.Hitsound.ChamsMaterial = v
    end)
    makeColorRow(b_hit, "Hit Chams Color", Config.Hitsound.ChamsColor, function(v)
        Config.Hitsound.ChamsColor = v
    end)
    makeSliderRow(b_hit, "Hit Chams Duration", 10, 300, math.floor(Config.Hitsound.ChamsDuration * 100 + 0.5), function(v)
        Config.Hitsound.ChamsDuration = v / 100
    end, function(v) return string.format("%.2fs", v / 100) end)
    makeToggleRow(b_hit, "Hit Screen Flash", Config.Hitsound.HitFlashEnabled, function(v)
        Config.Hitsound.HitFlashEnabled = v
    end)
    makeColorRow(b_hit, "Hit Flash Color", Config.Hitsound.HitFlashColor, function(v)
        Config.Hitsound.HitFlashColor = v
    end)
    makeSliderRow(b_hit, "Hit Flash Duration", 10, 300, math.floor(Config.Hitsound.HitFlashDuration * 100 + 0.5), function(v)
        Config.Hitsound.HitFlashDuration = v / 100
    end, function(v) return string.format("%.2fs", v / 100) end)
end

-- 3. MISC PAGE
local function buildMiscPage(sf)
    local b_move = makeSection(sf, "Movement & Speed")
    makeToggleRow(b_move, "Bunny Hop (Auto Jump + Speed)", Config.Misc.Bhop, function(v)
        Config.Misc.Bhop = v
        if not v and LocalPlayer.Character then
            local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = 16 end
        end
        Notify("Bunny Hop", v and "Bhop Active (Auto Jump + Speed)" or "Bhop Disabled", v and "success" or "warning", 2)
    end)
    makeSliderRow(b_move, "Bhop Speed", 16, 75, Config.Misc.BhopSpeed, function(v)
        Config.Misc.BhopSpeed = v
    end, function(v) return v .. " spd" end)
    makeToggleRow(b_move, "No Clip", Config.Misc.Noclip, function(v)
        Config.Misc.Noclip = v
        Notify("No Clip", v and "Noclip Enabled" or "Noclip Disabled", v and "success" or "warning", 2)
    end)

    local b_combat_cam = makeSection(sf, "Combat & Anti-Aim")
    makeToggleRow(b_combat_cam, "Spin Bot", Config.Misc.Spinbot, function(v)
        Config.Misc.Spinbot = v
        Notify("Spin Bot", v and "Spinbot Enabled" or "Spinbot Disabled", v and "success" or "warning", 2)
    end)
    makeDropdownRow(b_combat_cam, "Spin Mode", {"Yaw Spin", "Fast 360", "Jitter / AA", "Pitch Down", "Hyperspin", "Roll Chaos"}, Config.Misc.SpinMode, function(v)
        Config.Misc.SpinMode = v
        Notify("Spin Mode", "Set to " .. v, "info", 1.5)
    end)
    makeSliderRow(b_combat_cam, "Spin Speed", 60, 14400, Config.Misc.SpinSpeed, function(v)
        Config.Misc.SpinSpeed = v
    end, function(v) return v .. "°/s" end)

    -- Server Utilities (Moved to Misc)
    local b_srv = makeSection(sf, "Server Utilities")
    makeButtonRow(b_srv, "Rejoin Current Server", "Rejoin", function()
        Notify("Rejoin", "Rejoining server…", "info", 2)
        task.delay(0.5, doRejoin)
    end)
    makeButtonRow(b_srv, "Hop to a Random Server", "Server Hop", function()
        Notify("Server Hop", "Fetching servers…", "info", 2)
        doServerHop()
    end)

    -- Identity Spoofer: LocalPlayer (Ported from Kicia PlayerSpoofer)
    local b_spl = makeSection(sf, "Identity Spoofer (LocalPlayer)")
    makeToggleRow(b_spl, "Spoof Username", Config.IdentitySpoofer.NameEnabled, function(v)
        Config.IdentitySpoofer.NameEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spl, "Username", Config.IdentitySpoofer.Name, "Nosniy", function(v)
        Config.IdentitySpoofer.Name = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spl, "Spoof Display Name", Config.IdentitySpoofer.DisplayNameEnabled, function(v)
        Config.IdentitySpoofer.DisplayNameEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spl, "Display Name", Config.IdentitySpoofer.DisplayName, "Nosniy", function(v)
        Config.IdentitySpoofer.DisplayName = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spl, "Spoof Avatar", Config.IdentitySpoofer.AvatarEnabled, function(v)
        Config.IdentitySpoofer.AvatarEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spl, "Avatar UserId", Config.IdentitySpoofer.AvatarUserId, "20349956", function(v)
        Config.IdentitySpoofer.AvatarUserId = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spl, "Spoof Ping", Config.IdentitySpoofer.PingEnabled, function(v)
        Config.IdentitySpoofer.PingEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeDropdownRow(b_spl, "Ping Spoof Mode", {"Low", "Medium", "High"}, Config.IdentitySpoofer.PingMode, function(v)
        Config.IdentitySpoofer.PingMode = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spl, "Spoof Keys", Config.IdentitySpoofer.KeysEnabled, function(v)
        Config.IdentitySpoofer.KeysEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spl, "Keys Amount", tostring(Config.IdentitySpoofer.Keys), "999", function(v)
        Config.IdentitySpoofer.Keys = tonumber(v) or Config.IdentitySpoofer.Keys; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spl, "Spoof Event Currency", Config.IdentitySpoofer.EventCurrencyEnabled, function(v)
        Config.IdentitySpoofer.EventCurrencyEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spl, "Event Currency", tostring(Config.IdentitySpoofer.EventCurrency), "9999", function(v)
        Config.IdentitySpoofer.EventCurrency = tonumber(v) or Config.IdentitySpoofer.EventCurrency; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spl, "Spoof Winstreak", Config.IdentitySpoofer.WinstreakEnabled, function(v)
        Config.IdentitySpoofer.WinstreakEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spl, "Winstreak Value", tostring(Config.IdentitySpoofer.Winstreak), "999", function(v)
        Config.IdentitySpoofer.Winstreak = tonumber(v) or Config.IdentitySpoofer.Winstreak; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spl, "Spoof Level", Config.IdentitySpoofer.LevelEnabled, function(v)
        Config.IdentitySpoofer.LevelEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spl, "Level Value", tostring(Config.IdentitySpoofer.Level), "999", function(v)
        Config.IdentitySpoofer.Level = tonumber(v) or Config.IdentitySpoofer.Level; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spl, "Spoof Ranked ELO", Config.IdentitySpoofer.RankedEloEnabled, function(v)
        Config.IdentitySpoofer.RankedEloEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spl, "Ranked ELO", tostring(Config.IdentitySpoofer.RankedElo), "3600", function(v)
        Config.IdentitySpoofer.RankedElo = tonumber(v) or Config.IdentitySpoofer.RankedElo; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spl, "Spoof Leaderboard Rank", Config.IdentitySpoofer.LeaderboardRankEnabled, function(v)
        Config.IdentitySpoofer.LeaderboardRankEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spl, "Leaderboard Rank", tostring(Config.IdentitySpoofer.LeaderboardRank), "1", function(v)
        Config.IdentitySpoofer.LeaderboardRank = tonumber(v) or Config.IdentitySpoofer.LeaderboardRank; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spl, "Spoof Casual Wins", Config.IdentitySpoofer.CasualWinsEnabled, function(v)
        Config.IdentitySpoofer.CasualWinsEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spl, "Casual Wins", tostring(Config.IdentitySpoofer.CasualWins), "99999", function(v)
        Config.IdentitySpoofer.CasualWins = tonumber(v) or Config.IdentitySpoofer.CasualWins; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spl, "Spoof Ranked Wins", Config.IdentitySpoofer.RankedWinsEnabled, function(v)
        Config.IdentitySpoofer.RankedWinsEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spl, "Ranked Wins", tostring(Config.IdentitySpoofer.RankedWins), "9999", function(v)
        Config.IdentitySpoofer.RankedWins = tonumber(v) or Config.IdentitySpoofer.RankedWins; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spl, "Spoof Casual Win %", Config.IdentitySpoofer.CasualWinPctEnabled, function(v)
        Config.IdentitySpoofer.CasualWinPctEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeSliderRow(b_spl, "Casual Win %", 0, 100, Config.IdentitySpoofer.CasualWinPct, function(v)
        Config.IdentitySpoofer.CasualWinPct = v; pcall(IdentitySpooferSystem.Refresh)
    end, function(v) return v .. "%" end)
    makeToggleRow(b_spl, "Spoof Ranked Win %", Config.IdentitySpoofer.RankedWinPctEnabled, function(v)
        Config.IdentitySpoofer.RankedWinPctEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeSliderRow(b_spl, "Ranked Win %", 0, 100, Config.IdentitySpoofer.RankedWinPct, function(v)
        Config.IdentitySpoofer.RankedWinPct = v; pcall(IdentitySpooferSystem.Refresh)
    end, function(v) return v .. "%" end)
    makeToggleRow(b_spl, "Spoof Favorite Map", Config.IdentitySpoofer.FavoriteMapEnabled, function(v)
        Config.IdentitySpoofer.FavoriteMapEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spl, "Favorite Map", Config.IdentitySpoofer.FavoriteMap, "Arena", function(v)
        Config.IdentitySpoofer.FavoriteMap = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spl, "Spoof Nametag Status", Config.IdentitySpoofer.NametagStatusEnabled, function(v)
        Config.IdentitySpoofer.NametagStatusEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spl, "Nametag Status", Config.IdentitySpoofer.NametagStatus, "Prime", function(v)
        Config.IdentitySpoofer.NametagStatus = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spl, "Influencer Badge", Config.IdentitySpoofer.Influencer, function(v)
        Config.IdentitySpoofer.Influencer = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spl, "Roblox Employee Badge", Config.IdentitySpoofer.RobloxEmployee, function(v)
        Config.IdentitySpoofer.RobloxEmployee = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spl, "Nosniy Team Badge", Config.IdentitySpoofer.NosniyTeam, function(v)
        Config.IdentitySpoofer.NosniyTeam = v; pcall(IdentitySpooferSystem.Refresh)
    end)

    -- Identity Spoofer: Other Players
    local b_spo = makeSection(sf, "Identity Spoofer (Other Players)")
    makeToggleRow(b_spo, "Spoof Others Username", Config.IdentitySpooferOthers.NameEnabled, function(v)
        Config.IdentitySpooferOthers.NameEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spo, "Others Username", Config.IdentitySpooferOthers.Name, "Player", function(v)
        Config.IdentitySpooferOthers.Name = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spo, "Spoof Others Display", Config.IdentitySpooferOthers.DisplayNameEnabled, function(v)
        Config.IdentitySpooferOthers.DisplayNameEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spo, "Others Display Name", Config.IdentitySpooferOthers.DisplayName, "Player", function(v)
        Config.IdentitySpooferOthers.DisplayName = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spo, "Spoof Others Avatar", Config.IdentitySpooferOthers.AvatarEnabled, function(v)
        Config.IdentitySpooferOthers.AvatarEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spo, "Others Avatar UserId", Config.IdentitySpooferOthers.AvatarUserId, "UserId", function(v)
        Config.IdentitySpooferOthers.AvatarUserId = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spo, "Spoof Others Winstreak", Config.IdentitySpooferOthers.WinstreakEnabled, function(v)
        Config.IdentitySpooferOthers.WinstreakEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spo, "Others Winstreak", tostring(Config.IdentitySpooferOthers.Winstreak), "0", function(v)
        Config.IdentitySpooferOthers.Winstreak = tonumber(v) or Config.IdentitySpooferOthers.Winstreak; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spo, "Spoof Others Level", Config.IdentitySpooferOthers.LevelEnabled, function(v)
        Config.IdentitySpooferOthers.LevelEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spo, "Others Level", tostring(Config.IdentitySpooferOthers.Level), "0", function(v)
        Config.IdentitySpooferOthers.Level = tonumber(v) or Config.IdentitySpooferOthers.Level; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spo, "Spoof Others ELO", Config.IdentitySpooferOthers.RankedEloEnabled, function(v)
        Config.IdentitySpooferOthers.RankedEloEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spo, "Others ELO", tostring(Config.IdentitySpooferOthers.RankedElo), "0", function(v)
        Config.IdentitySpooferOthers.RankedElo = tonumber(v) or Config.IdentitySpooferOthers.RankedElo; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spo, "Spoof Others LB Rank", Config.IdentitySpooferOthers.LeaderboardRankEnabled, function(v)
        Config.IdentitySpooferOthers.LeaderboardRankEnabled = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeTextBoxRow(b_spo, "Others LB Rank", tostring(Config.IdentitySpooferOthers.LeaderboardRank), "200", function(v)
        Config.IdentitySpooferOthers.LeaderboardRank = tonumber(v) or Config.IdentitySpooferOthers.LeaderboardRank; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spo, "Others Influencer", Config.IdentitySpooferOthers.Influencer, function(v)
        Config.IdentitySpooferOthers.Influencer = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spo, "Others Roblox Staff", Config.IdentitySpooferOthers.RobloxEmployee, function(v)
        Config.IdentitySpooferOthers.RobloxEmployee = v; pcall(IdentitySpooferSystem.Refresh)
    end)
    makeToggleRow(b_spo, "Others Nosniy Team", Config.IdentitySpooferOthers.NosniyTeam, function(v)
        Config.IdentitySpooferOthers.NosniyTeam = v; pcall(IdentitySpooferSystem.Refresh)
    end)
end

-- 4. CONFIG PAGE (FIXED & ROBUST)
local ConfigUI = {}
local function buildConfigPage(sf)
    local b = makeSection(sf, "Config Manager")

    local nameRow = Instance.new("Frame")
    nameRow.BackgroundTransparency = 1
    nameRow.Size = UDim2.new(1, 0, 0, 26); nameRow.Parent = b

    local nameBox = Instance.new("TextBox")
    nameBox.BackgroundColor3 = U.CARD2; nameBox.BorderSizePixel = 0
    nameBox.Size = UDim2.new(1, -95, 1, 0)
    nameBox.Font = Enum.Font.Gotham; nameBox.TextSize = 11
    nameBox.TextColor3 = U.TEXT; nameBox.Text = ""
    nameBox.PlaceholderText = "Config name..."
    nameBox.PlaceholderColor3 = U.TEXT_MUTE
    nameBox.TextXAlignment = Enum.TextXAlignment.Left
    nameBox.ClearTextOnFocus = false
    nameBox.Parent = nameRow
    corner(nameBox, 4)
    local nameBoxStroke = stroke(nameBox, U.BORDER, 1)
    local npad = Instance.new("UIPadding", nameBox); npad.PaddingLeft = UDim.new(0, 8)
    ConfigUI.nameBox = nameBox

    nameBox.Focused:Connect(function()
        TweenService:Create(nameBoxStroke, TweenInfo.new(0.2), {Color = U.ACCENT}):Play()
    end)
    nameBox.FocusLost:Connect(function()
        TweenService:Create(nameBoxStroke, TweenInfo.new(0.2), {Color = U.BORDER}):Play()
    end)

    local newBtn = Instance.new("TextButton")
    newBtn.BackgroundColor3 = U.ACCENT; newBtn.BorderSizePixel = 0
    newBtn.Size = UDim2.new(0, 90, 1, 0); newBtn.Position = UDim2.new(1, -90, 0, 0)
    newBtn.Font = Enum.Font.GothamBold; newBtn.TextSize = 11
    newBtn.TextColor3 = Color3.new(1, 1, 1); newBtn.Text = "New"
    newBtn.AutoButtonColor = false; newBtn.Parent = nameRow
    corner(newBtn, 4)

    newBtn.MouseEnter:Connect(function()
        TweenService:Create(newBtn, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            BackgroundColor3 = U.ACCENT_H,
            Size = UDim2.new(0, 92, 1, 2),
            Position = UDim2.new(1, -91, 0, -1),
        }):Play()
    end)
    newBtn.MouseLeave:Connect(function()
        TweenService:Create(newBtn, TweenInfo.new(0.15), {
            BackgroundColor3 = U.ACCENT,
            Size = UDim2.new(0, 90, 1, 0),
            Position = UDim2.new(1, -90, 0, 0),
        }):Play()
    end)

    local ddContainer = Instance.new("Frame")
    ddContainer.BackgroundTransparency = 1; ddContainer.BorderSizePixel = 0
    ddContainer.Size = UDim2.new(1, 0, 0, 24); ddContainer.Parent = b

    local function refreshConfigUI()
        ddContainer:ClearAllChildren()
        local names = listConfigs()
        if #names == 0 then names = {"(no configs)"} end
        local current = ConfigUI.selectedName
        if not current or not table.find(names, current) then
            current = names[1]
        end
        ConfigUI.selectedName = current
        makeDropdownRow(ddContainer, "Select Config", names, current, function(v)
            ConfigUI.selectedName = v
            if nameBox then nameBox.Text = (v ~= "(no configs)") and v or "" end
        end)
        if nameBox and (nameBox.Text == "" or not table.find(names, nameBox.Text)) then
            nameBox.Text = (current ~= "(no configs)") and current or ""
        end
    end
    ConfigUI.refreshConfigUI = refreshConfigUI
    refreshConfigUI()

    local actionsRow = Instance.new("Frame")
    actionsRow.BackgroundTransparency = 1
    actionsRow.Size = UDim2.new(1, 0, 0, 24); actionsRow.Parent = b

    local function mkBtn(txt, col, pos, w)
        local btn = Instance.new("TextButton")
        btn.BackgroundColor3 = col; btn.BorderSizePixel = 0
        btn.Size = UDim2.new(w, 0, 1, 0); btn.Position = UDim2.new(pos, 0, 0, 0)
        btn.Font = Enum.Font.GothamBold; btn.TextSize = 10
        btn.TextColor3 = Color3.new(1, 1, 1); btn.Text = txt
        btn.AutoButtonColor = false; btn.Parent = actionsRow
        corner(btn, 4)
        btn.MouseEnter:Connect(function()
            local c = Color3.new(math.min(1, col.R + 0.12), math.min(1, col.G + 0.12), math.min(1, col.B + 0.12))
            TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                BackgroundColor3 = c,
                Size = UDim2.new(w, 0, 1, 2),
                Position = UDim2.new(pos, 0, 0, -1),
            }):Play()
        end)
        btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = col,
                Size = UDim2.new(w, 0, 1, 0),
                Position = UDim2.new(pos, 0, 0, 0),
            }):Play()
        end)
        return btn
    end

    local applyBtn = mkBtn("Apply Config", U.GOOD, 0, 0.32)
    local saveBtn = mkBtn("Save Config", U.ACCENT, 0.34, 0.32)
    local delBtn = mkBtn("Delete Config", U.BAD, 0.68, 0.32)

    newBtn.MouseButton1Click:Connect(function()
        local name = nameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
        if name == "" then
            Notify("Config Error", "Please enter a valid config name.", "error", 2.5)
            return
        end
        if saveConfigToDisk(name) then
            ConfigUI.selectedName = name
            refreshConfigUI()
            nameBox.Text = name
            Notify("Config Saved", "Created and saved '" .. name .. "'", "success", 3)
        end
    end)

    applyBtn.MouseButton1Click:Connect(function()
        local name = ConfigUI.selectedName or nameBox.Text
        if not name or name == "" or name == "(no configs)" then
            Notify("Config Error", "No config selected.", "error", 2.5)
            return
        end
        if loadConfigFromDisk(name) then
            rebuildAllPages()
            refreshAllPortedSystems()
            Notify("Config Loaded", "Applied config '" .. name .. "'", "success", 3)
        end
    end)

    saveBtn.MouseButton1Click:Connect(function()
        local name = nameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
        if name == "" then name = ConfigUI.selectedName end
        if not name or name == "(no configs)" then
            Notify("Config Error", "No config selected to overwrite.", "error", 2.5)
            return
        end
        saveConfigToDisk(name)
        ConfigUI.selectedName = name
        refreshConfigUI()
        Notify("Config Saved", "Overwrote config '" .. name .. "'", "success", 3)
    end)

    delBtn.MouseButton1Click:Connect(function()
        local name = ConfigUI.selectedName or nameBox.Text
        if not name or name == "" or name == "(no configs)" then
            Notify("Config Error", "No config selected to delete.", "error", 2.5)
            return
        end
        deleteConfigFromDisk(name)
        ConfigUI.selectedName = nil
        refreshConfigUI()
        Notify("Config Deleted", "Deleted config '" .. name .. "'", "warning", 3)
    end)
end

-- ═══════════════════════════════════════════════════════════
-- PAGE SWITCHER & CONTROLLER
-- ═══════════════════════════════════════════════════════════
U.PageSubtitles = {
    Combat = "◆ SILENT AIM · RAGEBOT · WEAPON MODS",
    Visual = "◆ ESP · CHAMS · THIRD PERSON · HITSOUND",
    Misc   = "◆ MOVEMENT · ANTI-AIM · IDENTITY SPOOFER",
    Config = "◆ PROFILE STORAGE · JSON CONFIG MANAGER",
}

local function showPage(name)
    closeDropdown()
    closeColorPicker()
    if U.TopTitleLbl and U.TopSubLbl then
        U.TopTitleLbl.Text = name
        U.TopSubLbl.Text = U.PageSubtitles[name] or ""
        U.TopTitleLbl.Position = UDim2.new(0, 26, 0, 6)
        U.TopSubLbl.Position = UDim2.new(0, 32, 0, 23)
        TweenService:Create(U.TopTitleLbl, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 14, 0, 6),
        }):Play()
        TweenService:Create(U.TopSubLbl, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 14, 0, 23),
        }):Play()
    end
    for pname, page in pairs(Pages) do
        if pname == name then
            page.Visible = true
            page.Position = UDim2.new(0, 20, 0, 0)
            TweenService:Create(page, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 0, 0, 0)
            }):Play()
        else
            page.Visible = false
        end
    end
    for bname, btn in pairs(navButtons) do
        local isActive = (bname == name)
        btn.btn:SetAttribute("active", isActive)
        if isActive then
            if NavIndicator then
                TweenService:Create(NavIndicator, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                    Position = UDim2.new(0, 4, 0, btn.yoffset + 6)
                }):Play()
            end
            TweenService:Create(btn.btn, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                BackgroundTransparency = 0.35,
                BackgroundColor3 = U.CARD,
                Position = UDim2.new(0, 14, 0, btn.yoffset),
            }):Play()
            TweenService:Create(btn.dot, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                BackgroundColor3 = U.ACCENT,
                Size = UDim2.new(0, 4, 0, 14),
                Position = UDim2.new(0, 10, 0.5, -7),
            }):Play()
            TweenService:Create(btn.label, TweenInfo.new(0.2), {TextColor3 = U.TEXT}):Play()
        else
            TweenService:Create(btn.btn, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 9, 0, btn.yoffset),
            }):Play()
            TweenService:Create(btn.dot, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                BackgroundColor3 = U.TEXT_MUTE,
                Size = UDim2.new(0, 4, 0, 4),
                Position = UDim2.new(0, 10, 0.5, -2),
            }):Play()
            TweenService:Create(btn.label, TweenInfo.new(0.2), {TextColor3 = U.TEXT_DIM}):Play()
        end
    end
end

for name, btn in pairs(navButtons) do
    btn.btn.MouseButton1Click:Connect(function()
        U.spawnRipple(btn.btn, U.ACCENT)
        showPage(name)
    end)
end

local function buildAllPages()
    for _, page in pairs(Pages) do page:Destroy() end
    Pages = {}
    makePage("Combat")
    makePage("Visual")
    makePage("Misc")
    makePage("Config")
    buildCombatPage(Pages["Combat"])
    buildVisualPage(Pages["Visual"])
    buildMiscPage(Pages["Misc"])
    buildConfigPage(Pages["Config"])
end

function rebuildAllPages()
    local currentPage = nil
    for name, page in pairs(Pages) do
        if page.Visible then currentPage = name; break end
    end
    buildAllPages()
    showPage(currentPage or "Combat")
end

-- ═══════════════════════════════════════════════════════════
-- RUNTIME LOOPS & KEYBIND LISTENERS
-- ═══════════════════════════════════════════════════════════
trackConn(RunService.RenderStepped:Connect(function(dt)
    if U.TopDivGrad and Window.Visible then
        U.TopDivPhase = ((U.TopDivPhase or 0) + dt * 0.65) % 2
        U.TopDivGrad.Offset = Vector2.new(U.TopDivPhase - 1, 0)
    end
    pcall(updateWatermarkAndMetrics, dt)

    if not LocalPlayer.Character then return end
    if not Camera or Camera ~= workspace.CurrentCamera then Camera = workspace.CurrentCamera end

    pcall(updateSilentAimTarget)
    pcall(renderSilentFOV)
    pcall(updateAimPull)
    pcall(renderESP)
    pcall(updateAimWarning)
    pcall(updateSpinbot)
    pcall(HitsoundSystem.PreRender, dt)
    pcall(RivalsCore.NoScope.Step)
    pcall(RivalsCore.FastAim.Step)
end))

trackConn(RunService.Heartbeat:Connect(function(dt)
    pcall(RagebotSystem.Heartbeat, dt)
end))

trackConn(UserInputService.InputBegan:Connect(function(input, gp)
    local targetKey = (Config.UI and Config.UI.ToggleKey) or Enum.KeyCode.RightControl
    if input.KeyCode == targetKey or input.KeyCode == Enum.KeyCode.RightControl or input.KeyCode == Enum.KeyCode.RightShift then
        if UserInputService:GetFocusedTextBox() then return end
        toggleWindow()
    end

    if input.KeyCode == (Config.Teleport and Config.Teleport.Key or Enum.KeyCode.T) and not gp then
        if UserInputService:GetFocusedTextBox() then return end
        toggleTeleport()
    end

    local rbKey = Config.Ragebot and Config.Ragebot.Keybind
    if rbKey and input.KeyCode == rbKey and not gp then
        if UserInputService:GetFocusedTextBox() then return end
        Config.Ragebot.Enabled = not Config.Ragebot.Enabled
        pcall(RagebotSystem.SetEnabled, Config.Ragebot.Enabled)
        Notify("Ragebot", Config.Ragebot.Enabled and "Ragebot Enabled" or "Ragebot Disabled", Config.Ragebot.Enabled and "success" or "warning", 2)
    end

    local tpKey = Config.ThirdPerson and Config.ThirdPerson.Keybind
    if tpKey and input.KeyCode == tpKey and not gp then
        if UserInputService:GetFocusedTextBox() then return end
        Config.ThirdPerson.Enabled = not Config.ThirdPerson.Enabled
        pcall(RivalsCore.ThirdPerson.Refresh)
        Notify("Third Person", Config.ThirdPerson.Enabled and "Third Person Enabled" or "Third Person Disabled", Config.ThirdPerson.Enabled and "success" or "warning", 2)
    end
end))

trackConn(Players.PlayerRemoving:Connect(function(pl)
    clearESP(pl); ESPCache[pl] = nil
    if PullTarget == pl then cleanupPullState() end
    clearChams(pl)
    if AimWarningHeadCircles[pl] then
        pcall(function() AimWarningHeadCircles[pl]:Remove() end)
        AimWarningHeadCircles[pl] = nil
    end
    if TeleportTarget and Players:GetPlayerFromCharacter(TeleportTarget) == pl then
        TeleportActive = false
        TeleportTarget = nil
        if SavedTeleportOrigin and LocalPlayer.Character then
            local myRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if myRoot then myRoot.CFrame = SavedTeleportOrigin end
            SavedTeleportOrigin = nil
        end
    end
end))

_G.AmethystCleanup = function()
    if U.DropdownOutsideConn then
        pcall(function() U.DropdownOutsideConn:Disconnect() end)
        U.DropdownOutsideConn = nil
    end
    for _, conn in ipairs(ScriptConnections) do pcall(function() conn:Disconnect() end) end
    ScriptConnections = {}
    cleanupPullState()
    for _, d in pairs(_G.AmethystDrawings) do pcall(function() d:Remove() end) end
    _G.AmethystDrawings = {}
    if ParentGui and ParentGui.Parent then ParentGui:Destroy() end
    for plr in pairs(ChamsCache) do clearChams(plr) end
    ChamsCache = {}
    for _, c in pairs(AimWarningHeadCircles) do pcall(function() c:Remove() end) end
    AimWarningHeadCircles = {}

    if TeleportActive and SavedTeleportOrigin and LocalPlayer.Character then
        local myRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if myRoot then myRoot.CFrame = SavedTeleportOrigin end
    end
    TeleportActive = false
    TeleportTarget = nil
    SavedTeleportOrigin = nil

    Config.SilentAim.Enabled = false
    Config.AimMagnet.Enabled = false
    Config.ESP.Enabled = false
    Config.Chams.Enabled = false
    Config.Misc.Bhop = false
    Config.Misc.Noclip = false
    Config.Misc.Spinbot = false
    Config.Ragebot.Enabled = false
    Config.Hitsound.Enabled = false
    Config.ThirdPerson.Enabled = false
    Config.WeaponMods.NoScope = false
    Config.WeaponMods.AntiKatana = false
    Config.WeaponMods.FastAim = false

    pcall(RagebotSystem.Destroy)
    pcall(HitsoundSystem.Destroy)
    pcall(IdentitySpooferSystem.Destroy)
    pcall(RivalsCore.ThirdPerson.Destroy)
    pcall(RivalsCore.NoScope.Destroy)
    pcall(RivalsCore.AntiKatana.Destroy)
    pcall(RivalsCore.FastAim.Destroy)
    pcall(FighterSystem.destroy)

    -- Weapon mods cleanup
    CombatMods.RapidFire   = false
    CombatMods.NoSpread    = false
    CombatMods.NoRecoil    = false
    CombatMods.RapidAttack = false
    CombatMods.NoScope     = false
    CombatMods.AntiKatana  = false
    CombatMods.FastAim     = false
    if muzzleFlashConn then muzzleFlashConn:Disconnect(); muzzleFlashConn = nil end
    applyFullbright(false)
    if smoothTexConn then smoothTexConn:Disconnect(); smoothTexConn = nil end

    if LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 end
    end

    _G.AmethystCleanup = nil
    print("[Amethyst] Unloaded successfully")
end

-- ═══════════════════════════════════════════════════════════
-- LAUNCH SCRIPT
-- ═══════════════════════════════════════════════════════════
buildAllPages()
refreshAllPortedSystems()
showPage("Combat")
toggleWindow(true)
Notify("Amethyst", "Welcome, " .. LocalPlayer.DisplayName .. "!", "success", 3)
