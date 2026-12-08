local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")

local lp = Players.LocalPlayer or Players.PlayerAdded:Wait()

local parentGui = nil
if type(gethui) == "function" then
    pcall(function() parentGui = gethui() end)
end
if not parentGui then
    parentGui = lp:WaitForChild("PlayerGui")
end

local CurrentLang = "TH"
local LangData = {
    TH = {
        Title = "❄ SNOW HUB • มือถือ",
        TabGeneral = "ทั่วไป",
        TabESP = "ESP",
        TabPlayer = "ผู้เล่น",
        TabSettings = "ตั้งค่า",
        ChopTitle = "ตัดไม้ออโต้ (Auto Chop Tree)",
        ChopDesc = "ถือมีดพร้าแล้วอยู่ใกล้ต้นไม้ ระบบจะตัดให้ออโต้",
        MineTitle = "ขุดหินออโต้ (Auto Mine Rock)",
        MineDesc = "ถือที่ขุดแล้วอยู่ใกล้หิน ระบบจะขุดให้ออโต้",
        ShootTitle = "ยิงออโต้ (Auto Shoot)",
        ShootDesc = "ล็อกและยิงเมื่อไม่มีสิ่งกีดขวางบัง",
        RangeTitle = "ระยะยิง (Shoot Range)",
        ShowFOVTitle = "แสดงวง FOV (Show FOV)",
        FOVTitle = "ความกว้างวง FOV (FOV Radius)",
        TreasureTitle = "ESP สมบัติ (Treasure)",
        GhostTitle = "ESP วิญญาณ / ซอมบี้",
        SpawnTitle = "ESP บ้านจุดเกิด (Spawn House)",
        DistTitle = "แสดงระยะทาง (Show Distance)",
        SanityTitle = "สติไม่ลด (No Sanity Drain)",
        StaminaTitle = "สเตมิน่าไม่ลด (No Stamina Drain)",
        NoFogTitle = "ตัดหมอก (No Fog)",
        FullbrightTitle = "สว่างกลางคืน (Fullbright)",
        LangTitle = "ภาษาไทย (TH)",
        LangDesc = "กดเพื่อสลับระหว่าง ภาษาไทย (TH) และ English (EN)"
    },
    EN = {
        Title = "❄ SNOW HUB • MOBILE",
        TabGeneral = "General",
        TabESP = "ESP",
        TabPlayer = "Player",
        TabSettings = "Settings",
        ChopTitle = "Auto Chop Tree",
        ChopDesc = "Hold a machete near trees to chop automatically",
        MineTitle = "Auto Mine Rock",
        MineDesc = "Hold a pickaxe near rocks to mine automatically",
        ShootTitle = "Auto Shoot",
        ShootDesc = "Locks and shoots when line of sight is clear",
        RangeTitle = "Shoot Range",
        ShowFOVTitle = "Show FOV",
        FOVTitle = "FOV Radius",
        TreasureTitle = "Treasure ESP",
        GhostTitle = "Ghost / Zombie ESP",
        SpawnTitle = "Spawn House ESP",
        DistTitle = "Show Distance",
        SanityTitle = "No Sanity Drain",
        StaminaTitle = "No Stamina Drain",
        NoFogTitle = "No Fog",
        FullbrightTitle = "Fullbright",
        LangTitle = "English (EN)",
        LangDesc = "Tap to switch between Thai (TH) and English (EN)"
    }
}

local function L(key)
    local t = LangData[CurrentLang] or LangData.TH
    return t[key] or LangData.TH[key] or key
end

local Settings = {
    AutoChopTree = false,
    AutoMineRock = false,
    AutoShoot = false,
    ShootRange = 65,
    ShowFOV = false,
    FOVRadius = 40,
    ESP_Treasure = false,
    ESP_Ghost = false,
    ESP_SpawnHouse = false,
    ShowDistance = true,
    NoSanityDrain = false,
    NoStaminaDrain = false,
    NoFog = false,
    Fullbright = false
}

local ESPList = {
    Treasure = {},
    Ghost = {},
    SpawnHouse = {}
}

local sg = Instance.new("ScreenGui")
sg.Name = "SnowHubFull"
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
    s.Color = Color3.fromRGB(245, 245, 245)
    s.Thickness = t or 1.3
    s.Transparency = tr or 0.15
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
end

local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.fromScale(0.5, 0.5)
fovCircle.Size = UDim2.fromOffset(Settings.FOVRadius * 2, Settings.FOVRadius * 2)
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = false
fovCircle.ZIndex = 1
fovCircle.Parent = sg
corner(fovCircle, 999)
stroke(fovCircle, 1.5, 0.2)

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(560, 360)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(13, 13, 16)
main.ClipsDescendants = true
main.Active = true
main.ZIndex = 3
main.Parent = sg
corner(main, 12)
stroke(main, 1.6, 0.1)

