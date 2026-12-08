--[[
    SNOW HUB - Mobile Edition (Circle Reopen Button + Collapsible Language Switcher [TH/EN, Default TH] + Boosted Click Sound Feedback + No Auto Cook + Fixed BrandBadge)
]]

local function SafeCall(fn, ...)
    if type(fn) ~= "function" then return false, nil end
    return pcall(fn, ...)
end

local function SafeGetService(name)
    local ok, svc = SafeCall(function()
        return game:GetService(name)
    end)
    return ok and svc or nil
end

local Workspace = SafeGetService("Workspace") or workspace
local Players = SafeGetService("Players")
local RunService = SafeGetService("RunService")
local UserInputService = SafeGetService("UserInputService")
local Lighting = SafeGetService("Lighting")
local GuiService = SafeGetService("GuiService")
local ReplicatedStorage = SafeGetService("ReplicatedStorage")

local LocalPlayer = nil
if Players then
    local okLP, lp = SafeCall(function() return Players.LocalPlayer end)
    if okLP and lp then
        LocalPlayer = lp
    end
end

local function SafeGetEnv()
    local ok, env = SafeCall(function()
        local g = rawget(_G, "getgenv") or (type(getgenv) == "function" and getgenv or nil)
        if type(g) == "function" then
            return g()
        end
        return nil
    end)
    if ok and type(env) == "table" then
        return env
    end
    local fallback = rawget(_G, "SnowHubFallbackEnv")
    if type(fallback) ~= "table" then
        fallback = {}
        rawset(_G, "SnowHubFallbackEnv", fallback)
    end
    return fallback
end

local Env = SafeGetEnv()

local function NowClock()
    local ok, t = SafeCall(function()
        local tk = rawget(_G, "tick") or (type(tick) == "function" and tick or nil)
        if type(tk) == "function" then
            return tk()
        end
        return os.clock()
    end)
    if ok and type(t) == "number" then
        return t
    end
    return os.clock()
end

local function ResolveGuiParent()
    local ok, res = SafeCall(function()
        local gh = rawget(_G, "gethui") or (type(gethui) == "function" and gethui or nil)
        if type(gh) == "function" then
            local h = gh()
            if h then return h end
        end
        return nil
    end)
    if ok and res then return res end

    local okCore, coreGui = SafeCall(function() return game:GetService("CoreGui") end)
    if okCore and coreGui then
        local testOk = SafeCall(function()
            local f = Instance.new("Folder")
            f.Name = "SnowGuiTest"
            f.Parent = coreGui
            f:Destroy()
        end)
        if testOk then return coreGui end
    end

    if LocalPlayer then
        local okPg, pg = SafeCall(function()
            return LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
        end)
        if okPg and pg then return pg end
    end

    return coreGui or LocalPlayer
end

local function StartSnowHubMain()
    if not LocalPlayer and Players then
        SafeCall(function()
            local t0 = os.clock()
            while not Players.LocalPlayer and (os.clock() - t0) < 10 do
                task.wait(0.05)
            end
            LocalPlayer = Players.LocalPlayer
        end)
    end

    if not Env.ProtectedGui then
        Env.ProtectedGui = ResolveGuiParent()
    end

-- ==========================================
-- CLICK SOUND FEEDBACK (เสียงตอนกด + ตัวดันเสียง)
-- ==========================================
local ClickSoundConfig = {
    Enabled = true,
    SoundIds = {
        "rbxassetid://6895079853",
        "rbxassetid://12221967",
        "rbxassetid://6042053626"
    },
    Volume = 1.4,
    PlaybackSpeed = 1.05,
    Cooldown = 0.05
}

local LastClickSoundTick = 0
local ActiveClickIndex = 1
local ClickSoundInstance = nil

local function GetClickSoundParent()
    local ok, soundSvc = SafeCall(function()
        return game:GetService("SoundService")
    end)
    if ok and soundSvc then return soundSvc end
    return Env.ProtectedGui
end

local function EnsureClickSound()
    if ClickSoundInstance and ClickSoundInstance.Parent then
        return ClickSoundInstance
    end

    local ok, s = SafeCall(function()
        local sound = Instance.new("Sound")
        sound.Name = "SnowHubClickSfx"
        sound.SoundId = ClickSoundConfig.SoundIds[ActiveClickIndex] or "rbxassetid://12221967"
        sound.Volume = ClickSoundConfig.Volume
        sound.PlaybackSpeed = ClickSoundConfig.PlaybackSpeed
        sound.Looped = false
        sound.Parent = GetClickSoundParent()

        local boost = Instance.new("EqualizerSoundEffect")
        boost.Name = "SnowClickBoost"
        boost.LowGain = 2
        boost.MidGain = 4
        boost.HighGain = 6
        boost.Parent = sound

        return sound
    end)

    if ok and s then
        ClickSoundInstance = s
    end
    return ClickSoundInstance
end

local function PlayClickSound(customSpeed)
    if not ClickSoundConfig.Enabled then return end
    local now = NowClock()
    if now - LastClickSoundTick < ClickSoundConfig.Cooldown then return end
    LastClickSoundTick = now

    local s = EnsureClickSound()
    if not s then return end

    SafeCall(function()
        s.Volume = ClickSoundConfig.Volume
        s.PlaybackSpeed = customSpeed or ClickSoundConfig.PlaybackSpeed
        s.TimePosition = 0

        if not s.IsLoaded and ActiveClickIndex < #ClickSoundConfig.SoundIds then
            ActiveClickIndex += 1
            s.SoundId = ClickSoundConfig.SoundIds[ActiveClickIndex]
        end

        s:Play()
    end)
end

local function AttachClickSound(guiBtn, customSpeed)
    if not guiBtn then return end
    if guiBtn:IsA("GuiButton") then
        guiBtn.MouseButton1Click:Connect(function()
            PlayClickSound(customSpeed)
        end)
    elseif guiBtn:IsA("GuiObject") then
        guiBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                PlayClickSound(customSpeed)
            end
        end)
    end
end

SafeCall(function()
    task.spawn(function()
        task.wait(0.2)
        EnsureClickSound()
    end)
end)

local CurrentLang = "TH"

local LangData = {
    TH = {
        SearchPlaceholder = "🔍  ค้นหา",
        ProfileSub = "SNOW HUB • มือถือ",
        TabGeneral = "ทั่วไป",
        TabESP = "ESP",
        TabPlayer = "ผู้เล่น",
        TabSettings = "ตั้งค่า",

        CombatCard = "ตัดไม้ ขุดหิน และยิงออโต้",
        ChopTitle = "ตัดไม้ออโต้ (Auto Chop Tree)",
        ChopDesc = "ถือมีดพร้าแล้วอยู่ใกล้ต้นไม้ ระบบจะตัดให้ออโต้แบบลื่นๆ",
        MineTitle = "ขุดหินออโต้ (Auto Mine Rock)",
        MineDesc = "ถือที่ขุดแล้วอยู่ใกล้หิน ระบบจะขุดให้ออโต้แบบลื่นๆ",
        ShootTitle = "ยิงออโต้ (Auto Shoot)",
        ShootDesc = "ล็อกและยิงเมื่อไม่มีสิ่งกีดขวางบัง (เปิด FOV จะยิงเฉพาะในวง)",
        GhostShootTitle = "ยิงวิญญาณ / ซอมบี้",
        ModePrefix = "โหมด: ",
        ClosestLabel = "ยิงตัวใกล้สุด",
        ClosestDesc = "ล็อกวิญญาณ/ซอมบี้ที่อยู่ใกล้ตัวที่สุด",
        LowestHPLabel = "ยิงตัวเลือดน้อยสุด",
        LowestHPDesc = "ล็อกวิญญาณ/ซอมบี้ที่มีพลังชีวิตน้อยที่สุด",
        ShootAnimalTitle = "ยิงสัตว์ที่เปิด ESP ไว้",
        ShootAnimalDesc = "ล็อกและยิงเฉพาะสัตว์ที่เปิด ESP อยู่และไม่ถูกบัง",
        ShootRangeTitle = "ระยะยิง (Shoot Range)",

        FOVCard = "ตั้งค่าวง FOV (FOV Settings)",
        ShowFOVTitle = "แสดงวง FOV (Show FOV)",
        ShowFOVDesc = "เปิดเพื่อยิงเฉพาะในวง FOV / ปิดเพื่อยิงตามระยะที่ตั้งไว้",
        FOVRadiusTitle = "ความกว้างวง FOV (FOV Radius)",

        AnimalCard = "สัตว์ในแมพ (Animal ESP)",
        AnimalMenuTitle = "เลือกสัตว์ที่ต้องการเปิด ESP (8 ชนิด)",
        AnimalNone = "ไม่ได้เลือกสัตว์ (กดเพื่อเปิดเมนูย่อย)",
        AnimalActivePrefix = "กำลังเปิด: ",

        LocationCard = "สมบัติ จุดเกิดและตัวช่วยแสดงผล",
        TreasureTitle = "ESP สมบัติ (Treasure)",
        TreasureDesc = "มองเห็นสมบัติ หีบ และของมีค่าในแมพ กรอบสีทอง",
        GhostESPTitle = "ESP วิญญาณ / ซอมบี้",
        GhostESPDesc = "จับตัววิญญาณและซอมบี้จริง กรอบสีแดง (ไม่จับจุดแดงตามพุ่ม)",
        SpawnTitle = "ESP บ้านจุดเกิด (Spawn House)",
        SpawnDesc = "เปิด/ปิดการมองเห็นบ้านจุดเกิด / เซฟโซน",
        DistTitle = "แสดงระยะทาง (Show Distance)",
        DistDesc = "แสดงระยะห่างเป็นเมตรใต้ชื่อเป้าหมาย",

        VisualCard = "สถานะผู้เล่นและการมองเห็น (Player & Visuals)",
        SanityTitle = "สติไม่ลด (No Sanity Drain)",
        SanityDesc = "ล็อกค่า SANITY ไม่ให้ลดลงระหว่างเล่น",
        StaminaTitle = "สเตมิน่าไม่ลด (No Stamina Drain)",
        StaminaDesc = "วิ่งได้ไม่จำกัด ไม่ให้ค่าแรงวิ่งลดลง",
        DumpTitle = "เก็บข้อมูลสติ/สเตมิน่า (Dump)",
        DumpDesc = "กดแล้วคัดลอกข้อมูลไว้ในคลิปบอร์ด ส่งให้ผู้ช่วยดู",
        NoFogTitle = "หมอก (No Fog)",
        NoFogDesc = "เปิดเพื่อปิดหมอกและเอฟเฟกต์ฟุ้งในฉาก / ปิดเพื่อคืนค่าเดิม",
        FullbrightTitle = "Fullbright (กลางคืนสว่าง)",
        FullbrightDesc = "เพิ่มความสว่างให้ชัดเหมือนตอนเช้า คมชัดและไม่กระพริบ",

        LangCard = "ตั้งค่าภาษา (Language)",
        LangMenuTitle = "เปลี่ยนภาษา (Change Language)",
        LangSubPrefix = "ภาษาปัจจุบัน: ",
        THOptionTitle = "ไทย (Thai)",
        THOptionDesc = "แสดงเมนูและข้อความทั้งหมดเป็นภาษาไทย",
        ENOptionTitle = "อังกฤษ (English)",
        ENOptionDesc = "Switch menu and interface text to English"
    },
    EN = {
        SearchPlaceholder = "🔍  Search",
        ProfileSub = "SNOW HUB • MOBILE",
        TabGeneral = "General",
        TabESP = "ESP",
        TabPlayer = "Player",
        TabSettings = "Settings",

        CombatCard = "Auto Chop, Mine & Auto Shoot",
        ChopTitle = "Auto Chop Tree",
        ChopDesc = "Hold a machete near trees to chop automatically",
        MineTitle = "Auto Mine Rock",
        MineDesc = "Hold a pickaxe near rocks to mine automatically",
        ShootTitle = "Auto Shoot",
        ShootDesc = "Locks and fires when line of sight is clear (FOV filters inside circle)",
        GhostShootTitle = "Auto Shoot Ghost / Zombie",
        ModePrefix = "Mode: ",
        ClosestLabel = "Closest Target",
        ClosestDesc = "Prioritize the nearest ghost or zombie",
        LowestHPLabel = "Lowest HP Target",
        LowestHPDesc = "Prioritize the ghost or zombie with the lowest health",
        ShootAnimalTitle = "Shoot ESP Animals",
        ShootAnimalDesc = "Locks and shoots only animals with ESP enabled & unobstructed",
        ShootRangeTitle = "Shoot Range",

        FOVCard = "FOV Settings",
        ShowFOVTitle = "Show FOV",
        ShowFOVDesc = "ON: shoot inside FOV circle / OFF: shoot within range",
        FOVRadiusTitle = "FOV Radius",

        AnimalCard = "Animal ESP",
        AnimalMenuTitle = "Select Animals for ESP (8 Types)",
        AnimalNone = "None selected (Tap to expand)",
        AnimalActivePrefix = "Active: ",

        LocationCard = "Treasure, Spawn & Display",
        TreasureTitle = "Treasure ESP",
        TreasureDesc = "Highlight chests, loot, and valuables in gold",
        GhostESPTitle = "Ghost / Zombie ESP",
        GhostESPDesc = "Highlight real ghosts and zombies in red",
        SpawnTitle = "Spawn House ESP",
        SpawnDesc = "Toggle visibility of spawn / safe house",
        DistTitle = "Show Distance",
        DistDesc = "Show distance in meters below target tags",

        VisualCard = "Player & Visuals",
        SanityTitle = "No Sanity Drain",
        SanityDesc = "Keep SANITY locked while playing",
        StaminaTitle = "No Stamina Drain",
        StaminaDesc = "Sprint without losing stamina",
        DumpTitle = "Dump sanity/stamina info",
        DumpDesc = "Copies debug info to clipboard to send for help",
        NoFogTitle = "No Fog",
        NoFogDesc = "Remove fog and haze / restore original lighting",
        FullbrightTitle = "Fullbright",
        FullbrightDesc = "Brighten dark areas cleanly without flickering",

        LangCard = "Language",
        LangMenuTitle = "Change Language",
        LangSubPrefix = "Current: ",
        THOptionTitle = "ไทย (Thai)",
        THOptionDesc = "Display menus and labels in Thai",
        ENOptionTitle = "อังกฤษ (English)",
        ENOptionDesc = "Display menus and labels in English"
    }
}

