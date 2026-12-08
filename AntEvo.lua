-- [[ MEKNOYU HUB - SIMULATOR / ACTION UTILITY ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- State fitur
local states = {
    autoRebirth = false,
    autoEvolve = false,
    autoCollect = false,
    autoBite = false,
    espPlayers = false,
    espMob = false,
    speed = false,
    antiAfk = false
}

local espPlayerObjects = {}
local espMobObjects = {}
local remoteCache = {}
local walkSpeedValue = 36
local antiAfkConn = nil

-- // PARENT GUI AMAN //
local function getParentGui()
    if gethui then
        local ok, res = pcall(gethui)
        if ok and res then return res end
    end
    local okCore, resCore = pcall(function() return CoreGui end)
    if okCore and resCore then return resCore end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- Bersihkan GUI lama jika di-execute ulang
local parentGui = getParentGui()
local oldGui = parentGui:FindFirstChild("MeknoyuHubGui")
if oldGui then oldGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MeknoyuHubGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = parentGui

-- // MAIN WINDOW //
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 340, 0, 162)
mainFrame.Position = UDim2.new(0.5, -170, 0.5, -81)
mainFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)

local mainStroke = Instance.new("UIStroke", mainFrame)
mainStroke.Thickness = 1.6
mainStroke.Color = Color3.fromRGB(255, 0, 128)

local bgGrad = Instance.new("UIGradient", mainFrame)
bgGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 45, 58)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 22, 28))
})
bgGrad.Rotation = 135

-- Header
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -70, 0, 34)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Meknoyu Hub"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 15
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = mainFrame

-- Minimize Button (-)
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 24, 0, 24)
minBtn.Position = UDim2.new(1, -58, 0, 5)
minBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 62)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.Parent = mainFrame
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 5)

-- Close Button (X)
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -30, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(65, 35, 45)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 80, 110)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Parent = mainFrame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)

-- Tombol buka kembali saat diminimize
local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 115, 0, 30)
openBtn.Position = UDim2.new(0.5, -57, 0.12, 0)
openBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
openBtn.Text = "Meknoyu Hub"
openBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 12
openBtn.Visible = false
openBtn.Active = true
openBtn.Draggable = true
openBtn.Parent = screenGui
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0, 6)
local openStroke = Instance.new("UIStroke", openBtn)
openStroke.Thickness = 1.5
openStroke.Color = Color3.fromRGB(255, 0, 128)

minBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
    openBtn.Visible = true
end)

openBtn.MouseButton1Click:Connect(function()
    openBtn.Visible = false
    mainFrame.Visible = true
end)

-- Container Tombol
local buttonHolder = Instance.new("Frame")
buttonHolder.Size = UDim2.new(1, -24, 1, -44)
buttonHolder.Position = UDim2.new(0, 12, 0, 38)
buttonHolder.BackgroundTransparency = 1
buttonHolder.Parent = mainFrame

local listLayout = Instance.new("UIListLayout", buttonHolder)
listLayout.Padding = UDim.new(0, 6)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- Helper baris 4 tombol
local function createRow4(order)
    local row = Instance.new("Frame")
    row.Name = "Row_" .. tostring(order)
    row.LayoutOrder = order
    row.Size = UDim2.new(1, 0, 0, 34)
    row.BackgroundTransparency = 1
    row.Parent = buttonHolder

    local layout = Instance.new("UIListLayout", row)
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.Padding = UDim.new(0, 5)
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    return row
end

-- Helper buat Toggle Button
local function createToggle(parentRow, text, stateKey, onChanged)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.25, -4, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(48, 48, 60)
    btn.Text = text .. "\nOFF"
    btn.TextColor3 = Color3.fromRGB(230, 230, 240)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 9
    btn.TextWrapped = true
    btn.Parent = parentRow
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local stroke = Instance.new("UIStroke", btn)
    stroke.Thickness = 1
    stroke.Color = Color3.fromRGB(80, 80, 98)

    local function refresh()
        local active = states[stateKey]
        btn.Text = text .. "\n" .. (active and "ON" or "OFF")
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = active and Color3.fromRGB(0, 145, 95) or Color3.fromRGB(48, 48, 60)
        }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.15), {
            Color = active and Color3.fromRGB(60, 235, 155) or Color3.fromRGB(80, 80, 98)
        }):Play()
    end

    btn.MouseButton1Click:Connect(function()
        states[stateKey] = not states[stateKey]
        refresh()
        if onChanged then onChanged(states[stateKey]) end
    end)

    return btn
