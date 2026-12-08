--[[
    SNOW HUB - Mobile Edition (Fixed Auto Lock + Mobile Auto Reload + Touch Controls Protected + Smooth Chop/Mine + ESP + No Sanity + No Fog + Fullbright)
]]

if not getgenv().ProtectedGui then
    getgenv().ProtectedGui = (gethui and gethui()) or game:GetService("CoreGui")
end

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = pcall(function() return game:GetService("ReplicatedStorage") end) and game:GetService("ReplicatedStorage") or nil
local LocalPlayer = Players.LocalPlayer

local AnimalRegistry = {
    ["หมูป่า"] = {
        Keywords = {"boar", "pig", "wildboar", "หมูป่า"},
        Color = Color3.fromRGB(255, 120, 80),
        Tag = "🐗 หมูป่า"
    },
    ["กวาง"] = {
        Keywords = {"deer", "stag", "doe", "fawn", "กวาง"},
        Color = Color3.fromRGB(120, 220, 120),
        Tag = "🦌 กวาง"
    },
    ["กระต่าย"] = {
        Keywords = {"rabbit", "bunny", "hare", "กระต่าย"},
        Color = Color3.fromRGB(245, 225, 180),
        Tag = "🐇 กระต่าย"
    },
    ["นกฮูก"] = {
        Keywords = {"owl", "นกฮูก"},
        Color = Color3.fromRGB(190, 155, 110),
        Tag = "🦉 นกฮูก"
    },
    ["นกยูง"] = {
        Keywords = {"peacock", "peafowl", "นกยูง"},
        Color = Color3.fromRGB(60, 195, 225),
        Tag = "🦚 นกยูง"
    },
    ["นกอินทรี"] = {
        Keywords = {"eagle", "hawk", "falcon", "นกอินทรี"},
        Color = Color3.fromRGB(165, 105, 65),
        Tag = "🦅 นกอินทรี"
    },
    ["เสือ"] = {
        Keywords = {"tiger", "leopard", "jaguar", "panther", "เสือ"},
        Color = Color3.fromRGB(255, 155, 45),
        Tag = "🐅 เสือ"
    },
    ["ไก่ตัวผู้"] = {
        Keywords = {"rooster", "cock", "ไก่ตัวผู้", "ไก่แจ้"},
        Color = Color3.fromRGB(255, 85, 85),
        Tag = "🐓 ไก่ตัวผู้"
    }
}

local AnimalDisplayOrder = {
    "หมูป่า",
    "กวาง",
    "กระต่าย",
    "นกฮูก",
    "นกยูง",
    "นกอินทรี",
    "เสือ",
    "ไก่ตัวผู้"
}

local GhostKeywords = {
    "ghost", "spirit", "wraith", "phantom", "specter", "apparition",
    "poltergeist", "banshee", "revenant", "nightspirit", "nightghost",
    "วิญญาณ", "วิญญาน", "ผี", "พราย"
}

local ZombieKeywords = {
    "zombie", "undead", "walker", "infected", "ghoul", "corpse",
    "ซอมบี้", "ซอมบี"
}

local TreasureKeywords = {
    "treasure", "chest", "crate", "loot", "relic", "artifact", "gold",
    "coin", "gem", "diamond", "emerald", "ruby", "cash", "money",
    "supply", "drop", "สมบัติ", "หีบ", "กล่องสมบัติ", "ของมีค่า", "ทอง", "เพชร"
}

local TreeKeywords = {
    "tree", "trunk", "log", "wood", "timber", "pine", "oak", "birch",
    "spruce", "palm", "ต้นไม้", "ท่อนไม้", "ไม้"
}

local RockKeywords = {
    "rock", "stone", "boulder", "ore", "mineral", "crystal", "coal",
    "iron", "copper", "หิน", "ก้อนหิน", "แร่"
}

local MacheteKeywords = {"machete", "cleaver", "bushknife", "มีดพร้า", "พร้า"}
local PickaxeKeywords = {"pickaxe", "pick", "mine", "mining", "ที่ขุด", "พลั่วขุด"}

local EnvironmentExcludeKeywords = {
    "bush", "shrub", "foliage", "leaf", "leaves", "branch", "twig", "tree",
    "trunk", "grass", "plant", "fern", "vine", "moss", "flower", "weed",
    "rock", "stone", "boulder", "cliff", "terrain", "ground", "floor",
    "wall", "roof", "พุ่ม", "ใบไม้", "กิ่งไม้", "ต้นไม้", "หญ้า", "หิน", "พื้น"
}

local RedDotExcludeKeywords = {
    "eye", "eyes", "orb", "dot", "glow", "core", "light", "pointlight",
    "spotlight", "spark", "wisp", "flare", "flame", "ember", "pupil",
    "iris", "ตา", "จุด", "แสง"
}

local MeleeExcludeKeywords = {
    "knife", "blade", "dagger", "sword", "axe", "hatchet", "bat", "club",
    "hammer", "spear", "crowbar", "melee", "fist", "มีด", "ดาบ", "ขวาน",
    "พลั่ว", "ไม้"
}

local GunIncludeKeywords = {
    "gun", "rifle", "pistol", "shotgun", "revolver", "smg", "sniper",
    "carbine", "blaster", "musket", "firearm", "ammo", "ปืน"
}

local GhostColor = Color3.fromRGB(255, 65, 65)
local ZombieColor = Color3.fromRGB(255, 65, 65)
local TreasureColor = Color3.fromRGB(255, 210, 65)

local SelectedAnimals = {}
local Settings = {
    AutoChopTree = false,
    AutoMineRock = false,
    GatherRange = 18,
    AutoShoot = false,
    AutoShootAnimal = false,
    AutoReload = false,
    ShootRange = 140,
    ShowFOV = false,
    FOVRadius = 150,
    ESP_SpawnHouse = false,
    ESP_Ghost = false,
    ESP_Treasure = false,
    ShowDistance = true,
    NoSanityDrain = false,
    NoFog = false,
    Fullbright = false
}

local ActiveESP = {
    Animals = {},
    SpawnHouse = {},
    Ghost = {},
    Treasure = {}
}

local TrackedGhostsOnly = {}
local TrackedZombies = {}
local TrackedAnimalsByKey = {}
local CachedTrees = {}
local CachedRocks = {}
local GatherCacheReady = false

-- ==========================================
-- MOBILE TOUCH CONTROLS PROTECTION
-- ==========================================
local function IsCustomHubGui(obj)
    if not obj then return false end
    if obj.Name == "SnowHubWhiteBorderGui" or obj.Name == "ReopenHubButton" then
        return true
    end
    local anc = obj:FindFirstAncestor("SnowHubWhiteBorderGui")
    return anc ~= nil
end

local function KeepMobileTouchControlsHealthy()
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then return end

    pcall(function()
        for _, guiName in ipairs({"TouchGui", "TouchControlGui"}) do
            local touchGui = playerGui:FindFirstChild(guiName)
            if touchGui and touchGui:IsA("ScreenGui") then
                if not touchGui.Enabled then
                    touchGui.Enabled = true
                end
                if touchGui.DisplayOrder < 25 then
                    touchGui.DisplayOrder = 25
                end
                for _, desc in ipairs(touchGui:GetDescendants()) do
                    if desc:IsA("GuiObject") and not desc.Visible then
                        local n = desc.Name:lower()
                        if n:find("jump") or n:find("thumbstick") or n:find("move") or n:find("control") or n:find("button") or n:find("dynamic") then
                            desc.Visible = true
                        end
                    end
                end
            end
        end

        for _, gui in ipairs(playerGui:GetChildren()) do
            if gui:IsA("ScreenGui") and not IsCustomHubGui(gui) and gui.Name ~= "SnowHighlight" and gui.Name ~= "SnowTag" then
                if not gui.Enabled then
                    gui.Enabled = true
                end
            end
        end
    end)
end

local TouchGuiPlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
if TouchGuiPlayerGui then
    TouchGuiPlayerGui.ChildAdded:Connect(function(child)
        if child.Name == "TouchGui" or child.Name == "TouchControlGui" then
            task.defer(KeepMobileTouchControlsHealthy)
            task.delay(0.15, KeepMobileTouchControlsHealthy)
        end
    end)
end

-- ==========================================
-- SANITY LOCK SYSTEM
-- ==========================================
local MaxStatByHolder = {}
local HookedSanityObjects = {}
local LastStatRemoteTick = 0

local function IsSanityName(name)
    if type(name) ~= "string" then return false end
    local lower = name:lower()
    return lower:find("sanity", 1, true) ~= nil or lower:find("สติ", 1, true) ~= nil
end

local function LockStatValueObject(valObj)
    if not valObj or not valObj.Parent then return end
    if valObj:IsA("IntValue") or valObj:IsA("NumberValue") then
        local holderKey = "Sanity_" .. tostring(valObj:GetDebugId())
        local current = tonumber(valObj.Value) or 100
        local savedMax = MaxStatByHolder[holderKey] or 100
        if current > savedMax then savedMax = current end
        if savedMax <= 0 then savedMax = 100 end
        MaxStatByHolder[holderKey] = savedMax

        if valObj.Value < savedMax then
            pcall(function() valObj.Value = savedMax end)
        end

        if not HookedSanityObjects[valObj] then
            HookedSanityObjects[valObj] = true
            pcall(function()
                valObj:GetPropertyChangedSignal("Value"):Connect(function()
                    if Settings.NoSanityDrain and valObj and valObj.Parent then
                        local latestMax = MaxStatByHolder[holderKey] or 100
                        if tonumber(valObj.Value) and valObj.Value < latestMax then
                            pcall(function() valObj.Value = latestMax end)
                        end
                    end
                end)
            end)
        end
    elseif valObj:IsA("StringValue") then
        local curStr, maxStr = tostring(valObj.Value):match("^%s*(%d+)%s*/%s*(%d+)%s*$")
        if curStr and maxStr and tonumber(curStr) < tonumber(maxStr) then
            pcall(function() valObj.Value = maxStr .. "/" .. maxStr end)
        end
    end
end

local function LockStatAttributes(instanceObj)
    if not instanceObj then return end
    pcall(function()
        local attrs = instanceObj:GetAttributes()
        local maxCandidate = nil
        for attrName, attrVal in pairs(attrs) do
            if IsSanityName(attrName) and typeof(attrVal) == "number" and attrName:lower():find("max", 1, true) and attrVal > 0 then
                maxCandidate = attrVal
            end
        end

        for attrName, attrVal in pairs(attrs) do
            if IsSanityName(attrName) and typeof(attrVal) == "number" then
                local lower = attrName:lower()
                if not lower:find("max", 1, true) and not lower:find("rate", 1, true) and not lower:find("drain", 1, true) and not lower:find("regen", 1, true) then
                    local key = "Sanity_" .. tostring(instanceObj:GetDebugId()) .. "_" .. lower
                    local targetMax = maxCandidate or MaxStatByHolder[key] or math.max(attrVal, 100)
                    if attrVal > targetMax then targetMax = attrVal end
                    MaxStatByHolder[key] = targetMax
                    if attrVal < targetMax then
                        instanceObj:SetAttribute(attrName, targetMax)
                    end
                end
            end
        end
    end)
end