local function L(key)
    local dict = LangData[CurrentLang] or LangData.TH
    return dict[key] or LangData.TH[key] or key
end

local UILocalizers = {}
local function RegisterLocalizer(fn)
    table.insert(UILocalizers, fn)
    SafeCall(fn)
end

local function ApplyLanguage(langCode)
    if langCode ~= "TH" and langCode ~= "EN" then return end
    CurrentLang = langCode
    for _, fn in ipairs(UILocalizers) do
        SafeCall(fn)
    end
end

local AnimalRegistry = {
    ["หมูป่า"] = {
        Keywords = {"boar", "pig", "wildboar", "หมูป่า"},
        Color = Color3.fromRGB(255, 120, 80),
        TagTH = "🐗 หมูป่า",
        TagEN = "🐗 Boar"
    },
    ["กวาง"] = {
        Keywords = {"deer", "stag", "doe", "fawn", "กวาง"},
        Color = Color3.fromRGB(120, 220, 120),
        TagTH = "🦌 กวาง",
        TagEN = "🦌 Deer"
    },
    ["กระต่าย"] = {
        Keywords = {"rabbit", "bunny", "hare", "กระต่าย"},
        Color = Color3.fromRGB(245, 225, 180),
        TagTH = "🐇 กระต่าย",
        TagEN = "🐇 Rabbit"
    },
    ["นกฮูก"] = {
        Keywords = {"owl", "นกฮูก"},
        Color = Color3.fromRGB(190, 155, 110),
        TagTH = "🦉 นกฮูก",
        TagEN = "🦉 Owl"
    },
    ["นกยูง"] = {
        Keywords = {"peacock", "peafowl", "นกยูง"},
        Color = Color3.fromRGB(60, 195, 225),
        TagTH = "🦚 นกยูง",
        TagEN = "🦚 Peacock"
    },
    ["นกอินทรี"] = {
        Keywords = {"eagle", "hawk", "falcon", "นกอินทรี"},
        Color = Color3.fromRGB(165, 105, 65),
        TagTH = "🦅 นกอินทรี",
        TagEN = "🦅 Eagle"
    },
    ["เสือ"] = {
        Keywords = {"tiger", "leopard", "jaguar", "panther", "เสือ"},
        Color = Color3.fromRGB(255, 155, 45),
        TagTH = "🐅 เสือ",
        TagEN = "🐅 Tiger"
    },
    ["ไก่ตัวผู้"] = {
        Keywords = {"rooster", "cock", "ไก่ตัวผู้", "ไก่แจ้"},
        Color = Color3.fromRGB(255, 85, 85),
        TagTH = "🐓 ไก่ตัวผู้",
        TagEN = "🐓 Rooster"
    }
}

local function GetAnimalTag(animalKey)
    local info = AnimalRegistry[animalKey]
    if not info then return animalKey end
    return (CurrentLang == "EN" and info.TagEN) or info.TagTH
end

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
    "zombie", "zombies", "undead", "walker", "infected", "ghoul",
    "วิญญาณ", "วิญญาน", "ผี", "พราย", "ซอมบี้", "ซอมบี"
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
local TreasureColor = Color3.fromRGB(255, 210, 65)

local SelectedAnimals = {}
local Settings = {
    AutoChopTree = false,
    AutoMineRock = false,
    GatherRange = 18,
    AutoShoot = false,
    AutoShootGhostZombie = true,
    GhostShootPriority = "Closest",
    AutoShootAnimal = true,
    ShootRange = 65,
    ShowFOV = false,
    FOVRadius = 40,
    ESP_SpawnHouse = false,
    ESP_Ghost = false,
    ESP_Treasure = false,
    ShowDistance = true,
    NoSanityDrain = false,
    NoStaminaDrain = false,
    NoFog = false,
    Fullbright = false,
    ShowAnimeBg = true,
    BgTintAlpha = 0.58
}

local ActiveESP = {
    Animals = {},
    SpawnHouse = {},
    Ghost = {},
    Treasure = {}
}

local TrackedGhostsOnly = {}
local TrackedAnimalsByKey = {}
local CachedTrees = {}
local CachedRocks = {}
local GatherCacheReady = false

local function IsCustomHubGui(obj)
    if not obj then return false end
    if obj.Name == "SnowHubWhiteBorderGui" or obj.Name == "ReopenHubButton" then
        return true
    end
    return obj:FindFirstAncestor("SnowHubWhiteBorderGui") ~= nil
end

local function KeepMobileTouchControlsHealthy()
    local playerGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then return end

    SafeCall(function()
        for _, guiName in ipairs({"TouchGui", "TouchControlGui"}) do
            local touchGui = playerGui:FindFirstChild(guiName)
            if touchGui and touchGui:IsA("ScreenGui") then
                if not touchGui.Enabled then
                    touchGui.Enabled = true
                end
                for _, desc in ipairs(touchGui:GetDescendants()) do
                    if desc:IsA("GuiObject") and not desc.Visible then
                        local n = desc.Name:lower()
                        if n:find("jump") or n:find("thumbstick") or n:find("move") or n:find("control") or n:find("button") then
                            desc.Visible = true
                        end
                    end
                end
            end
        end
    end)
end

local TouchGuiPlayerGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
if TouchGuiPlayerGui then
    TouchGuiPlayerGui.ChildAdded:Connect(function(child)
        if child.Name == "TouchGui" or child.Name == "TouchControlGui" then
            SafeCall(function()
                task.defer(KeepMobileTouchControlsHealthy)
                task.delay(0.15, KeepMobileTouchControlsHealthy)
            end)
        end
    end)
end

-- ==========================================
-- SANITY LOCK SYSTEM
-- ==========================================
local MaxStatByHolder = {}
local HookedSanityObjects = {}
local LastStatRemoteTick = 0

local SanityValueCache = {}
local SanityDrainValueCache = {}
local SanityAttrCache = {}
local SanityDrainAttrCache = {}

local function IsSanityName(name)
    if type(name) ~= "string" then return false end
    local lower = name:lower()
    return lower:find("sanity", 1, true) ~= nil
        or lower:find("sane", 1, true) ~= nil
        or lower:find("mental", 1, true) ~= nil
        or lower:find("สติ", 1, true) ~= nil
end

local function ClassifySanityName(name)
    local lower = tostring(name):lower()
    if lower:find("max", 1, true) or lower:find("limit", 1, true) then return "max" end
    if lower:find("drain", 1, true) or lower:find("decay", 1, true) or lower:find("loss", 1, true)
        or lower:find("lose", 1, true) or lower:find("damage", 1, true) then
        return "drain"
    end
    if lower:find("rate", 1, true) or lower:find("speed", 1, true) or lower:find("mult", 1, true)
        or lower:find("regen", 1, true) or lower:find("gain", 1, true) or lower:find("recover", 1, true) then
        return "ignore"
    end
    return "stat"
end

local function GuessMax(current, isInt)
    current = tonumber(current) or 100
    if isInt then return math.max(current, 100) end
    if current > 1 then return math.max(current, 100) end
    return 1
end

local function FindSiblingMax(valObj)
    local parent = valObj.Parent
    if not parent then return nil end
    for _, sib in ipairs(parent:GetChildren()) do
        if sib ~= valObj and (sib:IsA("NumberValue") or sib:IsA("IntValue")) and IsSanityName(sib.Name)
            and ClassifySanityName(sib.Name) == "max" and tonumber(sib.Value) and sib.Value > 0 then
            return sib.Value
        end
    end
    return nil
end

local function RegisterSanityValue(valObj)
    if not valObj or not valObj.Parent then return end
    if not (valObj:IsA("IntValue") or valObj:IsA("NumberValue")) then return end
    if SanityValueCache[valObj] or SanityDrainValueCache[valObj] then return end

    local kind = ClassifySanityName(valObj.Name)
    if kind == "drain" then
        SanityDrainValueCache[valObj] = true
        SafeCall(function() valObj.Value = 0 end)
        SafeCall(function()
            valObj:GetPropertyChangedSignal("Value"):Connect(function()
                if Settings.NoSanityDrain and valObj.Value ~= 0 then
                    SafeCall(function() valObj.Value = 0 end)
                end
            end)
        end)
    elseif kind == "stat" then
        local maxv = FindSiblingMax(valObj) or GuessMax(valObj.Value, valObj:IsA("IntValue"))
        SanityValueCache[valObj] = maxv
        MaxStatByHolder["Sanity_" .. tostring(valObj:GetDebugId())] = maxv
        if valObj.Value < maxv then
            SafeCall(function() valObj.Value = maxv end)
        end
        if not HookedSanityObjects[valObj] then
            HookedSanityObjects[valObj] = true
            SafeCall(function()
                valObj:GetPropertyChangedSignal("Value"):Connect(function()
                    if Settings.NoSanityDrain and valObj.Parent then
                        local m = SanityValueCache[valObj]
                        if m and tonumber(valObj.Value) and valObj.Value < m then
                            SafeCall(function() valObj.Value = m end)
                        end
                    end
                end)
            end)
        end
    end
end

local function RegisterSanityAttributes(inst)
    if not inst then return end
    SafeCall(function()
        local attrs = inst:GetAttributes()
        local maxCandidate = nil
        for attrName, attrVal in pairs(attrs) do
            if IsSanityName(attrName) and typeof(attrVal) == "number"
                and ClassifySanityName(attrName) == "max" and attrVal > 0 then
                maxCandidate = attrVal
            end
        end

        for attrName, attrVal in pairs(attrs) do
            if IsSanityName(attrName) and typeof(attrVal) == "number" then
                local kind = ClassifySanityName(attrName)
                if kind == "drain" then
                    SanityDrainAttrCache[inst] = SanityDrainAttrCache[inst] or {}
                    if not SanityDrainAttrCache[inst][attrName] then
                        SanityDrainAttrCache[inst][attrName] = true
                        inst:SetAttribute(attrName, 0)
                        inst:GetAttributeChangedSignal(attrName):Connect(function()
                            if Settings.NoSanityDrain and inst:GetAttribute(attrName) ~= 0 then
                                SafeCall(function() inst:SetAttribute(attrName, 0) end)
                            end
                        end)
                    end
                elseif kind == "stat" then
                    SanityAttrCache[inst] = SanityAttrCache[inst] or {}
                    if not SanityAttrCache[inst][attrName] then
                        local maxv = maxCandidate or GuessMax(attrVal, attrVal % 1 == 0)
                        SanityAttrCache[inst][attrName] = maxv
                        if attrVal < maxv then
                            inst:SetAttribute(attrName, maxv)
                        end
                        inst:GetAttributeChangedSignal(attrName):Connect(function()
                            if not Settings.NoSanityDrain then return end
                            local rec = SanityAttrCache[inst]
                            local m = rec and rec[attrName]
                            local v = inst:GetAttribute(attrName)
                            if m and typeof(v) == "number" and v < m then
                                SafeCall(function() inst:SetAttribute(attrName, m) end)
                            end
                        end)
                    end
                end
            end
        end
    end)
end

local function EnforceSanityCache()
    for obj, maxv in pairs(SanityValueCache) do
        if obj.Parent then
            local ok, v = SafeCall(function() return obj.Value end)
            if ok and tonumber(v) then
                if v > maxv then
                    SanityValueCache[obj] = v
                elseif v < maxv then
                    SafeCall(function() obj.Value = maxv end)
                end
            end
        else
            SanityValueCache[obj] = nil
        end
    end

    for obj in pairs(SanityDrainValueCache) do
        if obj.Parent then
            SafeCall(function()
                if obj.Value ~= 0 then obj.Value = 0 end
            end)
        else
            SanityDrainValueCache[obj] = nil
        end
    end

    for inst, attrs in pairs(SanityAttrCache) do
        if inst.Parent then
            for name, maxv in pairs(attrs) do
                local v = inst:GetAttribute(name)
                if typeof(v) == "number" then
                    if v > maxv then
                        attrs[name] = v
                    elseif v < maxv then
                        SafeCall(function() inst:SetAttribute(name, maxv) end)
                    end
                end
            end
        else
            SanityAttrCache[inst] = nil
        end
    end

    for inst, attrs in pairs(SanityDrainAttrCache) do
        if inst.Parent then
            for name in pairs(attrs) do
                if inst:GetAttribute(name) ~= 0 then
                    SafeCall(function() inst:SetAttribute(name, 0) end)
                end
            end
        else
            SanityDrainAttrCache[inst] = nil
        end
    end
end

