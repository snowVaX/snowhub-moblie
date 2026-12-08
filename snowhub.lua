local okMain, errMain = pcall(function()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local Lighting = game:GetService("Lighting")
    local Workspace = game:GetService("Workspace")
    local GuiService = game:GetService("GuiService")

    local LocalPlayer = Players.LocalPlayer
    if not LocalPlayer then
        Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
        LocalPlayer = Players.LocalPlayer
    end

    local function getGuiParent()
        local okHui, hui = pcall(function()
            return type(gethui) == "function" and gethui() or nil
        end)
        if okHui and hui then return hui end

        local okCore, core = pcall(function()
            return game:GetService("CoreGui")
        end)
        if okCore and core then
            local okTest = pcall(function()
                local f = Instance.new("Folder")
                f.Name = "SnowTest"
                f.Parent = core
                f:Destroy()
            end)
            if okTest then return core end
        end

        return LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
    end

    local GuiParent = getGuiParent()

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

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "SnowHubWhiteBorderGui"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.DisplayOrder = 999
    ScreenGui.Parent = GuiParent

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

    local FOVCircle = Instance.new("Frame")
    FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
    FOVCircle.Position = UDim2.fromScale(0.5, 0.5)
    FOVCircle.Size = UDim2.fromOffset(Settings.FOVRadius * 2, Settings.FOVRadius * 2)
    FOVCircle.BackgroundTransparency = 1
    FOVCircle.Visible = false
    FOVCircle.ZIndex = 1
    FOVCircle.Parent = ScreenGui
    corner(FOVCircle, 999)
    stroke(FOVCircle, 1.5, 0.2)

    local BaseWidth, BaseHeight = 560, 360
    local Main = Instance.new("Frame")
    Main.Size = UDim2.fromOffset(BaseWidth, BaseHeight)
    Main.AnchorPoint = Vector2.new(0.5, 0.5)
    Main.Position = UDim2.fromScale(0.5, 0.5)
    Main.BackgroundColor3 = Color3.fromRGB(13, 13, 16)
    Main.ClipsDescendants = true
    Main.Active = true
    Main.ZIndex = 3
    Main.Parent = ScreenGui
    corner(Main, 12)
    stroke(Main, 1.6, 0.1)

    local UiScale = Instance.new("UIScale")
    UiScale.Parent = Main

    local function refreshMobileScale()
        local cam = Workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(800, 450)
        local sx = (vp.X - 16) / BaseWidth
        local sy = (vp.Y - 16) / BaseHeight
        UiScale.Scale = math.clamp(math.min(sx, sy, 1), 0.5, 1)
    end

    refreshMobileScale()
    do
        local cam = Workspace.CurrentCamera
        if cam then
            cam:GetPropertyChangedSignal("ViewportSize"):Connect(refreshMobileScale)
        end
    end

    local Top = Instance.new("Frame")
    Top.Size = UDim2.new(1, 0, 0, 42)
    Top.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
    Top.Active = true
    Top.ZIndex = 4
    Top.Parent = Main
    corner(Top, 12)

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -90, 1, 0)
    Title.Position = UDim2.new(0, 14, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = L("Title")
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 14
    Title.ZIndex = 5
    Title.Parent = Top

    local MinBtn = Instance.new("TextButton")
    MinBtn.Size = UDim2.fromOffset(28, 28)
    MinBtn.Position = UDim2.new(1, -68, 0.5, -14)
    MinBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
    MinBtn.Text = "—"
    MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    MinBtn.Font = Enum.Font.GothamBold
    MinBtn.TextSize = 14
    MinBtn.ZIndex = 5
    MinBtn.Parent = Top
    corner(MinBtn, 6)

    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.fromOffset(28, 28)
    CloseBtn.Position = UDim2.new(1, -34, 0.5, -14)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
    CloseBtn.Text = "✕"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.TextSize = 14
    CloseBtn.ZIndex = 5
    CloseBtn.Parent = Top
    corner(CloseBtn, 6)

    local Reopen = Instance.new("TextButton")
    Reopen.Size = UDim2.fromOffset(52, 52)
    Reopen.Position = UDim2.new(0, 16, 0.5, -26)
    Reopen.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
    Reopen.Text = "❄"
    Reopen.TextColor3 = Color3.fromRGB(255, 255, 255)
    Reopen.Font = Enum.Font.GothamBold
    Reopen.TextSize = 20
    Reopen.Visible = false
    Reopen.ZIndex = 999
    Reopen.Parent = ScreenGui
    corner(Reopen, 999)
    stroke(Reopen, 1.6, 0.1)

    MinBtn.MouseButton1Click:Connect(function()
        Main.Visible = false
        Reopen.Visible = true
    end)
    CloseBtn.MouseButton1Click:Connect(function()
        ScreenGui:Destroy()
    end)

    do
        local btnDragging = false
        local moved = false
        local dragInput, dragStart, startPos

        Reopen.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                btnDragging = true
                moved = false
                dragStart = inp.Position
                startPos = Reopen.Position
                inp.Changed:Connect(function()
                    if inp.UserInputState == Enum.UserInputState.End then
                        btnDragging = false
                    end
                end)
            end
        end)

        Reopen.InputChanged:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
                dragInput = inp
            end
        end)

        UserInputService.InputChanged:Connect(function(inp)
            if btnDragging and inp == dragInput then
                local d = inp.Position - dragStart
                if d.Magnitude > 8 then moved = true end
                local cam = Workspace.CurrentCamera
                local vp = cam and cam.ViewportSize or Vector2.new(800, 450)
                local maxX = math.max(0, vp.X - Reopen.AbsoluteSize.X)
                local maxY = math.max(0, vp.Y - Reopen.AbsoluteSize.Y)
                Reopen.Position = UDim2.fromOffset(
                    math.clamp(startPos.X.Offset + d.X, 0, maxX),
                    math.clamp(startPos.Y.Offset + d.Y, 0, maxY)
                )
            end
        end)

        Reopen.MouseButton1Click:Connect(function()
            if not moved then
                Main.Visible = true
                Reopen.Visible = false
            end
        end)
    end

    local Side = Instance.new("Frame")
    Side.Size = UDim2.new(0, 140, 1, -42)
    Side.Position = UDim2.new(0, 0, 0, 42)
    Side.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
    Side.ZIndex = 4
    Side.Parent = Main

    local SideList = Instance.new("UIListLayout")
    SideList.Padding = UDim.new(0, 6)
    SideList.SortOrder = Enum.SortOrder.LayoutOrder
    SideList.Parent = Side

    local SidePad = Instance.new("UIPadding")
    SidePad.PaddingTop = UDim.new(0, 10)
    SidePad.PaddingLeft = UDim.new(0, 8)
    SidePad.PaddingRight = UDim.new(0, 8)
    SidePad.Parent = Side

    local Pages = {}
    local Tabs = {}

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
        sf.Parent = Main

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

    local function makeTab(name, langKey, order)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 34)
        btn.LayoutOrder = order
        btn.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
        btn.Text = L(langKey)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamSemibold
        btn.TextSize = 12
        btn.ZIndex = 5
        btn.Parent = Side
        corner(btn, 7)
        Tabs[name] = btn
        btn.MouseButton1Click:Connect(function()
            selectTab(name)
        end)
        return btn, langKey
    end

    local tabMeta = {}
    local function addTabWithMeta(name, langKey, order)
        local b, lk = makeTab(name, langKey, order)
        table.insert(tabMeta, {Btn = b, Key = lk})
        return makePage(name)
    end

    local pGeneral = addTabWithMeta("General", "TabGeneral", 1)
    local pESP = addTabWithMeta("ESP", "TabESP", 2)
    local pPlayer = addTabWithMeta("Player", "TabPlayer", 3)
    local pSettings = addTabWithMeta("Settings", "TabSettings", 4)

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
            hl.Parent = GuiParent

            local bb = Instance.new("BillboardGui")
            bb.Adornee = part
            bb.Size = UDim2.fromOffset(130, 36)
            bb.StudsOffset = Vector3.new(0, 2.5, 0)
            bb.AlwaysOnTop = true
            bb.Parent = GuiParent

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
        FOVCircle.Visible = v
    end)
    addSlider(pGeneral, "FOVTitle", 20, 350, Settings.FOVRadius, " px", 6, function(v)
        Settings.FOVRadius = v
        FOVCircle.Size = UDim2.fromOffset(v * 2, v * 2)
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

    local origFogS, origFogE, origAmb, origOut, origShad, origExp =
        Lighting.FogStart, Lighting.FogEnd, Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.GlobalShadows, Lighting.ExposureCompensation

    local function lockStats()
        pcall(function()
            for _, root in ipairs({LocalPlayer, LocalPlayer.Character}) do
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
        pcall(function()
            if v then
                Lighting.FogStart = 100000
                Lighting.FogEnd = 100000
            else
                Lighting.FogStart = origFogS
                Lighting.FogEnd = origFogE
            end
        end)
    end)
    addToggle(pPlayer, "FullbrightTitle", "ChopDesc", false, 4, function(v)
        Settings.Fullbright = v
        pcall(function()
            if v then
                Lighting.GlobalShadows = false
                Lighting.Ambient = Color3.fromRGB(215, 215, 220)
                Lighting.OutdoorAmbient = Color3.fromRGB(225, 225, 230)
                Lighting.ExposureCompensation = math.max(origExp, 0.35)
            else
                Lighting.GlobalShadows = origShad
                Lighting.Ambient = origAmb
                Lighting.OutdoorAmbient = origOut
                Lighting.ExposureCompensation = origExp
            end
        end)
    end)

    addToggle(pSettings, "LangTitle", "LangDesc", false, 1, function(isEN)
        CurrentLang = isEN and "EN" or "TH"
        Title.Text = L("Title")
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
        local char = LocalPlayer.Character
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

    do
        local dragging = false
        local dragStart, startPos
        Top.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = inp.Position
                startPos = Main.Position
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
                local sc = math.max(UiScale.Scale, 0.1)
                Main.Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + (d.X / sc),
                    startPos.Y.Scale,
                    startPos.Y.Offset + (d.Y / sc)
                )
            end
        end)
    end

    selectTab("General")
end)

if not okMain then
    warn("[SNOW HUB ERROR]:", tostring(errMain))
end
