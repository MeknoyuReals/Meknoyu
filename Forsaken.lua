-- [[ MEKNOYU HUB - FORSAKEN ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- State fitur
local states = {
    autoGen = false,
    autoHeal = false,
    autoStamina = false,
    autoCollect = false,
    autoDodge = false,
    espKiller = false,
    espSurvivors = false,
    espGenerators = false,
    espItems = false,
    speed = false,
    infJump = false,
    fullBright = false,
    antiAfk = false
}

local walkSpeedValue = 24
local remoteCache = {}
local antiAfkConn = nil
local infJumpConn = nil
local espCache = {}
local savedLighting = {}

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
mainFrame.BackgroundColor3 = Color3.fromRGB(24, 22, 30)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)

local mainStroke = Instance.new("UIStroke", mainFrame)
mainStroke.Thickness = 1.6
mainStroke.Color = Color3.fromRGB(220, 40, 85)

local bgGrad = Instance.new("UIGradient", mainFrame)
bgGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(44, 34, 48)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 16, 22))
})
bgGrad.Rotation = 135

-- Header
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -80, 0, 34)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Meknoyu Hub"
titleLabel.TextColor3 = Color3.fromRGB(255, 85, 120)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = mainFrame

-- Minimize Button (-)
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 24, 0, 24)
minBtn.Position = UDim2.new(1, -58, 0, 5)
minBtn.BackgroundColor3 = Color3.fromRGB(48, 44, 58)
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
closeBtn.BackgroundColor3 = Color3.fromRGB(65, 32, 44)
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
openBtn.BackgroundColor3 = Color3.fromRGB(28, 26, 36)
openBtn.Text = "Meknoyu Hub"
openBtn.TextColor3 = Color3.fromRGB(255, 85, 120)
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 12
openBtn.Visible = false
openBtn.Active = true
openBtn.Draggable = true
openBtn.Parent = screenGui
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0, 6)
local openStroke = Instance.new("UIStroke", openBtn)
openStroke.Thickness = 1.5
openStroke.Color = Color3.fromRGB(220, 40, 85)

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
buttonHolder.CanvasSize = UDim2.new(0, 0, 0, 260)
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
    btn.BackgroundColor3 = Color3.fromRGB(46, 44, 58)
    btn.Text = text .. "\nOFF"
    btn.TextColor3 = Color3.fromRGB(235, 235, 245)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 8
    btn.TextWrapped = true
    btn.Parent = parentRow
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local stroke = Instance.new("UIStroke", btn)
    stroke.Thickness = 1
    stroke.Color = Color3.fromRGB(85, 80, 105)

    local function refresh()
        local active = states[stateKey]
        btn.Text = text .. "\n" .. (active and "ON" or "OFF")
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = active and Color3.fromRGB(0, 145, 95) or Color3.fromRGB(46, 44, 58)
        }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.15), {
            Color = active and Color3.fromRGB(60, 235, 155) or Color3.fromRGB(85, 80, 105)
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
    btn.BackgroundColor3 = Color3.fromRGB(62, 36, 56)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 225, 235)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 8
    btn.TextWrapped = true
    btn.Parent = parentRow
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local stroke = Instance.new("UIStroke", btn)
    stroke.Thickness = 1
    stroke.Color = Color3.fromRGB(210, 65, 110)

    btn.MouseButton1Click:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.08), { BackgroundColor3 = Color3.fromRGB(165, 35, 75) }):Play()
        task.delay(0.12, function()
            if btn and btn.Parent then
                TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(62, 36, 56) }):Play()
            end
        end)
        if onClick then onClick(btn) end
    end)

    return btn
end

-- ==========================================
--        REMOTE & FORSAKEN HELPERS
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
        hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
    end)
end

local function isKillerCharacter(model)
    if not model or not model:IsA("Model") then return false end
    local low = string.lower(model.Name)
    if string.find(low, "killer", 1, true)
        or string.find(low, "jason", 1, true)
        or string.find(low, "c00lkidd", 1, true)
        or string.find(low, "1x1x1x1", 1, true)
        or string.find(low, "john doe", 1, true) then
        return true
    end
    local roleAttr = model:GetAttribute("Role") or model:GetAttribute("IsKiller")
    if roleAttr == true or (type(roleAttr) == "string" and string.lower(roleAttr) == "killer") then
        return true
    end
    local plr = Players:GetPlayerFromCharacter(model)
    if plr and plr.Team then
        local tLow = string.lower(plr.Team.Name)
        if string.find(tLow, "killer", 1, true) then
            return true
        end
    end
    return false
end