local function LockStatGuiBars()
    local playerGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then return end

    SafeCall(function()
        for _, obj in ipairs(playerGui:GetDescendants()) do
            if IsSanityName(obj.Name)
                and not obj:FindFirstAncestor("TouchGui")
                and not obj:FindFirstAncestor("TouchControlGui")
                and not IsCustomHubGui(obj) then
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
    local now = NowClock()
    if now - LastStatRemoteTick < 0.45 then return end
    LastStatRemoteTick = now

    for _, rootObj in ipairs({LocalPlayer and LocalPlayer.Character, LocalPlayer, ReplicatedStorage}) do
        if rootObj then
            SafeCall(function()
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

-- ==========================================
-- GC SCAN: ล็อกค่าที่เก็บในตัวแปรของสคริปต์เกม (ถ้า executor รองรับ getgc)
-- ==========================================
local GcKeyList = {
    {"Sanity", "stat", "sanity"}, {"sanity", "stat", "sanity"},
    {"CurrentSanity", "stat", "sanity"}, {"currentSanity", "stat", "sanity"},
    {"SanityDrain", "drain", "sanity"}, {"sanityDrain", "drain", "sanity"},
    {"SanityDrainRate", "drain", "sanity"}, {"sanityDrainRate", "drain", "sanity"},
    {"Stamina", "stat", "stamina"}, {"stamina", "stat", "stamina"},
    {"CurrentStamina", "stat", "stamina"}, {"currentStamina", "stat", "stamina"},
    {"StaminaDrain", "drain", "stamina"}, {"staminaDrain", "drain", "stamina"},
    {"StaminaDrainRate", "drain", "stamina"}, {"staminaDrainRate", "drain", "stamina"},
    {"SprintDrain", "drain", "stamina"}, {"sprintDrain", "drain", "stamina"}
}
local GcMaxKeys = {
    sanity = {"MaxSanity", "maxSanity"},
    stamina = {"MaxStamina", "maxStamina"}
}
local GcHits = {}
local GcSeen = {}
local LastGcScan = 0

local function GcGroupEnabled(group)
    if group == "sanity" then return Settings.NoSanityDrain end
    return Settings.NoStaminaDrain
end

local function EnforceGcHits()
    for i = #GcHits, 1, -1 do
        local hit = GcHits[i]
        if GcGroupEnabled(hit.group) then
            local ok, v = SafeCall(rawget, hit.t, hit.key)
            if ok and type(v) == "number" then
                if hit.kind == "drain" then
                    if v ~= 0 then SafeCall(rawset, hit.t, hit.key, 0) end
                else
                    if v > hit.max then
                        hit.max = v
                    elseif v < hit.max then
                        SafeCall(rawset, hit.t, hit.key, hit.max)
                    end
                end
            end
        end
    end
end

local function ScanGcStats()
    local gcFn = rawget(_G, "getgc") or (type(getgc) == "function" and getgc or nil)
    if type(gcFn) ~= "function" then return end
    if not (Settings.NoSanityDrain or Settings.NoStaminaDrain) then return end
    local now = NowClock()
    if now - LastGcScan < 2 then return end
    LastGcScan = now
    if #GcHits > 400 then return end

    SafeCall(function()
        local okGc, gcList = SafeCall(gcFn, true)
        if not okGc or type(gcList) ~= "table" then return end
        for _, t in ipairs(gcList) do
            if type(t) == "table" then
                for _, entry in ipairs(GcKeyList) do
                    local key, kind, group = entry[1], entry[2], entry[3]
                    if GcGroupEnabled(group) then
                        local okV, v = SafeCall(rawget, t, key)
                        if okV and type(v) == "number" and not (GcSeen[t] and GcSeen[t][key]) then
                            local maxv = nil
                            if kind == "stat" then
                                for _, mk in ipairs(GcMaxKeys[group]) do
                                    local okM, m = SafeCall(rawget, t, mk)
                                    if okM and type(m) == "number" and m > 0 then maxv = m break end
                                end
                                maxv = maxv or ((v > 1) and math.max(v, 100) or 1)
                            end
                            GcSeen[t] = GcSeen[t] or {}
                            GcSeen[t][key] = true
                            table.insert(GcHits, {t = t, key = key, kind = kind, group = group, max = maxv})
                            if #GcHits > 400 then return end
                        end
                    end
                end
            end
        end
    end)
end

local LastSanityApply = 0
local LastSanityRepScan = 0

local function ScanSanityTargets(scanReplicated)
    local function scanRoot(rootObj)
        if not rootObj then return end
        RegisterSanityAttributes(rootObj)
        for _, desc in ipairs(rootObj:GetDescendants()) do
            if IsSanityName(desc.Name) then
                if desc:IsA("IntValue") or desc:IsA("NumberValue") then
                    RegisterSanityValue(desc)
                elseif desc:IsA("StringValue") then
                    local curStr, maxStr = tostring(desc.Value):match("^%s*(%d+)%s*/%s*(%d+)%s*$")
                    if curStr and maxStr and tonumber(curStr) < tonumber(maxStr) then
                        SafeCall(function() desc.Value = maxStr .. "/" .. maxStr end)
                    end
                end
                RegisterSanityAttributes(desc)
            elseif desc:IsA("Humanoid") then
                RegisterSanityAttributes(desc)
            end
        end
    end

    scanRoot(LocalPlayer)
    scanRoot(LocalPlayer and LocalPlayer.Character)
    if scanReplicated and ReplicatedStorage then
        SafeCall(function() scanRoot(ReplicatedStorage) end)
    end
end

local function ApplyNoSanityDrain()
    if not Settings.NoSanityDrain then return end

    EnforceSanityCache()
    EnforceGcHits()

    local nowApply = NowClock()
    if nowApply - LastSanityApply < 0.5 then return end
    LastSanityApply = nowApply

    local scanRep = (nowApply - LastSanityRepScan) >= 2
    if scanRep then LastSanityRepScan = nowApply end

    SafeCall(ScanSanityTargets, scanRep)
    ScanGcStats()
    EnforceSanityCache()
    LockStatGuiBars()
    TrySanityRemotes()
end

-- ==========================================
-- STAMINA LOCK SYSTEM (สเตมิน่าไม่ลดตอนวิ่ง)
-- ==========================================
local function IsStaminaName(name)
    if type(name) ~= "string" then return false end
    local lower = name:lower()
    return lower:find("stamina", 1, true) ~= nil
        or lower:find("stemina", 1, true) ~= nil
        or lower:find("endurance", 1, true) ~= nil
        or lower:find("sprint", 1, true) ~= nil
        or lower:find("energy", 1, true) ~= nil
        or lower:find("วิ่ง", 1, true) ~= nil
        or lower:find("พลังงาน", 1, true) ~= nil
        or lower:find("สเตมิน่า", 1, true) ~= nil
end

local function IsStaminaBarName(name)
    if type(name) ~= "string" then return false end
    local lower = name:lower()
    return lower:find("stamina", 1, true) ~= nil
        or lower:find("stemina", 1, true) ~= nil
        or lower:find("สเตมิน่า", 1, true) ~= nil
end

local function ClassifyStaminaName(name)
    if tostring(name):lower():find("cost", 1, true) then return "drain" end
    return ClassifySanityName(name)
end

local StaminaValueCache = {}
local StaminaDrainValueCache = {}
local StaminaAttrCache = {}
local StaminaDrainAttrCache = {}
local StaminaHooked = {}
local LastStaminaApply = 0
local LastStaminaRepScan = 0

local function FindStaminaSiblingMax(valObj)
    local parent = valObj.Parent
    if not parent then return nil end
    for _, sib in ipairs(parent:GetChildren()) do
        if sib ~= valObj and (sib:IsA("NumberValue") or sib:IsA("IntValue")) and IsStaminaName(sib.Name)
            and ClassifyStaminaName(sib.Name) == "max" and tonumber(sib.Value) and sib.Value > 0 then
            return sib.Value
        end
    end
    return nil
end

local function RegisterStaminaValue(valObj)
    if not valObj or not valObj.Parent then return end
    if not (valObj:IsA("IntValue") or valObj:IsA("NumberValue")) then return end
    if StaminaValueCache[valObj] or StaminaDrainValueCache[valObj] then return end

    local kind = ClassifyStaminaName(valObj.Name)
    if kind == "drain" then
        StaminaDrainValueCache[valObj] = true
        SafeCall(function() valObj.Value = 0 end)
        SafeCall(function()
            valObj:GetPropertyChangedSignal("Value"):Connect(function()
                if Settings.NoStaminaDrain and valObj.Value ~= 0 then
                    SafeCall(function() valObj.Value = 0 end)
                end
            end)
        end)
    elseif kind == "stat" then
        local maxv = FindStaminaSiblingMax(valObj) or GuessMax(valObj.Value, valObj:IsA("IntValue"))
        StaminaValueCache[valObj] = maxv
        if valObj.Value < maxv then
            SafeCall(function() valObj.Value = maxv end)
        end
        if not StaminaHooked[valObj] then
            StaminaHooked[valObj] = true
            SafeCall(function()
                valObj:GetPropertyChangedSignal("Value"):Connect(function()
                    if Settings.NoStaminaDrain and valObj.Parent then
                        local m = StaminaValueCache[valObj]
                        if m and tonumber(valObj.Value) and valObj.Value < m then
                            SafeCall(function() valObj.Value = m end)
                        end
                    end
                end)
            end)
        end
    end
end

local function RegisterStaminaAttributes(inst)
    if not inst then return end
    SafeCall(function()
        local attrs = inst:GetAttributes()
        local maxCandidate = nil
        for attrName, attrVal in pairs(attrs) do
            if IsStaminaName(attrName) and typeof(attrVal) == "number"
                and ClassifyStaminaName(attrName) == "max" and attrVal > 0 then
                maxCandidate = attrVal
            end
        end

        for attrName, attrVal in pairs(attrs) do
            if IsStaminaName(attrName) and typeof(attrVal) == "number" then
                local kind = ClassifyStaminaName(attrName)
                if kind == "drain" then
                    StaminaDrainAttrCache[inst] = StaminaDrainAttrCache[inst] or {}
                    if not StaminaDrainAttrCache[inst][attrName] then
                        StaminaDrainAttrCache[inst][attrName] = true
                        inst:SetAttribute(attrName, 0)
                        inst:GetAttributeChangedSignal(attrName):Connect(function()
                            if Settings.NoStaminaDrain and inst:GetAttribute(attrName) ~= 0 then
                                SafeCall(function() inst:SetAttribute(attrName, 0) end)
                            end
                        end)
                    end
                elseif kind == "stat" then
                    StaminaAttrCache[inst] = StaminaAttrCache[inst] or {}
                    if not StaminaAttrCache[inst][attrName] then
                        local maxv = maxCandidate or GuessMax(attrVal, attrVal % 1 == 0)
                        StaminaAttrCache[inst][attrName] = maxv
                        if attrVal < maxv then
                            inst:SetAttribute(attrName, maxv)
                        end
                        inst:GetAttributeChangedSignal(attrName):Connect(function()
                            if not Settings.NoStaminaDrain then return end
                            local rec = StaminaAttrCache[inst]
                            local m = rec and rec[attrName]
                            local v = inst:GetAttribute(attrName)
                            if m and typeof(v) == "number" and v < m then
                                SafeCall(function() inst:SetAttribute(attrName, m) end)
                            end
                        end)
                    end
                end
            end
        end
    end)
end

local function EnforceStaminaCache()
    for obj, maxv in pairs(StaminaValueCache) do
        if obj.Parent then
            local ok, v = SafeCall(function() return obj.Value end)
            if ok and tonumber(v) then
                if v > maxv then
                    StaminaValueCache[obj] = v
                elseif v < maxv then
                    SafeCall(function() obj.Value = maxv end)
                end
            end
        else
            StaminaValueCache[obj] = nil
        end
    end

    for obj in pairs(StaminaDrainValueCache) do
        if obj.Parent then
            SafeCall(function()
                if obj.Value ~= 0 then obj.Value = 0 end
            end)
        else
            StaminaDrainValueCache[obj] = nil
        end
    end

    for inst, attrs in pairs(StaminaAttrCache) do
        if inst.Parent then
            for name, maxv in pairs(attrs) do
                local v = inst:GetAttribute(name)
                if typeof(v) == "number" then
                    if v > maxv then
                        attrs[name] = v
                    elseif v < maxv then
                        SafeCall(function() inst:SetAttribute(name, maxv) end)
                    end
                end
            end
        else
            StaminaAttrCache[inst] = nil
        end
    end

    for inst, attrs in pairs(StaminaDrainAttrCache) do
        if inst.Parent then
            for name in pairs(attrs) do
                if inst:GetAttribute(name) ~= 0 then
                    SafeCall(function() inst:SetAttribute(name, 0) end)
                end
            end
        else
            StaminaDrainAttrCache[inst] = nil
        end
    end
end

local function LockStaminaGuiBars()
    local playerGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then return end

    SafeCall(function()
        for _, obj in ipairs(playerGui:GetDescendants()) do
            if IsStaminaBarName(obj.Name)
                and not obj:FindFirstAncestor("TouchGui")
                and not obj:FindFirstAncestor("TouchControlGui")
                and not IsCustomHubGui(obj) then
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

local function ScanStaminaTargets(scanReplicated)
    local function scanRoot(rootObj)
        if not rootObj then return end
        RegisterStaminaAttributes(rootObj)
        for _, desc in ipairs(rootObj:GetDescendants()) do
            if IsStaminaName(desc.Name) then
                if desc:IsA("IntValue") or desc:IsA("NumberValue") then
                    RegisterStaminaValue(desc)
                end
                RegisterStaminaAttributes(desc)
            elseif desc:IsA("Humanoid") then
                RegisterStaminaAttributes(desc)
            end
        end
    end

    scanRoot(LocalPlayer)
    scanRoot(LocalPlayer and LocalPlayer.Character)
    if scanReplicated and ReplicatedStorage then
        SafeCall(function() scanRoot(ReplicatedStorage) end)
    end
end

local function ApplyNoStaminaDrain()
    if not Settings.NoStaminaDrain then return end

    EnforceStaminaCache()
    EnforceGcHits()

    local nowApply = NowClock()
    if nowApply - LastStaminaApply < 0.5 then return end
    LastStaminaApply = nowApply

    local scanRep = (nowApply - LastStaminaRepScan) >= 2
    if scanRep then LastStaminaRepScan = nowApply end

    SafeCall(ScanStaminaTargets, scanRep)
    ScanGcStats()
    EnforceStaminaCache()
    LockStaminaGuiBars()
end

-- ==========================================
-- LIGHTING: NO FOG & FULLBRIGHT
-- ==========================================
local OriginalLighting = {
    FogStart = Lighting and Lighting.FogStart or 0,
    FogEnd = Lighting and Lighting.FogEnd or 100000,
    FogColor = Lighting and Lighting.FogColor or Color3.new(1, 1, 1),
    Brightness = Lighting and Lighting.Brightness or 2,
    ClockTime = Lighting and Lighting.ClockTime or 12,
    GlobalShadows = Lighting and Lighting.GlobalShadows or false,
    Ambient = Lighting and Lighting.Ambient or Color3.new(0.5, 0.5, 0.5),
    OutdoorAmbient = Lighting and Lighting.OutdoorAmbient or Color3.new(0.5, 0.5, 0.5),
    ExposureCompensation = Lighting and Lighting.ExposureCompensation or 0
}

local SavedAtmosphere = {}
local SavedFogObjects = {}
local SavedDOF = {}
local SnowBrightCC = nil

local function setPropertySafe(obj, propName, val)
    SafeCall(function()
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
            Offset = (select(2, SafeCall(function() return atm.Offset end))),
            Color = atm.Color,
            Decay = atm.Decay,
            Enabled = (select(2, SafeCall(function() return atm.Enabled end)))
        }
    end
    if atm.Density ~= 0 then atm.Density = 0 end
    if atm.Haze ~= 0 then atm.Haze = 0 end
    if atm.Glare ~= 0 then atm.Glare = 0 end
    setPropertySafe(atm, "Offset", 1)
    setPropertySafe(atm, "Enabled", false)
end

local function ApplyNoFog()
    if not Lighting then return end
    SafeCall(function()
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
    if not Lighting then return end
    SafeCall(function()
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

if Lighting then
    Lighting:GetPropertyChangedSignal("FogEnd"):Connect(function()
        if Settings.NoFog and Lighting.FogEnd < 100000 then
            SafeCall(function()
                Lighting.FogStart = 100000
                Lighting.FogEnd = 100000
            end)
        end
    end)

    Lighting:GetPropertyChangedSignal("FogStart"):Connect(function()
        if Settings.NoFog and Lighting.FogStart < 100000 then
            SafeCall(function() Lighting.FogStart = 100000 end)
        end
    end)
end

local function ApplyNightFullbright()
    if not Lighting then return end
    SafeCall(function()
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
    if not Lighting then return end
    SafeCall(function()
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

if RunService then
    RunService.Heartbeat:Connect(function()
        if Settings.NoSanityDrain then
            ApplyNoSanityDrain()
        end
        if Settings.NoStaminaDrain then
            ApplyNoStaminaDrain()
        end
    end)
end

SafeCall(function()
    task.spawn(function()
        while task.wait(0.25) do
            KeepMobileTouchControlsHealthy()
            if Settings.NoFog then ApplyNoFog() end
            if Settings.NoSanityDrain then ApplyNoSanityDrain() end if Settings.NoStaminaDrain then ApplyNoStaminaDrain() end
        end
    end)
end)

if LocalPlayer then
    LocalPlayer.CharacterAdded:Connect(function()
        SafeCall(function()
            task.wait(1.0)
            KeepMobileTouchControlsHealthy()
            if Settings.Fullbright then ApplyNightFullbright() end
            if Settings.NoFog then ApplyNoFog() end
            if Settings.NoSanityDrain then ApplyNoSanityDrain() end if Settings.NoStaminaDrain then ApplyNoStaminaDrain() end
        end)
    end)
end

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
    if not Players then return false end
    local check = obj:IsA("Model") and obj or obj:FindFirstAncestorOfClass("Model")
    while check do
        if Players:GetPlayerFromCharacter(check) then return true end
        check = check:FindFirstAncestorOfClass("Model")
    end
    return false
end

local function HasAncestorMatchingGhost(obj)
    local parent = obj.Parent
    while parent and parent ~= Workspace do
        if parent:IsA("Model") and IsGhostName(parent.Name:lower()) and not IsPlayerCharacterObj(parent) then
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

local function IsValidGhostOnlyModel(obj)
    if not obj or not obj:IsA("Model") then return false end
    local hum = obj:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end
    local objName = obj.Name:lower()
    if MatchAnimalKey(objName) ~= nil then return false end
    return IsGhostName(objName)
        and not IsRedDotOrEyeProp(obj)
        and not IsPlayerCharacterObj(obj)
        and not HasAncestorMatchingGhost(obj)
        and not IsEnvironmentProp(obj)
        and HasEntityStructure(obj)
        and (obj:FindFirstChildWhichIsA("BasePart", true) ~= nil)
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

local function GetTargetHealthInfo(model)
    if not model or not model.Parent then return nil, nil end

    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum then
        local hp = tonumber(hum.Health)
        local maxHp = tonumber(hum.MaxHealth)
        if hp and hp >= 0 then
            return hp, (maxHp and maxHp > 0) and maxHp or math.max(hp, 100)
        end
    end

    if model:IsA("Model") or model:IsA("BasePart") then
        for attrName, attrVal in pairs(model:GetAttributes()) do
            local lower = tostring(attrName):lower()
            if (lower == "hp" or lower == "health" or lower:find("health", 1, true) or lower:find("hp", 1, true))
                and not lower:find("max", 1, true) and typeof(attrVal) == "number" then
                local maxAttr = model:GetAttribute("MaxHealth") or model:GetAttribute("MaxHP") or math.max(attrVal, 100)
                return attrVal, tonumber(maxAttr) or math.max(attrVal, 100)
            end
        end

        for _, desc in ipairs(model:GetDescendants()) do
            if desc:IsA("NumberValue") or desc:IsA("IntValue") then
                local lower = desc.Name:lower()
                if lower == "hp" or lower == "health" then
                    return tonumber(desc.Value), 100
                end
            end
        end
    end

    return nil, nil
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

    SafeCall(function()
        local highlight = Instance.new("Highlight")
        highlight.Name = "SnowHighlight"
        highlight.FillColor = color
        highlight.OutlineColor = outlineColor or Color3.fromRGB(255, 255, 255)
        highlight.FillTransparency = (bucket == "Ghost") and 0.35 or 0.5
        highlight.OutlineTransparency = 0
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Adornee = targetModel
        highlight.Parent = Env.ProtectedGui

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "SnowTag"
        billboard.Adornee = primaryPart
        billboard.Size = UDim2.new(0, 135, 0, 42)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = Env.ProtectedGui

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
        SafeCall(function()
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
                CreateESP(obj, "Animals", matchedKey, GetAnimalTag(matchedKey), info.Color)
            end
        end

        if IsValidGhostOnlyModel(obj) then
            TrackedGhostsOnly[obj] = true
            if Settings.ESP_Ghost then
                CreateESP(obj, "Ghost", "Ghost", CurrentLang == "EN" and "👻 Ghost/Zombie" or "👻 วิญญาณ/ซอมบี้", GhostColor, GhostColor)
            end
        end
    end

    if Settings.ESP_Treasure and IsValidTreasureObject(obj) then
        CreateESP(obj, "Treasure", "Treasure", CurrentLang == "EN" and "💎 Treasure" or "💎 สมบัติ", TreasureColor, Color3.fromRGB(255, 245, 180))
    end

    if Settings.ESP_SpawnHouse and (obj:IsA("Model") or obj:IsA("SpawnLocation")) and not obj:FindFirstChildOfClass("Humanoid") then
        if objName:find("spawn") or objName:find("safehouse") or objName:find("cabin") or objName:find("house") or objName:find("จุดเกิด") or obj:IsA("SpawnLocation") then
            if obj:IsA("SpawnLocation") or objName:find("spawn") or objName:find("safe") then
                CreateESP(obj, "SpawnHouse", "SpawnHouse", CurrentLang == "EN" and "🏠 Spawn House" or "🏠 บ้านจุดเกิด (Spawn)", Color3.fromRGB(100, 200, 255))
            end
        end
    end
end

local function ScanWorld()
    local anyAnimal = HasAnyAnimalSelected()
    local needGhosts = Settings.ESP_Ghost or (Settings.AutoShoot and Settings.AutoShootGhostZombie)
    local needSelectedAnimals = anyAnimal and (Settings.AutoShootAnimal or true)
    if not needSelectedAnimals and not Settings.ESP_SpawnHouse and not needGhosts and not Settings.ESP_Treasure then return end

    SafeCall(function()
        for _, obj in ipairs(Workspace:GetDescendants()) do
            IndexSingleObject(obj)
        end
    end)
end

-- ==========================================
-- 5. AUTO GATHER & AUTO SHOOT
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SnowHubWhiteBorderGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999
ScreenGui.Enabled = true
ScreenGui.Parent = Env.ProtectedGui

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
    local char = LocalPlayer and LocalPlayer.Character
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
    if LocalPlayer and LocalPlayer.Character and obj:IsDescendantOf(LocalPlayer.Character) then return false end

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
    SafeCall(function()
        for _, obj in ipairs(Workspace:GetDescendants()) do
            RegisterGatherCandidate(obj)
        end
    end)
end

Workspace.DescendantAdded:Connect(function(desc)
    if desc:IsA("Model") or desc:IsA("SpawnLocation") or desc:IsA("BasePart") then
        SafeCall(function()
            task.defer(function()
                IndexSingleObject(desc)
                if GatherCacheReady then RegisterGatherCandidate(desc) end
            end)
        end)
    end
end)

local function HasNearbyGatherTarget(kind, maxDist)
    local char = LocalPlayer and LocalPlayer.Character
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
    local char = LocalPlayer and LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local now = NowClock()
    local maxGatherDist = Settings.GatherRange

    if Settings.AutoChopTree then
        local machete = GetEquippedMachete()
        if machete and (now - LastChopTick >= 0.30) and HasNearbyGatherTarget("Tree", maxGatherDist) then
            LastChopTick = now
            SafeCall(function() machete:Activate() end)
        end
    end

    if Settings.AutoMineRock then
        local pick = GetEquippedPickaxe()
        if pick and (now - LastMineTick >= 0.34) and HasNearbyGatherTarget("Rock", maxGatherDist) then
            LastMineTick = now
            SafeCall(function() pick:Activate() end)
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

local LockedTargetModel = nil
local LockedTargetUntil = 0

local function IsAnimalESPActive(model)
    if not model or not model.Parent then return false end
    local matchedKey = MatchAnimalKey(model.Name:lower())
    if not matchedKey or SelectedAnimals[matchedKey] ~= true then
        return false
    end
    local bucket = ActiveESP.Animals[matchedKey]
    return bucket ~= nil and bucket[model] ~= nil and IsValidSelectedAnimalModel(model, matchedKey)
end

local function IsAllowedShootTarget(model)
    if not model or not model.Parent then return false end
    if Settings.AutoShootGhostZombie and IsValidGhostOnlyModel(model) then
        return true
    end
    if Settings.AutoShootAnimal and IsAnimalESPActive(model) then
        return true
    end
    return false
end

local function HasClearLineOfSight(fromPos, aimPart, targetModel)
    if not aimPart or not aimPart:IsA("BasePart") then return false end

    local targetPos = aimPart.Position
    local rayOrigin = fromPos
    local rayVec = targetPos - rayOrigin
    local totalDist = rayVec.Magnitude
    if totalDist <= 0.1 then return true end

    local direction = rayVec / totalDist
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true

    local excludeList = {}
    if LocalPlayer and LocalPlayer.Character then
        table.insert(excludeList, LocalPlayer.Character)
    end
    if targetModel then
        table.insert(excludeList, targetModel)
    end
    local cam = Workspace.CurrentCamera
    if cam then
        table.insert(excludeList, cam)
    end
    params.FilterDescendantsInstances = excludeList

    local maxSteps = 8
    local stepOrigin = rayOrigin
    for _ = 1, maxSteps do
        local remaining = targetPos - stepOrigin
        local remDist = remaining.Magnitude
        if remDist <= 0.1 then
            return true
        end

        local result = Workspace:Raycast(stepOrigin, remaining, params)
        if not result then
            return true
        end

        local hitPart = result.Instance
        if hitPart then
            if targetModel and hitPart:IsDescendantOf(targetModel) then
                return true
            end
            if IsPlayerCharacterObj(hitPart) then
                table.insert(excludeList, hitPart:FindFirstAncestorOfClass("Model") or hitPart)
                params.FilterDescendantsInstances = excludeList
                stepOrigin = result.Position + direction * 0.08
            elseif not hitPart.CanCollide or hitPart.Transparency > 0.85 then
                table.insert(excludeList, hitPart)
                params.FilterDescendantsInstances = excludeList
                stepOrigin = result.Position + direction * 0.08
            else
                return false
            end
        else
            return false
        end
    end

    return false
end

local function EvaluateTargetCandidate(targetModel, cam, originPos, screenCenter, guiInset, radiusLimit, maxRange, requireFOV, customPriority)
    if not IsAllowedShootTarget(targetModel) then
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
    local pointInset2D = Vector2.new(screenPos.X, screenPos.Y - guiInset.Y)
    local centerInset = Vector2.new(screenCenter.X, screenCenter.Y - guiInset.Y)
    local insetPixelDist = (pointInset2D - centerInset).Magnitude
    local effectivePixelDist = math.min(pixelDist, insetPixelDist)

    if requireFOV and effectivePixelDist > radiusLimit then
        return nil, nil
    end

    if not HasClearLineOfSight(cam.CFrame.Position, aimPart, targetModel) then
        return nil, nil
    end

    local score
    if customPriority == "LowestHP" then
        local hp = GetTargetHealthInfo(targetModel)
        if hp ~= nil then
            score = hp + (worldDist * 0.001)
        else
            score = worldDist + 100000
        end
    elseif requireFOV then
        score = effectivePixelDist
    else
        score = worldDist
    end

    return aimPart, score
end

local function LockCameraOntoTarget(aimPart)
    if not aimPart or not aimPart.Parent then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end

    SafeCall(function()
        local currentPos = cam.CFrame.Position
        cam.CFrame = CFrame.lookAt(currentPos, aimPart.Position)
    end)
end

local function FindBestLockedTarget()
    if not Settings.AutoShoot or (not Settings.AutoShootGhostZombie and not Settings.AutoShootAnimal) then
        LockedTargetModel = nil
        return nil, nil
    end

    local cam = Workspace.CurrentCamera
    if not cam then return nil, nil end

    local char = LocalPlayer and LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local originPos = root and root.Position or cam.CFrame.Position

    local viewportSize = cam.ViewportSize
    local screenCenter = Vector2.new(viewportSize.X * 0.5, viewportSize.Y * 0.5)
    local guiInset = Vector2.zero
    if GuiService then
        SafeCall(function() guiInset = GuiService:GetGuiInset() end)
    end
    local requireFOV = Settings.ShowFOV
    local radiusLimit = Settings.FOVRadius
    local maxRange = Settings.ShootRange
    local now = NowClock()

    if LockedTargetModel and now < LockedTargetUntil and IsAllowedShootTarget(LockedTargetModel) then
        local stickyPriority = IsValidGhostOnlyModel(LockedTargetModel) and Settings.GhostShootPriority or nil
        local stickyPart = EvaluateTargetCandidate(LockedTargetModel, cam, originPos, screenCenter, guiInset, radiusLimit, maxRange, requireFOV, stickyPriority)
        if stickyPart then
            return LockedTargetModel, stickyPart
        else
            LockedTargetModel = nil
        end
    end

    local bestModel = nil
    local bestAimPart = nil
    local bestScore = math.huge

    local function considerPool(pool, validator, priorityMode)
        for targetModel in pairs(pool) do
            if not targetModel or not targetModel.Parent or (validator and not validator(targetModel)) then
                pool[targetModel] = nil
            else
                local aimPart, score = EvaluateTargetCandidate(targetModel, cam, originPos, screenCenter, guiInset, radiusLimit, maxRange, requireFOV, priorityMode)
                if aimPart and score and score < bestScore then
                    bestScore = score
                    bestModel = targetModel
                    bestAimPart = aimPart
                end
            end
        end
    end

    if Settings.AutoShootGhostZombie then
        considerPool(TrackedGhostsOnly, IsValidGhostOnlyModel, Settings.GhostShootPriority)
    end

    if Settings.AutoShootAnimal and HasAnyAnimalSelected() then
        for animalKey, isEnabled in pairs(SelectedAnimals) do
            if isEnabled and TrackedAnimalsByKey[animalKey] then
                considerPool(TrackedAnimalsByKey[animalKey], function(m)
                    return IsAnimalESPActive(m)
                end, nil)
            end
        end
    end

    if bestModel and bestAimPart then
        LockedTargetModel = bestModel
        LockedTargetUntil = now + 0.55
    else
        LockedTargetModel = nil
    end

    return bestModel, bestAimPart
end

local LastShootTick = 0
local function FireAtTarget(targetModel, aimPart)
    if not aimPart or not aimPart.Parent then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    if not HasClearLineOfSight(cam.CFrame.Position, aimPart, targetModel) then
        LockedTargetModel = nil
        return
    end

    local gun = GetEquippedGun()
    if not gun then return end

    LockCameraOntoTarget(aimPart)

    local now = NowClock()
    if now - LastShootTick < 0.16 then return end
    LastShootTick = now

    SafeCall(function()
        gun:Activate()
    end)
end

if RunService then
    RunService.RenderStepped:Connect(function()
        local char = LocalPlayer and LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")

        local function updateBucket(list)
            for model, data in pairs(list) do
                local hum = model and model:FindFirstChildOfClass("Humanoid")
                local partValid = data.Part and data.Part:IsA("BasePart") and data.Part.Parent ~= nil
                if not model or not model.Parent or not partValid or (hum and hum.Health <= 0) then
                    SafeCall(function()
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

        if Settings.NoSanityDrain then ApplyNoSanityDrain() end if Settings.NoStaminaDrain then ApplyNoStaminaDrain() end
        if Settings.AutoChopTree or Settings.AutoMineRock then RunAutoGather() end

        local equippedGun = GetEquippedGun()
        if Settings.AutoShoot and equippedGun ~= nil then
            local targetModel, targetAimPart = FindBestLockedTarget()
            if targetAimPart then
                FireAtTarget(targetModel, targetAimPart)
            end
        end
    end)
end

SafeCall(function()
    task.spawn(function()
        while task.wait(1.5) do
            KeepMobileTouchControlsHealthy()
            if HasAnyAnimalSelected() or Settings.ESP_SpawnHouse or Settings.ESP_Ghost or Settings.ESP_Treasure or Settings.AutoShoot then
                ScanWorld()
            end
        end
    end)
end)

-- ==========================================
-- 6. CUSTOM WHITE-BORDERED GUI (SNOW HUB • MOBILE)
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
MainFrame.Size = UDim2.fromOffset(600, 395)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.fromScale(0.5, 0.5)
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 13)
MainFrame.BackgroundTransparency = 1
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.Visible = true
MainFrame.ZIndex = 2
MainFrame.Parent = ScreenGui
addCorner(MainFrame, 12)
addStroke(MainFrame, Color3.fromRGB(245, 245, 245), 1.8, 0.05)

local BgImage = Instance.new("ImageLabel")
BgImage.Name = "SnowAnimeBg"
BgImage.Size = UDim2.fromScale(1, 1)
BgImage.Position = UDim2.fromScale(0, 0)
BgImage.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
BgImage.BackgroundTransparency = 0
BgImage.BorderSizePixel = 0
BgImage.ScaleType = Enum.ScaleType.Crop
BgImage.ImageTransparency = 0
BgImage.ImageColor3 = Color3.fromRGB(255, 255, 255)
BgImage.Image = "rbxassetid://93412740408295"
BgImage.Visible = Settings.ShowAnimeBg
BgImage.ZIndex = 3
BgImage.Parent = MainFrame
addCorner(BgImage, 12)

local BgTint = Instance.new("Frame")
BgTint.Name = "SnowAnimeTint"
BgTint.Size = UDim2.fromScale(1, 1)
BgTint.Position = UDim2.fromScale(0, 0)
BgTint.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
BgTint.BackgroundTransparency = Settings.BgTintAlpha
BgTint.BorderSizePixel = 0
BgTint.ZIndex = 4
BgTint.Parent = MainFrame
addCorner(BgTint, 12)

local UIScaleObj = Instance.new("UIScale")
UIScaleObj.Parent = MainFrame

local function RefreshResponsiveScale()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local scaleX = (vp.X - 20) / 600
    local scaleY = (vp.Y - 20) / 395
    local targetScale = math.clamp(math.min(scaleX, scaleY, 1), 0.55, 1)
    UIScaleObj.Scale = targetScale
end

RefreshResponsiveScale()
do
    local cam = Workspace.CurrentCamera
    if cam then
        cam:GetPropertyChangedSignal("ViewportSize"):Connect(RefreshResponsiveScale)
    end
end

local SidebarWidth = 172
local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, SidebarWidth, 1, 0)
Sidebar.Position = UDim2.new(0, 0, 0, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(15, 15, 16)
Sidebar.BackgroundTransparency = 0.48
Sidebar.BorderSizePixel = 0
Sidebar.ZIndex = 5
Sidebar.Parent = MainFrame
addCorner(Sidebar, 12)

local VerticalDivider = Instance.new("Frame")
VerticalDivider.Size = UDim2.new(0, 1.5, 1, 0)
VerticalDivider.Position = UDim2.new(0, SidebarWidth, 0, 0)
VerticalDivider.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
VerticalDivider.BackgroundTransparency = 0.25
VerticalDivider.BorderSizePixel = 0
VerticalDivider.ZIndex = 6
VerticalDivider.Parent = MainFrame

local BrandFrame = Instance.new("Frame")
BrandFrame.Size = UDim2.new(1, -16, 0, 42)
BrandFrame.Position = UDim2.new(0, 8, 0, 8)
BrandFrame.BackgroundTransparency = 1
BrandFrame.Active = true
BrandFrame.ZIndex = 6
BrandFrame.Parent = Sidebar

local BrandBadge = Instance.new("Frame")
BrandBadge.Size = UDim2.fromOffset(32, 32)
BrandBadge.Position = UDim2.new(0, 2, 0.5, -16)
BrandBadge.BackgroundColor3 = Color3.fromRGB(24, 24, 26)
BrandBadge.BackgroundTransparency = 0.25
BrandBadge.ZIndex = 6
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
BrandIcon.ZIndex = 7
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
BrandTitle.ZIndex = 7
BrandTitle.Parent = BrandFrame

local SearchBoxFrame = Instance.new("Frame")
SearchBoxFrame.Size = UDim2.new(1, -20, 0, 30)
SearchBoxFrame.Position = UDim2.new(0, 10, 0, 54)
SearchBoxFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
SearchBoxFrame.BackgroundTransparency = 0.35
SearchBoxFrame.ZIndex = 6
SearchBoxFrame.Parent = Sidebar
addCorner(SearchBoxFrame, 7)
addStroke(SearchBoxFrame, Color3.fromRGB(220, 220, 220), 1.1, 0.35)

local SearchInput = Instance.new("TextBox")
SearchInput.Size = UDim2.new(1, -16, 1, 0)
SearchInput.Position = UDim2.new(0, 8, 0, 0)
SearchInput.BackgroundTransparency = 1
SearchInput.PlaceholderText = L("SearchPlaceholder")
SearchInput.PlaceholderColor3 = Color3.fromRGB(165, 165, 170)
SearchInput.Text = ""
SearchInput.TextColor3 = Color3.fromRGB(255, 255, 255)
SearchInput.TextXAlignment = Enum.TextXAlignment.Left
SearchInput.Font = Enum.Font.Gotham
SearchInput.TextSize = 12
SearchInput.ClearTextOnFocus = false
SearchInput.ZIndex = 7
SearchInput.Parent = SearchBoxFrame

RegisterLocalizer(function()
    SearchInput.PlaceholderText = L("SearchPlaceholder")
end)

local NavContainer = Instance.new("ScrollingFrame")
NavContainer.Size = UDim2.new(1, -16, 1, -152)
NavContainer.Position = UDim2.new(0, 8, 0, 92)
NavContainer.BackgroundTransparency = 1
NavContainer.ScrollBarThickness = 2
NavContainer.ScrollBarImageColor3 = Color3.fromRGB(220, 220, 225)
NavContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
NavContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
NavContainer.ZIndex = 6
NavContainer.Parent = Sidebar

local NavLayout = Instance.new("UIListLayout")
NavLayout.Padding = UDim.new(0, 5)
NavLayout.SortOrder = Enum.SortOrder.LayoutOrder
NavLayout.Parent = NavContainer

local ProfileFrame = Instance.new("Frame")
ProfileFrame.Size = UDim2.new(1, -16, 0, 48)
ProfileFrame.Position = UDim2.new(0, 8, 1, -56)
ProfileFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 20)
ProfileFrame.BackgroundTransparency = 0.35
ProfileFrame.ZIndex = 6
ProfileFrame.Parent = Sidebar
addCorner(ProfileFrame, 8)
addStroke(ProfileFrame, Color3.fromRGB(220, 220, 220), 1.1, 0.35)

local AvatarImg = Instance.new("ImageLabel")
AvatarImg.Size = UDim2.fromOffset(32, 32)
AvatarImg.Position = UDim2.new(0, 8, 0.5, -16)
AvatarImg.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
AvatarImg.Image = "rbxassetid://93412740408295"
AvatarImg.ZIndex = 7
AvatarImg.Parent = ProfileFrame
addCorner(AvatarImg, 16)
addStroke(AvatarImg, Color3.fromRGB(255, 255, 255), 1, 0.2)

local BackgroundDecalIds = {
    93412740408295,
    127233414375769,
    140211907136680
}

local function ResolveDecalTexture(assetId)
    local getObjs = rawget(_G, "GetObjects") or (type(game.GetObjects) == "function" and game.GetObjects or nil)
    if type(getObjs) ~= "function" then return nil end
    local texture = nil
    SafeCall(function()
        local objects = getObjs(game, "rbxassetid://" .. tostring(assetId))
        local obj = objects and objects[1]
        if obj then
            SafeCall(function() texture = obj.Texture end)
            if not texture or texture == "" then
                SafeCall(function()
                    local d = obj:FindFirstChildWhichIsA("Decal", true) or obj:FindFirstChildWhichIsA("Texture", true)
                    if d then texture = d.Texture end
                end)
            end
            if not texture or texture == "" then
                SafeCall(function() texture = obj.Image end)
            end
            SafeCall(function() obj:Destroy() end)
        end
    end)
    if type(texture) == "string" and texture ~= "" then
        return texture
    end
    return nil
end

local function WaitImageLoaded(imageLabel, timeout)
    local t0 = NowClock()
    while imageLabel and imageLabel.Parent and NowClock() - t0 < timeout do
        local ok, loaded = SafeCall(function() return imageLabel.IsLoaded end)
        if ok and loaded then
            return true
        end
        task.wait(0.1)
    end
    return false
end

SafeCall(function()
    task.spawn(function()
        local candidates = {}
        for _, id in ipairs(BackgroundDecalIds) do
            local tex = ResolveDecalTexture(id)
            if tex then
                table.insert(candidates, tex)
            end
        end
        for _, id in ipairs(BackgroundDecalIds) do
            table.insert(candidates, "rbxassetid://" .. tostring(id))
        end

        for _, candidate in ipairs(candidates) do
            if not (BgImage and BgImage.Parent) then return end
            BgImage.Image = candidate
            BgImage.Visible = Settings.ShowAnimeBg
            if WaitImageLoaded(BgImage, 4) then
                return
            end
        end
    end)
end)

if LocalPlayer and Players then
    SafeCall(function()
        task.spawn(function()
            SafeCall(function()
                local thumb = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
                if thumb and AvatarImg and AvatarImg.Parent then
                    AvatarImg.Image = thumb
                end
            end)
        end)
    end)
end

local ProfileName = Instance.new("TextLabel")
ProfileName.Size = UDim2.new(1, -48, 0, 18)
ProfileName.Position = UDim2.new(0, 46, 0, 6)
ProfileName.BackgroundTransparency = 1
ProfileName.Text = (LocalPlayer and LocalPlayer.DisplayName) or "Player"
ProfileName.TextColor3 = Color3.fromRGB(255, 255, 255)
ProfileName.TextXAlignment = Enum.TextXAlignment.Left
ProfileName.Font = Enum.Font.GothamBold
ProfileName.TextSize = 12
ProfileName.TextTruncate = Enum.TextTruncate.AtEnd
ProfileName.ZIndex = 7
ProfileName.Parent = ProfileFrame

local ProfileSub = Instance.new("TextLabel")
ProfileSub.Size = UDim2.new(1, -48, 0, 16)
ProfileSub.Position = UDim2.new(0, 46, 0, 24)
ProfileSub.BackgroundTransparency = 1
ProfileSub.Text = L("ProfileSub")
ProfileSub.TextColor3 = Color3.fromRGB(170, 170, 175)
ProfileSub.TextXAlignment = Enum.TextXAlignment.Left
ProfileSub.Font = Enum.Font.Gotham
ProfileSub.TextSize = 10
ProfileSub.ZIndex = 7
ProfileSub.Parent = ProfileFrame

RegisterLocalizer(function()
    ProfileSub.Text = L("ProfileSub")
end)

local ContentArea = Instance.new("Frame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -SidebarWidth, 1, 0)
ContentArea.Position = UDim2.new(0, SidebarWidth, 0, 0)
ContentArea.BackgroundTransparency = 1
ContentArea.ZIndex = 5
ContentArea.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 46)
TopBar.Position = UDim2.new(0, 0, 0, 0)
TopBar.BackgroundTransparency = 1
TopBar.Active = true
TopBar.ZIndex = 6
TopBar.Parent = ContentArea

local TopDivider = Instance.new("Frame")
TopDivider.Size = UDim2.new(1, 0, 0, 1.2)
TopDivider.Position = UDim2.new(0, 0, 1, 0)
TopDivider.BackgroundColor3 = Color3.fromRGB(235, 235, 235)
TopDivider.BackgroundTransparency = 0.3
TopDivider.BorderSizePixel = 0
TopDivider.ZIndex = 6
TopDivider.Parent = TopBar

local PageTitleLabel = Instance.new("TextLabel")
PageTitleLabel.Size = UDim2.new(1, -120, 1, 0)
PageTitleLabel.Position = UDim2.new(0, 18, 0, 0)
PageTitleLabel.BackgroundTransparency = 1
PageTitleLabel.Text = "⚙  " .. L("TabGeneral")
PageTitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
PageTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
PageTitleLabel.Font = Enum.Font.GothamBold
PageTitleLabel.TextSize = 15
PageTitleLabel.ZIndex = 7
PageTitleLabel.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(30, 30)
MinBtn.Position = UDim2.new(1, -72, 0.5, -15)
MinBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 24)
MinBtn.BackgroundTransparency = 0.25
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(240, 240, 240)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.ZIndex = 7
MinBtn.Parent = TopBar
addCorner(MinBtn, 6)
addStroke(MinBtn, Color3.fromRGB(220, 220, 220), 1, 0.35)
AttachClickSound(MinBtn, 0.92)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(30, 30)
CloseBtn.Position = UDim2.new(1, -36, 0.5, -15)
CloseBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 24)
CloseBtn.BackgroundTransparency = 0.25
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(240, 240, 240)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.ZIndex = 7
CloseBtn.Parent = TopBar
addCorner(CloseBtn, 6)
addStroke(CloseBtn, Color3.fromRGB(220, 220, 220), 1, 0.35)
AttachClickSound(CloseBtn, 0.85)

local DefaultReopenPos = UDim2.new(0, 18, 0.5, -28)
local ReopenBtn = Instance.new("TextButton")
ReopenBtn.Name = "ReopenHubButton"
ReopenBtn.Size = UDim2.fromOffset(56, 56)
ReopenBtn.Position = DefaultReopenPos
ReopenBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 17)
ReopenBtn.Text = "❄"
ReopenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ReopenBtn.Font = Enum.Font.GothamBold
ReopenBtn.TextSize = 22
ReopenBtn.AutoButtonColor = false
ReopenBtn.Visible = false
ReopenBtn.ZIndex = 999
ReopenBtn.Parent = ScreenGui
addCorner(ReopenBtn, 999)
addStroke(ReopenBtn, Color3.fromRGB(255, 255, 255), 1.8, 0.05)

MinBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    ReopenBtn.Visible = true
end)

CloseBtn.MouseButton1Click:Connect(function()
    Settings.AutoChopTree = false
    Settings.AutoMineRock = false
    Settings.NoSanityDrain = false
    Settings.NoStaminaDrain = false
    Settings.NoFog = false
    Settings.Fullbright = false
    Settings.ESP_Ghost = false
    Settings.ESP_Treasure = false
    Settings.ESP_SpawnHouse = false
    Settings.AutoShoot = false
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

    if UserInputService then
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

    if UserInputService then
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
    end

    ReopenBtn.MouseButton1Click:Connect(function()
        if not movedDuringDrag then
            PlayClickSound(1.12)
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
local ActiveTabName = "General"

local function setActiveTab(tabKey)
    if not Pages[tabKey] or not NavButtons[tabKey] then return end
    ActiveTabName = tabKey
    for k, p in pairs(Pages) do
        local active = (k == tabKey)
        p.Visible = active
        NavButtons[k].Button.BackgroundTransparency = active and 0.25 or 1
        NavButtons[k].Stroke.Transparency = active and 0.35 or 1
        NavButtons[k].Indicator.BackgroundTransparency = active and 0 or 1
        NavButtons[k].Label.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(185, 185, 190)
        NavButtons[k].Label.Font = active and Enum.Font.GothamBold or Enum.Font.GothamMedium
    end
    PageTitleLabel.Text = (NavButtons[tabKey].IconText or "") .. "  " .. L(NavButtons[tabKey].LangKey)
end

RegisterLocalizer(function()
    if NavButtons[ActiveTabName] then
        PageTitleLabel.Text = (NavButtons[ActiveTabName].IconText or "") .. "  " .. L(NavButtons[ActiveTabName].LangKey)
    end
end)

local function createTab(tabKey, langKey, iconText, order)
    local btn = Instance.new("TextButton")
    btn.Name = tabKey .. "Nav"
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.LayoutOrder = order
    btn.BackgroundColor3 = Color3.fromRGB(24, 24, 26)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.ZIndex = 7
    btn.Parent = NavContainer
    addCorner(btn, 7)

    local btnStroke = addStroke(btn, Color3.fromRGB(235, 235, 235), 1, 1)

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 3, 0.58, 0)
    indicator.Position = UDim2.new(0, 4, 0.21, 0)
    indicator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    indicator.BackgroundTransparency = 1
    indicator.BorderSizePixel = 0
    indicator.ZIndex = 8
    indicator.Parent = btn
    addCorner(indicator, 2)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -18, 1, 0)
    label.Position = UDim2.new(0, 16, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = iconText .. "  " .. L(langKey)
    label.TextColor3 = Color3.fromRGB(185, 185, 190)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.ZIndex = 8
    label.Parent = btn

    RegisterLocalizer(function()
        label.Text = iconText .. "  " .. L(langKey)
    end)

    local page = Instance.new("ScrollingFrame")
    page.Name = tabKey .. "Page"
    page.Size = UDim2.new(1, -28, 1, -60)
    page.Position = UDim2.new(0, 14, 0, 54)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = Color3.fromRGB(235, 235, 235)
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.ZIndex = 6
    page.Parent = ContentArea

    local pageLayout = Instance.new("UIListLayout")
    pageLayout.Padding = UDim.new(0, 10)
    pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pageLayout.Parent = page

    btn.MouseButton1Click:Connect(function()
        PlayClickSound(1.06)
        setActiveTab(tabKey)
    end)

    Pages[tabKey] = page
    NavButtons[tabKey] = {
        Button = btn,
        Stroke = btnStroke,
        Indicator = indicator,
        Label = label,
        IconText = iconText,
        LangKey = langKey
    }
    return page
end

local function createCard(parent, titleKey, order)
    local card = Instance.new("Frame")
    card.Name = titleKey .. "Card"
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.LayoutOrder = order
    card.BackgroundColor3 = Color3.fromRGB(17, 17, 19)
    card.BackgroundTransparency = 0.42
    card.ZIndex = 7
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
    header.Text = L(titleKey)
    header.TextColor3 = Color3.fromRGB(255, 255, 255)
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.Font = Enum.Font.GothamBold
    header.TextSize = 13
    header.ZIndex = 8
    header.Parent = card

    RegisterLocalizer(function()
        header.Text = L(titleKey)
    end)

    return card
end

local function createToggle(parent, titleKey, descKey, defaultValue, order, onToggle)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 44)
    row.LayoutOrder = order
    row.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
    row.BackgroundTransparency = 0.36
    row.ZIndex = 8
    row.Parent = parent
    addCorner(row, 7)
    addStroke(row, Color3.fromRGB(215, 215, 220), 0.9, 0.55)

    local tLabel = Instance.new("TextLabel")
    tLabel.Size = UDim2.new(1, -74, 0, 18)
    tLabel.Position = UDim2.new(0, 10, 0, 4)
    tLabel.BackgroundTransparency = 1
    tLabel.Text = L(titleKey)
    tLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    tLabel.TextXAlignment = Enum.TextXAlignment.Left
    tLabel.Font = Enum.Font.GothamSemibold
    tLabel.TextSize = 12
    tLabel.ZIndex = 9
    tLabel.Parent = row

    local dLabel = Instance.new("TextLabel")
    dLabel.Size = UDim2.new(1, -74, 0, 16)
    dLabel.Position = UDim2.new(0, 10, 0, 23)
    dLabel.BackgroundTransparency = 1
    dLabel.Text = L(descKey)
    dLabel.TextColor3 = Color3.fromRGB(175, 175, 180)
    dLabel.TextXAlignment = Enum.TextXAlignment.Left
    dLabel.Font = Enum.Font.Gotham
    dLabel.TextSize = 10
    dLabel.ZIndex = 9
    dLabel.Parent = row

    RegisterLocalizer(function()
        tLabel.Text = L(titleKey)
        dLabel.Text = L(descKey)
    end)

    local state = defaultValue or false

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.fromOffset(44, 22)
    pill.Position = UDim2.new(1, -54, 0.5, -11)
    pill.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(45, 45, 50)
    pill.Text = ""
    pill.AutoButtonColor = false
    pill.ZIndex = 9
    pill.Parent = row
    addCorner(pill, 11)
    addStroke(pill, Color3.fromRGB(240, 240, 240), 1, 0.25)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(16, 16)
    knob.Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = state and Color3.fromRGB(15, 15, 17) or Color3.fromRGB(235, 235, 235)
    knob.BorderSizePixel = 0
    knob.ZIndex = 10
    knob.Parent = pill
    addCorner(knob, 8)

    local function setState(newVal)
        state = newVal
        pill.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(45, 45, 50)
        knob.Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        knob.BackgroundColor3 = state and Color3.fromRGB(15, 15, 17) or Color3.fromRGB(235, 235, 235)
        if onToggle then onToggle(state) end
    end

    pill.MouseButton1Click:Connect(function()
        local nextState = not state
        PlayClickSound(nextState and 1.15 or 0.94)
        setState(nextState)
    end)

    return row, setState, dLabel
end

local function createSlider(parent, titleKey, minVal, maxVal, defaultVal, suffix, order, onChange)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 56)
    row.LayoutOrder = order
    row.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
    row.BackgroundTransparency = 0.36
    row.ZIndex = 8
    row.Parent = parent
    addCorner(row, 7)
    addStroke(row, Color3.fromRGB(215, 215, 220), 0.9, 0.55)

    local tLabel = Instance.new("TextLabel")
    tLabel.Size = UDim2.new(1, -80, 0, 18)
    tLabel.Position = UDim2.new(0, 10, 0, 5)
    tLabel.BackgroundTransparency = 1
    tLabel.Text = L(titleKey)
    tLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    tLabel.TextXAlignment = Enum.TextXAlignment.Left
    tLabel.Font = Enum.Font.GothamSemibold
    tLabel.TextSize = 12
    tLabel.ZIndex = 9
    tLabel.Parent = row

    RegisterLocalizer(function()
        tLabel.Text = L(titleKey)
    end)

    local vLabel = Instance.new("TextLabel")
    vLabel.Size = UDim2.new(0, 70, 0, 18)
    vLabel.Position = UDim2.new(1, -80, 0, 5)
    vLabel.BackgroundTransparency = 1
    vLabel.Text = tostring(defaultVal) .. (suffix or "")
    vLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    vLabel.TextXAlignment = Enum.TextXAlignment.Right
    vLabel.Font = Enum.Font.GothamBold
    vLabel.TextSize = 12
    vLabel.ZIndex = 9
    vLabel.Parent = row

    local track = Instance.new("TextButton")
    track.Size = UDim2.new(1, -20, 0, 12)
    track.Position = UDim2.new(0, 10, 0, 32)
    track.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
    track.Text = ""
    track.AutoButtonColor = false
    track.ZIndex = 9
    track.Parent = row
    addCorner(track, 6)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((defaultVal - minVal) / (maxVal - minVal), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    fill.BorderSizePixel = 0
    fill.ZIndex = 10
    fill.Parent = track
    addCorner(fill, 6)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(18, 18)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new((defaultVal - minVal) / (maxVal - minVal), 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.ZIndex = 10
    knob.Parent = track
    addCorner(knob, 9)
    addStroke(knob, Color3.fromRGB(15, 15, 17), 1.5, 0)

    local sliding = false
    local lastStepVal = defaultVal

    local function updateFromX(inputX, playTick)
        local absPos = track.AbsolutePosition.X
        local absSize = math.max(track.AbsoluteSize.X, 1)
        local alpha = math.clamp((inputX - absPos) / absSize, 0, 1)
        local val = math.floor(minVal + alpha * (maxVal - minVal) + 0.5)

        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        vLabel.Text = tostring(val) .. (suffix or "")

        if playTick and val ~= lastStepVal then
            lastStepVal = val
            PlayClickSound(1.22)
        end
        if onChange then onChange(val) end
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            updateFromX(input.Position.X, true)
        end
    end)

    if UserInputService then
        UserInputService.InputChanged:Connect(function(input)
            if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                updateFromX(input.Position.X, true)
            end
        end)

        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                sliding = false
            end
        end)
    end

    return row
end

local function createGhostShootCollapsible(parent, order)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 0)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.LayoutOrder = order
    container.BackgroundTransparency = 1
    container.ZIndex = 8
    container.Parent = parent

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = container

    local mainRow = Instance.new("Frame")
    mainRow.Size = UDim2.new(1, 0, 0, 44)
    mainRow.LayoutOrder = 1
    mainRow.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
    mainRow.BackgroundTransparency = 0.36
    mainRow.ZIndex = 8
    mainRow.Parent = container
    addCorner(mainRow, 7)
    addStroke(mainRow, Color3.fromRGB(215, 215, 220), 0.9, 0.55)

    local tLabel = Instance.new("TextLabel")
    tLabel.Size = UDim2.new(1, -110, 0, 18)
    tLabel.Position = UDim2.new(0, 10, 0, 4)
    tLabel.BackgroundTransparency = 1
    tLabel.Text = L("GhostShootTitle")
    tLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    tLabel.TextXAlignment = Enum.TextXAlignment.Left
    tLabel.Font = Enum.Font.GothamSemibold
    tLabel.TextSize = 12
    tLabel.ZIndex = 9
    tLabel.Parent = mainRow

    local dLabel = Instance.new("TextLabel")
    dLabel.Size = UDim2.new(1, -110, 0, 16)
    dLabel.Position = UDim2.new(0, 10, 0, 23)
    dLabel.BackgroundTransparency = 1
    dLabel.Text = L("ModePrefix") .. (Settings.GhostShootPriority == "LowestHP" and L("LowestHPLabel") or L("ClosestLabel"))
    dLabel.TextColor3 = Color3.fromRGB(175, 175, 180)
    dLabel.TextXAlignment = Enum.TextXAlignment.Left
    dLabel.Font = Enum.Font.Gotham
    dLabel.TextSize = 10
    dLabel.TextTruncate = Enum.TextTruncate.AtEnd
    dLabel.ZIndex = 9
    dLabel.Parent = mainRow

    local subBtn = Instance.new("TextButton")
    subBtn.Size = UDim2.fromOffset(26, 22)
    subBtn.Position = UDim2.new(1, -86, 0.5, -11)
    subBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 36)
    subBtn.Text = "▾"
    subBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    subBtn.Font = Enum.Font.GothamBold
    subBtn.TextSize = 12
    subBtn.AutoButtonColor = false
    subBtn.ZIndex = 9
    subBtn.Parent = mainRow
    addCorner(subBtn, 6)
    addStroke(subBtn, Color3.fromRGB(220, 220, 225), 0.9, 0.45)

    local state = Settings.AutoShootGhostZombie
    local pill = Instance.new("TextButton")
    pill.Size = UDim2.fromOffset(44, 22)
    pill.Position = UDim2.new(1, -54, 0.5, -11)
    pill.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(45, 45, 50)
    pill.Text = ""
    pill.AutoButtonColor = false
    pill.ZIndex = 9
    pill.Parent = mainRow
    addCorner(pill, 11)
    addStroke(pill, Color3.fromRGB(240, 240, 240), 1, 0.25)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(16, 16)
    knob.Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = state and Color3.fromRGB(15, 15, 17) or Color3.fromRGB(235, 235, 235)
    knob.BorderSizePixel = 0
    knob.ZIndex = 10
    knob.Parent = pill
    addCorner(knob, 8)

    local subPanel = Instance.new("Frame")
    subPanel.Size = UDim2.new(1, 0, 0, 0)
    subPanel.AutomaticSize = Enum.AutomaticSize.Y
    subPanel.LayoutOrder = 2
    subPanel.BackgroundColor3 = Color3.fromRGB(14, 14, 16)
    subPanel.BackgroundTransparency = 0.42
    subPanel.Visible = false
    subPanel.ZIndex = 8
    subPanel.Parent = container
    addCorner(subPanel, 7)
    addStroke(subPanel, Color3.fromRGB(235, 235, 235), 1.1, 0.3)

    local subPad = Instance.new("UIPadding")
    subPad.PaddingTop = UDim.new(0, 7)
    subPad.PaddingBottom = UDim.new(0, 7)
    subPad.PaddingLeft = UDim.new(0, 7)
    subPad.PaddingRight = UDim.new(0, 7)
    subPad.Parent = subPanel

    local subList = Instance.new("UIListLayout")
    subList.Padding = UDim.new(0, 5)
    subList.SortOrder = Enum.SortOrder.LayoutOrder
    subList.Parent = subPanel

    local priorityOptions = {
        { Id = "Closest", LabelKey = "ClosestLabel", DescKey = "ClosestDesc" },
        { Id = "LowestHP", LabelKey = "LowestHPLabel", DescKey = "LowestHPDesc" }
    }

    local optionVisuals = {}

    local function refreshPriorityUI()
        local activeId = Settings.GhostShootPriority
        dLabel.Text = L("ModePrefix") .. (activeId == "LowestHP" and L("LowestHPLabel") or L("ClosestLabel"))

        for id, vis in pairs(optionVisuals) do
            local isSelected = (id == activeId)
            vis.Btn.BackgroundColor3 = isSelected and Color3.fromRGB(32, 32, 36) or Color3.fromRGB(22, 22, 25)
            vis.Box.BackgroundColor3 = isSelected and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(30, 30, 34)
            vis.Mark.Visible = isSelected
        end
    end

    for idx, opt in ipairs(priorityOptions) do
        local itemBtn = Instance.new("TextButton")
        itemBtn.Size = UDim2.new(1, 0, 0, 38)
        itemBtn.LayoutOrder = idx
        itemBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 25)
        itemBtn.BackgroundTransparency = 0.32
        itemBtn.Text = ""
        itemBtn.AutoButtonColor = false
        itemBtn.ZIndex = 9
        itemBtn.Parent = subPanel
        addCorner(itemBtn, 6)
        addStroke(itemBtn, Color3.fromRGB(210, 210, 215), 0.9, 0.55)

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Size = UDim2.new(1, -40, 0, 17)
        nameLbl.Position = UDim2.new(0, 10, 0, 3)
        nameLbl.BackgroundTransparency = 1
        nameLbl.Text = L(opt.LabelKey)
        nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left
        nameLbl.Font = Enum.Font.GothamSemibold
        nameLbl.TextSize = 11
        nameLbl.ZIndex = 10
        nameLbl.Parent = itemBtn

        local descLbl = Instance.new("TextLabel")
        descLbl.Size = UDim2.new(1, -40, 0, 14)
        descLbl.Position = UDim2.new(0, 10, 0, 20)
        descLbl.BackgroundTransparency = 1
        descLbl.Text = L(opt.DescKey)
        descLbl.TextColor3 = Color3.fromRGB(170, 170, 175)
        descLbl.TextXAlignment = Enum.TextXAlignment.Left
        descLbl.Font = Enum.Font.Gotham
        descLbl.TextSize = 9
        descLbl.ZIndex = 10
        descLbl.Parent = itemBtn

        RegisterLocalizer(function()
            nameLbl.Text = L(opt.LabelKey)
            descLbl.Text = L(opt.DescKey)
        end)

        local checkBox = Instance.new("Frame")
        checkBox.Size = UDim2.fromOffset(18, 18)
        checkBox.Position = UDim2.new(1, -26, 0.5, -9)
        checkBox.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
        checkBox.ZIndex = 10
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
        checkMark.ZIndex = 10
        checkMark.Parent = checkBox

        optionVisuals[opt.Id] = {
            Btn = itemBtn,
            Box = checkBox,
            Mark = checkMark
        }

        itemBtn.MouseButton1Click:Connect(function()
            PlayClickSound(1.12)
            Settings.GhostShootPriority = opt.Id
            LockedTargetModel = nil
            LockedTargetUntil = 0
            refreshPriorityUI()
            if Settings.AutoShoot and Settings.AutoShootGhostZombie then
                ScanWorld()
            end
        end)
    end

    refreshPriorityUI()
    RegisterLocalizer(function()
        tLabel.Text = L("GhostShootTitle")
        refreshPriorityUI()
    end)

    local function setMainState(newVal)
        state = newVal
        Settings.AutoShootGhostZombie = state
        LockedTargetModel = nil
        LockedTargetUntil = 0
        pill.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(45, 45, 50)
        knob.Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        knob.BackgroundColor3 = state and Color3.fromRGB(15, 15, 17) or Color3.fromRGB(235, 235, 235)
        if state then ScanWorld() end
    end

    pill.MouseButton1Click:Connect(function()
        local nextState = not state
        PlayClickSound(nextState and 1.15 or 0.94)
        setMainState(nextState)
    end)

    local expanded = false
    subBtn.MouseButton1Click:Connect(function()
        expanded = not expanded
        PlayClickSound(expanded and 1.10 or 0.96)
        subPanel.Visible = expanded
        subBtn.Text = expanded and "▴" or "▾"
    end)