local scale = Instance.new("UIScale")
scale.Parent = main

local function fitScreen()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(800, 450)
    scale.Scale = math.clamp(math.min((vp.X - 16) / 560, (vp.Y - 16) / 360, 1), 0.5, 1)
end
fitScreen()
if Workspace.CurrentCamera then
    Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScreen)
end

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 42)
top.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
top.Active = true
top.ZIndex = 4
top.Parent = main
corner(top, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -90, 1, 0)
title.Position = UDim2.new(0, 14, 0, 0)
title.BackgroundTransparency = 1
title.Text = L("Title")
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.ZIndex = 5
title.Parent = top

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(28, 28)
minBtn.Position = UDim2.new(1, -68, 0.5, -14)
minBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
minBtn.Text = "—"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.ZIndex = 5
minBtn.Parent = top
corner(minBtn, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(28, 28)
closeBtn.Position = UDim2.new(1, -34, 0.5, -14)
closeBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.ZIndex = 5
closeBtn.Parent = top
corner(closeBtn, 6)

local reopen = Instance.new("TextButton")
reopen.Size = UDim2.fromOffset(52, 52)
reopen.Position = UDim2.new(0, 16, 0.5, -26)
reopen.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
reopen.Text = "❄"
reopen.TextColor3 = Color3.fromRGB(255, 255, 255)
reopen.Font = Enum.Font.GothamBold
reopen.TextSize = 20
reopen.Visible = false
reopen.ZIndex = 999
reopen.Parent = sg
corner(reopen, 999)
stroke(reopen, 1.6, 0.1)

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
side.Size = UDim2.new(0, 140, 1, -42)
side.Position = UDim2.new(0, 0, 0, 42)
side.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
side.ZIndex = 4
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

local Pages = {}
local Tabs = {}
local tabMeta = {}

local function makePage(name)
    local sf = Instance.new("ScrollingFrame")
    sf.Name = name
    sf.Size = UDim2.new(1, -156, 1, -54)
    sf.Position = UDim2.new(0, 148, 0, 48)
    sf.BackgroundTransparency = 1
    sf.ScrollBarThickness = 3
    sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sf.CanvasSize = UDim2.new(0, 0, 0, 0)
    sf.Visible = false
    sf.ZIndex = 4
    sf.Parent = main

    local ll = Instance.new("UIListLayout")
    ll.Padding = UDim.new(0, 8)
    ll.SortOrder = Enum.SortOrder.LayoutOrder
    ll.Parent = sf

    Pages[name] = sf
    return sf
end

local function selectTab(name)
    for k, p in pairs(Pages) do
        p.Visible = (k == name)
    end
    for k, b in pairs(Tabs) do
        b.BackgroundColor3 = (k == name) and Color3.fromRGB(36, 36, 44) or Color3.fromRGB(22, 22, 26)
    end
end

local function addTab(name, langKey, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 34)
    btn.LayoutOrder = order
    btn.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
    btn.Text = L(langKey)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.ZIndex = 5
    btn.Parent = side
    corner(btn, 7)
    Tabs[name] = btn
    table.insert(tabMeta, {Btn = btn, Key = langKey})
    btn.MouseButton1Click:Connect(function()
        selectTab(name)
    end)
    return makePage(name)
end

local pGeneral = addTab("General", "TabGeneral", 1)
local pESP = addTab("ESP", "TabESP", 2)
local pPlayer = addTab("Player", "TabPlayer", 3)
local pSettings = addTab("Settings", "TabSettings", 4)

local updaters = {}
local function addToggle(parent, titleKey, descKey, defaultVal, order, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 44)
    row.LayoutOrder = order
    row.BackgroundColor3 = Color3.fromRGB(23, 23, 28)
    row.ZIndex = 5
    row.Parent = parent
    corner(row, 8)
    stroke(row, 1, 0.45)

    local tLbl = Instance.new("TextLabel")
    tLbl.Size = UDim2.new(1, -76, 0, 18)
    tLbl.Position = UDim2.new(0, 10, 0, 4)
    tLbl.BackgroundTransparency = 1
    tLbl.Text = L(titleKey)
    tLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    tLbl.TextXAlignment = Enum.TextXAlignment.Left
    tLbl.Font = Enum.Font.GothamSemibold
    tLbl.TextSize = 12
    tLbl.ZIndex = 6
    tLbl.Parent = row

    local dLbl = Instance.new("TextLabel")
    dLbl.Size = UDim2.new(1, -76, 0, 16)
    dLbl.Position = UDim2.new(0, 10, 0, 23)
    dLbl.BackgroundTransparency = 1
    dLbl.Text = L(descKey)
    dLbl.TextColor3 = Color3.fromRGB(175, 175, 182)
    dLbl.TextXAlignment = Enum.TextXAlignment.Left
    dLbl.Font = Enum.Font.Gotham
    dLbl.TextSize = 10
    dLbl.ZIndex = 6
    dLbl.Parent = row

    local active = defaultVal or false
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(50, 24)
    btn.Position = UDim2.new(1, -60, 0.5, -12)
    btn.BackgroundColor3 = active and Color3.fromRGB(240, 240, 245) or Color3.fromRGB(48, 48, 56)
    btn.Text = active and "ON" or "OFF"
    btn.TextColor3 = active and Color3.fromRGB(15, 15, 18) or Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.ZIndex = 6
    btn.Parent = row
    corner(btn, 6)

    table.insert(updaters, function()
        tLbl.Text = L(titleKey)
        dLbl.Text = L(descKey)
    end)

    btn.MouseButton1Click:Connect(function()
        active = not active
        btn.Text = active and "ON" or "OFF"
        btn.BackgroundColor3 = active and Color3.fromRGB(240, 240, 245) or Color3.fromRGB(48, 48, 56)
        btn.TextColor3 = active and Color3.fromRGB(15, 15, 18) or Color3.fromRGB(255, 255, 255)
        if cb then cb(active) end
    end)
end

local function addSlider(parent, titleKey, minV, maxV, defV, suffix, order, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 50)
    row.LayoutOrder = order
    row.BackgroundColor3 = Color3.fromRGB(23, 23, 28)
    row.ZIndex = 5
    row.Parent = parent
    corner(row, 8)
    stroke(row, 1, 0.45)

    local tLbl = Instance.new("TextLabel")
    tLbl.Size = UDim2.new(1, -80, 0, 18)
    tLbl.Position = UDim2.new(0, 10, 0, 4)
    tLbl.BackgroundTransparency = 1
    tLbl.Text = L(titleKey)
    tLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    tLbl.TextXAlignment = Enum.TextXAlignment.Left
    tLbl.Font = Enum.Font.GothamSemibold
    tLbl.TextSize = 12
    tLbl.ZIndex = 6
    tLbl.Parent = row

    local vLbl = Instance.new("TextLabel")
    vLbl.Size = UDim2.new(0, 70, 0, 18)
    vLbl.Position = UDim2.new(1, -80, 0, 4)
    vLbl.BackgroundTransparency = 1
    vLbl.Text = tostring(defV) .. (suffix or "")
    vLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    vLbl.TextXAlignment = Enum.TextXAlignment.Right
    vLbl.Font = Enum.Font.GothamBold
    vLbl.TextSize = 12
    vLbl.ZIndex = 6
    vLbl.Parent = row

    local track = Instance.new("TextButton")
    track.Size = UDim2.new(1, -20, 0, 10)
    track.Position = UDim2.new(0, 10, 0, 30)
    track.BackgroundColor3 = Color3.fromRGB(48, 48, 56)
    track.Text = ""
    track.AutoButtonColor = false
    track.ZIndex = 6
    track.Parent = row
    corner(track, 5)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((defV - minV) / (maxV - minV), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    fill.BorderSizePixel = 0
    fill.ZIndex = 7
    fill.Parent = track
    corner(fill, 5)

    local sliding = false
    local function setFromX(x)
        local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        local val = math.floor(minV + a * (maxV - minV) + 0.5)
        fill.Size = UDim2.new(a, 0, 1, 0)
        vLbl.Text = tostring(val) .. (suffix or "")
        if cb then cb(val) end
    end

    track.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            setFromX(inp.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if sliding and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            setFromX(inp.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            sliding = false
        end
    end)

    table.insert(updaters, function()
        tLbl.Text = L(titleKey)
    end)
end

local function clearESP(bucket)
    for m, item in pairs(ESPList[bucket]) do
        pcall(function()
            if item.HL then item.HL:Destroy() end
            if item.BB then item.BB:Destroy() end
        end)
        ESPList[bucket][m] = nil
    end
end

local function addESP(obj, bucket, labelText, color)
    if not obj or not obj.Parent or ESPList[bucket][obj] then return end
    local part = obj:IsA("BasePart") and obj or (obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)))
    if not part then return end

    pcall(function()
        local hl = Instance.new("Highlight")
        hl.FillColor = color
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.FillTransparency = 0.45
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Adornee = obj
        hl.Parent = parentGui

        local bb = Instance.new("BillboardGui")
        bb.Adornee = part
        bb.Size = UDim2.fromOffset(130, 36)
        bb.StudsOffset = Vector3.new(0, 2.5, 0)
        bb.AlwaysOnTop = true
        bb.Parent = parentGui

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.fromScale(1, 1)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = color
        lbl.TextStrokeTransparency = 0.2
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 12
        lbl.Parent = bb

        ESPList[bucket][obj] = {HL = hl, BB = bb, Label = lbl, Part = part, Base = labelText}
    end)
end

local function scanESP()
    if not (Settings.ESP_Treasure or Settings.ESP_Ghost or Settings.ESP_SpawnHouse) then return end
    pcall(function()
        for _, d in ipairs(Workspace:GetDescendants()) do
            local n = d.Name:lower()
            if Settings.ESP_Treasure and (d:IsA("Model") or d:IsA("BasePart")) and not d:FindFirstChildOfClass("Humanoid") then
                if n:find("chest") or n:find("treasure") or n:find("loot") or n:find("สมบัติ") or n:find("หีบ") then
                    addESP(d, "Treasure", "💎 Treasure", Color3.fromRGB(255, 210, 65))
                end
            end
            if Settings.ESP_Ghost and d:IsA("Model") and d:FindFirstChildOfClass("Humanoid") then
                if n:find("ghost") or n:find("zombie") or n:find("spirit") or n:find("วิญญาณ") or n:find("ซอมบี้") then
                    addESP(d, "Ghost", "👻 Ghost/Zombie", Color3.fromRGB(255, 70, 70))
                end
            end
            if Settings.ESP_SpawnHouse and (d:IsA("Model") or d:IsA("SpawnLocation")) then
                if d:IsA("SpawnLocation") or n:find("spawn") or n:find("safe") or n:find("จุดเกิด") then
                    addESP(d, "SpawnHouse", "🏠 Spawn", Color3.fromRGB(110, 200, 255))
                end
            end
        end
    end)
end

addToggle(pGeneral, "ChopTitle", "ChopDesc", false, 1, function(v) Settings.AutoChopTree = v end)
addToggle(pGeneral, "MineTitle", "MineDesc", false, 2, function(v) Settings.AutoMineRock = v end)
addToggle(pGeneral, "ShootTitle", "ShootDesc", false, 3, function(v) Settings.AutoShoot = v end)
addSlider(pGeneral, "RangeTitle", 15, 250, Settings.ShootRange, " m", 4, function(v) Settings.ShootRange = v end)
addToggle(pGeneral, "ShowFOVTitle", "ChopDesc", false, 5, function(v)
    Settings.ShowFOV = v
    fovCircle.Visible = v
end)
addSlider(pGeneral, "FOVTitle", 20, 350, Settings.FOVRadius, " px", 6, function(v)
    Settings.FOVRadius = v
    fovCircle.Size = UDim2.fromOffset(v * 2, v * 2)
end)

addToggle(pESP, "TreasureTitle", "ChopDesc", false, 1, function(v)
    Settings.ESP_Treasure = v
    if v then scanESP() else clearESP("Treasure") end
end)
addToggle(pESP, "GhostTitle", "ChopDesc", false, 2, function(v)
    Settings.ESP_Ghost = v
    if v then scanESP() else clearESP("Ghost") end
end)
addToggle(pESP, "SpawnTitle", "ChopDesc", false, 3, function(v)
    Settings.ESP_SpawnHouse = v
    if v then scanESP() else clearESP("SpawnHouse") end
end)
addToggle(pESP, "DistTitle", "ChopDesc", true, 4, function(v)
    Settings.ShowDistance = v
end)

local origFogS, origFogE, origAmb, origOut, origShad =
    Lighting.FogStart, Lighting.FogEnd, Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.GlobalShadows

local function lockStats()
    pcall(function()
        for _, root in ipairs({lp, lp.Character}) do
            if root then
                for _, v in ipairs(root:GetDescendants()) do
                    if v:IsA("NumberValue") or v:IsA("IntValue") then
                        local n = v.Name:lower()
                        if Settings.NoSanityDrain and (n:find("sanity") or n:find("sane") or n:find("สติ")) and not n:find("max") then
                            v.Value = math.max(v.Value, 100)
                        end
                        if Settings.NoStaminaDrain and (n:find("stamina") or n:find("sprint") or n:find("energy") or n:find("สเตมิน่า")) and not n:find("max") then
                            v.Value = math.max(v.Value, 100)
                        end
                    end
                end
            end
        end
    end)
end

addToggle(pPlayer, "SanityTitle", "ChopDesc", false, 1, function(v)
    Settings.NoSanityDrain = v
    if v then lockStats() end
end)
addToggle(pPlayer, "StaminaTitle", "ChopDesc", false, 2, function(v)
    Settings.NoStaminaDrain = v
    if v then lockStats() end
end)
addToggle(pPlayer, "NoFogTitle", "ChopDesc", false, 3, function(v)
    Settings.NoFog = v
    Lighting.FogStart = v and 100000 or origFogS
    Lighting.FogEnd = v and 100000 or origFogE
end)
addToggle(pPlayer, "FullbrightTitle", "ChopDesc", false, 4, function(v)
    Settings.Fullbright = v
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

addToggle(pSettings, "LangTitle", "LangDesc", false, 1, function(isEN)
    CurrentLang = isEN and "EN" or "TH"
    title.Text = L("Title")
    for _, m in ipairs(tabMeta) do
        m.Btn.Text = L(m.Key)
    end
    for _, fn in ipairs(updaters) do
        pcall(fn)
    end
end)

local lastGather = 0
local lastShoot = 0
local lastScan = 0

RunService.RenderStepped:Connect(function()
    local now = os.clock()
    local char = lp.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")

    for _, items in pairs(ESPList) do
        for m, item in pairs(items) do
            if not m or not m.Parent or not item.Part or not item.Part.Parent then
                pcall(function()
                    if item.HL then item.HL:Destroy() end
                    if item.BB then item.BB:Destroy() end
                end)
                items[m] = nil
            elseif root and Settings.ShowDistance then
                local dist = math.floor((root.Position - item.Part.Position).Magnitude)
                item.Label.Text = item.Base .. "\n[" .. dist .. " m]"
            else
                item.Label.Text = item.Base
            end
        end
    end

    if (Settings.NoSanityDrain or Settings.NoStaminaDrain) and (now - lastScan >= 0.4) then
        lockStats()
    end

    if (Settings.ESP_Treasure or Settings.ESP_Ghost or Settings.ESP_SpawnHouse) and (now - lastScan >= 1.5) then
        lastScan = now
        scanESP()
    end

    if root and (Settings.AutoChopTree or Settings.AutoMineRock) and (now - lastGather >= 0.35) then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then
            local tn = tool.Name:lower()
            if (Settings.AutoChopTree and (tn:find("machete") or tn:find("มีดพร้า")))
                or (Settings.AutoMineRock and (tn:find("pick") or tn:find("ที่ขุด"))) then
                lastGather = now
                pcall(function() tool:Activate() end)
            end
        end
    end

    if Settings.AutoShoot and char and (now - lastShoot >= 0.2) then
        local tool = char:FindFirstChildOfClass("Tool")
        local cam = Workspace.CurrentCamera
        if tool and cam then
            local tn = tool.Name:lower()
            local isGun = tn:find("gun") or tn:find("rifle") or tn:find("pistol") or tn:find("shotgun") or tn:find("ปืน")
            if isGun then
                local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
                local inset = Vector2.zero
                pcall(function() inset = GuiService:GetGuiInset() end)
                local bestPart, bestScore = nil, math.huge

                for _, m in ipairs(Workspace:GetDescendants()) do
                    if m:IsA("Model") and m ~= char then
                        local hum = m:FindFirstChildOfClass("Humanoid")
                        local part = m:FindFirstChild("Head") or m:FindFirstChild("HumanoidRootPart")
                        if hum and hum.Health > 0 and part then
                            local dWorld = root and (root.Position - part.Position).Magnitude or (cam.CFrame.Position - part.Position).Magnitude
                            if dWorld <= Settings.ShootRange then
                                local sp, onScr = cam:WorldToViewportPoint(part.Position)
                                if onScr and sp.Z > 0 then
                                    local p1 = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                                    local p2 = (Vector2.new(sp.X, sp.Y - inset.Y) - Vector2.new(center.X, center.Y - inset.Y)).Magnitude
                                    local dPx = math.min(p1, p2)
                                    if (not Settings.ShowFOV) or (dPx <= Settings.FOVRadius) then
                                        local ray = Workspace:Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position)
                                        if not ray or ray.Instance:IsDescendantOf(m) then
                                            if dPx < bestScore then
                                                bestScore = dPx
                                                bestPart = part
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end

                if bestPart then
                    lastShoot = now
                    pcall(function()
                        cam.CFrame = CFrame.lookAt(cam.CFrame.Position, bestPart.Position)
                        tool:Activate()
                    end)
                end
            end
        end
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

selectTab("General")
