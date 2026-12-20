-- ============================================================
--  ★ WoLF HUB v2.2  |  Fling Things And People (FTAP)
--  SilentAim PC+Mobile (Remote Redirect + Manual Fire)
--  ESP+Username | Anti AFK | Anti Lag | 120 FOV | Potato
--  Named Configs | Premium B&W Theme
--  Executors: Delta, Xeno, Universal
-- ============================================================

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local Lighting          = game:GetService("Lighting")
local HttpService       = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer       = Players.LocalPlayer
local Mouse             = LocalPlayer:GetMouse()
local Camera            = workspace.CurrentCamera

local VIM = nil
pcall(function() VIM = game:GetService("VirtualInputManager") end)

local hasWrite = type(writefile) == "function"
             and type(readfile)  == "function"
             and type(isfile)    == "function"
local hasList  = type(listfiles) == "function"
local hasMeta  = type(getrawmetatable) == "function"
             and type(newcclosure) == "function"
             and type(setreadonly) == "function"

local function safeCall(fn, ...)
    local ok, r = pcall(fn, ...)
    return ok and r or nil
end

-- ============================================================
--  DEFAULTS
-- ============================================================
local Defaults = {
    SilentAimEnabled       = false,
    CircleVisible          = true,
    CircleSize             = 150,
    CircleColor            = {255, 255, 255},
    CircleOpacity          = 55,
    MobileSilentAimEnabled = false,
    MobileCircleVisible    = true,
    MobileCircleSize       = 150,
    MobileCircleColor      = {255, 255, 255},
    MobileCircleOpacity    = 55,
    ESPEnabled             = false,
    ESPColor               = {255, 255, 255},
    ESPShowUsername        = false,
    AntiAFKEnabled         = false,
    AntiLagEnabled         = false,
    FOV120Enabled          = false,
    OriginalFOV            = 70,
    PotatoModeEnabled      = false,
    Minimized              = false,
    ConfigName             = "default",
}

local Settings = {}
for k, v in pairs(Defaults) do
    Settings[k] = type(v) == "table" and {table.unpack(v)} or v
end

-- ============================================================
--  CONFIG
-- ============================================================
local CONFIG_PREFIX = "WoLF_HUB_"
local CONFIG_EXT    = ".json"

local function configPath(name)
    name = (name and name ~= "") and name or "default"
    return CONFIG_PREFIX .. name .. CONFIG_EXT
end

local function saveConfig()
    if not hasWrite then return end
    safeCall(function()
        writefile(configPath(Settings.ConfigName), HttpService:JSONEncode(Settings))
    end)
end

local function loadConfig()
    if not hasWrite then return end
    safeCall(function()
        local p = configPath(Settings.ConfigName)
        if isfile(p) then
            local data = HttpService:JSONDecode(readfile(p))
            for k, v in pairs(data) do
                if Settings[k] ~= nil then Settings[k] = v end
            end
        end
    end)
end

local function listConfigs()
    local out = {}
    if not hasList then return out end
    safeCall(function()
        local files = listfiles("") or {}
        for _, f in ipairs(files) do
            local n = tostring(f):match(CONFIG_PREFIX .. "(.+)" .. CONFIG_EXT:gsub("%.", "%%."))
            if n then table.insert(out, n) end
        end
    end)
    return out
end

local function C3(t)
    if type(t) == "table" then return Color3.fromRGB(t[1], t[2], t[3]) end
    return t
end

-- ============================================================
--  THEME
-- ============================================================
local T = {
    Bg         = Color3.fromRGB(0, 0, 0),
    Bg2        = Color3.fromRGB(10, 10, 10),
    Bg3        = Color3.fromRGB(18, 18, 18),
    Header     = Color3.fromRGB(4, 4, 4),
    Element    = Color3.fromRGB(16, 16, 16),
    ElementHi  = Color3.fromRGB(28, 28, 28),
    Accent     = Color3.fromRGB(255, 255, 255),
    Text       = Color3.fromRGB(255, 255, 255),
    TextDim    = Color3.fromRGB(180, 180, 180),
    TextMute   = Color3.fromRGB(100, 100, 100),
    Stroke     = Color3.fromRGB(35, 35, 35),
    StrokeHi   = Color3.fromRGB(85, 85, 85),
    TrackOff   = Color3.fromRGB(40, 40, 40),
}

local TI = {
    Fast   = TweenInfo.new(0.16, Enum.EasingStyle.Quad,  Enum.EasingDirection.Out),
    Med    = TweenInfo.new(0.30, Enum.EasingStyle.Back,  Enum.EasingDirection.Out),
    Slow   = TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
    Bounce = TweenInfo.new(0.55, Enum.EasingStyle.Back,  Enum.EasingDirection.Out),
}

-- ============================================================
--  RESPONSIVE DIMENSIONS
-- ============================================================
local vp = Camera.ViewportSize
local winW = math.clamp(math.floor(vp.X * 0.82), 270, 360)
local winH = math.clamp(math.floor(vp.Y * 0.62), 310, 430)
local topMargin = 62
local startX    = math.floor((vp.X - winW) / 2)
local startY    = math.max(topMargin, math.floor((vp.Y - winH) / 2))

-- ============================================================
--  LOADING SCREEN
-- ============================================================
local LoadingGui = Instance.new("ScreenGui")
LoadingGui.Name = "WOLF_Loading_" .. math.random(1000, 9999)
LoadingGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
LoadingGui.ResetOnSpawn = false
LoadingGui.DisplayOrder = 1000
LoadingGui.IgnoreGuiInset = true

local LBack = Instance.new("Frame")
LBack.Size = UDim2.new(1, 0, 1, 0)
LBack.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
LBack.BorderSizePixel = 0
LBack.Parent = LoadingGui

local LContent = Instance.new("Frame")
LContent.Size = UDim2.new(0, 340, 0, 240)
LContent.AnchorPoint = Vector2.new(0.5, 0.5)
LContent.Position = UDim2.new(0.5, 0, 0.5, 0)
LContent.BackgroundTransparency = 1
LContent.Parent = LBack

local LStar = Instance.new("TextLabel")
LStar.Size = UDim2.new(1, 0, 0, 70)
LStar.Position = UDim2.new(0, 0, 0, 20)
LStar.BackgroundTransparency = 1
LStar.Text = "★"
LStar.TextColor3 = Color3.fromRGB(255, 255, 255)
LStar.Font = Enum.Font.GothamBold
LStar.TextSize = 60
LStar.TextTransparency = 1
LStar.Parent = LContent

local LTitle = Instance.new("TextLabel")
LTitle.Size = UDim2.new(1, 0, 0, 40)
LTitle.Position = UDim2.new(0, 0, 0, 100)
LTitle.BackgroundTransparency = 1
LTitle.Text = "WoLF HUB"
LTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
LTitle.Font = Enum.Font.GothamBold
LTitle.TextSize = 32
LTitle.TextTransparency = 1
LTitle.Parent = LContent

local LSub = Instance.new("TextLabel")
LSub.Size = UDim2.new(1, 0, 0, 16)
LSub.Position = UDim2.new(0, 0, 0, 140)
LSub.BackgroundTransparency = 1
LSub.Text = "FTAP · PREMIUM"
LSub.TextColor3 = Color3.fromRGB(150, 150, 150)
LSub.Font = Enum.Font.Gotham
LSub.TextSize = 11
LSub.TextTransparency = 1
LSub.Parent = LContent

local LBarBg = Instance.new("Frame")
LBarBg.Size = UDim2.new(0, 220, 0, 3)
LBarBg.Position = UDim2.new(0.5, -110, 0, 185)
LBarBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
LBarBg.BorderSizePixel = 0
LBarBg.Parent = LContent
local LBarBgC = Instance.new("UICorner"); LBarBgC.CornerRadius = UDim.new(1, 0); LBarBgC.Parent = LBarBg

local LBarFill = Instance.new("Frame")
LBarFill.Size = UDim2.new(0, 0, 1, 0)
LBarFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
LBarFill.BorderSizePixel = 0
LBarFill.Parent = LBarBg
local LBarFillC = Instance.new("UICorner"); LBarFillC.CornerRadius = UDim.new(1, 0); LBarFillC.Parent = LBarFill

