-- === Lumin Style Cheat | Silent Aimbot (только голова) + ESP ===
-- Меню как на твоём скрине

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Settings = {
    Aimbot = {Enabled = false, FOV = 150, TeamCheck = true, WallCheck = false},
    ESP = {Enabled = true, Boxes = true, Names = true, Health = true, Tracers = true, Color = Color3.fromRGB(0, 255, 100)},
    Menu = {Visible = true}
}

local ESPObjects = {}

-- ==================== ФУНКЦИИ ====================
local function WorldToScreen(pos)
    local vec, onScreen = Camera:WorldToViewportPoint(pos)
    return Vector2.new(vec.X, vec.Y), onScreen
end

local function GetHead(plr)
    local char = plr.Character
    if not char then return nil end
    return char:FindFirstChild("Head")
end

local function GetClosestPlayer()
    local mouse = UserInputService:GetMouseLocation()
    local closest, dist = nil, Settings.Aimbot.FOV

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer or not plr.Character then continue end
        if Settings.Aimbot.TeamCheck and plr.Team == LocalPlayer.Team then continue end

        local head = GetHead(plr)
        if not head then continue end

        local screen, onScreen = WorldToScreen(head.Position)
        if not onScreen then continue end

        local d = (mouse - screen).Magnitude
        if d < dist then
            dist = d
            closest = plr
        end
    end
    return closest
end

-- Silent Aimbot
local mt = getrawmetatable(game)
local old = mt.__namecall
setreadonly(mt, false)

mt.__namecall = newcclosure(function(self, ...)
    local args = {...}
    local method = getnamecallmethod()

    if Settings.Aimbot.Enabled and (method == "FireServer") and 
       (self.Name:find("Bullet") or self.Name:find("Shoot") or self.Name:find("Fire") or self.Name:find("Hit")) then
        local target = GetClosestPlayer()
        if target and target.Character then
            local head = GetHead(target)
            if head then
                if args[1] and typeof(args[1]) == "Vector3" then
                    args[1] = head.Position
                end
            end
        end
    end
    return old(self, unpack(args))
end)

setreadonly(mt, true)

-- ESP
RunService.RenderStepped:Connect(function()
    if not Settings.ESP.Enabled then
        for _, v in pairs(ESPObjects) do for _, o in pairs(v) do o.Visible = false end end
        return
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        local char = plr.Character
        if not char then continue end

        local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart")
        local head = GetHead(plr)
        local hum = char:FindFirstChild("Humanoid")

        if not root or not head then continue end

        if not ESPObjects[plr] then
            local box = Drawing.new("Square") box.Thickness = 2 box.Filled = false box.Color = Settings.ESP.Color
            local name = Drawing.new("Text") name.Size = 14 name.Center = true name.Outline = true name.Color = Color3.new(1,1,1)
            local health = Drawing.new("Text") health.Size = 13 health.Center = true health.Outline = true health.Color = Color3.new(0,1,0)
            local tracer = Drawing.new("Line") tracer.Thickness = 1.5 tracer.Color = Settings.ESP.Color
            ESPObjects[plr] = {Box=box, Name=name, Health=health, Tracer=tracer}
        end

        local esp = ESPObjects[plr]
        local rpos, ons = WorldToScreen(root.Position)
        local hpos = WorldToScreen(head.Position)

        if ons then
            local height = (rpos.Y - hpos.Y) * 1.8
            local width = height * 0.6

            esp.Box.Size = Vector2.new(width, height)
            esp.Box.Position = Vector2.new(rpos.X - width/2, hpos.Y)
            esp.Box.Visible = Settings.ESP.Boxes

            esp.Name.Text = plr.Name
            esp.Name.Position = Vector2.new(rpos.X, hpos.Y - 20)
            esp.Name.Visible = Settings.ESP.Names

            if hum then
                esp.Health.Text = math.floor(hum.Health) .. "%"
                esp.Health.Position = Vector2.new(rpos.X + width/2 + 15, rpos.Y)
                esp.Health.Visible = Settings.ESP.Health
            end

            esp.Tracer.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
            esp.Tracer.To = Vector2.new(rpos.X, rpos.Y)
            esp.Tracer.Visible = Settings.ESP.Tracers
        else
            for _, o in pairs(esp) do o.Visible = false end
        end
    end
end)

