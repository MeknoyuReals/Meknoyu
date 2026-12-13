-- [[ MEKNOYU HUB - THROW FOOD FOR ANIMALS ]] --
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
    autoThrow = false,
    autoAimThrow = false,
    autoFeed = false,
    autoCollect = false,
    autoBuyFood = false,
    autoRebirth = false,
    espAnimals = false,
    espFood = false,
    speed = false,
    infJump = false,
    antiAfk = false,
    autoEquipBest = false,
    autoUpgradePetSlots = false
}

local walkSpeedValue = 24
local remoteCache = {}
local antiAfkConn = nil
local infJumpConn = nil
local espCache = {}
local isRespawningCycle = false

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
mainFrame.Size = UDim2.new(0, 360, 0, 244)
mainFrame.Position = UDim2.new(0.5, -180, 0.5, -122)
mainFrame.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)

local mainStroke = Instance.new("UIStroke", mainFrame)
mainStroke.Thickness = 1.6
mainStroke.Color = Color3.fromRGB(255, 130, 45)

local bgGrad = Instance.new("UIGradient", mainFrame)
bgGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(46, 38, 34)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 26))
})
bgGrad.Rotation = 135

-- Header
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -80, 0, 34)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Meknoyu Hub"
titleLabel.TextColor3 = Color3.fromRGB(255, 165, 85)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 14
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
openBtn.Size = UDim2.new(0, 125, 0, 30)
openBtn.Position = UDim2.new(0.5, -62, 0.12, 0)
openBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
openBtn.Text = "Meknoyu Hub"
openBtn.TextColor3 = Color3.fromRGB(255, 165, 85)
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 12
openBtn.Visible = false
openBtn.Active = true
openBtn.Draggable = true
openBtn.Parent = screenGui
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0, 6)
local openStroke = Instance.new("UIStroke", openBtn)
openStroke.Thickness = 1.5
openStroke.Color = Color3.fromRGB(255, 130, 45)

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
buttonHolder.CanvasSize = UDim2.new(0, 0, 0, 240)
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
    btn.BackgroundColor3 = Color3.fromRGB(48, 48, 60)
    btn.Text = text .. "\nOFF"
    btn.TextColor3 = Color3.fromRGB(235, 235, 245)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 8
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

-- Helper Action Button
local function createActionBtn(parentRow, text, onClick)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.25, -4, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(66, 46, 36)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 230, 200)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 8
    btn.TextWrapped = true
    btn.Parent = parentRow
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local stroke = Instance.new("UIStroke", btn)
    stroke.Thickness = 1
    stroke.Color = Color3.fromRGB(230, 125, 50)

    btn.MouseButton1Click:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.08), { BackgroundColor3 = Color3.fromRGB(165, 85, 25) }):Play()
        task.delay(0.12, function()
            if btn and btn.Parent then
                TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(66, 46, 36) }):Play()
            end
        end)
        if onClick then onClick(btn) end
    end)

    return btn
end

-- ==========================================
--        REMOTE & ANIMAL HELPERS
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
    local roots = {
        ReplicatedStorage,
        Workspace,
        LocalPlayer:FindFirstChildOfClass("Backpack"),
        LocalPlayer.Character
    }

    for _, root in ipairs(roots) do
        if root then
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