local function getNearestKillerRoot()
    local hrp = getHrp()
    if not hrp then return nil, math.huge end

    local bestRoot = nil
    local bestDist = math.huge

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= LocalPlayer.Character and isKillerCharacter(obj) then
            local root = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
            local hum = obj:FindFirstChildOfClass("Humanoid")
            if root and (not hum or hum.Health > 0) then
                local d = (root.Position - hrp.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    bestRoot = root
                end
            end
        end
    end

    return bestRoot, bestDist
end

local function findGenerators()
    local gens = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("BasePart") then
            local low = string.lower(obj.Name)
            if string.find(low, "generator", 1, true) or string.find(low, "gen", 1, true) then
                local pos = obj:IsA("BasePart") and obj.Position or obj:GetPivot().Position
                table.insert(gens, { obj = obj, pos = pos })
            end
        end
    end
    return gens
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
--        SPEED, INF JUMP, FULLBRIGHT & ANTI AFK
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

local function setFullBright(enabled)
    local Lighting = game:GetService("Lighting")
    if enabled then
        if next(savedLighting) == nil then
            savedLighting = {
                Brightness = Lighting.Brightness,
                ClockTime = Lighting.ClockTime,
                GlobalShadows = Lighting.GlobalShadows,
                FogEnd = Lighting.FogEnd
            }
        end
        pcall(function()
            Lighting.Brightness = 2
            Lighting.ClockTime = 14
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 100000
        end)
    else
        if next(savedLighting) ~= nil then
            pcall(function()
                Lighting.Brightness = savedLighting.Brightness
                Lighting.ClockTime = savedLighting.ClockTime
                Lighting.GlobalShadows = savedLighting.GlobalShadows
                Lighting.FogEnd = savedLighting.FogEnd
            end)
        end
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
        bb.Name = "MeknoyuForsakenTag"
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
            hl.Name = "MeknoyuForsakenHighlight"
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
    local anyEsp = states.espKiller or states.espSurvivors or states.espGenerators or states.espItems
    if not anyEsp then
        clearAllEsp()
        return
    end

    local activeKeys = {}

    if states.espKiller or states.espSurvivors then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and obj ~= LocalPlayer.Character then
                local hum = obj:FindFirstChildOfClass("Humanoid")
                local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head")
                if hum and hum.Health > 0 and root then
                    local killer = isKillerCharacter(obj)
                    local plr = Players:GetPlayerFromCharacter(obj)
                    local dist = math.floor((root.Position - Camera.CFrame.Position).Magnitude)

                    if killer and states.espKiller then
                        local key = "Killer_" .. tostring(obj:GetDebugId())
                        activeKeys[key] = true
                        upsertEspTag(key, root, obj, string.format("[KILLER] %s\n%dm", obj.Name, dist), Color3.fromRGB(255, 50, 75))
                    elseif not killer and plr and states.espSurvivors then
                        local key = "Surv_" .. plr.UserId
                        activeKeys[key] = true
                        upsertEspTag(key, root, obj, string.format("[SURVIVOR] %s\nHP:%d | %dm", plr.Name, math.floor(hum.Health), dist), Color3.fromRGB(70, 235, 145))
                    end
                end
            end
        end
    end

    if states.espGenerators then
        for _, g in ipairs(findGenerators()) do
            local anchor = g.obj:IsA("BasePart") and g.obj or (g.obj:IsA("Model") and (g.obj.PrimaryPart or g.obj:FindFirstChildWhichIsA("BasePart")))
            if anchor then
                local key = "Gen_" .. tostring(g.obj:GetDebugId())
                activeKeys[key] = true
                local dist = math.floor((anchor.Position - Camera.CFrame.Position).Magnitude)
                upsertEspTag(key, anchor, g.obj:IsA("Model") and g.obj or nil, string.format("[GEN] %s\n%dm", g.obj.Name, dist), Color3.fromRGB(255, 200, 50))
            end
        end
    end

    if states.espItems then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Tool") or (obj:IsA("BasePart") and (string.find(string.lower(obj.Name), "med", 1, true) or string.find(string.lower(obj.Name), "cola", 1, true) or string.find(string.lower(obj.Name), "bloxy", 1, true) or string.find(string.lower(obj.Name), "item", 1, true) or string.find(string.lower(obj.Name), "key", 1, true))) then
                local anchor = obj:IsA("Tool") and (obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")) or obj
                if anchor and anchor:IsA("BasePart") then
                    local key = "Item_" .. tostring(obj:GetDebugId())
                    activeKeys[key] = true
                    local dist = math.floor((anchor.Position - Camera.CFrame.Position).Magnitude)
                    upsertEspTag(key, anchor, nil, string.format("[ITEM] %s\n%dm", obj.Name, dist), Color3.fromRGB(80, 200, 255))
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
--        AUTO LOOPS FORSAKEN
-- ==========================================
task.spawn(function()
    while true do
        if states.autoGen then
            local gens = findGenerators()
            local hrp = getHrp()
            if hrp and #gens > 0 then
                table.sort(gens, function(a, b)
                    return (a.pos - hrp.Position).Magnitude < (b.pos - hrp.Position).Magnitude
                end)
                local targetGen = gens[1]
                if (targetGen.pos - hrp.Position).Magnitude > 10 then
                    teleportToPos(targetGen.pos)
                end
                triggerPromptsNear(targetGen.pos, 14)
                fireKeywordRemotes({ "gen", "generator", "repair", "fix", "puzzle" }, targetGen.obj)
            end
        end
        task.wait(0.35)
    end
end)

task.spawn(function()
    while true do
        if states.autoHeal then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and hum.Health < hum.MaxHealth * 0.85 then
                fireKeywordRemotes({ "heal", "medkit", "bandage", "potion" })
            end
        end
        task.wait(0.6)
    end
end)

task.spawn(function()
    while true do
        if states.autoStamina then
            fireKeywordRemotes({ "stamina", "energy", "sprint" })
        end
        task.wait(0.5)
    end
end)

task.spawn(function()
    while true do
        if states.autoCollect then
            local hrp = getHrp()
            if hrp then
                triggerPromptsNear(hrp.Position, 22)
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("BasePart") then
                        local low = string.lower(obj.Name)
                        if string.find(low, "cash", 1, true) or string.find(low, "money", 1, true) or string.find(low, "coin", 1, true) or string.find(low, "med", 1, true) then
                            if (obj.Position - hrp.Position).Magnitude <= 35 then
                                pcall(function()
                                    if firetouchinterest then
                                        firetouchinterest(hrp, obj, 0)
                                        firetouchinterest(hrp, obj, 1)
                                    end
                                end)
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.25)
    end
end)

task.spawn(function()
    while true do
        if states.autoDodge then
            local killerRoot, dist = getNearestKillerRoot()
            local hrp = getHrp()
            if killerRoot and hrp and dist <= 18 then
                local awayDir = (hrp.Position - killerRoot.Position).Unit
                if awayDir.Magnitude > 0 then
                    pcall(function()
                        hrp.CFrame = CFrame.new(hrp.Position + awayDir * 12 + Vector3.new(0, 1.5, 0))
                    end)
                end
                fireKeywordRemotes({ "dodge", "dash", "block", "parry", "ability" })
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
    applySpeed(false)
    setInfJump(false)
    setFullBright(false)
    setAntiAfk(false)
    clearAllEsp()
    screenGui:Destroy()
end)

-- ==========================================
--        TOMBOL-TOMBOL UI (4 KOLOM PER BARIS)
-- ==========================================
local r1 = createRow4(1)
createToggle(r1, "Auto Gen", "autoGen")
createToggle(r1, "Auto Heal", "autoHeal")
createToggle(r1, "Auto Stamina", "autoStamina")
createToggle(r1, "Auto Collect", "autoCollect")

local r2 = createRow4(2)
createToggle(r2, "Auto Dodge", "autoDodge")
createToggle(r2, "Esp Killer", "espKiller")
createToggle(r2, "Esp Survivors", "espSurvivors")
createToggle(r2, "Esp Generators", "espGenerators")

local r3 = createRow4(3)
createToggle(r3, "Esp Items", "espItems")
createActionBtn(r3, "TP Nearest Gen", function()
    local gens = findGenerators()
    local hrp = getHrp()
    if hrp and #gens > 0 then
        table.sort(gens, function(a, b)
            return (a.pos - hrp.Position).Magnitude < (b.pos - hrp.Position).Magnitude
        end)
        teleportToPos(gens[1].pos)
    end
end)
createActionBtn(r3, "TP Safe Spot", function()
    local killerRoot = getNearestKillerRoot()
    local hrp = getHrp()
    if hrp then
        if killerRoot then
            local away = (hrp.Position - killerRoot.Position).Unit
            teleportToPos(hrp.Position + away * 55 + Vector3.new(0, 3, 0))
        else
            teleportToPos(hrp.Position + Vector3.new(0, 18, 0))
        end
    end
end)
createToggle(r3, "Speed", "speed", function(active)
    applySpeed(active)
end)

local r4 = createRow4(4)
createToggle(r4, "Inf Jump", "infJump", function(active)
    setInfJump(active)
end)
createToggle(r4, "Full Bright", "fullBright", function(active)
    setFullBright(active)
end)
createToggle(r4, "Anti Afk", "antiAfk", function(active)
    setAntiAfk(active)
end)
createActionBtn(r4, "Trigger Prompts", function()
    local hrp = getHrp()
    if hrp then triggerPromptsNear(hrp.Position, 20) end
end)