local function LockStatGuiBars()
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then return end

    pcall(function()
        for _, obj in ipairs(playerGui:GetDescendants()) do
            if IsSanityName(obj.Name)
                and not obj:FindFirstAncestor("TouchGui")
                and not obj:FindFirstAncestor("TouchControlGui")
                and not IsCustomHubGui(obj) then
                if obj:IsA("GuiObject") then
                    local key = "Sanity_bar_" .. tostring(obj:GetDebugId())
                    local curScale = obj.Size.X.Scale
                    if curScale > 0 and curScale < 1 then
                        local maxScale = MaxStatByHolder[key] or 1
                        if curScale > maxScale then maxScale = curScale end
                        MaxStatByHolder[key] = maxScale
                        if curScale < maxScale then
                            obj.Size = UDim2.new(maxScale, obj.Size.X.Offset, obj.Size.Y.Scale, obj.Size.Y.Offset)
                        end
                    end
                end
                if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                    local prefix, curStr, maxStr, suffix = tostring(obj.Text or ""):match("^(.-)(%d+)%s*/%s*(%d+)(.-)$")
                    if curStr and maxStr and tonumber(curStr) < tonumber(maxStr) then
                        obj.Text = prefix .. maxStr .. "/" .. maxStr .. suffix
                    end
                end
            end
        end
    end)
end

local function TrySanityRemotes()
    local now = tick()
    if now - LastStatRemoteTick < 0.45 then return end
    LastStatRemoteTick = now

    for _, rootObj in ipairs({LocalPlayer.Character, LocalPlayer, ReplicatedStorage}) do
        if rootObj then
            pcall(function()
                for _, desc in ipairs(rootObj:GetDescendants()) do
                    if IsSanityName(desc.Name) then
                        if desc:IsA("RemoteEvent") then
                            desc:FireServer(100)
                            desc:FireServer(false)
                            desc:FireServer()
                        elseif desc:IsA("RemoteFunction") then
                            desc:InvokeServer(100)
                        end
                    end
                end
            end)
        end
    end
end

local LastSanityApply = 0
local function ApplyNoSanityDrain()
    if not Settings.NoSanityDrain then return end
    local nowApply = tick()
    if nowApply - LastSanityApply < 0.25 then return end
    LastSanityApply = nowApply

    LockStatAttributes(LocalPlayer)
    for _, desc in ipairs(LocalPlayer:GetDescendants()) do
        if IsSanityName(desc.Name) then
            LockStatValueObject(desc)
            LockStatAttributes(desc)
        end
    end

    local char = LocalPlayer.Character
    if char then
        LockStatAttributes(char)
        for _, desc in ipairs(char:GetDescendants()) do
            if IsSanityName(desc.Name) then
                LockStatValueObject(desc)
                LockStatAttributes(desc)
            end
        end
    end

    if ReplicatedStorage then
        pcall(function()
            for _, desc in ipairs(ReplicatedStorage:GetDescendants()) do
                if IsSanityName(desc.Name) and (desc:IsA("IntValue") or desc:IsA("NumberValue") or desc:IsA("StringValue")) then
                    LockStatValueObject(desc)
                end
            end
        end)
    end

    LockStatGuiBars()
    TrySanityRemotes()
end

-- ==========================================
-- LIGHTING: NO FOG & FULLBRIGHT
-- ==========================================
local OriginalLighting = {
    FogStart = Lighting.FogStart,
    FogEnd = Lighting.FogEnd,
    FogColor = Lighting.FogColor,
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    GlobalShadows = Lighting.GlobalShadows,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    ExposureCompensation = Lighting.ExposureCompensation
}

local SavedAtmosphere = {}
local SavedFogObjects = {}
local SavedDOF = {}
local SnowBrightCC = nil

local function setPropertySafe(obj, propName, val)
    pcall(function()
        if obj[propName] ~= nil and obj[propName] ~= val then
            obj[propName] = val
        end
    end)
end

local function isFogNamed(name)
    local lower = name:lower()
    return lower:find("fog", 1, true) ~= nil
        or lower:find("mist", 1, true) ~= nil
        or lower:find("haze", 1, true) ~= nil
        or lower:find("หมอก", 1, true) ~= nil
end

local function cleanAtmosphere(atm)
    if SavedAtmosphere[atm] == nil then
        SavedAtmosphere[atm] = {
            Density = atm.Density,
            Haze = atm.Haze,
            Glare = atm.Glare,
            Offset = pcall(function() return atm.Offset end) and atm.Offset or nil,
            Color = atm.Color,
            Decay = atm.Decay,
            Enabled = pcall(function() return atm.Enabled end) and atm.Enabled or nil
        }
    end
    if atm.Density ~= 0 then atm.Density = 0 end
    if atm.Haze ~= 0 then atm.Haze = 0 end
    if atm.Glare ~= 0 then atm.Glare = 0 end
    setPropertySafe(atm, "Offset", 1)
    setPropertySafe(atm, "Enabled", false)
end

local function ApplyNoFog()
    pcall(function()
        if Lighting.FogStart < 100000 then Lighting.FogStart = 100000 end
        if Lighting.FogEnd < 100000 then Lighting.FogEnd = 100000 end

        for _, obj in ipairs(Lighting:GetDescendants()) do
            if obj:IsA("Atmosphere") then
                cleanAtmosphere(obj)
            elseif obj:IsA("DepthOfFieldEffect") then
                if SavedDOF[obj] == nil then SavedDOF[obj] = obj.Enabled end
                if obj.Enabled then obj.Enabled = false end
            end
        end

        local cam = Workspace.CurrentCamera
        if cam then
            for _, obj in ipairs(cam:GetDescendants()) do
                if obj:IsA("DepthOfFieldEffect") then
                    if SavedDOF[obj] == nil then SavedDOF[obj] = obj.Enabled end
                    if obj.Enabled then obj.Enabled = false end
                end
            end
        end

        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Atmosphere") then
                cleanAtmosphere(obj)
            elseif isFogNamed(obj.Name) then
                if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Beam") then
                    if SavedFogObjects[obj] == nil then
                        SavedFogObjects[obj] = { Kind = "Effect", Enabled = obj.Enabled }
                    end
                    if obj.Enabled then obj.Enabled = false end
                elseif obj:IsA("BasePart") then
                    if SavedFogObjects[obj] == nil then
                        SavedFogObjects[obj] = {
                            Kind = "Part",
                            Transparency = obj.Transparency,
                            LocalTransparencyModifier = obj.LocalTransparencyModifier
                        }
                    end
                    if obj.Transparency < 1 then obj.Transparency = 1 end
                    if obj.LocalTransparencyModifier < 1 then obj.LocalTransparencyModifier = 1 end
                end
            end
        end
    end)
end

local function RestoreFog()
    pcall(function()
        Lighting.FogStart = OriginalLighting.FogStart
        Lighting.FogEnd = OriginalLighting.FogEnd
        Lighting.FogColor = OriginalLighting.FogColor

        for atm, data in pairs(SavedAtmosphere) do
            if atm and atm.Parent then
                atm.Density = data.Density
                atm.Haze = data.Haze
                atm.Glare = data.Glare
                if data.Color then atm.Color = data.Color end
                if data.Decay then atm.Decay = data.Decay end
                if data.Offset ~= nil then setPropertySafe(atm, "Offset", data.Offset) end
                if data.Enabled ~= nil then setPropertySafe(atm, "Enabled", data.Enabled) end
            end
        end

        for dof, wasEnabled in pairs(SavedDOF) do
            if dof and dof.Parent then dof.Enabled = wasEnabled end
        end

        for obj, data in pairs(SavedFogObjects) do
            if obj and obj.Parent then
                if data.Kind == "Effect" then
                    obj.Enabled = data.Enabled
                elseif data.Kind == "Part" then
                    obj.Transparency = data.Transparency
                    obj.LocalTransparencyModifier = data.LocalTransparencyModifier
                end
            end
        end
    end)
end

Lighting:GetPropertyChangedSignal("FogEnd"):Connect(function()
    if Settings.NoFog and Lighting.FogEnd < 100000 then
        pcall(function()
            Lighting.FogStart = 100000
            Lighting.FogEnd = 100000
        end)
    end
end)

Lighting:GetPropertyChangedSignal("FogStart"):Connect(function()
    if Settings.NoFog and Lighting.FogStart < 100000 then
        pcall(function() Lighting.FogStart = 100000 end)
    end
end)

local function ApplyNightFullbright()
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.ExposureCompensation = math.max(OriginalLighting.ExposureCompensation, 0.36)
        Lighting.Ambient = Color3.fromRGB(212, 212, 218)
        Lighting.OutdoorAmbient = Color3.fromRGB(225, 225, 232)

        if not SnowBrightCC or not SnowBrightCC.Parent then
            SnowBrightCC = Lighting:FindFirstChild("SnowSteadyFullbright")
            if not SnowBrightCC then
                SnowBrightCC = Instance.new("ColorCorrectionEffect")
                SnowBrightCC.Name = "SnowSteadyFullbright"
                SnowBrightCC.Parent = Lighting
            end
        end

        SnowBrightCC.Brightness = 0.20
        SnowBrightCC.Contrast = 0.18
        SnowBrightCC.Saturation = 0.06
        SnowBrightCC.TintColor = Color3.fromRGB(255, 255, 255)
        SnowBrightCC.Enabled = true
    end)
end

local function RestoreFullbright()
    pcall(function()
        Lighting.Brightness = OriginalLighting.Brightness
        Lighting.GlobalShadows = OriginalLighting.GlobalShadows
        Lighting.Ambient = OriginalLighting.Ambient
        Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
        Lighting.ExposureCompensation = OriginalLighting.ExposureCompensation

        if SnowBrightCC and SnowBrightCC.Parent then
            SnowBrightCC.Enabled = false
        end
    end)
end

RunService.Heartbeat:Connect(function()
    if Settings.NoSanityDrain then
        ApplyNoSanityDrain()
    end
end)

task.spawn(function()
    while task.wait(0.25) do
        KeepMobileTouchControlsHealthy()
        if Settings.NoFog then ApplyNoFog() end
        if Settings.NoSanityDrain then ApplyNoSanityDrain() end
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1.0)
    KeepMobileTouchControlsHealthy()
    if Settings.Fullbright then ApplyNightFullbright() end
    if Settings.NoFog then ApplyNoFog() end
    if Settings.NoSanityDrain then ApplyNoSanityDrain() end
end)

-- ==========================================
-- 3. ENTITY & WORLD HELPERS
-- ==========================================
local function MatchAnimalKey(objName)
    for _, animalKey in ipairs(AnimalDisplayOrder) do
        local info = AnimalRegistry[animalKey]
        if info then
            for _, kw in ipairs(info.Keywords) do
                if objName:find(kw:lower(), 1, true) then
                    return animalKey, info
                end
            end
        end
    end
    return nil, nil
end

local function IsGhostName(objName)
    for _, kw in ipairs(GhostKeywords) do
        if objName:find(kw:lower(), 1, true) then return true end
    end
    return false
end

local function IsZombieName(objName)
    for _, kw in ipairs(ZombieKeywords) do
        if objName:find(kw:lower(), 1, true) then return true end
    end
    return false
end

local function IsTreasureName(objName)
    for _, kw in ipairs(TreasureKeywords) do
        if objName:find(kw:lower(), 1, true) then return true end
    end
    return false
end

local function IsTreeName(objName)
    for _, kw in ipairs(TreeKeywords) do
        if objName:find(kw:lower(), 1, true) then return true end
    end
    return false
end

local function IsRockName(objName)
    for _, kw in ipairs(RockKeywords) do
        if objName:find(kw:lower(), 1, true) then return true end
    end
    return false
end

