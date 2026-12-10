-- [[ MEKNOYU HUB - BACKROOMS ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- State fitur
local states = {
    autoInteract = false,
    autoShootEntity = false,
    noclip = false,
    espEntities = false,
    espItems = false,
    espExits = false,
    espPlayers = false,
    speed = false,
    infJump = false,
    fullBright = false,
    noFog = false,
    antiAfk = false
}

local walkSpeedValue = 24
local remoteCache = {}
local antiAfkConn = nil
local infJumpConn = nil
local noclipConn = nil
local espCache = {}
local savedLighting = {}

local entityKeywords = {
    "entity", "smiler", "skin", "stealer", "hound", "partygoer",
    "bacteria", "hound", "faceling", "wretch", "stalker", "monster",
    "creature", "demon", "beast", "horror"
}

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
mainFrame.Size = UDim2.new(0, 360, 0, 252)
mainFrame.Position = UDim2.new(0.5, -180, 0.5, -126)
mainFrame.BackgroundColor3 = Color3.fromRGB(26, 24, 16)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)

local mainStroke = Instance.new("UIStroke", mainFrame)
mainStroke.Thickness = 1.6
mainStroke.Color = Color3.fromRGB(235, 200, 65)

local bgGrad = Instance.new("UIGradient", mainFrame)
bgGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(58, 52, 26)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 17, 12))
})
bgGrad.Rotation = 135

-- Header
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -80, 0, 34)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Meknoyu Hub"
titleLabel.TextColor3 = Color3.fromRGB(255, 225, 95)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = mainFrame

-- Minimize Button (-)
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 24, 0, 24)
minBtn.Position = UDim2.new(1, -58, 0, 5)
minBtn.BackgroundColor3 = Color3.fromRGB(52, 48, 34)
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
closeBtn.BackgroundColor3 = Color3.fromRGB(65, 32, 46)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 80, 110)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Parent = mainFrame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)

-- Tombol buka kembali saat diminimize
local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 125, 0, 30)
openBtn.Position = UDim2.new(0.5, -62, 0.12, 0)
openBtn.BackgroundColor3 = Color3.fromRGB(30, 28, 18)
openBtn.Text = "Meknoyu Hub"
openBtn.TextColor3 = Color3.fromRGB(255, 225, 95)
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 12
openBtn.Visible = false
openBtn.Active = true
openBtn.Draggable = true
openBtn.Parent = screenGui
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0, 6)
local openStroke = Instance.new("UIStroke", openBtn)
openStroke.Thickness = 1.5
openStroke.Color = Color3.fromRGB(235, 200, 65)

minBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
    openBtn.Visible = true
end)

openBtn.MouseButton1Click:Connect(function()
    openBtn.Visible = false
    mainFrame.Visible = true
end)

-- Container Tombol
local buttonHolder = Instance.new("ScrollingFrame")
buttonHolder.Size = UDim2.new(1, -20, 1, -42)
buttonHolder.Position = UDim2.new(0, 10, 0, 36)
buttonHolder.BackgroundTransparency = 1
buttonHolder.ScrollBarThickness = 3
buttonHolder.CanvasSize = UDim2.new(0, 0, 0, 250)
buttonHolder.Parent = mainFrame

local listLayout = Instance.new("UIListLayout", buttonHolder)
listLayout.Padding = UDim.new(0, 6)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder

listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    buttonHolder.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 8)
end)

-- Helper baris 4 tombol
local function createRow4(order)
    local row = Instance.new("Frame")
    row.Name = "Row_" .. tostring(order)
    row.LayoutOrder = order
    row.Size = UDim2.new(1, -4, 0, 36)
    row.BackgroundTransparency = 1
    row.Parent = buttonHolder

    local layout = Instance.new("UIListLayout", row)
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.Padding = UDim.new(0, 5)
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    return row
end