end

local function createAnimalSubMenu(parent, order)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 0)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.LayoutOrder = order
    container.BackgroundTransparency = 1
    container.ZIndex = 8
    container.Parent = parent

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = container

    local triggerBtn = Instance.new("TextButton")
    triggerBtn.Size = UDim2.new(1, 0, 0, 44)
    triggerBtn.LayoutOrder = 1
    triggerBtn.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
    triggerBtn.BackgroundTransparency = 0.36
    triggerBtn.Text = ""
    triggerBtn.AutoButtonColor = false
    triggerBtn.ZIndex = 8
    triggerBtn.Parent = container
    addCorner(triggerBtn, 7)
    addStroke(triggerBtn, Color3.fromRGB(230, 230, 235), 1.1, 0.35)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -90, 0, 18)
    titleLbl.Position = UDim2.new(0, 10, 0, 4)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = L("AnimalMenuTitle")
    titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Font = Enum.Font.GothamSemibold
    titleLbl.TextSize = 12
    titleLbl.ZIndex = 9
    titleLbl.Parent = triggerBtn

    local statusLbl = Instance.new("TextLabel")
    statusLbl.Size = UDim2.new(1, -90, 0, 16)
    statusLbl.Position = UDim2.new(0, 10, 0, 23)
    statusLbl.BackgroundTransparency = 1
    statusLbl.Text = L("AnimalNone")
    statusLbl.TextColor3 = Color3.fromRGB(175, 175, 180)
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.Font = Enum.Font.Gotham
    statusLbl.TextSize = 10
    statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
    statusLbl.ZIndex = 9
    statusLbl.Parent = triggerBtn

    local arrowLbl = Instance.new("TextLabel")
    arrowLbl.Size = UDim2.fromOffset(24, 24)
    arrowLbl.Position = UDim2.new(1, -30, 0.5, -12)
    arrowLbl.BackgroundTransparency = 1
    arrowLbl.Text = "▾"
    arrowLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    arrowLbl.Font = Enum.Font.GothamBold
    arrowLbl.TextSize = 14
    arrowLbl.ZIndex = 9
    arrowLbl.Parent = triggerBtn

    local subPanel = Instance.new("Frame")
    subPanel.Size = UDim2.new(1, 0, 0, 0)
    subPanel.AutomaticSize = Enum.AutomaticSize.Y
    subPanel.LayoutOrder = 2
    subPanel.BackgroundColor3 = Color3.fromRGB(14, 14, 16)
    subPanel.BackgroundTransparency = 0.42
    subPanel.Visible = false
    subPanel.ZIndex = 8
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

    local itemLabels = {}

    local function refreshSelectedSummary()
        local chosen = {}
        for _, key in ipairs(AnimalDisplayOrder) do
            if SelectedAnimals[key] then table.insert(chosen, GetAnimalTag(key)) end
        end
        statusLbl.Text = (#chosen == 0) and L("AnimalNone") or (L("AnimalActivePrefix") .. table.concat(chosen, ", "))
    end

    RegisterLocalizer(function()
        titleLbl.Text = L("AnimalMenuTitle")
        for key, lbl in pairs(itemLabels) do
            lbl.Text = GetAnimalTag(key)
        end
        refreshSelectedSummary()
    end)

    for idx, animalKey in ipairs(AnimalDisplayOrder) do
        local animalInfo = AnimalRegistry[animalKey]

        local itemBtn = Instance.new("TextButton")
        itemBtn.Size = UDim2.new(1, 0, 0, 34)
        itemBtn.LayoutOrder = idx
        itemBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 25)
        itemBtn.BackgroundTransparency = 0.32
        itemBtn.Text = ""
        itemBtn.AutoButtonColor = false
        itemBtn.ZIndex = 9
        itemBtn.Parent = subPanel
        addCorner(itemBtn, 6)
        addStroke(itemBtn, Color3.fromRGB(210, 210, 215), 0.9, 0.55)

        local colorDot = Instance.new("Frame")
        colorDot.Size = UDim2.fromOffset(10, 10)
        colorDot.Position = UDim2.new(0, 10, 0.5, -5)
        colorDot.BackgroundColor3 = animalInfo.Color
        colorDot.BorderSizePixel = 0
        colorDot.ZIndex = 10
        colorDot.Parent = itemBtn
        addCorner(colorDot, 5)

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Size = UDim2.new(1, -60, 1, 0)
        nameLbl.Position = UDim2.new(0, 28, 0, 0)
        nameLbl.BackgroundTransparency = 1
        nameLbl.Text = GetAnimalTag(animalKey)
        nameLbl.TextColor3 = Color3.fromRGB(240, 240, 245)
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left
        nameLbl.Font = Enum.Font.GothamMedium
        nameLbl.TextSize = 12
        nameLbl.ZIndex = 10
        nameLbl.Parent = itemBtn
        itemLabels[animalKey] = nameLbl

        local checkBox = Instance.new("Frame")
        checkBox.Size = UDim2.fromOffset(18, 18)
        checkBox.Position = UDim2.new(1, -26, 0.5, -9)
        checkBox.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
        checkBox.ZIndex = 10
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
        checkMark.ZIndex = 10
        checkMark.Parent = checkBox

        itemBtn.MouseButton1Click:Connect(function()
            local enabled = not (SelectedAnimals[animalKey] == true)
            PlayClickSound(enabled and 1.15 or 0.94)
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
        PlayClickSound(expanded and 1.10 or 0.96)
        subPanel.Visible = expanded
        arrowLbl.Text = expanded and "▴" or "▾"
    end)