local function findNearestAnimal()
    local hrp = getHrp()
    if not hrp then return nil, nil, math.huge end

    local bestModel = nil
    local bestPart = nil
    local bestDist = math.huge

    local searchRoot = Workspace:FindFirstChild("Animals") or Workspace:FindFirstChild("Pets") or Workspace
    for _, obj in ipairs(searchRoot:GetDescendants()) do
        if obj:IsA("Model") and obj ~= LocalPlayer.Character and not Players:GetPlayerFromCharacter(obj) then
            local low = string.lower(obj.Name)
            local part = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
            if part and (obj:FindFirstChildOfClass("Humanoid") or string.find(low, "animal", 1, true) or string.find(low, "dog", 1, true) or string.find(low, "cat", 1, true) or string.find(low, "cow", 1, true) or string.find(low, "pig", 1, true) or string.find(low, "sheep", 1, true) or string.find(low, "bear", 1, true) or string.find(low, "fox", 1, true)) then
                local d = (part.Position - hrp.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    bestModel = obj
                    bestPart = part
                end
            end
        end
    end

    return bestModel, bestPart, bestDist
end

local function equipFoodTool()
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if not char or not backpack then return nil end

    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") then return t end
    end
    local first = backpack:FindFirstChildOfClass("Tool")
    if first then
        pcall(function() first.Parent = char end)
        return first
    end
    return nil
end

local function scoreBestTool(tool)
    local low = string.lower(tool.Name)
    local score = 0
    if string.find(low, "best", 1, true) then score += 100 end
    if string.find(low, "god", 1, true) or string.find(low, "divine", 1, true) or string.find(low, "celestial", 1, true) then score += 80 end
    if string.find(low, "mythic", 1, true) or string.find(low, "legend", 1, true) then score += 60 end
    if string.find(low, "mega", 1, true) or string.find(low, "ultra", 1, true) or string.find(low, "max", 1, true) then score += 40 end
    if string.find(low, "strong", 1, true) or string.find(low, "power", 1, true) or string.find(low, "heavy", 1, true) then score += 25 end

    for num in string.gmatch(low, "%d+") do
        local n = tonumber(num)
        if n then
            score += math.min(n, 50)
        end
    end

    return score
end

local function runEquipBest()
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if not char or not backpack then return end

    local bestTool = nil
    local bestScore = -1

    for _, container in ipairs({ backpack, char }) do
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") then
                local sc = scoreBestTool(item)
                if sc > bestScore then
                    bestScore = sc
                    bestTool = item
                end
            end
        end
    end

    if bestTool and bestTool.Parent ~= char then
        pcall(function()
            bestTool.Parent = char
        end)
    end

    fireKeywordRemotes({ "equipbest", "equip_best", "best" }, true)
    fireKeywordRemotes({ "equip" }, bestTool and bestTool.Name or "Best")
end

local function runUpgradePetSlots()
    fireKeywordRemotes({ "upgradeslot", "upgrade_slot", "petslot", "pet_slot", "slots", "upgrade" }, "PetSlot", "Slot")
    fireKeywordRemotes({ "upgradeslot", "upgrade_slot", "slots" })
end

local function teleportToWorkout()
    local hrp = getHrp()
    local bestPos = nil

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("Folder") then
            local low = string.lower(obj.Name)
            if string.find(low, "workout", 1, true) or string.find(low, "training", 1, true) then
                if obj:IsA("BasePart") then
                    bestPos = obj.Position
                    break
                elseif obj:IsA("Model") then
                    local ok, pivot = pcall(function() return obj:GetPivot() end)
                    if ok and pivot then
                        bestPos = pivot.Position
                        break
                    end
                elseif obj:IsA("Folder") then
                    local part = obj:FindFirstChildWhichIsA("BasePart", true)
                    if part then
                        bestPos = part.Position
                        break
                    end
                end
            end
        end
    end

    if bestPos and hrp then
        pcall(function()
            hrp.CFrame = CFrame.new(bestPos + Vector3.new(0, 4, 0))
        end)
        return
    end

    fireKeywordRemotes({ "workout", "training", "teleport", "area", "zone" }, "Workout")
end

local function fastResetAndWaitRespawn()
    if isRespawningCycle then return end
    isRespawningCycle = true

    local oldChar = LocalPlayer.Character
    local hum = oldChar and oldChar:FindFirstChildOfClass("Humanoid")

    pcall(function()
        if hum then
            hum.Health = 0
        end
        if oldChar then
            oldChar:BreakJoints()
        end
    end)

    local startWait = tick()
    while (states.autoThrow or states.autoAimThrow) and (tick() - startWait < 6) do
        local newChar = LocalPlayer.Character
        local newHum = newChar and newChar:FindFirstChildOfClass("Humanoid")
        local newHrp = newChar and newChar:FindFirstChild("HumanoidRootPart")
        if newChar and newChar ~= oldChar and newHum and newHum.Health > 0 and newHrp then
            break
        end
        task.wait(0.05)
    end

    task.wait(0.1)
    isRespawningCycle = false
end

-- ==========================================
--        SPEED, INF JUMP & ANTI AFK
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
        bb.Name = "MeknoyuAnimalTag"
        bb.Adornee = adornee
        bb.Size = UDim2.new(0, 145, 0, 30)
        bb.StudsOffset = Vector3.new(0, 2, 0)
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
            hl.Name = "MeknoyuAnimalHighlight"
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
    if not states.espAnimals and not states.espFood then
        clearAllEsp()
        return
    end

    local activeKeys = {}

    if states.espAnimals then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and obj ~= LocalPlayer.Character and not Players:GetPlayerFromCharacter(obj) then
                local low = string.lower(obj.Name)
                local part = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head") or obj.PrimaryPart
                if part and (obj:FindFirstChildOfClass("Humanoid") or string.find(low, "animal", 1, true) or string.find(low, "dog", 1, true) or string.find(low, "cat", 1, true) or string.find(low, "cow", 1, true) or string.find(low, "pig", 1, true) or string.find(low, "sheep", 1, true) or string.find(low, "bear", 1, true) or string.find(low, "fox", 1, true)) then
                    local key = "Animal_" .. tostring(obj:GetDebugId())
                    activeKeys[key] = true
                    local dist = math.floor((part.Position - Camera.CFrame.Position).Magnitude)
                    upsertEspTag(key, part, obj, string.format("[Animal] %s\n%dm", obj.Name, dist), Color3.fromRGB(255, 160, 60))
                end
            end
        end
    end

    if states.espFood then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") or obj:IsA("Model") then
                local low = string.lower(obj.Name)
                if string.find(low, "food", 1, true) or string.find(low, "treat", 1, true) or string.find(low, "bone", 1, true) or string.find(low, "carrot", 1, true) or string.find(low, "apple", 1, true) or string.find(low, "meat", 1, true) or string.find(low, "fish", 1, true) then
                    local anchor = obj:IsA("BasePart") and obj or (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart"))
                    if anchor then
                        local key = "Food_" .. tostring(obj:GetDebugId())
                        activeKeys[key] = true
                        local dist = math.floor((anchor.Position - Camera.CFrame.Position).Magnitude)
                        upsertEspTag(key, anchor, obj:IsA("Model") and obj or nil, string.format("[Food] %s\n%dm", obj.Name, dist), Color3.fromRGB(90, 255, 140))
                    end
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
--        AUTO LOOPS
-- ==========================================
task.spawn(function()
    while true do
        if states.autoThrow or states.autoAimThrow then
            local tool = equipFoodTool()
            local _, targetPart = findNearestAnimal()
            local aimPos = states.autoAimThrow and targetPart and targetPart.Position or nil

            if aimPos then
                fireKeywordRemotes({ "aim", "target", "lock" }, aimPos)
                task.wait(0.03)
            end

            if tool then
                pcall(function() tool:Activate() end)
            end

            if aimPos then
                fireKeywordRemotes({ "throw", "toss", "feed", "launch" }, aimPos)
            else
                fireKeywordRemotes({ "throw", "toss", "feed", "launch" })
            end

            task.wait(0.12)
            if states.autoThrow or states.autoAimThrow then
                fastResetAndWaitRespawn()
            end
        else
            task.wait(0.15)
        end
    end
end)

task.spawn(function()
    while true do
        if states.autoEquipBest then
            runEquipBest()
        end
        task.wait(1.0)
    end
end)

task.spawn(function()
    while true do
        if states.autoUpgradePetSlots then
            runUpgradePetSlots()
        end
        task.wait(0.8)
    end
end)

task.spawn(function()
    while true do
        if states.autoFeed then
            local animalModel, animalPart = findNearestAnimal()
            fireKeywordRemotes({ "feed", "eat", "give" }, animalModel, animalPart and animalPart.Position)
            local hrp = getHrp()
            if hrp then
                for _, prompt in ipairs(Workspace:GetDescendants()) do
                    if prompt:IsA("ProximityPrompt") and prompt.Enabled then
                        local pObj = prompt.Parent
                        local pos = pObj and (pObj:IsA("BasePart") and pObj.Position or (pObj:IsA("Model") and pObj:GetPivot().Position))
                        if pos and (pos - hrp.Position).Magnitude <= 20 then
                            pcall(function() fireproximityprompt(prompt) end)
                        end
                    end
                end
            end
        end
        task.wait(0.35)
    end
end)

task.spawn(function()
    while true do
        if states.autoCollect then
            local hrp = getHrp()
            if hrp then
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("BasePart") then
                        local low = string.lower(obj.Name)
                        if string.find(low, "coin", 1, true) or string.find(low, "cash", 1, true) or string.find(low, "gem", 1, true) or string.find(low, "reward", 1, true) or string.find(low, "drop", 1, true) then
                            if (obj.Position - hrp.Position).Magnitude <= 55 then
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
            fireKeywordRemotes({ "collect", "claim", "pickup" })
        end
        task.wait(0.25)
    end
end)

task.spawn(function()
    while true do
        if states.autoBuyFood then
            fireKeywordRemotes({ "buy", "purchase", "shop", "food" })
        end
        task.wait(0.8)
    end
end)

task.spawn(function()
    while true do
        if states.autoRebirth then
            fireKeywordRemotes({ "rebirth", "prestige" })
        end
        task.wait(2.0)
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
    setAntiAfk(false)
    clearAllEsp()
    screenGui:Destroy()
end)

-- ==========================================
--        TOMBOL-TOMBOL UI (4 KOLOM PER BARIS)
-- ==========================================
local r1 = createRow4(1)
createToggle(r1, "Auto Throw", "autoThrow")
createToggle(r1, "Auto Aim Throw", "autoAimThrow")
createToggle(r1, "Auto Feed", "autoFeed")
createToggle(r1, "Auto Collect", "autoCollect")

local r2 = createRow4(2)
createToggle(r2, "Auto Buy Food", "autoBuyFood")
createToggle(r2, "Auto Rebirth", "autoRebirth")
createToggle(r2, "Esp Animals", "espAnimals")
createToggle(r2, "Esp Food", "espFood")

local r3 = createRow4(3)
createActionBtn(r3, "Teleport Workout", function()
    teleportToWorkout()
end)
createActionBtn(r3, "TP Nearest Animal", function()
    local _, part = findNearestAnimal()
    local hrp = getHrp()
    if part and hrp then
        pcall(function()
            hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 3, -6))
        end)
    end
end)
createToggle(r3, "Auto Equip Best", "autoEquipBest", function(active)
    if active then runEquipBest() end
end)
createToggle(r3, "Auto Upgrade Slots Pets", "autoUpgradePetSlots", function(active)
    if active then runUpgradePetSlots() end
end)

local r4 = createRow4(4)
createToggle(r4, "Speed", "speed", function(active)
    applySpeed(active)
end)
createToggle(r4, "Inf Jump", "infJump", function(active)
    setInfJump(active)
end)
createToggle(r4, "Anti Afk", "antiAfk", function(active)
    setAntiAfk(active)
end)
