local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local lp = Players.LocalPlayer or Players.PlayerAdded:Wait()

local parentGui = nil
if gethui then
    parentGui = gethui()
end
if not parentGui then
    parentGui = lp:WaitForChild("PlayerGui")
end

local sg = Instance.new("ScreenGui")
sg.Name = "SnowHubDelta"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 999
sg.Parent = parentGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(520, 320)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(15, 15, 19)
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
    scale.Scale = math.clamp(math.min((vp.X - 20) / 520, (vp.Y - 20) / 320, 1), 0.5, 1)
end
fitScreen()
if Workspace.CurrentCamera then
    Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScreen)
end

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 40)
top.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
top.Active = true
top.Parent = main

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 12)
topCorner.Parent = top

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -80, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "❄ SNOW HUB • DELTA"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = top

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(28, 28)
minBtn.Position = UDim2.new(1, -66, 0.5, -14)
minBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 44)
minBtn.Text = "—"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.Parent = top

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(28, 28)
closeBtn.Position = UDim2.new(1, -34, 0.5, -14)
closeBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 44)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.Parent = top

local reopen = Instance.new("TextButton")
reopen.Size = UDim2.fromOffset(50, 50)
reopen.Position = UDim2.new(0, 16, 0.5, -25)
reopen.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
reopen.Text = "❄"
reopen.TextColor3 = Color3.fromRGB(255, 255, 255)
reopen.Font = Enum.Font.GothamBold
reopen.TextSize = 20
reopen.Visible = false
reopen.Parent = sg

local rCorner = Instance.new("UICorner")
rCorner.CornerRadius = UDim.new(1, 0)
rCorner.Parent = reopen

local rStroke = Instance.new("UIStroke")
rStroke.Color = Color3.fromRGB(255, 255, 255)
rStroke.Thickness = 1.5
rStroke.Parent = reopen

minBtn.MouseButton1Click:Connect(function()
    main.Visible = false
    reopen.Visible = true
end)

reopen.MouseButton1Click:Connect(function()
    main.Visible = true
    reopen.Visible = false
end)

closeBtn.MouseButton1Click:Connect(function()
    sg:Destroy()
end)

local body = Instance.new("ScrollingFrame")
body.Size = UDim2.new(1, -24, 1, -52)
body.Position = UDim2.new(0, 12, 0, 46)
body.BackgroundTransparency = 1
body.ScrollBarThickness = 3
body.AutomaticCanvasSize = Enum.AutomaticSize.Y
body.CanvasSize = UDim2.new(0, 0, 0, 0)
body.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = body

local fogOn = false
local brightOn = false
local origFogS, origFogE = Lighting.FogStart, Lighting.FogEnd
local origAmb, origOut, origShad = Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.GlobalShadows

local function makeToggle(text, order, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 42)
    row.LayoutOrder = order
    row.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    row.Parent = body

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -76, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 12
    lbl.Parent = row

    local state = false
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(50, 24)
    btn.Position = UDim2.new(1, -60, 0.5, -12)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    btn.Text = "OFF"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Parent = row

    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 6)
    bc.Parent = btn

    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = state and "ON" or "OFF"
        btn.BackgroundColor3 = state and Color3.fromRGB(240, 240, 245) or Color3.fromRGB(50, 50, 58)
        btn.TextColor3 = state and Color3.fromRGB(15, 15, 18) or Color3.fromRGB(255, 255, 255)
        callback(state)
    end)
end

makeToggle("ตัดหมอก (No Fog)", 1, function(v)
    fogOn = v
    Lighting.FogStart = v and 100000 or origFogS
    Lighting.FogEnd = v and 100000 or origFogE
end)

makeToggle("สว่างกลางคืน (Fullbright)", 2, function(v)
    brightOn = v
    if v then
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(215, 215, 220)
        Lighting.OutdoorAmbient = Color3.fromRGB(225, 225, 230)
    else
        Lighting.GlobalShadows = origShad
        Lighting.Ambient = origAmb
        Lighting.OutdoorAmbient = origOut
    end
end)

RunService.RenderStepped:Connect(function()
    if fogOn then
        Lighting.FogStart = 100000
        Lighting.FogEnd = 100000
    end
    if brightOn then
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(215, 215, 220)
        Lighting.OutdoorAmbient = Color3.fromRGB(225, 225, 230)
    end
end)

local dragging = false
local dragStart, startPos
top.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = inp.Position
        startPos = main.Position
        inp.Changed:Connect(function()
            if inp.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(inp)
    if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
        local d = inp.Position - dragStart
        local sc = math.max(scale.Scale, 0.1)
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + (d.X / sc), startPos.Y.Scale, startPos.Y.Offset + (d.Y / sc))
    end
end)
