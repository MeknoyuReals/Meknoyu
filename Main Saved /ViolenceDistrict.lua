-- LOAD LIB
local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()
-- SERVICES
local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local Workspace      = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting       = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Stats          = game:GetService("Stats")
local TweenService   = game:GetService("TweenService")

local LocalPlayer  = Players.LocalPlayer
local PlayerGui    = LocalPlayer:WaitForChild("PlayerGui")
local Camera       = workspace.CurrentCamera

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local AttackEvent = Remotes:WaitForChild("Attacks"):WaitForChild("BasicAttack")
local SkillCheckRemote = Remotes:WaitForChild("Generator"):WaitForChild("SkillCheckResultEvent")
local ToFItems = Remotes:FindFirstChild("Items")
local ToFFolder = ToFItems and ToFItems:FindFirstChild("Twist of Fate")
local ToFFireRemote = ToFFolder and ToFFolder:FindFirstChild("Fire")
local FlashlightFolder = ToFItems and ToFItems:FindFirstChild("Flashlight")
local GotBlindedRemote = FlashlightFolder and FlashlightFolder:FindFirstChild("GotBlinded")
-- ============== CONFIG =================
local ESP = {
    Survivor  = false,
    Killer    = false,
    Generator = false,
    Pallet    = false,
    Window    = false,
    SCP       = false,
    Distance  = 100
}

local ESPStatus = {
    Enabled      = false,
    ShowName     = true,
    ShowDistance = true,
    ShowHealth   = false,
    ShowItem     = true,
    Radius       = 100
}

local ESPItems = {
    ["Twist of Fate"]   = true,
    ["Bandage"]         = true,
    ["Motion Tracker"]  = true,
    ["Gate"]            = true,
    ["Shadow Clone"]    = true,
    ["Parrying Dagger"] = true
}

local TeamColors = {
    Killer   = Color3.fromRGB(255, 60, 60),
    Survivor = Color3.fromRGB(60, 255, 120)
}

local Auto = {
    SkillCheck       = false,
    SkillCheckMode   = "Legit",
    Parry            = false,
    ParryDelay       = 0,
    ParryCooldown    = 1,
    ParryDistance    = 15,
    FaceSensitivity  = 0.7,
    RequireFacing    = true,
    PalletDrop       = false,
    PalletDropDist   = 6
}

local GenBoostConfig = {
    Enabled = false,
    LastBroadcast = 0
}

local Moonwalk = {
    Enabled   = false,
    ShowButton = false,
    SpamSpeed = 30,
    Intensity = 35,
    SlowSpeed = 13,
    UseSlow   = true
}
local FakeTag = {
    Enabled = false,
    Text = "[Kanzyu_script]",
    Color = "#00FFFF"
}
local FakeParry = {
    Enabled   = false,
    Animation = "Parry",
    Keybind   = Enum.KeyCode.V
}

local FakeParryAnimations = {
    Enten     = "rbxassetid://127096285501517",
    Stopwatch = "rbxassetid://81793464499285",
    Fih       = "rbxassetid://123307242865945",
    BloodShield = "rbxassetid://75939529748815"
}

local AutoFlee = {
    Enabled        = false,
    DetectDistance = 50,
    Cooldown       = 0.1
}

local GunAim = {
    Enabled         = false,
    Holding         = false,
    TargetMode      = "Killer",
    Strength        = 1,
    Predict         = true,
    PredictStrength = 0.12,
    FOV             = 250,
    VisibilityCheck = true,
    Target          = nil,
    AimPart         = "HumanoidRootPart"
}

local ToFAimConfig = {
    Enabled = false,
    TargetMode = "Killer",
    AimPart = "HumanoidRootPart",
    Predict = true,
    BulletSpeed = 200,
    Range = 90,
    DotThreshold = 0.5
}


local AttackAim = {
    Enabled         = false,
    Holding         = false,
    Strength        = 1,
    Predict         = true,
    PredictStrength = 0.12,
    FOV             = 250,
    VisibilityCheck = true,
    AimPart         = "HumanoidRootPart"
}

local SpearAim = {
    Enabled = false,
    Gravity = 50,
    Speed   = 100,
    FOV     = 250,
    AimPart = "HumanoidRootPart"
}

local Killer = {
    KillAll   = false,
    KillRange = 500,
    BypassCooldown = false,
    BypassLeap = false,
    ThirdPerson = false,
    ThirdPersonWasActive = false,
    OriginalCameraType = nil,
    AntiBlind = false,
    BlockVaults = false
}

local Masked = {
    Enabled      = false,
    CurrentPower = "Cobra"
}

local MaskedPowers = {"Cobra", "Richter", "Brandon", "Rabbit", "Alex"}

local CameraZoom = {
    UnlimitedZoom = false,
    MaxDistance   = 1000,
    MinDistance   = 0,
    FOVEnabled    = false,
    FOV           = 70,
    DefaultFOV    = workspace.CurrentCamera.FieldOfView
}

local AutoStalk = {
    Enabled    = false,
    StalkRange = 150,
    Target     = nil
}

local PlayerMods = {
    GodMode = false,
    AntiFall = false,
    AntiVault = false
}

local Movement = {
    JumpPowerEnabled  = false,
    JumpPowerValue    = 50,
    OriginalJumpPower = 50,
    WalkSpeedEnabled  = false,
    WalkSpeedValue    = 1000,
    OriginalWalkSpeed = 16,
    NoClip            = false
}

local FastVault = {
    Enabled    = false,
    Speed      = 1.2,
    ReplaceMap = {
        ["rbxassetid://83873880822918"] = "rbxassetid://136962284480779"
    }
}

local ParryRangeVisual = {
    Enabled      = false,
    Color        = Color3.fromRGB(255, 80, 80),
    Transparency = 0.9
}

local Crosshair = {
    Enabled   = false,
    Size      = 8,
    Thickness = 2,
    Color     = Color3.fromRGB(255, 255, 255),
    Style     = "Plus",
    OffsetX   = 0,
    OffsetY   = 0
}

local Visual = {
    Fullbright      = false,
    NoShadow        = false,
    Ambient         = false,
    AmbientColor    = Color3.fromRGB(255, 255, 255),
    ClockTimeEnabled = true,
    Brightness      = 2,
    ClockTime       = 14,
    LowGraphics     = false,
    LowRender       = false,
    NoFog           = false,
    CleanSky        = false,
    NoScreenEffects = false
}

local Emote = {
    Selected = "Mannrobics"
}

local EmoteButton = {
    Show        = false,
    GuiInstance = nil
}

-- ============== GROUPED STATE / CONNECTIONS ==============

local Connections = {
    Moonwalk      = nil,
    WalkSpeed     = nil,
    NoClip        = nil,
    GunAim        = nil,
    AttackAim     = nil,
    Stalk         = nil,
    SkillHeartbeat = nil,
    CooldownBypass = nil,
    LeapBypass    = nil
}

local State = {
    MoonwalkButton      = nil,
    FakeParryButton     = nil,
    FakeParryTrack      = nil,
    ParryCircle         = nil,
    KillerTarget        = nil,
    GunAimButtonConn    = nil,
    CurrentGunButton    = nil,
    CurrentAttackButton = nil,
    busy                = false,
    ParryActive         = false,
    AttackAimMode       = "Normal",
    LastFlee            = 0,
    lastParry           = 0,
    FPS                 = 0,
    Frames              = 0,
    LastTick            = tick(),
    created             = false,
    LastCrosshairStyle  = nil,
    UsedPallets         = {} -- Tambahan Auto Drop Pallet
}

local Timers = {
    lastESPUpdate    = 0,
    lastKillerUpdate = 0,
    lastGodMode      = 0,
    lastTracerScan   = 0,
    lastPalletScan   = 0,
    lastPalletDrop   = 0,
    lastVaultBlock   = 0
}

local ESPCache = {
    Objects    = {}, 
    Status     = {},
    SCP        = {}, 
    Generators = {},
    Windows    = {},
    Pallets    = {}
}

local OriginalLighting = {
    Brightness     = Lighting.Brightness,
    ClockTime      = Lighting.ClockTime,
    Ambient        = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    GlobalShadows  = Lighting.GlobalShadows
}

local LastVisualState = {
    Fullbright  = nil,
    NoShadow    = nil,
    Ambient     = nil,
    AmbientColor = nil,
    Brightness  = nil,
    ClockTime   = nil
}

local LastOptimizationState = {
    LowGraphics = nil,
    LowRender   = nil,
    CleanSky    = nil
}

local KillerAnims = {
    ["rbxassetid://105374834496520"] = true,
    ["rbxassetid://113255068724446"] = true,
    ["rbxassetid://118907603246885"] = true,
    ["rbxassetid://129784271201071"] = true,
    ["rbxassetid://117042998468241"] = true,
    ["rbxassetid://122812055447896"] = true,
    ["rbxassetid://78935059863801"]  = true,
    ["rbxassetid://74968262036854"]  = true,
    ["rbxassetid://78432063483146"]  = true,
    ["rbxassetid://132817836308238"] = true,
    ["rbxassetid://133963973694098"] = true,
    ["rbxassetid://111920872708571"] = true,
    ["rbxassetid://80411309607666"]  = true,
    ["rbxassetid://98163597193511"]  = true,
    ["rbxassetid://82666958311998"]  = true,
    ["rbxassetid://110355011987939"] = true,
    ["rbxassetid://139369275981139"] = true,
    ["rbxassetid://135002183282873"] = true,
    ["rbxassetid://121216847022485"] = true,
    ["rbxassetid://130593238885843"] = true,
    ["rbxassetid://117070354890871"] = true,
    ["rbxassetid://106871536134254"] = true,
    ["rbxassetid://138720291317243"] = true
}

local hookedKillers = {}
local VaultTracks   = {}
local CrosshairDrawings = {}
local DisabledEffects   = {}

local AttackPaths = {
    "Slasher-mob.Controls.attack",
    "Masked-mob.Controls.attack",
    "Killer-mob.Controls.attack"
}

local ScreenEffectTypes = {
    "ColorCorrectionEffect",
    "DepthOfFieldEffect",
    "BlurEffect",
    "SunRaysEffect",
    "BloomEffect"
}

local EmoteList = {
    "Mannrobics", "Arm Swing", "Schadenfreude", "Kyoufuu",
    "Backflip", "Griddy", "Friday Night", "Floating Rest",
    "OnePlays", "Quick Combo", "WarCry", "Wave"
}

local GeneratorColor = Color3.fromRGB(255, 170, 0)
local PalletColor    = Color3.fromRGB(74, 255, 181)
local WindowColor    = Color3.fromRGB(74, 255, 181)
local SCPColor       = Color3.fromRGB(255, 0, 0)

local PARRY_DEBOUNCE = 0.2
local TouchID        = 8822
local ActionPath     = "Survivor-mob.Controls.action.check"

local RayParams = RaycastParams.new()
RayParams.FilterType = Enum.RaycastFilterType.Blacklist

local EmoteRemote = Remotes:WaitForChild("EmoteHandler")

-- WINDOW
local Window = Library:CreateWindow({
    Title            = "Kanzyu_script",
    Footer           = "Violence District - YT kanzyu _script",
    Icon             = 91112706169806,
    IconSize         = UDim2.fromOffset(40, 40),
    ShowHeaderGlow   = true,
    CornerRadius     = 12,  -- Rounded corners (lebih melengkung)
    NotifySide       = "Right",
    ShowCustomCursor = true,
    ToggleKeybind    = Enum.KeyCode.LeftControl,
    Size             = UDim2.fromOffset(400, 600),
    SearchbarSize    = UDim2.fromScale(1, 0.8),
    GlobalSearch     = false,
    EnableSidebarResize = false,  -- Nonaktifkan resize sidebar
    EnableCompacting = true,
    SidebarCompacted = true,
    -- Kunci ukuran window
    MinSize          = UDim2.fromOffset(400, 600),
    MaxSize          = UDim2.fromOffset(400, 600),
    Resizable        = false,
})
-- TABS
local Tabs = {
    Info       = Window:AddTab("Info",        "info","Information, Credit"),
    ESP        = Window:AddTab("ESP",         "eye","Esp player, object, stats"),
    Player     = Window:AddTab("Player",      "user","Ability Survivor & Killer"),
    Misc       = Window:AddTab("Misc",        "sliders-horizontal","Movement, Emote, Fun"),
    Visual     = Window:AddTab("Visual",      "sparkles","Graphics, MorphAva, Time"),
    UISettings = Window:AddTab("UI Settings", "settings-2","Config, Theme, UiSetting")
}

