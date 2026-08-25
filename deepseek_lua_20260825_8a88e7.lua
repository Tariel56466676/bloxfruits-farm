--[[
    Blox Fruits Auto-Farm Script
    GitHub: https://github.com/yourusername/bloxfruits-farm
]]

-- Служебные функции
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local function Tween(obj, props, t, style, dir)
    style = style or Enum.EasingStyle.Quint
    dir = dir or Enum.EasingDirection.Out
    TweenService:Create(obj, TweenInfo.new(t, style, dir), props):Play()
end

local function New(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do
        if k ~= "Children" and k ~= "Parent" then
            pcall(function() inst[k] = v end)
        end
    end
    if props.Children then
        for _, c in ipairs(props.Children) do
            pcall(function() c.Parent = inst end)
        end
    end
    inst.Parent = props.Parent or parent
    return inst
end

-- Основные переменные
local Farm = {
    Enabled = false,
    Type = "Mobs",
    TargetMob = nil,
    TargetBoss = nil,
    SelectedFruit = nil,
    SelectedMaterial = nil,
    Distance = 250,
    WaitTime = 0.5,
    EquipWeapon = false,
}

-- Функции для фарма
local function GetClosestMob()
    local closest = nil
    local shortest = Farm.Distance
    for _, v in pairs(Workspace.Enemies:GetChildren()) do
        if v:IsA("Model") and v.Humanoid and v.Humanoid.Health > 0 then
            local dist = (v.HumanoidRootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
            if dist < shortest and not v:FindFirstChild("IsBoss") then
                closest = v
                shortest = dist
            end
        end
    end
    return closest
end

local function GetClosestBoss()
    local closest = nil
    local shortest = Farm.Distance
    for _, v in pairs(Workspace.Enemies:GetChildren()) do
        if v:IsA("Model") and v.Humanoid and v.Humanoid.Health > 0 and v:FindFirstChild("IsBoss") then
            local dist = (v.HumanoidRootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
            if dist < shortest then
                closest = v
                shortest = dist
            end
        end
    end
    return closest
end

local function GetClosestFruit()
    local closest = nil
    local shortest = Farm.Distance
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("Tool") and v:FindFirstChild("Handle") and v.Name:find("Fruit") then
            local dist = (v.Handle.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
            if dist < shortest then
                closest = v
                shortest = dist
            end
        end
    end
    return closest
end

local function FarmLoop()
    while Farm.Enabled do
        RunService.Heartbeat:Wait()
        if not LocalPlayer.Character or not LocalPlayer.Character.HumanoidRootPart then continue end
        
        local target = nil
        if Farm.Type == "Mobs" then
            target = GetClosestMob()
        elseif Farm.Type == "Bosses" then
            target = GetClosestBoss()
        elseif Farm.Type == "Fruits" then
            target = GetClosestFruit()
        end
        
        if target then
            local hrp = LocalPlayer.Character.HumanoidRootPart
            local targetPos = target:IsA("Tool") and target.Handle.Position or target.HumanoidRootPart.Position
            hrp.CFrame = CFrame.new(targetPos + Vector3.new(0, 5, 0))
            wait(0.1)
            
            if Farm.Type ~= "Fruits" then
                local hum = LocalPlayer.Character.Humanoid
                hum:EquipTool(hum:FindFirstChildWhichIsA("Tool"))
                wait(0.2)
                game:GetService("VirtualInputManager"):SendMouseButtonEvent(0, 0, 0, true, game, 0)
                wait(0.1)
                game:GetService("VirtualInputManager"):SendMouseButtonEvent(0, 0, 0, false, game, 0)
            else
                local tool = LocalPlayer.Character:FindFirstChildWhichIsA("Tool")
                if tool then
                    LocalPlayer.Character.Humanoid:EquipTool(tool)
                    wait(0.3)
                    tool:Activate()
                end
            end
        end
        
        wait(Farm.WaitTime)
    end
end

local function AutoEquipWeapon()
    if not Farm.EquipWeapon then return end
    local hum = LocalPlayer.Character and LocalPlayer.Character.Humanoid
    if not hum then return end
    
    local weapons = {"Melee", "Sword", "Gun", "Blox Fruit"}
    for _, weaponType in ipairs(weapons) do
        local tool = LocalPlayer.Backpack:FindFirstChild(weaponType) or LocalPlayer.Character:FindFirstChild(weaponType)
        if tool then
            hum:EquipTool(tool)
            break
        end
    end
end

local function FarmMaterials(materialName)
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("Part") and v.Name:find(materialName) then
            LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(v.Position + Vector3.new(0, 2, 0))
            wait(0.5)
            game:GetService("VirtualInputManager"):SendKeyEvent(true, "E", false, game)
            wait(0.1)
            game:GetService("VirtualInputManager"):SendKeyEvent(false, "E", false, game)
        end
    end
end

local Islands = {
    ["Jungle"] = CFrame.new(-1187, 50, 889),
    ["Pirate Village"] = CFrame.new(-123, 50, 607),
    ["Marine Fortress"] = CFrame.new(1739, 50, 310),
    ["Sky Islands"] = CFrame.new(400, 300, 300),
    ["Frozen Village"] = CFrame.new(123, 50, -456),
}

local function TeleportToIsland(islandName)
    if Islands[islandName] then
        LocalPlayer.Character.HumanoidRootPart.CFrame = Islands[islandName]
    end
end

-- UI интерфейс
local function CreateUI()
    local SG = Instance.new("ScreenGui")
    SG.Name = "BloxFruitsFarm"
    SG.ZIndexBehavior = Enum.ZIndexBehavior.Global
    SG.ResetOnSpawn = false
    SG.Parent = game:GetService("CoreGui")
    
    local MainFrame = New("Frame", {
        Size = UDim2.new(0, 250, 0, 350),
        Position = UDim2.new(0.1, 0, 0.3, 0),
        BackgroundColor3 = Color3.fromRGB(20, 15, 30),
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        Active = true,
        Draggable = true,
        Children = {
            New("UICorner", { CornerRadius = UDim.new(0, 8) }),
            New("UIStroke", {
                Color = Color3.fromRGB(120, 50, 200),
                Transparency = 0.4,
                Thickness = 1
            })
        }
    }, SG)
    
    New("TextLabel", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,
        Font = Enum.Font.FredokaOne,
        Text = "🍎 Blox Fruits Farm",
        TextColor3 = Color3.fromRGB(255, 200, 100),
        TextSize = 16,
        TextScaled = true
    }, MainFrame)
    
    local ToggleBtn = New("TextButton", {
        Size = UDim2.new(0.8, 0, 0, 35),
        Position = UDim2.new(0.1, 0, 0.12, 0),
        BackgroundColor3 = Color3.fromRGB(50, 30, 80),
        BackgroundTransparency = 0.3,
        Text = "▶ Start Farm",
        TextColor3 = Color3.fromRGB(200, 200, 255),
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        Children = {
            New("UICorner", { CornerRadius = UDim.new(0, 5) })
        }
    }, MainFrame)
    
    ToggleBtn.MouseButton1Click:Connect(function()
        Farm.Enabled = not Farm.Enabled
        ToggleBtn.Text = Farm.Enabled and "⏹ Stop Farm" or "▶ Start Farm"
        if Farm.Enabled then
            spawn(FarmLoop)
            spawn(AutoEquipWeapon)
        end
    end)
    
    local TypeDropdown = New("TextButton", {
        Size = UDim2.new(0.8, 0, 0, 30),
        Position = UDim2.new(0.1, 0, 0.25, 0),
        BackgroundColor3 = Color3.fromRGB(30, 20, 50),
        BackgroundTransparency = 0.3,
        Text = "Mobs",
        TextColor3 = Color3.fromRGB(180, 180, 255),
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        Children = {
            New("UICorner", { CornerRadius = UDim.new(0, 5) })
        }
    }, MainFrame)
    
    TypeDropdown.MouseButton1Click:Connect(function()
        local types = {"Mobs", "Bosses", "Fruits"}
        local currentIdx = table.find(types, Farm.Type) or 1
        Farm.Type = types[currentIdx % #types + 1]
        TypeDropdown.Text = Farm.Type
    end)
    
    local WeaponToggle = New("TextButton", {
        Size = UDim2.new(0.4, 0, 0, 25),
        Position = UDim2.new(0.05, 0, 0.35, 0),
        BackgroundColor3 = Color3.fromRGB(30, 50, 80),
        BackgroundTransparency = 0.3,
        Text = "🔫 Auto Weapon",
        TextColor3 = Color3.fromRGB(150, 200, 255),
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        Children = {
            New("UICorner", { CornerRadius = UDim.new(0, 5) })
        }
    }, MainFrame)
    
    WeaponToggle.MouseButton1Click:Connect(function()
        Farm.EquipWeapon = not Farm.EquipWeapon
        WeaponToggle.Text = Farm.EquipWeapon and "🔫 On" or "🔫 Off"
    end)
    
    local IslandDropdown = New("TextButton", {
        Size = UDim2.new(0.4, 0, 0, 25),
        Position = UDim2.new(0.55, 0, 0.35, 0),
        BackgroundColor3 = Color3.fromRGB(30, 50, 80),
        BackgroundTransparency = 0.3,
        Text = "🌍 Teleport",
        TextColor3 = Color3.fromRGB(150, 200, 255),
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        Children = {
            New("UICorner", { CornerRadius = UDim.new(0, 5) })
        }
    }, MainFrame)
    
    IslandDropdown.MouseButton1Click:Connect(function()
        local islandNames = {}
        for name, _ in pairs(Islands) do
            table.insert(islandNames, name)
        end
        local selected = islandNames[math.random(1, #islandNames)]
        TeleportToIsland(selected)
    end)
    
    local MaterialDropdown = New("TextButton", {
        Size = UDim2.new(0.8, 0, 0, 25),
        Position = UDim2.new(0.1, 0, 0.45, 0),
        BackgroundColor3 = Color3.fromRGB(40, 40, 60),
        BackgroundTransparency = 0.3,
        Text = "🔧 Farm Materials: Scrap",
        TextColor3 = Color3.fromRGB(200, 180, 255),
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        Children = {
            New("UICorner", { CornerRadius = UDim.new(0, 5) })
        }
    }, MainFrame)
    
    local materials = {"Scrap", "Iron", "Gold", "Wood", "Crystal"}
    local materialIdx = 1
    MaterialDropdown.MouseButton1Click:Connect(function()
        materialIdx = materialIdx % #materials + 1
        local mat = materials[materialIdx]
        MaterialDropdown.Text = "🔧 Farm Materials: " .. mat
        Farm.SelectedMaterial = mat
        spawn(function()
            FarmMaterials(mat)
        end)
    end)
    
    New("TextButton", {
        Size = UDim2.new(0, 25, 0, 25),
        Position = UDim2.new(1, -30, 0, 5),
        BackgroundTransparency = 1,
        Text = "X",
        TextColor3 = Color3.fromRGB(255, 80, 80),
        TextSize = 16,
        Font = Enum.Font.FredokaOne,
        Children = {
            New("UICorner", { CornerRadius = UDim.new(1, 0) })
        }
    }, MainFrame).MouseButton1Click:Connect(function()
        SG:Destroy()
    end)
end

spawn(function()
    if not game:IsLoaded() then game.Loaded:Wait() end
    wait(1)
    CreateUI()
    print("🍎 Blox Fruits Farm Script Loaded!")
end)