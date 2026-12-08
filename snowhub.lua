local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local lp = Players.LocalPlayer or Players.PlayerAdded:Wait()
local parentGui = nil
if type(gethui) == "function" then
    pcall(function() parentGui = gethui() end)
end
if not parentGui then
    parentGui = lp:WaitForChild("PlayerGui")
end

local sg = Instance.new("ScreenGui")
sg.Name = "SnowHubFixedMenu"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 999
sg.Parent = parentGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(520, 320)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
main.Active = true
main.Parent = sg

local mc = Instance.new("UICorner")
mc.CornerRadius = UDim.new(0, 12)
mc.Parent = main

local ms = Instance.new("UIStroke")
ms.Color = Color3.fromRGB(240, 240, 245)
ms.Thickness = 1.5
ms.Parent = main

local scale = Instance.new("UIScale")
scale.Parent = main

local function fitScreen()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(800, 450)
    scale.Scale = math.clamp(math.min((vp.X - 16) / 520, (vp.Y - 16) / 320, 1), 0.5, 1)
end
fitScreen()
if Workspace.CurrentCamera then
    Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScreen)
end

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 38)
top.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
top.Active = true
top.Parent = main

local tc = Instance.new("UICorner")
tc.CornerRadius = UDim.new(0, 12)
tc.Parent = top

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -80, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "❄ SNOW HUB"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = top

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(26, 26)
minBtn.Position = UDim2.new(1, -62, 0.5, -13)
minBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.Parent = top

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(26, 26)
closeBtn.Position = UDim2.new(1, -32, 0.5, -13)
closeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.Parent = top

local reopen = Instance.new("TextButton")
reopen.Size = UDim2.fromOffset(48, 48)
reopen.Position = UDim2.new(0, 16, 0.5, -24)
reopen.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
reopen.Text = "❄"
reopen.TextColor3 = Color3.fromRGB(255, 255, 255)
reopen.Font = Enum.Font.GothamBold
reopen.TextSize = 20
reopen.Visible = false
reopen.ZIndex = 999
reopen.Parent = sg

local rc = Instance.new("UICorner")
rc.CornerRadius = UDim.new(1, 0)
rc.Parent = reopen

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

-- แถบเมนูด้านซ้าย
local side = Instance.new("Frame")
side.Size = UDim2.fromOffset(125, 272)
side.Position = UDim2.fromOffset(8, 42)
side.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
side.Parent = main

local sc = Instance.new("UICorner")
sc.CornerRadius = UDim.new(0, 8)
sc.Parent = side

-- พื้นที่แสดงรายการเมนูด้านขวา
local content = Instance.new("Frame")
content.Size = UDim2.fromOffset(374, 272)
content.Position = UDim2.fromOffset(139, 42)
content.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
content.Parent = main

local cc = Instance.new("UICorner")
cc.CornerRadius = UDim.new(0, 8)
cc.Parent = content

local pages = {}
local tabButtons = {}

local function openTab(name)
    for k, p in pairs(pages) do
        p.Visible = (k == name)
    end
    for k, b in pairs(tabButtons) do
        b.BackgroundColor3 = (k == name) and Color3.fromRGB(65, 115, 185) or Color3.fromRGB(32, 32, 40)
    end
end

local function createTab(name, label, index)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -12, 0, 34)
    btn.Position = UDim2.fromOffset(6, 8 + (index - 1) * 40)
    btn.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
    btn.Text = label
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = side

    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 6)
    bc.Parent = btn

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -12, 1, -12)
    page.Position = UDim2.fromOffset(6, 6)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 3
    page.CanvasSize = UDim2.fromOffset(0, 300)
    page.Visible = false
    page.Parent = content

    pages[name] = page
    tabButtons[name] = btn

    btn.MouseButton1Click:Connect(function()
        openTab(name)
    end)

    return page
end

local pageMain = createTab("Main", "ฟีเจอร์หลัก", 1)
local pageEsp = createTab("ESP", "ESP", 2)
local pageVis = createTab("Visual", "ภาพ/ผู้เล่น", 3)

