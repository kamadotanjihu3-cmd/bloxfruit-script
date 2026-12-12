-- ==========================================
-- 1. KHỞI TẠO & CẤU HÌNH
-- ==========================================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

_G.AutoFarm = true
_G.AttackStyle = "Sword" -- "Combat", "Sword", "Gun", "BloxFruit"
_G.AutoHaki = true
_G.IslandTravelTime = 1.0
_G.BringMobRange = 95 -- Bán kính gom quái cùng tên lại gần mục tiêu

local AttackStyleOptions = {"Combat", "Sword", "Gun", "BloxFruit"}
local StyleIndex = 2

-- ==========================================
-- 2. GIAO DIỆN NỔI TRONG ROBLOX (IN-GAME UI)
-- ==========================================
local function CreateInGameUI()
    local ParentGui = LocalPlayer:WaitForChild("PlayerGui")
    local OldGui = ParentGui:FindFirstChild("CustomBloxAutoFarmUI")
    if OldGui then OldGui:Destroy() end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "CustomBloxAutoFarmUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Parent = ParentGui

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0, 235, 0, 150)
    Frame.Position = UDim2.new(0.04, 0, 0.25, 0)
    Frame.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
    Frame.BorderSizePixel = 0
    Frame.Active = true
    Frame.Draggable = true
    Frame.Parent = ScreenGui

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = Frame

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 32)
    Title.BackgroundColor3 = Color3.fromRGB(35, 39, 48)
    Title.Text = "AUTO FARM // LV.2800"
    Title.TextColor3 = Color3.fromRGB(240, 244, 255)
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 13
    Title.Parent = Frame

    local TitleCorner = Instance.new("UICorner")
    TitleCorner.CornerRadius = UDim.new(0, 8)
    TitleCorner.Parent = Title

    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(0.88, 0, 0, 36)
    ToggleBtn.Position = UDim2.new(0.06, 0, 0.28, 0)
    ToggleBtn.BackgroundColor3 = _G.AutoFarm and Color3.fromRGB(46, 160, 85) or Color3.fromRGB(190, 55, 55)
    ToggleBtn.Text = _G.AutoFarm and "TRẠNG THÁI: BẬT" or "TRẠNG THÁI: TẮT"
    ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ToggleBtn.Font = Enum.Font.GothamBold
    ToggleBtn.TextSize = 12
    ToggleBtn.Parent = Frame

    local BtnCorner1 = Instance.new("UICorner")
    BtnCorner1.CornerRadius = UDim.new(0, 6)
    BtnCorner1.Parent = ToggleBtn

    local StyleBtn = Instance.new("TextButton")
    StyleBtn.Size = UDim2.new(0.88, 0, 0, 32)
    StyleBtn.Position = UDim2.new(0.06, 0, 0.56, 0)
    StyleBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
    StyleBtn.Text = "KIỂU ĐÁNH: " .. _G.AttackStyle
    StyleBtn.TextColor3 = Color3.fromRGB(220, 225, 240)
    StyleBtn.Font = Enum.Font.GothamSemibold
    StyleBtn.TextSize = 12
    StyleBtn.Parent = Frame

    local BtnCorner2 = Instance.new("UICorner")
    BtnCorner2.CornerRadius = UDim.new(0, 6)
    BtnCorner2.Parent = StyleBtn

    local StatusLabel = Instance.new("TextLabel")
    StatusLabel.Size = UDim2.new(0.88, 0, 0, 20)
    StatusLabel.Position = UDim2.new(0.06, 0, 0.81, 0)
    StatusLabel.BackgroundTransparency = 1
    StatusLabel.Text = "Turbo Hit + Gom quái | Bay đảo 1.0s"
    StatusLabel.TextColor3 = Color3.fromRGB(145, 155, 175)
    StatusLabel.Font = Enum.Font.Gotham
    StatusLabel.TextSize = 11
    StatusLabel.Parent = Frame

    ToggleBtn.MouseButton1Click:Connect(function()
        _G.AutoFarm = not _G.AutoFarm
        if _G.AutoFarm then
            ToggleBtn.Text = "TRẠNG THÁI: BẬT"
            ToggleBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 85)
        else
            ToggleBtn.Text = "TRẠNG THÁI: TẮT"
            ToggleBtn.BackgroundColor3 = Color3.fromRGB(190, 55, 55)
        end
    end)

    StyleBtn.MouseButton1Click:Connect(function()
        StyleIndex = (StyleIndex % #AttackStyleOptions) + 1
        _G.AttackStyle = AttackStyleOptions[StyleIndex]
        StyleBtn.Text = "KIỂU ĐÁNH: " .. _G.AttackStyle
    end)
end

CreateInGameUI()

-- ==========================================
-- 3. NHẬN DIỆN SEA HIỆN TẠI (SEA 1 / 2 / 3)
-- ==========================================
local PlaceId = game.PlaceId
local IsSea1 = (PlaceId == 2753915549)
local IsSea2 = (PlaceId == 4442272183)
local IsSea3 = (PlaceId == 7449423635)

-- ==========================================
-- 4. BẢNG DỮ LIỆU ĐẢO & NHIỆM VỤ TỪ LV. 1 ĐẾN LV. 2800
-- ==========================================
local QuestDatabase = {
    -- === SEA 1 ===
    {Min = 1,    Max = 9,    Sea = 1, Monster = "Bandit",              Quest = "BanditQuest1",      Level = 1, NPC = CFrame.new(1059, 15, 1550)},
    {Min = 10,   Max = 14,   Sea = 1, Monster = "Monkey",              Quest = "JungleQuest",       Level = 1, NPC = CFrame.new(-1598, 35, 153)},
    {Min = 15,   Max = 29,   Sea = 1, Monster = "Gorilla",             Quest = "JungleQuest",       Level = 2, NPC = CFrame.new(-1598, 35, 153)},
    {Min = 30,   Max = 39,   Sea = 1, Monster = "Pirate",              Quest = "BuggyQuest1",       Level = 1, NPC = CFrame.new(-1141, 4, 3831)},
    {Min = 40,   Max = 59,   Sea = 1, Monster = "Brute",               Quest = "BuggyQuest1",       Level = 2, NPC = CFrame.new(-1141, 4, 3831)},
    {Min = 60,   Max = 74,   Sea = 1, Monster = "Desert Bandit",       Quest = "DesertQuest",       Level = 1, NPC = CFrame.new(894, 6, 4392)},
    {Min = 75,   Max = 89,   Sea = 1, Monster = "Desert Officer",      Quest = "DesertQuest",       Level = 2, NPC = CFrame.new(894, 6, 4392)},
    {Min = 90,   Max = 99,   Sea = 1, Monster = "Snow Bandit",         Quest = "SnowQuest",         Level = 1, NPC = CFrame.new(1389, 88, -1298)},
    {Min = 100,  Max = 119,  Sea = 1, Monster = "Snowman",             Quest = "SnowQuest",         Level = 2, NPC = CFrame.new(1389, 88, -1298)},
    {Min = 120,  Max = 149,  Sea = 1, Monster = "Chief Petty Officer", Quest = "MarineQuest2",      Level = 1, NPC = CFrame.new(-5039, 28, 4324)},
    {Min = 150,  Max = 174,  Sea = 1, Monster = "Sky Bandit",          Quest = "SkyQuest",          Level = 1, NPC = CFrame.new(-4839, 717, -2619)},
    {Min = 175,  Max = 189,  Sea = 1, Monster = "Dark Master",         Quest = "SkyQuest",          Level = 2, NPC = CFrame.new(-4839, 717, -2619)},
    {Min = 190,  Max = 209,  Sea = 1, Monster = "Prisoner",            Quest = "PrisonQuest",       Level = 1, NPC = CFrame.new(4854, 5, 736)},
    {Min = 210,  Max = 249,  Sea = 1, Monster = "Dangerous Prisoner",  Quest = "PrisonQuest",       Level = 2, NPC = CFrame.new(4854, 5, 736)},
    {Min = 250,  Max = 274,  Sea = 1, Monster = "Warden",              Quest = "ImpelQuest",        Level = 1, NPC = CFrame.new(5191, 4, 692)},
    {Min = 275,  Max = 299,  Sea = 1, Monster = "Chief Warden",        Quest = "ImpelQuest",        Level = 2, NPC = CFrame.new(5191, 4, 692)},
    {Min = 300,  Max = 324,  Sea = 1, Monster = "Swan",                Quest = "ImpelQuest",        Level = 3, NPC = CFrame.new(5191, 4, 692)},
    {Min = 325,  Max = 374,  Sea = 1, Monster = "Toga Warrior",        Quest = "ColosseumQuest",    Level = 1, NPC = CFrame.new(-1580, 7, -2986)},
    {Min = 375,  Max = 399,  Sea = 1, Monster = "Gladiator",           Quest = "ColosseumQuest",    Level = 2, NPC = CFrame.new(-1580, 7, -2986)},
    {Min = 400,  Max = 449,  Sea = 1, Monster = "Military Soldier",    Quest = "MagmaQuest",        Level = 1, NPC = CFrame.new(-5313, 12, 8515)},
    {Min = 450,  Max = 474,  Sea = 1, Monster = "Military Spy",        Quest = "MagmaQuest",        Level = 2, NPC = CFrame.new(-5313, 12, 8515)},
    {Min = 475,  Max = 524,  Sea = 1, Monster = "Fishman Warrior",     Quest = "FishmanQuest",      Level = 1, NPC = CFrame.new(61122, 18, 1569)},
    {Min = 525,  Max = 549,  Sea = 1, Monster = "Fishman Commando",    Quest = "FishmanQuest",      Level = 2, NPC = CFrame.new(61122, 18, 1569)},
    {Min = 550,  Max = 624,  Sea = 1, Monster = "God's Guard",         Quest = "SkyExp1Quest",      Level = 1, NPC = CFrame.new(-4721, 843, -1949)},
    {Min = 625,  Max = 649,  Sea = 1, Monster = "Shanda",              Quest = "SkyExp1Quest",      Level = 2, NPC = CFrame.new(-7859, 5544, -381)},
    {Min = 650,  Max = 699,  Sea = 1, Monster = "Royal Squad",         Quest = "SkyExp2Quest",      Level = 1, NPC = CFrame.new(-7906, 5634, -1411)},
    {Min = 700,  Max = 2800, Sea = 1, Monster = "Galley Pirate",       Quest = "FountainQuest",     Level = 1, NPC = CFrame.new(5259, 37, 4050)},

    -- === SEA 2 ===
    {Min = 700,  Max = 724,  Sea = 2, Monster = "Raider",              Quest = "Area1Quest",        Level = 1, NPC = CFrame.new(-427, 73, 1835)},
    {Min = 725,  Max = 774,  Sea = 2, Monster = "Mercenary",           Quest = "Area1Quest",        Level = 2, NPC = CFrame.new(-427, 73, 1835)},
    {Min = 775,  Max = 799,  Sea = 2, Monster = "Swan Pirate",         Quest = "Area2Quest",        Level = 1, NPC = CFrame.new(635, 73, 917)},
    {Min = 800,  Max = 874,  Sea = 2, Monster = "Factory Staff",       Quest = "Area2Quest",        Level = 2, NPC = CFrame.new(635, 73, 917)},
    {Min = 875,  Max = 899,  Sea = 2, Monster = "Marine Lieutenant",   Quest = "MarineQuest3",      Level = 1, NPC = CFrame.new(-2440, 73, -3217)},
    {Min = 900,  Max = 949,  Sea = 2, Monster = "Marine Captain",      Quest = "MarineQuest3",      Level = 2, NPC = CFrame.new(-2440, 73, -3217)},
    {Min = 950,  Max = 974,  Sea = 2, Monster = "Zombie",              Quest = "ZombieQuest",       Level = 1, NPC = CFrame.new(-5497, 47, -795)},
    {Min = 975,  Max = 999,  Sea = 2, Monster = "Vampire",             Quest = "ZombieQuest",       Level = 2, NPC = CFrame.new(-5497, 47, -795)},
    {Min = 1000, Max = 1049, Sea = 2, Monster = "Snow Trooper",        Quest = "SnowMountainQuest", Level = 1, NPC = CFrame.new(609, 401, -5372)},
    {Min = 1050, Max = 1099, Sea = 2, Monster = "Winter Warrior",      Quest = "SnowMountainQuest", Level = 2, NPC = CFrame.new(609, 401, -5372)},
    {Min = 1100, Max = 1124, Sea = 2, Monster = "Lab Subordinate",     Quest = "IceSideQuest",      Level = 1, NPC = CFrame.new(-6061, 15, -4902)},
    {Min = 1125, Max = 1174, Sea = 2, Monster = "Horned Warrior",      Quest = "IceSideQuest",      Level = 2, NPC = CFrame.new(-6061, 15, -4902)},
    {Min = 1175, Max = 1199, Sea = 2, Monster = "Magma Ninja",         Quest = "FireSideQuest",     Level = 1, NPC = CFrame.new(-5428, 15, -5297)},
    {Min = 1200, Max = 1249, Sea = 2, Monster = "Lava Pirate",         Quest = "FireSideQuest",     Level = 2, NPC = CFrame.new(-5428, 15, -5297)},
    {Min = 1250, Max = 1274, Sea = 2, Monster = "Ship Deckhand",       Quest = "ShipQuest1",        Level = 1, NPC = CFrame.new(1037, 125, 32911)},
    {Min = 1275, Max = 1299, Sea = 2, Monster = "Ship Engineer",       Quest = "ShipQuest1",        Level = 2, NPC = CFrame.new(1037, 125, 32911)},
    {Min = 1300, Max = 1324, Sea = 2, Monster = "Ship Steward",        Quest = "ShipQuest2",        Level = 1, NPC = CFrame.new(968, 125, 33244)},
    {Min = 1325, Max = 1349, Sea = 2, Monster = "Ship Officer",        Quest = "ShipQuest2",        Level = 2, NPC = CFrame.new(968, 125, 33244)},
    {Min = 1350, Max = 1374, Sea = 2, Monster = "Arctic Warrior",      Quest = "FrostQuest",        Level = 1, NPC = CFrame.new(5667, 26, -6486)},
    {Min = 1375, Max = 1424, Sea = 2, Monster = "Snow Lurker",         Quest = "FrostQuest",        Level = 2, NPC = CFrame.new(5667, 26, -6486)},
    {Min = 1425, Max = 1449, Sea = 2, Monster = "Sea Soldier",         Quest = "ForgottenQuest",    Level = 1, NPC = CFrame.new(-3052, 236, -10147)},
    {Min = 1450, Max = 2800, Sea = 2, Monster = "Water Fighter",       Quest = "ForgottenQuest",    Level = 2, NPC = CFrame.new(-3052, 236, -10147)},

    -- === SEA 3 ===
    {Min = 1500, Max = 1524, Sea = 3, Monster = "Pirate Millionaire",  Quest = "PiratePortQuest",   Level = 1, NPC = CFrame.new(-290, 42, 5581)},
    {Min = 1525, Max = 1574, Sea = 3, Monster = "Pistol Billionaire",  Quest = "PiratePortQuest",   Level = 2, NPC = CFrame.new(-290, 42, 5581)},
    {Min = 1575, Max = 1599, Sea = 3, Monster = "Dragon Crew Warrior", Quest = "AmazonQuest",       Level = 1, NPC = CFrame.new(5832, 51, -1101)},
    {Min = 1600, Max = 1624, Sea = 3, Monster = "Dragon Crew Archer",  Quest = "AmazonQuest",       Level = 2, NPC = CFrame.new(5832, 51, -1101)},
    {Min = 1625, Max = 1649, Sea = 3, Monster = "Female Islander",     Quest = "AmazonQuest2",      Level = 1, NPC = CFrame.new(5446, 601, 749)},
    {Min = 1650, Max = 1699, Sea = 3, Monster = "Giant Islander",      Quest = "AmazonQuest2",      Level = 2, NPC = CFrame.new(5446, 601, 749)},
    {Min = 1700, Max = 1724, Sea = 3, Monster = "Marine Commodore",    Quest = "MarineTreeIsland",  Level = 1, NPC = CFrame.new(2180, 27, -6741)},
    {Min = 1725, Max = 1774, Sea = 3, Monster = "Marine Rear Admiral", Quest = "MarineTreeIsland",  Level = 2, NPC = CFrame.new(2180, 27, -6741)},
    {Min = 1775, Max = 1799, Sea = 3, Monster = "Fishman Raider",      Quest = "DeepForestIsland3", Level = 1, NPC = CFrame.new(-10581, 330, -8761)},
    {Min = 1800, Max = 1824, Sea = 3, Monster = "Fishman Captain",     Quest = "DeepForestIsland3", Level = 2, NPC = CFrame.new(-10581, 330, -8761)},
    {Min = 1825, Max = 1849, Sea = 3, Monster = "Forest Pirate",       Quest = "DeepForestIsland",  Level = 1, NPC = CFrame.new(-13234, 331, -7625)},
    {Min = 1850, Max = 1899, Sea = 3, Monster = "Mythological Pirate", Quest = "DeepForestIsland",  Level = 2, NPC = CFrame.new(-13234, 331, -7625)},
    {Min = 1900, Max = 1924, Sea = 3, Monster = "Jungle Pirate",       Quest = "DeepForestIsland2", Level = 1, NPC = CFrame.new(-12680, 388, -9902)},
    {Min = 1925, Max = 1974, Sea = 3, Monster = "Musketeer Pirate",    Quest = "DeepForestIsland2", Level = 2, NPC = CFrame.new(-12680, 388, -9902)},
    {Min = 1975, Max = 1999, Sea = 3, Monster = "Reborn Skeleton",     Quest = "HauntedQuest1",     Level = 1, NPC = CFrame.new(-9479, 141, 5566)},
    {Min = 2000, Max = 2024, Sea = 3, Monster = "Living Zombie",       Quest = "HauntedQuest1",     Level = 2, NPC = CFrame.new(-9479, 141, 5566)},
    {Min = 2025, Max = 2049, Sea = 3, Monster = "Demonic Soul",        Quest = "HauntedQuest2",     Level = 1, NPC = CFrame.new(-9516, 172, 6078)},
    {Min = 2050, Max = 2074, Sea = 3, Monster = "Posessed Mummy",      Quest = "HauntedQuest2",     Level = 2, NPC = CFrame.new(-9516, 172, 6078)},
    {Min = 2075, Max = 2099, Sea = 3, Monster = "Peanut Scout",        Quest = "NutsIslandQuest",   Level = 1, NPC = CFrame.new(-2104, 38, -10194)},
    {Min = 2100, Max = 2124, Sea = 3, Monster = "Peanut President",    Quest = "NutsIslandQuest",   Level = 2, NPC = CFrame.new(-2104, 38, -10194)},
    {Min = 2125, Max = 2149, Sea = 3, Monster = "Ice Cream Chef",      Quest = "IceCreamIslandQuest", Level = 1, NPC = CFrame.new(-820, 65, -10965)},
    {Min = 2150, Max = 2199, Sea = 3, Monster = "Ice Cream Commander", Quest = "IceCreamIslandQuest", Level = 2, NPC = CFrame.new(-820, 65, -10965)},
    {Min = 2200, Max = 2224, Sea = 3, Monster = "Cookie Crafter",      Quest = "CakeQuest1",        Level = 1, NPC = CFrame.new(-2021, 37, -12028)},
    {Min = 2225, Max = 2249, Sea = 3, Monster = "Cake Guard",          Quest = "CakeQuest1",        Level = 2, NPC = CFrame.new(-2021, 37, -12028)},
    {Min = 2250, Max = 2274, Sea = 3, Monster = "Baking Staff",        Quest = "CakeQuest2",        Level = 1, NPC = CFrame.new(-1927, 37, -12842)},
    {Min = 2275, Max = 2299, Sea = 3, Monster = "Head Baker",          Quest = "CakeQuest2",        Level = 2, NPC = CFrame.new(-1927, 37, -12842)},
    {Min = 2300, Max = 2324, Sea = 3, Monster = "Cocoa Warrior",       Quest = "ChocQuest1",        Level = 1, NPC = CFrame.new(233, 29, -12201)},
    {Min = 2325, Max = 2349, Sea = 3, Monster = "Chocolate Bar Battler", Quest = "ChocQuest1",      Level = 2, NPC = CFrame.new(233, 29, -12201)},
    {Min = 2350, Max = 2374, Sea = 3, Monster = "Sweet Thief",         Quest = "ChocQuest2",        Level = 1, NPC = CFrame.new(150, 30, -12774)},
    {Min = 2375, Max = 2399, Sea = 3, Monster = "Candy Rebel",         Quest = "ChocQuest2",        Level = 2, NPC = CFrame.new(150, 30, -12774)},
    {Min = 2400, Max = 2424, Sea = 3, Monster = "Candy Pirate",        Quest = "CandyQuest1",       Level = 1, NPC = CFrame.new(-1150, 20, -14446)},
    {Min = 2425, Max = 2449, Sea = 3, Monster = "Snow Demon",          Quest = "CandyQuest1",       Level = 2, NPC = CFrame.new(-1150, 20, -14446)},
    {Min = 2450, Max = 2474, Sea = 3, Monster = "Isle Outlaw",         Quest = "TikiQuest1",        Level = 1, NPC = CFrame.new(-16547, 55, -172)},
    {Min = 2475, Max = 2499, Sea = 3, Monster = "Island Boy",          Quest = "TikiQuest1",        Level = 2, NPC = CFrame.new(-16547, 55, -172)},
    {Min = 2500, Max = 2524, Sea = 3, Monster = "Sun-kissed Warrior",  Quest = "TikiQuest2",        Level = 1, NPC = CFrame.new(-16539, 55, 1051)},
    {Min = 2525, Max = 2549, Sea = 3, Monster = "Isle Champion",       Quest = "TikiQuest2",        Level = 2, NPC = CFrame.new(-16539, 55, 1051)},
    {Min = 2550, Max = 2574, Sea = 3, Monster = "Serpent Hunter",      Quest = "TikiQuest3",        Level = 1, NPC = CFrame.new(-16665, 105, 1579)},
    {Min = 2575, Max = 2800, Sea = 3, Monster = "Skull Slayer",        Quest = "TikiQuest3",        Level = 2, NPC = CFrame.new(-16665, 105, 1579)}
}

local function GetQuestForLevel()
    local MyLevel = LocalPlayer.Data.Level.Value
    local CurrentSea = IsSea1 and 1 or (IsSea2 and 2 or 3)
    local Fallback = nil

    for _, q in ipairs(QuestDatabase) do
        if q.Sea == CurrentSea then
            Fallback = q
            if MyLevel >= q.Min and MyLevel <= q.Max then
                return q
            end
        end
    end
    return Fallback
end

-- ==========================================
-- 5. TỰ ĐỘNG CHUYỂN SEA KHI ĐỦ CẤP
-- ==========================================
local function CheckSeaTravel()
    local MyLevel = LocalPlayer.Data.Level.Value
    if IsSea1 and MyLevel >= 700 then
        pcall(function()
            ReplicatedStorage.Remotes.CommF_:InvokeServer("TravelDressrosa")
        end)
    elseif IsSea2 and MyLevel >= 1500 then
        pcall(function()
            ReplicatedStorage.Remotes.CommF_:InvokeServer("TravelZou")
        end)
    end
end

-- ==========================================
-- 6. BAY TỚI ĐẢO TRONG 1 GIÂY, NOCLIP, GOM QUÁI & ĐÁNH TỐC ĐỘ CAO
-- ==========================================
RunService.Stepped:Connect(function()
    if _G.AutoFarm and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
        if LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.Velocity = Vector3.zero
        end
    end
end)

local ActiveTween = nil
local LastTweenTarget = nil

local function MoveToTarget(targetCFrame, isIslandJump)
    local Char = LocalPlayer.Character
    if not Char or not Char:FindFirstChild("HumanoidRootPart") then return end
    local Root = Char.HumanoidRootPart
    local Dist = (targetCFrame.Position - Root.Position).Magnitude

    if Dist <= 14 then
        if ActiveTween then ActiveTween:Cancel() end
        LastTweenTarget = nil
        Root.CFrame = targetCFrame
        return
    end

    if LastTweenTarget and (LastTweenTarget.Position - targetCFrame.Position).Magnitude < 5 and ActiveTween and ActiveTween.PlaybackState == Enum.PlaybackState.Playing then
        return
    end

    LastTweenTarget = targetCFrame
    local Duration = isIslandJump and _G.IslandTravelTime or math.clamp(Dist / 1600, 0.08, 0.35)

    if ActiveTween then ActiveTween:Cancel() end
    ActiveTween = TweenService:Create(
        Root,
        TweenInfo.new(Duration, Enum.EasingStyle.Linear),
        {CFrame = targetCFrame}
    )
    ActiveTween:Play()
end

local function EnableBusoHaki()
    if not _G.AutoHaki then return end
    local Char = LocalPlayer.Character
    if Char and not Char:FindFirstChild("HasBuso") then
        pcall(function()
            ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso")
        end)
    end
end

local function MatchesAttackStyle(tool, style)
    if not tool or not tool:IsA("Tool") then return false end
    local tip = string.lower(tostring(tool.ToolTip or ""))
    local name = string.lower(tostring(tool.Name or ""))

    if style == "Combat" then
        return tip:find("melee") or tip:find("fighting") or name:find("combat") or name:find("leg") or name:find("karate") or name:find("claws") or name:find("sanguine") or name:find("godhuman") or name:find("dragon") or name:find("electric")
    elseif style == "Sword" then
        return tip:find("sword") or name:find("cutlass") or name:find("katana") or name:find("saber") or name:find("pipe") or name:find("blade") or name:find("trident") or name:find("dagger")
    elseif style == "Gun" then
        return tip:find("gun") or name:find("pistol") or name:find("musket") or name:find("rifle") or name:find("cannon") or name:find("bow") or name:find("kabucha")
    elseif style == "BloxFruit" then
        return tip:find("blox fruit") or tip:find("fruit") or name:find("flame") or name:find("ice") or name:find("light") or name:find("magma") or name:find("buddha") or name:find("dough") or name:find("leopard") or name:find("portal") or name:find("venom")
    end
    return false
end

local function FindToolByStyle(container, style)
    if not container then return nil end
    for _, item in ipairs(container:GetChildren()) do
        if MatchesAttackStyle(item, style) then
            return item
        end
    end
    return nil
end

local function EquipWeaponByStyle()
    local Char = LocalPlayer.Character
    local Humanoid = Char and Char:FindFirstChildOfClass("Humanoid")
    local Backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if not Char or not Humanoid then return end

    local equipped = FindToolByStyle(Char, _G.AttackStyle)
    if equipped then return equipped end

    local candidate = FindToolByStyle(Backpack, _G.AttackStyle)
    if candidate then
        Humanoid:EquipTool(candidate)
        return candidate
    end
    return nil
end

local function GatherNearbyMobs(anchorEnemy, monsterName)
    local anchorRoot = anchorEnemy and anchorEnemy:FindFirstChild("HumanoidRootPart")
    if not anchorRoot then return end
    local gatherPos = anchorRoot.CFrame

    for _, mob in ipairs(workspace.Enemies:GetChildren()) do
        if mob ~= anchorEnemy
            and mob.Name == monsterName
            and mob:FindFirstChild("Humanoid")
            and mob.Humanoid.Health > 0
            and mob:FindFirstChild("HumanoidRootPart") then

            local mobRoot = mob.HumanoidRootPart
            if (mobRoot.Position - gatherPos.Position).Magnitude <= _G.BringMobRange then
                mobRoot.CanCollide = false
                mob.Humanoid.WalkSpeed = 0
                mobRoot.CFrame = gatherPos
            end
        end
    end
end

-- Kích hoạt đánh liên tục mỗi khung hình cho Tool đang cầm + VirtualUser
RunService.RenderStepped:Connect(function()
    if _G.AutoFarm then
        pcall(function()
            local Char = LocalPlayer.Character
            if Char then
                for _, item in ipairs(Char:GetChildren()) do
                    if item:IsA("Tool") and MatchesAttackStyle(item, _G.AttackStyle) then
                        item:Activate()
                    end
                end
            end
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(1280, 672))
        end)
    end
end)