end

-- ==========================================
--        REMOTE HELPER (ANTREMOTE -> ACTION)
-- ==========================================
local function findRemotesByKeywords(keywords)
    local found = {}
    local searchRoots = { ReplicatedStorage, Workspace }
    for _, root in ipairs(searchRoots) do
        for _, obj in ipairs(root:GetDescendants()) do
            if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
                local lowName = string.lower(obj.Name)
                for _, kw in ipairs(keywords) do
                    if string.find(lowName, kw, 1, true) then
                        table.insert(found, obj)
                        break
                    end
                end
            end
        end
    end
    return found
end

local function getActionRemotes(actionName)
    local key = string.lower(actionName)
    if remoteCache[key] and #remoteCache[key] > 0 then
        local valid = {}
        for _, r in ipairs(remoteCache[key]) do
            if r and r.Parent then
                table.insert(valid, r)
            end
        end
        if #valid > 0 then
            remoteCache[key] = valid
            return valid
        end
    end

    local keywordsMap = {
        rebirth = { "rebirth" },
        evolve = { "evolve", "evo", "upgrade", "ascend" },
        collect = { "collect", "pickup", "grab", "gather", "claim", "coin", "orb" },
        bite = { "bite" }
    }

    local remotes = findRemotesByKeywords(keywordsMap[key] or { key })
    remoteCache[key] = remotes
    return remotes
end

local function getClientOrbsFolder()
    local folder = Workspace:FindFirstChild("ClientOrbs", true)
    if folder then return folder end
    return ReplicatedStorage:FindFirstChild("ClientOrbs", true)
end

local function getOrbPosition(orb)
    if orb:IsA("BasePart") then
        return orb.Position
    elseif orb:IsA("Model") then
        local pivot = orb:GetPivot()
        return pivot.Position
    end
    local part = orb:FindFirstChildWhichIsA("BasePart", true)
    return part and part.Position or nil
end

local function touchOrb(hrp, orb)
    if not hrp or not orb or not orb.Parent then return end
    if orb:IsA("BasePart") then
        pcall(function()
            if firetouchinterest then
                firetouchinterest(hrp, orb, 0)
                task.wait(0.01)
                firetouchinterest(hrp, orb, 1)
            end
        end)
    else
        for _, p in ipairs(orb:GetDescendants()) do
            if p:IsA("BasePart") then
                pcall(function()
                    if firetouchinterest then
                        firetouchinterest(hrp, p, 0)
                        task.wait(0.01)
                        firetouchinterest(hrp, p, 1)
                    end
                end)
            end
        end
    end
end

local function findNearestClientOrb(hrp)
    local folder = getClientOrbsFolder()
    if not folder then return nil end

    local nearestOrb = nil
    local shortestDist = math.huge

    for _, obj in ipairs(folder:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("Model") then
            local pos = getOrbPosition(obj)
            if pos and obj.Parent then
                local dist = (pos - hrp.Position).Magnitude
                if dist < shortestDist then
                    shortestDist = dist
                    nearestOrb = obj
                end
            end
        end
    end

    return nearestOrb
end

local function triggerActionRemote(actionName, ...)
    local remotes = getActionRemotes(actionName)
    local args = { ... }

    for _, remote in ipairs(remotes) do
        pcall(function()
            if remote:IsA("RemoteEvent") then
                if #args > 0 then
                    remote:FireServer(unpack(args))
                else
                    remote:FireServer()
                    remote:FireServer(true)
                    remote:FireServer("All")
                end
            elseif remote:IsA("RemoteFunction") then
                task.spawn(function()
                    pcall(function()
                        if #args > 0 then
                            remote:InvokeServer(unpack(args))
                        else
                            remote:InvokeServer()
                        end
                    end)
                end)
            end
        end)
    end
end

-- ==========================================
--        SPEED & ANTI AFK SYSTEM
-- ==========================================
local function applySpeed(enabled)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function()
            hum.WalkSpeed = enabled and walkSpeedValue or 16
        end)
    end