-- GROUPBOXES
local InfoBox      = Tabs.Info:AddLeftGroupbox("Script Info", "info")
local CreditsBox   = Tabs.Info:AddRightGroupbox("Credits", "user")
local ESPBox       = Tabs.ESP:AddLeftGroupbox("ESP Cham", "scan-eye")
local ESPStatusBox = Tabs.ESP:AddRightGroupbox("ESP Status", "scan-eye")

local RightTabBox  = Tabs.Player:AddRightTabbox()
local AbilityTab   = RightTabBox:AddTab("Survivor", "user")
local KillerTab    = RightTabBox:AddTab("Killer", "skull")
local AimlockBox   = Tabs.Player:AddLeftGroupbox("AimBot", "crosshair")
local ToFBox       = Tabs.Player:AddLeftGroupbox("Twist of Fate", "target")
local ParryBox     = Tabs.Player:AddLeftGroupbox("Parry", "swords")
local CrosshairBox = Tabs.Player:AddLeftGroupbox("Crosshair", "crosshair")
local MovementBox  = Tabs.Misc:AddLeftGroupbox("Movement", "move")
local EmoteBox     = Tabs.Misc:AddRightGroupbox("Emote", "music")
local FunBox       = Tabs.Misc:AddRightGroupbox("Fake Chat Tag", "message-circle")
local VisualBox    = Tabs.Visual:AddLeftGroupbox("Graphics", "sun")
local MorphAvaBox  = Tabs.Visual:AddLeftGroupbox("Morph Avatar", "user")
local TimeBox      = Tabs.Visual:AddRightGroupbox("Clock & Ambient", "alarm-clock-check")
local ZoomBox      = Tabs.Visual:AddRightGroupbox("Zoom Out", "fullscreen")
local SettingBox   = Tabs.UISettings:AddLeftGroupbox("Menu", "wrench")

-- ============== HELPER =================
local function getRoot()
    return LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
end

local function isDowned()
    local char = LocalPlayer.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    return hum.Health <= 0
        or hum.Health < 2
        or char:GetAttribute("Downed") == true
        or char:GetAttribute("IsDown") == true
        or char:GetAttribute("Knocked") == true
end

local function applyJumpPower()
    if not Movement.JumpPowerEnabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then hum.JumpPower = Movement.JumpPowerValue end
end

local function shouldDisableWalkSpeed()
    local char = LocalPlayer.Character
    if not char then return false end

    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        local animator = hum:FindFirstChildOfClass("Animator")
        if animator then
            for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                local anim = track.Animation
                if anim and anim.AnimationId then
                    if anim.AnimationId == "rbxassetid://127096285501517" then return true end
                    if anim.AnimationId == "rbxassetid://112166042383605" then return true end
                    if anim.AnimationId == "http://www.roblox.com/asset/?id=126965695851149" then return true end
                    if anim.AnimationId == "http://www.roblox.com/asset/?id=135084204086504" then return true end
                    if anim.AnimationId == "rbxassetid://123047897844134" then return true end
                    local id = anim.AnimationId:match("%d+")
                    if id and KillerAnims["rbxassetid://" .. id] then return true end
                end
            end
        end

        if hum.Health <= 0 or hum.Health < 2
        or char:GetAttribute("Downed") == true
        or char:GetAttribute("IsDown") == true
        or char:GetAttribute("Knocked") == true then
            return true
        end
    end
    return false
end

local function applyWalkSpeed()
    if Connections.WalkSpeed then
        Connections.WalkSpeed:Disconnect()
        Connections.WalkSpeed = nil
    end

    Connections.WalkSpeed = RunService.Heartbeat:Connect(function()
        if not Movement.WalkSpeedEnabled then return end
        local char = LocalPlayer.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        if shouldDisableWalkSpeed() then return end
        if hum.WalkSpeed ~= Movement.WalkSpeedValue then
            hum.WalkSpeed = Movement.WalkSpeedValue
        end
    end)
end

local function applyNoClip()
    local char = LocalPlayer.Character
    if not char then return end
    for _, v in pairs(char:GetDescendants()) do
        if v:IsA("BasePart") and v.CanCollide then
            v.CanCollide = not Movement.NoClip
        end
    end
end

local function toggleNoClip(state)
    Movement.NoClip = state
    if state then
        if Connections.NoClip then Connections.NoClip:Disconnect() end
        Connections.NoClip = RunService.RenderStepped:Connect(function()
            if Movement.NoClip then applyNoClip() end
        end)
    else
        if Connections.NoClip then
            Connections.NoClip:Disconnect()
            Connections.NoClip = nil
        end
        local char = LocalPlayer.Character
        if char then
            for _, v in pairs(char:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = true end
            end
        end
    end
end

local function applyGodMode()
    if not PlayerMods.GodMode then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if hum.Health < hum.MaxHealth then
        pcall(function() hum.Health = hum.MaxHealth end)
    end
    local s = hum:GetState()
    if s == Enum.HumanoidStateType.Dead
    or s == Enum.HumanoidStateType.FallingDown
    or s == Enum.HumanoidStateType.Ragdoll then
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
    end
end

local function SetupAntiFallDamage()
    pcall(function()
        local r = ReplicatedStorage:FindFirstChild("Remotes")
        if not r then return end
        local m = r:FindFirstChild("Mechanics")
        local fallEvent = m and m:FindFirstChild("Fall")
        if not (fallEvent and fallEvent:IsA("RemoteEvent")) then return end

        local ok, mt = pcall(function() return getrawmetatable(game) end)
        if ok and mt and setreadonly then
            pcall(function()
                setreadonly(mt, false)
                local old = mt.__namecall
                mt.__namecall = newcclosure(function(self, ...)

                    if not checkcaller() and PlayerMods.AntiFall and self == fallEvent then
                        local method = getnamecallmethod()
                        if method == "FireServer" then
                            return nil
                        end
                    end
                    return old(self, ...)
                end)
                setreadonly(mt, true)
            end)
        end
    end)
end

SetupAntiFallDamage()

-- ============= ESP SYSTEM ==============

for _, obj in ipairs(workspace:GetDescendants()) do
    if string.find(string.lower(obj.Name), "scp") then ESPCache.SCP[obj] = true end
    if obj.Name == "Generator" then ESPCache.Generators[obj] = true
    elseif obj.Name == "Window" then ESPCache.Windows[obj] = true
    elseif obj.Name == "Pallet" or obj.Name == "Palletwrong" then ESPCache.Pallets[obj] = true
    end
end

workspace.DescendantAdded:Connect(function(obj)
    local name = string.lower(obj.Name)
    if string.find(name, "scp") then ESPCache.SCP[obj] = true end
    if obj.Name == "Generator" then ESPCache.Generators[obj] = true
    elseif obj.Name == "Window" then ESPCache.Windows[obj] = true
    elseif obj.Name == "Pallet" or obj.Name == "Palletwrong" then ESPCache.Pallets[obj] = true
    end
end)

workspace.DescendantRemoving:Connect(function(obj)
    ESPCache.SCP[obj] = nil
    ESPCache.Generators[obj] = nil
    ESPCache.Windows[obj] = nil
    ESPCache.Pallets[obj] = nil
    if ESPCache.Objects[obj] then
        ESPCache.Objects[obj]:Destroy()
        ESPCache.Objects[obj] = nil
    end
end)

local function removeESP(obj)
    if ESPCache.Objects[obj] then
        ESPCache.Objects[obj]:Destroy()
        ESPCache.Objects[obj] = nil
    end
end

local function createESP(obj, color)
    if not obj then return end
    if ESPCache.Objects[obj] then
        ESPCache.Objects[obj].FillColor = color
        ESPCache.Objects[obj].OutlineColor = color
        return
    end
    local h = Instance.new("Highlight")
    h.FillColor = color
    h.OutlineColor = color
    h.FillTransparency = 0.9
    h.OutlineTransparency = 0.3
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = obj
    ESPCache.Objects[obj] = h
    obj.AncestryChanged:Connect(function(_, parent)
        if not parent then removeESP(obj) end
    end)
end

local function removeStatusESP(char)
    if ESPCache.Status[char] then
        ESPCache.Status[char]:Destroy()
        ESPCache.Status[char] = nil
    end
end

local function GetHeldItem(char)
    if not char then return nil end
    for _, obj in ipairs(char:GetChildren()) do
        if ESPItems[obj.Name] then return obj.Name end
        if obj:IsA("Tool") and ESPItems[obj.Name] then return obj.Name end
    end
    return nil
end

local function GetGameValue(obj, name)
    if not obj then return nil end
    local attr = obj:GetAttribute(name)
    if attr ~= nil then return attr end
    local child = obj:FindFirstChild(name)
    if child then
        local ok, val = pcall(function() return child.Value end)
        if ok then return val end
    end
    return nil
end

local function ApplyGenHighlight(object, color)
    local h = object:FindFirstChild("GenHighlight") or Instance.new("Highlight")
    h.Name = "GenHighlight"
    h.Adornee = object
    h.FillColor = color
    h.OutlineColor = color
    h.FillTransparency = 0.9
    h.OutlineTransparency = 0.3
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = object
end

local function CreateBillboard(text, color)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "GenESP"
    billboard.Size = UDim2.new(0, 100, 0, 30)
    billboard.AlwaysOnTop = true
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color
    label.TextStrokeTransparency = 0
    label.Font = Enum.Font.GothamBold
    label.TextSize = 12
    label.Parent = billboard
    return billboard
end

local function UpdateGenerator(generator)
    if not generator or not generator.Parent then return end
    if not ESP.Generator then
        local old = generator:FindFirstChild("GenESP")
        if old then old:Destroy() end
        local h = generator:FindFirstChild("GenHighlight")
        if h then h:Destroy() end
        return
    end
    local percent = GetGameValue(generator, "RepairProgress") or GetGameValue(generator, "Progress") or 0
    local billboard = generator:FindFirstChild("GenESP")
    if percent >= 100 then
        if billboard then billboard:Destroy() end
        return
    end
    local cp = math.clamp(percent, 0, 100)
    local color = GeneratorColor:Lerp(Color3.fromRGB(0, 255, 120), cp / 100)
    local text = string.format("[%.0f%%]", percent)
    if not billboard then
        billboard = CreateBillboard(text, color)
        billboard.Adornee = generator
        billboard.Parent = generator
    else
        local lbl = billboard:FindFirstChildOfClass("TextLabel")
        if lbl then lbl.Text = text; lbl.TextColor3 = color end
    end
    ApplyGenHighlight(generator, color)
end

local function UpdateMapESP(obj, root)
    if not obj or not root then return end
    local pos
    if obj:IsA("Model") then pos = obj:GetPivot().Position
    elseif obj:IsA("BasePart") then pos = obj.Position end
    if not pos then return end
    local distance = (pos - root.Position).Magnitude
    if obj.Name == "Window" then
        if ESP.Window and distance <= ESP.Distance then createESP(obj, WindowColor)
        else removeESP(obj) end
    end
    if obj.Name == "Pallet" or obj.Name == "Palletwrong" then
        if ESP.Pallet and distance <= ESP.Distance then createESP(obj, PalletColor)
        else removeESP(obj) end
    end
end

local function createStatusESP(player, char, root)
    if not ESPStatus.Enabled then removeStatusESP(char); return end
    if not root then return end
    local head = char:FindFirstChild("Head")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not head or not hum then return end

    local isDown = hum.Health <= 0 or hum.Health < 2
        or char:GetAttribute("Downed") == true
        or char:GetAttribute("IsDown") == true
        or char:GetAttribute("Knocked") == true

    local dist = (head.Position - root.Position).Magnitude
    if dist > ESPStatus.Radius then removeStatusESP(char); return end

    local text = ""
    if isDown then text = "🔻 DOWN\n" end
    if ESPStatus.ShowName then
        text = text .. player.Name
        if ESPStatus.ShowItem then
            local item = GetHeldItem(char)
            if item then text = text .. " [" .. item .. "]" end
        end
        text = text .. "\n"
    end
    if ESPStatus.ShowDistance then text = text .. string.format("Dist: %.0f\n", dist) end
    if ESPStatus.ShowHealth    then text = text .. string.format("HP: %.0f\n", hum.Health) end
    if text == "" then removeStatusESP(char); return end

    local teamColor = Color3.new(1, 1, 1)
    if player.Team then
        if player.Team.Name == "Killer" then teamColor = TeamColors.Killer
        elseif player.Team.Name == "Survivors" then teamColor = TeamColors.Survivor end
    end
    if isDown then teamColor = Color3.fromRGB(255, 0, 0) end

    local billboard = ESPCache.Status[char]
    if not billboard then
        billboard = Instance.new("BillboardGui")
        billboard.Size = UDim2.new(0, 120, 0, 50)
        billboard.AlwaysOnTop = true
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.TextColor3 = teamColor
        label.TextStrokeTransparency = 0
        label.Font = Enum.Font.GothamBold
        label.TextSize = 12
        label.Text = text
        label.Parent = billboard
        billboard.Adornee = head
        billboard.StudsOffset = Vector3.new(0, 2.5, 0)
        billboard.Parent = char
        ESPCache.Status[char] = billboard
    else
        local label = billboard:FindFirstChildOfClass("TextLabel")
        if label then label.Text = text; label.TextColor3 = teamColor end
    end
end

local function UpdateSCPEsp(root)
    if not ESP.SCP then
        for obj in pairs(ESPCache.SCP) do removeESP(obj) end
        return
    end
    for obj in pairs(ESPCache.SCP) do
        if obj and obj.Parent then
            local pos
            if obj:IsA("Model") then pos = obj:GetPivot().Position
            elseif obj:IsA("BasePart") then pos = obj.Position end
            if pos then
                if (pos - root.Position).Magnitude <= ESP.Distance then
                    createESP(obj, SCPColor)
                else
                    removeESP(obj)
                end
            end
        end
    end
end

-- ========== AUTO SYSTEM =================

-- NAMECALL HOOK
local _tofDeferred = false
local oldNamecall

oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    local args   = { ... }
    
    if not checkcaller() and method == "FireServer" then
        -- [ANTI BLIND LOGIC]
        if Killer.AntiBlind and GotBlindedRemote and self == GotBlindedRemote then
            local isKiller = LocalPlayer.Team and LocalPlayer.Team.Name == "Killer"
            if isKiller then
                return nil
            end
        end
        
        -- [ANTI VAULT LOGIC - SURVIVOR]
        if PlayerMods.AntiVault and self.Name == "VaultEvent" then
            return nil
        end
    end
    
    -- [UPGRADED ToF LOGIC]
    if _tofDeferred then
        return oldNamecall(self, ...)
    elseif ToFAimConfig.Enabled and ToFFireRemote and self == ToFFireRemote and method == "FireServer" and not checkcaller() then

        if typeof(args[1]) == "Instance" and typeof(args[2]) == "Vector3" then
            local myChar = LocalPlayer.Character
            local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

            if myRoot then
                local bestPart, bestDist = nil, ToFAimConfig.Range
                
                -- Target Selection: SCP
                if ToFAimConfig.TargetMode == "SCP" then
                    for obj in pairs(ESPCache.SCP) do
                        if obj and obj.Parent then
                            local part
                            if obj:IsA("Model") then 
                                part = obj:FindFirstChild(ToFAimConfig.AimPart) or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                            elseif obj:IsA("BasePart") then 
                                part = obj 
                            end
                            
                            if part then
                                local d = (part.Position - myRoot.Position).Magnitude
                                if d <= bestDist then
                                    bestDist = d
                                    bestPart = part
                                end
                            end
                        end
                    end
                else
                    -- Target Selection: Killer / Survivor
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= LocalPlayer and plr.Character and plr.Team then
                            local validTeam = (ToFAimConfig.TargetMode == "Killer" and plr.Team.Name == "Killer") or 
                                              (ToFAimConfig.TargetMode == "Survivor" and plr.Team.Name == "Survivors")
                            
                            if validTeam then
                                local targetPart = plr.Character:FindFirstChild(ToFAimConfig.AimPart)
                                local targetHum  = plr.Character:FindFirstChildOfClass("Humanoid")
                                if targetPart and targetHum and targetHum.Health > 0 then
                                    local d = (targetPart.Position - myRoot.Position).Magnitude
                                    if d <= bestDist then
                                        bestDist = d
                                        bestPart = targetPart
                                    end
                                end
                            end
                        end
                    end
                end

                if bestPart then
                    local gunPart = args[1]
                    local gunPos
                    pcall(function() gunPos = gunPart.Position end)
                    gunPos = gunPos or myRoot.Position

                    local targetCenter = bestPart.Position
                    local targetPos = targetCenter
                    
                    -- Aim Prediction Logic
                    if ToFAimConfig.Predict then
                        local rawVel    = bestPart.AssemblyLinearVelocity
                        local flatVel   = Vector3.new(rawVel.X, 0, rawVel.Z)
                        local travelTime = bestDist / ToFAimConfig.BulletSpeed
                        targetPos = targetCenter + (flatVel * travelTime)
                    end

                    local dir    = targetPos - gunPos
                    local newDir = (dir.Magnitude > 0.01) and dir.Unit or args[2]

                    local camLook      = Camera.CFrame.LookVector
                    local dotCheck     = camLook:Dot(newDir)
                    
                    if dotCheck < ToFAimConfig.DotThreshold then
                        return
                    end

                    _tofDeferred = true
                    task.defer(function()
                        pcall(function()
                            ToFFireRemote:FireServer(args[1], newDir)
                        end)
                        _tofDeferred = false
                    end)
                    return
                end
            end
        end
    end
    return oldNamecall(self, ...)
end)

