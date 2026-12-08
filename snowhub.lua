local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local lp = Players.LocalPlayer or Players.PlayerAdded:Wait()
local parentGui = (type(gethui) == "function" and pcall(gethui) and gethui()) or lp:WaitForChild("PlayerGui")

local sg = Instance.new("ScreenGui")
sg.Name = "SnowHubStepUI"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 999
sg.Parent = parentGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(540, 340)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
main.Active = true
main.Parent = sg

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(240, 240, 245)
stroke.Thickness = 1.5
stroke.Parent = main

local scale = Instance.new("UIScale")
scale.Parent = main

local function fitScreen()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(800, 450)
    scale.Scale = math.clamp(math.min((vp.X - 16) / 540, (vp.Y - 16) / 340, 1), 0.5, 1)
end
fitScreen()

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -24, 0, 36)
title.Position = UDim2.new(0, 12, 0, 6)
title.BackgroundTransparency = 1
title.Text = "❄ SNOW HUB • STEP 1 OK"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = main
