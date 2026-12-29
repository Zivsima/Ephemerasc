--!nocheck
-- Voice Blip (novoline-style) + Soft Credit Notification V6 — henzysio

repeat task.wait() until game:IsLoaded()

local Players        = game:GetService("Players")
local TweenService   = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local Workspace      = game:GetService("Workspace")

local Player    = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local Camera    = Workspace.CurrentCamera

local cloneref       = type(cloneref) == "function" and cloneref or function(v) return v end
local getconnections = type(getconnections) == "function" and getconnections or nil

local VoiceChatService  = cloneref(game:GetService("VoiceChatService"))
local VoiceChatInternal = cloneref(game:GetService("VoiceChatInternal"))
local CoreGui           = cloneref(game:GetService("CoreGui"))

local CONFIG = {
    DISPLAY_TIME = 3,
    AVATAR_ID = "rbxassetid://95676606133487",
    TITLE_TEXT = "henzysio",
    MESSAGE_TEXT = "Discord credit • script loaded.",

    -- Palet warna soft / kalem
    BG_COLOR     = Color3.fromRGB(30, 31, 36),
    TITLE_COLOR  = Color3.fromRGB(235, 236, 240),
    TEXT_COLOR   = Color3.fromRGB(165, 168, 178),
    BAR_BG       = Color3.fromRGB(48, 50, 58),
    BAR_FILL     = Color3.fromRGB(120, 175, 145),
    STROKE_COLOR = Color3.fromRGB(58, 60, 70),

    MIN_SCALE = 0.72,
    MAX_SCALE = 1.25,
}

local OFF_TIME = 3

local oldGui = PlayerGui:FindFirstChild("SoftNotification")
if oldGui then
    oldGui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SoftNotification"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999
ScreenGui.Parent = PlayerGui

local Frame = Instance.new("Frame")
Frame.Name = "Notification"
Frame.Size = UDim2.fromOffset(310, 86)
Frame.Position = UDim2.new(1, 360, 1, -24)
Frame.AnchorPoint = Vector2.new(1, 1)
Frame.BackgroundColor3 = CONFIG.BG_COLOR
Frame.BorderSizePixel = 0
Frame.ClipsDescendants = true
Frame.Parent = ScreenGui

local FrameCorner = Instance.new("UICorner")
FrameCorner.CornerRadius = UDim.new(0, 14)
FrameCorner.Parent = Frame

local FrameStroke = Instance.new("UIStroke")
FrameStroke.Thickness = 1
FrameStroke.Color = CONFIG.STROKE_COLOR
FrameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
FrameStroke.Parent = Frame

local UIScale = Instance.new("UIScale")
UIScale.Parent = Frame

local function updateScale()
    local vp = Camera.ViewportSize
    local scaleX = vp.X / 1280
    local scaleY = vp.Y / 720
    local rawScale = math.min(scaleX, scaleY)
    UIScale.Scale = math.clamp(rawScale, CONFIG.MIN_SCALE, CONFIG.MAX_SCALE)
end

updateScale()
local resizeConn = Camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)

local Avatar = Instance.new("ImageLabel")
Avatar.Name = "Avatar"
Avatar.Size = UDim2.fromOffset(46, 46)
Avatar.Position = UDim2.fromOffset(14, 14)
Avatar.BackgroundColor3 = Color3.fromRGB(45, 47, 54)
Avatar.BorderSizePixel = 0
Avatar.Image = CONFIG.AVATAR_ID
Avatar.ScaleType = Enum.ScaleType.Crop
Avatar.Parent = Frame

local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(1, 0)
AvatarCorner.Parent = Avatar

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(1, -104, 0, 20)
Title.Position = UDim2.fromOffset(72, 14)
Title.BackgroundTransparency = 1
Title.Text = CONFIG.TITLE_TEXT
Title.TextColor3 = CONFIG.TITLE_COLOR
Title.TextSize = 13
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Frame

