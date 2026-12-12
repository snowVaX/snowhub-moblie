--[[
    SNOW HUB - Mobile Edition (Circle Reopen Button + Collapsible Language Switcher [TH/EN, Default TH] + Boosted Click Sound Feedback + No Auto Cook + Fixed BrandBadge)
]]

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = pcall(function() return game:GetService("ReplicatedStorage") end) and game:GetService("ReplicatedStorage") or nil
local LocalPlayer = Players.LocalPlayer

-- ตัวเก็บค่าร่วม: executor มือถือบางตัวไม่มี getgenv จึงใช้ _G หรือตารางว่างแทน (กัน error attempt to call a nil value)
local SnowEnv = {}
do
    local ok, env = pcall(function()
        if getgenv then
            return getgenv()
        end
        return nil
    end)
    if ok and type(env) == "table" then
        SnowEnv = env
    elseif type(_G) == "table" then
        SnowEnv = _G
    end
end

do
local function ResolveGuiParent()
    local ok, res = pcall(function()
        if gethui then
            local h = gethui()
            if h then return h end
        end
        return nil
    end)
    if ok and res then return res end

    local okCore, coreGui = pcall(function() return game:GetService("CoreGui") end)
    if okCore and coreGui then
        local testOk = pcall(function()
            local f = Instance.new("Folder")
            f.Name = "SnowGuiTest"
            f.Parent = coreGui
            f:Destroy()
        end)
        if testOk then return coreGui end
    end

    return LocalPlayer:WaitForChild("PlayerGui", 10)
end

if not SnowEnv.ProtectedGui then
    SnowEnv.ProtectedGui = ResolveGuiParent()
end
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
    local ok, soundSvc = pcall(function()
        return game:GetService("SoundService")
    end)
    if ok and soundSvc then return soundSvc end
    return SnowEnv.ProtectedGui
end