end

local function createLanguageCollapsible(parent, order)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 0)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.LayoutOrder = order
    container.BackgroundTransparency = 1
    container.ZIndex = 8
    container.Parent = parent

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = container

    local triggerBtn = Instance.new("TextButton")
    triggerBtn.Size = UDim2.new(1, 0, 0, 44)
    triggerBtn.LayoutOrder = 1
    triggerBtn.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
    triggerBtn.BackgroundTransparency = 0.36
    triggerBtn.Text = ""
    triggerBtn.AutoButtonColor = false
    triggerBtn.ZIndex = 8
    triggerBtn.Parent = container
    addCorner(triggerBtn, 7)
    addStroke(triggerBtn, Color3.fromRGB(230, 230, 235), 1.1, 0.35)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -60, 0, 18)
    titleLbl.Position = UDim2.new(0, 10, 0, 4)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = L("LangMenuTitle")
    titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Font = Enum.Font.GothamSemibold
    titleLbl.TextSize = 12
    titleLbl.ZIndex = 9
    titleLbl.Parent = triggerBtn

    local statusLbl = Instance.new("TextLabel")
    statusLbl.Size = UDim2.new(1, -60, 0, 16)
    statusLbl.Position = UDim2.new(0, 10, 0, 23)
    statusLbl.BackgroundTransparency = 1
    statusLbl.Text = L("LangSubPrefix") .. (CurrentLang == "EN" and "English (EN)" or "ไทย (TH)")
    statusLbl.TextColor3 = Color3.fromRGB(175, 175, 180)
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.Font = Enum.Font.Gotham
    statusLbl.TextSize = 10
    statusLbl.ZIndex = 9
    statusLbl.Parent = triggerBtn

    local arrowLbl = Instance.new("TextLabel")
    arrowLbl.Size = UDim2.fromOffset(24, 24)
    arrowLbl.Position = UDim2.new(1, -30, 0.5, -12)
    arrowLbl.BackgroundTransparency = 1
    arrowLbl.Text = "▾"
    arrowLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    arrowLbl.Font = Enum.Font.GothamBold
    arrowLbl.TextSize = 14
    arrowLbl.ZIndex = 9
    arrowLbl.Parent = triggerBtn

    local subPanel = Instance.new("Frame")
    subPanel.Size = UDim2.new(1, 0, 0, 0)
    subPanel.AutomaticSize = Enum.AutomaticSize.Y
    subPanel.LayoutOrder = 2
    subPanel.BackgroundColor3 = Color3.fromRGB(14, 14, 16)
    subPanel.BackgroundTransparency = 0.42
    subPanel.Visible = false
    subPanel.ZIndex = 8
    subPanel.Parent = container
    addCorner(subPanel, 7)
    addStroke(subPanel, Color3.fromRGB(235, 235, 235), 1.1, 0.3)

    local subPad = Instance.new("UIPadding")
    subPad.PaddingTop = UDim.new(0, 7)
    subPad.PaddingBottom = UDim.new(0, 7)
    subPad.PaddingLeft = UDim.new(0, 7)
    subPad.PaddingRight = UDim.new(0, 7)
    subPad.Parent = subPanel

    local subList = Instance.new("UIListLayout")
    subList.Padding = UDim.new(0, 5)
    subList.SortOrder = Enum.SortOrder.LayoutOrder
    subList.Parent = subPanel

    local options = {
        { Code = "TH", TitleKey = "THOptionTitle", DescKey = "THOptionDesc" },
        { Code = "EN", TitleKey = "ENOptionTitle", DescKey = "ENOptionDesc" }
    }

    local visuals = {}

    local function refreshLangUI()
        titleLbl.Text = L("LangMenuTitle")
        statusLbl.Text = L("LangSubPrefix") .. (CurrentLang == "EN" and "English (EN)" or "ไทย (TH)")
        for code, vis in pairs(visuals) do
            local active = (code == CurrentLang)
            vis.NameLbl.Text = L(vis.TitleKey)
            vis.DescLbl.Text = L(vis.DescKey)
            vis.Btn.BackgroundColor3 = active and Color3.fromRGB(32, 32, 36) or Color3.fromRGB(22, 22, 25)
            vis.Box.BackgroundColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(30, 30, 34)
            vis.Mark.Visible = active
        end
    end

    for idx, opt in ipairs(options) do
        local itemBtn = Instance.new("TextButton")
        itemBtn.Size = UDim2.new(1, 0, 0, 38)
        itemBtn.LayoutOrder = idx
        itemBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 25)
        itemBtn.BackgroundTransparency = 0.32
        itemBtn.Text = ""
        itemBtn.AutoButtonColor = false
        itemBtn.ZIndex = 9
        itemBtn.Parent = subPanel
        addCorner(itemBtn, 6)
        addStroke(itemBtn, Color3.fromRGB(210, 210, 215), 0.9, 0.55)

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Size = UDim2.new(1, -40, 0, 17)
        nameLbl.Position = UDim2.new(0, 10, 0, 3)
        nameLbl.BackgroundTransparency = 1
        nameLbl.Text = L(opt.TitleKey)
        nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left
        nameLbl.Font = Enum.Font.GothamSemibold
        nameLbl.TextSize = 11
        nameLbl.ZIndex = 10
        nameLbl.Parent = itemBtn

        local descLbl = Instance.new("TextLabel")
        descLbl.Size = UDim2.new(1, -40, 0, 14)
        descLbl.Position = UDim2.new(0, 10, 0, 20)
        descLbl.BackgroundTransparency = 1
        descLbl.Text = L(opt.DescKey)
        descLbl.TextColor3 = Color3.fromRGB(170, 170, 175)
        descLbl.TextXAlignment = Enum.TextXAlignment.Left
        descLbl.Font = Enum.Font.Gotham
        descLbl.TextSize = 9
        descLbl.ZIndex = 10
        descLbl.Parent = itemBtn

        local checkBox = Instance.new("Frame")
        checkBox.Size = UDim2.fromOffset(18, 18)
        checkBox.Position = UDim2.new(1, -26, 0.5, -9)
        checkBox.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
        checkBox.ZIndex = 10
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
        checkMark.ZIndex = 10
        checkMark.Parent = checkBox

        visuals[opt.Code] = {
            Btn = itemBtn,
            NameLbl = nameLbl,
            DescLbl = descLbl,
            TitleKey = opt.TitleKey,
            DescKey = opt.DescKey,
            Box = checkBox,
            Mark = checkMark
        }

        itemBtn.MouseButton1Click:Connect(function()
            PlayClickSound(1.14)
            ApplyLanguage(opt.Code)
        end)
    end

    refreshLangUI()
    RegisterLocalizer(refreshLangUI)

    local expanded = false
    triggerBtn.MouseButton1Click:Connect(function()
        expanded = not expanded
        PlayClickSound(expanded and 1.10 or 0.96)
        subPanel.Visible = expanded
        arrowLbl.Text = expanded and "▴" or "▾"
    end)
