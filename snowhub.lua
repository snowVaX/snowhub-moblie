local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local lp = Players.LocalPlayer or Players.PlayerAdded:Wait()

local parentGui = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")

local old = parentGui:FindFirstChild("SnowHubDeltaFinal")
if old then old:Destroy() end

local sg = Instance.new("ScreenGui")
sg.Name = "SnowHubDeltaFinal"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 9999
sg.Parent = parentGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(460, 260)
main.Position = UDim2.fromOffset(100, 40)
main.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
main.BorderColor3 = Color3.fromRGB(255, 255, 255)
main.BorderSizePixel = 2
main.Active = true
main.Draggable = true
main.Parent = sg

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 34)
top.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
top.BorderSizePixel = 0
top.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -110, 1, 0)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "SNOW HUB"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.SourceSansBold
title.TextSize = 18
title.Parent = top

local hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.fromOffset(46, 26)
hideBtn.Position = UDim2.new(1, -98, 0, 4)
hideBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
hideBtn.Text = "HIDE"
hideBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
hideBtn.Font = Enum.Font.SourceSansBold
hideBtn.TextSize = 14
hideBtn.Parent = top

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(42, 26)
closeBtn.Position = UDim2.new(1, -48, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(120, 40, 40)
closeBtn.Text = "DEL"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.SourceSansBold
closeBtn.TextSize = 14
closeBtn.Parent = top

local miniBtn = Instance.new("TextButton")
miniBtn.Size = UDim2.fromOffset(90, 34)
miniBtn.Position = UDim2.fromOffset(20, 70)
miniBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
miniBtn.BorderColor3 = Color3.fromRGB(255, 255, 255)
miniBtn.BorderSizePixel = 2
miniBtn.Text = "SNOW HUB"
miniBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
miniBtn.Font = Enum.Font.SourceSansBold
miniBtn.TextSize = 15
miniBtn.Visible = false
miniBtn.Parent = sg

hideBtn.MouseButton1Click:Connect(function()
    main.Visible = false
    miniBtn.Visible = true
end)

miniBtn.MouseButton1Click:Connect(function()
    main.Visible = true
    miniBtn.Visible = false
end)

closeBtn.MouseButton1Click:Connect(function()
    sg:Destroy()
end)

local tabMain = Instance.new("TextButton")
tabMain.Size = UDim2.fromOffset(100, 34)
tabMain.Position = UDim2.fromOffset(10, 44)
tabMain.BackgroundColor3 = Color3.fromRGB(60, 120, 200)
tabMain.Text = "Main"
tabMain.TextColor3 = Color3.fromRGB(255, 255, 255)
tabMain.Font = Enum.Font.SourceSansBold
tabMain.TextSize = 16
tabMain.Parent = main

local tabEsp = Instance.new("TextButton")
tabEsp.Size = UDim2.fromOffset(100, 34)
tabEsp.Position = UDim2.fromOffset(10, 84)
tabEsp.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
tabEsp.Text = "ESP"
tabEsp.TextColor3 = Color3.fromRGB(255, 255, 255)
tabEsp.Font = Enum.Font.SourceSansBold
tabEsp.TextSize = 16
tabEsp.Parent = main

local page1 = Instance.new("Frame")
page1.Size = UDim2.fromOffset(330, 204)
page1.Position = UDim2.fromOffset(120, 44)
page1.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
page1.BorderSizePixel = 0
page1.Visible = true
page1.Parent = main

local page2 = Instance.new("Frame")
page2.Size = UDim2.fromOffset(330, 204)
page2.Position = UDim2.fromOffset(120, 44)
page2.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
page2.BorderSizePixel = 0
page2.Visible = false
page2.Parent = main

tabMain.MouseButton1Click:Connect(function()
    page1.Visible = true
    page2.Visible = false
    tabMain.BackgroundColor3 = Color3.fromRGB(60, 120, 200)
    tabEsp.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
end)

tabEsp.MouseButton1Click:Connect(function()
    page1.Visible = false
    page2.Visible = true
    tabMain.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
    tabEsp.BackgroundColor3 = Color3.fromRGB(60, 120, 200)
end)

local chop = false
local mine = false
local esp = false
local espHighlights = {}

local function addActionBtn(parent, y, text, getter, setter)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(306, 38)
    b.Position = UDim2.fromOffset(12, y)
    b.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
    b.Text = text .. ": OFF"
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.SourceSansBold
    b.TextSize = 16
    b.Parent = parent

    b.MouseButton1Click:Connect(function()
        local nv = not getter()
        setter(nv)
        b.Text = text .. (nv and ": ON" or ": OFF")
        b.BackgroundColor3 = nv and Color3.fromRGB(55, 160, 95) or Color3.fromRGB(45, 45, 58)
    end)
end

addActionBtn(page1, 12, "Auto Chop", function() return chop end, function(v) chop = v end)
addActionBtn(page1, 58, "Auto Mine", function() return mine end, function(v) mine = v end)

addActionBtn(page2, 12, "ESP Target / Loot", function() return esp end, function(v)
    esp = v
    for _, h in ipairs(espHighlights) do
        pcall(function() h:Destroy() end)
    end
    espHighlights = {}
    if v then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            local nm = obj.Name:lower()
            if (obj:IsA("Model") or obj:IsA("BasePart")) and (
                nm:find("chest") or nm:find("treasure") or nm:find("ghost")
                or nm:find("zombie") or nm:find("spawn") or nm:find("สมบัติ")
                or nm:find("วิญญาณ") or nm:find("จุดเกิด")
            ) then
                local hl = Instance.new("Highlight")
                hl.FillColor = Color3.fromRGB(90, 185, 255)
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.FillTransparency = 0.45
                hl.Adornee = obj
                hl.Parent = parentGui
                table.insert(espHighlights, hl)
            end
        end
    end
end)

local t0 = 0
RunService.RenderStepped:Connect(function()
    if (chop or mine) and os.clock() - t0 >= 0.35 then
        local tool = lp.Character and lp.Character:FindFirstChildOfClass("Tool")
        if tool then
            local tn = tool.Name:lower()
            if (chop and (tn:find("machete") or tn:find("มีดพร้า"))) or (mine and (tn:find("pick") or tn:find("ที่ขุด"))) then
                t0 = os.clock()
                pcall(function() tool:Activate() end)
            end
        end
    end
end)
