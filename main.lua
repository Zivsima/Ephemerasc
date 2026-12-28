--!nocheck
-- Voice Blip (novoline V1) + Credit Notif — henzysio

repeat task.wait() until game:IsLoaded()

local CREDIT     = "henzysio"
local AVATAR_URL = "https://cdn.discordapp.com/avatars/788618129718771722/c6e45bc1de967c70b45865ad780988d1.webp?size=128"
local OFF_TIME   = 3 -- detik voice terputus
local UI_TIME    = 6 -- detik notif sebelum auto-close

local Players        = game:GetService("Players")
local TweenService   = game:GetService("TweenService")
local LocalPlayer    = Players.LocalPlayer

local cloneref       = type(cloneref) == "function" and cloneref or function(v) return v end
local getconnections = type(getconnections) == "function" and getconnections or nil

local VoiceChatService  = cloneref(game:GetService("VoiceChatService"))
local VoiceChatInternal = cloneref(game:GetService("VoiceChatInternal"))
local CoreGui           = cloneref(game:GetService("CoreGui"))

--=========================================================
-- 🎨 NOTIF CREDIT (avatar Discord + henzysio)
--=========================================================
local function CreateCreditUI()
    local gui = Instance.new("ScreenGui")
    gui.Name = "HenzysioCredit"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 100
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 236, 0, 74)
    frame.Position = UDim2.new(1, -20, 0, 20)
    frame.AnchorPoint = Vector2.new(1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    frame.BackgroundTransparency = 0.06
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = frame

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(88, 101, 242) -- Discord blurple
    stroke.Thickness = 1.2
    stroke.Transparency = 0.35
    stroke.Parent = frame

    -- Foto profil Discord (lingkaran)
    local avatar = Instance.new("ImageLabel")
    avatar.Size = UDim2.new(0, 46, 0, 46)
    avatar.Position = UDim2.new(0, 12, 0.5, 0)
    avatar.AnchorPoint = Vector2.new(0, 0.5)
    avatar.BackgroundColor3 = Color3.fromRGB(35, 35, 44)
    avatar.BorderSizePixel = 0
    avatar.Image = AVATAR_URL
    avatar.ScaleType = Enum.ScaleType.Crop
    avatar.Parent = frame

    local avatarCorner = Instance.new("UICorner")
    avatarCorner.CornerRadius = UDim.new(1, 0)
    avatarCorner.Parent = avatar

    local tag = Instance.new("TextLabel")
    tag.Size = UDim2.new(0, 160, 0, 14)
    tag.Position = UDim2.new(0, 68, 0, 16)
    tag.BackgroundTransparency = 1
    tag.Font = Enum.Font.GothamBold
    tag.TextSize = 9
    tag.TextXAlignment = Enum.TextXAlignment.Left
    tag.TextColor3 = Color3.fromRGB(88, 101, 242)
    tag.Text = "DISCORD CREDIT"
    tag.Parent = frame

    local name = Instance.new("TextLabel")
    name.Size = UDim2.new(0, 160, 0, 22)
    name.Position = UDim2.new(0, 68, 0, 29)
    name.BackgroundTransparency = 1
    name.Font = Enum.Font.GothamBold
    name.TextSize = 16
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.TextColor3 = Color3.fromRGB(240, 240, 250)
    name.Text = CREDIT
    name.Parent = frame

    -- Garis hijau bawah: menyusut dari kiri ke kanan selama 6 detik
    local track = Instance.new("Frame")
    track.AnchorPoint = Vector2.new(0, 1)
    track.Position = UDim2.new(0, 12, 1, -7)
    track.Size = UDim2.new(1, -24, 0, 3)
    track.BackgroundColor3 = Color3.fromRGB(38, 52, 46)
    track.BorderSizePixel = 0
    track.Parent = frame

    local bar = Instance.new("Frame")
    bar.AnchorPoint = Vector2.new(1, 0.5)
    bar.Position = UDim2.new(1, 0, 0.5, 0)
    bar.Size = UDim2.new(1, 0, 1, 0)
    bar.BackgroundColor3 = Color3.fromRGB(0, 255, 130)
    bar.BorderSizePixel = 0
    bar.Parent = track

    pcall(function()
        TweenService:Create(bar, TweenInfo.new(UI_TIME, Enum.EasingStyle.Linear), {
            Size = UDim2.new(0, 0, 1, 0),
        }):Play()
    end)

    task.delay(UI_TIME, function()
        if not gui.Parent then return end
        pcall(function()
            TweenService:Create(frame, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                BackgroundTransparency = 1,
                Position = UDim2.new(1, 10, 0, 20),
                Size = UDim2.new(0, 200, 0, 60),
            }):Play()
            for _, d in ipairs(frame:GetDescendants()) do
                local info = TweenInfo.new(0.35)
                if d:IsA("TextLabel") then
                    pcall(function() TweenService:Create(d, info, { TextTransparency = 1 }):Play() end)
                elseif d:IsA("ImageLabel") then
                    pcall(function() TweenService:Create(d, info, { ImageTransparency = 1, BackgroundTransparency = 1 }):Play() end)
                elseif d:IsA("Frame") then
                    pcall(function() TweenService:Create(d, info, { BackgroundTransparency = 1 }):Play() end)
                elseif d:IsA("UIStroke") then
                    pcall(function() TweenService:Create(d, info, { Transparency = 1 }):Play() end)
                end
            end
        end)
        task.delay(0.45, function()
            pcall(function() gui:Destroy() end)
        end)
    end)