-- FIX: Loading animation driven by RenderStepped (guaranteed to run)
local _lStart = tick()
local _lStep = 0
local _lConn
_lConn = RunService.RenderStepped:Connect(function()
    local t = tick() - _lStart
    if _lStep == 0 and t >= 0.15 then
        _lStep = 1
        pcall(function() TweenService:Create(LStar, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {TextTransparency = 0}):Play() end)
    elseif _lStep == 1 and t >= 0.4 then
        _lStep = 2
        pcall(function() TweenService:Create(LTitle, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextTransparency = 0}):Play() end)
    elseif _lStep == 2 and t >= 0.6 then
        _lStep = 3
        pcall(function() TweenService:Create(LSub, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextTransparency = 0}):Play() end)
    elseif _lStep == 3 and t >= 0.75 then
        _lStep = 4
        pcall(function() TweenService:Create(LBarFill, TweenInfo.new(1.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 1, 0)}):Play() end)
    elseif _lStep == 4 and t >= 2.05 then
        _lStep = 5
        pcall(function()
            TweenService:Create(LStar, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
            TweenService:Create(LTitle, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
            TweenService:Create(LSub, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
            TweenService:Create(LBarBg, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
            TweenService:Create(LBarFill, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
            TweenService:Create(LBack, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
        end)
    elseif _lStep == 5 and t >= 2.45 then
        _lStep = 6
        if _lConn then _lConn:Disconnect() end
        pcall(function() if LoadingGui and LoadingGui.Parent then LoadingGui:Destroy() end end)
    end
end)

-- ============================================================
--  SCREEN GUI
-- ============================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name           = "WOLF_HUB_" .. math.random(1000, 9999)
ScreenGui.Parent         = LocalPlayer:WaitForChild("PlayerGui")
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.ResetOnSpawn   = false
ScreenGui.DisplayOrder   = 999
ScreenGui.IgnoreGuiInset = true

-- ============================================================
--  NOTIFY
-- ============================================================
local function notify(title, text)
    local n = Instance.new("Frame")
    n.Size             = UDim2.new(0, 240, 0, 52)
    n.Position         = UDim2.new(1, 260, 0, 20)
    n.BackgroundColor3 = T.Bg3
    n.BorderSizePixel  = 0
    n.Parent           = ScreenGui

    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = n
    local s = Instance.new("UIStroke"); s.Color = T.StrokeHi; s.Thickness = 1; s.Parent = n

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 1, -16); bar.Position = UDim2.new(0, 7, 0, 8)
    bar.BackgroundColor3 = T.Accent; bar.BorderSizePixel = 0; bar.Parent = n
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = bar

    local t1 = Instance.new("TextLabel")
    t1.Size = UDim2.new(1, -22, 0, 18); t1.Position = UDim2.new(0, 15, 0, 6)
    t1.BackgroundTransparency = 1; t1.Text = title
    t1.TextColor3 = T.Text; t1.Font = Enum.Font.GothamBold; t1.TextSize = 11
    t1.TextXAlignment = Enum.TextXAlignment.Left; t1.Parent = n

    local t2 = Instance.new("TextLabel")
    t2.Size = UDim2.new(1, -22, 0, 20); t2.Position = UDim2.new(0, 15, 0, 25)
    t2.BackgroundTransparency = 1; t2.Text = text
    t2.TextColor3 = T.TextDim; t2.Font = Enum.Font.Gotham; t2.TextSize = 9
    t2.TextXAlignment = Enum.TextXAlignment.Left; t2.Parent = n

    TweenService:Create(n, TI.Bounce, {Position = UDim2.new(1, -255, 0, 20)}):Play()
    task.delay(3, function()
        if n and n.Parent then
            TweenService:Create(n, TI.Fast, {Position = UDim2.new(1, 260, 0, 20)}):Play()
            task.wait(0.2); n:Destroy()
        end
    end)
end

-- ============================================================
--  MINI BAR
-- ============================================================
local MiniBar = Instance.new("Frame")
MiniBar.Name             = "WOLF_MiniBar"
MiniBar.Size             = UDim2.new(0, 160, 0, 38)
MiniBar.AnchorPoint      = Vector2.new(0.5, 0)
MiniBar.Position         = UDim2.new(0.5, 0, 0, -50)
MiniBar.BackgroundColor3 = T.Header
MiniBar.BorderSizePixel  = 0
MiniBar.Visible          = false
MiniBar.Active           = true
MiniBar.Parent           = ScreenGui

local mbC = Instance.new("UICorner"); mbC.CornerRadius = UDim.new(1, 0); mbC.Parent = MiniBar
local mbS = Instance.new("UIStroke"); mbS.Color = T.Accent; mbS.Thickness = 1.3; mbS.Parent = MiniBar

local mbStar = Instance.new("TextLabel")
mbStar.Size = UDim2.new(0, 26, 1, 0); mbStar.Position = UDim2.new(0, 6, 0, 0)
mbStar.BackgroundTransparency = 1; mbStar.Text = "★"
mbStar.TextColor3 = T.Text; mbStar.Font = Enum.Font.GothamBold
mbStar.TextSize = 16; mbStar.Parent = MiniBar

local mbText = Instance.new("TextLabel")
mbText.Size = UDim2.new(1, -40, 1, 0); mbText.Position = UDim2.new(0, 34, 0, 0)
mbText.BackgroundTransparency = 1; mbText.Text = "WoLF HUB"
mbText.TextColor3 = T.Text; mbText.Font = Enum.Font.GothamBold; mbText.TextSize = 12
mbText.TextXAlignment = Enum.TextXAlignment.Left; mbText.Parent = MiniBar

task.spawn(function()
    while true do
        task.wait(1.2)
        if MiniBar.Visible then
            TweenService:Create(mbS, TweenInfo.new(0.6), {Transparency = 0.5}):Play()
            task.wait(0.6)
            if MiniBar.Visible then
                TweenService:Create(mbS, TweenInfo.new(0.6), {Transparency = 0}):Play()
            end
        end
    end
end)

-- ============================================================
--  MAIN WINDOW (FIX: starts visible, correct size/pos/opacity)
-- ============================================================
local MainWindow = Instance.new("Frame")
MainWindow.Name             = "WOLF_Main"
MainWindow.AnchorPoint      = Vector2.new(0, 0)
MainWindow.BackgroundColor3 = T.Bg
MainWindow.BorderSizePixel  = 0
MainWindow.Active           = true
MainWindow.ClipsDescendants = true
MainWindow.Parent           = ScreenGui
MainWindow.Size             = UDim2.new(0, winW, 0, winH)
MainWindow.Position         = UDim2.new(0, startX, 0, startY)
MainWindow.BackgroundTransparency = 0

local mwC = Instance.new("UICorner"); mwC.CornerRadius = UDim.new(0, 14); mwC.Parent = MainWindow
local mwS = Instance.new("UIStroke"); mwS.Color = T.StrokeHi; mwS.Thickness = 1.2
mwS.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; mwS.Parent = MainWindow

local mwG = Instance.new("UIGradient")
mwG.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 12, 12)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(4, 4, 4)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
})
mwG.Rotation = 135; mwG.Parent = MainWindow

-- ============================================================
--  HEADER
-- ============================================================
local HEADER_H = 46
local Header = Instance.new("Frame")
Header.Name             = "Header"
Header.Size             = UDim2.new(1, 0, 0, HEADER_H)
Header.BackgroundColor3 = T.Header
Header.BorderSizePixel  = 0
Header.Active           = true
Header.Parent           = MainWindow

local hC = Instance.new("UICorner"); hC.CornerRadius = UDim.new(0, 14); hC.Parent = Header

local hFix = Instance.new("Frame")
hFix.Size = UDim2.new(1, 0, 0, 14); hFix.Position = UDim2.new(0, 0, 1, -14)
hFix.BackgroundColor3 = T.Header; hFix.BorderSizePixel = 0; hFix.Parent = Header

local hG = Instance.new("UIGradient")
hG.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 14, 14)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(2, 2, 2)),
})
hG.Rotation = 90; hG.Parent = Header

local starBox = Instance.new("Frame")
starBox.Size = UDim2.new(0, 30, 0, 30)
starBox.Position = UDim2.new(0, 10, 0.5, -15)
starBox.BackgroundColor3 = T.Element
starBox.BorderSizePixel = 0
starBox.Parent = Header
local sbC = Instance.new("UICorner"); sbC.CornerRadius = UDim.new(0, 8); sbC.Parent = starBox
local sbS = Instance.new("UIStroke"); sbS.Color = T.Accent; sbS.Thickness = 1; sbS.Transparency = 0.5; sbS.Parent = starBox

local starIcon = Instance.new("TextLabel")
starIcon.Size = UDim2.new(1, 0, 1, 0)
starIcon.BackgroundTransparency = 1; starIcon.Text = "★"
starIcon.TextColor3 = T.Text; starIcon.Font = Enum.Font.GothamBold
starIcon.TextSize = 16; starIcon.Parent = starBox

task.spawn(function()
    while starBox.Parent do
        task.wait(1.5)
        if starBox.Parent then
            TweenService:Create(sbS, TweenInfo.new(0.7), {Transparency = 0}):Play()
            task.wait(0.7)
            if starBox.Parent then
                TweenService:Create(sbS, TweenInfo.new(0.7), {Transparency = 0.5}):Play()
            end
        end
    end
end)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(0, 180, 0, 18); titleLbl.Position = UDim2.new(0, 48, 0, 6)
titleLbl.BackgroundTransparency = 1; titleLbl.Text = "WoLF HUB"
titleLbl.TextColor3 = T.Text; titleLbl.Font = Enum.Font.GothamBold; titleLbl.TextSize = 14
titleLbl.TextXAlignment = Enum.TextXAlignment.Left; titleLbl.Parent = Header

local subLbl = Instance.new("TextLabel")
subLbl.Size = UDim2.new(0, 180, 0, 12); subLbl.Position = UDim2.new(0, 48, 0, 26)
subLbl.BackgroundTransparency = 1; subLbl.Text = "★ FTAP v2.2"
subLbl.TextColor3 = T.TextDim; subLbl.Font = Enum.Font.Gotham; subLbl.TextSize = 8
subLbl.TextXAlignment = Enum.TextXAlignment.Left; subLbl.Parent = Header

local btnHolder = Instance.new("Frame")
btnHolder.Size = UDim2.new(0, 68, 0, 28)
btnHolder.Position = UDim2.new(1, -78, 0.5, -14)
btnHolder.BackgroundTransparency = 1
btnHolder.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.BackgroundColor3 = T.Element
MinBtn.Text = "─"
MinBtn.TextColor3 = T.Text; MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14; MinBtn.BorderSizePixel = 0; MinBtn.AutoButtonColor = false
MinBtn.Parent = btnHolder
local minC = Instance.new("UICorner"); minC.CornerRadius = UDim.new(0, 7); minC.Parent = MinBtn
local minS = Instance.new("UIStroke"); minS.Color = T.Stroke; minS.Thickness = 1; minS.Parent = MinBtn

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -28, 0, 0)
CloseBtn.BackgroundColor3 = T.Element
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = T.Text; CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13; CloseBtn.BorderSizePixel = 0; CloseBtn.AutoButtonColor = false
CloseBtn.Parent = btnHolder
local clC = Instance.new("UICorner"); clC.CornerRadius = UDim.new(0, 7); clC.Parent = CloseBtn
local clS = Instance.new("UIStroke"); clS.Color = T.Stroke; clS.Thickness = 1; clS.Parent = CloseBtn