local function GetGhostOrZombieMeta(objName)
    if IsZombieName(objName) then return "Zombie", "🧟 ซอมบี้", ZombieColor, ZombieColor end
    if IsGhostName(objName) then return "Ghost", "👻 วิญญาณ", GhostColor, GhostColor end
    return nil
end

local function IsEnvironmentProp(obj)
    local curr = obj
    while curr and curr ~= Workspace do
        local n = curr.Name:lower()
        for _, badKw in ipairs(EnvironmentExcludeKeywords) do
            if n:find(badKw:lower(), 1, true) then return true end
        end
        curr = curr.Parent
    end
    return false
end

local function IsRedDotOrEyeProp(obj)
    local n = obj.Name:lower()
    for _, dotKw in ipairs(RedDotExcludeKeywords) do
        if n:find(dotKw:lower(), 1, true) then return true end
    end
    return false
end

local function HasEntityStructure(model)
    if not model:IsA("Model") then return false end
    if model:FindFirstChildOfClass("Humanoid") or model:FindFirstChildOfClass("AnimationController") then
        return true
    end
    local partCount = 0
    for _, desc in ipairs(model:GetDescendants()) do
        if desc:IsA("BasePart") then
            partCount += 1
            if partCount >= 2 then return true end
        end
    end
    return false
end

local function IsPlayerCharacterObj(obj)
    local check = obj:IsA("Model") and obj or obj:FindFirstAncestorOfClass("Model")
    while check do
        if Players:GetPlayerFromCharacter(check) then return true end
        check = check:FindFirstAncestorOfClass("Model")
    end
    return false
end

local function HasAncestorMatchingGhostOrZombie(obj)
    local parent = obj.Parent
    while parent and parent ~= Workspace do
        if parent:IsA("Model") and GetGhostOrZombieMeta(parent.Name:lower()) ~= nil and not IsPlayerCharacterObj(parent) then
            return true
        end
        parent = parent.Parent
    end
    return false
end

local function HasAncestorMatchingTreasure(obj)
    local parent = obj.Parent
    while parent and parent ~= Workspace do
        if (parent:IsA("Model") or parent:IsA("Folder")) and IsTreasureName(parent.Name:lower()) and not IsPlayerCharacterObj(parent) then
            return true
        end
        parent = parent.Parent
    end
    return false
end

local function IsValidTreasureObject(obj)
    if not obj or (not obj:IsA("Model") and not obj:IsA("BasePart")) then return false end
    if obj:FindFirstChildOfClass("Humanoid") then return false end
    if IsPlayerCharacterObj(obj) or IsEnvironmentProp(obj) or HasAncestorMatchingTreasure(obj) then return false end

    local objName = obj.Name:lower()
    local hasPrompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true) ~= nil
    local hasPart = obj:IsA("BasePart") or (obj:FindFirstChildWhichIsA("BasePart", true) ~= nil)
    return IsTreasureName(objName) and hasPart and (obj:IsA("Model") or hasPrompt or obj.Parent == Workspace)
end

local function IsValidGhostOrZombieModel(obj)
    if not obj or not obj:IsA("Model") then return false end
    local hum = obj:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end
    local objName = obj.Name:lower()
    local kind = GetGhostOrZombieMeta(objName)
    return kind ~= nil
        and not IsRedDotOrEyeProp(obj)
        and not IsPlayerCharacterObj(obj)
        and not HasAncestorMatchingGhostOrZombie(obj)
        and not IsEnvironmentProp(obj)
        and HasEntityStructure(obj)
        and (obj:FindFirstChildWhichIsA("BasePart", true) ~= nil)
end

local function IsValidGhostOnlyModel(obj)
    if not IsValidGhostOrZombieModel(obj) then return false end
    local objName = obj.Name:lower()
    if MatchAnimalKey(objName) ~= nil then return false end
    return IsGhostName(objName)
end

local function IsValidZombieModel(obj)
    if not IsValidGhostOrZombieModel(obj) then return false end
    local objName = obj.Name:lower()
    if MatchAnimalKey(objName) ~= nil then return false end
    return IsZombieName(objName)
end

local function IsValidGhostOrZombieTarget(obj)
    return IsValidZombieModel(obj) or IsValidGhostOnlyModel(obj)
end

local function IsValidSelectedAnimalModel(model, animalKey)
    if not model or not model.Parent or not model:IsA("Model") then return false end
    if SelectedAnimals[animalKey] ~= true then return false end
    if IsPlayerCharacterObj(model) or IsEnvironmentProp(model) then return false end
    local matchedKey = MatchAnimalKey(model.Name:lower())
    if matchedKey ~= animalKey then return false end
    if not HasEntityStructure(model) then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end
    return model:FindFirstChildWhichIsA("BasePart", true) ~= nil
end

local function GetTargetAimPart(model)
    if not model or not model.Parent then return nil end
    if model:IsA("BasePart") then return model end
    return model:FindFirstChild("Head")
        or model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("UpperTorso")
        or model:FindFirstChild("Torso")
        or model.PrimaryPart
        or model:FindFirstChildWhichIsA("BasePart", true)
end

-- ==========================================
-- 4. ESP CORE FUNCTIONS
-- ==========================================
local function CreateESP(targetModel, bucket, key, displayName, color, outlineColor)
    if not targetModel or (not targetModel:IsA("Model") and not targetModel:IsA("BasePart")) then return end

    if bucket == "Animals" then
        ActiveESP.Animals[key] = ActiveESP.Animals[key] or {}
        if ActiveESP.Animals[key][targetModel] then return end
    else
        ActiveESP[bucket] = ActiveESP[bucket] or {}
        if ActiveESP[bucket][targetModel] then return end
    end

    local primaryPart = nil
    if targetModel:IsA("Model") then
        primaryPart = targetModel.PrimaryPart or targetModel:FindFirstChildWhichIsA("BasePart", true)
    elseif targetModel:IsA("BasePart") then
        primaryPart = targetModel
    end
    if not primaryPart or not primaryPart:IsA("BasePart") then return end

    pcall(function()
        local highlight = Instance.new("Highlight")
        highlight.Name = "SnowHighlight"
        highlight.FillColor = color
        highlight.OutlineColor = outlineColor or Color3.fromRGB(255, 255, 255)
        highlight.FillTransparency = (bucket == "Ghost") and 0.35 or 0.5
        highlight.OutlineTransparency = 0
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Adornee = targetModel
        highlight.Parent = getgenv().ProtectedGui

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "SnowTag"
        billboard.Adornee = primaryPart
        billboard.Size = UDim2.new(0, 135, 0, 42)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = getgenv().ProtectedGui

        local textLabel = Instance.new("TextLabel")
        textLabel.Size = UDim2.new(1, 0, 1, 0)
        textLabel.BackgroundTransparency = 1
        textLabel.TextColor3 = color
        textLabel.TextStrokeTransparency = 0.2
        textLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        textLabel.Font = Enum.Font.GothamBold
        textLabel.TextSize = 13
        textLabel.Text = displayName
        textLabel.Parent = billboard

        local entry = {
            Highlight = highlight,
            Billboard = billboard,
            Label = textLabel,
            Part = primaryPart,
            BaseName = displayName
        }

        if bucket == "Animals" then
            ActiveESP.Animals[key][targetModel] = entry
        else
            ActiveESP[bucket][targetModel] = entry
        end
    end)
end

local function DestroyEntryList(list)
    for model, data in pairs(list) do
        pcall(function()
            if data.Highlight then data.Highlight:Destroy() end
            if data.Billboard then data.Billboard:Destroy() end
        end)
        list[model] = nil
    end
end

local function ClearAnimalESP(animalKey)
    if animalKey then
        if ActiveESP.Animals[animalKey] then
            DestroyEntryList(ActiveESP.Animals[animalKey])
            ActiveESP.Animals[animalKey] = {}
        end
    else
        for key, list in pairs(ActiveESP.Animals) do
            DestroyEntryList(list)
            ActiveESP.Animals[key] = {}
        end
    end
end

local function ClearBucketESP(bucket)
    if ActiveESP[bucket] then
        DestroyEntryList(ActiveESP[bucket])
        ActiveESP[bucket] = {}
    end
end

local function HasAnyAnimalSelected()
    for _, isEnabled in pairs(SelectedAnimals) do
        if isEnabled then return true end
    end
    return false
end

local function IndexSingleObject(obj)
    if not obj or not obj.Parent then return end
    local objName = obj.Name:lower()

    if obj:IsA("Model") then
        local matchedKey, info = MatchAnimalKey(objName)
        if matchedKey and SelectedAnimals[matchedKey] then
            if obj:FindFirstChildWhichIsA("BasePart", true) then
                TrackedAnimalsByKey[matchedKey] = TrackedAnimalsByKey[matchedKey] or {}
                TrackedAnimalsByKey[matchedKey][obj] = true
                CreateESP(obj, "Animals", matchedKey, info.Tag, info.Color)
            end
        end

        if IsValidGhostOrZombieModel(obj) then
            if IsValidGhostOnlyModel(obj) then TrackedGhostsOnly[obj] = true end
            if IsValidZombieModel(obj) then TrackedZombies[obj] = true end
            if Settings.ESP_Ghost then
                local _, tag, fillCol, outlineCol = GetGhostOrZombieMeta(objName)
                CreateESP(obj, "Ghost", "Ghost", tag or "👻 วิญญาณ", fillCol or GhostColor, outlineCol or GhostColor)
            end
        end
    end

    if Settings.ESP_Treasure and IsValidTreasureObject(obj) then
        CreateESP(obj, "Treasure", "Treasure", "💎 สมบัติ", TreasureColor, Color3.fromRGB(255, 245, 180))
    end

    if Settings.ESP_SpawnHouse and (obj:IsA("Model") or obj:IsA("SpawnLocation")) and not obj:FindFirstChildOfClass("Humanoid") then
        if objName:find("spawn") or objName:find("safehouse") or objName:find("cabin") or objName:find("house") or objName:find("จุดเกิด") or obj:IsA("SpawnLocation") then
            if obj:IsA("SpawnLocation") or objName:find("spawn") or objName:find("safe") then
                CreateESP(obj, "SpawnHouse", "SpawnHouse", "🏠 บ้านจุดเกิด (Spawn)", Color3.fromRGB(100, 200, 255))
            end
        end
    end
end

local function ScanWorld()
    local anyAnimal = HasAnyAnimalSelected()
    local needGhostsOrZombies = Settings.ESP_Ghost or Settings.AutoShoot
    local needSelectedAnimals = anyAnimal and (Settings.AutoShootAnimal or true)
    if not needSelectedAnimals and not Settings.ESP_SpawnHouse and not needGhostsOrZombies and not Settings.ESP_Treasure then return end

    pcall(function()
        for _, obj in ipairs(Workspace:GetDescendants()) do
            IndexSingleObject(obj)
        end
    end)
end

-- ==========================================
-- 5. MOBILE AUTO LOCK + MOBILE AUTO RELOAD + AUTO GATHER
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SnowHubWhiteBorderGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 5
ScreenGui.Parent = getgenv().ProtectedGui

local FOVCircleFrame = Instance.new("Frame")
FOVCircleFrame.Name = "SnowFOVCircle"
FOVCircleFrame.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircleFrame.Position = UDim2.fromScale(0.5, 0.5)
FOVCircleFrame.Size = UDim2.fromOffset(Settings.FOVRadius * 2, Settings.FOVRadius * 2)
FOVCircleFrame.BackgroundTransparency = 1
FOVCircleFrame.Visible = Settings.ShowFOV
FOVCircleFrame.ZIndex = 1
FOVCircleFrame.Parent = ScreenGui