local Message = Instance.new("TextLabel")
Message.Name = "Message"
Message.Size = UDim2.new(1, -86, 0, 26)
Message.Position = UDim2.fromOffset(72, 34)
Message.BackgroundTransparency = 1
Message.Text = CONFIG.MESSAGE_TEXT
Message.TextColor3 = CONFIG.TEXT_COLOR
Message.TextSize = 11.5
Message.Font = Enum.Font.Gotham
Message.TextWrapped = true
Message.TextXAlignment = Enum.TextXAlignment.Left
Message.TextYAlignment = Enum.TextYAlignment.Top
Message.Parent = Frame

local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "Close"
CloseBtn.Size = UDim2.fromOffset(20, 20)
CloseBtn.Position = UDim2.new(1, -28, 0, 12)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Color3.fromRGB(130, 134, 145)
CloseBtn.TextSize = 16
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = Frame

local Track = Instance.new("Frame")
Track.Name = "ProgressTrack"
Track.Size = UDim2.new(1, -28, 0, 4)
Track.Position = UDim2.new(0, 14, 1, -14)
Track.BackgroundColor3 = CONFIG.BAR_BG
Track.BorderSizePixel = 0
Track.ClipsDescendants = true
Track.Parent = Frame

local TrackCorner = Instance.new("UICorner")
TrackCorner.CornerRadius = UDim.new(1, 0)
TrackCorner.Parent = Track

local Progress = Instance.new("Frame")
Progress.Name = "Progress"
Progress.AnchorPoint = Vector2.new(1, 0.5)
Progress.Position = UDim2.new(1, 0, 0.5, 0)
Progress.Size = UDim2.new(1, 0, 1, 0)
Progress.BackgroundColor3 = CONFIG.BAR_FILL
Progress.BorderSizePixel = 0
Progress.Parent = Track

local ProgressCorner = Instance.new("UICorner")
ProgressCorner.CornerRadius = UDim.new(1, 0)
ProgressCorner.Parent = Progress

task.spawn(function()
    if _G._henzyVoiceStop then _G._henzyVoiceStop() end
    local stopped = false
    _G._henzyVoiceStop = function() stopped = true end

    local g, h, j, gc = VoiceChatService, VoiceChatInternal, CoreGui, getconnections
    local mutedIcon = "rbxasset://textures/ui/VoiceChat/MicLight/Muted.png"

    local q, img, t = nil, nil, nil
    local function findMic()
        q, img, t = nil, nil, nil
        pcall(function()
            for _, v in ipairs(j:GetDescendants()) do
                if v.Name == "toggle_mic_mute" then
                    q = v
                elseif v.Name == "RedVoiceDot" and v:IsA("GuiObject") then
                    t = v
                end
            end
            if q then
                local r = q:FindFirstChild("IntegrationIconFrame", true)
                local s = r and r:FindFirstChild("IntegrationIcon", true)
                img = s and s:FindFirstChild("1")
            end
        end)
    end

    task.wait(0.5) -- jalan barengan notif biar perubahan voice nyatu sama aktivitas load

    findMic()
    if not q then
        pcall(function() g:joinVoice() end)
        task.wait(1.5)
        findMic()
    end

    local nativeUnmuted = "rbxasset://textures/ui/VoiceChat/MicLight/Unmuted0.png"
    repeat
        findMic()
        if img and img.Image and img.Image ~= mutedIcon and img.Image ~= "" then
            nativeUnmuted = img.Image
            break
        end
        task.wait(1)
    until stopped
    if stopped then return end

    pcall(function() g:leaveVoice() end)
    print("[VoiceBlip] Voice terputus " .. tostring(OFF_TIME) .. "s")
    task.wait(OFF_TIME)

    if gc then
        pcall(function()
            local conns = gc(h.StateChanged)
            for idx = 7, #conns do
                if conns[idx] then conns[idx]:Disable() end
            end
        end)
    end
    task.wait(3)

    pcall(function() g:joinVoice() end)
    task.wait(1)
    findMic()

    local muted = false
    local muteLock = nil

    local function watchMutedIcon()
        if muteLock then
            muteLock:Disconnect()
            muteLock = nil
        end
        if not img then return end
        muteLock = img:GetPropertyChangedSignal("Image"):Connect(function()
            if muted and img.Image ~= mutedIcon then
                pcall(function() img.Image = mutedIcon end)
            end
        end)
    end

    local function setMuted(state)
        muted = state and true or false
        task.spawn(function()
            pcall(function() h:PublishPause(muted) end)
        end)
        if t and t.Parent then t.Visible = not muted end

        pcall(function()
            if img and img.Parent then
                img.Image = muted and mutedIcon or nativeUnmuted
            end
        end)
        watchMutedIcon()
    end

    local host = (type(gethui) == "function" and gethui()) or j or PlayerGui
    local oldHit = host:FindFirstChild("HenzysioMicHit")
    if oldHit then oldHit:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name = "HenzysioMicHit"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 999999
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.Parent = host

    local hit = Instance.new("TextButton")
    hit.Name = "MicHitArea"
    hit.Size = UDim2.fromOffset(35, 35)
    hit.Position = UDim2.new(0, 164, 0, 17)
    hit.BackgroundTransparency = 1
    hit.TextTransparency = 1
    hit.Text = ""
    hit.Active = true
    hit.ZIndex = 10000
    hit.Parent = sg

    local function placeHit()
        if (not img or not img.Parent) then findMic() end
        local pos = nil
        if img and img.AbsolutePosition.X > 50 then
            pos = img.AbsolutePosition
        elseif q and q.AbsolutePosition.X > 50 then
            pos = q.AbsolutePosition
        end
        if pos and pos.X > 0 and pos.Y >= 0 then
            hit.Position = UDim2.new(0, pos.X + 14, 0, pos.Y + 13)
        end
        watchMutedIcon()
    end
    placeHit()
    task.spawn(function()
        while not stopped and sg.Parent do
            placeHit()
            task.wait(1)
        end
        sg:Destroy()
    end)

    hit.MouseButton1Click:Connect(function()
        setMuted(not muted)
    end)

    pcall(function()
        h.StateChanged:Connect(function()
            pcall(function() muted = h:IsPublishPaused() and true or false end)
            if t and t.Parent then t.Visible = not muted end
            pcall(function()
                if img and img.Parent then
                    img.Image = muted and mutedIcon or nativeUnmuted
                end
            end)
            watchMutedIcon()
        end)
    end)

    _G._henzyToggleMic = function(force)
        if type(force) == "boolean" then setMuted(force) else setMuted(not muted) end
        return muted
    end

    setMuted(false)
    print("[VoiceBlip] Selesai. Mic bawaan + indikator Roblox utuh, mute/unmute aktif.")
end)