MinBtn.MouseEnter:Connect(function()
    TweenService:Create(MinBtn, TI.Fast, {BackgroundColor3 = T.ElementHi}):Play()
    TweenService:Create(minS, TI.Fast, {Color = T.StrokeHi}):Play()
end)
MinBtn.MouseLeave:Connect(function()
    TweenService:Create(MinBtn, TI.Fast, {BackgroundColor3 = T.Element}):Play()
    TweenService:Create(minS, TI.Fast, {Color = T.Stroke}):Play()
end)
CloseBtn.MouseEnter:Connect(function()
    TweenService:Create(CloseBtn, TI.Fast, {BackgroundColor3 = T.ElementHi}):Play()
    TweenService:Create(clS, TI.Fast, {Color = T.Accent}):Play()
end)
CloseBtn.MouseLeave:Connect(function()
    TweenService:Create(CloseBtn, TI.Fast, {BackgroundColor3 = T.Element}):Play()
    TweenService:Create(clS, TI.Fast, {Color = T.Stroke}):Play()
end)

-- ============================================================
--  TABS
-- ============================================================
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -18, 0, 38)
TabBar.Position = UDim2.new(0, 9, 0, 52)
TabBar.BackgroundTransparency = 1
TabBar.Parent = MainWindow

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
TabLayout.Padding = UDim.new(0, 4)
TabLayout.Parent = TabBar

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -18, 1, -98)
Content.Position = UDim2.new(0, 9, 0, 94)
Content.BackgroundTransparency = 1
Content.Parent = MainWindow

local function makeTabBtn(text, icon)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.19, -3, 1, 0)
    b.BackgroundColor3 = T.Element
    b.Text = ""; b.BorderSizePixel = 0; b.AutoButtonColor = false
    b.Parent = TabBar

    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = b
    local s = Instance.new("UIStroke"); s.Color = T.Stroke; s.Thickness = 1; s.Parent = b

    local ic = Instance.new("TextLabel")
    ic.Size = UDim2.new(1, 0, 0, 16); ic.Position = UDim2.new(0, 0, 0, 3)
    ic.BackgroundTransparency = 1; ic.Text = icon
    ic.TextColor3 = T.TextDim; ic.Font = Enum.Font.GothamBold; ic.TextSize = 13
    ic.Parent = b

    local lb = Instance.new("TextLabel")
    lb.Size = UDim2.new(1, 0, 0, 11); lb.Position = UDim2.new(0, 0, 0, 21)
    lb.BackgroundTransparency = 1; lb.Text = text
    lb.TextColor3 = T.TextMute; lb.Font = Enum.Font.Gotham; lb.TextSize = 8
    lb.TextXAlignment = Enum.TextXAlignment.Center; lb.Parent = b

    return b, ic, lb, s
end

local function makePage()
    local p = Instance.new("ScrollingFrame")
    p.Size = UDim2.new(1, 0, 1, 0)
    p.BackgroundTransparency = 1; p.BorderSizePixel = 0
    p.ScrollBarThickness = 3; p.ScrollBarImageColor3 = T.Accent
    p.CanvasSize = UDim2.new(0, 0, 0, 0)
    p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    p.Visible = false; p.Parent = Content

    local l = Instance.new("UIListLayout")
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Padding = UDim.new(0, 5); l.Parent = p
    return p
end

local tabs = {}
local currentTab = nil

local function registerTab(name, btn, icon, lbl, stroke, page)
    tabs[name] = {btn=btn, icon=icon, lbl=lbl, stroke=stroke, page=page}
end

local function switchTab(name)
    if currentTab == name then return end
    currentTab = name
    for n, d in pairs(tabs) do
        if n == name then
            d.page.Visible = true
            d.page.Position = UDim2.new(0, 20, 0, 0)
            TweenService:Create(d.page, TI.Med, {Position = UDim2.new(0, 0, 0, 0)}):Play()
            TweenService:Create(d.btn, TI.Fast, {BackgroundColor3 = T.Accent}):Play()
            TweenService:Create(d.icon, TI.Fast, {TextColor3 = Color3.fromRGB(0,0,0)}):Play()
            TweenService:Create(d.lbl, TI.Fast, {TextColor3 = Color3.fromRGB(0,0,0)}):Play()
            d.stroke.Color = T.Accent
        else
            d.page.Visible = false
            TweenService:Create(d.btn, TI.Fast, {BackgroundColor3 = T.Element}):Play()
            TweenService:Create(d.icon, TI.Fast, {TextColor3 = T.TextDim}):Play()
            TweenService:Create(d.lbl, TI.Fast, {TextColor3 = T.TextMute}):Play()
            d.stroke.Color = T.Stroke
        end
    end
end

-- ============================================================
--  ELEMENTS
-- ============================================================
local function makeToggle(parent, text, default, callback)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -4, 0, 38)
    f.BackgroundColor3 = T.Element
    f.BorderSizePixel = 0; f.Parent = parent

    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = f
    local s = Instance.new("UIStroke"); s.Color = T.Stroke; s.Thickness = 1; s.Parent = f

    local lb = Instance.new("TextLabel")
    lb.Size = UDim2.new(1, -75, 1, 0); lb.Position = UDim2.new(0, 10, 0, 0)
    lb.BackgroundTransparency = 1; lb.Text = text
    lb.TextColor3 = T.Text; lb.Font = Enum.Font.Gotham; lb.TextSize = 11
    lb.TextXAlignment = Enum.TextXAlignment.Left; lb.Parent = f

    local track = Instance.new("Frame")
    track.Size = UDim2.new(0, 40, 0, 22)
    track.Position = UDim2.new(1, -50, 0.5, -11)
    track.BackgroundColor3 = default and T.Accent or T.TrackOff
    track.BorderSizePixel = 0; track.Parent = f
    local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(1, 0); tc.Parent = track

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 18, 0, 18)
    dot.Position = default and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
    dot.BackgroundColor3 = default and Color3.fromRGB(0,0,0) or T.Text
    dot.BorderSizePixel = 0; dot.Parent = track
    local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(1, 0); dc.Parent = dot

    local state = default
    local click = Instance.new("TextButton")
    click.Size = UDim2.new(1, 0, 1, 0)
    click.BackgroundTransparency = 1; click.Text = ""
    click.Parent = f

    local function apply(v)
        state = v
        if state then
            TweenService:Create(track, TI.Fast, {BackgroundColor3 = T.Accent}):Play()
            TweenService:Create(dot, TI.Bounce, {Position = UDim2.new(1, -20, 0.5, -9), BackgroundColor3 = Color3.fromRGB(0,0,0)}):Play()
        else
            TweenService:Create(track, TI.Fast, {BackgroundColor3 = T.TrackOff}):Play()
            TweenService:Create(dot, TI.Bounce, {Position = UDim2.new(0, 2, 0.5, -9), BackgroundColor3 = T.Text}):Play()
        end
    end

    click.MouseButton1Click:Connect(function()
        apply(not state)
        if callback then callback(state) end
        saveConfig()
    end)
    click.MouseEnter:Connect(function()
        TweenService:Create(f, TI.Fast, {BackgroundColor3 = T.ElementHi}):Play()
        TweenService:Create(s, TI.Fast, {Color = T.StrokeHi}):Play()
    end)
    click.MouseLeave:Connect(function()
        TweenService:Create(f, TI.Fast, {BackgroundColor3 = T.Element}):Play()
        TweenService:Create(s, TI.Fast, {Color = T.Stroke}):Play()
    end)

    return f, apply
end

local function makeSlider(parent, text, min, max, default, callback)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -4, 0, 50)
    f.BackgroundColor3 = T.Element
    f.BorderSizePixel = 0; f.Parent = parent

    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = f
    local s = Instance.new("UIStroke"); s.Color = T.Stroke; s.Thickness = 1; s.Parent = f

    local lb = Instance.new("TextLabel")
    lb.Size = UDim2.new(1, -20, 0, 16); lb.Position = UDim2.new(0, 10, 0, 5)
    lb.BackgroundTransparency = 1; lb.Text = text .. ": " .. tostring(default)
    lb.TextColor3 = T.Text; lb.Font = Enum.Font.Gotham; lb.TextSize = 11
    lb.TextXAlignment = Enum.TextXAlignment.Left; lb.Parent = f

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -24, 0, 5); track.Position = UDim2.new(0, 12, 0, 34)
    track.BackgroundColor3 = T.TrackOff; track.BorderSizePixel = 0
    track.Parent = f
    local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(1, 0); tc.Parent = track

    local fill = Instance.new("Frame")
    local pct = (default - min) / (max - min)
    fill.Size = UDim2.new(pct, 0, 1, 0)
    fill.BackgroundColor3 = T.Accent
    fill.BorderSizePixel = 0; fill.Parent = track
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = fill

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 10, 0, 10)
    dot.Position = UDim2.new(pct, -5, 0.5, -5)
    dot.BackgroundColor3 = T.Accent
    dot.BorderSizePixel = 0; dot.Parent = track; dot.ZIndex = 3
    local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(1, 0); dc.Parent = dot

    local cur = default
    local dragging = false

    local function set(v)
        cur = math.clamp(v, min, max)
        local p = (cur - min) / (max - min)
        fill.Size = UDim2.new(p, 0, 1, 0)
        dot.Position = UDim2.new(p, -5, 0.5, -5)
        lb.Text = text .. ": " .. tostring(math.floor(cur))
        if callback then callback(cur) end
    end

    local function fromX(x)
        local pos = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        set(min + (max - min) * pos)
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
           or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            fromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                         or input.UserInputType == Enum.UserInputType.Touch) then
            fromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
           or input.UserInputType == Enum.UserInputType.Touch then
            if dragging then saveConfig() end
            dragging = false
        end
    end)

    return f, set