local FOVCorner = Instance.new("UICorner")
FOVCorner.CornerRadius = UDim.new(1, 0)
FOVCorner.Parent = FOVCircleFrame

local FOVStroke = Instance.new("UIStroke")
FOVStroke.Color = Color3.fromRGB(255, 255, 255)
FOVStroke.Thickness = 1.6
FOVStroke.Transparency = 0.15
FOVStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
FOVStroke.Parent = FOVCircleFrame

local function UpdateFOVCircleVisual()
    local diameter = math.floor(Settings.FOVRadius * 2)
    FOVCircleFrame.Size = UDim2.fromOffset(diameter, diameter)
    FOVCircleFrame.Visible = Settings.ShowFOV
end

local function GetEquippedTool()
    local char = LocalPlayer.Character
    if not char then return nil end
    return char:FindFirstChildOfClass("Tool")
end

local function IsMacheteTool(tool)
    if not tool or not tool:IsA("Tool") then return false end
    local tName = tool.Name:lower()
    for _, kw in ipairs(MacheteKeywords) do
        if tName:find(kw:lower(), 1, true) then return true end
    end
    return false
end

local function IsPickaxeTool(tool)
    if not tool or not tool:IsA("Tool") then return false end
    local tName = tool.Name:lower()
    for _, kw in ipairs(PickaxeKeywords) do
        if tName:find(kw:lower(), 1, true) then return true end
    end
    return false
end

local function GetEquippedMachete()
    local tool = GetEquippedTool()
    return IsMacheteTool(tool) and tool or nil
end

local function GetEquippedPickaxe()
    local tool = GetEquippedTool()
    return IsPickaxeTool(tool) and tool or nil
end

local function IsValidGatherTarget(obj, kind)
    if not obj or not obj.Parent then return false end
    if IsPlayerCharacterObj(obj) or obj:FindFirstChildOfClass("Humanoid") then return false end
    if LocalPlayer.Character and obj:IsDescendantOf(LocalPlayer.Character) then return false end

    local n = obj.Name:lower()
    if kind == "Tree" then
        if not IsTreeName(n) or IsRockName(n) then return false end
    elseif kind == "Rock" then
        if not IsRockName(n) or IsTreeName(n) then return false end
    else
        return false
    end

    if obj:IsA("BasePart") then
        return obj.Transparency < 0.98
    elseif obj:IsA("Model") then
        local part = GetTargetAimPart(obj)
        return part ~= nil and part:IsA("BasePart") and part.Transparency < 0.98
    end
    return false
end

local function RegisterGatherCandidate(obj)
    if not obj or not obj.Parent then return end
    if obj:IsA("Model") or obj:IsA("BasePart") then
        if IsValidGatherTarget(obj, "Tree") then
            CachedTrees[obj] = true
        elseif IsValidGatherTarget(obj, "Rock") then
            CachedRocks[obj] = true
        end
    end
end

local function EnsureGatherCache()
    if GatherCacheReady then return end
    GatherCacheReady = true
    pcall(function()
        for _, obj in ipairs(Workspace:GetDescendants()) do
            RegisterGatherCandidate(obj)
        end
    end)
end

Workspace.DescendantAdded:Connect(function(desc)
    if desc:IsA("Model") or desc:IsA("SpawnLocation") or desc:IsA("BasePart") then
        task.defer(function()
            IndexSingleObject(desc)
            if GatherCacheReady then RegisterGatherCandidate(desc) end
        end)
    end
end)

local function HasNearbyGatherTarget(kind, maxDist)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return false end

    EnsureGatherCache()
    local origin = root.Position
    local pool = (kind == "Tree") and CachedTrees or CachedRocks

    for obj in pairs(pool) do
        if not IsValidGatherTarget(obj, kind) then
            pool[obj] = nil
        else
            local part = GetTargetAimPart(obj)
            if part and part:IsA("BasePart") and (origin - part.Position).Magnitude <= maxDist then
                return true
            end
        end
    end
    return false
end

local LastChopTick = 0
local LastMineTick = 0

local function RunAutoGather()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local now = tick()
    local maxGatherDist = Settings.GatherRange

    if Settings.AutoChopTree then
        local machete = GetEquippedMachete()
        if machete and (now - LastChopTick >= 0.30) and HasNearbyGatherTarget("Tree", maxGatherDist) then
            LastChopTick = now
            pcall(function() machete:Activate() end)
        end
    end

    if Settings.AutoMineRock then
        local pick = GetEquippedPickaxe()
        if pick and (now - LastMineTick >= 0.34) and HasNearbyGatherTarget("Rock", maxGatherDist) then
            LastMineTick = now
            pcall(function() pick:Activate() end)
        end
    end
end

local function IsGunTool(tool)
    if not tool or not tool:IsA("Tool") then return false end
    local toolName = tool.Name:lower()
    for _, meleeKw in ipairs(MeleeExcludeKeywords) do
        if toolName:find(meleeKw:lower(), 1, true) then return false end
    end
    for _, gunKw in ipairs(GunIncludeKeywords) do
        if toolName:find(gunKw:lower(), 1, true) then return true end
    end

    local ammoKeys = {"ammo", "clip", "mag", "magazine", "bullets", "currentammo", "loadedammo", "กระสุน"}
    for attrName in pairs(tool:GetAttributes()) do
        local lower = attrName:lower()
        for _, key in ipairs(ammoKeys) do
            if lower:find(key, 1, true) then return true end
        end
    end

    for _, desc in ipairs(tool:GetDescendants()) do
        local lower = desc.Name:lower()
        if desc:IsA("IntValue") or desc:IsA("NumberValue") or desc:IsA("StringValue") then
            for _, key in ipairs(ammoKeys) do
                if lower:find(key, 1, true) then return true end
            end
        elseif lower == "muzzle" or lower == "barrel" or lower == "firepoint" or lower:find("shoot", 1, true) or lower:find("reload", 1, true) then
            return true
        end
    end
    return false
end

local function GetEquippedGun()
    local tool = GetEquippedTool()
    return IsGunTool(tool) and tool or nil
end

local function ParseMagAndReserveFromText(rawText)
    if type(rawText) ~= "string" then return nil, nil end
    local magStr, reserveStr = rawText:match("^%s*(%d+)%s*/%s*(%d+)%s*$")
    if not magStr then
        magStr, reserveStr = rawText:match("(%d+)%s*/%s*(%d+)")
    end
    if magStr and reserveStr then
        return tonumber(magStr), tonumber(reserveStr)
    end
    local lower = rawText:lower()
    if lower:find("empty", 1, true) or lower:find("no ammo", 1, true) or lower:find("out of ammo", 1, true) or lower:find("กระสุนหมด", 1, true) then
        return 0, nil
    end
    return nil, nil
end

local function GetAmmoState(gun)
    if not gun then return nil, nil end

    local ammoKeys = {"ammo", "clip", "mag", "magazine", "bullets", "currentammo", "loadedammo", "กระสุน"}
    local reserveKeys = {"reserve", "totalammo", "maxammo", "ammoleft", "spare"}

    local magVal = nil
    local reserveVal = nil

    for attrName, attrVal in pairs(gun:GetAttributes()) do
        local lower = attrName:lower()
        if typeof(attrVal) == "number" then
            for _, rKey in ipairs(reserveKeys) do
                if lower:find(rKey, 1, true) then
                    reserveVal = attrVal
                end
            end
            for _, aKey in ipairs(ammoKeys) do
                if lower:find(aKey, 1, true) and not lower:find("max", 1, true) and not lower:find("reserve", 1, true) then
                    magVal = attrVal
                end
            end
        elseif typeof(attrVal) == "string" then
            local m, r = ParseMagAndReserveFromText(attrVal)
            if m ~= nil then
                magVal = m
                reserveVal = r
            end
        end
    end

    for _, desc in ipairs(gun:GetDescendants()) do
        local lower = desc.Name:lower()
        if desc:IsA("IntValue") or desc:IsA("NumberValue") then
            for _, rKey in ipairs(reserveKeys) do
                if lower:find(rKey, 1, true) then reserveVal = desc.Value end
            end
            for _, aKey in ipairs(ammoKeys) do
                if lower:find(aKey, 1, true) and not lower:find("max", 1, true) and not lower:find("reserve", 1, true) then
                    magVal = desc.Value
                end
            end
        elseif desc:IsA("StringValue") then
            local m, r = ParseMagAndReserveFromText(desc.Value)
            if m ~= nil then
                magVal = m
                reserveVal = r
            end
        end
    end

    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if playerGui then
        for _, guiObj in ipairs(playerGui:GetDescendants()) do
            if (guiObj:IsA("TextLabel") or guiObj:IsA("TextButton"))
                and guiObj.Visible
                and not IsCustomHubGui(guiObj)
                and not guiObj:FindFirstAncestor("TouchGui")
                and not guiObj:FindFirstAncestor("TouchControlGui") then
                local txt = tostring(guiObj.Text or "")
                local m, r = ParseMagAndReserveFromText(txt)
                if m ~= nil and r ~= nil then
                    -- รองรับตัวเลขกระสุนกลางจอแบบ 19/929
                    local absPos = guiObj.AbsolutePosition
                    local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
                    if math.abs((absPos.X + guiObj.AbsoluteSize.X * 0.5) - vp.X * 0.5) <= vp.X * 0.25 and absPos.Y >= vp.Y * 0.55 then
                        return m, r
                    elseif magVal == nil then
                        magVal = m
                        reserveVal = r
                    end
                elseif m == 0 and magVal == nil then
                    magVal = 0
                end
            end
        end
    end

    return magVal, reserveVal
end

local function FireMobileGuiButton(btn)
    if not btn or not btn:IsA("GuiButton") or not btn.Visible then return false end
    local ok = false
    pcall(function()
        if type(getconnections) == "function" then
            for _, evName in ipairs({"Activated", "MouseButton1Click", "MouseButton1Down"}) do
                for _, conn in ipairs(getconnections(btn[evName])) do
                    if conn.Function then
                        conn.Function()
                        ok = true
                    end
                end
            end
        end
    end)
    if not ok then
        pcall(function()
            local pos = btn.AbsolutePosition + (btn.AbsoluteSize * 0.5)
            for _, conn in ipairs(getconnections(btn.InputBegan)) do
                if conn.Function then
                    conn.Function({
                        UserInputType = Enum.UserInputType.Touch,
                        UserInputState = Enum.UserInputState.Begin,
                        Position = Vector3.new(pos.X, pos.Y, 0)
                    })
                    ok = true
                end
            end
            for _, conn in ipairs(getconnections(btn.InputEnded)) do
                if conn.Function then
                    conn.Function({
                        UserInputType = Enum.UserInputType.Touch,
                        UserInputState = Enum.UserInputState.End,
                        Position = Vector3.new(pos.X, pos.Y, 0)
                    })
                end
            end
        end)
    end
    return ok
end

local function FindGameReloadButton()
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then return nil end

    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("GuiButton") and obj.Visible and not IsCustomHubGui(obj) then
            local n = obj.Name:lower()
            if n:find("reload", 1, true) then
                return obj
            end
            for _, sub in ipairs(obj:GetDescendants()) do
                if sub:IsA("TextLabel") or sub:IsA("TextButton") then
                    local t = tostring(sub.Text or ""):lower()
                    if t:find("reload", 1, true) or t:find("รีโหลด", 1, true) then
                        return obj
                    end
                end
            end
        end
    end
    return nil