local function StartLeapBypass()
    Connections.LeapBypass = task.spawn(function()
        local leapFunction, m2Function
        for _, v in pairs(getgc(true)) do
            if type(v) == "function" and islclosure(v) then
                local info = debug.getinfo(v)
                if info.name == "tryActivate" then leapFunction = v end
                if info.name == "playM2Animation" then m2Function = v end
                if leapFunction and m2Function then break end
            end
        end
        if not leapFunction and not m2Function then
            warn("Function tidak ditemukan.") return
        end
        while task.wait(0.1) do
            if not Killer.BypassLeap then break end
            for _, fn in pairs({leapFunction, m2Function}) do
                if fn then
                    for i, val in pairs(debug.getupvalues(fn)) do
                        if type(val) == "boolean" and val == true then
                            debug.setupvalue(fn, i, false)
                        end
                    end
                end
            end
        end
    end)
end

local function StartCooldownBypass()
    if not State.CorruptHandlerFunc then
        for _, v in pairs(getgc(true)) do
            if type(v) == "function" and islclosure(v) then
                local constants = debug.getconstants(v)
                if table.find(constants, "corrupt") and table.find(constants, "Immobile") then
                    State.CorruptHandlerFunc = v
                    break
                end
            end
        end
    end

    if not State.CorruptHandlerFunc then
        warn("Fungsi corruptHandler tidak ditemukan di memori.")
        return
    end
    
    if Connections.CooldownBypass then 
        Connections.CooldownBypass:Disconnect() 
    end
    
    Connections.CooldownBypass = RunService.Heartbeat:Connect(function()
        if not Killer.BypassCooldown then return end
        if State.CorruptHandlerFunc then
            local upvalues = debug.getupvalues(State.CorruptHandlerFunc)
            for idx, val in pairs(upvalues) do
                if type(val) == "boolean" then
                    if val == false then
                        debug.setupvalue(State.CorruptHandlerFunc, idx, true)
                    end
                end
            end
        end
    end)
end

local function StopCooldownBypass()
    if Connections.CooldownBypass then
        Connections.CooldownBypass:Disconnect()
        Connections.CooldownBypass = nil
    end
end

local function GetNearestKiller()
    local root = getRoot()
    if not root then return nil, math.huge end
    local closest, shortest = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Team and plr.Team.Name == "Killer" and plr.Character then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local dist = (hrp.Position - root.Position).Magnitude
                if dist < shortest then shortest = dist; closest = hrp end
            end
        end
    end
    return closest, shortest
end

local function GetFarthestGeneratorPoint(killerRoot)
    if not killerRoot then return nil end
    local bestPoint, farthestDistance = nil, 0
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and string.match(obj.Name, "^GeneratorPoint%d+$") then
            local dist = (obj.Position - killerRoot.Position).Magnitude
            if dist > farthestDistance then farthestDistance = dist; bestPoint = obj end
        end
    end
    return bestPoint
end

local function pressRightClick()
    VirtualInputManager:SendMouseButtonEvent(0, 0, 1, true, game, 0)
    task.wait()
    VirtualInputManager:SendMouseButtonEvent(0, 0, 1, false, game, 0)
end

local function GetParryButton()
    local current = PlayerGui
    for segment in string.gmatch("Survivor-mob.Controls.Gui-mob", "[^%.]+") do
        current = current and current:FindFirstChild(segment)
    end
    return current
end

local function GetAttackButtonForParry()
    for _, path in ipairs(AttackPaths) do
        local current = PlayerGui
        for segment in string.gmatch(path, "[^%.]+") do
            current = current and current:FindFirstChild(segment)
        end
        if current and current:IsA("GuiObject") then return current end
    end
    return nil
end

local function GetGunAimButton()
    local current = PlayerGui
    for segment in string.gmatch("Survivor-mob.Controls.Gui-mob", "[^%.]+") do
        current = current and current:FindFirstChild(segment)
    end
    return current
end

local function GetAttackAimButton()
    for _, path in ipairs(AttackPaths) do
        local current = PlayerGui
        for segment in string.gmatch(path, "[^%.]+") do
            current = current and current:FindFirstChild(segment)
        end
        if current and current:IsA("GuiObject") then return current end
    end
    return nil
end

local function pressParryButton()
    if UserInputService.TouchEnabled then
        local btn = GetParryButton()
        if btn and btn:IsA("GuiObject") then
            local pos  = btn.AbsolutePosition
            local size = btn.AbsoluteSize
            local inset = game:GetService("GuiService"):GetGuiInset()
            local x = pos.X + size.X/2 + inset.X
            local y = pos.Y + size.Y/2 + inset.Y
            VirtualInputManager:SendTouchEvent(8823, 0, x, y)
            task.wait(0.01)
            VirtualInputManager:SendTouchEvent(8823, 2, x, y)
        end
    else
        pressRightClick()
    end
end

local function PlayFakeParry()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
    if State.FakeParryTrack then State.FakeParryTrack:Stop(); State.FakeParryTrack = nil end
    local anim = Instance.new("Animation")
    anim.AnimationId = FakeParryAnimations[FakeParry.Animation]
    State.FakeParryTrack = animator:LoadAnimation(anim)
    State.FakeParryTrack.Priority = Enum.AnimationPriority.Action
    State.FakeParryTrack:Play()
end

local function doParry()
    local now = tick()
    if now - State.lastParry < PARRY_DEBOUNCE then return end
    State.lastParry = now
    State.ParryActive = true
    if Moonwalk.Enabled then Moonwalk.Enabled = false end
    pressParryButton()
    task.delay(0.3, function() State.ParryActive = false end)
end

local function isInParryRange(killerChar)
    local myRoot = getRoot()
    if not myRoot or not killerChar then return false end
    local enemyRoot = killerChar:FindFirstChild("HumanoidRootPart")
    if not enemyRoot then return false end
    return (enemyRoot.Position - myRoot.Position).Magnitude <= Auto.ParryDistance
end

local function isFacingTarget(targetChar)
    if not Auto.RequireFacing then return true end
    local myChar = LocalPlayer.Character
    if not myChar then return false end
    local myRoot    = myChar:FindFirstChild("HumanoidRootPart")
    local enemyRoot = targetChar:FindFirstChild("HumanoidRootPart")
    if not myRoot or not enemyRoot then return false end
    local enemyForward  = enemyRoot.CFrame.LookVector
    local directionToMe = (myRoot.Position - enemyRoot.Position).Unit
    local dot = enemyForward:Dot(directionToMe)
    if Auto.FaceSensitivity <= -1 then return true end
    return dot >= Auto.FaceSensitivity
end

local function hookKiller(char)
    if hookedKillers[char] then return end
    hookedKillers[char] = true
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then return end
    animator.AnimationPlayed:Connect(function(track)
        if not Auto.Parry then return end
        local anim = track.Animation
        if not anim then return end
        local id = anim.AnimationId:match("%d+")
        if not id then return end
        if KillerAnims["rbxassetid://" .. id] then
            if not isInParryRange(char) then return end
            if not isFacingTarget(char) then return end
            doParry()
        end
    end)
end

local function isVisible(part)
    RayParams.FilterDescendantsInstances = {LocalPlayer.Character}
    local cam = workspace.CurrentCamera
    local origin = cam.CFrame.Position
    local direction = part.Position - origin
    local result = workspace:Raycast(origin, direction, RayParams)
    if not result then return true end
    return result.Instance:IsDescendantOf(part.Parent)
end