end

local function makeColorPicker(parent, text, default, callback)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -4, 0, 42)
    f.BackgroundColor3 = T.Element
    f.BorderSizePixel = 0; f.Parent = parent

    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = f
    local s = Instance.new("UIStroke"); s.Color = T.Stroke; s.Thickness = 1; s.Parent = f

    local lb = Instance.new("TextLabel")
    lb.Size = UDim2.new(1, -65, 1, 0); lb.Position = UDim2.new(0, 10, 0, 0)
    lb.BackgroundTransparency = 1; lb.Text = text
    lb.TextColor3 = T.Text; lb.Font = Enum.Font.Gotham; lb.TextSize = 11
    lb.TextXAlignment = Enum.TextXAlignment.Left; lb.Parent = f

    local prev = Instance.new("TextButton")
    prev.Size = UDim2.new(0, 40, 0, 22)
    prev.Position = UDim2.new(1, -48, 0.5, -11)
    prev.BackgroundColor3 = C3(default)
    prev.Text = ""; prev.BorderSizePixel = 0; prev.AutoButtonColor = false
    prev.Parent = f
    local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 6); pc.Parent = prev
    local ps = Instance.new("UIStroke"); ps.Color = T.StrokeHi; ps.Thickness = 1; ps.Parent = prev

    local dd = Instance.new("Frame")
    dd.Size = UDim2.new(0, 232, 0, 44)
    dd.BackgroundColor3 = T.Bg3
    dd.BorderSizePixel = 0
    dd.Visible = false
    dd.ZIndex = 500
    dd.Active = true
    dd.Parent = ScreenGui
    local ddc = Instance.new("UICorner"); ddc.CornerRadius = UDim.new(0, 10); ddc.Parent = dd
    local dds = Instance.new("UIStroke"); dds.Color = T.Accent; dds.Thickness = 1.2; dds.Parent = dd

    local dL = Instance.new("UIListLayout")
    dL.FillDirection = Enum.FillDirection.Horizontal
    dL.HorizontalAlignment = Enum.HorizontalAlignment.Center
    dL.VerticalAlignment = Enum.VerticalAlignment.Center
    dL.Padding = UDim.new(0, 5); dL.Parent = dd

    local colors = {
        {255, 255, 255}, {200, 200, 200}, {150, 150, 150},
        {100, 100, 100}, {255, 100, 100}, {100, 255, 150},
        {100, 160, 255}, {255, 200, 80},
    }
    for _, col in ipairs(colors) do
        local cb = Instance.new("TextButton")
        cb.Size = UDim2.new(0, 24, 0, 24)
        cb.BackgroundColor3 = C3(col); cb.Text = ""
        cb.BorderSizePixel = 0; cb.AutoButtonColor = false
        cb.ZIndex = 501; cb.Parent = dd
        local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 6); cc.Parent = cb
        local cs = Instance.new("UIStroke"); cs.Color = T.StrokeHi; cs.Thickness = 1; cs.Parent = cb

        cb.MouseButton1Click:Connect(function()
            TweenService:Create(prev, TI.Med, {BackgroundColor3 = C3(col)}):Play()
            dd.Visible = false
            if callback then callback(col) end
            saveConfig()
        end)
        cb.MouseEnter:Connect(function()
            TweenService:Create(cb, TI.Fast, {Size = UDim2.new(0, 28, 0, 28)}):Play()
            TweenService:Create(cs, TI.Fast, {Color = T.Accent}):Play()
        end)
        cb.MouseLeave:Connect(function()
            TweenService:Create(cb, TI.Fast, {Size = UDim2.new(0, 24, 0, 24)}):Play()
            TweenService:Create(cs, TI.Fast, {Color = T.StrokeHi}):Play()
        end)
    end

    prev.MouseButton1Click:Connect(function()
        if dd.Visible then dd.Visible = false; return end
        local ap = prev.AbsolutePosition
        local as = prev.AbsoluteSize
        local ddW = dd.AbsoluteSize.X
        local ddH = dd.AbsoluteSize.Y
        local px = ap.X + as.X - ddW
        local py = ap.Y + as.Y + 6
        local vp2 = Camera.ViewportSize
        px = math.clamp(px, 5, vp2.X - ddW - 5)
        if py + ddH > vp2.Y - 5 then py = ap.Y - ddH - 6 end
        dd.Position = UDim2.new(0, px, 0, py)
        dd.Visible = true
        dd.Size = UDim2.new(0, 0, 0, 44)
        TweenService:Create(dd, TI.Med, {Size = UDim2.new(0, 232, 0, 44)}):Play()
    end)

    UserInputService.InputBegan:Connect(function(input)
        if dd.Visible then
            if input.UserInputType == Enum.UserInputType.MouseButton1
               or input.UserInputType == Enum.UserInputType.Touch then
                local pos = input.Position
                local ap = dd.AbsolutePosition
                local as = dd.AbsoluteSize
                local bp = prev.AbsolutePosition
                local bs = prev.AbsoluteSize
                local inDD = pos.X >= ap.X and pos.X <= ap.X + as.X
                          and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y
                local inBtn = pos.X >= bp.X and pos.X <= bp.X + bs.X
                           and pos.Y >= bp.Y and pos.Y <= bp.Y + bs.Y
                if not inDD and not inBtn then dd.Visible = false end
            end
        end
    end)

    return f, function(col)
        TweenService:Create(prev, TI.Med, {BackgroundColor3 = C3(col)}):Play()
    end
end

local function makeInfo(parent, text, h)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -4, 0, h or 40)
    f.BackgroundColor3 = T.Bg3
    f.BorderSizePixel = 0; f.Parent = parent
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = f
    local s = Instance.new("UIStroke"); s.Color = T.Stroke; s.Thickness = 1; s.Parent = f

    local lb = Instance.new("TextLabel")
    lb.Size = UDim2.new(1, -18, 1, 0); lb.Position = UDim2.new(0, 10, 0, 0)
    lb.BackgroundTransparency = 1; lb.Text = text
    lb.TextColor3 = T.TextDim; lb.Font = Enum.Font.Gotham; lb.TextSize = 10
    lb.TextXAlignment = Enum.TextXAlignment.Left; lb.TextWrapped = true
    lb.Parent = f
    return f
end

local function makeButton(parent, text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -4, 0, 34)
    b.BackgroundColor3 = T.Element
    b.Text = text; b.TextColor3 = T.Text
    b.Font = Enum.Font.GothamBold; b.TextSize = 11
    b.BorderSizePixel = 0; b.AutoButtonColor = false
    b.Parent = parent

    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = b
    local s = Instance.new("UIStroke"); s.Color = T.StrokeHi; s.Thickness = 1; s.Parent = b

    b.MouseButton1Click:Connect(function()
        if callback then callback() end
    end)
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TI.Fast, {BackgroundColor3 = T.ElementHi}):Play()
        TweenService:Create(s, TI.Fast, {Color = T.Accent}):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TI.Fast, {BackgroundColor3 = T.Element}):Play()
        TweenService:Create(s, TI.Fast, {Color = T.StrokeHi}):Play()
    end)
    return b
end

local function makeTextBox(parent, placeholder, default, callback)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -4, 0, 40)
    f.BackgroundColor3 = T.Element
    f.BorderSizePixel = 0; f.Parent = parent

    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = f
    local s = Instance.new("UIStroke"); s.Color = T.Stroke; s.Thickness = 1; s.Parent = f

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -16, 0, 12); lbl.Position = UDim2.new(0, 10, 0, 2)
    lbl.BackgroundTransparency = 1; lbl.Text = placeholder
    lbl.TextColor3 = T.TextMute; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 8
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = f

    local tb = Instance.new("TextBox")
    tb.Size = UDim2.new(1, -16, 0, 18); tb.Position = UDim2.new(0, 10, 0, 14)
    tb.BackgroundTransparency = 1
    tb.Text = default or ""
    tb.PlaceholderText = "type here..."
    tb.PlaceholderColor3 = T.TextMute
    tb.TextColor3 = T.Text
    tb.Font = Enum.Font.GothamBold; tb.TextSize = 12
    tb.ClearTextOnFocus = false
    tb.TextXAlignment = Enum.TextXAlignment.Left
    tb.Parent = f

    tb.FocusLost:Connect(function()
        if callback then callback(tb.Text) end
    end)

    return f, tb
end

-- ============================================================
--  AIM CIRCLES
-- ============================================================
local PC_Circle = Instance.new("Frame")
PC_Circle.AnchorPoint = Vector2.new(0.5, 0.5)
PC_Circle.Position = UDim2.new(0, 0, 0, 0)
PC_Circle.BackgroundColor3 = C3(Settings.CircleColor)
PC_Circle.BackgroundTransparency = 1 - Settings.CircleOpacity / 100
PC_Circle.BorderSizePixel = 0; PC_Circle.Visible = false; PC_Circle.Parent = ScreenGui
local pcC = Instance.new("UICorner"); pcC.CornerRadius = UDim.new(1, 0); pcC.Parent = PC_Circle

