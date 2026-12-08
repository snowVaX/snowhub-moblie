local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local lp = Players.LocalPlayer or Players.PlayerAdded:Wait()
local parentGui = (type(gethui) == "function" and pcall(gethui) and gethui()) or lp:WaitForChild("PlayerGui")

local sg = Instance.new("ScreenGui")
sg.Name = "SnowHubMobileMenu"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 999
sg.Parent = parentGui

local function corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = obj
end

local function stroke(obj, t, tr)
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(240, 240, 245)
    s.Thickness = t or 1.3
    s.Transparency = tr or 0.15
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
end

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(540, 340)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
main.ClipsDescendants = true
main.Active = true
main.Parent = sg
corner(main, 12)
stroke(main, 1.5, 0.1)

local scale = Instance.new("UIScale")
scale.Parent = main

local function fitScreen()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(800, 450)
    scale.Scale = math.clamp(math.min((vp.X - 16) / 540, (vp.Y - 16) / 340, 1), 0.5, 1)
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
corner(top, 12)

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
corner(minBtn, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(28, 28)
closeBtn.Position = UDim2.new(1, -34, 0.5, -14)
closeBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 44)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.Parent = top
corner(closeBtn, 6)

local reopen = Instance.new("TextButton")
reopen.Size = UDim2.fromOffset(50, 50)
reopen.Position = UDim2.new(0, 16, 0.5, -25)
reopen.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
reopen.Text = "❄"
reopen.TextColor3 = Color3.fromRGB(255, 255, 255)
reopen.Font = Enum.Font.GothamBold
reopen.TextSize = 20
reopen.Visible = false
reopen.ZIndex = 999
reopen.Parent = sg
corner(reopen, 999)
stroke(reopen, 1.5, 0.1)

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

local side = Instance.new("Frame")
side.Size = UDim2.new(0, 136, 1, -40)
side.Position = UDim2.new(0, 0, 0, 40)
side.BackgroundColor3 = Color3.fromRGB(17, 17, 22)
side.Parent = main

local sideList = Instance.new("UIListLayout")
sideList.Padding = UDim.new(0, 6)
sideList.SortOrder = Enum.SortOrder.LayoutOrder
sideList.Parent = side

local sidePad = Instance.new("UIPadding")
sidePad.PaddingTop = UDim.new(0, 10)
sidePad.PaddingLeft = UDim.new(0, 8)
sidePad.PaddingRight = UDim.new(0, 8)
sidePad.Parent = side

local pages, tabBtns = {}, {}

local function makePage(name)
    local sf = Instance.new("ScrollingFrame")
    sf.Size = UDim2.new(1, -150, 1, -50)
    sf.Position = UDim2.new(0, 144, 0, 46)
    sf.BackgroundTransparency = 1
    sf.ScrollBarThickness = 3
    sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sf.CanvasSize = UDim2.new(0, 0, 0, 0)
    sf.Visible = false
    sf.Parent = main

    local ll = Instance.new("UIListLayout")
    ll.Padding = UDim.new(0, 8)
    ll.SortOrder = Enum.SortOrder.LayoutOrder
    ll.Parent = sf

    pages[name] = sf
    return sf
end

local function showTab(name)
    for k, p in pairs(pages) do p.Visible = (k == name) end
    for k, b in pairs(tabBtns) do
        b.BackgroundColor3 = (k == name) and Color3.fromRGB(40, 40, 50) or Color3.fromRGB(24, 24, 30)
    end
end

local function addTab(name, label, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 34)
    btn.LayoutOrder = order
    btn.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    btn.Text = label
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.Parent = side
    corner(btn, 7)
    tabBtns[name] = btn
    btn.MouseButton1Click:Connect(function() showTab(name) end)
    return makePage(name)
end

local pGen = addTab("Gen", "ทั่วไป", 1)
local pEsp = addTab("Esp", "ESP", 2)
local pPly = addTab("Ply", "ผู้เล่น", 3)

local function addToggle(parent, label, order, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 40)
    row.LayoutOrder = order
    row.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    row.Parent = parent
    corner(row, 8)
    stroke(row, 1, 0.45)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -76, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 12
    lbl.Parent = row

    local on = false
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(50, 24)
    btn.Position = UDim2.new(1, -60, 0.5, -12)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    btn.Text = "OFF"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Parent = row
    corner(btn, 6)

    btn.MouseButton1Click:Connect(function()
        on = not on
        btn.Text = on and "ON" or "OFF"
        btn.BackgroundColor3 = on and Color3.fromRGB(240, 240, 245) or Color3.fromRGB(50, 50, 58)
        btn.TextColor3 = on and Color3.fromRGB(15, 15, 18) or Color3.fromRGB(255, 255, 255)
        if cb then cb(on) end
    end)
end

local autoChop, autoMine, fogOn, brightOn = false, false, false, false
local espObjs = {}
local origFogS, origFogE = Lighting.FogStart, Lighting.FogEnd
local origAmb, origOut, origShad = Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.GlobalShadows

addToggle(pGen, "ตัดไม้ออโต้ (Auto Chop)", 1, function(v) autoChop = v end)
addToggle(pGen, "ขุดหินออโต้ (Auto Mine)", 2, function(v) autoMine = v end)

addToggle(pEsp, "ESP สมบัติ / วิญญาณ / จุดเกิด", 1, function(v)
    for _, inst in ipairs(espObjs) do pcall(function() inst:Destroy() end) end
    table.clear(espObjs)
    if v then
        for _, d in ipairs(Workspace:GetDescendants()) do
            local n = d.Name:lower()
            if (d:IsA("Model") or d:IsA("BasePart")) and (n:find("chest") or n:find("treasure") or n:find("ghost") or n:find("zombie") or n:find("spawn") or n:find("สมบัติ") or n:find("วิญญาณ") or n:find("จุดเกิด")) then
                local hl = Instance.new("Highlight")
                hl.FillColor = Color3.fromRGB(120, 210, 255)
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.FillTransparency = 0.5
                hl.Adornee = d
                hl.Parent = parentGui
                table.insert(espObjs, hl)
            end
        end
    end
end)

addToggle(pPly, "ตัดหมอก (No Fog)", 1, function(v)
    fogOn = v
    Lighting.FogStart = v and 100000 or origFogS
    Lighting.FogEnd = v and 100000 or origFogE
end)

addToggle(pPly, "สว่างกลางคืน (Fullbright)", 2, function(v)
    brightOn = v
    Lighting.GlobalShadows = not v
    Lighting.Ambient = v and Color3.fromRGB(215, 215, 220) or origAmb
    Lighting.OutdoorAmbient = v and Color3.fromRGB(225, 225, 230) or origOut
end)

local lastAct = 0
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
    local now = os.clock()
    if (autoChop or autoMine) and now - lastAct >= 0.35 then
        local char = lp.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if tool then
            local tn = tool.Name:lower()
            if (autoChop and (tn:find("machete") or tn:find("มีดพร้า"))) or (autoMine and (tn:find("pick") or tn:find("ที่ขุด"))) then
                lastAct = now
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
            if inp.UserInputState == Enum.UserInputState.End then dragging = false end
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

showTab("Gen")