-- ==================== МЕНЮ В СТИЛЕ LUMIN ====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 380, 0, 460)
Main.Position = UDim2.new(0.5, -190, 0.5, -230)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 45)
TopBar.BackgroundColor3 = Color3.fromRGB(13, 13, 15)
TopBar.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -100, 1, 0)
Title.BackgroundTransparency = 1
Title.Text = "   Lumin Cheat - " .. LocalPlayer.Name
Title.TextColor3 = Color3.fromRGB(180, 255, 180)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 40, 0, 30)
CloseBtn.Position = UDim2.new(1, -45, 0.5, -15)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.new(1,1,1)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TopBar

local Scrolling = Instance.new("ScrollingFrame")
Scrolling.Size = UDim2.new(1, -20, 1, -60)
Scrolling.Position = UDim2.new(0, 10, 0, 50)
Scrolling.BackgroundTransparency = 1
Scrolling.ScrollBarThickness = 6
Scrolling.Parent = Main

local UIList = Instance.new("UIListLayout")
UIList.Padding = UDim.new(0, 8)
UIList.Parent = Scrolling

local function CreateToggle(parent, text, tbl, key)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 42)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
    btn.Text = "   " .. text .. ": " .. (tbl[key] and "ON" or "OFF")
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 16
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = parent

    btn.MouseButton1Click:Connect(function()
        tbl[key] = not tbl[key]
        btn.Text = "   " .. text .. ": " .. (tbl[key] and "ON" or "OFF")
    end)
end

-- Секции
local aimSec = Instance.new("Frame")
aimSec.Size = UDim2.new(1,0,0,140)
aimSec.BackgroundColor3 = Color3.fromRGB(25,25,28)
aimSec.Parent = Scrolling
local aimTitle = Instance.new("TextLabel")
aimTitle.Size = UDim2.new(1,0,0,30)
aimTitle.BackgroundTransparency = 1
aimTitle.Text = "   🔫 Silent Aimbot (только голова)"
aimTitle.TextColor3 = Color3.fromRGB(100, 200, 255)
aimTitle.Font = Enum.Font.GothamBold
aimTitle.Parent = aimSec

CreateToggle(aimSec, "Включить Aimbot", Settings.Aimbot, "Enabled")
CreateToggle(aimSec, "Team Check", Settings.Aimbot, "TeamCheck")

local espSec = Instance.new("Frame")
espSec.Size = UDim2.new(1,0,0,180)
espSec.BackgroundColor3 = Color3.fromRGB(25,25,28)
espSec.Parent = Scrolling
local espTitle = Instance.new("TextLabel")
espTitle.Size = UDim2.new(1,0,0,30)
espTitle.BackgroundTransparency = 1
espTitle.Text = "   👁️ ESP"
espTitle.TextColor3 = Color3.fromRGB(100, 200, 255)
espTitle.Font = Enum.Font.GothamBold
espTitle.Parent = espSec

CreateToggle(espSec, "Включить ESP", Settings.ESP, "Enabled")
CreateToggle(espSec, "Коробки", Settings.ESP, "Boxes")
CreateToggle(espSec, "Имена", Settings.ESP, "Names")
CreateToggle(espSec, "Здоровье", Settings.ESP, "Health")
CreateToggle(espSec, "Трейсеры", Settings.ESP, "Tracers")

CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

UserInputService.InputBegan:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.Insert then
        Main.Visible = not Main.Visible
    end
end)

print("✅ Lumin Style Cheat загружен! Нажми INSERT для меню.")