local PC_Ring = Instance.new("Frame")
PC_Ring.AnchorPoint = Vector2.new(0.5, 0.5)
PC_Ring.Position = UDim2.new(0, 0, 0, 0)
PC_Ring.BackgroundTransparency = 1; PC_Ring.BorderSizePixel = 0
PC_Ring.Visible = false; PC_Ring.Parent = ScreenGui
local prC = Instance.new("UICorner"); prC.CornerRadius = UDim.new(1, 0); prC.Parent = PC_Ring
local prS = Instance.new("UIStroke"); prS.Color = C3(Settings.CircleColor)
prS.Thickness = 1.5; prS.Transparency = 0.3; prS.Parent = PC_Ring

local PC_CrossV = Instance.new("Frame")
PC_CrossV.AnchorPoint = Vector2.new(0.5, 0.5)
PC_CrossV.Position = UDim2.new(0, 0, 0, 0)
PC_CrossV.BackgroundColor3 = C3(Settings.CircleColor)
PC_CrossV.BorderSizePixel = 0; PC_CrossV.Size = UDim2.new(0, 1, 0, 10)
PC_CrossV.Visible = false; PC_CrossV.Parent = ScreenGui

local PC_CrossH = Instance.new("Frame")
PC_CrossH.AnchorPoint = Vector2.new(0.5, 0.5)
PC_CrossH.Position = UDim2.new(0, 0, 0, 0)
PC_CrossH.BackgroundColor3 = C3(Settings.CircleColor)
PC_CrossH.BorderSizePixel = 0; PC_CrossH.Size = UDim2.new(0, 10, 0, 1)
PC_CrossH.Visible = false; PC_CrossH.Parent = ScreenGui

local Mob_Circle = Instance.new("Frame")
Mob_Circle.AnchorPoint = Vector2.new(0.5, 0.5)
Mob_Circle.Position = UDim2.new(0.5, 0, 0.5, 0)
Mob_Circle.BackgroundColor3 = C3(Settings.MobileCircleColor)
Mob_Circle.BackgroundTransparency = 1 - Settings.MobileCircleOpacity / 100
Mob_Circle.BorderSizePixel = 0; Mob_Circle.Visible = false; Mob_Circle.Parent = ScreenGui
local mcC = Instance.new("UICorner"); mcC.CornerRadius = UDim.new(1, 0); mcC.Parent = Mob_Circle

local Mob_Ring = Instance.new("Frame")
Mob_Ring.AnchorPoint = Vector2.new(0.5, 0.5)
Mob_Ring.Position = UDim2.new(0.5, 0, 0.5, 0)
Mob_Ring.BackgroundTransparency = 1; Mob_Ring.BorderSizePixel = 0
Mob_Ring.Visible = false; Mob_Ring.Parent = ScreenGui
local mrC = Instance.new("UICorner"); mrC.CornerRadius = UDim.new(1, 0); mrC.Parent = Mob_Ring
local mrS = Instance.new("UIStroke"); mrS.Color = C3(Settings.MobileCircleColor)
mrS.Thickness = 1.5; mrS.Transparency = 0.3; mrS.Parent = Mob_Ring

local function updateCircles()
    local pcV = Settings.SilentAimEnabled and Settings.CircleVisible
    local size = Settings.CircleSize * 2
    PC_Circle.Size = UDim2.new(0, size, 0, size)
    PC_Circle.BackgroundColor3 = C3(Settings.CircleColor)
    PC_Circle.BackgroundTransparency = 1 - Settings.CircleOpacity / 100
    PC_Circle.Visible = pcV
    PC_Ring.Size = UDim2.new(0, size + 2, 0, size + 2)
    prS.Color = C3(Settings.CircleColor)
    PC_Ring.Visible = pcV
    PC_CrossV.BackgroundColor3 = C3(Settings.CircleColor); PC_CrossV.Visible = pcV
    PC_CrossH.BackgroundColor3 = C3(Settings.CircleColor); PC_CrossH.Visible = pcV

    local mV = Settings.MobileSilentAimEnabled and Settings.MobileCircleVisible
    local mSize = Settings.MobileCircleSize * 2
    Mob_Circle.Size = UDim2.new(0, mSize, 0, mSize)
    Mob_Circle.BackgroundColor3 = C3(Settings.MobileCircleColor)
    Mob_Circle.BackgroundTransparency = 1 - Settings.MobileCircleOpacity / 100
    Mob_Circle.Visible = mV
    Mob_Ring.Size = UDim2.new(0, mSize + 2, 0, mSize + 2)
    mrS.Color = C3(Settings.MobileCircleColor)
    Mob_Ring.Visible = mV
end

-- ============================================================
--  SILENT AIM — REMOTE-BASED
-- ============================================================
local currentTarget, currentHead = nil, nil
local mobileTarget, mobileHead   = nil, nil
local HAND_OFFSET = CFrame.new(0.094, -0.573, -0.5) * CFrame.Angles(2.505, -0.574, -3.062)

local function getPlayerHead(p)
    if not p or not p.Character then return nil end
    local h = p.Character:FindFirstChild("Head")
    local hum = p.Character:FindFirstChildOfClass("Humanoid")
    if h and hum and hum.Health > 0 then return h end
    return nil
end

local function findTargetPart(character)
    if not character then return nil end
    return character:FindFirstChild("Right Arm")
        or character:FindFirstChild("Left Arm")
        or character:FindFirstChild("Torso")
        or character:FindFirstChild("UpperTorso")
        or character:FindFirstChild("HumanoidRootPart")
end

local function findLocalArm()
    local char = LocalPlayer.Character
    if not char then return nil end
    return char:FindFirstChild("Right Arm")
        or char:FindFirstChild("Left Arm")
        or char:FindFirstChild("Torso")
        or char:FindFirstChild("UpperTorso")
        or char:FindFirstChild("HumanoidRootPart")
end

local function findTargetPC(mousePos)
    local best, bestD = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local h = getPlayerHead(p)
            if h then
                local sp, on = Camera:WorldToViewportPoint(h.Position)
                if on then
                    local d = (Vector2.new(sp.X, sp.Y) - mousePos).Magnitude
                    if d <= Settings.CircleSize and d < bestD then
                        best, bestD = p, d
                    end
                end
            end
        end
    end
    return best
end

local function findTargetMobile()
    local c = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local best, bestD = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local h = getPlayerHead(p)
            if h then
                local sp, on = Camera:WorldToViewportPoint(h.Position)
                if on then
                    local d = (Vector2.new(sp.X, sp.Y) - c).Magnitude
                    if d <= Settings.MobileCircleSize and d < bestD then
                        best, bestD = p, d
                    end
                end
            end
        end
    end
    return best
end

local function getMethodSafe()
    if type(getnamecallmethod) == "function" then
        local ok, m = pcall(getnamecallmethod)
        if ok then return m end
    end
    return nil
end

-- Hook 1: RemoteEvent metatable
if hasMeta then
    pcall(function()
        local GrabEvents = ReplicatedStorage:FindFirstChild("GrabEvents")
        if not GrabEvents then return end
        local firstRemote = GrabEvents:FindFirstChildOfClass("RemoteEvent")
        if not firstRemote then return end

        local mt = getrawmetatable(firstRemote)
        if not mt or not mt.__namecall then return end

        local oldNamecall = mt.__namecall
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local ok, err = pcall(function()
                if not self or not self.Parent then return end
                if self.Parent.Name ~= "GrabEvents" then return end

                local method = getMethodSafe()
                if method ~= "FireServer" then return end
                if not (Settings.SilentAimEnabled or Settings.MobileSilentAimEnabled) then return end

                local target = currentTarget or mobileTarget
                if not target or not target.Character then return end

                local targetPart = findTargetPart(target.Character)
                local arm = findLocalArm()
                if not (targetPart and arm) then return end

                local args = {...}
                if self.Name == "CreateGrabLine" then
                    args[1] = targetPart
                    args[2] = HAND_OFFSET
                elseif self.Name == "ExtendGrabLine" then
                    args[1] = (targetPart.Position - arm.Position).Magnitude
                elseif self.Name == "SetNetworkOwner" then
                    args[1] = targetPart
                    args[2] = arm.CFrame:ToObjectSpace(targetPart.CFrame)
                elseif self.Name == "DestroyGrabLine" then
                    args[1] = targetPart
                end

                return oldNamecall(self, table.unpack(args))
            end)
            if not ok then
                return oldNamecall(self, ...)
            end
        end)
        setreadonly(mt, true)
    end)
end

-- Hook 2: Mouse.Target / Hit
if hasMeta then
    pcall(function()
        local mt = getrawmetatable(Mouse)
        if mt and mt.__index then
            local old = mt.__index
            setreadonly(mt, false)
            mt.__index = newcclosure(function(self, key)
                if self == Mouse then
                    local t = currentHead or mobileHead
                    if t then
                        if key == "Target" then return t end
                        if key == "Hit"    then return t.CFrame end
                    end
                end
                return old(self, key)
            end)
            setreadonly(mt, true)
        end
    end)
end

-- Manual fire
local manualTargetPart = nil
local manualArm = nil
local manualGrabActive = false
local manualGrabConn = nil