local function getClosestGunTarget()
    local cam = workspace.CurrentCamera
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local closest, shortest = nil, GunAim.FOV

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Team then
            local valid = (GunAim.TargetMode == "Killer" and p.Team.Name == "Killer")
                       or (GunAim.TargetMode == "Survivor" and p.Team.Name == "Survivors")
            if valid then
                local hrp = p.Character:FindFirstChild(GunAim.AimPart)
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                if hrp and hum and hum.Health > 0 then
                    local pos, visible = cam:WorldToViewportPoint(hrp.Position)
                    if visible then
                        local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                        if dist < shortest then
                            if GunAim.VisibilityCheck and not isVisible(hrp) then continue end
                            shortest = dist; closest = hrp
                        end
                    end
                end
            end
        end
    end

    if GunAim.TargetMode == "SCP" then
        for obj in pairs(ESPCache.SCP) do
            if obj and obj.Parent then
                local part
                if obj:IsA("Model") then part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                elseif obj:IsA("BasePart") then part = obj end
                if part then
                    local pos, visible = cam:WorldToViewportPoint(part.Position)
                    if visible then
                        local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                        if dist < shortest then shortest = dist; closest = part end
                    end
                end
            end
        end
    end

    return closest
end

local function getClosestAttackTarget()
    local cam = workspace.CurrentCamera
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local closest, shortest = nil, AttackAim.FOV
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Team and p.Team.Name == "Survivors" and p.Character then
            local hrp = p.Character:FindFirstChild(AttackAim.AimPart)
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local pos, visible = cam:WorldToViewportPoint(hrp.Position)
                if visible then
                    local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if dist < shortest then shortest = dist; closest = hrp end
                end
            end
        end
    end
    return closest
end

local function SpearAimbotCalc(targetPos)
    local root = getRoot()
    if not root then return nil end
    local startPos = root.Position + Vector3.new(0, 2, 0)
    local distance = (targetPos - startPos).Magnitude
    local time     = distance / SpearAim.Speed
    local drop     = 0.5 * SpearAim.Gravity * time * time
    return targetPos + Vector3.new(0, drop, 0)
end

local function getClosestSpearTarget()
    local cam = workspace.CurrentCamera
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local closest, shortest = nil, SpearAim.FOV
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Team and p.Team.Name == "Survivors" and p.Character then
            local hrp = p.Character:FindFirstChild(SpearAim.AimPart)
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local pos, visible = cam:WorldToViewportPoint(hrp.Position)
                if visible then
                    local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if dist < shortest then shortest = dist; closest = hrp end
                end
            end
        end
    end
    return closest
end

local function startGunAim()
    if Connections.GunAim then return end
    Connections.GunAim = RunService.RenderStepped:Connect(function()
        if not GunAim.Enabled then GunAim.Target = nil; return end
        if not GunAim.Holding then GunAim.Target = nil; return end
        local cam    = workspace.CurrentCamera
        local target = getClosestGunTarget()
        if not target then return end
        local pos = target.Position
        if GunAim.Predict then pos = pos + (target.AssemblyLinearVelocity * GunAim.PredictStrength) end
        cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, pos), GunAim.Strength)
    end)
end

local function startAttackAim()
    if Connections.AttackAim then return end
    Connections.AttackAim = RunService.RenderStepped:Connect(function()
        if not AttackAim.Enabled then return end
        if not AttackAim.Holding then return end
        local cam = workspace.CurrentCamera
        if not cam then return end
        if State.AttackAimMode == "Spear" then
            local target = getClosestSpearTarget()
            if not target then return end
            local aimPos = SpearAimbotCalc(target.Position)
            if not aimPos then return end
            cam.CFrame = CFrame.new(cam.CFrame.Position, aimPos)
        else
            local target = getClosestAttackTarget()
            if not target then return end
            local pos = target.Position
            if AttackAim.Predict then pos = pos + (target.AssemblyLinearVelocity * AttackAim.PredictStrength) end
            cam.CFrame = CFrame.new(cam.CFrame.Position, pos)
        end
    end)
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        GunAim.Holding = true; AttackAim.Holding = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        GunAim.Holding = false; AttackAim.Holding = false
    end
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if FakeParry.Enabled and input.KeyCode == FakeParry.Keybind then
        PlayFakeParry()
    end
end)

task.spawn(function()
    while true do
        task.wait(1)
        local btn = GetGunAimButton()
        if not btn then State.CurrentGunButton = nil; continue end
        if btn ~= State.CurrentGunButton then
            State.CurrentGunButton = btn
            if State.GunAimButtonConn then State.GunAimButtonConn:Disconnect(); State.GunAimButtonConn = nil end
            btn.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch
                or input.UserInputType == Enum.UserInputType.MouseButton2 then
                    GunAim.Holding = true
                end
            end)
            btn.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch
                or input.UserInputType == Enum.UserInputType.MouseButton2 then
                    GunAim.Holding = false
                end
            end)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(1)
        local btn = GetAttackAimButton()
        if btn and btn ~= State.CurrentAttackButton then
            State.CurrentAttackButton = btn
            btn.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch then AttackAim.Holding = true end
            end)
            btn.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch then AttackAim.Holding = false end
            end)
        end
    end
end)

-- MOONWALK
local function startMoonwalk()
    if Connections.Moonwalk then Connections.Moonwalk:Disconnect(); Connections.Moonwalk = nil end
    Connections.Moonwalk = RunService.RenderStepped:Connect(function()
        if not Moonwalk.Enabled or State.ParryActive or isDowned() then return end
        local char = LocalPlayer.Character
        if not char or not char.Parent then return end
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local cam = workspace.CurrentCamera
        if not humanoid or not hrp or not cam then return end
        if Moonwalk.UseSlow and humanoid.WalkSpeed ~= Moonwalk.SlowSpeed then
            humanoid.WalkSpeed = Moonwalk.SlowSpeed
        end
        local look = cam.CFrame.LookVector
        local flatLook = Vector3.new(look.X, 0, look.Z)
        if flatLook.Magnitude > 0 then
            flatLook = flatLook.Unit
            local baseCF = CFrame.new(hrp.Position, hrp.Position + flatLook)
            local angle  = math.sin(tick() * Moonwalk.SpamSpeed) * Moonwalk.Intensity
            hrp.CFrame   = baseCF * CFrame.Angles(0, math.rad(angle), 0)
            humanoid:Move(Vector3.new(0, 0, 1), true)
        end
    end)
end

local function createMoonwalkButton()
    if not PlayerGui or not PlayerGui.Parent then return end
    if State.MoonwalkButton then State.MoonwalkButton:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name = "MoonwalkGui"; gui.ResetOnSpawn = false; gui.Parent = PlayerGui
    local btn = Instance.new("ImageButton")
    btn.Size = UDim2.new(0, 53, 0, 53)
    btn.Position = UDim2.new(0.67, 0, 0.77, 0)
    btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    btn.BackgroundTransparency = 0.9
    btn.Image = "rbxassetid://93349170559446"
    btn.ImageTransparency = 0.1
    btn.Parent = gui
    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(1,0); corner.Parent = btn
    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Thickness = 1.2
    stroke.Color = Color3.fromRGB(255,255,255)
    stroke.Transparency = 0.8
    stroke.Parent = btn
    btn.MouseButton1Click:Connect(function()
        Moonwalk.Enabled = not Moonwalk.Enabled
        local char = LocalPlayer.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if Moonwalk.Enabled then
            stroke.Color = Color3.fromRGB(170, 0, 255)
            if not Connections.Moonwalk then startMoonwalk() end
        else
            stroke.Color = Color3.fromRGB(255, 255, 255)
            if hum then
                hum.WalkSpeed = Movement.WalkSpeedEnabled and Movement.WalkSpeedValue or 16
            end
        end
    end)
    State.MoonwalkButton = gui
end

local function removeMoonwalkButton()
    if State.MoonwalkButton then State.MoonwalkButton:Destroy(); State.MoonwalkButton = nil end
end

local function CreateFakeParryButton()
    if State.FakeParryButton then State.FakeParryButton:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name = "FakeParryGui"; gui.ResetOnSpawn = false; gui.Parent = PlayerGui
    local btn = Instance.new("ImageButton")
    btn.Size = UDim2.new(0, 50, 0, 50)
    btn.Position = UDim2.new(0.65, 0, 0.60, 0)
    btn.BackgroundColor3 = Color3.fromRGB(255,255,255)
    btn.BackgroundTransparency = 0.9
    btn.Image = "rbxassetid://73705354917255"
    btn.ImageTransparency = 0.1
    btn.Parent = gui
    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(1,0); corner.Parent = btn
    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Thickness = 1.2
    stroke.Color = Color3.fromRGB(255,255,255)
    stroke.Transparency = 0.8
    stroke.Parent = btn
    btn.MouseButton1Click:Connect(function()
        if FakeParry.Enabled then PlayFakeParry() end
    end)
    State.FakeParryButton = gui
end

local function RemoveFakeParryButton()
    if State.FakeParryButton then State.FakeParryButton:Destroy(); State.FakeParryButton = nil end
end

-- AUTO SKILL CHECK
local function pressSpace()
    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
    task.wait()
    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
end

local function GetActionTarget()
    local current = PlayerGui
    for segment in string.gmatch(ActionPath, "[^%.]+") do
        current = current and current:FindFirstChild(segment)
    end
    return current
end

local function TriggerMobileButton()
    local b = GetActionTarget()
    if b and b:IsA("GuiObject") then
        local p, s = b.AbsolutePosition, b.AbsoluteSize
        local i = game:GetService("GuiService"):GetGuiInset()
        local cx, cy = p.X + (s.X/2) + i.X, p.Y + (s.Y/2) + i.Y
        pcall(function()
            VirtualInputManager:SendTouchEvent(TouchID, 0, cx, cy)
            task.wait(0.01)
            VirtualInputManager:SendTouchEvent(TouchID, 2, cx, cy)
        end)
    end
end

-- AUTO SKILL CHECK
local function startSkillCheck()
    if Connections.SkillHeartbeat then Connections.SkillHeartbeat:Disconnect() end
    Connections.SkillHeartbeat = RunService.RenderStepped:Connect(function()
        if not Auto.SkillCheck or State.busy then return end
        
        local prompt = PlayerGui:FindFirstChild("SkillCheckPromptGui")
        if not prompt then return end
        
        local check = prompt:FindFirstChild("Check")
        if not check or not check.Visible then return end
        
        local line = check:FindFirstChild("Line")
        local goal = check:FindFirstChild("Goal")
        if not line or not goal then return end

        if Auto.SkillCheckMode == "Instant" then
            -- [UPGRADE INJECTED] Memaksa garis (line) masuk ke zona "Great Skill Check" yang presisi
            line.Rotation = goal.Rotation + 109
            
            -- Karena sekarang posisinya sudah sejajar sempurna, kita langsung memicu aksi
            State.busy = true
            task.spawn(function()
                if UserInputService.TouchEnabled then 
                    TriggerMobileButton()
                else 
                    pressSpace() 
                end
                
                -- Menambahkan task.wait yang sedikit lebih lama untuk mencegah remote dipicu berkali-kali
                task.wait(0.2) 
                State.busy = false
            end)
        else
            -- [LEGIT MODE] Original Logic
            local lr = line.Rotation % 360
            local gr = goal.Rotation % 360
            local startRange = (gr + 102) % 360
            local endRange   = (gr + 116) % 360
            local success = (startRange > endRange and (lr >= startRange or lr <= endRange))
                         or (lr >= startRange and lr <= endRange)
                         
            if success then
                State.busy = true
                task.spawn(function()
                    if UserInputService.TouchEnabled then TriggerMobileButton()
                    else pressSpace() end
                    task.wait(0.05)
                    State.busy = false
                end)
            end
        end
    end)
end



-- AUTO STALK
local function getClosestSurvivorForStalk()
    local root = getRoot()
    if not root then return nil end
    local closest, shortest = nil, math.huge
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.Health > 30 then
                local dist = (hrp.Position - root.Position).Magnitude
                if dist <= AutoStalk.StalkRange and dist < shortest then
                    shortest = dist; closest = plr
                end
            end
        end
    end
    return closest
end

local function startAutoStalk()
    if Connections.Stalk then return end
    Connections.Stalk = RunService.Heartbeat:Connect(function()
        if not AutoStalk.Enabled then return end
        local target = getClosestSurvivorForStalk()
        if not target or not target.Character then return end
        local stalkEvent = ReplicatedStorage:FindFirstChild("Remotes", true)
            and ReplicatedStorage.Remotes:FindFirstChild("Killers", true)
            and ReplicatedStorage.Remotes.Killers:FindFirstChild("Stalker", true)
            and ReplicatedStorage.Remotes.Killers.Stalker:FindFirstChild("StartStalking")
        if stalkEvent then pcall(function() stalkEvent:FireServer(target) end) end
    end)