local loadDone = false
task.spawn(function()
    pcall(function()
        ContentProvider:PreloadAsync({ Avatar })
    end)
    loadDone = true
end)

local waitStart = os.clock()
while not loadDone and (os.clock() - waitStart) < 4 do
    task.wait(0.05)
end

local isClosing = false
local isPaused = false

local function closeNotif()
    if isClosing then return end
    isClosing = true

    if resizeConn then
        resizeConn:Disconnect()
    end

    local exitTween = TweenService:Create(
        Frame,
        TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
        { Position = UDim2.new(1, 360, 1, -24) }
    )
    exitTween:Play()
    exitTween.Completed:Wait()
    if ScreenGui and ScreenGui.Parent then
        ScreenGui:Destroy()
    end
end

CloseBtn.MouseEnter:Connect(function()
    CloseBtn.TextColor3 = CONFIG.TITLE_COLOR
end)
CloseBtn.MouseLeave:Connect(function()
    CloseBtn.TextColor3 = Color3.fromRGB(130, 134, 145)
end)
CloseBtn.MouseButton1Click:Connect(closeNotif)

Frame.MouseEnter:Connect(function() isPaused = true end)
Frame.MouseLeave:Connect(function() isPaused = false end)

local EnterTween = TweenService:Create(
    Frame,
    TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    { Position = UDim2.new(1, -20, 1, -24) }
)
EnterTween:Play()
EnterTween.Completed:Wait()

local remaining = CONFIG.DISPLAY_TIME
local lastTick = os.clock()

while remaining > 0 and not isClosing do
    local now = os.clock()
    local dt = now - lastTick
    lastTick = now

    if not isPaused then
        remaining = math.max(0, remaining - dt)
        local ratio = remaining / CONFIG.DISPLAY_TIME
        Progress.Size = UDim2.new(ratio, 0, 1, 0)
    end

    task.wait(0.03)
end

closeNotif()