local function startManualGrab(targetPart, arm)
    if manualGrabConn then manualGrabConn:Disconnect(); manualGrabConn = nil end
    manualTargetPart = targetPart
    manualArm = arm
    manualGrabActive = true

    local GrabEvents = ReplicatedStorage:FindFirstChild("GrabEvents")
    if not GrabEvents then return end
    local createLine = GrabEvents:FindFirstChild("CreateGrabLine")
    local extendLine = GrabEvents:FindFirstChild("ExtendGrabLine")
    local setNet = GrabEvents:FindFirstChild("SetNetworkOwner")
    if not (createLine and extendLine and setNet) then return end

    pcall(function() createLine:FireServer(targetPart, HAND_OFFSET) end)

    manualGrabConn = RunService.Heartbeat:Connect(function()
        if not manualGrabActive then return end
        if not manualTargetPart or not manualTargetPart.Parent
           or not manualArm or not manualArm.Parent then
            manualGrabActive = false
            return
        end
        pcall(function()
            extendLine:FireServer((manualTargetPart.Position - manualArm.Position).Magnitude)
            setNet:FireServer(manualTargetPart, manualArm.CFrame:ToObjectSpace(manualTargetPart.CFrame))
        end)
    end)
end

local function stopManualGrab()
    if not manualGrabActive then return end
    manualGrabActive = false
    if manualGrabConn then manualGrabConn:Disconnect(); manualGrabConn = nil end
    local GrabEvents = ReplicatedStorage:FindFirstChild("GrabEvents")
    if GrabEvents and manualTargetPart then
        local destroyLine = GrabEvents:FindFirstChild("DestroyGrabLine")
        if destroyLine then
            pcall(function() destroyLine:FireServer(manualTargetPart) end)
        end
    end
    manualTargetPart = nil
    manualArm = nil
end

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    local isClick = input.UserInputType == Enum.UserInputType.MouseButton1
    local isTouch = input.UserInputType == Enum.UserInputType.Touch
    if (isClick and Settings.SilentAimEnabled) or (isTouch and Settings.MobileSilentAimEnabled) then
        local target = currentTarget or mobileTarget
        if target and target.Character then
            local targetPart = findTargetPart(target.Character)
            local arm = findLocalArm()
            if targetPart and arm then
                task.delay(0.03, function()
                    startManualGrab(targetPart, arm)
                end)
            end
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
       or input.UserInputType == Enum.UserInputType.Touch then
        stopManualGrab()
    end
end)

-- ============================================================
--  ESP
-- ============================================================
local espList = {}

local function removeESP(p)
    if espList[p] then
        for _, o in pairs(espList[p]) do
            safeCall(function() if o and o.Parent then o:Destroy() end end)
        end
        espList[p] = nil
    end
end

local function createESP(p)
    if p == LocalPlayer then return end
    local char = p.Character
    if not char then return end
    removeESP(p)

    local hl = Instance.new("Highlight")
    hl.Name = "E_" .. math.random(100, 999)
    hl.FillTransparency = 1
    hl.OutlineTransparency = 0
    hl.OutlineColor = C3(Settings.ESPColor)
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = char
    hl.Parent = ScreenGui

    local head = char:FindFirstChild("Head")
    local nameBillboard, nameLabel = nil, nil

    if head then
        nameBillboard = Instance.new("BillboardGui")
        nameBillboard.Name = "ESP_Name_" .. math.random(100, 999)
        nameBillboard.Size = UDim2.new(0, 130, 0, 28)
        nameBillboard.StudsOffset = Vector3.new(0, 2.6, 0)
        nameBillboard.AlwaysOnTop = true
        nameBillboard.Adornee = head
        nameBillboard.Parent = ScreenGui
        nameBillboard.Enabled = Settings.ESPShowUsername

        nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, 0, 1, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = p.DisplayName .. " (@" .. p.Name .. ")"
        nameLabel.TextColor3 = C3(Settings.ESPColor)
        nameLabel.TextStrokeTransparency = 0.5
        nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 16
        nameLabel.Parent = nameBillboard
    end

    espList[p] = {hl, nameBillboard, nameLabel}
end

local function toggleESP(on)
    Settings.ESPEnabled = on
    if on then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                if p.Character then createESP(p)
                else p.CharacterAdded:Once(function()
                    task.wait(0.4); createESP(p)
                end) end
            end
        end
    else
        for p in pairs(espList) do removeESP(p) end
    end
end

Players.PlayerRemoving:Connect(function(p) removeESP(p) end)
Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        if Settings.ESPEnabled then
            task.wait(0.4); createESP(p)
        end
    end)
end)

task.spawn(function()
    while true do
        task.wait(1.5)
        if Settings.ESPEnabled then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    local e = espList[p]
                    if e and e[1] and e[1].Parent then
                        e[1].OutlineColor = C3(Settings.ESPColor)
                        e[1].Adornee = p.Character
                        if e[3] then
                            e[3].Text = p.DisplayName .. " (@" .. p.Name .. ")"
                            e[3].TextColor3 = C3(Settings.ESPColor)
                            e[3].TextSize = 16
                            e[2].Enabled = Settings.ESPShowUsername
                        end
                    else
                        createESP(p)
                    end
                end
            end
        end
    end
end)

-- ============================================================
--  ANTI AFK
-- ============================================================
local antiAFKConn = nil
local antiAFKActive = false

local function enableAntiAFK()
    if antiAFKActive then return end
    antiAFKActive = true
    antiAFKConn = LocalPlayer.Idled:Connect(function()
        pcall(function()
            local VUser = game:GetService("VirtualUser")
            VUser:CaptureController()
            VUser:ClickButton2(Vector2.new(0, 0))
            task.wait(1)
            VUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
        end)
        notify("Anti AFK", "Still active — kick prevented")
    end)
    notify("Anti AFK", "Enabled — you won't be kicked")
end

local function disableAntiAFK()
    if not antiAFKActive then return end
    antiAFKActive = false
    if antiAFKConn then antiAFKConn:Disconnect(); antiAFKConn = nil end
    notify("Anti AFK", "Disabled")
end

-- ============================================================
--  ANTI LAG
-- ============================================================
local antiLagBackup = {particles = {}, beams = {}, trails = {}, lights = {}, decals = {}, sounds = {}}
local antiLagActive = false

local function scanAndReduce(obj)
    if not obj then return end
    if obj:IsA("ParticleEmitter") then
        if not antiLagBackup.particles[obj] then
            antiLagBackup.particles[obj] = {rate = obj.Rate, enabled = obj.Enabled}
        end
        obj.Rate = 0; obj.Enabled = false
    elseif obj:IsA("Beam") then
        if not antiLagBackup.beams[obj] then
            antiLagBackup.beams[obj] = {enabled = obj.Enabled}
        end
        obj.Enabled = false
    elseif obj:IsA("Trail") then
        if not antiLagBackup.trails[obj] then
            antiLagBackup.trails[obj] = {enabled = obj.Enabled}
        end
        obj.Enabled = false
    elseif obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
        if not antiLagBackup.lights[obj] then
            antiLagBackup.lights[obj] = {enabled = obj.Enabled}
        end
        obj.Enabled = false
    elseif obj:IsA("Decal") or obj:IsA("Texture") then
        if not antiLagBackup.decals[obj] then
            antiLagBackup.decals[obj] = {transparency = obj.Transparency}
        end
        obj.Transparency = 1
    elseif obj:IsA("Sound") then
        if not antiLagBackup.sounds[obj] then
            antiLagBackup.sounds[obj] = {volume = obj.Volume}
        end
        obj.Volume = 0
    end
end

local antiLagConn = nil

local function enableAntiLag()
    if antiLagActive then return end
    antiLagActive = true

    safeCall(function()
        Lighting.GlobalShadows = false
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        Lighting.Brightness = 1
        Lighting.FogEnd = 0
        for _, e in ipairs(Lighting:GetChildren()) do
            if e:IsA("PostEffect") then e.Enabled = false end
        end
        pcall(function()
            workspace.Terrain.WaterWaveSize = 0
            workspace.Terrain.WaterWaveSpeed = 0
            workspace.Terrain.WaterReflectance = 0
            workspace.Terrain.WaterTransparency = 1
        end)
        for _, obj in ipairs(workspace:GetDescendants()) do
            scanAndReduce(obj)
        end
    end)

    antiLagConn = workspace.DescendantAdded:Connect(function(obj)
        if antiLagActive then
            task.defer(function()
                if obj and obj.Parent then scanAndReduce(obj) end
            end)
        end
    end)

    notify("Anti Lag ON", "Smooth gameplay, even at high ping")
end

local function disableAntiLag()
    if not antiLagActive then return end
    antiLagActive = false
    if antiLagConn then antiLagConn:Disconnect(); antiLagConn = nil end

    safeCall(function()
        Lighting.GlobalShadows = true
        Lighting.EnvironmentDiffuseScale = 1
        Lighting.EnvironmentSpecularScale = 1
        Lighting.Brightness = 2
        for obj, d in pairs(antiLagBackup.particles) do
            if obj and obj.Parent then obj.Rate = d.rate; obj.Enabled = d.enabled end
        end
        for obj, d in pairs(antiLagBackup.beams) do
            if obj and obj.Parent then obj.Enabled = d.enabled end
        end
        for obj, d in pairs(antiLagBackup.trails) do
            if obj and obj.Parent then obj.Enabled = d.enabled end
        end
        for obj, d in pairs(antiLagBackup.lights) do
            if obj and obj.Parent then obj.Enabled = d.enabled end
        end
        for obj, d in pairs(antiLagBackup.decals) do
            if obj and obj.Parent then obj.Transparency = d.transparency end
        end
        for obj, d in pairs(antiLagBackup.sounds) do
            if obj and obj.Parent then obj.Volume = d.volume end
        end
    end)

    antiLagBackup = {particles = {}, beams = {}, trails = {}, lights = {}, decals = {}, sounds = {}}
    notify("Anti Lag OFF", "Effects restored")