end

local function stopAutoStalk()
    if Connections.Stalk then Connections.Stalk:Disconnect(); Connections.Stalk = nil end
end

-- AUTO FLEE
task.spawn(function()
    while task.wait(0.2) do
        if not AutoFlee.Enabled then continue end
        local root = getRoot()
        if not root then continue end
        local killerRoot, distance = GetNearestKiller()
        if killerRoot and distance <= AutoFlee.DetectDistance
        and tick() - State.LastFlee > AutoFlee.Cooldown then
            local point = GetFarthestGeneratorPoint(killerRoot)
            if point then
                State.LastFlee = tick()
                root.CFrame = point.CFrame + Vector3.new(0, 5, 0)
            end
        end
    end
end)

local function GetNearestAliveSurvivor()
    local root = getRoot()
    if not root then return nil end
    local closest, shortest = nil, math.huge
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.Health > 30 then
                local d = (hrp.Position - root.Position).Magnitude
                if d < shortest then shortest = d; closest = plr.Character end
            end
        end
    end
    return closest
end

local function applyUnlimitedZoom()
    if CameraZoom.UnlimitedZoom then
        LocalPlayer.CameraMaxZoomDistance = CameraZoom.MaxDistance
        LocalPlayer.CameraMinZoomDistance = CameraZoom.MinDistance
    else
        LocalPlayer.CameraMaxZoomDistance = 128
        LocalPlayer.CameraMinZoomDistance = 0.5
    end
end

local function applyCameraFOV()
    local cam = workspace.CurrentCamera
    if not cam then return end
    cam.FieldOfView = CameraZoom.FOVEnabled and CameraZoom.FOV or CameraZoom.DefaultFOV
end

-- KORLESS 
local KorlessMorph = {
    Enabled = false
}

local function ApplyKorless()
    local plr = game.Players.LocalPlayer

    local function Morph()
        repeat task.wait()
        until plr.Character
            and plr.Character:FindFirstChild("HumanoidRootPart")
            and plr.Character:FindFirstChild("Right Leg")

        task.wait(0.1)
        local char = plr.Character

        pcall(function()
            char.Head.Transparency = 1

            local face = char.Head:FindFirstChild("face")
            if face then
                face:Destroy()
            end

            char["Right Leg"].Transparency = 1

            local mesh = Instance.new("MeshPart")
            mesh.Name = "KorlessHead"
            mesh.Size = Vector3.new(1.5,1.5,1.5)
            mesh.CanCollide = false
            mesh.MeshId = "rbxassetid://902942096"
            mesh.TextureID = "rbxassetid://902843398"
            mesh.CFrame = char["Right Leg"].CFrame * CFrame.new(0,0.5,0)
            mesh.Parent = char

            local weld = Instance.new("WeldConstraint")
            weld.Part0 = char["Right Leg"]
            weld.Part1 = mesh
            weld.Parent = mesh
        end)
    end

    Morph()

    if KorlessMorph.Connection then
        KorlessMorph.Connection:Disconnect()
    end

    KorlessMorph.Connection = plr.CharacterAdded:Connect(function()
        task.wait(1)
        Morph()
    end)
end

local TextChatService = game:GetService("TextChatService")

TextChatService.OnIncomingMessage = function(message)
    local props = Instance.new("TextChatMessageProperties")

    if FakeTag.Enabled and message.TextSource then
        if message.TextSource.UserId == Players.LocalPlayer.UserId then
            props.PrefixText = string.format(
                "<font color=\"%s\"><b>%s</b></font> %s",
                FakeTag.Color,
                FakeTag.Text,
                message.PrefixText
            )
        end
    end

    return props
end

local function teleportToFinishLine()
    local root = getRoot()
    if not root then return end
    local found = nil
    for _, obj in ipairs(workspace:GetDescendants()) do
        if string.lower(obj.Name) == "fininshline" and obj:IsA("BasePart") then
            found = obj; break
        end
    end
    if not found then warn("fininshline not found"); return end
    root.CFrame = found.CFrame + Vector3.new(0, 5, 0)
end

-- THIRD PERSON SYSTEM
local function UpdateThirdPerson()
    local cam = workspace.CurrentCamera
    if not cam then return end
    
    local isKiller = LocalPlayer.Team and LocalPlayer.Team.Name == "Killer"
    local shouldBeActive = Killer.ThirdPerson and isKiller
    
    if shouldBeActive then
        if not Killer.ThirdPersonWasActive then 
            Killer.OriginalCameraType = cam.CameraType 
        end
        cam.CameraType = Enum.CameraType.Custom
        local char     = LocalPlayer.Character
        local hum      = char and char:FindFirstChildOfClass("Humanoid")
        
        if hum then hum.CameraOffset = Vector3.new(2, 1, 8) end
        Killer.ThirdPersonWasActive = true
    elseif Killer.ThirdPersonWasActive then
        if Killer.OriginalCameraType then
            cam.CameraType = Killer.OriginalCameraType
            Killer.OriginalCameraType = nil
        end
        local char = LocalPlayer.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        
        if hum then hum.CameraOffset = Vector3.new(0, 0, 0) end
        Killer.ThirdPersonWasActive = false
    end
end

-- VISUAL
local function applyVisual(force)
    if force or LastVisualState.Fullbright ~= Visual.Fullbright then
        LastVisualState.Fullbright = Visual.Fullbright
        if Visual.Fullbright then
            Lighting.Brightness = 2; Lighting.ClockTime = 14
            Lighting.Ambient = Color3.new(1,1,1); Lighting.OutdoorAmbient = Color3.new(1,1,1)
        else
            Lighting.Brightness = OriginalLighting.Brightness
            Lighting.ClockTime  = OriginalLighting.ClockTime
            Lighting.Ambient    = OriginalLighting.Ambient
            Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
        end
    end

    if force or LastVisualState.NoShadow ~= Visual.NoShadow then
        LastVisualState.NoShadow = Visual.NoShadow
        Lighting.GlobalShadows = not Visual.NoShadow
    end

    local ambientChanged = LastVisualState.Ambient ~= Visual.Ambient
        or LastVisualState.AmbientColor ~= Visual.AmbientColor
        or LastVisualState.Brightness   ~= Visual.Brightness
        or LastVisualState.ClockTime    ~= Visual.ClockTime

    if force or ambientChanged then
        LastVisualState.Ambient      = Visual.Ambient
        LastVisualState.AmbientColor = Visual.AmbientColor
        LastVisualState.Brightness   = Visual.Brightness
        LastVisualState.ClockTime    = Visual.ClockTime
        if Visual.Ambient then
            Lighting.Ambient        = Visual.AmbientColor
            Lighting.OutdoorAmbient = Visual.AmbientColor
            Lighting.Brightness     = Visual.Brightness
            Lighting.ClockTime      = Visual.ClockTime
        elseif not Visual.Fullbright then
            Lighting.Brightness     = OriginalLighting.Brightness
            Lighting.ClockTime      = OriginalLighting.ClockTime
            Lighting.Ambient        = OriginalLighting.Ambient
            Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
        end
    end
end

local function applyOptimization(force)
    if force or LastOptimizationState.LowGraphics ~= Visual.LowGraphics then
        LastOptimizationState.LowGraphics = Visual.LowGraphics
        pcall(function()
            settings().Rendering.QualityLevel = Visual.LowGraphics
                and Enum.QualityLevel.Level01
                or  Enum.QualityLevel.Automatic
        end)
    end
    if force or LastOptimizationState.CleanSky ~= Visual.CleanSky then
        LastOptimizationState.CleanSky = Visual.CleanSky
        if Visual.CleanSky then
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("Sky") then v:Destroy() end
            end
        end
    end
end

local function applyNoScreenEffects()
    if Visual.NoScreenEffects then
        for _, v in pairs(Lighting:GetChildren()) do
            for _, t in pairs(ScreenEffectTypes) do
                if v:IsA(t) then DisabledEffects[v] = v.Enabled; v.Enabled = false end
            end
        end
    else
        for obj, s in pairs(DisabledEffects) do
            if obj and obj.Parent then obj.Enabled = s end
        end
        DisabledEffects = {}
    end
end

Lighting.ChildAdded:Connect(function(v)
    if not Visual.NoScreenEffects then return end
    task.wait()
    for _, t in pairs(ScreenEffectTypes) do
        if v:IsA(t) then DisabledEffects[v] = v.Enabled; v.Enabled = false end
    end
end)

-- CROSSHAIR
local function clearCrosshair()
    for _, v in pairs(CrosshairDrawings) do if v.Remove then v:Remove() end end
    CrosshairDrawings = {}
end

local function drawCrosshair()
    if not Crosshair.Enabled then
        for _, v in pairs(CrosshairDrawings) do if v then v.Visible = false end end
        return
    end
    if State.LastCrosshairStyle ~= Crosshair.Style then
        clearCrosshair(); State.created = false
        State.LastCrosshairStyle = Crosshair.Style
    end
    local cam = workspace.CurrentCamera
    local center = Vector2.new(
        cam.ViewportSize.X / 2 + Crosshair.OffsetX,
        cam.ViewportSize.Y / 2 + Crosshair.OffsetY
    )
    if not State.created then
        State.created = true
        if Crosshair.Style == "Plus" then
            for i = 1, 4 do
                local line = Drawing.new("Line"); line.Visible = true
                table.insert(CrosshairDrawings, line)
            end
        elseif Crosshair.Style == "Dot" then
            local dot = Drawing.new("Circle"); dot.Filled = true; dot.Visible = true
            table.insert(CrosshairDrawings, dot)
        elseif Crosshair.Style == "Circle" then
            local circle = Drawing.new("Circle"); circle.Filled = false; circle.Visible = true
            table.insert(CrosshairDrawings, circle)
        end
    end
    if Crosshair.Style == "Plus" then
        for _, line in pairs(CrosshairDrawings) do line.Color = Crosshair.Color; line.Thickness = Crosshair.Thickness end
        CrosshairDrawings[1].From = center + Vector2.new(-Crosshair.Size, 0); CrosshairDrawings[1].To = center + Vector2.new(-2, 0)
        CrosshairDrawings[2].From = center + Vector2.new(Crosshair.Size, 0); CrosshairDrawings[2].To = center + Vector2.new(2, 0)
        CrosshairDrawings[3].From = center + Vector2.new(0, -Crosshair.Size); CrosshairDrawings[3].To = center + Vector2.new(0, -2)
        CrosshairDrawings[4].From = center + Vector2.new(0, Crosshair.Size); CrosshairDrawings[4].To = center + Vector2.new(0, 2)
    elseif Crosshair.Style == "Dot" then
        local dot = CrosshairDrawings[1]
        dot.Position = center; dot.Radius = Crosshair.Size / 2; dot.Color = Crosshair.Color
    elseif Crosshair.Style == "Circle" then
        local circle = CrosshairDrawings[1]
        circle.Position = center; circle.Radius = Crosshair.Size
        circle.Color = Crosshair.Color; circle.Thickness = Crosshair.Thickness
    end
end

local function updateParryCircle()
    local root = getRoot()
    if not ParryRangeVisual.Enabled or not root then
        if State.ParryCircle then State.ParryCircle:Destroy(); State.ParryCircle = nil end
        return
    end
    if not State.ParryCircle then
        State.ParryCircle = Instance.new("Part")
        State.ParryCircle.Shape = Enum.PartType.Cylinder
        State.ParryCircle.Anchored = true
        State.ParryCircle.CanCollide = false
        State.ParryCircle.Material = Enum.Material.Neon
        State.ParryCircle.Name = "ParryRangeCircle"
        State.ParryCircle.Parent = workspace
    end
    
    local size    = Auto.ParryDistance * 2
    local yOffset = root.Size.Y / 2 + 1.5
    State.ParryCircle.Size  = Vector3.new(0.2, size, size)
    State.ParryCircle.CFrame = CFrame.new(root.Position - Vector3.new(0, yOffset, 0)) * CFrame.Angles(0, 0, math.rad(90))
    State.ParryCircle.Color  = ParryRangeVisual.Color
    State.ParryCircle.Transparency = ParryRangeVisual.Transparency
end

-- EMOTE
local function playEmote(name)
    pcall(function() EmoteRemote:FireServer(name) end)
end