local function EnsureClickSound()
    if ClickSoundInstance and ClickSoundInstance.Parent then
        return ClickSoundInstance
    end

    local ok, s = pcall(function()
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
    local now = tick()
    if now - LastClickSoundTick < ClickSoundConfig.Cooldown then return end
    LastClickSoundTick = now

    local s = EnsureClickSound()
    if not s then return end

    pcall(function()
        s.Volume = ClickSoundConfig.Volume
        s.PlaybackSpeed = customSpeed or ClickSoundConfig.PlaybackSpeed
        s.TimePosition = 0

        if not s.IsLoaded and ActiveClickIndex < #ClickSoundConfig.SoundIds then
            ActiveClickIndex = ActiveClickIndex + 1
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

task.spawn(function()
    task.wait(0.2)
    EnsureClickSound()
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
        TabCooking = "ทำอาหาร",
        CookCard = "ทำอาหารและจุดไฟ (Cooking)",
        AutoCookTitle = "ทำอาหารออโต้ (Auto Cook)",
        AutoCookDesc = "หลอดแดงด้านแรกถึงเขียว = กลับด้าน / หลอดด้าน 2 ถึงเขียว = หยิบ",
        AutoFireTitle = "จุดไฟออโต้ (Auto Light Fire)",
        AutoFireDesc = "กดปุ่มสีส้มที่ขึ้นกลางจอในมินิเกมจุดไฟให้อัตโนมัติ",
        CookDumpTitle = "เก็บข้อมูลหน้าทำอาหาร (Dump)",
        CookDumpDesc = "กดแล้วมีเวลา 6 วิ ให้ย่อเมนูและเปิดหน้าทำอาหาร ระบบจะคัดลอกข้อมูลให้",

        CombatCard = "ตัดไม้ ขุดหิน และยิงออโต้",
        ChopTitle = "ตัดไม้ออโต้ (Auto Chop Tree)",
        ChopDesc = "ถือมีดพร้าแล้วอยู่ใกล้ต้นไม้ ระบบจะตัดให้ออโต้แบบลื่นๆ",
        MineTitle = "ขุดหินออโต้ (Auto Mine Rock)",
        MineDesc = "ถือที่ขุดแล้วอยู่ใกล้หิน ระบบจะขุดให้ออโต้แบบลื่นๆ",
        FarmCard = "Farm เหล็ก (Farm Iron)",
        FarmIronTitle = "ฟาร์มเหล็กออโต้ (Auto Farm Iron)",
        FarmIronDesc = "เดินหาหิน ถือพิคแอกซ์ แล้วทุบทีละครั้งทุก 2-3 วินาที",
        FarmIronName = "เหล็ก",
        FarmMysticName = "แร่เหล็กมิสติก",
        FarmRangeTitle = "ระยะหาหิน (Farm Range)",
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
        AntiStunTitle = "กันสตั้น (Anti-Stun)",
        AntiStunDesc = "ไม่ให้ตัวละครค้าง/เดินไม่ได้/ล้มเมื่อโดนสตั้น (ถ้าเซิร์ฟเวอร์ล็อกอาจไม่ได้ผล)",
        ViewCard = "การมองเห็น",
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
        TabCooking = "Cooking",
        CookCard = "Cooking & Fire",
        AutoCookTitle = "Auto Cook",
        AutoCookDesc = "Flip when side 1 bar reaches green / take when side 2 reaches green",
        AutoFireTitle = "Auto Light Fire",
        AutoFireDesc = "Auto-clicks the orange buttons in the fire minigame",
        CookDumpTitle = "Dump cooking UI",
        CookDumpDesc = "6s delay: hide the hub and open the cooking panel, then info is copied",

        CombatCard = "Auto Chop, Mine & Auto Shoot",
        ChopTitle = "Auto Chop Tree",
        ChopDesc = "Hold a machete near trees to chop automatically",
        MineTitle = "Auto Mine Rock",
        MineDesc = "Hold a pickaxe near rocks to mine automatically",
        FarmCard = "Farm Iron",
        FarmIronTitle = "Auto Farm Iron",
        FarmIronDesc = "Walks to rocks with a pickaxe and mines one hit every 2-3 seconds",
        FarmIronName = "Iron",
        FarmMysticName = "Mystic Iron",
        FarmRangeTitle = "Farm Range",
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
        AntiStunTitle = "Anti-Stun",
        AntiStunDesc = "Prevent being frozen/unable to move when stunned",
        ViewCard = "Visibility",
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
    pcall(fn)
end

local function ApplyLanguage(langCode)
    if langCode ~= "TH" and langCode ~= "EN" then return end
    CurrentLang = langCode
    for _, fn in ipairs(UILocalizers) do
        pcall(fn)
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
    FarmIron = false,
    AutoCook = false,
    AutoFire = false,
    AntiStun = false,
    FarmIronRange = 150,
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

    pcall(function()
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

do
local TouchGuiPlayerGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
if TouchGuiPlayerGui then
    TouchGuiPlayerGui.ChildAdded:Connect(function(child)
        if child.Name == "TouchGui" or child.Name == "TouchControlGui" then
            task.defer(KeepMobileTouchControlsHealthy)
            task.delay(0.15, KeepMobileTouchControlsHealthy)
        end
    end)
end
end

-- ==========================================
-- SANITY LOCK SYSTEM
-- ==========================================
local MaxStatByHolder = {}
local HookedSanityObjects = {}
local LastStatRemoteTick = 0

-- แคชของค่าที่เจอ เพื่อบังคับค่าได้ทุกเฟรมโดยไม่ต้องสแกนใหม่ทุกครั้ง
local SanityValueCache = {}       -- [Int/NumberValue] = ค่าสูงสุด
local SanityDrainValueCache = {}  -- [Int/NumberValue ที่เป็นอัตราลด] = true
local SanityAttrCache = {}        -- [Instance] = { [ชื่อ attribute] = ค่าสูงสุด }
local SanityDrainAttrCache = {}   -- [Instance] = { [ชื่อ attribute] = true }

local function IsSanityName(name)
    if type(name) ~= "string" then return false end
    local lower = name:lower()
    return lower:find("sanity", 1, true) ~= nil
        or lower:find("sane", 1, true) ~= nil
        or lower:find("mental", 1, true) ~= nil
        or lower:find("สติ", 1, true) ~= nil
end

-- แยกชนิดชื่อ: stat = ค่าสติจริง, max = ค่าสูงสุด, drain = อัตราลด (ตั้งเป็น 0), ignore = อื่นๆ ห้ามแตะ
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
        pcall(function() valObj.Value = 0 end)
        pcall(function()
            valObj:GetPropertyChangedSignal("Value"):Connect(function()
                if Settings.NoSanityDrain and valObj.Value ~= 0 then
                    pcall(function() valObj.Value = 0 end)
                end
            end)
        end)
    elseif kind == "stat" then
        local maxv = FindSiblingMax(valObj) or GuessMax(valObj.Value, valObj:IsA("IntValue"))
        SanityValueCache[valObj] = maxv
        MaxStatByHolder["Sanity_" .. tostring(valObj:GetDebugId())] = maxv
        if valObj.Value < maxv then
            pcall(function() valObj.Value = maxv end)
        end
        if not HookedSanityObjects[valObj] then
            HookedSanityObjects[valObj] = true
            pcall(function()
                valObj:GetPropertyChangedSignal("Value"):Connect(function()
                    if Settings.NoSanityDrain and valObj.Parent then
                        local m = SanityValueCache[valObj]
                        if m and tonumber(valObj.Value) and valObj.Value < m then
                            pcall(function() valObj.Value = m end)
                        end
                    end
                end)
            end)
        end
    end
end

local function RegisterSanityAttributes(inst)
    if not inst then return end
    pcall(function()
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
                                pcall(function() inst:SetAttribute(attrName, 0) end)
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
                                pcall(function() inst:SetAttribute(attrName, m) end)
                            end
                        end)
                    end
                end
            end
        end
    end)
end

-- บังคับค่าที่แคชไว้ให้เต็มทุกครั้งที่เรียก (เรียกทุกเฟรมได้ เพราะเบา)
local function EnforceSanityCache()
    for obj, maxv in pairs(SanityValueCache) do
        if obj.Parent then
            local ok, v = pcall(function() return obj.Value end)
            if ok and tonumber(v) then
                if v > maxv then
                    SanityValueCache[obj] = v
                elseif v < maxv then
                    pcall(function() obj.Value = maxv end)
                end
            end
        else
            SanityValueCache[obj] = nil
        end
    end

    for obj in pairs(SanityDrainValueCache) do
        if obj.Parent then
            pcall(function()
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
                        pcall(function() inst:SetAttribute(name, maxv) end)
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
                    pcall(function() inst:SetAttribute(name, 0) end)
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

    pcall(function()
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
    local now = tick()
    if now - LastStatRemoteTick < 0.45 then return end
    LastStatRemoteTick = now

    for _, rootObj in ipairs({LocalPlayer and LocalPlayer.Character, LocalPlayer, ReplicatedStorage}) do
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
            local v = rawget(hit.t, hit.key)
            if type(v) == "number" then
                if hit.kind == "drain" then
                    if v ~= 0 then pcall(rawset, hit.t, hit.key, 0) end
                else
                    if v > hit.max then
                        hit.max = v
                    elseif v < hit.max then
                        pcall(rawset, hit.t, hit.key, hit.max)
                    end
                end
            end
        end
    end
end

local function ScanGcStats()
    if not getgc then return end
    if not (Settings.NoSanityDrain or Settings.NoStaminaDrain) then return end
    local now = tick()
    if now - LastGcScan < 2 then return end
    LastGcScan = now
    if #GcHits > 400 then return end

    pcall(function()
        for _, t in ipairs(getgc(true)) do
            if type(t) == "table" then
                for _, entry in ipairs(GcKeyList) do
                    local key, kind, group = entry[1], entry[2], entry[3]
                    if GcGroupEnabled(group) then
                        local v = rawget(t, key)
                        if type(v) == "number" and not (GcSeen[t] and GcSeen[t][key]) then
                            local maxv = nil
                            if kind == "stat" then
                                for _, mk in ipairs(GcMaxKeys[group]) do
                                    local m = rawget(t, mk)
                                    if type(m) == "number" and m > 0 then maxv = m break end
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
                        pcall(function() desc.Value = maxStr .. "/" .. maxStr end)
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
        pcall(function() scanRoot(ReplicatedStorage) end)
    end
end

local function ApplyNoSanityDrain()
    if not Settings.NoSanityDrain then return end

    -- บังคับค่าทุกครั้งที่ถูกเรียก (ทุกเฟรม)
    EnforceSanityCache()
    EnforceGcHits()

    local nowApply = tick()
    if nowApply - LastSanityApply < 0.5 then return end
    LastSanityApply = nowApply

    local scanRep = (nowApply - LastSanityRepScan) >= 2
    if scanRep then LastSanityRepScan = nowApply end

    pcall(ScanSanityTargets, scanRep)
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
        pcall(function() valObj.Value = 0 end)
        pcall(function()
            valObj:GetPropertyChangedSignal("Value"):Connect(function()
                if Settings.NoStaminaDrain and valObj.Value ~= 0 then
                    pcall(function() valObj.Value = 0 end)
                end
            end)
        end)
    elseif kind == "stat" then
        local maxv = FindStaminaSiblingMax(valObj) or GuessMax(valObj.Value, valObj:IsA("IntValue"))
        StaminaValueCache[valObj] = maxv
        if valObj.Value < maxv then
            pcall(function() valObj.Value = maxv end)
        end
        if not StaminaHooked[valObj] then
            StaminaHooked[valObj] = true
            pcall(function()
                valObj:GetPropertyChangedSignal("Value"):Connect(function()
                    if Settings.NoStaminaDrain and valObj.Parent then
                        local m = StaminaValueCache[valObj]
                        if m and tonumber(valObj.Value) and valObj.Value < m then
                            pcall(function() valObj.Value = m end)
                        end
                    end
                end)
            end)
        end
    end
end

local function RegisterStaminaAttributes(inst)
    if not inst then return end
    pcall(function()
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
                                pcall(function() inst:SetAttribute(attrName, 0) end)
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
                                pcall(function() inst:SetAttribute(attrName, m) end)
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
            local ok, v = pcall(function() return obj.Value end)
            if ok and tonumber(v) then
                if v > maxv then
                    StaminaValueCache[obj] = v
                elseif v < maxv then
                    pcall(function() obj.Value = maxv end)
                end
            end
        else
            StaminaValueCache[obj] = nil
        end
    end

    for obj in pairs(StaminaDrainValueCache) do
        if obj.Parent then
            pcall(function()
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
                        pcall(function() inst:SetAttribute(name, maxv) end)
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
                    pcall(function() inst:SetAttribute(name, 0) end)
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

    pcall(function()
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
        pcall(function() scanRoot(ReplicatedStorage) end)
    end
end

local function ApplyNoStaminaDrain()
    if not Settings.NoStaminaDrain then return end

    EnforceStaminaCache()
    EnforceGcHits()

    local nowApply = tick()
    if nowApply - LastStaminaApply < 0.5 then return end
    LastStaminaApply = nowApply

    local scanRep = (nowApply - LastStaminaRepScan) >= 2
    if scanRep then LastStaminaRepScan = nowApply end

    pcall(ScanStaminaTargets, scanRep)
    ScanGcStats()
    EnforceStaminaCache()
    LockStaminaGuiBars()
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
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
        Lighting.ExposureCompensation = 0.8
        Lighting.Ambient = Color3.fromRGB(235, 235, 240)
        Lighting.OutdoorAmbient = Color3.fromRGB(240, 240, 245)

        if not SnowBrightCC or not SnowBrightCC.Parent then
            SnowBrightCC = Lighting:FindFirstChild("SnowSteadyFullbright")
            if not SnowBrightCC then
                SnowBrightCC = Instance.new("ColorCorrectionEffect")
                SnowBrightCC.Name = "SnowSteadyFullbright"
                SnowBrightCC.Parent = Lighting
            end
        end
        SnowBrightCC.Brightness = 0.12
        SnowBrightCC.Contrast = 0.1
        SnowBrightCC.Saturation = 0.05
        SnowBrightCC.TintColor = Color3.fromRGB(255, 255, 255)
        SnowBrightCC.Enabled = true

        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("Atmosphere") then
                v.Density = 0; v.Haze = 0
            elseif v:IsA("BlurEffect") or v:IsA("DepthOfFieldEffect") then
                v.Enabled = false
            elseif v:IsA("ColorCorrectionEffect") and v ~= SnowBrightCC and v.Brightness < 0 then
                v.Brightness = 0
            end
        end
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

do
    local lastWS, lastJP, lastJH = 16, 50, 7.2
    local stunNames = {"stun","stunned","freeze","frozen","paralyze","paralyzed","ragdoll","knockdown","knockeddown","immobilized","rooted","slow"}
    RunService.Heartbeat:Connect(function()
        if not Settings.AntiStun then return end
        pcall(function()
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not hum then return end
            if hum.WalkSpeed > 0 then lastWS = math.max(hum.WalkSpeed, 1) else hum.WalkSpeed = lastWS end
            if hum.UseJumpPower then
                if hum.JumpPower > 0 then lastJP = hum.JumpPower else hum.JumpPower = lastJP end
            else
                if hum.JumpHeight > 0 then lastJH = hum.JumpHeight else hum.JumpHeight = lastJH end
            end
            if hum.PlatformStand then hum.PlatformStand = false end
            if hum.Sit and false then hum.Sit = false end
            local st = hum:GetState()
            if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Physics then
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp and hrp.Anchored then hrp.Anchored = false end
            local function clear(inst)
                for k, v in pairs(inst:GetAttributes()) do
                    if type(v) == "boolean" and v then
                        local n = tostring(k):lower()
                        for _, w in ipairs(stunNames) do
                            if n:find(w, 1, true) and w ~= "slow" then inst:SetAttribute(k, false) break end
                        end
                    end
                end
            end
            clear(char); clear(hum); clear(LocalPlayer)
            for _, c in ipairs(char:GetChildren()) do
                if c:IsA("BoolValue") and c.Value then
                    local n = c.Name:lower()
                    if n:find("stun", 1, true) or n:find("freeze", 1, true) or n:find("frozen", 1, true) or n:find("paraly", 1, true) then c.Value = false end
                end
            end
        end)
    end)
end

RunService.Heartbeat:Connect(function()
    if Settings.NoSanityDrain then
        ApplyNoSanityDrain()
    end
    if Settings.NoStaminaDrain then
        ApplyNoStaminaDrain()
    end
end)

task.spawn(function()
    while task.wait(0.25) do
        KeepMobileTouchControlsHealthy()
        if Settings.NoFog then ApplyNoFog() end
        if Settings.Fullbright then ApplyNightFullbright() end
        if Settings.NoSanityDrain then ApplyNoSanityDrain() end if Settings.NoStaminaDrain then ApplyNoStaminaDrain() end
    end
end)

if LocalPlayer then
    LocalPlayer.CharacterAdded:Connect(function()
        task.wait(1.0)
        KeepMobileTouchControlsHealthy()
        if Settings.Fullbright then ApplyNightFullbright() end
        if Settings.NoFog then ApplyNoFog() end
        if Settings.NoSanityDrain then ApplyNoSanityDrain() end if Settings.NoStaminaDrain then ApplyNoStaminaDrain() end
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
            partCount = partCount + 1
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

    pcall(function()
        local accent = color or Color3.fromRGB(255, 255, 255)

        -- ไฮไลต์ตัวโมเดลแบบโปร่งใสมาก ขอบสีสดชัด มองทะลุกำแพงได้
        local highlight = Instance.new("Highlight")
        highlight.Name = "SnowHighlight"
        highlight.FillColor = accent
        highlight.OutlineColor = accent
        highlight.FillTransparency = 0.78
        highlight.OutlineTransparency = 0
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Adornee = targetModel
        highlight.Parent = SnowEnv.ProtectedGui

        -- กรอบสี่เหลี่ยมรอบตัวเป้าหมาย
        local box = Instance.new("SelectionBox")
        box.Name = "SnowBox"
        box.Adornee = targetModel
        box.Color3 = accent
        box.LineThickness = 0.05
        box.SurfaceTransparency = 1
        box.Parent = SnowEnv.ProtectedGui

        -- ป้ายชื่อ: พื้นหลังดำโปร่ง ขอบสี ตัวหนังสือขาวใหญ่ ชื่อและระยะอ่านง่าย
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "SnowTag"
        billboard.Adornee = primaryPart
        billboard.Size = UDim2.new(0, 150, 0, 46)
        billboard.StudsOffset = Vector3.new(0, 3.5, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = SnowEnv.ProtectedGui

        local pill = Instance.new("Frame")
        pill.Size = UDim2.new(1, 0, 1, 0)
        pill.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
        pill.BackgroundTransparency = 0.25
        pill.BorderSizePixel = 0
        pill.Parent = billboard

        local pillCorner = Instance.new("UICorner")
        pillCorner.CornerRadius = UDim.new(0, 8)
        pillCorner.Parent = pill

        local pillStroke = Instance.new("UIStroke")
        pillStroke.Color = accent
        pillStroke.Thickness = 2
        pillStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        pillStroke.Parent = pill

        local accentBar = Instance.new("Frame")
        accentBar.Size = UDim2.new(1, -16, 0, 3)
        accentBar.Position = UDim2.new(0, 8, 0, 4)
        accentBar.BackgroundColor3 = accent
        accentBar.BorderSizePixel = 0
        accentBar.Parent = pill

        local textLabel = Instance.new("TextLabel")
        textLabel.Size = UDim2.new(1, -8, 1, -10)
        textLabel.Position = UDim2.new(0, 4, 0, 8)
        textLabel.BackgroundTransparency = 1
        textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        textLabel.TextStrokeTransparency = 0.4
        textLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        textLabel.Font = Enum.Font.GothamBold
        textLabel.TextSize = 14
        textLabel.Text = displayName
        textLabel.Parent = pill

        local entry = {
            Highlight = highlight,
            Box = box,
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
            if data.Box then data.Box:Destroy() end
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

    pcall(function()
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
ScreenGui.Parent = SnowEnv.ProtectedGui

local FOVCircleFrame = Instance.new("Frame")
FOVCircleFrame.Name = "SnowFOVCircle"
FOVCircleFrame.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircleFrame.Position = UDim2.fromScale(0.5, 0.5)
FOVCircleFrame.Size = UDim2.fromOffset(Settings.FOVRadius * 2, Settings.FOVRadius * 2)
FOVCircleFrame.BackgroundTransparency = 1
FOVCircleFrame.Visible = Settings.ShowFOV
FOVCircleFrame.ZIndex = 1
FOVCircleFrame.Parent = ScreenGui

do
local FOVCorner = Instance.new("UICorner")
FOVCorner.CornerRadius = UDim.new(1, 0)
FOVCorner.Parent = FOVCircleFrame
end

do
local FOVStroke = Instance.new("UIStroke")
FOVStroke.Color = Color3.fromRGB(255, 255, 255)
FOVStroke.Thickness = 1.6
FOVStroke.Transparency = 0.15
FOVStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
FOVStroke.Parent = FOVCircleFrame
end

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

local LockedTargetModel = nil
local LockedTargetUntil = 0

do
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

    pcall(function()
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
    pcall(function() guiInset = GuiService:GetGuiInset() end)
    local requireFOV = Settings.ShowFOV
    local radiusLimit = Settings.FOVRadius
    local maxRange = Settings.ShootRange
    local now = tick()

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

    local now = tick()
    if now - LastShootTick < 0.16 then return end
    LastShootTick = now

    pcall(function()
        gun:Activate()
    end)
end

RunService.RenderStepped:Connect(function()
    local char = LocalPlayer and LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")

    local function updateBucket(list)
        for model, data in pairs(list) do
            local hum = model and model:FindFirstChildOfClass("Humanoid")
            local partValid = data.Part and data.Part:IsA("BasePart") and data.Part.Parent ~= nil
            if not model or not model.Parent or not partValid or (hum and hum.Health <= 0) then
                pcall(function()
                    if data.Highlight then data.Highlight:Destroy() end
                    if data.Box then data.Box:Destroy() end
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

task.spawn(function()
    while task.wait(1.5) do
        KeepMobileTouchControlsHealthy()
        if HasAnyAnimalSelected() or Settings.ESP_SpawnHouse or Settings.ESP_Ghost or Settings.ESP_Treasure or Settings.AutoShoot then
            ScanWorld()
        end
    end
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

do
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
end

local UIScaleObj = Instance.new("UIScale")
UIScaleObj.Parent = MainFrame

do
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

do
local VerticalDivider = Instance.new("Frame")
VerticalDivider.Size = UDim2.new(0, 1.5, 1, 0)
VerticalDivider.Position = UDim2.new(0, SidebarWidth, 0, 0)
VerticalDivider.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
VerticalDivider.BackgroundTransparency = 0.25
VerticalDivider.BorderSizePixel = 0
VerticalDivider.ZIndex = 6
VerticalDivider.Parent = MainFrame
end

local BrandFrame = Instance.new("Frame")
BrandFrame.Size = UDim2.new(1, -16, 0, 42)
BrandFrame.Position = UDim2.new(0, 8, 0, 8)
BrandFrame.BackgroundTransparency = 1
BrandFrame.Active = true
BrandFrame.ZIndex = 6
BrandFrame.Parent = Sidebar

do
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
end

do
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
end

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

do
local NavLayout = Instance.new("UIListLayout")
NavLayout.Padding = UDim.new(0, 5)
NavLayout.SortOrder = Enum.SortOrder.LayoutOrder
NavLayout.Parent = NavContainer
end

do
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

-- รูปพื้นหลัง: ID ที่อัปโหลดเป็น Decal ใส่ใน ImageLabel ตรงๆ มักไม่ขึ้น
-- สคริปต์จะดึง "ID รูปจริง" ออกมาจาก Decal ก่อน แล้วค่อยลอง ID ตรงๆ เป็นตัวสำรอง
local BackgroundDecalIds = {
    93412740408295,
    127233414375769,
    140211907136680
}

local function ResolveDecalTexture(assetId)
    local texture = nil
    pcall(function()
        local objects = game:GetObjects("rbxassetid://" .. tostring(assetId))
        local obj = objects and objects[1]
        if obj then
            pcall(function() texture = obj.Texture end)
            if not texture or texture == "" then
                pcall(function()
                    local d = obj:FindFirstChildWhichIsA("Decal", true) or obj:FindFirstChildWhichIsA("Texture", true)
                    if d then texture = d.Texture end
                end)
            end
            if not texture or texture == "" then
                pcall(function() texture = obj.Image end)
            end
            pcall(function() obj:Destroy() end)
        end
    end)
    if type(texture) == "string" and texture ~= "" then
        return texture
    end
    return nil
end

local function WaitImageLoaded(imageLabel, timeout)
    local t0 = tick()
    while imageLabel and imageLabel.Parent and tick() - t0 < timeout do
        local ok, loaded = pcall(function() return imageLabel.IsLoaded end)
        if ok and loaded then
            return true
        end
        task.wait(0.1)
    end
    return false
end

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

if LocalPlayer then
    task.spawn(function()
        pcall(function()
            local thumb = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            if thumb and AvatarImg and AvatarImg.Parent then
                AvatarImg.Image = thumb
            end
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
end

do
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
    Settings.FarmIron = false
    Settings.AutoCook = false
    Settings.AutoFire = false
    Settings.AntiStun = false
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
local SettingsPage = createTab("Settings", "TabSettings", "🛠", 5)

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

-- ==========================================
-- หมวดทำอาหาร: ทำอาหารออโต้ + จุดไฟออโต้ (เล่นมินิเกมให้อัตโนมัติ)
-- ==========================================
xpcall(function()
    local CookingPage = createTab("Cooking", "TabCooking", "🍳", 4)
    local CookCard = createCard(CookingPage, "CookCard", 1)

    local VIM = nil
    pcall(function() VIM = game:GetService("VirtualInputManager") end)

    local function IsShown(obj)
        local cur = obj
        while cur and cur ~= game do
            if cur:IsA("GuiObject") then
                if not cur.Visible then return false end
            elseif cur:IsA("ScreenGui") then
                return cur.Enabled
            end
            cur = cur.Parent
        end
        return true
    end

    local function IsGreen(c)
        return c.G > 0.45 and c.G > c.R * 1.25 and c.G > c.B * 1.25
    end

    local function IsRedColor(c)
        return c.R > 0.6 and c.R > c.G * 2 and c.R > c.B * 2
    end

    local function IsOrange(c)
        return c.R > 0.8 and c.G > 0.35 and c.G < 0.72 and c.B < 0.3
    end

    local function TapGui(obj)
        if not VIM then return false end
        -- AbsolutePosition อิงจากใต้แถบบนเสมอ (RoastUI/FireMinigame มีค่า y ติดลบ) จึงต้องบวก inset เสมอ
        local inset = GuiService:GetGuiInset().Y
        local x = obj.AbsolutePosition.X + obj.AbsoluteSize.X * 0.5
        local y = obj.AbsolutePosition.Y + obj.AbsoluteSize.Y * 0.5 + inset
        local ok = pcall(function()
            if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and VIM.SendTouchEvent then
                -- มือถือ: ใช้ทัชเสมือน (ห้ามใช้เมาส์ เพราะทำให้ปุ่มทัชของเกมหาย)
                VIM:SendTouchEvent(9918, 0, x, y)
                task.delay(0.04, function()
                    pcall(function() VIM:SendTouchEvent(9918, 2, x, y) end)
                end)
            else
                VIM:SendMouseButtonEvent(x, y, 0, true, game, 1)
                task.delay(0.03, function()
                    pcall(function() VIM:SendMouseButtonEvent(x, y, 0, false, game, 1) end)
                end)
            end
        end)
        return ok
    end

    -- กดปุ่ม: เรียก connection ของปุ่มก่อน ถ้าไม่ได้ค่อยแตะที่ตำแหน่งปุ่ม (ทำแค่อย่างใดอย่างหนึ่ง กันกดซ้ำ)
    local function FireConns(obj)
        local fired = false
        local isTouch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
        local fake = {
            UserInputType = isTouch and Enum.UserInputType.Touch or Enum.UserInputType.MouseButton1,
            UserInputState = Enum.UserInputState.Begin,
            Position = Vector3.new(obj.AbsolutePosition.X + obj.AbsoluteSize.X * 0.5, obj.AbsolutePosition.Y + obj.AbsoluteSize.Y * 0.5, 0),
        }
        local sigs = {}
        if obj:IsA("GuiButton") then
            sigs = {"Activated", "MouseButton1Down", "MouseButton1Click", "MouseButton1Up", "TouchTap"}
        else
            sigs = {"InputBegan", "InputEnded", "TouchTap"}
        end
        for _, sigName in ipairs(sigs) do
            pcall(function()
                local sig = obj[sigName]
                if getconnections then
                    for _, conn in ipairs(getconnections(sig)) do
                        pcall(function()
                            if sigName == "InputBegan" or sigName == "InputEnded" then
                                fake.UserInputState = (sigName == "InputBegan") and Enum.UserInputState.Begin or Enum.UserInputState.End
                                conn:Fire(fake)
                            elseif sigName == "Activated" then
                                conn:Fire(fake, 1)
                            else
                                conn:Fire()
                            end
                        end)
                        fired = true
                    end
                end
                if not fired and firesignal then
                    pcall(function() firesignal(sig) end)
                end
            end)
        end
        return fired
    end

    -- มือถือ: แตะจริงผ่านทัชเสมือนก่อน (เกมมือถือมักรับแค่ input จริง) ถ้าแตะไม่ได้ค่อยเรียก connection
    -- คอม: เรียก connection ก่อน แล้วค่อยคลิกเมาส์
    local function ClickGui(obj)
        local isTouch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
        if isTouch then
            if TapGui(obj) then return true end
            return FireConns(obj)
        end
        if FireConns(obj) then return true end
        return TapGui(obj)
    end

    local function ClickableOf(obj)
        if obj:IsA("GuiButton") then return obj end
        return obj:FindFirstAncestorWhichIsA("GuiButton") or obj
    end

    -- ตัดแท็ก RichText และช่องว่างออกก่อนเทียบข้อความ (กันข้อความมีแท็กหรือเว้นวรรคต่างจากที่เห็น)
    local function Norm(str)
        str = tostring(str or "")
        str = str:gsub("<[^>]+>", "")
        str = str:gsub("%s+", "")
        return str:lower()
    end

    -- exact = true: ข้อความต้องตรงทั้งคำ (ใช้กับชื่อปุ่ม เช่น TAKE กันไปตรงกับประโยค "Take it now!")
    local function FindByText(root, patterns, exact)
        for _, d in ipairs(root:GetDescendants()) do
            if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) and not IsCustomHubGui(d) then
                local t = Norm(d.Text)
                if t ~= "" then
                    for _, p in ipairs(patterns) do
                        local np = Norm(p)
                        local hit = false
                        if exact then
                            hit = (t == np)
                        else
                            hit = (t:find(np, 1, true) ~= nil)
                        end
                        if hit and IsShown(d) then
                            return d
                        end
                    end
                end
            end
        end
        return nil
    end

    local function GetPlayerGui()
        return LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    end

    -- ---------- ทำอาหารออโต้ ----------
    -- โครงสร้างจริงของเกม: RoastUI.Window > แต่ละด้านเป็น Frame (ราง) ที่มี Frame แถบสีส้ม (ความสุก) และ CookedZone (โซนสีเขียว)
    local CookSg = nil
    local Flipped = false
    local LastCookAct = 0

    -- ready[ด้าน] = true เมื่อแถบความสุกวิ่งถึงโซนสีเขียวแล้ว (เรียงด้านตามตำแหน่งแนวตั้ง บน = ด้าน 1)
    local function ReadCookBars(sg)
        local tracks = {}
        for _, d in ipairs(sg:GetDescendants()) do
            if d:IsA("Frame") and d.Name == "CookedZone" and IsShown(d) then
                local track = d.Parent
                if track and track:IsA("GuiObject") then
                    local fill = nil
                    for _, ch in ipairs(track:GetChildren()) do
                        if ch ~= d and ch:IsA("Frame") then
                            fill = ch
                            break
                        end
                    end
                    if fill then
                        local fillEdge = fill.AbsolutePosition.X + fill.AbsoluteSize.X
                        table.insert(tracks, {y = track.AbsolutePosition.Y, ready = (fillEdge >= d.AbsolutePosition.X - 1)})
                    end
                end
            end
        end
        table.sort(tracks, function(a, b) return a.y < b.y end)
        local ready = {}
        for idx = 1, 2 do
            ready[idx] = (tracks[idx] ~= nil and tracks[idx].ready) or false
        end
        return ready
    end

    -- ด้านที่กำลังย่างอยู่ (ป้ายที่มี ▶ นำหน้า เช่น "▶ Side 1 (fire)")
    local function ActiveSide(sg)
        for _, d in ipairs(sg:GetDescendants()) do
            if d:IsA("TextLabel") and IsShown(d) then
                local t = Norm(d.Text)
                if t:find("▶", 1, true) or t:find("▸", 1, true) then
                    if t:find("side1", 1, true) or t:find("ด้านที่1", 1, true) or t:find("ด้าน1", 1, true) then return 1 end
                    if t:find("side2", 1, true) or t:find("ด้านที่2", 1, true) or t:find("ด้าน2", 1, true) then return 2 end
                end
            end
        end
        return nil
    end

    local function CookStep()
        local pg = GetPlayerGui()
        if not pg then return end

        local flipLbl = nil
        if CookSg and CookSg.Parent and CookSg.Enabled then
            flipLbl = FindByText(CookSg, {"FLIP", "กลับด้าน"}, true)
        end
        if not flipLbl then
            CookSg = nil
            flipLbl = FindByText(pg, {"FLIP", "กลับด้าน"}, true)
        end
        if not flipLbl then
            Flipped = false
            return
        end
        CookSg = flipLbl:FindFirstAncestorOfClass("ScreenGui")
        if not CookSg then return end

        local now = tick()
        if now - LastCookAct < 1.2 then return end

        local ready = ReadCookBars(CookSg)
        local side = ActiveSide(CookSg) or (Flipped and 2 or 1)

        if side == 1 then
            -- ด้านแรกสุกแล้ว (หลอดถึงเขียว) -> กลับด้าน
            if ready[1] then
                LastCookAct = now
                if ClickGui(ClickableOf(flipLbl)) then Flipped = true end
            end
        else
            -- ด้านสองสุกแล้ว -> หยิบ
            if ready[2] then
                local takeLbl = FindByText(CookSg, {"TAKE", "หยิบ"}, true)
                if takeLbl then
                    LastCookAct = now
                    ClickGui(ClickableOf(takeLbl))
                    Flipped = false
                end
            end
        end
    end

    -- ---------- จุดไฟออโต้ ----------
    local LastTapByObj = {}

    local function FireStep()
        local pg = GetPlayerGui()
        if not pg then return end
        local mg = pg:FindFirstChild("FireMinigame")
        local now = tick()
        local clicks = 0
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(2000, 2000)
        local list = {}
        if mg and mg:IsA("ScreenGui") and mg.Enabled then
            for _, d in ipairs(mg:GetDescendants()) do
                if d:IsA("GuiButton") and d.Name == "Spark" then table.insert(list, d) end
            end
        elseif FindByText(pg, {"ประกายไฟ", "spark", "Spark"}) then
            for _, d in ipairs(pg:GetDescendants()) do
                if d:IsA("GuiObject") and not IsCustomHubGui(d) and d.BackgroundTransparency < 0.6
                    and d.AbsoluteSize.X >= 30 and d.AbsoluteSize.X <= 150
                    and math.abs(d.AbsoluteSize.X - d.AbsoluteSize.Y) <= 8
                    and IsOrange(d.BackgroundColor3) and IsShown(d) then
                    table.insert(list, d)
                end
            end
        end
        for _, d in ipairs(list) do
            if clicks >= 4 then break end
            local cx = d.AbsolutePosition.X + d.AbsoluteSize.X * 0.5
            local cy = d.AbsolutePosition.Y + d.AbsoluteSize.Y * 0.5
            local onScreen = cx > 0 and cy > 0 and cx < vp.X + 100 and cy < vp.Y + 100
            if d.Visible and onScreen and now - (LastTapByObj[d] or 0) > 0.15 then
                LastTapByObj[d] = now
                clicks = clicks + 1
                -- ทำทั้งเรียกปุ่มโดยตรง และแตะจริง (กดซ้ำที่ประกายไฟอันเดียวไม่เป็นไร)
                FireConns(d)
                if UserInputService.TouchEnabled then TapGui(d) end
            end
        end
    end

    -- ---------- เก็บข้อมูลหน้าจอทำอาหาร/จุดไฟ (ไว้ส่งให้ปรับสคริปต์ให้ตรงเกม) ----------
    local function DumpCookGui()
        local pg = GetPlayerGui()
        if not pg then return end
        local lines = {"== SNOW HUB COOK DUMP =="}

        table.insert(lines, "SCREENGUIS:")
        for _, g in ipairs(pg:GetChildren()) do
            if g:IsA("ScreenGui") and not IsCustomHubGui(g) then
                table.insert(lines, string.format("  %s enabled=%s", g.Name, tostring(g.Enabled)))
            end
        end

        table.insert(lines, "VISIBLE TEXT:")
        local n = 0
        for _, d in ipairs(pg:GetDescendants()) do
            if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) and not IsCustomHubGui(d) and n < 250 then
                local t = tostring(d.Text or "")
                if t ~= "" and IsShown(d) then
                    n = n + 1
                    table.insert(lines, string.format("  %s [%s] text=%s", d:GetFullName(), d.ClassName, t))
                end
            end
        end

        local seen = {}
        for _, key in ipairs({{"กลับด้าน", "Flip"}, {"หยิบ", "Take"}, {"ประกายไฟ", "spark"}}) do
            local lbl = FindByText(pg, key)
            local sg = lbl and lbl:FindFirstAncestorOfClass("ScreenGui")
            if sg and not seen[sg] then
                seen[sg] = true
                table.insert(lines, "DETAIL SCREENGUI " .. sg:GetFullName())
                local m = 0
                for _, d in ipairs(sg:GetDescendants()) do
                    if d:IsA("GuiObject") and m < 300 then
                        m = m + 1
                        local c = d.BackgroundColor3
                        local extra = ""
                        if d:IsA("TextLabel") or d:IsA("TextButton") then
                            extra = " text=" .. tostring(d.Text)
                        end
                        table.insert(lines, string.format("%s [%s] vis=%s pos=%d,%d size=%d,%d bg=%d,%d,%d t=%.2f%s",
                            d:GetFullName(), d.ClassName, tostring(d.Visible),
                            d.AbsolutePosition.X, d.AbsolutePosition.Y, d.AbsoluteSize.X, d.AbsoluteSize.Y,
                            c.R * 255, c.G * 255, c.B * 255, d.BackgroundTransparency, extra))
                    end
                end
            end
        end

        local text = table.concat(lines, "\n")
        pcall(function() print(text) end)
        pcall(function() if setclipboard then setclipboard(text) end end)
        pcall(function() if writefile then writefile("SnowHub_CookDump.txt", text) end end)
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "SNOW HUB", Text = "Cook dump copied", Duration = 5
            })
        end)
    end

    createToggle(CookCard, "AutoCookTitle", "AutoCookDesc", false, 1, function(state)
        Settings.AutoCook = state
        Flipped = false
        LastCookAct = 0
    end)

    createToggle(CookCard, "AutoFireTitle", "AutoFireDesc", false, 2, function(state)
        Settings.AutoFire = state
    end)

    do
        local setDumpState
        local _
        _, setDumpState = createToggle(CookCard, "CookDumpTitle", "CookDumpDesc", false, 3, function(state)
            if state then
                pcall(function()
                    game:GetService("StarterGui"):SetCore("SendNotification", {
                        Title = "SNOW HUB", Text = "Dump in 6s: open the cooking panel now", Duration = 5
                    })
                end)
                task.delay(6, function()
                    pcall(DumpCookGui)
                    if setDumpState then setDumpState(false) end
                end)
            end
        end)
    end

    task.spawn(function()
        while ScreenGui and ScreenGui.Parent do
            task.wait(0.2)
            if Settings.AutoCook then pcall(CookStep) end
            if Settings.AutoFire then pcall(FireStep) end
        end
    end)
end, warn)

-- ==========================================
-- FARM เหล็ก (Auto Farm Iron): เดินไปหาหิน ถือพิคแอกซ์ แล้วทุบทีละครั้งทุก 2-3 วินาที
-- เหล็กและแร่เหล็กมิสติกได้จากการทุบหินตามกติกาของเกม (มิสติกมีโอกาสตอนกลางคืน)
-- ==========================================
do
    local FarmCard = createCard(GeneralPage, "FarmCard", 3)

    local NextSwing = 0
    local Blacklist = {}
    local LastCheckPos = nil
    local LastCheckTick = 0
    local WalkingTarget = nil

    local function EquipPickaxe()
        local char = LocalPlayer and LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local backpack = LocalPlayer and LocalPlayer:FindFirstChildOfClass("Backpack")
        if not (hum and backpack) then return end
        for _, tool in ipairs(backpack:GetChildren()) do
            if IsPickaxeTool(tool) then
                pcall(function() hum:EquipTool(tool) end)
                return
            end
        end
    end

    local function FindNearestRock(origin, maxDist)
        EnsureGatherCache()
        local now = tick()
        local best, bestPart, bestDist = nil, nil, maxDist
        for obj in pairs(CachedRocks) do
            if not IsValidGatherTarget(obj, "Rock") then
                CachedRocks[obj] = nil
            elseif not (Blacklist[obj] and Blacklist[obj] > now) then
                local part = GetTargetAimPart(obj)
                if part and part:IsA("BasePart") then
                    local d = (origin - part.Position).Magnitude
                    if d < bestDist then
                        best, bestPart, bestDist = obj, part, d
                    end
                end
            end
        end
        return best, bestPart, bestDist
    end

    local function FarmStep()
        local char = LocalPlayer and LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (root and hum) or hum.Health <= 0 then return end

        local pick = GetEquippedPickaxe()
        if not pick then
            EquipPickaxe()
            return
        end

        local target, part, dist = FindNearestRock(root.Position, Settings.FarmIronRange)
        if not target then return end

        local reach = math.max(4, Settings.GatherRange - 4)
        local now = tick()

        if dist > reach then
            -- ยังไกลเกินไป: เดินเข้าไปหาหิน (เดินปกติ ไม่วาป)
            hum:MoveTo(part.Position)
            if WalkingTarget ~= target then
                WalkingTarget = target
                LastCheckPos = root.Position
                LastCheckTick = now
            elseif now - LastCheckTick > 4 then
                -- เดินมาแล้ว 4 วิแต่ขยับไม่ถึง 2 stud = ติด ให้ข้ามหินก้อนนี้ไปก่อน
                if LastCheckPos and (root.Position - LastCheckPos).Magnitude < 2 then
                    Blacklist[target] = now + 30
                    hum.Jump = true
                end
                LastCheckPos = root.Position
                LastCheckTick = now
            end
            return
        end

        WalkingTarget = nil
        hum:MoveTo(root.Position)
        pcall(function()
            local lookAt = Vector3.new(part.Position.X, root.Position.Y, part.Position.Z)
            root.CFrame = CFrame.lookAt(root.Position, lookAt)
        end)

        if now >= NextSwing then
            NextSwing = now + 2 + math.random()
            pcall(function() pick:Activate() end)
        end
    end

    local _, _, farmDesc = createToggle(FarmCard, "FarmIronTitle", "FarmIronDesc", false, 1, function(state)
        Settings.FarmIron = state
        NextSwing = 0
        WalkingTarget = nil
        Blacklist = {}
        if state then
            EnsureGatherCache()
        else
            pcall(function()
                local char = LocalPlayer and LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if hum and root then hum:MoveTo(root.Position) end
            end)
        end
    end)

    createSlider(FarmCard, "FarmRangeTitle", 20, 400, Settings.FarmIronRange, " m", 2, function(val)
        Settings.FarmIronRange = val
    end)

    task.spawn(function()
        while ScreenGui and ScreenGui.Parent do
            task.wait(0.25)
            if Settings.FarmIron then
                pcall(FarmStep)
            end
        end
    end)

    -- แสดงจำนวนเหล็กที่มีอยู่จริงในตัว (อ่านจากข้อมูลของเกม)
    task.spawn(function()
        while ScreenGui and ScreenGui.Parent do
            task.wait(1)
            pcall(function()
                if farmDesc and farmDesc.Parent and LocalPlayer then
                    local iron = tonumber(LocalPlayer:GetAttribute("Iron")) or 0
                    local mystic = tonumber(LocalPlayer:GetAttribute("MysticIron")) or 0
                    farmDesc.TextTruncate = Enum.TextTruncate.AtEnd
                    farmDesc.Text = string.format("%s x%d | %s x%d", L("FarmIronName"), iron, L("FarmMysticName"), mystic)
                end
            end)
        end
    end)
end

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

    add("== SNOW HUB DUMP ==")
    add("getgc=" .. tostring(getgc ~= nil) .. " getconnections=" .. tostring(getconnections ~= nil) .. " setclipboard=" .. tostring(setclipboard ~= nil))
    add("GC hits=" .. tostring(#GcHits))
    for i, hit in ipairs(GcHits) do
        if i > 20 then break end
        add(string.format("  gc %s.%s (%s) = %s", hit.group, hit.key, hit.kind, tostring(rawget(hit.t, hit.key))))
    end

    local function dumpAttrs(inst, label)
        if not inst then return end
        pcall(function()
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
        pcall(function()
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("ValueBase") and n < 80 then
                    n = n + 1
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
        pcall(function()
            for _, d in ipairs(playerGui:GetDescendants()) do
                if (IsSanityName(d.Name) or IsStaminaName(d.Name)) and not IsCustomHubGui(d) and n < 60 then
                    n = n + 1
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
    pcall(function() print(text) end)
    pcall(function() if setclipboard then setclipboard(text) end end)
    pcall(function() if writefile then writefile("SnowHub_Dump.txt", text) end end)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "SNOW HUB",
            Text = "Dump copied (clipboard / SnowHub_Dump.txt)",
            Duration = 5
        })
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
            task.delay(0.8, function()
                if setDumpState then setDumpState(false) end
            end)
        end
    end)
end

createToggle(VisualCard, "AntiStunTitle", "AntiStunDesc", false, 3, function(state)
    Settings.AntiStun = state
end)

do
    local ViewCard = createCard(SettingsPage, "ViewCard", 2)
    createToggle(ViewCard, "NoFogTitle", "NoFogDesc", false, 1, function(state)
        Settings.NoFog = state
        if state then ApplyNoFog() else RestoreFog() end
    end)
    createToggle(ViewCard, "FullbrightTitle", "FullbrightDesc", false, 2, function(state)
        Settings.Fullbright = state
        if state then ApplyNightFullbright() else RestoreFullbright() end
    end)
end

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
end
KeepMobileTouchControlsHealthy()
PlayClickSound(1.08)