end

local function setAntiAfk(enabled)
    if antiAfkConn then
        antiAfkConn:Disconnect()
        antiAfkConn = nil
    end
    if enabled then
        antiAfkConn = LocalPlayer.Idled:Connect(function()
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end)
    end
end

RunService.Heartbeat:Connect(function()
    if states.speed then
        applySpeed(true)
    end
end)

-- ==========================================
--        ESP PLAYERS SYSTEM
-- ==========================================
local function clearPlayerEsp(player)
    local data = espPlayerObjects[player]
    if data then
        if data.Highlight then pcall(function() data.Highlight:Destroy() end) end
        if data.Billboard then pcall(function() data.Billboard:Destroy() end) end
        espPlayerObjects[player] = nil
    end
end

local function clearAllPlayerEsp()
    for p in pairs(espPlayerObjects) do
        clearPlayerEsp(p)
    end
end

local function updatePlayerEsp()
    if not states.espPlayers then
        clearAllPlayerEsp()
        return
    end

    local color = Color3.fromRGB(60, 220, 255)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local char = p.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local head = char and char:FindFirstChild("Head")
            local hum = char and char:FindFirstChildOfClass("Humanoid")

            if char and hrp and hum and hum.Health > 0 then
                local data = espPlayerObjects[p]
                if not data or data.Highlight.Parent ~= char then
                    clearPlayerEsp(p)

                    local hl = Instance.new("Highlight")
                    hl.Name = "MeknoyuPlayerESP"
                    hl.Adornee = char
                    hl.FillColor = color
                    hl.OutlineColor = color
                    hl.FillTransparency = 0.45
                    hl.OutlineTransparency = 0
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.Parent = char

                    local bb = Instance.new("BillboardGui")
                    bb.Name = "MeknoyuPlayerTag"
                    bb.Adornee = head or hrp
                    bb.Size = UDim2.new(0, 140, 0, 32)
                    bb.StudsOffset = Vector3.new(0, 2.3, 0)
                    bb.AlwaysOnTop = true
                    bb.Parent = head or hrp

                    local lbl = Instance.new("TextLabel")
                    lbl.Size = UDim2.new(1, 0, 1, 0)
                    lbl.BackgroundTransparency = 1
                    lbl.TextColor3 = color
                    lbl.Font = Enum.Font.GothamBold
                    lbl.TextSize = 12
                    lbl.TextStrokeTransparency = 0.2
                    lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
                    lbl.Parent = bb

                    data = { Highlight = hl, Billboard = bb, Label = lbl }
                    espPlayerObjects[p] = data
                end

                local dist = math.floor((hrp.Position - Camera.CFrame.Position).Magnitude)
                data.Label.Text = string.format("%s [Player]\n%dm", p.Name, dist)
            else
                clearPlayerEsp(p)
            end
        end
    end
end

Players.PlayerRemoving:Connect(clearPlayerEsp)

-- ==========================================
--        ESP MOB (DUMMY / NPC) SYSTEM
-- ==========================================
local function isValidMobModel(model)
    if not model:IsA("Model") then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    if model == LocalPlayer.Character then return false end

    local hum = model:FindFirstChildOfClass("Humanoid")
    local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if hum and hum.Health > 0 and root then
        return true
    end

    local low = string.lower(model.Name)
    if root and (string.find(low, "mob", 1, true) or string.find(low, "dummy", 1, true) or string.find(low, "npc", 1, true) or string.find(low, "enemy", 1, true)) then
        return true
    end

    return false
end

local function clearMobEspEntry(model)
    local data = espMobObjects[model]
    if data then
        if data.Highlight then pcall(function() data.Highlight:Destroy() end) end
        if data.Billboard then pcall(function() data.Billboard:Destroy() end) end
        espMobObjects[model] = nil
    end
end

local function clearAllMobEsp()
    for m in pairs(espMobObjects) do
        clearMobEspEntry(m)
    end
end