end

local function TriggerMobileReload(gun)
    local fired = false
    local reloadBtn = FindGameReloadButton()
    if reloadBtn then
        fired = FireMobileGuiButton(reloadBtn) or fired
    end

    if gun then
        for _, desc in ipairs(gun:GetDescendants()) do
            if desc:IsA("RemoteEvent") then
                local rName = desc.Name:lower()
                if rName:find("reload", 1, true) or rName:find("ammo", 1, true) or rName:find("mag", 1, true) then
                    pcall(function()
                        desc:FireServer(gun)
                        desc:FireServer()
                    end)
                    fired = true
                end
            end
        end
    end

    local char = LocalPlayer.Character
    if char then
        for _, desc in ipairs(char:GetDescendants()) do
            if desc:IsA("RemoteEvent") and desc.Name:lower():find("reload", 1, true) then
                pcall(function()
                    desc:FireServer(gun)
                    desc:FireServer()
                end)
                fired = true
            end
        end
    end

    return fired
end

local LastReloadTick = 0

local function TryAutoReloadWhenEmpty()
    if not Settings.AutoReload then return false end
    local gun = GetEquippedGun()
    if not gun then return false end

    local mag, reserve = GetAmmoState(gun)
    if mag ~= nil and mag <= 0 and (reserve == nil or reserve > 0) then
        local now = tick()
        if now - LastReloadTick >= 1.1 then
            LastReloadTick = now
            TriggerMobileReload(gun)
        end
        return true
    end
    return false
end

local LockedGhostOrZombieModel = nil
local LockedGhostOrZombieUntil = 0
local LockedAnimalModel = nil
local LockedAnimalUntil = 0

local function IsPointInsideFOVAndRange(targetModel, cam, originPos, screenCenter, guiInset, maxRadius, maxRange)
    local hum = targetModel and targetModel:FindFirstChildOfClass("Humanoid")
    if not targetModel or not targetModel.Parent or (hum and hum.Health <= 0) then
        return nil, nil
    end

    local aimPart = GetTargetAimPart(targetModel)
    if not aimPart or not aimPart:IsA("BasePart") then
        return nil, nil
    end

    local worldDist = (originPos - aimPart.Position).Magnitude
    if worldDist > maxRange then
        return nil, nil
    end

    local screenPos, onScreen = cam:WorldToViewportPoint(aimPart.Position)
    if not onScreen or screenPos.Z <= 0 then
        return nil, nil
    end

    local point2D = Vector2.new(screenPos.X, screenPos.Y)
    local pixelDist = (point2D - screenCenter).Magnitude

    if pixelDist > maxRadius then
        local pointInset2D = Vector2.new(screenPos.X, screenPos.Y - guiInset.Y)
        local centerInset = Vector2.new(screenCenter.X, screenCenter.Y - guiInset.Y)
        pixelDist = math.min(pixelDist, (pointInset2D - centerInset).Magnitude)
        if pixelDist > maxRadius then
            return nil, nil
        end
    end

    return aimPart, pixelDist
end

local function FindGhostOrZombieInsideFOVAndRange()
    local cam = Workspace.CurrentCamera
    if not cam then return nil, nil end

    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local originPos = root and root.Position or cam.CFrame.Position

    local viewportSize = cam.ViewportSize
    local screenCenter = Vector2.new(viewportSize.X * 0.5, viewportSize.Y * 0.5)
    local guiInset = GuiService:GetGuiInset()
    local maxRadius = Settings.FOVRadius
    local maxRange = Settings.ShootRange
    local now = tick()

    if LockedGhostOrZombieModel and now < LockedGhostOrZombieUntil and IsValidGhostOrZombieTarget(LockedGhostOrZombieModel) then
        local stickyPart = IsPointInsideFOVAndRange(LockedGhostOrZombieModel, cam, originPos, screenCenter, guiInset, maxRadius * 1.25, maxRange)
        if stickyPart then
            return LockedGhostOrZombieModel, stickyPart
        else
            LockedGhostOrZombieModel = nil
        end
    end

    local bestTarget = nil
    local bestAimPart = nil
    local closestPixelDist = maxRadius

    for ghostModel in pairs(TrackedGhostsOnly) do
        if not ghostModel or not ghostModel.Parent or not IsValidGhostOnlyModel(ghostModel) then
            TrackedGhostsOnly[ghostModel] = nil
        else
            local aimPart, pixelDist = IsPointInsideFOVAndRange(ghostModel, cam, originPos, screenCenter, guiInset, maxRadius, maxRange)
            if aimPart and pixelDist and pixelDist <= closestPixelDist then
                closestPixelDist = pixelDist
                bestTarget = ghostModel
                bestAimPart = aimPart
            end
        end
    end

    for zombieModel in pairs(TrackedZombies) do
        if not zombieModel or not zombieModel.Parent or not IsValidZombieModel(zombieModel) then
            TrackedZombies[zombieModel] = nil
        else
            local aimPart, pixelDist = IsPointInsideFOVAndRange(zombieModel, cam, originPos, screenCenter, guiInset, maxRadius, maxRange)
            if aimPart and pixelDist and pixelDist <= closestPixelDist then
                closestPixelDist = pixelDist
                bestTarget = zombieModel
                bestAimPart = aimPart
            end
        end
    end

    if bestTarget and bestAimPart then
        LockedGhostOrZombieModel = bestTarget
        LockedGhostOrZombieUntil = now + 0.75
    end

    return bestTarget, bestAimPart
end

local function FindSelectedESPAnimalInsideFOVAndRange()
    if not HasAnyAnimalSelected() then
        LockedAnimalModel = nil
        return nil, nil
    end

    local cam = Workspace.CurrentCamera
    if not cam then return nil, nil end

    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local originPos = root and root.Position or cam.CFrame.Position

    local viewportSize = cam.ViewportSize
    local screenCenter = Vector2.new(viewportSize.X * 0.5, viewportSize.Y * 0.5)
    local guiInset = GuiService:GetGuiInset()
    local maxRadius = Settings.FOVRadius
    local maxRange = Settings.ShootRange
    local now = tick()

    if LockedAnimalModel and now < LockedAnimalUntil then
        local lockedKey = MatchAnimalKey(LockedAnimalModel.Name:lower())
        if lockedKey and IsValidSelectedAnimalModel(LockedAnimalModel, lockedKey) then
            local stickyPart = IsPointInsideFOVAndRange(LockedAnimalModel, cam, originPos, screenCenter, guiInset, maxRadius * 1.25, maxRange)
            if stickyPart then
                return LockedAnimalModel, stickyPart
            end
        end
        LockedAnimalModel = nil
    end

    local bestAnimal = nil
    local bestAimPart = nil
    local closestPixelDist = maxRadius

    for animalKey, isEnabled in pairs(SelectedAnimals) do
        if isEnabled and TrackedAnimalsByKey[animalKey] then
            for animalModel in pairs(TrackedAnimalsByKey[animalKey]) do
                if not IsValidSelectedAnimalModel(animalModel, animalKey) then
                    TrackedAnimalsByKey[animalKey][animalModel] = nil
                else
                    local aimPart, pixelDist = IsPointInsideFOVAndRange(animalModel, cam, originPos, screenCenter, guiInset, maxRadius, maxRange)
                    if aimPart and pixelDist and pixelDist <= closestPixelDist then
                        closestPixelDist = pixelDist
                        bestAnimal = animalModel
                        bestAimPart = aimPart
                    end
                end
            end
        end
    end

    if bestAnimal and bestAimPart then
        LockedAnimalModel = bestAnimal
        LockedAnimalUntil = now + 0.75
    end

    return bestAnimal, bestAimPart
end

-- นําเป้าเข้าใกล้จุดกึ่งกลาง FOV แบบนุ่มนวลโดยไม่แย่งสิทธิ์ปุ่มทัชสกรีน
local function SoftAlignAimToTarget(aimPart)
    local cam = Workspace.CurrentCamera
    if not cam or not aimPart then return end

    pcall(function()
        local camPos = cam.CFrame.Position
        local targetCFrame = CFrame.lookAt(camPos, aimPart.Position)
        local currentLook = cam.CFrame.LookVector
        local desiredLook = targetCFrame.LookVector
        local blendedLook = currentLook:Lerp(desiredLook, 0.35)
        if blendedLook.Magnitude > 0.001 then
            cam.CFrame = CFrame.lookAt(camPos, camPos + blendedLook.Unit)
        end
    end)
end

local LastShootTick = 0
local function FireAtLockedTargetInFOV(aimPart)
    if not aimPart then return end
    local gun = GetEquippedGun()
    if not gun then return end

    local mag, reserve = GetAmmoState(gun)
    if mag ~= nil and mag <= 0 then
        if Settings.AutoReload and (reserve == nil or reserve > 0) then
            TryAutoReloadWhenEmpty()
        end
        return
    end

    SoftAlignAimToTarget(aimPart)

    local now = tick()
    if now - LastShootTick < 0.16 then return end
    LastShootTick = now

    pcall(function()
        gun:Activate()
    end)
end

RunService.RenderStepped:Connect(function()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")

    local function updateBucket(list)
        for model, data in pairs(list) do
            local hum = model and model:FindFirstChildOfClass("Humanoid")
            local partValid = data.Part and data.Part:IsA("BasePart") and data.Part.Parent ~= nil
            if not model or not model.Parent or not partValid or (hum and hum.Health <= 0) then
                pcall(function()
                    if data.Highlight then data.Highlight:Destroy() end
                    if data.Billboard then data.Billboard:Destroy() end
                end)
                list[model] = nil
            else
                if root and Settings.ShowDistance then
                    local dist = math.floor((root.Position - data.Part.Position).Magnitude)
                    data.Label.Text = string.format("%s\n[%d m]", data.BaseName, dist)
                else
                    data.Label.Text = data.BaseName
                end
            end
        end
    end

    for _, animalList in pairs(ActiveESP.Animals) do
        updateBucket(animalList)
    end
    updateBucket(ActiveESP.SpawnHouse)
    updateBucket(ActiveESP.Ghost)
    updateBucket(ActiveESP.Treasure)

    if Settings.NoSanityDrain then ApplyNoSanityDrain() end
    if Settings.AutoChopTree or Settings.AutoMineRock then RunAutoGather() end
    if Settings.AutoReload then TryAutoReloadWhenEmpty() end

    if Settings.AutoShoot or Settings.AutoShootAnimal then
        if GetEquippedGun() ~= nil then
            local targetAimPart = nil

            if Settings.AutoShoot then
                local _, ghostOrZombiePart = FindGhostOrZombieInsideFOVAndRange()
                if ghostOrZombiePart then
                    targetAimPart = ghostOrZombiePart
                end
            end

            if not targetAimPart and Settings.AutoShootAnimal then
                local _, animalPart = FindSelectedESPAnimalInsideFOVAndRange()
                if animalPart then
                    targetAimPart = animalPart
                end
            end

            if targetAimPart then
                FireAtLockedTargetInFOV(targetAimPart)
            end
        end
    end
end)

task.spawn(function()
    while task.wait(1.5) do
        KeepMobileTouchControlsHealthy()
        if HasAnyAnimalSelected() or Settings.ESP_SpawnHouse or Settings.ESP_Ghost or Settings.ESP_Treasure or Settings.AutoShoot or Settings.AutoShootAnimal then
            ScanWorld()
        end
    end
end)