end

-- ==========================================
-- 8. POPULATE TABS
-- ==========================================
local GeneralPage = createTab("General", "TabGeneral", "⚙", 1)
local ESPPage = createTab("ESP", "TabESP", "👁", 2)
local PlayerPage = createTab("Player", "TabPlayer", "🧑", 3)
local SettingsPage = createTab("Settings", "TabSettings", "🛠", 4)

local CombatCard = createCard(GeneralPage, "CombatCard", 1)

createToggle(CombatCard, "ChopTitle", "ChopDesc", false, 1, function(state)
    Settings.AutoChopTree = state
    LastChopTick = 0
    if state then EnsureGatherCache() end
end)

createToggle(CombatCard, "MineTitle", "MineDesc", false, 2, function(state)
    Settings.AutoMineRock = state
    LastMineTick = 0
    if state then EnsureGatherCache() end
end)

createToggle(CombatCard, "ShootTitle", "ShootDesc", Settings.AutoShoot, 3, function(state)
    Settings.AutoShoot = state
    LockedTargetModel = nil
    LockedTargetUntil = 0
    if state then ScanWorld() end
end)

createGhostShootCollapsible(CombatCard, 4)

createToggle(CombatCard, "ShootAnimalTitle", "ShootAnimalDesc", Settings.AutoShootAnimal, 5, function(state)
    Settings.AutoShootAnimal = state
    LockedTargetModel = nil
    LockedTargetUntil = 0
    if state then ScanWorld() end
end)