-- ==========================================
-- 7. VÒNG LẶP AUTO FARM CHÍNH
-- ==========================================
local LastQuestName = ""

task.spawn(function()
    while task.wait(0.05) do
        if _G.AutoFarm then
            pcall(function()
                local Char = LocalPlayer.Character
                local Root = Char and Char:FindFirstChild("HumanoidRootPart")
                if not Root then return end

                CheckSeaTravel()

                local QuestData = GetQuestForLevel()
                if not QuestData then return end

                local QuestGui = LocalPlayer.PlayerGui:FindFirstChild("Main")
                    and LocalPlayer.PlayerGui.Main:FindFirstChild("Quest")

                local DistToNPC = (QuestData.NPC.Position - Root.Position).Magnitude
                local IsNewQuest = (QuestData.Quest ~= LastQuestName)

                if IsNewQuest then
                    LastQuestName = QuestData.Quest
                    if QuestGui and QuestGui.Visible then
                        pcall(function()
                            ReplicatedStorage.Remotes.CommF_:InvokeServer("AbandonQuest")
                        end)
                    end
                end

                if IsNewQuest or DistToNPC > 800 then
                    MoveToTarget(QuestData.NPC * CFrame.new(0, 4, 4), true)
                end

                if not QuestGui or not QuestGui.Visible then
                    pcall(function()
                        ReplicatedStorage.Remotes.CommF_:InvokeServer("StartQuest", QuestData.Quest, QuestData.Level)
                    end)
                    if DistToNPC > 12 then
                        MoveToTarget(QuestData.NPC * CFrame.new(0, 4, 4), false)
                    end
                    return
                end

                local FoundEnemy = false
                for _, enemy in pairs(workspace.Enemies:GetChildren()) do
                    if enemy.Name == QuestData.Monster
                        and enemy:FindFirstChild("Humanoid")
                        and enemy.Humanoid.Health > 0
                        and enemy:FindFirstChild("HumanoidRootPart") then

                        FoundEnemy = true
                        EnableBusoHaki()
                        EquipWeaponByStyle()

                        enemy.HumanoidRootPart.CanCollide = false
                        enemy.Humanoid.WalkSpeed = 0
                        GatherNearbyMobs(enemy, QuestData.Monster)

                        local MobPos = enemy.HumanoidRootPart.CFrame * CFrame.new(0, 10, 0) * CFrame.Angles(math.rad(-90), 0, 0)
                        MoveToTarget(MobPos, false)
                        break
                    end
                end

                if not FoundEnemy and DistToNPC > 25 then
                    MoveToTarget(QuestData.NPC * CFrame.new(0, 20, 0), false)
                end
            end)
        end
    end
end)
