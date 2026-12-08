local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local lp = Players.LocalPlayer or Players.PlayerAdded:Wait()
local pg = lp:WaitForChild("PlayerGui")

local old = pg:FindFirstChild("SnowHubBasicMenu")
if old then old:Destroy() end

local sg = Instance.new("ScreenGui")
sg.Name = "SnowHubBasicMenu"
sg.ResetOnSpawn = false
sg.Parent = pg

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(480, 290)
main.Position = UDim2.fromOffset(120, 40)
main.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
main.BorderColor3 = Color3.fromRGB(255, 255, 255)
main.BorderSizePixel = 2
main.Active = true
main.Draggable = true
main.Parent = sg

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 36)
top.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
top.BorderSizePixel = 0
top.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -70, 1, 0)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "SNOW HUB - MENU"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.SourceSansBold
title.TextSize = 18
title.Parent = top

local miniBtn = Instance.new("TextButton")
miniBtn.Size = UDim2.fromOffset(50, 28)
miniBtn.Position = UDim2.new(1, -56, 0, 4)
miniBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
miniBtn.Text = "HIDE"
miniBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
miniBtn.Font = Enum.Font.SourceSansBold
miniBtn.TextSize = 14
miniBtn.Parent = top

local showBtn = Instance.new("TextButton")
showBtn.Size = UDim2.fromOffset(90, 36)
showBtn.Position = UDim2.fromOffset(20, 80)
showBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
showBtn.BorderColor3 = Color3.fromRGB(255, 255, 255)
showBtn.BorderSizePixel = 2
showBtn.Text = "SNOW HUB"
showBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
showBtn.Font = Enum.Font.SourceSansBold
showBtn.TextSize = 16
showBtn.Visible = false
showBtn.Parent = sg

miniBtn.MouseButton1Click:Connect(function()
    main.Visible = false
    showBtn.Visible = true
end)

showBtn.MouseButton1Click:Connect(function()
    main.Visible = true
    showBtn.Visible = false
end)

local side = Instance.new("Frame")
side.Size = UDim2.fromOffset(120, 240)
side.Position = UDim2.fromOffset(10, 44)
side.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
side.BorderSizePixel = 0
side.Parent = main

local panel1 = Instance.new("Frame")
panel1.Size = UDim2.fromOffset(330, 240)
panel1.Position = UDim2.fromOffset(140, 44)
panel1.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
panel1.BorderSizePixel = 0
panel1.Visible = true
panel1.Parent = main

local panel2 = Instance.new("Frame")
panel2.Size = UDim2.fromOffset(330, 240)
panel2.Position = UDim2.fromOffset(140, 44)
panel2.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
panel2.BorderSizePixel = 0
panel2.Visible = false
panel2.Parent = main

local tab1 = Instance.new("TextButton")
tab1.Size = UDim2.fromOffset(104, 38)
tab1.Position = UDim2.fromOffset(8, 12)
tab1.BackgroundColor3 = Color3.fromRGB(60, 110, 180)
tab1.Text = "Main"
tab1.TextColor3 = Color3.fromRGB(255, 255, 255)
tab1.Font = Enum.Font.SourceSansBold
tab1.TextSize = 16
tab1.Parent = side

local tab2 = Instance.new("TextButton")
tab2.Size = UDim2.fromOffset(104, 38)
tab2.Position = UDim2.fromOffset(8, 58)
tab2.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
tab2.Text = "ESP"
tab2.TextColor3 = Color3.fromRGB(255, 255, 255)
tab2.Font = Enum.Font.SourceSansBold
tab2.TextSize = 16
tab2.Parent = side

tab1.MouseButton1Click:Connect(function()
    panel1.Visible = true
    panel2.Visible = false
    tab1.BackgroundColor3 = Color3.fromRGB(60, 110, 180)
    tab2.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
end)

tab2.MouseButton1Click:Connect(function()
    panel1.Visible = false
    panel2.Visible = true
    tab1.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    tab2.BackgroundColor3 = Color3.fromRGB(60, 110, 180)
end)

local autoChop = false
local autoMine = false
local espOn = false
local highlights = {}

local function makeBtn(parent, y, label, getState, setState)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(306, 40)
    btn.Position = UDim2.fromOffset(12, y)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    btn.Text = label .. ": OFF"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 16
    btn.Parent = parent

    btn.MouseButton1Click:Connect(function()
        local nextVal = not getState()
        setState(nextVal)
        btn.Text = label .. (nextVal and ": ON" or ": OFF")
        btn.BackgroundColor3 = nextVal and Color3.fromRGB(50, 150, 90) or Color3.fromRGB(45, 45, 55)
    end)
end

makeBtn(panel1, 14, "Auto Chop (Machete)", function() return autoChop end, function(v) autoChop = v end)
makeBtn(panel1, 64, "Auto Mine (Pickaxe)", function() return autoMine end, function(v) autoMine = v end)

makeBtn(panel2, 14, "ESP Target / Loot", function() return espOn end, function(v)
    espOn = v
    for _, h in ipairs(highlights) do
        pcall(function() h:Destroy() end)
    end
    highlights = {}
    if v then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            local nm = obj.Name:lower()
            if (obj:IsA("Model") or obj:IsA("BasePart")) and (
                nm:find("chest") or nm:find("treasure") or nm:find("ghost")
                or nm:find("zombie") or nm:find("spawn") or nm:find("สมบัติ")
                or nm:find("วิญญาณ") or nm:find("จุดเกิด")
            ) then
                local hl = Instance.new("Highlight")
                hl.FillColor = Color3.fromRGB(80, 180, 255)
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.FillTransparency = 0.45
                hl.Adornee = obj
                hl.Parent = pg
                table.insert(highlights, hl)
            end
        end
    end
end)

local lastClick = 0
RunService.RenderStepped:Connect(function()
    if (autoChop or autoMine) and os.clock() - lastClick >= 0.35 then
        local char = lp.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if tool then
            local tn = tool.Name:lower()
            if (autoChop and (tn:find("machete") or tn:find("มีดพร้า")))
                or (autoMine and (tn:find("pick") or tn:find("ที่ขุด"))) then
                lastClick = os.clock()
                pcall(function() tool:Activate() end)
            end
        end
    end
end)