-- Helper Toggle Button
local function createToggle(parentRow, text, stateKey, onChanged)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.25, -4, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(48, 46, 34)
    btn.Text = text .. "\nOFF"
    btn.TextColor3 = Color3.fromRGB(245, 242, 225)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 8
    btn.TextWrapped = true
    btn.Parent = parentRow
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local stroke = Instance.new("UIStroke", btn)
    stroke.Thickness = 1
    stroke.Color = Color3.fromRGB(108, 98, 58)

    local function refresh()
        local active = states[stateKey]
        btn.Text = text .. "\n" .. (active and "ON" or "OFF")
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = active and Color3.fromRGB(0, 145, 95) or Color3.fromRGB(48, 46, 34)
        }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.15), {
            Color = active and Color3.fromRGB(60, 235, 155) or Color3.fromRGB(108, 98, 58)
        }):Play()
    end

    btn.MouseButton1Click:Connect(function()
        states[stateKey] = not states[stateKey]
        refresh()
        if onChanged then onChanged(states[stateKey]) end
    end)

    return btn
end

-- Helper Action Button
local function createActionBtn(parentRow, text, onClick)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.25, -4, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(66, 56, 26)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 244, 195)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 8
    btn.TextWrapped = true
    btn.Parent = parentRow
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local stroke = Instance.new("UIStroke", btn)
    stroke.Thickness = 1
    stroke.Color = Color3.fromRGB(235, 195, 65)

    btn.MouseButton1Click:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.08), { BackgroundColor3 = Color3.fromRGB(185, 140, 20) }):Play()
        task.delay(0.12, function()
            if btn and btn.Parent then
                TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(66, 56, 26) }):Play()
            end
        end)
        if onClick then onClick(btn) end
    end)

    return btn
end

-- ==========================================
--        BACKROOMS HELPERS
-- ==========================================
local function findRemotesByKeywords(keywords)
    local key = table.concat(keywords, "_")
    if remoteCache[key] and #remoteCache[key] > 0 then
        local valid = {}
        for _, r in ipairs(remoteCache[key]) do
            if r and r.Parent then table.insert(valid, r) end
        end
        if #valid > 0 then
            remoteCache[key] = valid
            return valid
        end
    end

    local found = {}
    local roots = { ReplicatedStorage, Workspace }
    for _, root in ipairs(roots) do
        for _, obj in ipairs(root:GetDescendants()) do
            if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
                local low = string.lower(obj.Name)
                for _, kw in ipairs(keywords) do
                    if string.find(low, kw, 1, true) then
                        table.insert(found, obj)
                        break
                    end
                end
            end
        end
    end

    remoteCache[key] = found
    return found
end

local function fireKeywordRemotes(keywords, ...)
    local remotes = findRemotesByKeywords(keywords)
    local args = { ... }

    for _, remote in ipairs(remotes) do
        pcall(function()
            if remote:IsA("RemoteEvent") then
                if #args > 0 then
                    remote:FireServer(unpack(args))
                else
                    remote:FireServer()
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

local function getHrp()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function teleportToPos(pos)
    local hrp = getHrp()
    if not hrp or not pos then return end
    pcall(function()
        hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3.2, 0))
    end)
end