-- ==========================================
-- 6. CUSTOM WHITE-BORDERED GUI (SNOW HUB • MOBILE EDITION)
-- ==========================================
local function addCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = parent
    return c
end

local function addStroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(240, 240, 240)
    s.Thickness = thickness or 1.4
    s.Transparency = transparency or 0.1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.fromOffset(620, 415)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.fromScale(0.5, 0.5)
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 13)
MainFrame.BackgroundTransparency = 0.08
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.ZIndex = 2
MainFrame.Parent = ScreenGui
addCorner(MainFrame, 12)
addStroke(MainFrame, Color3.fromRGB(245, 245, 245), 1.8, 0.05)

local UIScaleObj = Instance.new("UIScale")
UIScaleObj.Parent = MainFrame

local function RefreshResponsiveScale()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(854, 480)
    local scaleX = (vp.X - 24) / 620
    local scaleY = (vp.Y - 24) / 415
    local targetScale = math.clamp(math.min(scaleX, scaleY, 1), 0.52, 1)
    UIScaleObj.Scale = targetScale
end

RefreshResponsiveScale()
do
    local cam = Workspace.CurrentCamera
    if cam then
        cam:GetPropertyChangedSignal("ViewportSize"):Connect(RefreshResponsiveScale)
    end
end

local SidebarWidth = 175
local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, SidebarWidth, 1, 0)
Sidebar.Position = UDim2.new(0, 0, 0, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(15, 15, 16)
Sidebar.BackgroundTransparency = 0.25
Sidebar.BorderSizePixel = 0
Sidebar.ZIndex = 3
Sidebar.Parent = MainFrame
addCorner(Sidebar, 12)

local VerticalDivider = Instance.new("Frame")
VerticalDivider.Size = UDim2.new(0, 1.5, 1, 0)
VerticalDivider.Position = UDim2.new(0, SidebarWidth, 0, 0)
VerticalDivider.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
VerticalDivider.BackgroundTransparency = 0.25
VerticalDivider.BorderSizePixel = 0
VerticalDivider.ZIndex = 4
VerticalDivider.Parent = MainFrame

local BrandFrame = Instance.new("Frame")
BrandFrame.Size = UDim2.new(1, -16, 0, 44)
BrandFrame.Position = UDim2.new(0, 8, 0, 8)
BrandFrame.BackgroundTransparency = 1
BrandFrame.Active = true
BrandFrame.ZIndex = 4
BrandFrame.Parent = Sidebar

local BrandBadge = Instance.new("Frame")
BrandBadge.Size = UDim2.fromOffset(32, 32)
BrandBadge.Position = UDim2.new(0, 2, 0.5, -16)
BrandBadge.BackgroundColor3 = Color3.fromRGB(24, 24, 26)
BrandBadge.ZIndex = 4
BrandBadge.Parent = BrandFrame
addCorner(BrandBadge, 8)
addStroke(BrandBadge, Color3.fromRGB(235, 235, 235), 1.2, 0.15)

local BrandIcon = Instance.new("TextLabel")
BrandIcon.Size = UDim2.fromScale(1, 1)
BrandIcon.BackgroundTransparency = 1
BrandIcon.Text = "❄"
BrandIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
BrandIcon.Font = Enum.Font.GothamBold
BrandIcon.TextSize = 15
BrandIcon.ZIndex = 5
BrandIcon.Parent = BrandBadge

local BrandTitle = Instance.new("TextLabel")
BrandTitle.Size = UDim2.new(1, -44, 1, 0)
BrandTitle.Position = UDim2.new(0, 42, 0, 0)
BrandTitle.BackgroundTransparency = 1
BrandTitle.Text = "SNOW HUB"
BrandTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
BrandTitle.TextXAlignment = Enum.TextXAlignment.Left
BrandTitle.Font = Enum.Font.GothamBold
BrandTitle.TextSize = 14
BrandTitle.ZIndex = 5
BrandTitle.Parent = BrandFrame

local SearchBoxFrame = Instance.new("Frame")
SearchBoxFrame.Size = UDim2.new(1, -20, 0, 30)
SearchBoxFrame.Position = UDim2.new(0, 10, 0, 56)
SearchBoxFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
SearchBoxFrame.ZIndex = 4
SearchBoxFrame.Parent = Sidebar
addCorner(SearchBoxFrame, 7)
addStroke(SearchBoxFrame, Color3.fromRGB(220, 220, 220), 1.1, 0.35)

local SearchInput = Instance.new("TextBox")
SearchInput.Size = UDim2.new(1, -16, 1, 0)
SearchInput.Position = UDim2.new(0, 8, 0, 0)
SearchInput.BackgroundTransparency = 1
SearchInput.PlaceholderText = "🔍  Search"
SearchInput.PlaceholderColor3 = Color3.fromRGB(165, 165, 170)
SearchInput.Text = ""
SearchInput.TextColor3 = Color3.fromRGB(255, 255, 255)
SearchInput.TextXAlignment = Enum.TextXAlignment.Left
SearchInput.Font = Enum.Font.Gotham
SearchInput.TextSize = 12
SearchInput.ClearTextOnFocus = false
SearchInput.ZIndex = 5
SearchInput.Parent = SearchBoxFrame

local NavContainer = Instance.new("Frame")
NavContainer.Size = UDim2.new(1, -16, 1, -154)
NavContainer.Position = UDim2.new(0, 8, 0, 96)
NavContainer.BackgroundTransparency = 1
NavContainer.ZIndex = 4
NavContainer.Parent = Sidebar

local NavLayout = Instance.new("UIListLayout")
NavLayout.Padding = UDim.new(0, 5)
NavLayout.SortOrder = Enum.SortOrder.LayoutOrder
NavLayout.Parent = NavContainer

local ProfileFrame = Instance.new("Frame")
ProfileFrame.Size = UDim2.new(1, -16, 0, 48)
ProfileFrame.Position = UDim2.new(0, 8, 1, -56)
ProfileFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 20)
ProfileFrame.ZIndex = 4
ProfileFrame.Parent = Sidebar
addCorner(ProfileFrame, 8)
addStroke(ProfileFrame, Color3.fromRGB(220, 220, 220), 1.1, 0.35)

local AvatarImg = Instance.new("ImageLabel")
AvatarImg.Size = UDim2.fromOffset(32, 32)
AvatarImg.Position = UDim2.new(0, 8, 0.5, -16)
AvatarImg.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
AvatarImg.Image = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
AvatarImg.ZIndex = 5
AvatarImg.Parent = ProfileFrame
addCorner(AvatarImg, 16)
addStroke(AvatarImg, Color3.fromRGB(255, 255, 255), 1, 0.2)

local ProfileName = Instance.new("TextLabel")
ProfileName.Size = UDim2.new(1, -48, 0, 18)
ProfileName.Position = UDim2.new(0, 46, 0, 6)
ProfileName.BackgroundTransparency = 1
ProfileName.Text = LocalPlayer.DisplayName
ProfileName.TextColor3 = Color3.fromRGB(255, 255, 255)
ProfileName.TextXAlignment = Enum.TextXAlignment.Left
ProfileName.Font = Enum.Font.GothamBold
ProfileName.TextSize = 12
ProfileName.TextTruncate = Enum.TextTruncate.AtEnd
ProfileName.ZIndex = 5
ProfileName.Parent = ProfileFrame

local ProfileSub = Instance.new("TextLabel")
ProfileSub.Size = UDim2.new(1, -48, 0, 16)
ProfileSub.Position = UDim2.new(0, 46, 0, 24)
ProfileSub.BackgroundTransparency = 1
ProfileSub.Text = "SNOW HUB • Mobile"
ProfileSub.TextColor3 = Color3.fromRGB(170, 170, 175)
ProfileSub.TextXAlignment = Enum.TextXAlignment.Left
ProfileSub.Font = Enum.Font.Gotham
ProfileSub.TextSize = 10
ProfileSub.ZIndex = 5
ProfileSub.Parent = ProfileFrame

local ContentArea = Instance.new("Frame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -SidebarWidth, 1, 0)
ContentArea.Position = UDim2.new(0, SidebarWidth, 0, 0)
ContentArea.BackgroundTransparency = 1
ContentArea.ZIndex = 3
ContentArea.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 46)
TopBar.Position = UDim2.new(0, 0, 0, 0)
TopBar.BackgroundTransparency = 1
TopBar.Active = true
TopBar.ZIndex = 4
TopBar.Parent = ContentArea

local TopDivider = Instance.new("Frame")
TopDivider.Size = UDim2.new(1, 0, 0, 1.2)
TopDivider.Position = UDim2.new(0, 0, 1, 0)
TopDivider.BackgroundColor3 = Color3.fromRGB(235, 235, 235)
TopDivider.BackgroundTransparency = 0.3
TopDivider.BorderSizePixel = 0
TopDivider.ZIndex = 4
TopDivider.Parent = TopBar

local PageTitleLabel = Instance.new("TextLabel")
PageTitleLabel.Size = UDim2.new(1, -120, 1, 0)
PageTitleLabel.Position = UDim2.new(0, 18, 0, 0)
PageTitleLabel.BackgroundTransparency = 1
PageTitleLabel.Text = "⚙  ทั่วไป"
PageTitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
PageTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
PageTitleLabel.Font = Enum.Font.GothamBold
PageTitleLabel.TextSize = 15
PageTitleLabel.ZIndex = 5
PageTitleLabel.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(30, 30)
MinBtn.Position = UDim2.new(1, -72, 0.5, -15)
MinBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 24)
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(240, 240, 240)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.ZIndex = 5
MinBtn.Parent = TopBar
addCorner(MinBtn, 6)
addStroke(MinBtn, Color3.fromRGB(220, 220, 220), 1, 0.35)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(30, 30)
CloseBtn.Position = UDim2.new(1, -36, 0.5, -15)
CloseBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 24)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(240, 240, 240)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.ZIndex = 5
CloseBtn.Parent = TopBar
addCorner(CloseBtn, 6)
addStroke(CloseBtn, Color3.fromRGB(220, 220, 220), 1, 0.35)

local ReopenBtn = Instance.new("TextButton")
ReopenBtn.Name = "ReopenHubButton"
ReopenBtn.Size = UDim2.fromOffset(132, 40)
ReopenBtn.Position = UDim2.new(0, 18, 0.5, -20)
ReopenBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 17)
ReopenBtn.Text = "❄  SNOW HUB"
ReopenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ReopenBtn.Font = Enum.Font.GothamBold
ReopenBtn.TextSize = 12
ReopenBtn.Visible = false
ReopenBtn.ZIndex = 10
ReopenBtn.Parent = ScreenGui
addCorner(ReopenBtn, 9)
addStroke(ReopenBtn, Color3.fromRGB(255, 255, 255), 1.6, 0.05)

MinBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    ReopenBtn.Visible = true
end)

CloseBtn.MouseButton1Click:Connect(function()
    Settings.AutoChopTree = false
    Settings.AutoMineRock = false
    Settings.NoSanityDrain = false
    Settings.NoFog = false
    Settings.Fullbright = false
    Settings.ESP_Ghost = false
    Settings.ESP_Treasure = false
    Settings.ESP_SpawnHouse = false
    Settings.AutoShoot = false
    Settings.AutoShootAnimal = false
    Settings.AutoReload = false
    Settings.ShowFOV = false
    RestoreFog()
    RestoreFullbright()
    ClearAnimalESP()
    ClearBucketESP("SpawnHouse")
    ClearBucketESP("Ghost")
    ClearBucketESP("Treasure")
    ScreenGui:Destroy()
end)