local function updateMobEsp()
    if not states.espMob then
        clearAllMobEsp()
        return
    end

    local activeMobs = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if isValidMobModel(obj) then
            activeMobs[obj] = true
            local root = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
            local head = obj:FindFirstChild("Head") or root

            local data = espMobObjects[obj]
            if not data or data.Highlight.Parent ~= obj then
                clearMobEspEntry(obj)

                local color = Color3.fromRGB(255, 165, 35)
                local hl = Instance.new("Highlight")
                hl.Name = "MeknoyuMobESP"
                hl.Adornee = obj
                hl.FillColor = color
                hl.OutlineColor = color
                hl.FillTransparency = 0.45
                hl.OutlineTransparency = 0
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = obj

                local bb = Instance.new("BillboardGui")
                bb.Name = "MeknoyuMobTag"
                bb.Adornee = head
                bb.Size = UDim2.new(0, 140, 0, 32)
                bb.StudsOffset = Vector3.new(0, 2.2, 0)
                bb.AlwaysOnTop = true
                bb.Parent = head

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, 0, 1, 0)
                lbl.BackgroundTransparency = 1
                lbl.TextColor3 = color
                lbl.Font = Enum.Font.GothamBold
                lbl.TextSize = 11
                lbl.TextStrokeTransparency = 0.2
                lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
                lbl.Parent = bb

                data = { Highlight = hl, Billboard = bb, Label = lbl }
                espMobObjects[obj] = data
            end

            local dist = math.floor((root.Position - Camera.CFrame.Position).Magnitude)
            data.Label.Text = string.format("%s [Mob]\n%dm", obj.Name, dist)
        end
    end

    for m in pairs(espMobObjects) do
        if not activeMobs[m] or not m.Parent then
            clearMobEspEntry(m)
        end
    end
end

-- ==========================================
--        AUTO LOOPS
-- ==========================================
task.spawn(function()
    while true do
        if states.autoRebirth then
            triggerActionRemote("Rebirth")
        end
        task.wait(0.3)
    end
end)

task.spawn(function()
    while true do
        if states.autoEvolve then
            triggerActionRemote("Evolve")
        end
        task.wait(0.2)
    end
end)

RunService.Heartbeat:Connect(function()
    if not states.autoCollect then return end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or not hrp or not hum or hum.Health <= 0 then return end

    local targetOrb = findNearestClientOrb(hrp)
    if targetOrb and targetOrb.Parent then
        local orbPos = getOrbPosition(targetOrb)
        if orbPos then
            pcall(function()
                hum:MoveTo(orbPos)
            end)
            if (orbPos - hrp.Position).Magnitude <= 5 then
                touchOrb(hrp, targetOrb)
                triggerActionRemote("Collect", targetOrb.Name)
            end
        end
    else
        triggerActionRemote("Collect")
    end
end)

task.spawn(function()
    while true do
        if states.autoBite then
            triggerActionRemote("Bite")
        end
        task.wait(0.12)
    end
end)

RunService.RenderStepped:Connect(function()
    updatePlayerEsp()
    updateMobEsp()
end)

closeBtn.MouseButton1Click:Connect(function()
    states.autoRebirth = false
    states.autoEvolve = false
    states.autoCollect = false
    states.autoBite = false
    states.espPlayers = false
    states.espMob = false
    states.speed = false
    states.antiAfk = false
    setAntiAfk(false)
    applySpeed(false)
    clearAllPlayerEsp()
    clearAllMobEsp()
    screenGui:Destroy()
end)

-- ==========================================
--        TOMBOL-TOMBOL UI
-- ==========================================
local row1 = createRow4(1)
createToggle(row1, "Auto Rebirth", "autoRebirth", nil)
createToggle(row1, "Auto Evolve", "autoEvolve", nil)
createToggle(row1, "Auto Collect", "autoCollect", nil)
createToggle(row1, "Auto Bite", "autoBite", nil)

local row2 = createRow4(2)
createToggle(row2, "Esp Players", "espPlayers", function(active)
    if not active then clearAllPlayerEsp() end
end)
createToggle(row2, "Esp Mob", "espMob", function(active)
    if not active then clearAllMobEsp() end
end)
createToggle(row2, "Speed", "speed", function(active)
    applySpeed(active)
end)
createToggle(row2, "Anti Afk", "antiAfk", function(active)
    setAntiAfk(active)
end)
