-- ==========================================
-- 1. KHỞI TẠO & CẤU HÌNH
-- ==========================================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

_G.AutoFarm = true -- Bật sẵn ngay khi chạy script (đổi thành false nếu muốn tắt)
_G.SelectedWeapon = "Combat" -- Đổi tên võ/kiếm bạn đang dùng (VD: "Combat", "Black Leg", "Saber"...)

-- ==========================================
-- 2. DANH SÁCH NHIỆM VỤ (Tự thêm mốc Level cao hơn vào đây)
-- ==========================================
local QuestList = {
    {Min = 1,  Max = 9,  Monster = "Bandit",  Quest = "BanditQuest1", Level = 1},
    {Min = 10, Max = 14, Monster = "Monkey",  Quest = "JungleQuest",  Level = 1},
    {Min = 15, Max = 29, Monster = "Gorilla", Quest = "JungleQuest",  Level = 2},
    {Min = 30, Max = 39, Monster = "Pirate",  Quest = "BuggyQuest1",  Level = 1},
    {Min = 40, Max = 59, Monster = "Brute",   Quest = "BuggyQuest1",  Level = 2}
}

local function GetQuest()
    local MyLevel = LocalPlayer.Data.Level.Value
    for _, q in ipairs(QuestList) do
        if MyLevel >= q.Min and MyLevel <= q.Max then
            return q
        end
    end
    return QuestList[#QuestList]
end

-- ==========================================
-- 3. CHỐNG RƠI & XUYÊN VẬT THỂ (NOCLIP)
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

-- ==========================================
-- 4. BAY SIÊU TỐC (< 1 GIÂY) & ĐÁNH KHÔNG ĐỘ TRỄ
-- ==========================================
-- Ép thời gian bay cố định 0.35 giây bất kể khoảng cách trong cùng đảo
local function InstantTween(targetCFrame)
    local Char = LocalPlayer.Character
    if Char and Char:FindFirstChild("HumanoidRootPart") then
        local Tween = TweenService:Create(
            Char.HumanoidRootPart,
            TweenInfo.new(0.35, Enum.EasingStyle.Linear),
            {CFrame = targetCFrame}
        )
        Tween:Play()
    end
end

-- Tự trang bị vũ khí
local function EquipWeapon()
    local Char = LocalPlayer.Character
    local Backpack = LocalPlayer.Backpack
    if Char and Backpack and not Char:FindFirstChild(_G.SelectedWeapon) then
        local Tool = Backpack:FindFirstChild(_G.SelectedWeapon)
        if Tool then
            Char.Humanoid:EquipTool(Tool)
        end
    end
end

-- Đánh liên tục theo từng khung hình (RenderStepped ~60+ lần/giây)
RunService.RenderStepped:Connect(function()
    if _G.AutoFarm then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:Button1Down(Vector2.new(1280, 672))
        end)
    end
end)

-- ==========================================
-- 5. VÒNG LẶP FARM CHÍNH
-- ==========================================
task.spawn(function()
    while task.wait(0.05) do
        if _G.AutoFarm then
            pcall(function()
                local Char = LocalPlayer.Character
                if not Char or not Char:FindFirstChild("HumanoidRootPart") then return end

                local QuestData = GetQuest()
                local QuestGui = LocalPlayer.PlayerGui.Main.Quest

                -- 1. Nhận nhiệm vụ từ xa ngay lập tức mà không cần bay tới NPC
                if not QuestGui.Visible then
                    ReplicatedStorage.Remotes.CommF_:InvokeServer("StartQuest", QuestData.Quest, QuestData.Level)
                end

                -- 2. Tìm quái và bay thẳng lên đầu quái trong 0.35s
                for _, enemy in pairs(workspace.Enemies:GetChildren()) do
                    if enemy.Name == QuestData.Monster and enemy:FindFirstChild("Humanoid") and enemy.Humanoid.Health > 0 and enemy:FindFirstChild("HumanoidRootPart") then
                        EquipWeapon()

                        -- Khóa di chuyển quái
                        enemy.HumanoidRootPart.CanCollide = false
                        enemy.Humanoid.WalkSpeed = 0

                        -- Bay lên trên đầu quái 13 studs
                        InstantTween(enemy.HumanoidRootPart.CFrame * CFrame.new(0, 13, 0) * CFrame.Angles(math.rad(-90), 0, 0))
                        break
                    end
                end
            end)
        end
    end
end)