local function createEmoteButton()
    if EmoteButton.GuiInstance then EmoteButton.GuiInstance:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name = "EmoteButtonGui"; gui.ResetOnSpawn = false; gui.Parent = PlayerGui
    local btn = Instance.new("ImageButton")
    btn.Size = UDim2.new(0,50,0,50); btn.Position = UDim2.new(0.55,0,0.75,0)
    btn.BackgroundColor3 = Color3.fromRGB(255,255,255); btn.BackgroundTransparency = 0.9
    btn.Image = "rbxassetid://93349170559446"; btn.ImageTransparency = 0.1; btn.Parent = gui
    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(1,0); corner.Parent = btn
    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Thickness = 1.2; stroke.Color = Color3.fromRGB(255,255,255); stroke.Transparency = 0.8; stroke.Parent = btn
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0,80,0,20); label.Position = UDim2.new(0.5,-40,-0.6,0)
    label.BackgroundTransparency = 1; label.Text = Emote.Selected
    label.TextColor3 = Color3.fromRGB(255,255,255); label.TextStrokeTransparency = 0.5
    label.Font = Enum.Font.GothamBold; label.TextSize = 11; label.Parent = btn
    btn.MouseButton1Click:Connect(function()
        playEmote(Emote.Selected)
        stroke.Color = Color3.fromRGB(90,120,210)
        task.delay(0.3, function() stroke.Color = Color3.fromRGB(255,255,255) end)
    end)
    EmoteButton.GuiInstance = gui
    EmoteButton.LabelRef    = label
end

local function removeEmoteButton()
    if EmoteButton.GuiInstance then EmoteButton.GuiInstance:Destroy(); EmoteButton.GuiInstance = nil; EmoteButton.LabelRef = nil end
end

-- FAST VAULT
local function normalizeId(id)
    local num = tostring(id):match("%d+")
    return num and ("rbxassetid://" .. num)
end

local function hookVault(char)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then return end
    animator.AnimationPlayed:Connect(function(track)
        if not FastVault.Enabled then return end
        local anim = track.Animation
        if not anim or not anim.AnimationId then return end
        local id = normalizeId(anim.AnimationId)
        if not id then return end
        local replaceId = FastVault.ReplaceMap[id]
        if not replaceId then return end
        if VaultTracks[track] then return end
        VaultTracks[track] = true
        track:Stop()
        local newAnim = Instance.new("Animation"); newAnim.AnimationId = replaceId
        local newTrack = animator:LoadAnimation(newAnim)
        newTrack.Priority = Enum.AnimationPriority.Action
        newTrack:Play(); newTrack:AdjustSpeed(FastVault.Speed)
        newTrack.Stopped:Connect(function() VaultTracks[track] = nil end)
    end)
end

-- AUTO DROP PALLET LOGIC
local function HandleAutoPallet()
    if not Auto.PalletDrop then return end
    
    local plr = Players.LocalPlayer
    if not (plr.Team and plr.Team.Name == "Survivors") then return end

    local now = tick()
    if now - Timers.lastPalletScan < 0.2 then return end
    Timers.lastPalletScan = now

    if now - Timers.lastPalletDrop < 2.5 then return end

    local root = getRoot()
    if not root then return end
    local hum = plr.Character:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end

    local killerRoot, killerDist = GetNearestKiller()
    if not killerRoot or killerDist > Auto.PalletDropDist then return end

    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local palletFold = remotes and remotes:FindFirstChild("Pallet")
    local dropEvent = palletFold and palletFold:FindFirstChild("PalletDropEvent")
    if not dropEvent then return end

    local bestPallet = nil
    local bestDist = 8 

    local function findPalletPointSlide(model)
        local slide = model:FindFirstChild("PalletPointSlide")
        if slide then return slide end
        for _, child in ipairs(model:GetDescendants()) do
            if child.Name == "PalletPointSlide" then return child end
        end
        return model:FindFirstChild("PalletPoint")
    end

    for pal, _ in pairs(ESPCache.Pallets) do
        if not pal or State.UsedPallets[pal] then continue end

        local refPart = pal:FindFirstChild("PalletPoint") or pal:FindFirstChild("PalletPointSlide")
        if not refPart then continue end

        local ok, pos = pcall(function() return refPart.Position end)
        if not ok or not pos then continue end

        local d = (root.Position - pos).Magnitude
        if d < bestDist then
            bestDist = d
            bestPallet = pal
        end
    end

    if bestPallet then
        local fireTarget = findPalletPointSlide(bestPallet)
        if fireTarget then
            pcall(function() dropEvent:FireServer(fireTarget) end)
            State.UsedPallets[bestPallet] = true
            Timers.lastPalletDrop = now
        end
    end
end

-- BLOCK ALL VAULT LOGIC (ENTITY BLOCKER)
local function HandleBlockVaults()
    if not Killer.BlockVaults then return end
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local vaultEvent = remotes and remotes:FindFirstChild("Window") and remotes.Window:FindFirstChild("VaultEvent")
    if not vaultEvent then return end

    local map = workspace:FindFirstChild("Map")
    local vaultsFolder = map and map:FindFirstChild("Vaults")
    
    if vaultsFolder then
        -- Jika map dan Vaults Folder ditemukan
        for _, vault in ipairs(vaultsFolder:GetChildren()) do
            for _, part in ipairs(vault:GetChildren()) do
                if part:IsA("BasePart") then
                    pcall(function() vaultEvent:FireServer(part, true) end)
                end
            end
        end
    else
        -- Jika struktur map berbeda, fallback menggunakan data ESP Cache
        for window in pairs(ESPCache.Windows) do
            if window and window.Parent then
                for _, child in ipairs(window:GetDescendants()) do
                    if child:IsA("BasePart") then
                        pcall(function() vaultEvent:FireServer(child, true) end)
                    end
                end
            end
        end
    end
end

-- ================= AUTO GENBOOST LOGIC =================
local CollectionService = game:GetService("CollectionService")
local PerksFolder = Remotes:FindFirstChild("Perks")
local PerfPlanningRemote = PerksFolder and PerksFolder:FindFirstChild("perfectionistplanning")
local GeneratorFolder = Remotes:FindFirstChild("Generator")
local RepairAnimRemote = GeneratorFolder and GeneratorFolder:FindFirstChild("RepairAnim")

if RepairAnimRemote then
    RepairAnimRemote.OnClientEvent:Connect(function(_, isRepairing, targetPart)
        if not GenBoostConfig.Enabled then return end
        if not PerfPlanningRemote then return end
        
        if isRepairing and targetPart and targetPart.Parent then
            -- 1. Langsung aplikasikan boost "fast" secara paksa
            pcall(function()
                PerfPlanningRemote:FireServer("applyBoost", "fast")
            end)
            
            -- 2. Broadcast efek highlight kuning ke SEMUA generator di map
            -- Menggunakan cooldown 55 detik sesuai script aslinya
            if tick() > GenBoostConfig.LastBroadcast then
                GenBoostConfig.LastBroadcast = tick() + 55
                local allGens = {}
                
                -- Kumpulkan seluruh generator, bukan hanya 3 yang terdekat
                for _, gen in ipairs(CollectionService:GetTagged("Generator")) do
                    if gen:IsDescendantOf(workspace) then
                        local genModel = (gen:IsA("Model") and gen) or gen.Parent
                        table.insert(allGens, genModel)
                    end
                end
                
                pcall(function()
                    PerfPlanningRemote:FireServer("broadcast", allGens)
                end)
            end
        else
            -- 3. Hapus boost ketika berhenti memperbaiki
            pcall(function()
                PerfPlanningRemote:FireServer("clearBoost")
            end)
        end
    end)
end

-- Keamanan ekstra: Clear boost saat karakter mati / reset
LocalPlayer.CharacterRemoving:Connect(function()
    if GenBoostConfig.Enabled and PerfPlanningRemote then
        pcall(function() PerfPlanningRemote:FireServer("clearBoost") end)
    end
end)

-- CHARACTER EVENTS
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.8)
    applyJumpPower()
    applyWalkSpeed()
end)

LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.8)
    if Movement.NoClip then task.wait(0.3); toggleNoClip(true) end
end)

LocalPlayer.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid"); task.wait(0.5)
    if State.ParryCircle then State.ParryCircle:Destroy(); State.ParryCircle = nil end
end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    GunAim.Target = nil; GunAim.Holding = false
    applyCameraFOV()
end)

LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    applyUnlimitedZoom()
    hookVault(char)
end)

-- MAIN LOOPS
RunService.Heartbeat:Connect(function()
    local now = tick()
    
    HandleAutoPallet() -- Eksekusi Auto Drop Pallet

    -- Menjalankan spam remote Vault untuk block
    if now - Timers.lastVaultBlock >= 1.5 then
        Timers.lastVaultBlock = now
        HandleBlockVaults()
    end

    if now - Timers.lastGodMode >= 0.1 then
        Timers.lastGodMode = now
        applyGodMode()
    end

    if now - Timers.lastKillerUpdate >= 0.05 then
        Timers.lastKillerUpdate = now

        if Killer.KillAll then
            local root = getRoot()
            if root then
                if not State.KillerTarget
                or not State.KillerTarget:FindFirstChild("Humanoid")
                or State.KillerTarget.Humanoid.Health <= 35 then
                    State.KillerTarget = GetNearestAliveSurvivor()
                end
                if State.KillerTarget then
                    local targetHRP = State.KillerTarget:FindFirstChild("HumanoidRootPart")
                    if targetHRP then
                        local velocity = targetHRP.AssemblyLinearVelocity
                        local predict  = velocity * 0.15
                        local targetPos = targetHRP.Position + predict
                        local behind    = targetHRP.CFrame.LookVector * -3
                        root.CFrame = CFrame.new(targetPos + behind, targetPos)
                    end
                    pcall(function() AttackEvent:FireServer(false) end)
                end
            end
        end

        if Movement.WalkSpeedEnabled then
            local char = LocalPlayer.Character
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            if hum then
                if shouldDisableWalkSpeed() then
                    if hum.WalkSpeed == Movement.WalkSpeedValue then
                        hum.WalkSpeed = Movement.OriginalWalkSpeed
                    end
                else
                    if hum.WalkSpeed ~= Movement.WalkSpeedValue then
                        hum.WalkSpeed = Movement.WalkSpeedValue
                    end
                end
            end
        end
    end
end)

RunService.RenderStepped:Connect(function()
    local root = getRoot()
    if not root then return end
    local now = tick()

    if now - Timers.lastESPUpdate >= 0.05 then
        Timers.lastESPUpdate = now

        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local char = p.Character
                local hum  = char:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local distance = (hrp.Position - root.Position).Magnitude
                        if distance <= ESP.Distance then
                            if ESP.Survivor and p.Team and p.Team.Name == "Survivors" then
                                createESP(char, TeamColors.Survivor)
                            elseif ESP.Killer and p.Team and p.Team.Name == "Killer" then
                                createESP(char, TeamColors.Killer)
                            else
                                removeESP(char)
                            end
                        else
                            removeESP(char)
                        end
                    end
                    createStatusESP(p, char, root)
                else
                    removeESP(char)
                end
            end
        end

        if ESP.Generator then
            for gen in pairs(ESPCache.Generators) do UpdateGenerator(gen) end
        end

        for obj in pairs(ESPCache.Windows) do UpdateMapESP(obj, root) end
        for obj in pairs(ESPCache.Pallets) do UpdateMapESP(obj, root) end

        UpdateSCPEsp(root)
        applyVisual()
        applyNoScreenEffects()
        updateParryCircle()
    end

    drawCrosshair()
    UpdateThirdPerson()
end)

RunService.RenderStepped:Connect(function()
    if CameraZoom.FOVEnabled then
        local cam = workspace.CurrentCamera
        if cam and cam.FieldOfView ~= CameraZoom.FOV then
            cam.FieldOfView = CameraZoom.FOV
        end
    end
end)

-- INIT
if LocalPlayer.Character then
    hookVault(LocalPlayer.Character)
    startGunAim()
end

task.spawn(function()
    while true do
        task.wait(0.8)
        if Auto.Parry then
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and p.Team and p.Team.Name == "Killer" then
                    hookKiller(p.Character)
                end
            end
        end
    end
end)

if Moonwalk.ShowButton then createMoonwalkButton() end

-- ================= UI =================
InfoBox:AddLabel("Script: Premium")
InfoBox:AddLabel("Version: 1.0.0")
InfoBox:AddLabel("Game: Violence District")
InfoBox:AddLabel("Dev: •༶Kanzyu༶•")
InfoBox:AddLabel("Join discord for more info")
InfoBox:AddLabel("Discord:")
InfoBox:AddButton("Copy Discord Link", function()
    setclipboard("https://discord.gg/3uuu28XTE")
    Library:Notify({Title = "Discord link copied!", Duration = 3})
end)

