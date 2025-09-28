--// Load Kavo UI Library
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()

--// Custom Colors
local colors = {
    SchemeColor = Color3.fromRGB(255, 0, 128),
    Background = Color3.fromRGB(20, 20, 20),
    Header = Color3.fromRGB(30, 30, 30),
    TextColor = Color3.fromRGB(255,255,255),
    ElementColor = Color3.fromRGB(40, 40, 40)
}

--// Create Window
local Window = Library.CreateLib("Buzz Hub", colors)

------------------------------------------------
-- UI TOGGLE TAB
------------------------------------------------
local UITab = Window:NewTab("UI")
local UISection = UITab:NewSection("Main")
UISection:NewButton("Toggle Hub", "Open / Close Buzz Hub", function()
    Library:ToggleUI()
end)

------------------------------------------------
-- GENERAL TAB
------------------------------------------------
local GeneralTab = Window:NewTab("General")
local GeneralSection = GeneralTab:NewSection("Player Settings")

-- WalkSpeed
GeneralSection:NewTextBox("WalkSpeed", "Enter number (16-9999)", function(val)
    local num = tonumber(val)
    if num then
        num = math.clamp(num, 16, 9999)
        local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum then hum.WalkSpeed = num end
    end
end)

-- JumpPower
GeneralSection:NewTextBox("JumpPower", "Enter number (16-9999)", function(val)
    local num = tonumber(val)
    if num then
        num = math.clamp(num, 16, 9999)
        local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum then hum.JumpPower = num end
    end
end)

-- Reset Defaults
GeneralSection:NewButton("Reset Stats", "Reset WalkSpeed & JumpPower", function()
    local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("Humanoid")
    if hum then
        hum.WalkSpeed = 16
        hum.JumpPower = 50
    end
end)

-- Infinite Jump
getgenv().InfiniteJump = false
GeneralSection:NewToggle("Infinite Jump", "Toggle Infinite Jump", function(state)
    getgenv().InfiniteJump = state
end)

game:GetService("UserInputService").JumpRequest:Connect(function()
    if getgenv().InfiniteJump then
        local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

------------------------------------------------
-- COMBAT TAB (CamLock)
------------------------------------------------
local CombatTab = Window:NewTab("Combat")
local CombatSection = CombatTab:NewSection("CamLock")

getgenv().CamLock = false
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")

-- Find Nearest Target
local function GetNearestTarget()
    local nearest, dist = nil, math.huge
    for _,plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = plr.Character.HumanoidRootPart
            local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            if onScreen then
                local mag = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                -- wall check
                local ray = Ray.new(Camera.CFrame.Position, (hrp.Position - Camera.CFrame.Position).Unit * (hrp.Position - Camera.CFrame.Position).Magnitude)
                local part = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character})
                if not part or part:IsDescendantOf(plr.Character) then
                    if mag < dist then
                        nearest = hrp
                        dist = mag
                    end
                end
            end
        end
    end
    return nearest
end

-- CamLock Update
RunService.RenderStepped:Connect(function()
    if getgenv().CamLock then
        local target = GetNearestTarget()
        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position + Vector3.new(0,1.5,0))
        end
    end
end)

-- Toggle CamLock
CombatSection:NewToggle("Enable CamLock", "Toggle CamLock On/Off", function(state)
    getgenv().CamLock = state
end)

------------------------------------------------
-- VISUAL TAB (ESP)
------------------------------------------------
local VisualTab = Window:NewTab("Visual")
local VisualSection = VisualTab:NewSection("ESP")

-- Simple ESP (Name, Health, Hitbox)
getgenv().ESPEnabled = false

VisualSection:NewToggle("Enable ESP", "Show players with ESP", function(state)
    getgenv().ESPEnabled = state
end)

-- ESP Logic
local function CreateBillboard(plr)
    if plr.Character and plr.Character:FindFirstChild("Head") and not plr.Character.Head:FindFirstChild("BuzzESP") then
        local bb = Instance.new("BillboardGui", plr.Character.Head)
        bb.Name = "BuzzESP"
        bb.Size = UDim2.new(0,200,0,50)
        bb.StudsOffset = Vector3.new(0,3,0)
        bb.AlwaysOnTop = true

        local label = Instance.new("TextLabel", bb)
        label.Size = UDim2.new(1,0,1,0)
        label.TextColor3 = Color3.new(1,0,0)
        label.TextScaled = true
        label.BackgroundTransparency = 1
        label.Text = plr.Name .. " | HP: ???"

        plr.Character:FindFirstChildOfClass("Humanoid").HealthChanged:Connect(function(hp)
            label.Text = plr.Name .. " | HP: " .. math.floor(hp)
        end)
    end
end

RunService.RenderStepped:Connect(function()
    if getgenv().ESPEnabled then
        for _,plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                CreateBillboard(plr)
            end
        end
    else
        for _,plr in pairs(Players:GetPlayers()) do
            if plr.Character and plr.Character:FindFirstChild("Head") then
                local esp = plr.Character.Head:FindFirstChild("BuzzESP")
                if esp then esp:Destroy() end
            end
        end
    end
end)