end

CreateCreditUI()

--=========================================================
-- 🔊 VOICE DISCONNECT (VC Bypasser V1 dari novoline.lua)
--=========================================================
local function FindMicLabel()
    local tba = CoreGui:FindFirstChild("TopBarApp", true)
    tba = tba and tba:FindFirstChild("TopBarApp", 5)
    local lf  = tba and tba:FindFirstChild("UnibarLeftFrame", 5)
    local um  = lf  and lf:FindFirstChild("UnibarMenu", 5)
    local n2  = um  and um:FindFirstChild("2", 5)
    local n3  = n2  and n2:FindFirstChild("3", 5)
    local tmi = n3  and n3:FindFirstChild("toggle_mic_mute", true)
    if not tmi then return nil end
    local frame = tmi:FindFirstChild("IntegrationIconFrame", true)
    local icon  = frame and frame:FindFirstChild("IntegrationIcon", true)
    return icon and icon:FindFirstChild("1")
end

local function WaitMicUnmuted()
    local muted = "rbxasset://textures/ui/VoiceChat/MicLight/Muted.png"
    for _ = 1, 6 do
        local label = FindMicLabel()
        if label and label.Image ~= muted and label.Image ~= "" then
            return
        end
        task.wait(1)
    end
end

task.spawn(function()
    task.wait(1.5)
    pcall(WaitMicUnmuted)

    local okLeave, errLeave = pcall(function()
        VoiceChatService:leaveVoice()
    end)
    if not okLeave then
        warn("[VCBypasser] leaveVoice gagal: " .. tostring(errLeave))
        return
    end
    print("[VCBypasser] Voice terputus")

    task.wait(OFF_TIME)

    if getconnections then
        pcall(function()
            local h = getconnections(VoiceChatInternal.StateChanged)
            for y = 7, #h do
                if h[y] then h[y]:Disable() end
            end
        end)
    end

    task.wait(3)

    local okJoin, errJoin = pcall(function()
        VoiceChatService:joinVoice()
    end)
    if okJoin then
        pcall(function() VoiceChatInternal:PublishPause(false) end)
        print("[VCBypasser] Voice tersambung lagi")
    else
        warn("[VCBypasser] joinVoice gagal: " .. tostring(errJoin))
    end
end)