end

-- ============================================================
--  FOV & POTATO
-- ============================================================
local function setFOV(v)
    safeCall(function() Camera.FieldOfView = v end)
end

local savedEffects = {}
local function enablePotato()
    safeCall(function()
        Lighting.GlobalShadows = false
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        Lighting.Brightness = 1
        for _, e in ipairs(Lighting:GetChildren()) do
            if e:IsA("PostEffect") then
                savedEffects[e] = e.Enabled
                e.Enabled = false
            end
        end
    end)
    notify("Potato Mode ON", "Graphics reduced for FPS")
end

local function disablePotato()
    safeCall(function()
        Lighting.GlobalShadows = true
        Lighting.EnvironmentDiffuseScale = 1
        Lighting.EnvironmentSpecularScale = 1
        Lighting.Brightness = 2
        for e, en in pairs(savedEffects) do
            if e and e.Parent then e.Enabled = en end
        end
        savedEffects = {}
    end)
    notify("Potato Mode OFF", "Graphics restored")
end

-- ============================================================
--  TABS SETUP
-- ============================================================
local MainB, MainI, MainL, MainS = makeTabBtn("Main",   "⌂")
local AimB,  AimI,  AimL,  AimS  = makeTabBtn("Aim",    "◎")
local MobB,  MobI,  MobL,  MobS  = makeTabBtn("MobAim", "▣")
local EspB,  EspI,  EspL,  EspS  = makeTabBtn("ESP",    "◉")
local ExtB,  ExtI,  ExtL,  ExtS  = makeTabBtn("Extra",  "✦")

local MainP = makePage(); local AimP = makePage(); local MobP = makePage()
local EspP  = makePage(); local ExtP = makePage()

registerTab("Main",   MainB, MainI, MainL, MainS, MainP)
registerTab("Aim",    AimB,  AimI,  AimL,  AimS,  AimP)
registerTab("MobAim", MobB,  MobI,  MobL,  MobS,  MobP)
registerTab("ESP",    EspB,  EspI,  EspL,  EspS,  EspP)
registerTab("Extra",  ExtB,  ExtI,  ExtL,  ExtS,  ExtP)

MainB.MouseButton1Click:Connect(function() switchTab("Main")   end)
AimB.MouseButton1Click:Connect(function()  switchTab("Aim")    end)
MobB.MouseButton1Click:Connect(function()  switchTab("MobAim") end)
EspB.MouseButton1Click:Connect(function()  switchTab("ESP")    end)
ExtB.MouseButton1Click:Connect(function()  switchTab("Extra")  end)

switchTab("Main")

-- ============================================================
--  MAIN PAGE
-- ============================================================
makeInfo(MainP,
    "★ WoLF HUB v2.2\n" ..
    "SilentAim • ESP • Anti AFK • Anti Lag\n" ..
    "FOV 120 • Potato • Named Configs", 58)

makeInfo(MainP,
    "SilentAim redirects GrabEvents remotes.\n" ..
    "Click/tap anywhere in circle → target grabbed.", 46)

makeInfo(MainP,
    "⌂  Drag header to move\n" ..
    "─  Minimize to WoLF HUB bar\n" ..
    "⌨  Right-Shift toggles UI", 54)

-- ============================================================
--  PC SILENT AIM PAGE
-- ============================================================
makeToggle(AimP, "Enable SilentAim (PC)", Settings.SilentAimEnabled, function(v)
    Settings.SilentAimEnabled = v
    if v then notify("SilentAim PC", "Click anywhere in circle → target grabbed") end
end)
makeToggle(AimP, "Show Aim Circle", Settings.CircleVisible, function(v)
    Settings.CircleVisible = v
end)
makeSlider(AimP, "Circle Size", 60, 400, Settings.CircleSize, function(v)
    Settings.CircleSize = v
end)
makeColorPicker(AimP, "Circle Color", Settings.CircleColor, function(c)
    Settings.CircleColor = c
end)
makeSlider(AimP, "Circle Opacity %", 10, 90, Settings.CircleOpacity, function(v)
    Settings.CircleOpacity = v
end)
makeInfo(AimP,
    "Redirects CreateGrabLine / ExtendGrabLine /\n" ..
    "SetNetworkOwner / DestroyGrabLine to your target.", 46)

-- ============================================================
--  MOBILE SILENT AIM PAGE
-- ============================================================
makeToggle(MobP, "Enable SilentAim (Mobile)", Settings.MobileSilentAimEnabled, function(v)
    Settings.MobileSilentAimEnabled = v
    if v then notify("SilentAim Mobile", "Tap anywhere in circle → target grabbed") end
end)
makeToggle(MobP, "Show Mobile Circle", Settings.MobileCircleVisible, function(v)
    Settings.MobileCircleVisible = v
end)
makeSlider(MobP, "Mobile Circle Size", 60, 400, Settings.MobileCircleSize, function(v)
    Settings.MobileCircleSize = v
end)
makeColorPicker(MobP, "Mobile Circle Color", Settings.MobileCircleColor, function(c)
    Settings.MobileCircleColor = c
end)
makeSlider(MobP, "Mobile Opacity %", 10, 90, Settings.MobileCircleOpacity, function(v)
    Settings.MobileCircleOpacity = v
end)
makeInfo(MobP, "Circle centered on screen.\nTap anywhere → nearest target grabbed via remotes.", 40)

-- ============================================================
--  ESP PAGE
-- ============================================================
makeToggle(EspP, "Enable Player ESP", Settings.ESPEnabled, function(v)
    toggleESP(v)
end)
makeToggle(EspP, "Show Username on ESP", Settings.ESPShowUsername, function(v)
    Settings.ESPShowUsername = v
    for _, e in pairs(espList) do
        if e[2] then e[2].Enabled = v end
    end
end)
makeColorPicker(EspP, "ESP Outline Color", Settings.ESPColor, function(c)
    Settings.ESPColor = c
    for _, e in pairs(espList) do
        if e[1] and e[1].Parent then
            safeCall(function() e[1].OutlineColor = C3(c) end)
        end
        if e[3] then e[3].TextColor3 = C3(c) end
    end
end)
makeInfo(EspP, "Outline-only highlight, visible through walls.\nUsername shown above head when enabled.", 42)

-- ============================================================
--  EXTRA PAGE
-- ============================================================
makeToggle(ExtP, "Anti Lag (smooth even at high ping)", Settings.AntiLagEnabled, function(v)
    Settings.AntiLagEnabled = v
    if v then enableAntiLag() else disableAntiLag() end
end)

makeToggle(ExtP, "Anti AFK", Settings.AntiAFKEnabled, function(v)
    Settings.AntiAFKEnabled = v
    if v then enableAntiAFK() else disableAntiAFK() end
end)

makeToggle(ExtP, "120 FOV", Settings.FOV120Enabled, function(v)
    Settings.FOV120Enabled = v
    if v then
        Settings.OriginalFOV = Camera.FieldOfView
        setFOV(120)
        notify("FOV 120", "Widened")
    else
        setFOV(Settings.OriginalFOV or 70)
        notify("FOV Restored", "Back to normal")
    end
end)

makeToggle(ExtP, "Potato Mode (FPS Boost)", Settings.PotatoModeEnabled, function(v)
    Settings.PotatoModeEnabled = v
    if v then enablePotato() else disablePotato() end
end)

local cfgHeader = Instance.new("TextLabel")
cfgHeader.Size = UDim2.new(1, -4, 0, 22)
cfgHeader.BackgroundTransparency = 1
cfgHeader.Text = "◆ CONFIG"
cfgHeader.TextColor3 = T.Text; cfgHeader.Font = Enum.Font.GothamBold
cfgHeader.TextSize = 11; cfgHeader.TextXAlignment = Enum.TextXAlignment.Left
cfgHeader.Parent = ExtP

local nameFrame, nameBox = makeTextBox(ExtP, "Config Name", Settings.ConfigName, function(v)
    Settings.ConfigName = (v ~= "" and v) or "default"
    saveConfig()
end)

makeButton(ExtP, "💾  Save Current Config", function()
    if nameBox then Settings.ConfigName = (nameBox.Text ~= "" and nameBox.Text) or "default" end
    saveConfig()
    notify("Saved", "Config: " .. Settings.ConfigName)
end)

makeButton(ExtP, "📂  Load Current Config", function()
    if nameBox then Settings.ConfigName = (nameBox.Text ~= "" and nameBox.Text) or "default" end
    loadConfig()
    notify("Loaded", "Config: " .. Settings.ConfigName)
end)

local cfgList = Instance.new("ScrollingFrame")
cfgList.Size = UDim2.new(1, -4, 0, 130)
cfgList.BackgroundColor3 = T.Bg3
cfgList.BorderSizePixel = 0
cfgList.ScrollBarThickness = 2
cfgList.ScrollBarImageColor3 = T.Accent
cfgList.CanvasSize = UDim2.new(0, 0, 0, 0)
cfgList.AutomaticCanvasSize = Enum.AutomaticSize.Y
cfgList.Parent = ExtP

local cfgListC = Instance.new("UICorner"); cfgListC.CornerRadius = UDim.new(0, 8); cfgListC.Parent = cfgList
local cfgListS = Instance.new("UIStroke"); cfgListS.Color = T.Stroke; cfgListS.Thickness = 1; cfgListS.Parent = cfgList

local cfgListL = Instance.new("UIListLayout")
cfgListL.SortOrder = Enum.SortOrder.LayoutOrder
cfgListL.Padding = UDim.new(0, 3); cfgListL.Parent = cfgList