CreditsBox:AddLabel("Developer:")
CreditsBox:AddLabel("• Kanzyu_script")
CreditsBox:AddDivider()
CreditsBox:AddLabel("Library:")
CreditsBox:AddLabel("• Obsidian UI")
CreditsBox:AddDivider()
CreditsBox:AddLabel("Support the dev:")
CreditsBox:AddButton("Copy Support Link", function()
    setclipboard("https://saweria.co/kanzyuscrpt")
    Library:Notify({Title = "Thanks for the support!", Duration = 3})
end)

-- ESP UI
local SurvivorESP = ESPBox:AddCheckbox("SurvivorESP", {
    Text = "ESP Survivor", Default = false,
    Callback = function(v) ESP.Survivor = v end
})
SurvivorESP:AddColorPicker("SurvivorESPColor", {
    Default = TeamColors.Survivor, Title = "Survivor Color",
    Callback = function(color) TeamColors.Survivor = color end
})

local KillerESP = ESPBox:AddCheckbox("KillerESP", {
    Text = "ESP Killer", Default = false,
    Callback = function(v) ESP.Killer = v end
})
KillerESP:AddColorPicker("KillerESPColor", {
    Default = TeamColors.Killer, Title = "Killer Color",
    Callback = function(color) TeamColors.Killer = color end
})

local ESPGeneratorToggle = ESPBox:AddCheckbox("ESPGenerator", {
    Text = "Generator", Default = false,
    Callback = function(v) ESP.Generator = v end
})
ESPGeneratorToggle:AddColorPicker("GeneratorColor", {
    Default = GeneratorColor, Title = "Generator Color",
    Callback = function(v) GeneratorColor = v end
})

local ESPSCPToggle = ESPBox:AddCheckbox("ESPSCP", {
    Text = "SCP", Default = false,
    Callback = function(v) ESP.SCP = v end
})
ESPSCPToggle:AddColorPicker("SCPColor", {
    Default = SCPColor, Title = "SCP Color",
    Callback = function(v) SCPColor = v end
})

local ESPPalletToggle = ESPBox:AddCheckbox("ESPPallet", {
    Text = "Pallet", Default = false,
    Callback = function(v) ESP.Pallet = v end
})
ESPPalletToggle:AddColorPicker("PalletColor", {
    Default = PalletColor, Title = "Pallet Color",
    Callback = function(v) PalletColor = v end
})

local ESPWindowToggle = ESPBox:AddCheckbox("ESPWindow", {
    Text = "Window", Default = false,
    Callback = function(v) ESP.Window = v end
})
ESPWindowToggle:AddColorPicker("WindowColor", {
    Default = WindowColor, Title = "Window Color",
    Callback = function(v) WindowColor = v end
})

ESPBox:AddSlider("ESPDistance", {
    Text = "ESP Radius", Default = 100, Min = 10, Max = 1000, Rounding = 0,
    Callback = function(v) ESP.Distance = v end
})

ESPStatusBox:AddCheckbox("EnableStatus", {
    Text = "Enable Status ESP", Default = false,
    Callback = function(v) ESPStatus.Enabled = v end
})
ESPStatusBox:AddCheckbox("ShowName", {
    Text = "Show Name", Default = true,
    Callback = function(v) ESPStatus.ShowName = v end
})
ESPStatusBox:AddCheckbox("ShowItemESP", {
    Text = "Show Item", Default = true,
    Callback = function(v) ESPStatus.ShowItem = v end
})
ESPStatusBox:AddCheckbox("ShowDistance", {
    Text = "Show Distance", Default = true,
    Callback = function(v) ESPStatus.ShowDistance = v end
})
ESPStatusBox:AddCheckbox("ShowHealth", {
    Text = "Show Health", Default = false,
    Callback = function(v) ESPStatus.ShowHealth = v end
})
ESPStatusBox:AddSlider("StatusRadius", {
    Text = "Status Radius", Default = 100, Min = 20, Max = 500, Rounding = 0,
    Callback = function(v) ESPStatus.Radius = v end
})

-- CROSSHAIR UI
local CrosshairToggle = CrosshairBox:AddCheckbox("CrosshairEnabled", {
    Text = "Enable Crosshair", Default = false,
    Callback = function(v) Crosshair.Enabled = v end
})
CrosshairToggle:AddColorPicker("CrosshairColor", {
    Default = Color3.fromRGB(255,255,255), Title = "Crosshair Color", Transparency = 0,
    Callback = function(color) Crosshair.Color = color end
})
CrosshairBox:AddDropdown("Style", {
    Values = {"Plus","Dot","Circle"}, Default = 1, Multi = false, Text = "Style",
    Callback = function(v) Crosshair.Style = v end
})
CrosshairBox:AddSlider("CrosshairPosX", {
    Text = "Position X", Default = 0, Min = -100, Max = 100, Rounding = 0,
    Callback = function(v) Crosshair.OffsetX = v end
})
CrosshairBox:AddSlider("CrosshairPosY", {
    Text = "Position Y", Default = 0, Min = -100, Max = 100, Rounding = 0,
    Callback = function(v) Crosshair.OffsetY = v end
})

-- PLAYER UI
AbilityTab:AddCheckbox("Skill", {
    Text = "Auto Skill Check", Default = false,
    Callback = function(v) Auto.SkillCheck = v; if v then startSkillCheck() end end
})
AbilityTab:AddDropdown("SkillCheckModeDropdown", {
    Values = {"Legit", "Instant"}, 
    Default = 1, 
    Multi = false, 
    Text = "Skill Check Mode",
    Callback = function(v) 
        Auto.SkillCheckMode = v 
    end
})
AbilityTab:AddCheckbox("GenBoostToggle", {
    Text = "GenBoost (All Gens)",
    Default = false,
    Tooltip = "perk perfectionis aktif di SEMUA generator tanpa limit.",
    Callback = function(Value)
        GenBoostConfig.Enabled = Value
        if not Value then
            local perksFolder = Remotes:FindFirstChild("Perks")
            local perfRemote = perksFolder and perksFolder:FindFirstChild("perfectionistplanning")
            if perfRemote then
                pcall(function() perfRemote:FireServer("clearBoost") end)
            end
        end
    end
})
AbilityTab:AddCheckbox("AutoPalletDrop", {
    Text = "Auto Drop Pallet", Default = false, Tooltip = "otomatis menjatuhkan pallet",
    Callback = function(v) Auto.PalletDrop = v end
})
AbilityTab:AddSlider("AutoPalletDist", {
    Text = "Auto Pallet Distance", Default = 6, Min = 5, Max = 50, Rounding = 0,
    Callback = function(v) Auto.PalletDropDist = v end
})
AbilityTab:AddCheckbox("AutoFleeKiller", {
    Text = "Auto Flee Killer", Default = false, Tooltip = "otomatis tp menjauh dari killer",
    Callback = function(v) AutoFlee.Enabled = v end
})
AbilityTab:AddCheckbox("AntiFallDamage", {
    Text = "Anti Fall Damage",
    Default = false, Tooltip = "memblokir efek slow ketika jatuh",
    Callback = function(Value)
        PlayerMods.AntiFall = Value
    end
})
AbilityTab:AddCheckbox("GodMode", {
    Text = "Anti KnockDown", Default = false, Tooltip = "memaksa berdiri ketika KnockDown",
    Callback = function(v) PlayerMods.GodMode = v end
})
AbilityTab:AddCheckbox("FastVault", {
    Text = "Fast Vault", Default = false, Tooltip = "percepat animasi lompat",
    Callback = function(v) FastVault.Enabled = v end
})
AbilityTab:AddSlider("VaultSpeed", {
    Text = "Animation Speed", Default = 1.2, Min = 1, Max = 5, Rounding = 1,
    Callback = function(v) FastVault.Speed = v end
})
AbilityTab:AddCheckbox("AntiVault", {
    Text = "Disable Local Vault", 
    Default = false, 
    Tooltip = "Mencegah karaktermu melakukan vault (berguna agar tidak salah tekan saat dikejar)",
    Callback = function(v) PlayerMods.AntiVault = v end
})
AbilityTab:AddCheckbox("MoonwalkButton", {
    Text = "MoonwalkButton", Default = false,
    Callback = function(v)
        Moonwalk.ShowButton = v
        if v then createMoonwalkButton() else removeMoonwalkButton() end
    end
})
AbilityTab:AddLabel("Moonwalk Keybind"):AddKeyPicker("MoonwalkKey", {
    Default = "V", Mode = "Toggle", Text = "Moonwalk (pc)",
    Callback = function(state)
        Moonwalk.Enabled = state
        local char = LocalPlayer.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if state then
            startMoonwalk()
        else
            if Connections.Moonwalk then Connections.Moonwalk:Disconnect(); Connections.Moonwalk = nil end
            if hum then hum.WalkSpeed = Movement.WalkSpeedEnabled and Movement.WalkSpeedValue or Movement.OriginalWalkSpeed end
        end
    end
})
AbilityTab:AddSlider("MoonwalkSpamSpeed", {
    Text = "Spam Speed", Default = Moonwalk.SpamSpeed, Min = 1, Max = 50, Rounding = 0,
    Callback = function(v) Moonwalk.SpamSpeed = v end
})
AbilityTab:AddSlider("MoonwalkIntensity", {
    Text = "Intensity", Default = Moonwalk.Intensity, Min = 1, Max = 50, Rounding = 1,
    Callback = function(v) Moonwalk.Intensity = v end
})
AbilityTab:AddDivider()
AbilityTab:AddButton({Text = "instan escape", Func = function() teleportToFinishLine() end})

KillerTab:AddCheckbox("BlockAllVaults", {
    Text = "Block All Vaults", 
    Default = false, 
    Tooltip = "memicu Entity Blocker (Mencegah Survivor Vault)",
    Callback = function(v) Killer.BlockVaults = v end
})
KillerTab:AddCheckbox("AntiBlindToggle", {
    Text = "Anti Blind (Flashlight)", 
    Default = false,
    Callback = function(v) 
        Killer.AntiBlind = v 
    end
})
KillerTab:AddCheckbox("AutoStalk", {
    Text = "Auto Stalk (myers)", Default = false,
    Callback = function(v)
        AutoStalk.Enabled = v
        if v then startAutoStalk() else stopAutoStalk() end
    end
})
KillerTab:AddCheckbox("BypassCooldown", {
    Text = "Bypass Cooldown(Abyss)", 
    Default = false,
    Callback = function(state)
        Killer.BypassCooldown = state
        if state then
            StartCooldownBypass()
            Library:Notify({Title = "Bypass Cooldown", Description = "Diaktifkan", Duration = 3})
        else
            StopCooldownBypass()
            Library:Notify({Title = "Bypass Cooldown", Description = "Dinonaktifkan", Duration = 3})
        end
    end
})
KillerTab:AddCheckbox("BypassLeapCooldown", {
    Text = "Bypass Cooldown(Hidden)", Default = false,
    Callback = function(v)
        Killer.BypassLeap = v
        if v then StartLeapBypass() end
    end
})
KillerTab:AddCheckbox("KillAll", {
    Text = "Auto Kill All", Default = false,
    Callback = function(v) Killer.KillAll = v end
})
KillerTab:AddCheckbox("AttackAim", {
    Text = "AimLock Attack", Default = false,
    Callback = function(v) AttackAim.Enabled = v; if v then startAttackAim() end end
})
KillerTab:AddDropdown("AttackAimMode", {
    Text = "Aimlock Mode", Values = {"Normal","Spear"}, Default = 1, Multi = false,
    Callback = function(v) State.AttackAimMode = v end
})
KillerTab:AddSlider("SpearGravity", {
    Text = "Spear Gravity", Default = 50, Min = 10, Max = 200, Rounding = 0,
    Callback = function(v) SpearAim.Gravity = v end
})
KillerTab:AddSlider("SpearSpeed", {
    Text = "Spear Speed", Default = 100, Min = 20, Max = 300, Rounding = 0,
    Callback = function(v) SpearAim.Speed = v end
})
KillerTab:AddDivider()
KillerTab:AddDropdown("MaskedPowerSelect", {
    Text = "Select Power", Values = MaskedPowers, Default = 1, Multi = false,
    Callback = function(val) Masked.CurrentPower = val end
})
KillerTab:AddButton("Activate Power", function()
    local Event = ReplicatedStorage:FindFirstChild("Remotes", true)
        and ReplicatedStorage.Remotes:FindFirstChild("Killers", true)
        and ReplicatedStorage.Remotes.Killers:FindFirstChild("Masked", true)
        and ReplicatedStorage.Remotes.Killers.Masked:FindFirstChild("Activatepower")
    if Event then Event:FireServer(Masked.CurrentPower) end
end)
KillerTab:AddButton("Deactivate Power", function()
    local Event = ReplicatedStorage:FindFirstChild("Remotes", true)
        and ReplicatedStorage.Remotes:FindFirstChild("Killers", true)
        and ReplicatedStorage.Remotes.Killers:FindFirstChild("Masked", true)
        and ReplicatedStorage.Remotes.Killers.Masked:FindFirstChild("Deactivatepower")
    if Event then Event:FireServer() end
end)

