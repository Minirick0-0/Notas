-- ═══════════════════════════════════════════════════════════════
-- MINIRICKHUB V2 - FLUENT UI EDITION
-- By Minirick | Advanced Version with Key System
-- ═══════════════════════════════════════════════════════════════

local KEY_VALIDA = "MiniHub2921"
local VERSION_SCRIPT = "2.0"
local LINK_KEY = "https://cuty.io/J7hvQ7C4"
local DISCORD_SERVER = "https://discord.gg/wZS2gnTJZ3"
local WEBSITE = "https://myrickey.cc"

-- ══════════════════ SAVE SYSTEM ══════════════════
local function guardarKey()
    writefile("MinirickHubV2_Key.txt", KEY_VALIDA)
    writefile("MinirickHubV2_Version.txt", VERSION_SCRIPT)
end

local function keyGuardada()
    if isfile("MinirickHubV2_Key.txt") and isfile("MinirickHubV2_Version.txt") then
        local savedKey = readfile("MinirickHubV2_Key.txt")
        local savedVersion = readfile("MinirickHubV2_Version.txt")
        return savedKey == KEY_VALIDA and savedVersion == VERSION_SCRIPT
    end
    return false
end

-- ══════════════════ MAIN SCRIPT ══════════════════
local function cargarScriptPrincipal()
    local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()

    -- ══ SERVICES ══
    local Players       = game:GetService("Players")
    local RunService    = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local LocalPlayer   = Players.LocalPlayer

    -- ══ STATE ══
    local States = {
        isTeleporting   = false,
        isChestFarming  = false,
        isFruitFarming  = false,
        isEnemyFarming  = false,
        isAttracting    = false,
    }

    local ESPEnabled = {
        Chests  = false,
        Players = false,
        Fruits  = false,
        Berries = false,
        Enemies = false,
    }

    local ESPObjects             = {}
    local currentTeleportConn    = nil
    local enemyFarmActive        = false
    local attractConn            = nil
    local teleportSpeed          = 350
    local attractDistance        = 10
    local hitboxSize             = 10
    local ShowSidePanel          = false

    -- ══ ISLANDS ══
    local Islands = {
        ["⛲ Fountain"]     = CFrame.new(5713.72314, 283.834991, 4392.41113),
        ["🔒 Prison"]       = CFrame.new(5272.05713, 69.6170044, 747.97699),
        ["🏛️ Colosseum"]    = CFrame.new(-1650.755, 56.6549988, -3169.92798),
        ["🏜️ Desert"]       = CFrame.new(1216.34399, 32.1029968, 4366.68799),
        ["🐟 Fishmen"]      = CFrame.new(61376.1367, 143.509995, 1415.79602),
        ["❄️ Ice"]          = CFrame.new(1254.02002, 26.5130005, -1464.75598),
        ["🌴 Jungle"]       = CFrame.new(-1368.65405, 62.2030029, -56.9450073),
        ["🌋 Magma"]        = CFrame.new(-5574.34814, 118.358002, 8670.28027),
        ["⚓ Marine Base"]  = CFrame.new(-4934.0708, 165.384995, 4324.09814),
        ["🛡️ Marine Start"] = CFrame.new(-2942.41992, -47.6650085, 2022.61804),
        ["👑 Mob Boss"]     = CFrame.new(-2885.31006, 30.8079987, 5402.78711),
        ["🏴‍☠️ Pirate"]      = CFrame.new(-1087.82104, 51.4420013, 4148.36816),
        ["☁️ Sky"]          = CFrame.new(-5017.71484, 362.227997, -2391.30811),
        ["☁️ Sky Area 1"]   = CFrame.new(-4662.9458, 907.10498, -1777.54297),
        ["☁️ Sky Area 2"]   = CFrame.new(-7827.42676, 5855.98486, -1454.60999),
    }

    -- ══ UTILITIES ══
    local function GetCharacter()         return LocalPlayer.Character end
    local function GetHumanoidRootPart()
        local c = GetCharacter(); return c and c:FindFirstChild("HumanoidRootPart")
    end
    local function GetHumanoid()
        local c = GetCharacter(); return c and c:FindFirstChildOfClass("Humanoid")
    end

    local function GetFruitHandle(tool)
        if not tool or not tool:IsA("Tool") then return nil end
        local fm = tool:FindFirstChild("Fruit")
        if fm and fm:IsA("Model") then
            local h = fm:FindFirstChild("Handle")
            if h and h:IsA("BasePart") then return h end
            for _, c in pairs(fm:GetChildren()) do
                if c:IsA("BasePart") then return c end
            end
        end
        return nil
    end

    -- ══ FIND OBJECTS ══
    local function FindChests()
        local chests = {}
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and (obj.Name == "Chest1" or obj.Name == "Chest2") and obj.Parent then
                table.insert(chests, obj)
            end
        end
        return chests
    end

    local function FindFruits()
        local fruits = {}
        for _, obj in pairs(workspace:GetChildren()) do
            if obj:IsA("Tool") and string.find(obj.Name, "Fruit") then
                local h = GetFruitHandle(obj)
                if h then table.insert(fruits, h) end
            end
        end
        return fruits
    end

    -- Finds the "Berries" Configuration/Folder and returns its child Models
    local function FindBerries()
        local berries = {}
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj.Name == "Berries" then
                for _, child in pairs(obj:GetChildren()) do
                    if child:IsA("Model") then
                        local part = child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart")
                        if part then
                            table.insert(berries, { model = child, part = part })
                        end
                    end
                end
                break
            end
        end
        return berries
    end

    local function FindEnemies()
        local enemies = {}
        local folder = workspace:FindFirstChild("Enemies")
        if folder then
            for _, enemy in pairs(folder:GetChildren()) do
                if enemy:IsA("Model") then
                    local hrp = enemy:FindFirstChild("HumanoidRootPart")
                    local hum = enemy:FindFirstChildOfClass("Humanoid")
                    if hrp and hum and hum.Health > 0 then
                        table.insert(enemies, enemy)
                    end
                end
            end
        end
        return enemies
    end

    local function SortPartsByDistance(parts)
        local hrp = GetHumanoidRootPart()
        if not hrp then return parts end
        table.sort(parts, function(a, b)
            return (a.Position - hrp.Position).Magnitude < (b.Position - hrp.Position).Magnitude
        end)
        return parts
    end

    local function SortModelsByDistance(models)
        local hrp = GetHumanoidRootPart()
        if not hrp then return models end
        table.sort(models, function(a, b)
            local aH = a:FindFirstChild("HumanoidRootPart")
            local bH = b:FindFirstChild("HumanoidRootPart")
            if not aH or not bH then return false end
            return (aH.Position - hrp.Position).Magnitude < (bH.Position - hrp.Position).Magnitude
        end)
        return models
    end

    -- ══ ESP SYSTEM — Highlight-based (zero extra geometry, no lag) ══
    local function CreateESP(obj, fillColor, outlineColor)
        if not obj or not obj.Parent or ESPObjects[obj] then return end
        pcall(function()
            local hl = Instance.new("Highlight")
            hl.Name = "MinirickESP"
            hl.FillColor = fillColor
            hl.OutlineColor = outlineColor or fillColor
            hl.FillTransparency = 0.65
            hl.OutlineTransparency = 0
            hl.Adornee = obj
            hl.Parent = obj
            ESPObjects[obj] = hl
        end)
    end

    local function RemoveESP(obj)
        if ESPObjects[obj] then
            pcall(function() ESPObjects[obj]:Destroy() end)
            ESPObjects[obj] = nil
        end
    end

    local function ClearAllESP()
        for obj in pairs(ESPObjects) do RemoveESP(obj) end
        ESPObjects = {}
    end

    local function UpdateChestESP()
        if not ESPEnabled.Chests then
            for obj in pairs(ESPObjects) do
                if obj and (obj.Name == "Chest1" or obj.Name == "Chest2") then RemoveESP(obj) end
            end
            return
        end
        for _, chest in ipairs(FindChests()) do
            if not ESPObjects[chest] then
                CreateESP(chest, Color3.fromRGB(255, 215, 0), Color3.fromRGB(255, 255, 150))
            end
        end
    end

    local function UpdatePlayerESP()
        if not ESPEnabled.Players then
            for obj in pairs(ESPObjects) do
                if obj and obj:IsA("Model") and Players:GetPlayerFromCharacter(obj) then RemoveESP(obj) end
            end
            return
        end
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                if not ESPObjects[player.Character] then
                    CreateESP(player.Character, Color3.fromRGB(255, 60, 60), Color3.fromRGB(255, 150, 150))
                end
            end
        end
    end

    local function UpdateFruitESP()
        if not ESPEnabled.Fruits then
            for obj in pairs(ESPObjects) do
                if obj and obj:IsA("Tool") and string.find(obj.Name, "Fruit") then RemoveESP(obj) end
            end
            return
        end
        for _, obj in pairs(workspace:GetChildren()) do
            if obj:IsA("Tool") and string.find(obj.Name, "Fruit") and not ESPObjects[obj] then
                CreateESP(obj, Color3.fromRGB(200, 80, 255), Color3.fromRGB(230, 160, 255))
            end
        end
    end

    local function UpdateBerriesESP()
        if not ESPEnabled.Berries then
            for obj in pairs(ESPObjects) do
                if obj and obj:IsA("Model") and tonumber(obj.Name) then RemoveESP(obj) end
            end
            return
        end
        for _, berry in ipairs(FindBerries()) do
            if not ESPObjects[berry.model] then
                CreateESP(berry.model, Color3.fromRGB(255, 140, 0), Color3.fromRGB(255, 200, 80))
            end
        end
    end

    local function UpdateEnemyESP()
        local folder = workspace:FindFirstChild("Enemies")
        if not ESPEnabled.Enemies then
            for obj in pairs(ESPObjects) do
                if obj and folder and obj.Parent == folder then RemoveESP(obj) end
            end
            return
        end
        for _, enemy in ipairs(FindEnemies()) do
            if not ESPObjects[enemy] then
                CreateESP(enemy, Color3.fromRGB(255, 50, 50), Color3.fromRGB(255, 180, 80))
            end
        end
    end

    -- ══ MODERN SERVER INFO PANEL ══
    -- Draggable, minimizable, semi-transparent floating panel
    local SidePanelGui = Instance.new("ScreenGui")
    SidePanelGui.Name = "MinirickSidePanel"
    SidePanelGui.ResetOnSpawn = false
    SidePanelGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    SidePanelGui.Parent = game.CoreGui

    local MainFrame = Instance.new("Frame")
    MainFrame.Parent = SidePanelGui
    MainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
    MainFrame.BackgroundTransparency = 0.18
    MainFrame.BorderSizePixel = 0
    MainFrame.Position = UDim2.new(0, 12, 0.5, -110)
    MainFrame.Size = UDim2.new(0, 188, 0, 220)
    MainFrame.Visible = false
    MainFrame.ClipsDescendants = true

    do
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = MainFrame
        local s = Instance.new("UIStroke"); s.Color = Color3.fromRGB(70, 70, 100)
        s.Thickness = 1; s.Transparency = 0.4; s.Parent = MainFrame
    end

    -- Title bar (drag handle)
    local TitleBar = Instance.new("Frame")
    TitleBar.Parent = MainFrame
    TitleBar.BackgroundColor3 = Color3.fromRGB(28, 28, 44)
    TitleBar.BackgroundTransparency = 0.2
    TitleBar.BorderSizePixel = 0
    TitleBar.Size = UDim2.new(1, 0, 0, 30)
    do local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = TitleBar end

    -- Fix: fill bottom half to remove bottom-rounded corners on title bar
    local TBarFix = Instance.new("Frame")
    TBarFix.Parent = TitleBar
    TBarFix.BackgroundColor3 = Color3.fromRGB(28, 28, 44)
    TBarFix.BackgroundTransparency = 0.2
    TBarFix.BorderSizePixel = 0
    TBarFix.Position = UDim2.new(0, 0, 0.5, 0)
    TBarFix.Size = UDim2.new(1, 0, 0.5, 0)

    local TitleLbl = Instance.new("TextLabel")
    TitleLbl.Parent = TitleBar
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Position = UDim2.new(0, 10, 0, 0)
    TitleLbl.Size = UDim2.new(1, -34, 1, 0)
    TitleLbl.Font = Enum.Font.GothamBold
    TitleLbl.Text = "📊 Server Info"
    TitleLbl.TextColor3 = Color3.fromRGB(210, 210, 255)
    TitleLbl.TextSize = 12
    TitleLbl.TextXAlignment = Enum.TextXAlignment.Left

    local MinBtn = Instance.new("TextButton")
    MinBtn.Parent = TitleBar
    MinBtn.BackgroundTransparency = 1
    MinBtn.Position = UDim2.new(1, -28, 0, 3)
    MinBtn.Size = UDim2.new(0, 24, 0, 24)
    MinBtn.Font = Enum.Font.GothamBold
    MinBtn.Text = "−"
    MinBtn.TextColor3 = Color3.fromRGB(160, 160, 200)
    MinBtn.TextSize = 18

    -- Content
    local ContentFrame = Instance.new("Frame")
    ContentFrame.Parent = MainFrame
    ContentFrame.BackgroundTransparency = 1
    ContentFrame.Position = UDim2.new(0, 0, 0, 32)
    ContentFrame.Size = UDim2.new(1, 0, 1, -32)

    do
        local layout = Instance.new("UIListLayout")
        layout.Parent = ContentFrame
        layout.Padding = UDim.new(0, 3)
        layout.SortOrder = Enum.SortOrder.LayoutOrder

        local pad = Instance.new("UIPadding")
        pad.Parent = ContentFrame
        pad.PaddingLeft = UDim.new(0, 11)
        pad.PaddingRight = UDim.new(0, 11)
        pad.PaddingTop = UDim.new(0, 6)
    end

    local function MakeStat(txt, col, order)
        local lbl = Instance.new("TextLabel")
        lbl.Parent = ContentFrame
        lbl.BackgroundTransparency = 1
        lbl.Size = UDim2.new(1, 0, 0, 20)
        lbl.Font = Enum.Font.Gotham
        lbl.Text = txt
        lbl.TextColor3 = col
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.LayoutOrder = order
        return lbl
    end

    local ChestLbl   = MakeStat("📦 Chests: 0",  Color3.fromRGB(255, 215, 0),   1)
    local PlayerLbl  = MakeStat("👥 Players: 0", Color3.fromRGB(100, 200, 255), 2)
    local FruitLbl   = MakeStat("🍎 Fruits: 0",  Color3.fromRGB(200, 90, 255),  3)
    local BerryLbl   = MakeStat("💰 Berries: 0", Color3.fromRGB(255, 160, 40),  4)
    local EnemyLbl   = MakeStat("⚔️ Enemies: 0", Color3.fromRGB(255, 80, 80),   5)

    local Div = Instance.new("Frame")
    Div.Parent = ContentFrame
    Div.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
    Div.BorderSizePixel = 0
    Div.Size = UDim2.new(1, 0, 0, 1)
    Div.LayoutOrder = 6

    local StatusLbl = MakeStat("⚡ Idle", Color3.fromRGB(80, 255, 150), 7)

    -- Minimize logic
    local isMinimized = false
    MinBtn.MouseButton1Click:Connect(function()
        isMinimized = not isMinimized
        ContentFrame.Visible = not isMinimized
        MainFrame.Size = isMinimized and UDim2.new(0, 188, 0, 30) or UDim2.new(0, 188, 0, 220)
        MinBtn.Text = isMinimized and "+" or "−"
    end)

    -- Drag logic
    local dragging, dragStart, startPos, dragInput = false, nil, nil, nil
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    TitleBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local d = input.Position - dragStart
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)

    local function UpdateSidePanel()
        MainFrame.Visible = ShowSidePanel
        if not ShowSidePanel then return end
        pcall(function()
            ChestLbl.Text  = "📦 Chests: "  .. #FindChests()
            PlayerLbl.Text = "👥 Players: " .. (#Players:GetPlayers() - 1)
            FruitLbl.Text  = "🍎 Fruits: "  .. #FindFruits()
            BerryLbl.Text  = "💰 Berries: " .. #FindBerries()
            EnemyLbl.Text  = "⚔️ Enemies: " .. #FindEnemies()

            local st = "⚡ Idle"
            if States.isChestFarming  then st = "🚜 Chest Farm"
            elseif States.isFruitFarming  then st = "🍎 Fruit Farm"
            elseif States.isEnemyFarming  then st = "⚔️ Enemy Farm"
            elseif States.isAttracting    then st = "🧲 Attracting"
            elseif States.isTeleporting   then st = "✈️ Teleporting"
            end
            StatusLbl.Text = st
        end)
    end

    -- ══ TELEPORT SYSTEM ══
    local function StopAllFarming()
        States.isChestFarming  = false
        States.isFruitFarming  = false
        States.isTeleporting   = false
        States.isEnemyFarming  = false
        States.isAttracting    = false
        enemyFarmActive        = false

        if currentTeleportConn then currentTeleportConn:Disconnect(); currentTeleportConn = nil end
        if attractConn         then attractConn:Disconnect();         attractConn = nil end

        local hrp = GetHumanoidRootPart()
        local hum = GetHumanoid()
        if hrp then
            for _, obj in pairs(hrp:GetChildren()) do
                if obj:IsA("BodyVelocity") or obj:IsA("BodyGyro") or obj:IsA("BodyPosition") then obj:Destroy() end
            end
        end
        if hum then hum.PlatformStand = false end
        local char = GetCharacter()
        if char then
            for _, p in pairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = true end
            end
        end
    end

    local function SmoothTeleport(targetCFrame, callback)
        local hrp = GetHumanoidRootPart()
        local hum = GetHumanoid()
        if not hrp or not hum or States.isTeleporting then return end

        States.isTeleporting = true
        local char = GetCharacter()
        for _, p in pairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end

        local startCF = hrp.CFrame
        local duration = (startCF.Position - targetCFrame.Position).Magnitude / teleportSpeed
        hum.PlatformStand = true

        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9); bv.Velocity = Vector3.zero; bv.Parent = hrp

        local bg = Instance.new("BodyGyro")
        bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9); bg.CFrame = targetCFrame; bg.Parent = hrp

        local t0 = tick()
        currentTeleportConn = RunService.Heartbeat:Connect(function()
            if not States.isTeleporting then
                if currentTeleportConn then currentTeleportConn:Disconnect(); currentTeleportConn = nil end
                return
            end
            local a = math.min((tick() - t0) / math.max(duration, 0.01), 1)
            hrp.CFrame = CFrame.new(startCF.Position:Lerp(targetCFrame.Position, a), targetCFrame.Position)
            if a >= 1 then
                currentTeleportConn:Disconnect(); currentTeleportConn = nil
                hrp.CFrame = targetCFrame
                bv:Destroy(); bg:Destroy()
                hum.PlatformStand = false
                task.wait(0.3)
                for _, p in pairs(char:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = true end
                end
                States.isTeleporting = false
                if callback then callback() end
            end
        end)
    end

    -- ══ CHEST / FRUIT FARMING ══
    local function StartChestFarming()
        if States.isChestFarming then
            StopAllFarming()
            Fluent:Notify({ Title = "⛔ Stopped", Content = "Chest farming stopped!", Duration = 2 })
            return
        end
        StopAllFarming(); States.isChestFarming = true
        Fluent:Notify({ Title = "📦 Starting", Content = "Chest farming started!", Duration = 2 })
        local function next()
            if not States.isChestFarming then return end
            task.wait(0.5)
            local chests = SortPartsByDistance(FindChests())
            if #chests == 0 then
                States.isChestFarming = false
                Fluent:Notify({ Title = "📦 Done", Content = "No more chests!", Duration = 3 })
                return
            end
            local c = chests[1]
            if not c or not c.Parent then next(); return end
            SmoothTeleport(CFrame.new(c.Position + Vector3.new(0, 5, 0)), function()
                task.wait(2); if States.isChestFarming then next() end
            end)
        end
        next()
    end

    local function StartFruitFarming()
        if States.isFruitFarming then
            StopAllFarming()
            Fluent:Notify({ Title = "⛔ Stopped", Content = "Fruit farming stopped!", Duration = 2 })
            return
        end
        StopAllFarming(); States.isFruitFarming = true
        Fluent:Notify({ Title = "🍎 Starting", Content = "Fruit farming started!", Duration = 2 })
        local function next()
            if not States.isFruitFarming then return end
            task.wait(0.5)
            local fruits = SortPartsByDistance(FindFruits())
            if #fruits == 0 then
                States.isFruitFarming = false
                Fluent:Notify({ Title = "🍎 Done", Content = "No more fruits!", Duration = 3 })
                return
            end
            local f = fruits[1]
            if not f or not f.Parent then next(); return end
            SmoothTeleport(CFrame.new(f.Position + Vector3.new(0, 5, 0)), function()
                task.wait(2); if States.isFruitFarming then next() end
            end)
        end
        next()
    end

    -- ══ ENEMY SYSTEM ══
    local function ExpandEnemyHitboxes(size)
        local folder = workspace:FindFirstChild("Enemies")
        if not folder then return 0 end
        local count = 0
        for _, enemy in pairs(folder:GetChildren()) do
            if enemy:IsA("Model") then
                local hrp = enemy:FindFirstChild("HumanoidRootPart")
                if hrp then
                    pcall(function() hrp.Size = Vector3.new(size, size, size) end)
                    count += 1
                end
            end
        end
        return count
    end

    local function StartEnemyFarming()
        if States.isEnemyFarming then
            StopAllFarming()
            Fluent:Notify({ Title = "⛔ Stopped", Content = "Enemy farming stopped!", Duration = 2 })
            return
        end
        StopAllFarming(); States.isEnemyFarming = true; enemyFarmActive = true
        Fluent:Notify({ Title = "⚔️ Starting", Content = "Enemy farming started!", Duration = 2 })

        task.spawn(function()
            while enemyFarmActive do
                task.wait(0.5)
                if not States.isEnemyFarming then break end

                local enemies = SortModelsByDistance(FindEnemies())
                if #enemies == 0 then task.wait(3); continue end

                local target    = enemies[1]
                local tHRP      = target:FindFirstChild("HumanoidRootPart")
                local tHum      = target:FindFirstChildOfClass("Humanoid")
                if not tHRP or not tHum then continue end

                -- Expand target hitbox
                pcall(function() tHRP.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize) end)

                local char = GetCharacter()
                local pHRP = GetHumanoidRootPart()
                local pHum = GetHumanoid()
                if not pHRP or not pHum or not char then continue end

                -- Disable collision, enable fly mode
                for _, p in pairs(char:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
                pHum.PlatformStand = true

                local bPos = Instance.new("BodyPosition")
                bPos.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                bPos.D = 200; bPos.P = 20000
                bPos.Parent = pHRP

                local timeout = tick() + 30
                while enemyFarmActive and tHum and tHum.Health > 0 and tick() < timeout do
                    if tHRP and tHRP.Parent then
                        -- Hover above enemy head, outside its attack reach
                        bPos.Position = tHRP.Position + Vector3.new(0, hitboxSize * 0.6 + 4, 0)
                        pHRP.CFrame = CFrame.new(bPos.Position, tHRP.Position)
                    end
                    -- Auto-attack with equipped tool
                    pcall(function()
                        local tool = char:FindFirstChildOfClass("Tool")
                        if tool then tool:Activate() end
                    end)
                    task.wait(0.15)
                end

                bPos:Destroy()
                pHum.PlatformStand = false
                for _, p in pairs(char:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = true end
                end
                task.wait(0.5)
            end
        end)
    end

    local function StartAttracting()
        if States.isAttracting then
            States.isAttracting = false
            if attractConn then attractConn:Disconnect(); attractConn = nil end
            Fluent:Notify({ Title = "⛔ Stopped", Content = "Attraction stopped!", Duration = 2 })
            return
        end
        States.isAttracting = true
        Fluent:Notify({ Title = "🧲 Active", Content = "Attracting enemies!", Duration = 2 })

        attractConn = RunService.Heartbeat:Connect(function()
            if not States.isAttracting then
                attractConn:Disconnect(); attractConn = nil
                return
            end
            pcall(function()
                local hrp = GetHumanoidRootPart()
                if not hrp then return end
                local targetPos = hrp.CFrame * CFrame.new(0, 0, -attractDistance)
                for _, enemy in pairs(FindEnemies()) do
                    local eHRP = enemy:FindFirstChild("HumanoidRootPart")
                    if eHRP then
                        eHRP.CFrame = CFrame.new(targetPos.Position, hrp.Position)
                    end
                end
            end)
        end)
    end

    -- ══ FLUENT WINDOW ══
    local Window = Fluent:CreateWindow({
        Title      = "MinirickHub V2 | By Minirick ⚡",
        SubTitle   = "Advanced Blox Fruits Script",
        TabWidth   = 160,
        Size       = UDim2.fromOffset(580, 460),
        Acrylic    = true,
        Theme      = "Dark",
        MinimizeKey = Enum.KeyCode.K,   -- open/close with K
    })

    local Tabs = {
        Main     = Window:AddTab({ Title = "Main",      Icon = "home"    }),
        Teleport = Window:AddTab({ Title = "Teleports", Icon = "map-pin" }),
        Farm     = Window:AddTab({ Title = "Farm",      Icon = "zap"     }),
        Enemies  = Window:AddTab({ Title = "Enemies",   Icon = "sword"   }),
        ESP      = Window:AddTab({ Title = "ESP",       Icon = "eye"     }),
        Links    = Window:AddTab({ Title = "Links",     Icon = "link"    }),
    }

    -- ── Main Tab ──
    Tabs.Main:AddParagraph({ Title = "Welcome to MinirickHub V2",
        Content = "Advanced script for Blox Fruits with farming, ESP and teleport features. Press K to toggle." })

    Tabs.Main:AddButton({ Title = "⛔ Stop All Farming", Callback = function()
        StopAllFarming()
        Fluent:Notify({ Title = "⛔ Stopped", Content = "All operations stopped!", Duration = 2 })
    end })

    -- ── Teleport Tab ──
    Tabs.Teleport:AddParagraph({ Title = "Island Teleportation", Content = "Select an island and teleport" })

    local islandNames = {}
    for name in pairs(Islands) do table.insert(islandNames, name) end
    table.sort(islandNames)
    local selectedIsland = islandNames[1]

    Tabs.Teleport:AddDropdown("IslandSelect", {
        Title  = "Select Island",
        Values = islandNames,
        Default = 1,
        Callback = function(v) selectedIsland = v end,
    })

    Tabs.Teleport:AddButton({ Title = "🚀 Teleport to Island", Callback = function()
        if Islands[selectedIsland] then
            SmoothTeleport(Islands[selectedIsland], function()
                Fluent:Notify({ Title = "✅ Arrived", Content = "Teleported to " .. selectedIsland, Duration = 2 })
            end)
        end
    end })

    Tabs.Teleport:AddButton({ Title = "💰 Teleport to Nearest Berry", Callback = function()
        local berries = FindBerries()
        if #berries == 0 then
            Fluent:Notify({ Title = "❌ Not Found", Content = "No berries found in map!", Duration = 3 })
            return
        end
        local hrp = GetHumanoidRootPart()
        if hrp then
            table.sort(berries, function(a, b)
                return (a.part.Position - hrp.Position).Magnitude < (b.part.Position - hrp.Position).Magnitude
            end)
        end
        SmoothTeleport(CFrame.new(berries[1].part.Position + Vector3.new(0, 6, 0)), function()
            Fluent:Notify({ Title = "✅ Arrived", Content = "Teleported to Berry!", Duration = 2 })
        end)
    end })

    Tabs.Teleport:AddSlider("TeleportSpeed", {
        Title   = "Teleport Speed",
        Min     = 100, Max = 1000, Default = 350, Rounding = 0,
        Callback = function(v) teleportSpeed = v end,
    })

    -- ── Farm Tab ──
    Tabs.Farm:AddParagraph({ Title = "Auto Farming", Content = "Automatically farm chests and fruits" })

    Tabs.Farm:AddButton({ Title = "📦 Start/Stop Chest Farming", Callback = function() StartChestFarming() end })
    Tabs.Farm:AddButton({ Title = "🍎 Start/Stop Fruit Farming", Callback = function() StartFruitFarming() end })

    -- ── Enemies Tab ──
    Tabs.Enemies:AddParagraph({ Title = "Enemy System",
        Content = "Tools for enemies inside the Enemies folder. Expand hitboxes, auto-farm, or attract all enemies to you." })

    Tabs.Enemies:AddSlider("HitboxSize", {
        Title   = "Hitbox Size",
        Min     = 5, Max = 60, Default = 10, Rounding = 0,
        Callback = function(v) hitboxSize = v end,
    })

    Tabs.Enemies:AddButton({ Title = "💥 Expand Enemy Hitboxes Now", Callback = function()
        local n = ExpandEnemyHitboxes(hitboxSize)
        Fluent:Notify({ Title = "💥 Done", Content = "Expanded " .. n .. " enemies to " .. hitboxSize .. " studs", Duration = 3 })
    end })

    Tabs.Enemies:AddButton({ Title = "⚔️ Start/Stop Enemy Auto Farm", Callback = function() StartEnemyFarming() end })

    Tabs.Enemies:AddParagraph({ Title = "Attract System",
        Content = "Pulls all enemies to a fixed point in front of you. Adjust distance below." })

    Tabs.Enemies:AddSlider("AttractDistance", {
        Title   = "Attract Distance (studs)",
        Min     = 3, Max = 60, Default = 10, Rounding = 0,
        Callback = function(v) attractDistance = v end,
    })

    Tabs.Enemies:AddButton({ Title = "🧲 Start/Stop Attract Enemies", Callback = function() StartAttracting() end })

    -- ── ESP Tab ──
    Tabs.ESP:AddParagraph({ Title = "ESP — Highlight Mode",
        Content = "Uses Roblox Highlights. Zero lag, no geometry. Max 31 active at once." })

    local ChestESPTog = Tabs.ESP:AddToggle("ChestESP", { Title = "💎 ESP Chests", Default = false })
    ChestESPTog:OnChanged(function(v)
        ESPEnabled.Chests = v
        if not v then for obj in pairs(ESPObjects) do
            if obj and (obj.Name == "Chest1" or obj.Name == "Chest2") then RemoveESP(obj) end
        end end
    end)

    local PlayerESPTog = Tabs.ESP:AddToggle("PlayerESP", { Title = "👤 ESP Players", Default = false })
    PlayerESPTog:OnChanged(function(v)
        ESPEnabled.Players = v
        if not v then for obj in pairs(ESPObjects) do
            if obj and obj:IsA("Model") and Players:GetPlayerFromCharacter(obj) then RemoveESP(obj) end
        end end
    end)

    local FruitESPTog = Tabs.ESP:AddToggle("FruitESP", { Title = "🍎 ESP Fruits", Default = false })
    FruitESPTog:OnChanged(function(v)
        ESPEnabled.Fruits = v
        if not v then for obj in pairs(ESPObjects) do
            if obj and obj:IsA("Tool") and string.find(obj.Name, "Fruit") then RemoveESP(obj) end
        end end
    end)

    local BerryESPTog = Tabs.ESP:AddToggle("BerryESP", { Title = "💰 ESP Berries", Default = false })
    BerryESPTog:OnChanged(function(v)
        ESPEnabled.Berries = v
        if not v then for obj in pairs(ESPObjects) do
            if obj and obj:IsA("Model") and tonumber(obj.Name) then RemoveESP(obj) end
        end end
    end)

    local EnemyESPTog = Tabs.ESP:AddToggle("EnemyESP", { Title = "⚔️ ESP Enemies", Default = false })
    EnemyESPTog:OnChanged(function(v)
        ESPEnabled.Enemies = v
        if not v then
            local folder = workspace:FindFirstChild("Enemies")
            if folder then for obj in pairs(ESPObjects) do
                if obj and obj.Parent == folder then RemoveESP(obj) end
            end end
        end
    end)

    Tabs.ESP:AddParagraph({ Title = "Server Info Panel", Content = "Floating draggable panel with live server stats" })

    local SidePanelTog = Tabs.ESP:AddToggle("SidePanel", { Title = "📊 Show Server Info Panel", Default = false })
    SidePanelTog:OnChanged(function(v) ShowSidePanel = v; UpdateSidePanel() end)

    -- ── Links Tab ──
    Tabs.Links:AddParagraph({ Title = "Important Links", Content = "Quick access to community and resources" })

    Tabs.Links:AddButton({ Title = "💬 Copy Discord Link", Callback = function()
        setclipboard(DISCORD_SERVER)
        Fluent:Notify({ Title = "Discord", Content = "Link copied!", Duration = 3 })
    end })

    Tabs.Links:AddButton({ Title = "🔑 Copy Key Link", Callback = function()
        setclipboard(LINK_KEY)
        Fluent:Notify({ Title = "Key Link", Content = "Key link copied!", Duration = 3 })
    end })

    Tabs.Links:AddButton({ Title = "🌐 Website", Callback = function()
        setclipboard(WEBSITE)
        Fluent:Notify({ Title = "Website", Content = "Link copied: " .. WEBSITE, Duration = 3 })
    end })

    Tabs.Links:AddButton({ Title = "📺 YouTube Channel", Callback = function()
        setclipboard("https://youtube.com/@SoyMinirick")
        Fluent:Notify({ Title = "YouTube", Content = "Channel link copied!", Duration = 3 })
    end })

    Tabs.Links:AddParagraph({ Title = "Script Info",
        Content = "Version: " .. VERSION_SCRIPT .. "\nBy: Minirick\nUpdated: " .. os.date("%d/%m/%Y") })

    Tabs.Links:AddButton({ Title = "🗑️ Destroy Script", Callback = function()
        StopAllFarming(); ClearAllESP()
        if SidePanelGui then SidePanelGui:Destroy() end
        Fluent:Notify({ Title = "Destroyed", Content = "Script removed successfully", Duration = 3 })
        task.wait(1); Window:Destroy()
    end })

    -- ══ UPDATE LOOPS ══
    task.spawn(function()
        while task.wait(3) do
            pcall(function()
                if ESPEnabled.Chests  then UpdateChestESP()   end
                if ESPEnabled.Players then UpdatePlayerESP()  end
                if ESPEnabled.Fruits  then UpdateFruitESP()   end
                if ESPEnabled.Berries then UpdateBerriesESP() end
                if ESPEnabled.Enemies then UpdateEnemyESP()   end
            end)
        end
    end)

    task.spawn(function()
        while task.wait(2) do pcall(UpdateSidePanel) end
    end)

    -- Prune stale ESP entries every 15s
    task.spawn(function()
        while task.wait(15) do
            pcall(function()
                for obj in pairs(ESPObjects) do
                    if not obj or not obj.Parent then RemoveESP(obj) end
                end
            end)
        end
    end)

    -- ══ EVENTS ══
    LocalPlayer.CharacterAdded:Connect(function()
        task.wait(1); StopAllFarming(); ClearAllESP()
    end)

    -- ══ INIT ══
    Fluent:Notify({ Title = "✅ MinirickHub V2", Content = "Loaded v" .. VERSION_SCRIPT .. " — Press K to toggle", Duration = 5 })
    print("════════════════════════════════")
    print("✅ MINIRICKHUB V2 LOADED  v" .. VERSION_SCRIPT)
    print("Press K to toggle UI")
    print("By Minirick")
    print("════════════════════════════════")
end

-- ══════════════════ KEY SYSTEM (Fluent-based) ══════════════════
local function mostrarKeySystem()
    local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()

    local KeyWindow = Fluent:CreateWindow({
        Title       = "🔐 MinirickHub V2",
        SubTitle    = "Key Verification",
        TabWidth    = 200,
        Size        = UDim2.fromOffset(440, 300),
        Acrylic     = true,
        Theme       = "Dark",
        MinimizeKey = Enum.KeyCode.K,
    })

    local KeyTab = KeyWindow:AddTab({ Title = "🔑 Verify Key", Icon = "key" })

    KeyTab:AddParagraph({ Title = "How to Get Your Key",
        Content = "1. Click 'Get Key' to copy the link\n2. Open in browser & complete verification\n3. Copy the key you receive\n4. Paste it below and click Verify" })

    KeyTab:AddButton({ Title = "🔗 Get Key", Callback = function()
        setclipboard(LINK_KEY)
        Fluent:Notify({ Title = "Link Copied", Content = "Paste in your browser to get key", Duration = 5 })
    end })

    KeyTab:AddButton({ Title = "💬 Join Discord", Callback = function()
        setclipboard(DISCORD_SERVER)
        Fluent:Notify({ Title = "Discord Copied", Content = "Join for support & updates!", Duration = 5 })
    end })

    local keyInput = ""
    KeyTab:AddInput("KeyInput", {
        Title       = "Enter Key",
        Placeholder = "Paste your key here...",
        Callback    = function(v) keyInput = v end,
    })

    KeyTab:AddButton({ Title = "✅ Verify Key", Callback = function()
        if keyInput == KEY_VALIDA then
            guardarKey()
            Fluent:Notify({ Title = "✅ Correct!", Content = "Key verified. Loading script...", Duration = 3 })
            task.wait(2)
            KeyWindow:Destroy()
            task.wait(0.5)
            cargarScriptPrincipal()
        else
            Fluent:Notify({ Title = "❌ Invalid Key", Content = "That key is incorrect. Try again.", Duration = 4 })
        end
    end })
end

-- ══════════════════ ENTRY POINT ══════════════════
if keyGuardada() then
    print("[MinirickHub] Key found — loading main script...")
    cargarScriptPrincipal()
else
    print("[MinirickHub] No key — showing key system...")
    mostrarKeySystem()
end