local cfgPad = Instance.new("UIPadding")
cfgPad.PaddingTop = UDim.new(0, 5); cfgPad.PaddingBottom = UDim.new(0, 5)
cfgPad.PaddingLeft = UDim.new(0, 5); cfgPad.PaddingRight = UDim.new(0, 5)
cfgPad.Parent = cfgList

local function refreshConfigList()
    for _, c in ipairs(cfgList:GetChildren()) do
        if c:IsA("TextButton") or c:IsA("TextLabel") then c:Destroy() end
    end
    local list = listConfigs()
    if #list == 0 then
        local empty = Instance.new("TextLabel")
        empty.Size = UDim2.new(1, 0, 0, 24)
        empty.BackgroundTransparency = 1
        empty.Text = "  (no saved configs)"
        empty.TextColor3 = T.TextMute
        empty.Font = Enum.Font.Gotham; empty.TextSize = 10
        empty.TextXAlignment = Enum.TextXAlignment.Left
        empty.Parent = cfgList
        return
    end
    for _, name in ipairs(list) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 26)
        btn.BackgroundColor3 = T.Element
        btn.Text = "  ▸  " .. name
        btn.TextColor3 = T.Text
        btn.Font = Enum.Font.Gotham; btn.TextSize = 10
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.BorderSizePixel = 0; btn.AutoButtonColor = false
        btn.Parent = cfgList
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 6); bc.Parent = btn
        btn.MouseButton1Click:Connect(function()
            Settings.ConfigName = name
            if nameBox then nameBox.Text = name end
            loadConfig()
            notify("Loaded", name)
        end)
        btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TI.Fast, {BackgroundColor3 = T.ElementHi}):Play()
        end)
        btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TI.Fast, {BackgroundColor3 = T.Element}):Play()
        end)
    end
end

makeButton(ExtP, "🔄  Refresh Config List", function()
    refreshConfigList()
end)

task.defer(refreshConfigList)

-- ============================================================
--  DRAG SYSTEM
-- ============================================================
local dragging = false
local dragStart = nil
local startPos = nil

local function isOverHeaderButton(pos)
    for _, b in ipairs({MinBtn, CloseBtn}) do
        local ap = b.AbsolutePosition
        local as = b.AbsoluteSize
        if pos.X >= ap.X and pos.X <= ap.X + as.X
           and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y then
            return true
        end
    end
    return false
end

local function clampWindow(x, y)
    local v = Camera.ViewportSize
    local s = MainWindow.AbsoluteSize
    local maxX = math.max(0, v.X - s.X)
    local maxY = math.max(topMargin, v.Y - 40)
    return math.clamp(x, 0, maxX), math.clamp(y, topMargin, maxY)
end

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
       or input.UserInputType == Enum.UserInputType.Touch then
        local p = Vector2.new(input.Position.X, input.Position.Y)
        if isOverHeaderButton(p) then return end
        dragging = true
        dragStart = p
        startPos = Vector2.new(MainWindow.Position.X.Offset, MainWindow.Position.Y.Offset)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
       and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local cur = Vector2.new(input.Position.X, input.Position.Y)
    local delta = cur - dragStart
    local nx, ny = clampWindow(startPos.X + delta.X, startPos.Y + delta.Y)
    MainWindow.Position = UDim2.new(0, nx, 0, ny)
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
       or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- ============================================================
--  MINIMIZE / RESTORE
-- ============================================================
local isMinimized = false
local preMinPos, preMinSize = nil, nil
local MINI_W, MINI_H = 160, 38

local function minimizeUI()
    if isMinimized then return end
    isMinimized = true
    Settings.Minimized = true

    preMinPos  = Vector2.new(MainWindow.Position.X.Offset, MainWindow.Position.Y.Offset)
    preMinSize = Vector2.new(MainWindow.AbsoluteSize.X, MainWindow.AbsoluteSize.Y)

    TweenService:Create(TabBar, TI.Fast, {BackgroundTransparency = 1}):Play()
    TweenService:Create(Content, TI.Fast, {BackgroundTransparency = 1}):Play()
    for _, d in pairs(tabs) do
        TweenService:Create(d.page, TI.Fast, {BackgroundTransparency = 1}):Play()
    end
    task.delay(0.15, function()
        TabBar.Visible = false
        Content.Visible = false
    end)

    local miniX = math.floor((Camera.ViewportSize.X - MINI_W) / 2)
    local miniY = 16

    TweenService:Create(MainWindow,
        TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.In),
        {Size = UDim2.new(0, MINI_W, 0, MINI_H),
         Position = UDim2.new(0, miniX, 0, miniY)}):Play()
    TweenService:Create(mwS, TI.Fast, {Transparency = 1}):Play()

    task.delay(0.42, function()
        MainWindow.Visible = false
        MiniBar.Position = UDim2.new(0.5, 0, 0, -50)
        MiniBar.Visible = true
        TweenService:Create(MiniBar, TI.Bounce,
            {Position = UDim2.new(0.5, 0, 0, 16)}):Play()
    end)
end

local function restoreUI()
    if not isMinimized then return end
    isMinimized = false
    Settings.Minimized = false

    TweenService:Create(MiniBar, TI.Fast, {Position = UDim2.new(0.5, 0, 0, -50)}):Play()
    task.delay(0.2, function() MiniBar.Visible = false end)

    local miniX = math.floor((Camera.ViewportSize.X - MINI_W) / 2)
    local miniY = 16

    MainWindow.Visible = true
    MainWindow.Size = UDim2.new(0, MINI_W, 0, MINI_H)
    MainWindow.Position = UDim2.new(0, miniX, 0, miniY)
    mwS.Transparency = 1

    local tX = preMinPos and preMinPos.X or startX
    local tY = preMinPos and preMinPos.Y or startY
    local tW = preMinSize and preMinSize.X or winW
    local tH = preMinSize and preMinSize.Y or winH

    TweenService:Create(MainWindow, TI.Bounce, {
        Size = UDim2.new(0, tW, 0, tH),
        Position = UDim2.new(0, tX, 0, tY),
    }):Play()
    TweenService:Create(mwS, TI.Fast, {Transparency = 0}):Play()

    task.delay(0.25, function()
        TabBar.Visible = true
        Content.Visible = true
        TabBar.BackgroundTransparency = 1
        Content.BackgroundTransparency = 1
        for _, d in pairs(tabs) do
            TweenService:Create(d.page, TI.Fast, {BackgroundTransparency = 1}):Play()
        end
    end)
    notify("WoLF HUB", "UI restored")
end

MinBtn.MouseButton1Click:Connect(minimizeUI)

MiniBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
       or input.UserInputType == Enum.UserInputType.Touch then
        restoreUI()
    end
end)

CloseBtn.MouseButton1Click:Connect(function()
    saveConfig()
    stopManualGrab()
    for p in pairs(espList) do removeESP(p) end
    if antiAFKConn then antiAFKConn:Disconnect() end
    if antiLagConn then antiLagConn:Disconnect() end
    if Settings.AntiLagEnabled then disableAntiLag() end

    TweenService:Create(MainWindow,
        TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In),
        {Size = UDim2.new(0, 0, 0, 0),
         Position = UDim2.new(0, startX + winW/2, 0, startY + winH/2)}):Play()
    task.delay(0.35, function()
        ScreenGui:Destroy()
        print("WoLF HUB closed.")
    end)
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        if isMinimized then restoreUI() else minimizeUI() end
    end
end)

-- ============================================================
--  APPLY LOADED SETTINGS
-- ============================================================
if Settings.Minimized then
    MainWindow.Visible = false
    MiniBar.Position = UDim2.new(0.5, 0, 0, 16)
    MiniBar.Visible = true
    isMinimized = true
end

if Settings.FOV120Enabled then
    Settings.OriginalFOV = Camera.FieldOfView
    setFOV(120)
end
if Settings.ESPEnabled then task.defer(function() toggleESP(true) end) end
if Settings.PotatoModeEnabled then task.defer(enablePotato) end
if Settings.AntiAFKEnabled then task.defer(enableAntiAFK) end
if Settings.AntiLagEnabled then task.defer(enableAntiLag) end

updateCircles()

-- ============================================================
--  MAIN LOOP
-- ============================================================
RunService.RenderStepped:Connect(function()
    local mx, my = Mouse.X, Mouse.Y
    PC_Circle.Position   = UDim2.new(0, mx, 0, my)
    PC_Ring.Position     = UDim2.new(0, mx, 0, my)
    PC_CrossV.Position   = UDim2.new(0, mx, 0, my)
    PC_CrossH.Position   = UDim2.new(0, mx, 0, my)

    if Settings.SilentAimEnabled then
        currentTarget = findTargetPC(Vector2.new(mx, my))
        currentHead   = currentTarget and getPlayerHead(currentTarget) or nil
    else
        currentTarget, currentHead = nil, nil
    end

    if Settings.MobileSilentAimEnabled then
        mobileTarget = findTargetMobile()
        mobileHead   = mobileTarget and getPlayerHead(mobileTarget) or nil
    else
        mobileTarget, mobileHead = nil, nil
    end

    updateCircles()
end)

print("╔══════════════════════════════════════╗")
print("║      ★  WoLF HUB v2.2  ★             ║")
print("║  FTAP — Remote-based SilentAim       ║")
print("║  PC + Mobile  |  Universal Executor   ║")
print("╚══════════════════════════════════════╝")

task.delay(2.6, function()
    notify("WoLF HUB v2.2", "SilentAim uses GrabEvents remotes")
end)