local function isBackroomsEntity(obj)
    if not obj or not (obj:IsA("Model") or obj:IsA("BasePart")) then return false end
    if obj == LocalPlayer.Character or obj:IsDescendantOf(LocalPlayer.Character) then return false end
    if Players:GetPlayerFromCharacter(obj:FindFirstAncestorOfClass("Model")) then return false end

    local low = string.lower(obj.Name)
    for _, kw in ipairs(entityKeywords) do
        if string.find(low, kw, 1, true) then
            local part = obj:IsA("BasePart") and obj or (obj.PrimaryPart or obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head") or obj:FindFirstChildWhichIsA("BasePart"))
            if part then return true, part end
        end
    end
    return false, nil
end

local function isBackroomsItem(obj)
    local low = string.lower(obj.Name)
    return string.find(low, "almond", 1, true)
        or string.find(low, "water", 1, true)
        or string.find(low, "key", 1, true)
        or string.find(low, "battery", 1, true)
        or string.find(low, "flashlight", 1, true)
        or string.find(low, "med", 1, true)
        or string.find(low, "bandage", 1, true)
        or string.find(low, "card", 1, true)
        or string.find(low, "note", 1, true)
        or string.find(low, "crowbar", 1, true)
end

local function findNearestExitOrDoor()
    local hrp = getHrp()
    local best = nil
    local bestDist = math.huge

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("Model") then
            local low = string.lower(obj.Name)
            if string.find(low, "exit", 1, true)
                or string.find(low, "escape", 1, true)
                or string.find(low, "portal", 1, true)
                or string.find(low, "elevator", 1, true)
                or string.find(low, "stair", 1, true)
                or string.find(low, "nextlevel", 1, true)
                or string.find(low, "exitdoor", 1, true) then
                local part = obj:IsA("BasePart") and obj or (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart"))
                if part then
                    local d = hrp and (part.Position - hrp.Position).Magnitude or 0
                    if d < bestDist then
                        bestDist = d
                        best = { obj = obj, part = part, pos = part.Position, name = obj.Name, dist = d }
                    end
                end
            end
        end
    end
    return best
end

local function findNearestItem()
    local hrp = getHrp()
    local best = nil
    local bestDist = math.huge

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if (obj:IsA("BasePart") or obj:IsA("Model")) and not obj:IsDescendantOf(LocalPlayer.Character) and isBackroomsItem(obj) then
            local part = obj:IsA("BasePart") and obj or (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart"))
            if part then
                local d = hrp and (part.Position - hrp.Position).Magnitude or 0
                if d < bestDist then
                    bestDist = d
                    best = { obj = obj, part = part, pos = part.Position, name = obj.Name, dist = d }
                end
            end
        end
    end
    return best
end

local function triggerPromptsNear(pos, radius)
    for _, prompt in ipairs(Workspace:GetDescendants()) do
        if prompt:IsA("ProximityPrompt") and prompt.Enabled then
            local parentObj = prompt.Parent
            local pPos = parentObj and (parentObj:IsA("BasePart") and parentObj.Position or (parentObj:IsA("Model") and parentObj:GetPivot().Position))
            if pPos and (pPos - pos).Magnitude <= radius then
                pcall(function()
                    fireproximityprompt(prompt)
                end)
            end
        end
    end
end

-- ==========================================
--        NOCLIP, SPEED, INF JUMP, FULLBRIGHT, NOFOG & ANTI AFK
-- ==========================================
local function setNoclip(enabled)
    if noclipConn then
        noclipConn:Disconnect()
        noclipConn = nil
    end
    if enabled then
        noclipConn = RunService.Stepped:Connect(function()
            if not states.noclip then return end
            local char = LocalPlayer.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        pcall(function() part.CanCollide = false end)
                    end
                end
            end
        end)
    end
end

local function applySpeed(enabled)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function()
            hum.WalkSpeed = enabled and walkSpeedValue or 16
        end)
    end
end

local function setInfJump(enabled)
    if infJumpConn then
        infJumpConn:Disconnect()
        infJumpConn = nil
    end
    if enabled then
        infJumpConn = UserInputService.JumpRequest:Connect(function()
            if not states.infJump then return end
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then
                pcall(function()
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end)
            end
        end)
    end
end

local function captureLightingOnce()
    if next(savedLighting) == nil then
        savedLighting = {
            Brightness = Lighting.Brightness,
            ClockTime = Lighting.ClockTime,
            GlobalShadows = Lighting.GlobalShadows,
            FogEnd = Lighting.FogEnd,
            FogStart = Lighting.FogStart
        }
    end
end

local function setFullBright(enabled)
    captureLightingOnce()
    if enabled then
        pcall(function()
            Lighting.Brightness = 2.2
            Lighting.ClockTime = 14
            Lighting.GlobalShadows = false
        end)
    elseif not states.noFog then
        pcall(function()
            Lighting.Brightness = savedLighting.Brightness
            Lighting.ClockTime = savedLighting.ClockTime
            Lighting.GlobalShadows = savedLighting.GlobalShadows
        end)
    end
end

local function setNoFog(enabled)
    captureLightingOnce()
    if enabled then
        pcall(function()
            Lighting.FogEnd = 100000
            Lighting.FogStart = 90000
            for _, eff in ipairs(Lighting:GetChildren()) do
                if eff:IsA("Atmosphere") then
                    eff.Density = 0
                end
            end
        end)
    else
        pcall(function()
            Lighting.FogEnd = savedLighting.FogEnd
            Lighting.FogStart = savedLighting.FogStart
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
--        ESP SYSTEM
-- ==========================================
local function clearEspEntry(key)
    local entry = espCache[key]
    if entry then
        if entry.Highlight then pcall(function() entry.Highlight:Destroy() end) end
        if entry.Billboard then pcall(function() entry.Billboard:Destroy() end) end
        espCache[key] = nil
    end
end

local function clearAllEsp()
    for k in pairs(espCache) do
        clearEspEntry(k)
    end
end

local function upsertEspTag(key, adornee, highlightModel, text, color)
    if not adornee or not adornee.Parent then
        clearEspEntry(key)
        return
    end

    local entry = espCache[key]
    if not entry or (entry.Billboard and entry.Billboard.Parent ~= adornee) then
        clearEspEntry(key)

        local bb = Instance.new("BillboardGui")
        bb.Name = "MeknoyuBackroomsTag"
        bb.Adornee = adornee
        bb.Size = UDim2.new(0, 150, 0, 32)
        bb.StudsOffset = Vector3.new(0, 2.2, 0)
        bb.AlwaysOnTop = true
        bb.Parent = adornee

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 11
        lbl.TextStrokeTransparency = 0.2
        lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
        lbl.TextWrapped = true
        lbl.Parent = bb

        local hl = nil
        if highlightModel and highlightModel:IsA("Model") then
            hl = Instance.new("Highlight")
            hl.Name = "MeknoyuBackroomsHighlight"
            hl.Adornee = highlightModel
            hl.FillTransparency = 0.5
            hl.OutlineTransparency = 0
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Parent = highlightModel
        end

        entry = { Billboard = bb, Label = lbl, Highlight = hl }
        espCache[key] = entry
    end

    entry.Label.TextColor3 = color
    entry.Label.Text = text
    if entry.Highlight then
        entry.Highlight.FillColor = color
        entry.Highlight.OutlineColor = color
    end
end

local function updateEsp()
    local anyEsp = states.espEntities or states.espItems or states.espExits or states.espPlayers
    if not anyEsp then
        clearAllEsp()
        return
    end

    local activeKeys = {}

    if states.espEntities then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            local isEnt, part = isBackroomsEntity(obj)
            if isEnt and part then
                local key = "Entity_" .. tostring(obj:GetDebugId())
                activeKeys[key] = true
                local dist = math.floor((part.Position - Camera.CFrame.Position).Magnitude)
                upsertEspTag(key, part, obj:IsA("Model") and obj or nil, string.format("[ENTITY] %s\n%dm", obj.Name, dist), Color3.fromRGB(255, 65, 85))
            end
        end
    end

    if states.espItems then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if (obj:IsA("BasePart") or obj:IsA("Model")) and not obj:IsDescendantOf(LocalPlayer.Character) and isBackroomsItem(obj) then
                local part = obj:IsA("BasePart") and obj or (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart"))
                if part then
                    local key = "Item_" .. tostring(obj:GetDebugId())
                    activeKeys[key] = true
                    local dist = math.floor((part.Position - Camera.CFrame.Position).Magnitude)
                    upsertEspTag(key, part, obj:IsA("Model") and obj or nil, string.format("[ITEM] %s\n%dm", obj.Name, dist), Color3.fromRGB(255, 220, 75))
                end
            end
        end
    end

    if states.espExits then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") or obj:IsA("Model") then
                local low = string.lower(obj.Name)
                if string.find(low, "exit", 1, true) or string.find(low, "escape", 1, true) or string.find(low, "portal", 1, true) or string.find(low, "elevator", 1, true) then
                    local part = obj:IsA("BasePart") and obj or (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart"))
                    if part then
                        local key = "Exit_" .. tostring(obj:GetDebugId())
                        activeKeys[key] = true
                        local dist = math.floor((part.Position - Camera.CFrame.Position).Magnitude)
                        upsertEspTag(key, part, obj:IsA("Model") and obj or nil, string.format("[EXIT] %s\n%dm", obj.Name, dist), Color3.fromRGB(75, 255, 145))
                    end
                end
            end
        end
    end

    if states.espPlayers then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local head = p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if head then
                    local key = "Player_" .. p.UserId
                    activeKeys[key] = true
                    local dist = hrp and math.floor((hrp.Position - Camera.CFrame.Position).Magnitude) or 0
                    upsertEspTag(key, head, p.Character, string.format("%s\n%dm", p.Name, dist), Color3.fromRGB(70, 215, 255))
                end
            end
        end
    end

    for k in pairs(espCache) do
        if not activeKeys[k] then
            clearEspEntry(k)
        end
    end
end

-- ==========================================
--        AUTO LOOPS BACKROOMS
-- ==========================================
task.spawn(function()
    while true do
        if states.autoInteract then
            local hrp = getHrp()
            if hrp then
                triggerPromptsNear(hrp.Position, 16)
            end
            fireKeywordRemotes({ "interact", "use", "pickup", "unlock" })
        end
        task.wait(0.2)
    end
end)

task.spawn(function()
    while true do
        if states.autoShootEntity then
            local hrp = getHrp()
            local char = LocalPlayer.Character
            local tool = char and char:FindFirstChildOfClass("Tool")
            if hrp then
                local bestPart = nil
                local bestObj = nil
                local bestDist = 120
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    local isEnt, part = isBackroomsEntity(obj)
                    if isEnt and part then
                        local hum = obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid")
                        if not hum or hum.Health > 0 then
                            local d = (part.Position - hrp.Position).Magnitude
                            if d < bestDist then
                                bestDist = d
                                bestPart = part
                                bestObj = obj
                            end
                        end
                    end
                end

                if bestPart then
                    pcall(function()
                        hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(bestPart.Position.X, hrp.Position.Y, bestPart.Position.Z))
                    end)
                    if tool then
                        pcall(function() tool:Activate() end)
                    end
                    fireKeywordRemotes({ "shoot", "fire", "gun", "weapon", "hit", "damage", "attack" }, bestPart.Position, bestPart, bestObj)
                end
            end
        end
        task.wait(0.15)
    end
end)

RunService.RenderStepped:Connect(function()
    updateEsp()
end)

closeBtn.MouseButton1Click:Connect(function()
    for k in pairs(states) do
        states[k] = false
    end
    setNoclip(false)
    applySpeed(false)
    setInfJump(false)
    setFullBright(false)
    setNoFog(false)
    setAntiAfk(false)
    clearAllEsp()
    screenGui:Destroy()
end)

-- ==========================================
--        TOMBOL-TOMBOL UI (4 KOLOM PER BARIS)
-- ==========================================
local r1 = createRow4(1)
createToggle(r1, "Auto Interact", "autoInteract")
createToggle(r1, "Noclip", "noclip", function(active)
    setNoclip(active)
end)
createActionBtn(r1, "TP To Exit", function()
    local exitInfo = findNearestExitOrDoor()
    if exitInfo then
        teleportToPos(exitInfo.pos)
        task.wait(0.1)
        triggerPromptsNear(exitInfo.pos, 14)
    end
end)
createActionBtn(r1, "TP To Item", function()
    local itemInfo = findNearestItem()
    if itemInfo then
        teleportToPos(itemInfo.pos)
        task.wait(0.1)
        triggerPromptsNear(itemInfo.pos, 14)
    end
end)

local r2 = createRow4(2)
createToggle(r2, "Esp Entities", "espEntities")
createToggle(r2, "Esp Items", "espItems")
createToggle(r2, "Esp Exits", "espExits")
createToggle(r2, "Esp Players", "espPlayers")

local r3 = createRow4(3)
createToggle(r3, "Speed", "speed", function(active)
    applySpeed(active)
end)
createToggle(r3, "Inf Jump", "infJump", function(active)
    setInfJump(active)
end)
createToggle(r3, "Full Bright", "fullBright", function(active)
    setFullBright(active)
end)
createToggle(r3, "No Fog", "noFog", function(active)
    setNoFog(active)
end)

local r4 = createRow4(4)
createToggle(r4, "Anti Afk", "antiAfk", function(active)
    setAntiAfk(active)
end)
createActionBtn(r4, "Interact Now", function()
    local hrp = getHrp()
    if hrp then triggerPromptsNear(hrp.Position, 18) end
end)
createToggle(r4, "Auto Shoot Entity", "autoShootEntity")