createSlider(CombatCard, "ShootRangeTitle", 10, 300, Settings.ShootRange, " m", 6, function(val)
    Settings.ShootRange = val
end)

local FOVCard = createCard(GeneralPage, "FOVCard", 2)

createToggle(FOVCard, "ShowFOVTitle", "ShowFOVDesc", false, 1, function(state)
    Settings.ShowFOV = state
    UpdateFOVCircleVisual()
end)

createSlider(FOVCard, "FOVRadiusTitle", 20, 450, Settings.FOVRadius, " px", 2, function(val)
    Settings.FOVRadius = val
    UpdateFOVCircleVisual()
end)

local AnimalCard = createCard(ESPPage, "AnimalCard", 1)
createAnimalSubMenu(AnimalCard, 1)

local LocationCard = createCard(ESPPage, "LocationCard", 2)
createToggle(LocationCard, "TreasureTitle", "TreasureDesc", false, 1, function(state)
    Settings.ESP_Treasure = state
    if state then ScanWorld() else ClearBucketESP("Treasure") end
end)

createToggle(LocationCard, "GhostESPTitle", "GhostESPDesc", false, 2, function(state)
    Settings.ESP_Ghost = state
    if state then ScanWorld() else ClearBucketESP("Ghost") end
end)

createToggle(LocationCard, "SpawnTitle", "SpawnDesc", false, 3, function(state)
    Settings.ESP_SpawnHouse = state
    if state then ScanWorld() else ClearBucketESP("SpawnHouse") end
end)