local function addToggle(page, text, index, onChanged)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 38)
    row.Position = UDim2.fromOffset(2, 4 + (index - 1) * 44)
    row.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    row.Parent = page

    local rc2 = Instance.new("UICorner")
    rc2.CornerRadius = UDim.new(0, 6)
    rc2.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -74, 1, 0)
    lbl.Position = UDim2.fromOffset(10, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 12
    lbl.Parent = row

    local state = false
    local tBtn = Instance.new("TextButton")
    tBtn.Size = UDim2.fromOffset(52, 24)
    tBtn.Position = UDim2.new(1, -60, 0.5, -12)
    tBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
    tBtn.Text = "OFF"
    tBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    tBtn.Font = Enum.Font.GothamBold
    tBtn.TextSize = 11
    tBtn.Parent = row

    local tc2 = Instance.new("UICorner")
    tc2.CornerRadius = UDim.new(0, 5)
    tc2.Parent = tBtn

    tBtn.MouseButton1Click:Connect(function()
        state = not state
        tBtn.Text = state and "ON" or "OFF"
        tBtn.BackgroundColor3 = state and Color3.fromRGB(90, 175, 255) or Color3.fromRGB(55, 55, 65)
        tBtn.TextColor3 = state and Color3.fromRGB(15, 15, 20) or Color3.fromRGB(255, 255, 255)
        if onChanged then
            onChanged(state)
        end
    end)
end

local autoChop, autoMine, noFog, fullbright = false, false, false, false
local espList = {}
local origFogS, origFogE = Lighting.FogStart, Lighting.FogEnd
local origAmb, origOut, origShad = Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.GlobalShadows

addToggle(pageMain, "ตัดไม้ออโต้ (Auto Chop)", 1, function(v) autoChop = v end)
addToggle(pageMain, "ขุดหินออโต้ (Auto Mine)", 2, function(v) autoMine = v end)

addToggle(pageEsp, "ESP สมบัติ / วิญญาณ / จุดเกิด", 1, function(v)
    for _, h in ipairs(espList) do
        pcall(function() h:Destroy() end)
    end
    table.clear(espList)
    if v then
        for _, d in ipairs(Workspace:GetDescendants()) do
            local n = d.Name:lower()
            if (d:IsA("Model") or d:IsA("BasePart")) and (
                n:find("chest") or n:find("treasure") or n:find("ghost")
                or n:find("zombie") or n:find("spawn") or n:find("สมบัติ")
                or n:find("วิญญาณ") or n:find("จุดเกิด")
            ) then
                local hl = Instance.new("Highlight")
                hl.FillColor = Color3.fromRGB(110, 205, 255)
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.FillTransparency = 0.5
                hl.Adornee = d
                hl.Parent = parentGui
                table.insert(espList, hl)
            end
        end
    end
end)

addToggle(pageVis, "ตัดหมอก (No Fog)", 1, function(v)
    noFog = v
    Lighting.FogStart = v and 100000 or origFogS
    Lighting.FogEnd = v and 100000 or origFogE
end)

addToggle(pageVis, "สว่างกลางคืน (Fullbright)", 2, function(v)
    fullbright = v
    Lighting.GlobalShadows = not v
    Lighting.Ambient = v and Color3.fromRGB(215, 215, 220) or origAmb
    Lighting.OutdoorAmbient = v and Color3.fromRGB(225, 225, 230) or origOut
end)

local lastSwing = 0
RunService.RenderStepped:Connect(function()
    if noFog then
        Lighting.FogStart = 100000
        Lighting.FogEnd = 100000
    end
    if fullbright then
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(215, 215, 220)
        Lighting.OutdoorAmbient = Color3.fromRGB(225, 225, 230)
    end
    local now = os.clock()
    if (autoChop or autoMine) and now - lastSwing >= 0.35 then
        local char = lp.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if tool then
            local tn = tool.Name:lower()
            if (autoChop and (tn:find("machete") or tn:find("มีดพร้า")))
                or (autoMine and (tn:find("pick") or tn:find("ที่ขุด"))) then
                lastSwing = now
                pcall(function() tool:Activate() end)
            end
        end
    end
end)

local dragging, dragStart, startPos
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

openTab("Main")