do
    local dragging = false
    local dragInput, dragStart, startPos

    local function beginDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end

    TopBar.InputBegan:Connect(beginDrag)
    BrandFrame.InputBegan:Connect(beginDrag)

    TopBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            local scale = math.max(UIScaleObj.Scale, 0.01)
            MainFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + (delta.X / scale),
                startPos.Y.Scale,
                startPos.Y.Offset + (delta.Y / scale)
            )
        end
    end)
end

do
    local btnDragging = false
    local movedDuringDrag = false
    local btnDragInput, btnDragStart, btnStartPos

    ReopenBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            btnDragging = true
            movedDuringDrag = false
            btnDragStart = input.Position
            btnStartPos = ReopenBtn.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    btnDragging = false
                end
            end)
        end
    end)

    ReopenBtn.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            btnDragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if btnDragging and input == btnDragInput then
            local delta = input.Position - btnDragStart
            if delta.Magnitude > 8 then movedDuringDrag = true end
            ReopenBtn.Position = UDim2.new(
                btnStartPos.X.Scale,
                btnStartPos.X.Offset + delta.X,
                btnStartPos.Y.Scale,
                btnStartPos.Y.Offset + delta.Y
            )
        end
    end)

    ReopenBtn.MouseButton1Click:Connect(function()
        if not movedDuringDrag then
            MainFrame.Visible = true
            ReopenBtn.Visible = false
        end
    end)
end

-- ==========================================
-- 7. TAB SYSTEM & PAGES BUILDER
-- ==========================================
local Pages = {}
local NavButtons = {}

local function createTab(name, iconText, order)
    local btn = Instance.new("TextButton")
    btn.Name = name .. "Nav"
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.LayoutOrder = order
    btn.BackgroundColor3 = Color3.fromRGB(24, 24, 26)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.ZIndex = 5
    btn.Parent = NavContainer
    addCorner(btn, 7)

    local btnStroke = addStroke(btn, Color3.fromRGB(235, 235, 235), 1, 1)

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 3, 0.58, 0)
    indicator.Position = UDim2.new(0, 4, 0.21, 0)
    indicator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    indicator.BackgroundTransparency = 1
    indicator.BorderSizePixel = 0
    indicator.ZIndex = 6
    indicator.Parent = btn
    addCorner(indicator, 2)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -18, 1, 0)
    label.Position = UDim2.new(0, 16, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = iconText .. "  " .. name
    label.TextColor3 = Color3.fromRGB(185, 185, 190)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.ZIndex = 6
    label.Parent = btn

    local page = Instance.new("ScrollingFrame")
    page.Name = name .. "Page"
    page.Size = UDim2.new(1, -28, 1, -60)
    page.Position = UDim2.new(0, 14, 0, 54)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = Color3.fromRGB(235, 235, 235)
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.ZIndex = 4
    page.Parent = ContentArea

    local pageLayout = Instance.new("UIListLayout")
    pageLayout.Padding = UDim.new(0, 10)
    pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pageLayout.Parent = page

    btn.MouseButton1Click:Connect(function()
        for tabName, p in pairs(Pages) do
            local active = (tabName == name)
            p.Visible = active
            NavButtons[tabName].Button.BackgroundTransparency = active and 0.15 or 1
            NavButtons[tabName].Stroke.Transparency = active and 0.35 or 1
            NavButtons[tabName].Indicator.BackgroundTransparency = active and 0 or 1
            NavButtons[tabName].Label.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(185, 185, 190)
            NavButtons[tabName].Label.Font = active and Enum.Font.GothamBold or Enum.Font.GothamMedium
        end
        PageTitleLabel.Text = iconText .. "  " .. name
    end)

    Pages[name] = page
    NavButtons[name] = {
        Button = btn,
        Stroke = btnStroke,
        Indicator = indicator,
        Label = label
    }
    return page
end

local function createCard(parent, title, order)
    local card = Instance.new("Frame")
    card.Name = title .. "Card"
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.LayoutOrder = order
    card.BackgroundColor3 = Color3.fromRGB(17, 17, 19)
    card.BackgroundTransparency = 0.12
    card.ZIndex = 5
    card.Parent = parent
    addCorner(card, 9)
    addStroke(card, Color3.fromRGB(235, 235, 235), 1.2, 0.25)

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 10)
    pad.PaddingBottom = UDim.new(0, 12)
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.Parent = card

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 8)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = card

    local header = Instance.new("TextLabel")
    header.Size = UDim2.new(1, 0, 0, 20)
    header.LayoutOrder = 0
    header.BackgroundTransparency = 1
    header.Text = title
    header.TextColor3 = Color3.fromRGB(255, 255, 255)
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.Font = Enum.Font.GothamBold
    header.TextSize = 13
    header.ZIndex = 6
    header.Parent = card

    return card
end

local function createToggle(parent, title, desc, defaultValue, order, onToggle)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 44)
    row.LayoutOrder = order
    row.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
    row.BackgroundTransparency = 0.08
    row.ZIndex = 6
    row.Parent = parent
    addCorner(row, 7)
    addStroke(row, Color3.fromRGB(215, 215, 220), 0.9, 0.55)

    local tLabel = Instance.new("TextLabel")
    tLabel.Size = UDim2.new(1, -74, 0, 18)
    tLabel.Position = UDim2.new(0, 10, 0, 4)
    tLabel.BackgroundTransparency = 1
    tLabel.Text = title
    tLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    tLabel.TextXAlignment = Enum.TextXAlignment.Left
    tLabel.Font = Enum.Font.GothamSemibold
    tLabel.TextSize = 12
    tLabel.ZIndex = 7
    tLabel.Parent = row

    local dLabel = Instance.new("TextLabel")
    dLabel.Size = UDim2.new(1, -74, 0, 16)
    dLabel.Position = UDim2.new(0, 10, 0, 23)
    dLabel.BackgroundTransparency = 1
    dLabel.Text = desc
    dLabel.TextColor3 = Color3.fromRGB(175, 175, 180)
    dLabel.TextXAlignment = Enum.TextXAlignment.Left
    dLabel.Font = Enum.Font.Gotham
    dLabel.TextSize = 10
    dLabel.ZIndex = 7
    dLabel.Parent = row

    local state = defaultValue or false

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.fromOffset(44, 22)
    pill.Position = UDim2.new(1, -54, 0.5, -11)
    pill.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(45, 45, 50)
    pill.Text = ""
    pill.AutoButtonColor = false
    pill.ZIndex = 7
    pill.Parent = row
    addCorner(pill, 11)
    addStroke(pill, Color3.fromRGB(240, 240, 240), 1, 0.25)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(16, 16)
    knob.Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = state and Color3.fromRGB(15, 15, 17) or Color3.fromRGB(235, 235, 235)
    knob.BorderSizePixel = 0
    knob.ZIndex = 8
    knob.Parent = pill
    addCorner(knob, 8)

    local function setState(newVal)
        state = newVal
        pill.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(45, 45, 50)
        knob.Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        knob.BackgroundColor3 = state and Color3.fromRGB(15, 15, 17) or Color3.fromRGB(235, 235, 235)
        if onToggle then onToggle(state) end
    end

    pill.MouseButton1Click:Connect(function() setState(not state) end)
    return row, setState
end