createToggle(LocationCard, "DistTitle", "DistDesc", true, 4, function(state)
    Settings.ShowDistance = state
end)

-- ==========================================
-- DUMP: เก็บชื่อ Value / Attribute / GUI ของสติและสเตมิน่า เพื่อส่งให้ผู้ช่วยดู
-- ==========================================
local function DumpStatInfo()
    local lines = {}
    local function add(s)
        table.insert(lines, s)
    end

    local hasGc = type(rawget(_G, "getgc") or (type(getgc) == "function" and getgc or nil)) == "function"
    local hasGetConn = type(rawget(_G, "getconnections") or (type(getconnections) == "function" and getconnections or nil)) == "function"
    local setClipFn = rawget(_G, "setclipboard") or (type(setclipboard) == "function" and setclipboard or nil)
    local toClipFn = rawget(_G, "toclipboard") or (type(toclipboard) == "function" and toclipboard or nil)
    local writeFileFn = rawget(_G, "writefile") or (type(writefile) == "function" and writefile or nil)
    local hasClip = type(setClipFn) == "function" or type(toClipFn) == "function"

    add("== SNOW HUB DUMP ==")
    add("getgc=" .. tostring(hasGc) .. " getconnections=" .. tostring(hasGetConn) .. " setclipboard=" .. tostring(hasClip))
    add("GC hits=" .. tostring(#GcHits))
    for i, hit in ipairs(GcHits) do
        if i > 20 then break end
        local okV, curV = SafeCall(rawget, hit.t, hit.key)
        add(string.format("  gc %s.%s (%s) = %s", hit.group, hit.key, hit.kind, tostring(okV and curV or nil)))
    end

    local function dumpAttrs(inst, label)
        if not inst then return end
        SafeCall(function()
            for name, val in pairs(inst:GetAttributes()) do
                add(string.format("ATTR %s.%s = %s", label, name, tostring(val)))
            end
        end)
    end

    local char = LocalPlayer and LocalPlayer.Character
    dumpAttrs(LocalPlayer, "Player")
    dumpAttrs(char, "Character")
    dumpAttrs(char and char:FindFirstChildOfClass("Humanoid"), "Humanoid")

    local function dumpValues(root, label)
        if not root then return end
        local n = 0
        SafeCall(function()
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("ValueBase") and n < 80 then
                    n += 1
                    add(string.format("VALUE %s: %s [%s] = %s", label, d:GetFullName(), d.ClassName, tostring(d.Value)))
                end
            end
        end)
    end
    dumpValues(LocalPlayer, "Player")
    dumpValues(char, "Character")

    local playerGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if playerGui then
        local n = 0
        SafeCall(function()
            for _, d in ipairs(playerGui:GetDescendants()) do
                if (IsSanityName(d.Name) or IsStaminaName(d.Name)) and not IsCustomHubGui(d) and n < 60 then
                    n += 1
                    local extra = ""
                    if d:IsA("GuiObject") then
                        extra = " size=" .. tostring(d.Size) .. " abs=" .. tostring(d.AbsoluteSize)
                    end
                    if d:IsA("TextLabel") or d:IsA("TextButton") then
                        extra = extra .. " text=" .. tostring(d.Text)
                    end
                    add("GUI " .. d:GetFullName() .. " [" .. d.ClassName .. "]" .. extra)
                end
            end
        end)
    end

    local text = table.concat(lines, "\n")
    SafeCall(function() print(text) end)
    SafeCall(function()
        if type(setClipFn) == "function" then
            setClipFn(text)
        elseif type(toClipFn) == "function" then
            toClipFn(text)
        end
    end)
    SafeCall(function()
        if type(writeFileFn) == "function" then
            writeFileFn("SnowHub_Dump.txt", text)
        end
    end)
    SafeCall(function()
        local starter = game:GetService("StarterGui")
        if starter then
            starter:SetCore("SendNotification", {
                Title = "SNOW HUB",
                Text = "Dump copied (clipboard / SnowHub_Dump.txt)",
                Duration = 5
            })
        end
    end)
end

local VisualCard = createCard(PlayerPage, "VisualCard", 1)

createToggle(VisualCard, "SanityTitle", "SanityDesc", false, 1, function(state)
    Settings.NoSanityDrain = state
    if state then ApplyNoSanityDrain() end
end)

createToggle(VisualCard, "StaminaTitle", "StaminaDesc", false, 2, function(state)
    Settings.NoStaminaDrain = state
    if state then ApplyNoStaminaDrain() end
end)

do
    local setDumpState
    local _
    _, setDumpState = createToggle(VisualCard, "DumpTitle", "DumpDesc", false, 90, function(state)
        if state then
            DumpStatInfo()
            SafeCall(function()
                task.delay(0.8, function()
                    if setDumpState then setDumpState(false) end
                end)
            end)
        end
    end)
end

createToggle(VisualCard, "NoFogTitle", "NoFogDesc", false, 3, function(state)
    Settings.NoFog = state
    if state then ApplyNoFog() else RestoreFog() end
end)

createToggle(VisualCard, "FullbrightTitle", "FullbrightDesc", false, 4, function(state)
    Settings.Fullbright = state
    if state then ApplyNightFullbright() else RestoreFullbright() end
end)

local LangSettingsCard = createCard(SettingsPage, "LangCard", 1)
createLanguageCollapsible(LangSettingsCard, 1)

SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
    local q = SearchInput.Text:lower()
    for tabKey, navData in pairs(NavButtons) do
        local localizedName = L(navData.LangKey):lower()
        navData.Button.Visible = (q == "" or tabKey:lower():find(q, 1, true) ~= nil or localizedName:find(q, 1, true) ~= nil)
    end
end)

ApplyLanguage("TH")
setActiveTab("General")
MainFrame.Visible = true
ReopenBtn.Visible = false
KeepMobileTouchControlsHealthy()
PlayClickSound(1.08)
end

local started = SafeCall(function()
    if type(task) == "table" and type(task.spawn) == "function" then
        task.spawn(function()
            SafeCall(StartSnowHubMain)
        end)
    else
        coroutine.wrap(function()
            SafeCall(StartSnowHubMain)
        end)()
    end
end)

if not started then
    SafeCall(StartSnowHubMain)
end