local AutoParryToggle = ParryBox:AddCheckbox("AutoParry", {
    Text = "Auto Parry", Default = false,
    Callback = function(v) Auto.Parry = v; ParryRangeVisual.Enabled = v end
})
AutoParryToggle:AddColorPicker("ParryRangeColor", {
    Default = Color3.fromRGB(255,80,80), Transparency = 0, Title = "Parry Range Color",
    Callback = function(color)
        ParryRangeVisual.Color = color
        if State.ParryCircle then State.ParryCircle.Color = color end
    end
})
ParryBox:AddCheckbox("ShowParryRange", {
    Text = "Show Parry Range", Default = true,
    Callback = function(v)
        ParryRangeVisual.Enabled = v
        if not v and State.ParryCircle then State.ParryCircle:Destroy(); State.ParryCircle = nil end
    end
})
ParryBox:AddSlider("ParryDistance", {
    Text = "Distance", Default = 15, Min = 5, Max = 20, Rounding = 0,
    Callback = function(v) Auto.ParryDistance = v end
})
ParryBox:AddSlider("FaceSensitivity", {
    Text = "Face Sensitivity Killer", Default = 0.7, Min = -1, Max = 1, Rounding = 2,
    Callback = function(v) Auto.FaceSensitivity = v end
})
local FakeParryToggle = ParryBox:AddToggle("FakeParry", {
    Text = "Enable Fake Parry", Default = false,
    Callback = function(v)
        FakeParry.Enabled = v
        if UserInputService.TouchEnabled then
            if v then CreateFakeParryButton() else RemoveFakeParryButton() end
        end
    end
})
FakeParryToggle:AddKeyPicker("FakeParryKeybind", {
    Default = "G", SyncToggleState = false, Mode = "Toggle", Text = "Fake Parry Key",
    Callback = function()
        if FakeParry.Enabled then PlayFakeParry() end
    end,
    ChangedCallback = function(New) FakeParry.Keybind = New end
})
ParryBox:AddDropdown("FakeParryAnim", {
    Text = "Animation", Values = {"Enten","Stopwatch","Fih","BloodShield"}, Default = 1,
    Callback = function(v) FakeParry.Animation = v end
})

AimlockBox:AddToggle("GunAimEnabled", {
    Text = "Aim Lock", Default = false,
    Callback = function(v) GunAim.Enabled = v end
})
AimlockBox:AddDropdown("GunAimTarget", {
    Values = {"Killer","Survivor","SCP"}, Default = 1, Text = "Target",
    Callback = function(v) GunAim.TargetMode = v end
})
AimlockBox:AddDropdown("GunAimPart", {
    Text = "Aim Part", Values = {"Head","HumanoidRootPart","Torso"}, Default = 2,
    Callback = function(v) GunAim.AimPart = v end
})
AimlockBox:AddSlider("GunAimFOV", {
    Text = "FOV", Default = 250, Min = 50, Max = 1000, Rounding = 0,
    Callback = function(v) GunAim.FOV = v end
})
AimlockBox:AddSlider("GunAimPredict", {
    Text = "Prediction", Default = 0.12, Min = 0, Max = 1, Rounding = 2,
    Callback = function(v) GunAim.PredictStrength = v end
})

ToFBox:AddToggle("ToFAimToggle", {
    Text = "SilentAim ToF", Default = false,
    Callback = function(v) ToFAimConfig.Enabled = v end
})
ToFBox:AddDropdown("ToFAimTarget", {
    Values = {"Killer", "Survivor", "SCP"}, Default = 1, Text = "Target",
    Callback = function(v) ToFAimConfig.TargetMode = v end
})
ToFBox:AddDropdown("ToFAimPart", {
    Values = {"HumanoidRootPart", "Head", "Torso"}, Default = 1, Text = "Aim Part",
    Callback = function(v) ToFAimConfig.AimPart = v end
})
ToFBox:AddToggle("ToFAimPredict", {
    Text = "Aim Prediction", Default = true,
    Callback = function(v) ToFAimConfig.Predict = v end
})
ToFBox:AddSlider("ToFPredictSpeed", {
    Text = "Predict Bullet Speed", Default = 200, Min = 50, Max = 1000, Rounding = 0,
    Callback = function(v) ToFAimConfig.BulletSpeed = v end
})
ToFBox:AddSlider("ToFAimRange", {
    Text = "Aim Range", Default = 90, Min = 10, Max = 300, Rounding = 0,
    Callback = function(v) ToFAimConfig.Range = v end
})
ToFBox:AddSlider("ToFDotThreshold", {
    Text = "Safe FOV (Dot Threshold)", Default = 0.5, Min = -1, Max = 1, Rounding = 2,
    Callback = function(v) ToFAimConfig.DotThreshold = v end
})

-- MOVEMENT UI
MovementBox:AddCheckbox("WalkSpeedToggle", {
    Text = "Walk Speed", Default = false,
    Callback = function(v)
        Movement.WalkSpeedEnabled = v
        if v then 
            applyWalkSpeed()
        else
            local char = LocalPlayer.Character
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            if hum then 
                hum.WalkSpeed = Movement.OriginalWalkSpeed 
            end
        end
    end
})

MovementBox:AddSlider("WalkSpeedSlider", {
    Text = "Walk Speed Value", 
    Default = 1000,
    Min = 16,
    Max = 1000,
    Rounding = 1,
    Callback = function(v) 
        Movement.WalkSpeedValue = v
        if Movement.WalkSpeedEnabled then 
            applyWalkSpeed() 
        end 
    end
})
MovementBox:AddCheckbox("NoClipToggle", {
    Text = "No Clip", Default = false,
    Callback = function(v) toggleNoClip(v) end
})
MovementBox:AddCheckbox("JumpPowerToggle", {
    Text = "Custom Jump Power", Default = false,
    Callback = function(v)
        Movement.JumpPowerEnabled = v
        if v then applyJumpPower()
        else
            local char = LocalPlayer.Character
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum.JumpPower = Movement.OriginalJumpPower end
        end
    end
})
MovementBox:AddSlider("JumpPowerSlider", {
    Text = "Jump Power Value", Default = 50, Min = 0, Max = 300, Rounding = 0,
    Callback = function(v) Movement.JumpPowerValue = v; if Movement.JumpPowerEnabled then applyJumpPower() end end
})

EmoteBox:AddDropdown("SelectEmote", {
    Values = EmoteList, Default = 1, Multi = false, Text = "Select Emote",
    Callback = function(v)
        Emote.Selected = v
        if EmoteButton.LabelRef then EmoteButton.LabelRef.Text = v end
    end
})
EmoteBox:AddButton({Text = "Play Emote", Func = function() playEmote(Emote.Selected) end})
EmoteBox:AddToggle("ShowEmoteButton", {
    Text = "Show Emote Button", Default = false,
    Callback = function(v)
        EmoteButton.Show = v
        if v then createEmoteButton() else removeEmoteButton() end
    end
})
FunBox:AddToggle("FakeTagEnabled", {
    Text = "Enable Fake Tag",
    Default = FakeTag.Enabled,
    Callback = function(Value)
        FakeTag.Enabled = Value
    end
})

FunBox:AddInput("FakeTagText", {
    Default = FakeTag.Text,
    Numeric = false,
    Finished = true,
    Text = "Chat Tag",
    Placeholder = "[Kanzyu_script]",
    Callback = function(Value)
        if Value ~= "" then
            FakeTag.Text = Value
        end
    end
})

MorphAvaBox:AddButton({
    Text = "Apply Korless",
    Callback = function()
        ApplyKorless()
        Library:Notify({
            Title = "Kanzyu_script",
            Description = "Korless Morph Applied",
            Time = 3
        })
    end
})

-- VISUAL UI
VisualBox:AddCheckbox("Fullbright", {
    Text = "Fullbright", Default = false,
    Callback = function(v) Visual.Fullbright = v; applyVisual() end
})
VisualBox:AddCheckbox("NoShadow", {
    Text = "No Shadow", Default = false,
    Callback = function(v) Visual.NoShadow = v end
})
VisualBox:AddCheckbox("LowGraphics", {
    Text = "Low Graphics", Default = false,
    Callback = function(v) Visual.LowGraphics = v; applyOptimization() end
})
VisualBox:AddCheckbox("NoScreenEffects", {
    Text = "No Screen Effects", Default = false,
    Callback = function(v) Visual.NoScreenEffects = v; applyNoScreenEffects() end
})
VisualBox:AddCheckbox("CleanSky", {
    Text = "Clean Sky", Default = false,
    Callback = function(v) Visual.CleanSky = v; applyOptimization() end
})
ZoomBox:AddCheckbox("ThirdPersonToggle", {
    Text = "Third Person View", 
    Default = false,
    Callback = function(v) 
        Killer.ThirdPerson = v 
        if not v then
            UpdateThirdPerson() 
        end
    end
})

ZoomBox:AddToggle("UnlimitedZoom", {
    Text = "Unlimited Zoom Out", Default = false,
    Callback = function(v) CameraZoom.UnlimitedZoom = v; applyUnlimitedZoom() end
})
ZoomBox:AddSlider("MaxZoomDistance", {
    Text = "Max Zoom Distance", Default = 1000, Min = 100, Max = 5000, Rounding = 0,
    Callback = function(v)
        CameraZoom.MaxDistance = v
        if CameraZoom.UnlimitedZoom then applyUnlimitedZoom() end
    end
})
ZoomBox:AddToggle("CustomFOV", {
    Text = "Custom FOV", Default = false,
    Callback = function(v) CameraZoom.FOVEnabled = v; applyCameraFOV() end
})
ZoomBox:AddSlider("CameraFOV", {
    Text = "Camera FOV", Default = 70, Min = 40, Max = 120, Rounding = 0,
    Callback = function(v)
        CameraZoom.FOV = v
        if CameraZoom.FOVEnabled then applyCameraFOV() end
    end
})

TimeBox:AddSlider("ClockTime", {
    Text = "Clock Time", Default = 14, Min = 0, Max = 24, Rounding = 0,
    Callback = function(v) Visual.ClockTime = v; Visual.Ambient = true; applyVisual() end
})
TimeBox:AddSlider("Brightness", {
    Text = "Brightness", Default = 2, Min = 0, Max = 5, Rounding = 1,
    Callback = function(v) Visual.Brightness = v; Visual.Ambient = true; applyVisual() end
})

-- UI SETTINGS
SettingBox:AddToggle("ShowCustomCursor", {
    Text = "Custom Cursor", Default = true,
    Callback = function(v) Library.ShowCustomCursor = v end
})
SettingBox:AddDropdown("NotificationSide", {
    Values = {"Left","Right"}, Default = "Right", Text = "Notification Side",
    Callback = function(v) Library:SetNotifySide(v) end
})
SettingBox:AddDropdown("DPIDropdown", {
    Values = {"50%","75%","85%","100%","125%","150%"}, Default = "85%%", Text = "DPI Scale",
    Callback = function(v)
        v = v:gsub("%%","")
        Library:SetDPIScale(tonumber(v))
    end
})
SettingBox:AddToggle("HeaderGlowToggle", {
    Text = "Glow AccentBar",
    Default = true,
    Callback = function(Value)
        Window:SetHeaderGlow(Value)
    end,
})
SettingBox:AddToggle("ShowProfile", {
    Text = "Show Profile",
    Default = true,
    Callback = function(Value)
        Window:SetProfileVisible(Value)
    end
})
SettingBox:AddDivider()
SettingBox:AddLabel("Menu bind")
	:AddKeyPicker("MenuKeybind", { Default = "RightShift", NoUI = true, Text = "Menu keybind" })
SettingBox:AddButton("Unload script", function() Library:Unload() end)

-- ====== CONFIG & THEME =================
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({})
ThemeManager:SetFolder("Kanzyu_script")
SaveManager:SetFolder("Kanzyu_script/configs")
SaveManager:BuildConfigSection(Tabs["UISettings"])
ThemeManager:ApplyToTab(Tabs["UISettings"])
SaveManager:LoadAutoloadConfig()