local function createSlider(parent, title, minVal, maxVal, defaultVal, suffix, order, onChange)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 56)
    row.LayoutOrder = order
    row.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
    row.BackgroundTransparency = 0.08
    row.ZIndex = 6
    row.Parent = parent
    addCorner(row, 7)
    addStroke(row, Color3.fromRGB(215, 215, 220), 0.9, 0.55)

    local tLabel = Instance.new("TextLabel")
    tLabel.Size = UDim2.new(1, -80, 0, 18)
    tLabel.Position = UDim2.new(0, 10, 0, 5)
    tLabel.BackgroundTransparency = 1
    tLabel.Text = title
    tLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    tLabel.TextXAlignment = Enum.TextXAlignment.Left
    tLabel.Font = Enum.Font.GothamSemibold
    tLabel.TextSize = 12
    tLabel.ZIndex = 7
    tLabel.Parent = row

    local vLabel = Instance.new("TextLabel")
    vLabel.Size = UDim2.new(0, 70, 0, 18)
    vLabel.Position = UDim2.new(1, -80, 0, 5)
    vLabel.BackgroundTransparency = 1
    vLabel.Text = tostring(defaultVal) .. (suffix or "")
    vLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    vLabel.TextXAlignment = Enum.TextXAlignment.Right
    vLabel.Font = Enum.Font.GothamBold
    vLabel.TextSize = 12
    vLabel.ZIndex = 7
    vLabel.Parent = row

    local track = Instance.new("TextButton")
    track.Size = UDim2.new(1, -20, 0, 12)
    track.Position = UDim2.new(0, 10, 0, 32)
    track.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
    track.Text = ""
    track.AutoButtonColor = false
    track.ZIndex = 7
    track.Parent = row
    addCorner(track, 6)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((defaultVal - minVal) / (maxVal - minVal), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    fill.BorderSizePixel = 0
    fill.ZIndex = 8
    fill.Parent = track
    addCorner(fill, 6)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(18, 18)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new((defaultVal - minVal) / (maxVal - minVal), 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.ZIndex = 9
    knob.Parent = track
    addCorner(knob, 9)
    addStroke(knob, Color3.fromRGB(15, 15, 17), 1.5, 0)

    local sliding = false

    local function updateFromX(inputX)
        local absPos = track.AbsolutePosition.X
        local absSize = math.max(track.AbsoluteSize.X, 1)
        local alpha = math.clamp((inputX - absPos) / absSize, 0, 1)
        local val = math.floor(minVal + alpha * (maxVal - minVal) + 0.5)

        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        vLabel.Text = tostring(val) .. (suffix or "")
        if onChange then onChange(val) end
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            updateFromX(input.Position.X)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromX(input.Position.X)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = false
        end
    end)

    return row
end

local function createAnimalSubMenu(parent, order)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 0)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.LayoutOrder = order
    container.BackgroundTransparency = 1
    container.ZIndex = 6
    container.Parent = parent

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = container

    local triggerBtn = Instance.new("TextButton")
    triggerBtn.Size = UDim2.new(1, 0, 0, 44)
    triggerBtn.LayoutOrder = 1
    triggerBtn.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
    triggerBtn.BackgroundTransparency = 0.08
    triggerBtn.Text = ""
    triggerBtn.AutoButtonColor = false
    triggerBtn.ZIndex = 6
    triggerBtn.Parent = container
    addCorner(triggerBtn, 7)
    addStroke(triggerBtn, Color3.fromRGB(230, 230, 235), 1.1, 0.35)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -90, 0, 18)
    titleLbl.Position = UDim2.new(0, 10, 0, 4)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = "เลือกสัตว์ที่ต้องการเปิด ESP (8 ชนิด)"
    titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Font = Enum.Font.GothamSemibold
    titleLbl.TextSize = 12
    titleLbl.ZIndex = 7
    titleLbl.Parent = triggerBtn

    local statusLbl = Instance.new("TextLabel")
    statusLbl.Size = UDim2.new(1, -90, 0, 16)
    statusLbl.Position = UDim2.new(0, 10, 0, 23)
    statusLbl.BackgroundTransparency = 1
    statusLbl.Text = "ไม่ได้เลือกสัตว์ (กดเพื่อเปิดเมนูย่อย)"
    statusLbl.TextColor3 = Color3.fromRGB(175, 175, 180)
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.Font = Enum.Font.Gotham
    statusLbl.TextSize = 10
    statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
    statusLbl.ZIndex = 7
    statusLbl.Parent = triggerBtn

    local arrowLbl = Instance.new("TextLabel")
    arrowLbl.Size = UDim2.fromOffset(24, 24)
    arrowLbl.Position = UDim2.new(1, -30, 0.5, -12)
    arrowLbl.BackgroundTransparency = 1
    arrowLbl.Text = "▾"
    arrowLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    arrowLbl.Font = Enum.Font.GothamBold
    arrowLbl.TextSize = 14
    arrowLbl.ZIndex = 7
    arrowLbl.Parent = triggerBtn

    local subPanel = Instance.new("Frame")
    subPanel.Size = UDim2.new(1, 0, 0, 0)
    subPanel.AutomaticSize = Enum.AutomaticSize.Y
    subPanel.LayoutOrder = 2
    subPanel.BackgroundColor3 = Color3.fromRGB(14, 14, 16)
    subPanel.BackgroundTransparency = 0.08
    subPanel.Visible = false
    subPanel.ZIndex = 6
    subPanel.Parent = container
    addCorner(subPanel, 7)
    addStroke(subPanel, Color3.fromRGB(235, 235, 235), 1.1, 0.3)

    local subPad = Instance.new("UIPadding")
    subPad.PaddingTop = UDim.new(0, 8)
    subPad.PaddingBottom = UDim.new(0, 8)
    subPad.PaddingLeft = UDim.new(0, 8)
    subPad.PaddingRight = UDim.new(0, 8)
    subPad.Parent = subPanel

    local subList = Instance.new("UIListLayout")
    subList.Padding = UDim.new(0, 5)
    subList.SortOrder = Enum.SortOrder.LayoutOrder
    subList.Parent = subPanel

    local function refreshSelectedSummary()
        local chosen = {}
        for _, key in ipairs(AnimalDisplayOrder) do
            if SelectedAnimals[key] then table.insert(chosen, key) end
        end
        statusLbl.Text = (#chosen == 0) and "ไม่ได้เลือกสัตว์ (กดเพื่อเปิดเมนูย่อย)" or ("กำลังเปิด: " .. table.concat(chosen, ", "))
    end

    for idx, animalKey in ipairs(AnimalDisplayOrder) do
        local animalInfo = AnimalRegistry[animalKey]

        local itemBtn = Instance.new("TextButton")
        itemBtn.Size = UDim2.new(1, 0, 0, 34)
        itemBtn.LayoutOrder = idx
        itemBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 25)
        itemBtn.Text = ""
        itemBtn.AutoButtonColor = false
        itemBtn.ZIndex = 7
        itemBtn.Parent = subPanel
        addCorner(itemBtn, 6)
        addStroke(itemBtn, Color3.fromRGB(210, 210, 215), 0.9, 0.55)

        local colorDot = Instance.new("Frame")
        colorDot.Size = UDim2.fromOffset(10, 10)
        colorDot.Position = UDim2.new(0, 10, 0.5, -5)
        colorDot.BackgroundColor3 = animalInfo.Color
        colorDot.BorderSizePixel = 0
        colorDot.ZIndex = 8
        colorDot.Parent = itemBtn
        addCorner(colorDot, 5)

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Size = UDim2.new(1, -60, 1, 0)
        nameLbl.Position = UDim2.new(0, 28, 0, 0)
        nameLbl.BackgroundTransparency = 1
        nameLbl.Text = animalInfo.Tag
        nameLbl.TextColor3 = Color3.fromRGB(240, 240, 245)
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left
        nameLbl.Font = Enum.Font.GothamMedium
        nameLbl.TextSize = 12
        nameLbl.ZIndex = 8
        nameLbl.Parent = itemBtn

        local checkBox = Instance.new("Frame")
        checkBox.Size = UDim2.fromOffset(18, 18)
        checkBox.Position = UDim2.new(1, -26, 0.5, -9)
        checkBox.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
        checkBox.ZIndex = 8
        checkBox.Parent = itemBtn
        addCorner(checkBox, 4)
        addStroke(checkBox, Color3.fromRGB(245, 245, 245), 1.1, 0.25)

        local checkMark = Instance.new("TextLabel")
        checkMark.Size = UDim2.fromScale(1, 1)
        checkMark.BackgroundTransparency = 1
        checkMark.Text = "✓"
        checkMark.TextColor3 = Color3.fromRGB(15, 15, 17)
        checkMark.Font = Enum.Font.GothamBold
        checkMark.TextSize = 11
        checkMark.Visible = false
        checkMark.ZIndex = 9
        checkMark.Parent = checkBox

        itemBtn.MouseButton1Click:Connect(function()
            local enabled = not (SelectedAnimals[animalKey] == true)
            SelectedAnimals[animalKey] = enabled or nil

            checkBox.BackgroundColor3 = enabled and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(30, 30, 34)
            checkMark.Visible = enabled
            itemBtn.BackgroundColor3 = enabled and Color3.fromRGB(32, 32, 36) or Color3.fromRGB(22, 22, 25)

            if enabled then
                ScanWorld()
            else
                TrackedAnimalsByKey[animalKey] = nil
                ClearAnimalESP(animalKey)
            end
            refreshSelectedSummary()
        end)
    end

    local expanded = false
    triggerBtn.MouseButton1Click:Connect(function()
        expanded = not expanded
        subPanel.Visible = expanded
        arrowLbl.Text = expanded and "▴" or "▾"
    end)
end

-- ==========================================
-- 8. POPULATE TABS
-- ==========================================
local GeneralPage = createTab("ทั่วไป", "⚙", 1)
local ESPPage = createTab("ESP", "👁", 2)
local PlayerPage = createTab("ผู้เล่น", "🧑", 3)

local CombatCard = createCard(GeneralPage, "ตัดไม้ ขุดหิน และระบบยิงปืนอัตโนมัติ", 1)

createToggle(CombatCard, "ตัดไม้ออโต้ (Auto Chop Tree)", "ถือมีดพร้าแล้วอยู่ใกล้ต้นไม้ ระบบจะตัดให้ออโต้แบบลื่นๆ", false, 1, function(state)
    Settings.AutoChopTree = state
    LastChopTick = 0
    if state then EnsureGatherCache() end
end)

createToggle(CombatCard, "ขุดหินออโต้ (Auto Mine Rock)", "ถือที่ขุดแล้วอยู่ใกล้หิน ระบบจะขุดให้ออโต้แบบลื่นๆ", false, 2, function(state)
    Settings.AutoMineRock = state
    LastMineTick = 0
    if state then EnsureGatherCache() end
end)

createToggle(CombatCard, "ยิงปืนออโต้ (Auto Shoot)", "ล็อกและยิงเฉพาะตอนถือปืน เมื่อซอมบี้/วิญญาณอยู่ในวง FOV", false, 3, function(state)
    Settings.AutoShoot = state
    LockedGhostOrZombieModel = nil
    LockedGhostOrZombieUntil = 0
    if state then ScanWorld() end
end)

createToggle(CombatCard, "ยิงสัตว์ออโต้ (Auto Shoot Animal)", "ล็อกยิงเฉพาะสัตว์ที่เปิด ESP ไว้และอยู่ในวง FOV เท่านั้น", false, 4, function(state)
    Settings.AutoShootAnimal = state
    LockedAnimalModel = nil
    LockedAnimalUntil = 0
    if state then ScanWorld() end
end)

createToggle(CombatCard, "รีกระสุนออโต้ (Auto Reload)", "กดปุ่ม RELOAD / รีโหลดอัตโนมัติเมื่อกระสุนในแม็กหมด (0)", false, 5, function(state)
    Settings.AutoReload = state
    LastReloadTick = 0
end)

createSlider(CombatCard, "ระยะยิงออโต้ (Auto Shoot Range)", 10, 300, Settings.ShootRange, " m", 6, function(val)
    Settings.ShootRange = val
end)

local FOVCard = createCard(GeneralPage, "ตั้งค่าวง FOV (FOV Settings)", 2)

createToggle(FOVCard, "แสดงวง FOV (Show FOV)", "แสดงเส้นวงกลม FOV กึ่งกลางหน้าจอ", false, 1, function(state)
    Settings.ShowFOV = state
    UpdateFOVCircleVisual()
end)

createSlider(FOVCard, "ความกว้างวง FOV (FOV Radius)", 40, 450, Settings.FOVRadius, " px", 2, function(val)
    Settings.FOVRadius = val
    UpdateFOVCircleVisual()
end)

local AnimalCard = createCard(ESPPage, "สัตว์ในแมพ (Animal ESP)", 1)
createAnimalSubMenu(AnimalCard, 1)

local LocationCard = createCard(ESPPage, "สมบัติ จุดเกิดและตัวช่วยแสดงผล", 2)
createToggle(LocationCard, "ESP สมบัติ (Treasure)", "มองเห็นสมบัติ หีบ และของมีค่าในแมพ กรอบสีทอง", false, 1, function(state)
    Settings.ESP_Treasure = state
    if state then ScanWorld() else ClearBucketESP("Treasure") end
end)

createToggle(LocationCard, "ESP วิญญาณ / ซอมบี้ (Ghost & Zombie)", "จับตัววิญญาณและซอมบี้จริง กรอบสีแดง (ไม่จับจุดแดงตามพุ่ม)", false, 2, function(state)
    Settings.ESP_Ghost = state
    if state then ScanWorld() else ClearBucketESP("Ghost") end
end)

createToggle(LocationCard, "ESP บ้านจุดเกิด (Spawn House)", "เปิด/ปิดการมองเห็นบ้านจุดเกิด / เซฟโซน", false, 3, function(state)
    Settings.ESP_SpawnHouse = state
    if state then ScanWorld() else ClearBucketESP("SpawnHouse") end
end)

createToggle(LocationCard, "แสดงระยะทาง (Show Distance)", "แสดงระยะห่างเป็นเมตรใต้ชื่อเป้าหมาย", true, 4, function(state)
    Settings.ShowDistance = state
end)

local VisualCard = createCard(PlayerPage, "สถานะผู้เล่นและการมองเห็น (Player & Visuals)", 1)

createToggle(VisualCard, "สติไม่ลด (No Sanity Drain)", "ล็อกค่า SANITY ไม่ให้ลดลงระหว่างเล่น", false, 1, function(state)
    Settings.NoSanityDrain = state
    if state then ApplyNoSanityDrain() end
end)

createToggle(VisualCard, "หมอก (No Fog)", "เปิดเพื่อปิดหมอกและเอฟเฟกต์ฟุ้งในฉาก / ปิดเพื่อคืนค่าเดิม", false, 2, function(state)
    Settings.NoFog = state
    if state then ApplyNoFog() else RestoreFog() end
end)

createToggle(VisualCard, "Fullbright (กลางคืนสว่าง)", "เพิ่มความสว่างให้ชัดเหมือนตอนเช้า คมชัดและไม่กระพริบ", false, 3, function(state)
    Settings.Fullbright = state
    if state then ApplyNightFullbright() else RestoreFullbright() end
end)

SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
    local q = SearchInput.Text:lower()
    for tabName, navData in pairs(NavButtons) do
        navData.Button.Visible = (q == "" or tabName:lower():find(q, 1, true) ~= nil)
    end
end)

NavButtons["ทั่วไป"].Button:MouseButton1Click()
KeepMobileTouchControlsHealthy()
