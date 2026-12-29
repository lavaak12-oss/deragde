-- language: Luau, file: esp_aimbot.lua, runtime: Roblox Luau (Mobile & PC Executors), target: Place 107103871057311
-- Ocel-hub: Monochrome Black & White UI, Mobile-first Touch Controls, 3D-projected Boxes,
-- 2-pass R15/R6 Skeletons, Names/Distance/Weapon/HP, Bots & Sleepers, Ballistic Aimbot,
-- Bullet Tracers, and Full Color Customization.

if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task.wait()
    LocalPlayer = Players.LocalPlayer
end
local Camera = Workspace.CurrentCamera
local IsMobile = UserInputService.TouchEnabled and (not UserInputService.KeyboardEnabled or not UserInputService.MouseEnabled)

if getgenv and getgenv()._OcelHubUnload then
    pcall(getgenv()._OcelHubUnload)
elseif getgenv and getgenv()._VantaESPUnload then
    pcall(getgenv()._VantaESPUnload)
end

-- ============================================================================
-- CONFIGURATION
-- ============================================================================
local Config = {
    ESP = {
        Enabled = true,
        TeamCheck = false,          -- true = hide teammates
        ShowTeammates = true,
        ShowBots = true,            -- workspace.Scientists
        ShowSleepers = true,        -- workspace.Sleepers
        MaxDistance = 1200,         -- studs (~336m)
        Box = true,
        BoxStyle = "Corners",       -- "Corners" | "Full"
        BoxFill = true,
        BoxFillAlpha = 0.10,
        Skeleton = true,
        SkeletonThickness = 1.5,
        SkeletonMinHeight = 34,     -- hide skeleton when box height < 34px so distant targets stay clean
        HeadDot = false,
        Name = true,
        Distance = true,
        Weapon = true,
        HealthBar = true,
        HealthText = true,
        PlayerCounter = true,       -- top HUD counter (online, nearby enemies, bots)
        IgnoreDowned = false,
        Colors = {
            Enemy = Color3.fromRGB(255, 72, 72),
            EnemyVisible = Color3.fromRGB(255, 200, 70),
            Teammate = Color3.fromRGB(90, 215, 130),
            Downed = Color3.fromRGB(190, 125, 255),
            Bot = Color3.fromRGB(80, 190, 255),
            BotVisible = Color3.fromRGB(150, 235, 255),
            Sleeper = Color3.fromRGB(170, 178, 195),
            Skeleton = Color3.fromRGB(245, 245, 245),
            SkeletonDowned = Color3.fromRGB(190, 125, 255),
            SkeletonBot = Color3.fromRGB(185, 235, 255),
            SkeletonSleeper = Color3.fromRGB(185, 195, 210),
            Text = Color3.fromRGB(245, 245, 245),
            SubText = Color3.fromRGB(210, 210, 210),
            Outline = Color3.fromRGB(10, 10, 10),
            HPFull = Color3.fromRGB(70, 235, 65),
            HPLow = Color3.fromRGB(245, 55, 55),
        },
    },
    Aimbot = {
        Enabled = true,
        SilentAim = true,           -- redirects shots inside FOV without snapping camera
        SilentMethod = "Hook+View", -- "Hook+View" | "ViewSpoof" | "Hook"
        SilentHitChance = 100,      -- % of shots redirected
        SilentSnapline = true,      -- draws subtle line to locked silent target
        SnaplineColor = Color3.fromRGB(255, 255, 255),
        TriggerMode = IsMobile and "Button" or "ADS", -- "Button" | "ADS" | "Always"
        ButtonMode = "Hold",        -- "Hold" | "Toggle" (for floating AIM button)
        FOV = 135,                  -- pixels radius
        FullScreenFOV = false,      -- covers entire screen regardless of resolution
        ShowFOV = true,
        FOVColor = Color3.fromRGB(255, 255, 255),
        LockColor = Color3.fromRGB(90, 230, 130),
        TriggerBot = false,
        TriggerDelayMs = 20,        -- reaction delay before firing (ms)
        Smoothness = 4.5,           -- 1 = instant snap, 4-8 = smooth legit
        MaxDegPerSec = 580,         -- angular speed cap (AimWatchLook safe)
        TargetPart = "Head",        -- "Head" | "UpperTorso" | "Closest" | "LowerTorso"
        TargetPlayers = true,
        TargetBots = true,
        TargetSleepers = false,
        TeamCheck = true,
        VisibilityCheck = true,
        IgnoreDowned = true,
        StickyTarget = true,
        Prediction = true,
        GravityComp = true,
        FallbackBulletSpeed = 1000,
        FallbackGravity = 60,
        MaxDistance = 1000,
    },
    Tracers = {
        Enabled = true,
        OwnTracers = true,
        EnemyTracers = false,
        BowTracers = true,
        ShowImpact = true,
        HighlightHits = true,
        Style = "3D Beam",          -- "3D Beam" | "2D Line"
        Lifetime = 0.85,
        Width = 0.14,
        MaxDistance = 900,
        OwnColor = Color3.fromRGB(110, 225, 255),
        HitColor = Color3.fromRGB(120, 255, 145),
        EnemyColor = Color3.fromRGB(255, 85, 85),
    },
    Misc = {
        NoRecoil = false,
        NoSpread = false,
        ThirdPerson = false,
        ThirdPersonDist = 11,       -- studs
        Fullbright = false,
        AntiAim = false,
        AntiAimMode = "Spin",       -- "Spin" | "Jitter" | "Backwards" | "Random"
        AntiAimSpeed = 22,          -- rad/s for Spin
        AntiAimPitch = "Down",      -- "Down" | "Up" | "Jitter" | "Off"
        PotatoGraphics = false,     -- FPS booster (smooth plastic, no grass/shadows/particles)
        NoJumpCooldown = true,      -- bypasses JumpLimiter 1s cooldown
        LongJump = false,
        LongJumpBoost = 26,         -- safe horizontal velocity (studs/s, avoids server rubberband)
        LongJumpHeight = 52,        -- vertical velocity (studs/s)
        SpeedBoost = false,
        SpeedValue = 22,            -- studs/s (safe against server rollback with sprint sync)
        Noclip = false,
        Invisibility = false,
        InvisMode = "FE Sink",      -- "FE Sink" | "Local"
        InvisSinkDepth = 8,         -- studs underground during Heartbeat network window
        Spider = false,
        SpiderSpeed = 22,           -- vertical wall climb speed (studs/s)
    },
    UI = {
        Open = not IsMobile,        -- on mobile start collapsed to clean OCEL pill
        LockHUD = IsMobile,         -- prevents accidental drag/floating on phones
        ToggleKey = Enum.KeyCode.Insert,
        AltToggleKey = Enum.KeyCode.RightShift,
    },
}

local METRES_PER_STUD = 0.28

-- ============================================================================
-- RIG DEFINITIONS (R15 + R6)
-- ============================================================================
local R15_BONES = {
    { "Head", "UpperTorso" },
    { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" },
    { "LeftUpperArm", "LeftLowerArm" },
    { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" },
    { "RightUpperArm", "RightLowerArm" },
    { "RightLowerArm", "RightHand" },
    { "LowerTorso", "LeftUpperLeg" },
    { "LeftUpperLeg", "LeftLowerLeg" },
    { "LeftLowerLeg", "LeftFoot" },
    { "LowerTorso", "RightUpperLeg" },
    { "RightUpperLeg", "RightLowerLeg" },
    { "RightLowerLeg", "RightFoot" },
}

local R6_BONES = {
    { "Head", "Torso" },
    { "Torso", "Left Arm" },
    { "Torso", "Right Arm" },
    { "Torso", "Left Leg" },
    { "Torso", "Right Leg" },
}

-- Simplified 7-bone LOD skeleton for distant models (prevents 14-bone overlap into a blob)
local R15_LOD_BONES = {
    { "Head", "UpperTorso" },
    { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftHand" },
    { "UpperTorso", "RightHand" },
    { "LowerTorso", "LeftFoot" },
    { "LowerTorso", "RightFoot" },
}

local AMMO_SPEED_MULT = {
    ExplosiveRifleAmmo = 0.8,
    IncendiaryRifleAmmo = 0.8,
    HVRifleAmmo = 1.2,
    HVPistolAmmo = 1.33,
    IncendiaryPistolAmmo = 0.75,
    Shell = 0.44,
    IncendiaryShell = 0.44,
    HVArrow = 1.6,
    BoneArrow = 0.9,
}

local BBOX_PARTS = {
    "Head", "UpperTorso", "LowerTorso", "Torso",
    "LeftHand", "RightHand", "LeftFoot", "RightFoot",
    "Left Arm", "Right Arm", "Left Leg", "Right Leg",
}

local CORNER_SIGNS = {
    Vector3.new(-1, -1, -1), Vector3.new( 1, -1, -1),
    Vector3.new(-1,  1, -1), Vector3.new( 1,  1, -1),
    Vector3.new(-1, -1,  1), Vector3.new( 1, -1,  1),
    Vector3.new(-1,  1,  1), Vector3.new( 1,  1,  1),
}

-- ============================================================================
-- STATE & GAME HELPERS
-- ============================================================================
local Connections = {}
local ESPPool = {}          -- [Player] -> ESP
local EntityPool = {}       -- [Model] -> { entry = ESP, kind = "Bot"|"Sleeper" }
local TeammateIds = {}      -- [UserId] = true
local VelocityCache = {}    -- [Model] -> { pos = Vector3, t = number, vel = Vector3 }
local VisibilityCache = setmetatable({}, { __mode = "k" }) -- [Model] -> { vis = bool, t = number }
local LockedTarget = nil
local AimButtonHeld = false
local AimButtonToggled = false
local AimHasLock = false

local RayParams = RaycastParams.new()
RayParams.FilterType = Enum.RaycastFilterType.Exclude
RayParams.IgnoreWater = true

local function AddConn(conn)
    table.insert(Connections, conn)
    return conn
end

local function IsPointerDownInput(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function IsPointerMoveInput(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
end

local function RefreshTeammates()
    table.clear(TeammateIds)
    local raw = LocalPlayer:GetAttribute("TeamMates")
    if type(raw) == "string" and raw ~= "" then
        for idStr in string.gmatch(raw, "%d+") do
            local uid = tonumber(idStr)
            if uid then
                TeammateIds[uid] = true
            end
        end
    end
end

local function IsTeammateUserId(uid)
    if type(uid) ~= "number" then return false end
    if uid == LocalPlayer.UserId or TeammateIds[uid] then return true end
    local myTid = LocalPlayer:GetAttribute("TeamId")
    if myTid ~= nil then
        for _, p in ipairs(Players:GetPlayers()) do
            if p.UserId == uid and p:GetAttribute("TeamId") == myTid then
                return true
            end
        end
    end
    return false
end

local function IsTeammate(player)
    if player == LocalPlayer then return true end
    if TeammateIds[player.UserId] then return true end
    local myTid = LocalPlayer:GetAttribute("TeamId")
    local theirTid = player:GetAttribute("TeamId")
    if myTid ~= nil and theirTid ~= nil and myTid == theirTid then return true end
    if LocalPlayer.Team ~= nil and player.Team == LocalPlayer.Team then return true end
    return false
end

local function IsDowned(character)
    return character:GetAttribute("Downed") == true
end

local function GetModelHealth(model, allowNoHumanoid)
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum then
        return hum.Health, math.max(1, hum.MaxHealth), true
    end
    local attrHp = model:GetAttribute("Health")
    if type(attrHp) == "number" then
        local attrMax = model:GetAttribute("MaxHealth")
        local maxHp = (type(attrMax) == "number" and attrMax > 0) and attrMax or 100
        return attrHp, maxHp, true
    end
    if allowNoHumanoid then
        return 100, 100, false
    end
    return 0, 100, false
end

local function GetEquippedWeaponName(character)
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Tool") then
            return child.Name
        end
    end
    return nil
end

local function GetWeaponBallistics()
    local char = LocalPlayer.Character
    if not char then
        return Config.Aimbot.FallbackBulletSpeed, Config.Aimbot.FallbackGravity
    end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then
        return Config.Aimbot.FallbackBulletSpeed, Config.Aimbot.FallbackGravity
    end
    local speed = tool:GetAttribute("BulletSpeed") or Config.Aimbot.FallbackBulletSpeed
    local gravity = tool:GetAttribute("BulletGravity") or Config.Aimbot.FallbackGravity
    local speedMult = 1
    local muzzle = tool:FindFirstChild("Muzzle", true)
    if muzzle then
        local mSpeed = muzzle:GetAttribute("Speed")
        if type(mSpeed) == "number" then
            speedMult = speedMult * mSpeed
        end
    end
    local ammoType = tool:GetAttribute("LoadedType") or tool:GetAttribute("BaseAmmo")
    if type(ammoType) == "string" and AMMO_SPEED_MULT[ammoType] then
        speedMult = speedMult * AMMO_SPEED_MULT[ammoType]
    end
    return math.max(100, speed * speedMult), math.max(0, gravity)
end

local function GetSmoothedVelocity(char, part)
    local root = char:FindFirstChild("HumanoidRootPart") or part
    local pos = root.Position
    local now = os.clock()
    local rec = VelocityCache[char]
    if not rec then
        local initVel = root.AssemblyLinearVelocity
        if initVel.Magnitude > 50 then initVel = Vector3.zero end
        VelocityCache[char] = { pos = pos, t = now, vel = initVel }
        return initVel
    end

    local dt = now - rec.t
    if dt >= 0.015 then
        local instVel = (pos - rec.pos) / math.max(dt, 0.016)
        -- Reject teleport / streaming spikes
        if instVel.Magnitude > 65 then
            instVel = rec.vel
        else
            -- Dampen vertical network/slope jitter
            instVel = Vector3.new(instVel.X, instVel.Y * 0.45, instVel.Z)
        end
        local alpha = math.clamp(dt * 12, 0.15, 0.65)
        rec.vel = rec.vel:Lerp(instVel, alpha)
        rec.pos = pos
        rec.t = now
    end

    if rec.vel.Magnitude < 1.2 then
        return Vector3.zero
    end
    return rec.vel
end

local function IsPartVisible(targetPart, targetCharacter)
    if not Camera then return false end
    local origin = Camera.CFrame.Position
    local dir = targetPart.Position - origin
    if dir.Magnitude < 0.5 then return true end

    local ignore = { Camera }
    if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
    local dropped = Workspace:FindFirstChild("DroppedItems")
    if dropped then table.insert(ignore, dropped) end
    local arrows = Workspace:FindFirstChild("StuckArrows")
    if arrows then table.insert(ignore, arrows) end
    local tracers = Workspace:FindFirstChild("FirearmsTracers")
    if tracers then table.insert(ignore, tracers) end
    RayParams.FilterDescendantsInstances = ignore

    for _ = 1, 6 do
        local result = Workspace:Raycast(origin, dir, RayParams)
        if not result then
            return true
        end
        local hit = result.Instance
        if hit:IsDescendantOf(targetCharacter) then
            return true
        end
        if not hit.CanQuery or (not hit.CanCollide and hit.Transparency >= 0.45) then
            table.insert(ignore, hit)
            RayParams.FilterDescendantsInstances = ignore
        else
            return false
        end
    end
    return false
end

local function ProjectPoint(worldPos)
    local vec, onScreen = Camera:WorldToViewportPoint(worldPos)
    return Vector2.new(vec.X, vec.Y), vec.Z, onScreen
end

local function ComputeScreenBox(character)
    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    local anyInFront = false

    for _, partName in ipairs(BBOX_PARTS) do
        local part = character:FindFirstChild(partName)
        if part and part:IsA("BasePart") then
            local cf = part.CFrame
            local half = part.Size * 0.5
            for i = 1, 8 do
                local s = CORNER_SIGNS[i]
                local worldCorner = cf:PointToWorldSpace(Vector3.new(half.X * s.X, half.Y * s.Y, half.Z * s.Z))
                local sp, z = ProjectPoint(worldCorner)
                if z > 0.1 then
                    anyInFront = true
                    if sp.X < minX then minX = sp.X end
                    if sp.Y < minY then minY = sp.Y end
                    if sp.X > maxX then maxX = sp.X end
                    if sp.Y > maxY then maxY = sp.Y end
                end
            end
        end
    end

    if not anyInFront or minX == math.huge then return nil end

    local vp = Camera.ViewportSize
    if maxX < -200 or minX > vp.X + 200 or maxY < -200 or minY > vp.Y + 200 then
        return nil
    end

    return minX, minY, math.max(8, maxX - minX), math.max(12, maxY - minY)
end

local function HealthColor(ratio)
    ratio = math.clamp(ratio, 0, 1)
    local lowC = Config.ESP.Colors.HPLow
    local fullC = Config.ESP.Colors.HPFull
    local midC = Color3.fromRGB(255, 235, 65)
    if ratio > 0.5 then
        return midC:Lerp(fullC, (ratio - 0.5) * 2)
    else
        return lowC:Lerp(midC, ratio * 2)
    end
end

-- ============================================================================
-- NATIVE SCREENGUI OVERLAY ROOT + ZERO-LAG ESP POOL
-- ============================================================================
local GuiRoot = Instance.new("ScreenGui")
GuiRoot.Name = "OcelHub"
GuiRoot.ResetOnSpawn = false
GuiRoot.IgnoreGuiInset = true
GuiRoot.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GuiRoot.DisplayOrder = 999

do
    local ok = pcall(function()
        if type(gethui) == "function" then
            GuiRoot.Parent = gethui()
        else
            GuiRoot.Parent = CoreGui
        end
    end)
    if not ok or not GuiRoot.Parent then
        GuiRoot.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
end

local ESPContainer = Instance.new("Frame")
ESPContainer.Name = "ESPLayer"
ESPContainer.Size = UDim2.fromScale(1, 1)
ESPContainer.Position = UDim2.fromOffset(0, 0)
ESPContainer.BackgroundTransparency = 1
ESPContainer.Active = false
ESPContainer.ZIndex = 1
ESPContainer.Parent = GuiRoot

local function SetLineFrame(frame, pA, pB, color, thickness, transparency)
    local dx = pB.X - pA.X
    local dy = pB.Y - pA.Y
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 0.5 then
        frame.Visible = false
        return
    end
    frame.Position = UDim2.fromOffset((pA.X + pB.X) * 0.5, (pA.Y + pB.Y) * 0.5)
    frame.Size = UDim2.fromOffset(len, thickness)
    frame.Rotation = math.deg(math.atan2(dy, dx))
    frame.BackgroundColor3 = color
    if transparency ~= nil then
        frame.BackgroundTransparency = transparency
    end
    frame.Visible = true
end

local function IsCharVisibleCached(head, char)
    if not head then return false end
    local now = os.clock()
    local rec = VisibilityCache[char]
    if rec and (now - rec.t) < 0.08 then
        return rec.vis
    end
    local vis = IsPartVisible(head, char)
    VisibilityCache[char] = { vis = vis, t = now + math.random() * 0.02 }
    return vis
end

local function CreateESPEntry()
    local root = Instance.new("Frame")
    root.Size = UDim2.fromScale(1, 1)
    root.BackgroundTransparency = 1
    root.Active = false
    root.Visible = false
    root.ZIndex = 1
    root.Parent = ESPContainer

    local boxFill = Instance.new("Frame")
    boxFill.BorderSizePixel = 0
    boxFill.Active = false
    boxFill.Visible = false
    boxFill.ZIndex = 1
    boxFill.Parent = root

    local boxOut = Instance.new("Frame")
    boxOut.BackgroundTransparency = 1
    boxOut.Active = false
    boxOut.Visible = false
    boxOut.ZIndex = 2
    boxOut.Parent = root
    local boxOutStroke = Instance.new("UIStroke", boxOut)
    boxOutStroke.Thickness = 2.6
    boxOutStroke.Color = Config.ESP.Colors.Outline

    local box = Instance.new("Frame")
    box.BackgroundTransparency = 1
    box.Active = false
    box.Visible = false
    box.ZIndex = 3
    box.Parent = root
    local boxStroke = Instance.new("UIStroke", box)
    boxStroke.Thickness = 1.2

    local corners = {}
    local cornerStrokes = {}
    for i = 1, 8 do
        local c = Instance.new("Frame")
        c.BorderSizePixel = 0
        c.Active = false
        c.Visible = false
        c.ZIndex = 3
        c.Parent = root
        local st = Instance.new("UIStroke", c)
        st.Thickness = 0.9
        st.Color = Config.ESP.Colors.Outline
        corners[i] = c
        cornerStrokes[i] = st
    end

    local skeleton = {}
    local skelStrokes = {}
    for i = 1, #R15_BONES do
        local ln = Instance.new("Frame")
        ln.AnchorPoint = Vector2.new(0.5, 0.5)
        ln.BorderSizePixel = 0
        ln.Active = false
        ln.Visible = false
        ln.ZIndex = 2
        ln.Parent = root
        local st = Instance.new("UIStroke", ln)
        st.Thickness = 0.8
        st.Color = Config.ESP.Colors.Outline
        skeleton[i] = ln
        skelStrokes[i] = st
    end

    local headDot = Instance.new("Frame")
    headDot.AnchorPoint = Vector2.new(0.5, 0.5)
    headDot.BackgroundTransparency = 1
    headDot.Active = false
    headDot.Visible = false
    headDot.ZIndex = 3
    headDot.Parent = root
    Instance.new("UICorner", headDot).CornerRadius = UDim.new(1, 0)
    local headDotStroke = Instance.new("UIStroke", headDot)
    headDotStroke.Thickness = 1.4

    local hpBack = Instance.new("Frame")
    hpBack.BorderSizePixel = 0
    hpBack.BackgroundColor3 = Config.ESP.Colors.Outline
    hpBack.Active = false
    hpBack.Visible = false
    hpBack.ZIndex = 2
    hpBack.Parent = root

    local hpFill = Instance.new("Frame")
    hpFill.BorderSizePixel = 0
    hpFill.Active = false
    hpFill.Visible = false
    hpFill.ZIndex = 3
    hpFill.Parent = root

    local hpText = Instance.new("TextLabel")
    hpText.AnchorPoint = Vector2.new(1, 0.5)
    hpText.Size = UDim2.fromOffset(48, 14)
    hpText.BackgroundTransparency = 1
    hpText.Font = Enum.Font.GothamBold
    hpText.TextSize = 11
    hpText.TextXAlignment = Enum.TextXAlignment.Right
    hpText.TextStrokeTransparency = 0.25
    hpText.Active = false
    hpText.Visible = false
    hpText.ZIndex = 4
    hpText.Parent = root

    local nameText = Instance.new("TextLabel")
    nameText.AnchorPoint = Vector2.new(0.5, 1)
    nameText.Size = UDim2.fromOffset(200, 16)
    nameText.BackgroundTransparency = 1
    nameText.Font = Enum.Font.GothamBold
    nameText.TextSize = IsMobile and 11 or 12
    nameText.TextStrokeTransparency = 0.25
    nameText.Active = false
    nameText.Visible = false
    nameText.ZIndex = 4
    nameText.Parent = root

    local subText = Instance.new("TextLabel")
    subText.AnchorPoint = Vector2.new(0.5, 0)
    subText.Size = UDim2.fromOffset(220, 14)
    subText.BackgroundTransparency = 1
    subText.Font = Enum.Font.GothamMedium
    subText.TextSize = IsMobile and 10 or 11
    subText.TextStrokeTransparency = 0.25
    subText.Active = false
    subText.Visible = false
    subText.ZIndex = 4
    subText.Parent = root

    return {
        Root = root,
        BoxFill = boxFill,
        BoxOutline = boxOut,
        BoxOutStroke = boxOutStroke,
        Box = box,
        BoxStroke = boxStroke,
        Corners = corners,
        CornerStrokes = cornerStrokes,
        Skeleton = skeleton,
        SkelStrokes = skelStrokes,
        HeadDot = headDot,
        HeadDotStroke = headDotStroke,
        HPBack = hpBack,
        HPFill = hpFill,
        HPText = hpText,
        NameText = nameText,
        SubText = subText,
    }
end

local function HideESPEntry(entry)
    entry.Root.Visible = false
end

local function DestroyESPEntry(entry)
    pcall(function()
        if entry.Root then
            entry.Root:Destroy()
        end
    end)
end

local function DrawCorners(entry, x, y, w, h, color)
    local cw = math.max(4, math.min(w * 0.28, 18))
    local ch = math.max(4, math.min(h * 0.28, 18))
    local t = 1.5
    local outlineCol = Config.ESP.Colors.Outline
    local rects = {
        { x, y, cw, t },
        { x, y, t, ch },
        { x + w - cw, y, cw, t },
        { x + w - t, y, t, ch },
        { x, y + h - t, cw, t },
        { x, y + h - ch, t, ch },
        { x + w - cw, y + h - t, cw, t },
        { x + w - t, y + h - ch, t, ch },
    }
    for i = 1, 8 do
        local r = rects[i]
        local c = entry.Corners[i]
        c.Position = UDim2.fromOffset(r[1], r[2])
        c.Size = UDim2.fromOffset(r[3], r[4])
        c.BackgroundColor3 = color
        entry.CornerStrokes[i].Color = outlineCol
        c.Visible = true
    end
end

local function RenderModelESP(entry, char, opts)
    local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("Head")
    if not hrp then
        HideESPEntry(entry)
        return
    end

    local distStuds = (hrp.Position - Camera.CFrame.Position).Magnitude
    if distStuds > Config.ESP.MaxDistance then
        HideESPEntry(entry)
        return
    end

    local x, y, w, h = ComputeScreenBox(char)
    if not x then
        HideESPEntry(entry)
        return
    end

    entry.Root.Visible = true
    local head = char:FindFirstChild("Head")
    local mainColor = opts.mainColor
    local skelColor = opts.skelColor
    local outlineColor = Config.ESP.Colors.Outline

    if Config.ESP.Box and Config.ESP.BoxFill then
        entry.BoxFill.Position = UDim2.fromOffset(x, y)
        entry.BoxFill.Size = UDim2.fromOffset(w, h)
        entry.BoxFill.BackgroundColor3 = mainColor
        entry.BoxFill.BackgroundTransparency = 1 - Config.ESP.BoxFillAlpha
        entry.BoxFill.Visible = true
    else
        entry.BoxFill.Visible = false
    end

    if Config.ESP.Box then
        if Config.ESP.BoxStyle == "Full" then
            for i = 1, 8 do
                entry.Corners[i].Visible = false
            end
            entry.BoxOutline.Position = UDim2.fromOffset(x, y)
            entry.BoxOutline.Size = UDim2.fromOffset(w, h)
            entry.BoxOutStroke.Color = outlineColor
            entry.BoxOutline.Visible = true

            entry.Box.Position = UDim2.fromOffset(x, y)
            entry.Box.Size = UDim2.fromOffset(w, h)
            entry.BoxStroke.Color = mainColor
            entry.Box.Visible = true
        else
            entry.BoxOutline.Visible = false
            entry.Box.Visible = false
            DrawCorners(entry, x, y, w, h, mainColor)
        end
    else
        entry.BoxOutline.Visible = false
        entry.Box.Visible = false
        for i = 1, 8 do
            entry.Corners[i].Visible = false
        end
    end

    if Config.ESP.Skeleton and h >= Config.ESP.SkeletonMinHeight then
        local ut = char:FindFirstChild("UpperTorso")
        local lt = char:FindFirstChild("LowerTorso")
        local thick = math.max(1.0, Config.ESP.SkeletonThickness * math.clamp(h / 75, 0.7, 1))
        local useOutline = (h >= 54)
        local segs = {}

        if ut and lt and ut:IsA("BasePart") and lt:IsA("BasePart") then
            local utCF, utSz = ut.CFrame, ut.Size
            local ltCF, ltSz = lt.CFrame, lt.Size
            local neck = utCF:PointToWorldSpace(Vector3.new(0, utSz.Y * 0.45, 0))
            local pelvis = ltCF:PointToWorldSpace(Vector3.new(0, -ltSz.Y * 0.25, 0))
            local lShoulder = utCF:PointToWorldSpace(Vector3.new(-utSz.X * 0.48, utSz.Y * 0.34, 0))
            local rShoulder = utCF:PointToWorldSpace(Vector3.new( utSz.X * 0.48, utSz.Y * 0.34, 0))
            local lHip = ltCF:PointToWorldSpace(Vector3.new(-ltSz.X * 0.34, -ltSz.Y * 0.28, 0))
            local rHip = ltCF:PointToWorldSpace(Vector3.new( ltSz.X * 0.34, -ltSz.Y * 0.28, 0))

            local function pPos(name)
                local p = char:FindFirstChild(name)
                return (p and p:IsA("BasePart")) and p.Position or nil
            end

            local headPos = pPos("Head")
            local lElbow = pPos("LeftLowerArm") or pPos("LeftUpperArm")
            local lHand = pPos("LeftHand") or lElbow
            local rElbow = pPos("RightLowerArm") or pPos("RightUpperArm")
            local rHand = pPos("RightHand") or rElbow
            local lKnee = pPos("LeftLowerLeg") or pPos("LeftUpperLeg")
            local lFoot = pPos("LeftFoot") or lKnee
            local rKnee = pPos("RightLowerLeg") or pPos("RightUpperLeg")
            local rFoot = pPos("RightFoot") or rKnee

            if headPos then table.insert(segs, { headPos, neck }) end
            table.insert(segs, { neck, pelvis })
            table.insert(segs, { neck, lShoulder })
            table.insert(segs, { neck, rShoulder })
            if lElbow then table.insert(segs, { lShoulder, lElbow }) end
            if lElbow and lHand and lHand ~= lElbow then table.insert(segs, { lElbow, lHand }) end
            if rElbow then table.insert(segs, { rShoulder, rElbow }) end
            if rElbow and rHand and rHand ~= rElbow then table.insert(segs, { rElbow, rHand }) end
            table.insert(segs, { pelvis, lHip })
            table.insert(segs, { pelvis, rHip })
            if lKnee then table.insert(segs, { lHip, lKnee }) end
            if lKnee and lFoot and lFoot ~= lKnee then table.insert(segs, { lKnee, lFoot }) end
            if rKnee then table.insert(segs, { rHip, rKnee }) end
            if rKnee and rFoot and rFoot ~= rKnee then table.insert(segs, { rKnee, rFoot }) end
        else
            for _, pair in ipairs(R6_BONES) do
                local pA = char:FindFirstChild(pair[1])
                local pB = char:FindFirstChild(pair[2])
                if pA and pB and pA:IsA("BasePart") and pB:IsA("BasePart") then
                    table.insert(segs, { pA.Position, pB.Position })
                end
            end
        end

        for i = 1, #entry.Skeleton do
            local seg = segs[i]
            local ln = entry.Skeleton[i]
            if seg then
                local posA, zA = ProjectPoint(seg[1])
                local posB, zB = ProjectPoint(seg[2])
                if zA > 0.2 and zB > 0.2 then
                    local st = entry.SkelStrokes[i]
                    st.Color = outlineColor
                    st.Transparency = useOutline and 0 or 1
                    SetLineFrame(ln, posA, posB, skelColor, thick, 0)
                else
                    ln.Visible = false
                end
            else
                ln.Visible = false
            end
        end
    else
        for i = 1, #entry.Skeleton do
            entry.Skeleton[i].Visible = false
        end
    end

    if Config.ESP.HeadDot and head and head:IsA("BasePart") then
        local hp, hz = ProjectPoint(head.Position)
        if hz > 0.2 then
            local radius = math.clamp((head.Size.Y * 0.5 / hz) * Camera.ViewportSize.Y * 0.65, 2.5, 24)
            entry.HeadDot.Position = UDim2.fromOffset(hp.X, hp.Y)
            entry.HeadDot.Size = UDim2.fromOffset(radius * 2, radius * 2)
            entry.HeadDotStroke.Color = mainColor
            entry.HeadDot.Visible = true
        else
            entry.HeadDot.Visible = false
        end
    else
        entry.HeadDot.Visible = false
    end

    if Config.ESP.HealthBar and opts.hasHealth then
        local maxHp = math.max(1, opts.maxHp)
        local hp = math.clamp(opts.hp, 0, maxHp)
        local hpRatio = hp / maxHp
        local barW = 3
        local barX = x - 6
        local fillH = math.max(1, h * hpRatio)
        local fillY = y + (h - fillH)
        local hpCol = HealthColor(hpRatio)

        entry.HPBack.Position = UDim2.fromOffset(barX - 1, y - 1)
        entry.HPBack.Size = UDim2.fromOffset(barW + 2, h + 2)
        entry.HPBack.BackgroundColor3 = outlineColor
        entry.HPBack.Visible = true

        entry.HPFill.Position = UDim2.fromOffset(barX, fillY)
        entry.HPFill.Size = UDim2.fromOffset(barW, fillH)
        entry.HPFill.BackgroundColor3 = hpCol
        entry.HPFill.Visible = true

        if Config.ESP.HealthText and hp < maxHp * 0.99 then
            entry.HPText.Text = tostring(math.ceil(hp))
            entry.HPText.Position = UDim2.fromOffset(barX - 3, fillY)
            entry.HPText.TextColor3 = hpCol
            entry.HPText.TextStrokeColor3 = outlineColor
            entry.HPText.Visible = true
        else
            entry.HPText.Visible = false
        end
    else
        entry.HPBack.Visible = false
        entry.HPFill.Visible = false
        entry.HPText.Visible = false
    end

    if Config.ESP.Name then
        entry.NameText.Text = opts.label
        entry.NameText.Position = UDim2.fromOffset(x + w * 0.5, y - 2)
        entry.NameText.TextColor3 = opts.textColor or Config.ESP.Colors.Text
        entry.NameText.TextStrokeColor3 = outlineColor
        entry.NameText.Visible = true
    else
        entry.NameText.Visible = false
    end

    local subParts = {}
    if Config.ESP.Weapon then
        local wName = GetEquippedWeaponName(char)
        if wName then table.insert(subParts, wName) end
    end
    if Config.ESP.Distance then
        local meters = math.floor(distStuds * METRES_PER_STUD + 0.5)
        table.insert(subParts, tostring(meters) .. "m")
    end
    if #subParts > 0 then
        entry.SubText.Text = table.concat(subParts, " · ")
        entry.SubText.Position = UDim2.fromOffset(x + w * 0.5, y + h + 2)
        entry.SubText.TextColor3 = Config.ESP.Colors.SubText
        entry.SubText.TextStrokeColor3 = outlineColor
        entry.SubText.Visible = true
    else
        entry.SubText.Visible = false
    end
end

local function UpdatePlayerESP(player, entry)
    if not Config.ESP.Enabled or player == LocalPlayer then
        HideESPEntry(entry)
        return
    end
    local char = player.Character
    if not char then
        HideESPEntry(entry)
        return
    end
    local hp, maxHp, hasHealth = GetModelHealth(char, false)
    if not hasHealth or hp <= 0 or char:GetAttribute("Dead") == true then
        HideESPEntry(entry)
        return
    end
    local teammate = IsTeammate(player)
    if (Config.ESP.TeamCheck or not Config.ESP.ShowTeammates) and teammate then
        HideESPEntry(entry)
        return
    end
    local downed = IsDowned(char)
    if Config.ESP.IgnoreDowned and downed then
        HideESPEntry(entry)
        return
    end

    local head = char:FindFirstChild("Head")
    local mainColor
    if downed then
        mainColor = Config.ESP.Colors.Downed
    elseif teammate then
        mainColor = Config.ESP.Colors.Teammate
    elseif head and IsCharVisibleCached(head, char) then
        mainColor = Config.ESP.Colors.EnemyVisible
    else
        mainColor = Config.ESP.Colors.Enemy
    end

    local label = player.DisplayName ~= "" and player.DisplayName or player.Name
    if downed then label = label .. " [DOWN]" end

    RenderModelESP(entry, char, {
        mainColor = mainColor,
        skelColor = downed and Config.ESP.Colors.SkeletonDowned or Config.ESP.Colors.Skeleton,
        textColor = downed and Config.ESP.Colors.Downed or Config.ESP.Colors.Text,
        label = label,
        hp = hp,
        maxHp = maxHp,
        hasHealth = true,
    })
end

local function UpdateEntityESP(model, info)
    local entry = info.entry
    if not Config.ESP.Enabled or not model or not model.Parent then
        HideESPEntry(entry)
        return
    end

    if info.kind == "Bot" then
        if not Config.ESP.ShowBots then
            HideESPEntry(entry)
            return
        end
        local hp, maxHp, hasHealth = GetModelHealth(model, false)
        if not hasHealth or hp <= 0 or model:GetAttribute("Dead") == true then
            HideESPEntry(entry)
            return
        end
        local head = model:FindFirstChild("Head")
        local visible = head and IsCharVisibleCached(head, model)
        local baseName = (model.Name ~= "" and model.Name ~= "Scientist") and model.Name or "Scientist"
        RenderModelESP(entry, model, {
            mainColor = visible and Config.ESP.Colors.BotVisible or Config.ESP.Colors.Bot,
            skelColor = Config.ESP.Colors.SkeletonBot,
            textColor = Config.ESP.Colors.BotVisible,
            label = baseName .. " [BOT]",
            hp = hp,
            maxHp = maxHp,
            hasHealth = true,
        })
    elseif info.kind == "Sleeper" then
        if not Config.ESP.ShowSleepers then
            HideESPEntry(entry)
            return
        end
        local sleeperUid = model:GetAttribute("SleeperUserId")
        if sleeperUid == LocalPlayer.UserId then
            HideESPEntry(entry)
            return
        end
        local teammate = IsTeammateUserId(sleeperUid)
        if (Config.ESP.TeamCheck or not Config.ESP.ShowTeammates) and teammate then
            HideESPEntry(entry)
            return
        end
        local hp, maxHp, hasHealth = GetModelHealth(model, true)
        if (hasHealth and hp <= 0) or model:GetAttribute("Dead") == true then
            HideESPEntry(entry)
            return
        end
        local rawName = string.gsub(model.Name, " %(sleeping%)$", "")
        if rawName == "" then rawName = "Sleeper" end
        local color = teammate and Config.ESP.Colors.Teammate or Config.ESP.Colors.Sleeper
        RenderModelESP(entry, model, {
            mainColor = color,
            skelColor = Config.ESP.Colors.SkeletonSleeper,
            textColor = color,
            label = rawName .. " [SLEEP]",
            hp = hp,
            maxHp = maxHp,
            hasHealth = hasHealth,
        })
    end
end

-- ============================================================================
-- AIMBOT + BALLISTICS (MOBILE + PC)
-- ============================================================================
local FOVCircleOutline = Instance.new("Frame")
FOVCircleOutline.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircleOutline.Position = UDim2.fromScale(0.5, 0.5)
FOVCircleOutline.BackgroundTransparency = 1
FOVCircleOutline.Active = false
FOVCircleOutline.Visible = false
FOVCircleOutline.ZIndex = 2
FOVCircleOutline.Parent = ESPContainer
Instance.new("UICorner", FOVCircleOutline).CornerRadius = UDim.new(1, 0)
local FOVOutStroke = Instance.new("UIStroke", FOVCircleOutline)
FOVOutStroke.Thickness = 3.0
FOVOutStroke.Color = Config.ESP.Colors.Outline

local FOVCircle = Instance.new("Frame")
FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircle.Position = UDim2.fromScale(0.5, 0.5)
FOVCircle.BackgroundTransparency = 1
FOVCircle.Active = false
FOVCircle.Visible = false
FOVCircle.ZIndex = 3
FOVCircle.Parent = ESPContainer
Instance.new("UICorner", FOVCircle).CornerRadius = UDim.new(1, 0)
local FOVStroke = Instance.new("UIStroke", FOVCircle)
FOVStroke.Thickness = 1.4
FOVStroke.Color = Config.Aimbot.FOVColor

local SilentSnapline = Instance.new("Frame")
SilentSnapline.AnchorPoint = Vector2.new(0.5, 0.5)
SilentSnapline.BorderSizePixel = 0
SilentSnapline.BackgroundTransparency = 0.25
SilentSnapline.Active = false
SilentSnapline.Visible = false
SilentSnapline.ZIndex = 2
SilentSnapline.Parent = ESPContainer
local SnaplineStroke = Instance.new("UIStroke", SilentSnapline)
SnaplineStroke.Thickness = 0.8
SnaplineStroke.Color = Config.ESP.Colors.Outline

-- ============================================================================
-- BULLET TRACERS (3D BEAM + 2D DRAWING LINE + IMPACT MARKER)
-- ============================================================================
local Tracers = (function()
    local Tracers = {}
    local folder = Workspace:FindFirstChild("OcelTracers") or Instance.new("Folder")
    folder.Name = "OcelTracers"
    folder.Parent = Workspace
    Tracers.Folder = folder

    local active3D = {}
    local active2D = {}
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.IgnoreWater = true

    local function isHitTarget(inst)
        if not inst then return false end
        local model = inst:FindFirstAncestorOfClass("Model")
        while model do
            local plr = Players:GetPlayerFromCharacter(model)
            if plr and plr ~= LocalPlayer then
                return true
            end
            if EntityPool[model] then
                return true
            end
            model = model:FindFirstAncestorOfClass("Model")
        end
        return false
    end

    local function resolveStart(origin, dir, isOwn)
        if isOwn then
            local char = LocalPlayer.Character
            local tool = char and char:FindFirstChildOfClass("Tool")
            if tool then
                local muzzle = tool:FindFirstChild("Muzzle", true)
                    or tool:FindFirstChild("MuzzleR", true)
                    or tool:FindFirstChild("MuzzleL", true)
                    or tool:FindFirstChild("Tip", true)
                if muzzle and muzzle:IsA("BasePart") and (muzzle.Position - origin).Magnitude < 16 then
                    return muzzle.Position
                end
            end
            if Camera then
                return origin + dir * 1.15 + Camera.CFrame.RightVector * 0.14 - Camera.CFrame.UpVector * 0.10
            end
        end
        return origin + dir * 0.5
    end

    local function clipAndProject(p0, p1)
        local camCF = Camera.CFrame
        local local0 = camCF:PointToObjectSpace(p0)
        local local1 = camCF:PointToObjectSpace(p1)
        local nearZ = -0.15
        if local0.Z > nearZ and local1.Z > nearZ then
            return nil
        end
        if local0.Z > nearZ then
            local t = (nearZ - local0.Z) / (local1.Z - local0.Z)
            local0 = local0:Lerp(local1, t)
        elseif local1.Z > nearZ then
            local t = (nearZ - local1.Z) / (local0.Z - local1.Z)
            local1 = local1:Lerp(local0, t)
        end
        local w0 = camCF:PointToWorldSpace(local0)
        local w1 = camCF:PointToWorldSpace(local1)
        local s0, z0 = ProjectPoint(w0)
        local s1, z1 = ProjectPoint(w1)
        if z0 <= 0.05 or z1 <= 0.05 then return nil end
        return s0, s1
    end

    function Tracers.Spawn(origin, dir, isOwn, isBow, explicitEnd)
        if not Config.Tracers.Enabled or not Camera then return end
        if isOwn and not Config.Tracers.OwnTracers then return end
        if not isOwn and not Config.Tracers.EnemyTracers then return end
        if isBow and not Config.Tracers.BowTracers then return end
        if typeof(origin) ~= "Vector3" or typeof(dir) ~= "Vector3" or dir.Magnitude < 0.01 then return end

        local unitDir = dir.Unit
        local maxDist = Config.Tracers.MaxDistance
        local endPos = explicitEnd
        local didHitSurface = explicitEnd ~= nil
        local didHitEntity = false

        if not endPos then
            local ignore = { Camera, folder }
            if isOwn and LocalPlayer.Character then
                table.insert(ignore, LocalPlayer.Character)
            end
            for _, fName in ipairs({ "DroppedItems", "StuckArrows", "FirearmsTracers", "BowEffects", "ShotgunEffects", "PipePistolEffects" }) do
                local f = Workspace:FindFirstChild(fName)
                if f then table.insert(ignore, f) end
            end
            rayParams.FilterDescendantsInstances = ignore

            local res = nil
            for _ = 1, 5 do
                res = Workspace:Raycast(origin, unitDir * maxDist, rayParams)
                if not res then break end
                local inst = res.Instance
                if not inst.CanQuery or (not inst.CanCollide and inst.Transparency >= 0.45) then
                    table.insert(ignore, inst)
                    rayParams.FilterDescendantsInstances = ignore
                    res = nil
                else
                    break
                end
            end

            if res then
                endPos = res.Position
                didHitSurface = true
                didHitEntity = isHitTarget(res.Instance)
            else
                endPos = origin + unitDir * maxDist
            end
        end

        local startPos = resolveStart(origin, unitDir, isOwn)
        if (endPos - startPos).Magnitude < 0.5 then
            startPos = origin
        end

        local color = isOwn and (didHitEntity and Config.Tracers.HighlightHits and Config.Tracers.HitColor or Config.Tracers.OwnColor) or Config.Tracers.EnemyColor
        local life = math.max(0.15, Config.Tracers.Lifetime)
        local now = os.clock()

        local impactPart = nil
        if Config.Tracers.ShowImpact and didHitSurface then
            impactPart = Instance.new("Part")
            impactPart.Name = "TracerImpact"
            impactPart.Shape = Enum.PartType.Ball
            impactPart.Material = Enum.Material.Neon
            impactPart.Color = color
            impactPart.Size = Vector3.new(0.38, 0.38, 0.38)
            impactPart.Transparency = 0.15
            impactPart.Anchored = true
            impactPart.CanCollide = false
            impactPart.CanQuery = false
            impactPart.CanTouch = false
            impactPart.CastShadow = false
            impactPart.Position = endPos
            impactPart.Parent = folder
        end

        if Config.Tracers.Style == "2D Line" then
            local line = Instance.new("Frame")
            line.AnchorPoint = Vector2.new(0.5, 0.5)
            line.BorderSizePixel = 0
            line.BackgroundColor3 = color
            line.Active = false
            line.Visible = false
            line.ZIndex = 2
            line.Parent = ESPContainer

            local outline = Instance.new("UIStroke", line)
            outline.Thickness = 1.0
            outline.Color = Config.ESP.Colors.Outline

            table.insert(active2D, {
                p0 = startPos,
                p1 = endPos,
                color = color,
                thickness = math.max(1.5, Config.Tracers.Width * 18),
                born = now,
                life = life,
                line = line,
                outline = outline,
                impact = impactPart,
            })
        else
            local host = Instance.new("Part")
            host.Name = "TracerBeamHost"
            host.Anchored = true
            host.CanCollide = false
            host.CanQuery = false
            host.CanTouch = false
            host.CastShadow = false
            host.Transparency = 1
            host.Size = Vector3.new(0.05, 0.05, 0.05)
            host.CFrame = CFrame.new(startPos)
            host.Parent = folder

            local att0 = Instance.new("Attachment")
            att0.WorldPosition = startPos
            att0.Parent = host

            local att1 = Instance.new("Attachment")
            att1.WorldPosition = endPos
            att1.Parent = host

            local w = math.clamp(Config.Tracers.Width, 0.04, 0.8)
            local beam = Instance.new("Beam")
            beam.Attachment0 = att0
            beam.Attachment1 = att1
            beam.FaceCamera = true
            beam.LightEmission = 1
            beam.LightInfluence = 0
            beam.Color = ColorSequence.new(color)
            beam.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.05),
                NumberSequenceKeypoint.new(1, 0.35),
            })
            beam.Width0 = w
            beam.Width1 = w * 0.65
            beam.Segments = 1
            beam.TextureSpeed = 0
            beam.Parent = host

            table.insert(active3D, {
                host = host,
                beam = beam,
                impact = impactPart,
                born = now,
                life = life,
                width = w,
            })
        end
    end

    function Tracers.Step()
        local now = os.clock()

        for i = #active3D, 1, -1 do
            local tr = active3D[i]
            local alpha = (now - tr.born) / tr.life
            if alpha >= 1 or not tr.host or not tr.host.Parent then
                pcall(function() if tr.host then tr.host:Destroy() end end)
                pcall(function() if tr.impact then tr.impact:Destroy() end end)
                table.remove(active3D, i)
            else
                local fade = math.clamp(alpha, 0, 1)
                local t0 = math.clamp(0.05 + fade * 0.95, 0, 1)
                local t1 = math.clamp(0.35 + fade * 0.65, 0, 1)
                tr.beam.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, t0),
                    NumberSequenceKeypoint.new(1, t1),
                })
                local scale = math.max(0.15, 1 - fade * 0.7)
                tr.beam.Width0 = tr.width * scale
                tr.beam.Width1 = tr.width * 0.65 * scale
                if tr.impact and tr.impact.Parent then
                    local s = 0.38 * (1 - fade * 0.75)
                    tr.impact.Size = Vector3.new(s, s, s)
                    tr.impact.Transparency = 0.15 + fade * 0.85
                end
            end
        end

        for i = #active2D, 1, -1 do
            local tr = active2D[i]
            local alpha = (now - tr.born) / tr.life
            if alpha >= 1 or not tr.line or not tr.line.Parent then
                pcall(function() if tr.line then tr.line:Destroy() end end)
                pcall(function() if tr.impact then tr.impact:Destroy() end end)
                table.remove(active2D, i)
            else
                local s0, s1 = clipAndProject(tr.p0, tr.p1)
                local fade = math.clamp(alpha, 0, 1)
                if s0 and s1 then
                    tr.outline.Color = Config.ESP.Colors.Outline
                    tr.outline.Transparency = fade * 0.85 + 0.15
                    SetLineFrame(tr.line, s0, s1, tr.color, tr.thickness, fade)
                else
                    tr.line.Visible = false
                end
                if tr.impact and tr.impact.Parent then
                    local s = 0.38 * (1 - alpha * 0.75)
                    tr.impact.Size = Vector3.new(s, s, s)
                    tr.impact.Transparency = 0.15 + alpha * 0.85
                end
            end
        end
    end

    function Tracers.Clear()
        for i = #active3D, 1, -1 do
            local tr = active3D[i]
            pcall(function() if tr.host then tr.host:Destroy() end end)
            pcall(function() if tr.impact then tr.impact:Destroy() end end)
            active3D[i] = nil
        end
        for i = #active2D, 1, -1 do
            local tr = active2D[i]
            pcall(function() if tr.line then tr.line:Destroy() end end)
            pcall(function() if tr.impact then tr.impact:Destroy() end end)
            active2D[i] = nil
        end
    end

    function Tracers.BindEnemyListeners()
        task.spawn(function()
            local fRem = ReplicatedStorage:FindFirstChild("FirearmsRemotes") or ReplicatedStorage:WaitForChild("FirearmsRemotes", 15)
            local shotFx = fRem and fRem:FindFirstChild("ShotEffect")
            if shotFx and shotFx:IsA("RemoteEvent") then
                AddConn(shotFx.OnClientEvent:Connect(function(plr, _, origin, vel, _, _, _, pellets)
                    if not Config.Tracers.Enabled or not Config.Tracers.EnemyTracers then return end
                    if plr == LocalPlayer then return end
                    if typeof(origin) == "Vector3" and typeof(vel) == "Vector3" then
                        Tracers.Spawn(origin, vel, false, false)
                        if type(pellets) == "table" then
                            for idx = 1, math.min(#pellets, 6) do
                                local pv = pellets[idx]
                                if typeof(pv) == "Vector3" then
                                    Tracers.Spawn(origin, pv, false, false)
                                end
                            end
                        end
                    end
                end))
            end

            local dbRem = ReplicatedStorage:FindFirstChild("DoubleBarrelRemotes")
            local dbFx = dbRem and dbRem:FindFirstChild("ShotEffect")
            if dbFx and dbFx:IsA("RemoteEvent") then
                AddConn(dbFx.OnClientEvent:Connect(function(plr, hits, _, origin)
                    if not Config.Tracers.Enabled or not Config.Tracers.EnemyTracers then return end
                    if plr == LocalPlayer or type(hits) ~= "table" or typeof(origin) ~= "Vector3" then return end
                    for idx = 1, math.min(#hits, 6) do
                        local hp = hits[idx]
                        if typeof(hp) == "Vector3" and (hp - origin).Magnitude > 1 then
                            Tracers.Spawn(origin, (hp - origin).Unit, false, false, hp)
                        end
                    end
                end))
            end

            local ppRem = ReplicatedStorage:FindFirstChild("PipePistolRemotes")
            local ppFx = ppRem and ppRem:FindFirstChild("ShotEffect")
            if ppFx and ppFx:IsA("RemoteEvent") then
                AddConn(ppFx.OnClientEvent:Connect(function(plr, hits)
                    if not Config.Tracers.Enabled or not Config.Tracers.EnemyTracers then return end
                    if plr == LocalPlayer or type(hits) ~= "table" then return end
                    local ch = plr and plr.Character
                    local head = ch and ch:FindFirstChild("Head")
                    if not head then return end
                    local origin = head.Position
                    for idx = 1, math.min(#hits, 6) do
                        local hp = hits[idx]
                        if typeof(hp) == "Vector3" and (hp - origin).Magnitude > 1 then
                            Tracers.Spawn(origin, (hp - origin).Unit, false, false, hp)
                        end
                    end
                end))
            end
        end)
    end
    return Tracers
end)()

local SilentState = {
    Active = false,
    Part = nil,
    Char = nil,
    RealHitsSent = {},
    LastBowDraw = 1,
    BowCalibration = nil, -- { baseSpeed, gravity, drag }
    SpoofLookDir = nil,
    SpoofLookUntil = 0,
}

local PredictAimPosition

local function GetBowBallistics(draw)
    local d = math.clamp(type(draw) == "number" and draw or 1, 0.3, 1)
    local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
    local ammoType = tool and (tool:GetAttribute("AmmoItem") or tool:GetAttribute("AmmoType"))
    local mult = (type(ammoType) == "string" and AMMO_SPEED_MULT[ammoType]) or 1

    if SilentState.BowCalibration then
        local cal = SilentState.BowCalibration
        return math.max(60, cal.baseSpeed * d * mult), cal.gravity, cal.drag
    end

    local speedAttr = tool and (tool:GetAttribute("ArrowSpeed") or tool:GetAttribute("BulletSpeed") or tool:GetAttribute("Speed"))
    local baseSpeed = (type(speedAttr) == "number" and speedAttr > 0) and speedAttr or 220
    local gravAttr = tool and (tool:GetAttribute("BulletGravity") or tool:GetAttribute("Gravity"))
    local gravity = (type(gravAttr) == "number" and gravAttr >= 0) and gravAttr or 40
    return math.max(60, baseSpeed * d * mult), gravity, 0
end

local function PredictBowDirection(origin, part, char, draw)
    local targetPos = part.Position
    local speed, gravity, drag = GetBowBallistics(draw)
    local vel = Config.Aimbot.Prediction and GetSmoothedVelocity(char, part) or Vector3.zero

    local t = math.min((targetPos - origin).Magnitude / speed, 1.8)
    local aimPos = targetPos
    for _ = 1, 4 do
        aimPos = targetPos + vel * t
        if not Config.Aimbot.GravityComp then
            t = math.min((aimPos - origin).Magnitude / speed, 1.8)
        elseif drag > 0.001 then
            local term = Vector3.new(0, -gravity / drag, 0)
            local expTerm = math.max(1 - math.exp(-drag * t), 0.001)
            local reqV0 = (aimPos - origin - term * t) * drag / expTerm + term
            t = math.min((aimPos - origin).Magnitude / math.max(reqV0.Magnitude, speed * 0.4), 1.8)
        else
            local dropPos = aimPos + Vector3.new(0, 0.5 * gravity * t * t, 0)
            t = math.min((dropPos - origin).Magnitude / speed, 1.8)
        end
    end

    if not Config.Aimbot.GravityComp then
        return (aimPos - origin).Unit
    elseif drag > 0.001 then
        local term = Vector3.new(0, -gravity / drag, 0)
        local expTerm = math.max(1 - math.exp(-drag * t), 0.001)
        local v0 = (aimPos - origin - term * t) * drag / expTerm + term
        return v0.Unit
    else
        local dropPos = aimPos + Vector3.new(0, 0.5 * gravity * t * t, 0)
        return (dropPos - origin).Unit
    end
end

local function BindBowFlightListener()
    task.spawn(function()
        local rs = game:GetService("ReplicatedStorage")
        local bowRem = rs:FindFirstChild("BowRemotes") or rs:WaitForChild("BowRemotes", 10)
        if not bowRem then return end
        local flight = bowRem:FindFirstChild("Flight") or bowRem:WaitForChild("Flight", 10)
        if not flight or not flight:IsA("RemoteEvent") then return end
        AddConn(flight.OnClientEvent:Connect(function(p1, p2)
            local data = (typeof(p1) == "number" and typeof(p2) == "table") and p2 or nil
            if not data then return end
            if typeof(data.pos) ~= "Vector3" or typeof(data.vel) ~= "Vector3" then return end
            if Camera and (data.pos - Camera.CFrame.Position).Magnitude <= 18 then
                local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                local ammoType = tool and (tool:GetAttribute("AmmoItem") or tool:GetAttribute("AmmoType"))
                local mult = (type(ammoType) == "string" and AMMO_SPEED_MULT[ammoType]) or 1
                local draw = math.clamp(SilentState.LastBowDraw or 1, 0.3, 1)
                SilentState.BowCalibration = {
                    baseSpeed = data.vel.Magnitude / math.max(draw * mult, 0.1),
                    gravity = type(data.gravity) == "number" and data.gravity or 40,
                    drag = type(data.drag) == "number" and data.drag or 0,
                }
            end
        end))
    end)
end

local function IsBowTool(tool)
    if not tool then return false end
    if tool:GetAttribute("Loaded") ~= nil then return true end
    local ammoItem = tool:GetAttribute("AmmoItem")
    if ammoItem == "Arrow" or ammoItem == "HVArrow" or ammoItem == "BoneArrow" or ammoItem == "FireArrow" then
        return true
    end
    local n = tool.Name
    return string.find(n, "Bow", 1, true) ~= nil
        or string.find(n, "Crossbow", 1, true) ~= nil
        or string.find(n, "Blowpipe", 1, true) ~= nil
        or string.find(n, "Speargun", 1, true) ~= nil
end

local function IsHoldingRangedWeapon()
    local char = LocalPlayer.Character
    if not char then return nil, false end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return nil, false end
    if IsBowTool(tool) then return tool, true end
    if tool:GetAttribute("BulletSpeed") ~= nil
        or tool:GetAttribute("GunId") ~= nil
        or tool:GetAttribute("Ammo") ~= nil
        or tool:GetAttribute("BaseAmmo") ~= nil then
        return tool, false
    end
    return nil, false
end

local function FindGameShared()
    if type(getrenv) == "function" then
        local ok, env = pcall(getrenv)
        if ok and type(env) == "table" and type(env.shared) == "table" then
            return env.shared
        end
    end
    if type(getgc) == "function" then
        local ok, gc = pcall(getgc, true)
        if ok and type(gc) == "table" then
            for _, obj in ipairs(gc) do
                if type(obj) == "table" and (rawget(obj, "HeldViewCFrame") ~= nil or rawget(obj, "SmoothLookAim") ~= nil or rawget(obj, "MovementClientScript") ~= nil) then
                    return obj
                end
            end
        end
    end
    return shared
end

local GameShared = FindGameShared()

local RealFireServer
do
    local ok, fn = pcall(function()
        local tmp = Instance.new("RemoteEvent")
        local f = tmp.FireServer
        tmp:Destroy()
        return f
    end)
    RealFireServer = ok and fn or nil
end

local function SyncSmoothLookDir(dir)
    if type(GameShared.SmoothLookAim) == "table" and typeof(dir) == "Vector3" and dir.Magnitude > 0.01 then
        local u = dir.Unit
        GameShared.SmoothLookAim.yaw = math.atan2(-u.X, -u.Z)
        GameShared.SmoothLookAim.pitch = math.asin(math.clamp(u.Y, -1, 1))
        GameShared.SmoothLookAim.at = os.clock()
    end
end

local function InstallViewSpoof()
    local sharedRegistry = getgenv and getgenv() or _G
    if sharedRegistry._OcelOrigHeldView == nil then
        sharedRegistry._OcelOrigHeldView = GameShared.HeldViewCFrame or false
    end

    GameShared.HeldViewCFrame = function(camCF)
        local orig = sharedRegistry._OcelOrigHeldView
        local baseCF = (type(orig) == "function") and orig(camCF) or camCF
        if typeof(baseCF) ~= "CFrame" then
            baseCF = camCF
        end

        local method = Config.Aimbot.SilentMethod
        if Config.Aimbot.SilentAim and (method == "ViewSpoof" or method == "Hook+View") and SilentState.Active then
            local part = SilentState.Part
            local char = SilentState.Char
            if part and part.Parent and char and char.Parent and typeof(baseCF) == "CFrame" then
                local tool, isBow = IsHoldingRangedWeapon()
                if tool then
                    if isBow then
                        local dir = PredictBowDirection(baseCF.Position, part, char, 1)
                        SilentState.SpoofLookDir = dir
                        SilentState.SpoofLookUntil = os.clock() + 0.16
                        return CFrame.lookAt(baseCF.Position, baseCF.Position + dir * 100)
                    else
                        local aimPos = PredictAimPosition(part, char)
                        if (aimPos - baseCF.Position).Magnitude > 0.5 then
                            local dir = (aimPos - baseCF.Position).Unit
                            SilentState.SpoofLookDir = dir
                            SilentState.SpoofLookUntil = os.clock() + 0.16
                            return CFrame.lookAt(baseCF.Position, aimPos)
                        end
                    end
                end
            end
        end

        return baseCF
    end
end

local function InstallSilentHook()
    local wrap = type(newcclosure) == "function" and newcclosure or function(f) return f end
    local safeCheckCaller = type(checkcaller) == "function" and checkcaller or function() return false end
    local setMethod = type(setnamecallmethod) == "function" and setnamecallmethod or nil
    local sharedRegistry = getgenv and getgenv() or _G

    local function silentHandler(sendFn, isNamecall, self, ...)
        if Config.Misc.AntiAim and Config.Misc.AntiAimPitch ~= "Off" and typeof(self) == "Instance" and self.Name == "Pose" then
            local argc = select("#", ...)
            local args = { ... }
            if type(args[2]) == "number" then
                local pMode = Config.Misc.AntiAimPitch
                if pMode == "Down" then
                    args[2] = -1.42
                elseif pMode == "Up" then
                    args[2] = 1.42
                else
                    args[2] = (math.floor(os.clock() * 18) % 2 == 0) and -1.42 or 1.42
                end
                if isNamecall and setMethod then setMethod("FireServer") end
                return sendFn(self, table.unpack(args, 1, argc))
            end
        end

        local sMethod = Config.Aimbot.SilentMethod
        if typeof(self) == "Instance" then
            local name = self.Name
            local remFolder = self.Parent
            local folderName = remFolder and remFolder.Name or ""

            if name == "Fire" or name == "Launch" then
                local argc = select("#", ...)
                local args = { ... }
                local redirected = false
                local tracerOrigin, tracerDir, tracerIsBow = nil, nil, false

                local silentActive = Config.Aimbot.SilentAim and sMethod ~= "ViewSpoof" and SilentState.Active
                local part = SilentState.Part
                local char = SilentState.Char

                -- Bow / Crossbow / Blowpipe / Speargun: BowRemotes.Fire(dir, draw, hold, claim) or Launch(dir, claim)
                if (folderName == "BowRemotes" or (typeof(args[1]) == "Vector3" and typeof(args[2]) ~= "Vector3")) and typeof(args[1]) == "Vector3" then
                    tracerIsBow = true
                    local claim = (name == "Fire") and args[4] or args[2]
                    tracerOrigin = (type(claim) == "table" and typeof(claim.o) == "Vector3") and claim.o or (Camera and Camera.CFrame.Position)
                    tracerDir = args[1]

                    if silentActive and part and part.Parent and char and char.Parent and math.random(1, 100) <= Config.Aimbot.SilentHitChance then
                        local draw = (name == "Fire" and type(args[2]) == "number") and math.clamp(args[2], 0.3, 1) or 1
                        SilentState.LastBowDraw = draw
                        local ok, newDir = pcall(PredictBowDirection, tracerOrigin, part, char, draw)
                        if ok and typeof(newDir) == "Vector3" and newDir.Magnitude > 0.5 then
                            args[1] = newDir
                            tracerDir = newDir
                            redirected = true
                            SilentState.SpoofLookDir = newDir
                            SilentState.SpoofLookUntil = os.clock() + 0.18
                            SyncSmoothLookDir(newDir)
                        end
                    end

                -- Firearms / PipePistol / DoubleBarrel: Fire(origin, dir, ...)
                elseif typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
                    tracerOrigin = args[1]
                    tracerDir = args[2]

                    if silentActive and part and part.Parent and char and char.Parent and math.random(1, 100) <= Config.Aimbot.SilentHitChance then
                        local origin = args[1]
                        local ok, aimPos = pcall(PredictAimPosition, part, char)
                        if ok and typeof(aimPos) == "Vector3" and (aimPos - origin).Magnitude > 0.5 then
                            local newDir = (aimPos - origin).Unit
                            args[2] = newDir
                            tracerDir = newDir
                            redirected = true
                            SilentState.SpoofLookDir = newDir
                            SilentState.SpoofLookUntil = os.clock() + 0.18
                            SyncSmoothLookDir(newDir)

                            local claim = args[4]
                            if type(claim) == "table" and type(claim.id) == "number" then
                                local hitRemote = remFolder and remFolder:FindFirstChild("Hit")
                                if hitRemote and hitRemote:IsA("RemoteEvent") then
                                    local claimId = claim.id
                                    SilentState.RealHitsSent[claimId] = nil
                                    local speed = select(1, GetWeaponBallistics())
                                    local baseDelay = math.clamp((aimPos - origin).Magnitude / math.max(100, speed), 0.015, 0.75)
                                    local waitSec = (sMethod == "Hook") and baseDelay or (baseDelay + 0.05)
                                    local targetPart, targetChar = part, char
                                    local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                                    local pellets = (tool and tonumber(tool:GetAttribute("C_Pellets"))) or 1
                                    pellets = math.clamp(math.floor(pellets), 1, 12)
                                    local isBatchHit = (folderName == "DoubleBarrelRemotes" or folderName == "PipePistolRemotes")
                                    local hitSend = RealFireServer or function(rem, ...) rem:FireServer(...) end

                                    task.delay(waitSec, function()
                                        if SilentState.RealHitsSent[claimId] then
                                            SilentState.RealHitsSent[claimId] = nil
                                            return
                                        end
                                        if targetPart.Parent and targetChar.Parent and hitRemote.Parent then
                                            local nowT = Workspace:GetServerTimeNow()
                                            local toPart = targetPart.Position - origin
                                            local surfOffset = (toPart.Magnitude > 1) and (toPart.Unit * math.min(targetPart.Size.X, targetPart.Size.Z) * 0.42) or Vector3.zero
                                            local hitPos = targetPart.Position - surfOffset
                                            if isBatchHit then
                                                local batch = {}
                                                for pIdx = 1, pellets do
                                                    table.insert(batch, { pIdx, targetPart, hitPos, nowT })
                                                end
                                                hitSend(hitRemote, claimId, batch)
                                            else
                                                for pIdx = 1, pellets do
                                                    hitSend(hitRemote, claimId, pIdx, targetPart, hitPos, nowT)
                                                end
                                            end
                                        end
                                    end)
                                end
                            end
                        end
                    end
                end

                if Config.Tracers.Enabled and Config.Tracers.OwnTracers and typeof(tracerOrigin) == "Vector3" and typeof(tracerDir) == "Vector3" then
                    task.spawn(Tracers.Spawn, tracerOrigin, tracerDir, true, tracerIsBow)
                end

                if redirected then
                    if isNamecall and setMethod then setMethod("FireServer") end
                    return sendFn(self, table.unpack(args, 1, argc))
                end
                if isNamecall and setMethod then setMethod("FireServer") end
                return sendFn(self, ...)

            elseif name == "Hit" then
                local claimId = ...
                if type(claimId) == "number" then
                    SilentState.RealHitsSent[claimId] = true
                end
            end
        end
        if isNamecall and setMethod then setMethod("FireServer") end
        return sendFn(self, ...)
    end

    if sharedRegistry._OcelSilentHook then
        sharedRegistry._OcelSilentHook.handler = silentHandler
        sharedRegistry._OcelSilentHook.enabled = true
        return
    end

    local state = { handler = silentHandler, enabled = true, old = nil, isHookFn = false }
    sharedRegistry._OcelSilentHook = state

    local hooked = false
    if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
        local ok = pcall(function()
            state.old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
                local method = getnamecallmethod()
                local old = state.old
                if state.enabled and (method == "FireServer" or method == "fireServer") and not safeCheckCaller() then
                    if setMethod then
                        return state.handler(old, true, self, ...)
                    end
                    return state.handler(RealFireServer or old, false, self, ...)
                end
                return old(self, ...)
            end))
        end)
        hooked = ok and state.old ~= nil
    end

    -- Fallback: hook RemoteEvent.FireServer directly if hookmetamethod is missing/broken
    if not hooked and type(hookfunction) == "function" and RealFireServer then
        local ok = pcall(function()
            state.isHookFn = true
            state.old = hookfunction(RealFireServer, wrap(function(self, ...)
                local old = state.old
                if state.enabled and not safeCheckCaller() then
                    return state.handler(old, false, self, ...)
                end
                return old(self, ...)
            end))
        end)
        hooked = ok and state.old ~= nil
    end

    if not hooked then
        sharedRegistry._OcelSilentHook = nil
    end
end

local function IsAimActive()
    if not Config.Aimbot.Enabled then
        return false
    end
    local mode = Config.Aimbot.TriggerMode
    if mode == "Always" then
        return true
    elseif mode == "Button" then
        if Config.Aimbot.ButtonMode == "Toggle" then
            return AimButtonToggled
        end
        return AimButtonHeld
    else -- "ADS": works on Mobile ADS (TouchAiming / MouseDeltaSensitivity) AND PC RMB
        if GameShared.TouchAiming == true or UserInputService.MouseDeltaSensitivity < 0.98 then
            return true
        end
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            return true
        end
        return AimButtonHeld
    end
end

local function ResolveTargetPart(character, screenCenter)
    local mode = Config.Aimbot.TargetPart
    if mode ~= "Closest" then
        return character:FindFirstChild(mode)
            or character:FindFirstChild("Head")
            or character:FindFirstChild("UpperTorso")
            or character:FindFirstChild("Torso")
    end

    local bestPart = nil
    local bestDist = math.huge
    for _, pName in ipairs({ "Head", "UpperTorso", "Torso", "LowerTorso" }) do
        local p = character:FindFirstChild(pName)
        if p and p:IsA("BasePart") then
            local sp, z = ProjectPoint(p.Position)
            if z > 0.2 then
                local d = (sp - screenCenter).Magnitude
                if d < bestDist then
                    bestDist = d
                    bestPart = p
                end
            end
        end
    end
    return bestPart
end

local function IsValidAimCharacter(char, screenCenter, fovRadius, allowNoHumanoid)
    if not char or not char.Parent then return nil end
    local hp, _, hasHealth = GetModelHealth(char, allowNoHumanoid)
    if (hasHealth and hp <= 0) or char:GetAttribute("Dead") == true then return nil end
    if Config.Aimbot.IgnoreDowned and IsDowned(char) then return nil end

    local part = ResolveTargetPart(char, screenCenter)
    if not part then return nil end

    local distStuds = (part.Position - Camera.CFrame.Position).Magnitude
    if distStuds > Config.Aimbot.MaxDistance then return nil end

    local sp, z = ProjectPoint(part.Position)
    if z <= 0.2 then return nil end

    local screenDist = (sp - screenCenter).Magnitude
    if screenDist > fovRadius then return nil end

    if Config.Aimbot.VisibilityCheck and not IsPartVisible(part, char) then
        return nil
    end

    return part, char, screenDist
end

local function IsValidTargetEntry(target, screenCenter, fovRadius)
    if not target then return nil end
    if target:IsA("Player") then
        if not Config.Aimbot.TargetPlayers or target == LocalPlayer then return nil end
        if Config.Aimbot.TeamCheck and IsTeammate(target) then return nil end
        return IsValidAimCharacter(target.Character, screenCenter, fovRadius, false)
    elseif target:IsA("Model") then
        local info = EntityPool[target]
        if not info then return nil end
        if info.kind == "Bot" then
            if not Config.Aimbot.TargetBots then return nil end
            return IsValidAimCharacter(target, screenCenter, fovRadius, false)
        elseif info.kind == "Sleeper" then
            if not Config.Aimbot.TargetSleepers then return nil end
            local sleeperUid = target:GetAttribute("SleeperUserId")
            if sleeperUid == LocalPlayer.UserId then return nil end
            if Config.Aimbot.TeamCheck and IsTeammateUserId(sleeperUid) then return nil end
            return IsValidAimCharacter(target, screenCenter, fovRadius, true)
        end
    end
    return nil
end

PredictAimPosition = function(part, char)
    local targetPos = part.Position
    if not Config.Aimbot.Prediction and not Config.Aimbot.GravityComp then
        return targetPos
    end

    local origin = Camera.CFrame.Position
    local speed, gravity = GetWeaponBallistics()
    local vel = Config.Aimbot.Prediction and GetSmoothedVelocity(char, part) or Vector3.zero

    -- 3-pass time-of-flight & drop solver (matches v_u_279 kinematics: p0 + v*t - 0.5*g*t^2)
    local t = math.min((targetPos - origin).Magnitude / speed, 1.35)
    for _ = 1, 3 do
        local predicted = targetPos
        if Config.Aimbot.Prediction then
            predicted = predicted + vel * t
        end
        if Config.Aimbot.GravityComp then
            predicted = predicted + Vector3.new(0, 0.5 * gravity * t * t, 0)
        end
        t = math.min((predicted - origin).Magnitude / speed, 1.35)
    end

    local finalPos = targetPos
    if Config.Aimbot.Prediction then
        finalPos = finalPos + vel * t
    end
    if Config.Aimbot.GravityComp then
        finalPos = finalPos + Vector3.new(0, 0.5 * gravity * t * t, 0)
    end
    return finalPos
end

local function GetEffectiveFOV()
    if Config.Aimbot.FullScreenFOV and Camera then
        return math.ceil(Camera.ViewportSize.Magnitude * 0.58)
    end
    return Config.Aimbot.FOV
end

local function PickAimTarget(screenCenter)
    local fov = GetEffectiveFOV()
    if Config.Aimbot.StickyTarget and LockedTarget and LockedTarget.Parent then
        local part, char = IsValidTargetEntry(LockedTarget, screenCenter, fov * 1.5)
        if part then
            return LockedTarget, part, char
        end
    end
    LockedTarget = nil

    local bestTarget, bestPart, bestChar = nil, nil, nil
    local bestScore = math.huge

    if Config.Aimbot.TargetPlayers then
        for _, player in ipairs(Players:GetPlayers()) do
            local part, char, screenDist = IsValidTargetEntry(player, screenCenter, fov)
            if part and screenDist < bestScore then
                bestScore = screenDist
                bestTarget = player
                bestPart = part
                bestChar = char
            end
        end
    end

    if Config.Aimbot.TargetBots or Config.Aimbot.TargetSleepers then
        for model, _ in pairs(EntityPool) do
            local part, char, screenDist = IsValidTargetEntry(model, screenCenter, fov)
            if part and screenDist < bestScore then
                bestScore = screenDist
                bestTarget = model
                bestPart = part
                bestChar = char
            end
        end
    end

    LockedTarget = bestTarget
    return bestTarget, bestPart, bestChar
end

local function StepAimbot(dt)
    local vp = Camera.ViewportSize
    local screenCenter = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
    local anyAimOn = Config.Aimbot.Enabled or Config.Aimbot.SilentAim

    if anyAimOn and Config.Aimbot.ShowFOV and not Config.Aimbot.FullScreenFOV then
        local d = Config.Aimbot.FOV * 2
        FOVCircleOutline.Size = UDim2.fromOffset(d, d)
        FOVOutStroke.Color = Config.ESP.Colors.Outline
        FOVCircleOutline.Visible = true

        FOVCircle.Size = UDim2.fromOffset(d, d)
        FOVStroke.Color = Config.Aimbot.FOVColor
        FOVCircle.Visible = true
    else
        FOVCircleOutline.Visible = false
        FOVCircle.Visible = false
    end

    local _, part, char = nil, nil, nil
    if anyAimOn then
        _, part, char = PickAimTarget(screenCenter)
    end

    -- Silent Aim state updates continuously whenever SilentAim is enabled
    if Config.Aimbot.SilentAim and part and char then
        SilentState.Active = true
        SilentState.Part = part
        SilentState.Char = char
        if Config.Aimbot.SilentSnapline then
            local sp, z = ProjectPoint(part.Position)
            if z > 0.2 then
                SnaplineStroke.Color = Config.ESP.Colors.Outline
                SetLineFrame(SilentSnapline, screenCenter, sp, Config.Aimbot.SnaplineColor, 1.3, 0.25)
            else
                SilentSnapline.Visible = false
            end
        else
            SilentSnapline.Visible = false
        end
    else
        SilentState.Active = false
        SilentState.Part = nil
        SilentState.Char = nil
        SilentSnapline.Visible = false
    end

    if not IsAimActive() then
        if not Config.Aimbot.SilentAim then
            LockedTarget = nil
        end
        AimHasLock = false
        if os.clock() < SilentState.SpoofLookUntil and SilentState.SpoofLookDir then
            SyncSmoothLookDir(SilentState.SpoofLookDir)
        end
        return
    end

    if not part or not char then
        AimHasLock = false
        return
    end

    AimHasLock = true
    local aimWorld = PredictAimPosition(part, char)
    local camCF = Camera.CFrame
    if (aimWorld - camCF.Position).Magnitude < 0.5 then
        return
    end

    local targetCF = CFrame.lookAt(camCF.Position, aimWorld)
    local dot = math.clamp(camCF.LookVector:Dot(targetCF.LookVector), -1, 1)
    local angle = math.acos(dot)

    if angle < 1e-5 then
        return
    end

    local alpha
    if Config.Aimbot.Smoothness <= 1.05 then
        alpha = 1
    else
        local baseAlpha = 1 - math.exp(-(60 / Config.Aimbot.Smoothness) * dt * 0.55)
        if angle < 0.035 then
            baseAlpha = math.max(baseAlpha, 0.55)
        end
        alpha = math.clamp(baseAlpha, 0.06, 1)
    end

    local maxRad = math.rad(Config.Aimbot.MaxDegPerSec) * dt
    if angle * alpha > maxRad then
        alpha = math.clamp(maxRad / angle, 0.02, 1)
    end

    local nextCF = camCF:Lerp(targetCF, alpha)
    Camera.CFrame = nextCF

    -- Keep SmoothLookAim synced for AimWatchLook consistency
    if type(GameShared.SmoothLookAim) == "table" then
        local lv = nextCF.LookVector
        GameShared.SmoothLookAim.yaw = math.atan2(-lv.X, -lv.Z)
        GameShared.SmoothLookAim.pitch = math.asin(math.clamp(lv.Y, -1, 1))
        GameShared.SmoothLookAim.at = os.clock()
    end
end

-- ============================================================================
-- MISC FEATURES (NO RECOIL, NO SPREAD, 3RD PERSON, FULLBRIGHT, ANTI-AIM)
-- ============================================================================
local ATTR_NIL = {}
local ToolAttrBackup = setmetatable({}, { __mode = "k" })
local LiveTableBackup = setmetatable({}, { __mode = "k" })

local RECOIL_ATTRS = {
    C_Kick = 0,
    C_KickSide = 0,
    C_AdsKick = 0,
    C_KickBack = 0,
    C_KickTilt = 0,
    C_AdsViewKick = 0,
    C_RecoilPitch = Vector2.zero,
    C_RecoilYaw = Vector2.zero,
    C_AdsRecoil = 0,
    C_MoveRecoil = 0,
    C_AimSway = 0,
    C_Pattern = "",
    CameraKick = 0,
}

local SPREAD_ATTRS = {
    C_HipSpread = 0,
    C_AdsSpread = 0,
    C_BloomPerShot = 0,
    C_BloomMax = 0,
    C_PelletSpread = 0,
    C_AimSway = 0,
    HipCone = 0,
    AdsCone = 0,
}

local function ApplyAttrGroup(tool, group, enable)
    local bkp = ToolAttrBackup[tool]
    if not bkp then
        bkp = {}
        ToolAttrBackup[tool] = bkp
    end
    for attr, zeroVal in pairs(group) do
        local cur = tool:GetAttribute(attr)
        if enable then
            if bkp[attr] == nil then
                bkp[attr] = (cur == nil) and ATTR_NIL or cur
            end
            if cur ~= nil or string.sub(attr, 1, 2) == "C_" then
                pcall(tool.SetAttribute, tool, attr, zeroVal)
            end
        elseif bkp[attr] ~= nil then
            local orig = bkp[attr]
            pcall(tool.SetAttribute, tool, attr, (orig == ATTR_NIL) and nil or orig)
        end
    end
end

local function PatchWeaponTool(tool)
    if not tool or not tool:IsA("Tool") then return end
    ApplyAttrGroup(tool, RECOIL_ATTRS, Config.Misc.NoRecoil)
    ApplyAttrGroup(tool, SPREAD_ATTRS, Config.Misc.NoSpread)
end

local function PatchLiveWeaponTables()
    if type(getgc) ~= "function" then return end
    pcall(function()
        for _, obj in ipairs(getgc(true)) do
            if type(obj) == "table" and rawget(obj, "hipSpread") ~= nil and rawget(obj, "adsSpread") ~= nil and rawget(obj, "kick") ~= nil then
                local bkp = LiveTableBackup[obj]
                if not bkp then
                    bkp = {
                        kick = obj.kick,
                        kickSide = obj.kickSide,
                        adsKick = obj.adsKick,
                        kickBack = obj.kickBack,
                        kickTilt = obj.kickTilt,
                        adsViewKick = obj.adsViewKick,
                        recoilPitch = obj.recoilPitch,
                        recoilYaw = obj.recoilYaw,
                        adsRecoil = obj.adsRecoil,
                        moveRecoil = obj.moveRecoil,
                        recoilMult = obj.recoilMult,
                        pattern = obj.pattern,
                        hipSpread = obj.hipSpread,
                        adsSpread = obj.adsSpread,
                        bloomPerShot = obj.bloomPerShot,
                        bloomMax = obj.bloomMax,
                        pelletSpread = obj.pelletSpread,
                        aimSway = obj.aimSway,
                    }
                    LiveTableBackup[obj] = bkp
                end

                if Config.Misc.NoRecoil then
                    obj.kick = 0
                    obj.kickSide = 0
                    obj.adsKick = 0
                    obj.kickBack = 0
                    obj.kickTilt = 0
                    obj.adsViewKick = 0
                    obj.recoilPitch = Vector2.zero
                    obj.recoilYaw = Vector2.zero
                    obj.adsRecoil = 0
                    obj.moveRecoil = 0
                    obj.recoilMult = 0
                    obj.pattern = nil
                    obj.aimSway = 0
                else
                    obj.kick = bkp.kick
                    obj.kickSide = bkp.kickSide
                    obj.adsKick = bkp.adsKick
                    obj.kickBack = bkp.kickBack
                    obj.kickTilt = bkp.kickTilt
                    obj.adsViewKick = bkp.adsViewKick
                    obj.recoilPitch = bkp.recoilPitch
                    obj.recoilYaw = bkp.recoilYaw
                    obj.adsRecoil = bkp.adsRecoil
                    obj.moveRecoil = bkp.moveRecoil
                    obj.recoilMult = bkp.recoilMult
                    obj.pattern = bkp.pattern
                end

                if Config.Misc.NoSpread then
                    obj.hipSpread = 0
                    obj.adsSpread = 0
                    obj.bloomPerShot = 0
                    obj.bloomMax = 0
                    obj.pelletSpread = 0
                    obj.aimSway = 0
                else
                    obj.hipSpread = bkp.hipSpread
                    obj.adsSpread = bkp.adsSpread
                    obj.bloomPerShot = bkp.bloomPerShot
                    obj.bloomMax = bkp.bloomMax
                    obj.pelletSpread = bkp.pelletSpread
                    if not Config.Misc.NoRecoil then
                        obj.aimSway = bkp.aimSway
                    end
                end
            end
        end
    end)
end

local function ApplyAllWeapons()
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if backpack then
        for _, child in ipairs(backpack:GetChildren()) do
            PatchWeaponTool(child)
        end
    end
    if LocalPlayer.Character then
        for _, child in ipairs(LocalPlayer.Character:GetChildren()) do
            PatchWeaponTool(child)
        end
    end
    PatchLiveWeaponTables()
end

local function WatchWeaponContainer(container)
    if not container then return end
    for _, child in ipairs(container:GetChildren()) do
        if child:IsA("Tool") then PatchWeaponTool(child) end
    end
    AddConn(container.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            PatchWeaponTool(child)
            if Config.Misc.NoRecoil or Config.Misc.NoSpread then
                task.defer(PatchLiveWeaponTables)
            end
        end
    end))
end

-- Fullbright state
local SavedLighting = nil
local SavedAtmosphere = nil

local function StepFullbright()
    if Config.Misc.Fullbright then
        if not SavedLighting then
            SavedLighting = {
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
                Brightness = Lighting.Brightness,
                ClockTime = Lighting.ClockTime,
                GlobalShadows = Lighting.GlobalShadows,
                FogEnd = Lighting.FogEnd,
                ExposureCompensation = Lighting.ExposureCompensation,
            }
        end
        Lighting.Ambient = Color3.fromRGB(205, 205, 205)
        Lighting.OutdoorAmbient = Color3.fromRGB(205, 205, 205)
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 100000
        Lighting.ExposureCompensation = 0.2

        local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
        if atmo then
            if not SavedAtmosphere or SavedAtmosphere.inst ~= atmo then
                SavedAtmosphere = { inst = atmo, Density = atmo.Density, Haze = atmo.Haze }
            end
            atmo.Density = 0
            atmo.Haze = 0
        end
    elseif SavedLighting then
        for k, v in pairs(SavedLighting) do
            pcall(function() Lighting[k] = v end)
        end
        SavedLighting = nil
        if SavedAtmosphere and SavedAtmosphere.inst and SavedAtmosphere.inst.Parent then
            pcall(function()
                SavedAtmosphere.inst.Density = SavedAtmosphere.Density
                SavedAtmosphere.inst.Haze = SavedAtmosphere.Haze
            end)
        end
        SavedAtmosphere = nil
    end
end

-- 3rd Person state
local SavedCameraState = nil

local function StepThirdPerson()
    if Config.Misc.ThirdPerson then
        if not SavedCameraState then
            SavedCameraState = {
                CameraMode = LocalPlayer.CameraMode,
                CameraMinZoomDistance = LocalPlayer.CameraMinZoomDistance,
                CameraMaxZoomDistance = LocalPlayer.CameraMaxZoomDistance,
            }
        end
        local dist = Config.Misc.ThirdPersonDist
        LocalPlayer.CameraMode = Enum.CameraMode.Classic
        LocalPlayer.CameraMinZoomDistance = dist
        LocalPlayer.CameraMaxZoomDistance = dist
    elseif SavedCameraState then
        LocalPlayer.CameraMode = SavedCameraState.CameraMode
        LocalPlayer.CameraMinZoomDistance = SavedCameraState.CameraMinZoomDistance
        LocalPlayer.CameraMaxZoomDistance = SavedCameraState.CameraMaxZoomDistance
        SavedCameraState = nil
    end
end

-- Anti-Aim state
local AntiAimYaw = 0
local AntiAimAutoRotWasDisabled = false
local MotorBackup = setmetatable({}, { __mode = "k" })

local function RestoreAntiAimMotors(char)
    if not char then return end
    for _, desc in ipairs(char:GetDescendants()) do
        if desc:IsA("Motor6D") and MotorBackup[desc] then
            desc.C0 = MotorBackup[desc]
        end
    end
end

local function ApplyAntiAimPose(char)
    if not char then return end
    if not Config.Misc.AntiAim or Config.Misc.AntiAimPitch == "Off" then
        RestoreAntiAimMotors(char)
        return
    end
    local pMode = Config.Misc.AntiAimPitch
    local pitchRad
    if pMode == "Down" then
        pitchRad = -1.25
    elseif pMode == "Up" then
        pitchRad = 1.15
    else -- "Jitter"
        pitchRad = (math.floor(os.clock() * 18) % 2 == 0) and -1.25 or 1.15
    end

    local head = char:FindFirstChild("Head")
    local neck = head and head:FindFirstChild("Neck")
    if neck and neck:IsA("Motor6D") then
        if not MotorBackup[neck] then MotorBackup[neck] = neck.C0 end
        neck.Transform = CFrame.identity
        neck.C0 = MotorBackup[neck] * CFrame.Angles(pitchRad, 0, 0)
    end

    local ut = char:FindFirstChild("UpperTorso")
    local waist = ut and ut:FindFirstChild("Waist")
    if waist and waist:IsA("Motor6D") then
        if not MotorBackup[waist] then MotorBackup[waist] = waist.C0 end
        waist.Transform = CFrame.identity
        waist.C0 = MotorBackup[waist] * CFrame.Angles(pitchRad * 0.45, 0, 0)
    end
end

local function StepAntiAim(dt)
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")

    if not Config.Misc.AntiAim then
        if AntiAimAutoRotWasDisabled and hum then
            hum.AutoRotate = true
            AntiAimAutoRotWasDisabled = false
        end
        RestoreAntiAimMotors(char)
        return
    end

    if not hum or not hrp or hum.Health <= 0 then return end
    if hum.AutoRotate then
        hum.AutoRotate = false
        AntiAimAutoRotWasDisabled = true
    end

    local mode = Config.Misc.AntiAimMode
    if mode == "Spin" then
        AntiAimYaw = (AntiAimYaw + Config.Misc.AntiAimSpeed * dt) % (math.pi * 2)
    elseif mode == "Jitter" then
        local lv = Camera.CFrame.LookVector
        local camYaw = math.atan2(-lv.X, -lv.Z)
        local flip = (math.floor(os.clock() * 20) % 2 == 0) and 1.2 or -1.2
        AntiAimYaw = camYaw + math.pi + flip
    elseif mode == "Backwards" then
        local lv = Camera.CFrame.LookVector
        AntiAimYaw = math.atan2(-lv.X, -lv.Z) + math.pi
    else -- "Random"
        AntiAimYaw = math.random() * math.pi * 2
    end

    local pos = hrp.Position
    hrp.CFrame = CFrame.new(pos) * CFrame.Angles(0, AntiAimYaw, 0)
    ApplyAntiAimPose(char)

    -- Sync SmoothLookAim pitch when not actively shooting Silent Aim so server replicates head pitch
    if Config.Misc.AntiAimPitch ~= "Off" and os.clock() >= SilentState.SpoofLookUntil and type(GameShared.SmoothLookAim) == "table" and Camera then
        local lv = Camera.CFrame.LookVector
        GameShared.SmoothLookAim.yaw = math.atan2(-lv.X, -lv.Z)
        GameShared.SmoothLookAim.pitch = (Config.Misc.AntiAimPitch == "Down") and -1.42 or (Config.Misc.AntiAimPitch == "Up" and 1.42 or ((math.floor(os.clock() * 18) % 2 == 0) and -1.42 or 1.42))
        GameShared.SmoothLookAim.at = os.clock()
    end
end

-- TriggerBot (Mobile + PC: finds LIVE TouchInput table via getgc + TestForceFire + InputBegan)
local TriggerBotPulse = false
local TriggerHoverSince = nil
local TriggerNextFireAt = 0
local TouchInputMod = nil
local OrigIsMouseBtnPressed = nil
local TouchBeganList = nil

local function FindLiveTouchInput()
    if type(getgc) == "function" then
        local ok, gc = pcall(getgc, true)
        if ok and type(gc) == "table" then
            for _, obj in ipairs(gc) do
                if type(obj) == "table"
                    and type(rawget(obj, "isMouseButtonPressed")) == "function"
                    and type(rawget(obj, "inputBegan")) == "function"
                    and type(rawget(obj, "holdButton")) == "function" then
                    return obj
                end
            end
        end
    end
    local rs = game:GetService("ReplicatedStorage")
    local modScript = rs:FindFirstChild("TouchInput")
    if modScript and modScript:IsA("ModuleScript") then
        local ok, mod = pcall(require, modScript)
        if ok and type(mod) == "table" and type(mod.isMouseButtonPressed) == "function" then
            return mod
        end
    end
    return nil
end

local function InstallTriggerBotHook()
    if TouchInputMod then return end
    pcall(function()
        local mod = FindLiveTouchInput()
        if mod then
            TouchInputMod = mod
            OrigIsMouseBtnPressed = mod.isMouseButtonPressed
            mod.isMouseButtonPressed = function(btn)
                if TriggerBotPulse and btn == Enum.UserInputType.MouseButton1 then
                    return true
                end
                return OrigIsMouseBtnPressed(btn)
            end

            local getup = getupvalues or (debug and debug.getupvalues)
            if type(getup) == "function" and type(mod.inputBegan) == "function" then
                for _, uv in pairs(getup(mod.inputBegan)) do
                    if type(uv) == "table" and type(uv[1]) == "table" and type(uv[1].fn) == "function" then
                        TouchBeganList = uv
                        break
                    end
                end
            end
        end
    end)
end

local function FireSyntheticBowShot()
    local fakeInput = {
        UserInputType = Enum.UserInputType.MouseButton1,
        UserInputState = Enum.UserInputState.Begin,
        KeyCode = Enum.KeyCode.Unknown,
        Position = Vector3.zero,
    }
    if TouchBeganList then
        for _, rec in ipairs(TouchBeganList) do
            if type(rec) == "table" and type(rec.fn) == "function" then
                task.spawn(pcall, rec.fn, fakeInput, false)
            end
        end
        return true
    end
    if type(getconnections) == "function" then
        local ok, conns = pcall(getconnections, UserInputService.InputBegan)
        if ok and type(conns) == "table" then
            for _, c in ipairs(conns) do
                if c and c.Function then
                    task.spawn(pcall, c.Function, fakeInput, false)
                end
            end
            return true
        end
    end
    if type(mouse1click) == "function" then
        pcall(mouse1click)
        return true
    end
    return false
end

local function IsValidTriggerModel(model)
    if not model or model == LocalPlayer.Character then return false end
    local player = Players:GetPlayerFromCharacter(model)
    if player then
        if not Config.Aimbot.TargetPlayers then return false end
        if Config.Aimbot.TeamCheck and IsTeammate(player) then return false end
        local hp, _, hasHp = GetModelHealth(model, false)
        if not hasHp or hp <= 0 or model:GetAttribute("Dead") == true then return false end
        if Config.Aimbot.IgnoreDowned and IsDowned(model) then return false end
        return true
    end
    local info = EntityPool[model]
    if info then
        if info.kind == "Bot" then
            if not Config.Aimbot.TargetBots then return false end
            local hp, _, hasHp = GetModelHealth(model, false)
            return hasHp and hp > 0 and model:GetAttribute("Dead") ~= true
        elseif info.kind == "Sleeper" then
            if not Config.Aimbot.TargetSleepers then return false end
            local uid = model:GetAttribute("SleeperUserId")
            if uid == LocalPlayer.UserId then return false end
            if Config.Aimbot.TeamCheck and IsTeammateUserId(uid) then return false end
            local hp, _, hasHp = GetModelHealth(model, true)
            return (not hasHp or hp > 0) and model:GetAttribute("Dead") ~= true
        end
    end
    return false
end

local function StepTriggerBot()
    if not Config.Aimbot.TriggerBot or not Camera then
        TriggerBotPulse = false
        TriggerHoverSince = nil
        if LocalPlayer:GetAttribute("TestForceFire") == true then
            LocalPlayer:SetAttribute("TestForceFire", false)
        end
        return
    end
    local tool, isBow = IsHoldingRangedWeapon()
    if not tool then
        TriggerBotPulse = false
        TriggerHoverSince = nil
        if LocalPlayer:GetAttribute("TestForceFire") == true then
            LocalPlayer:SetAttribute("TestForceFire", false)
        end
        return
    end

    local now = os.clock()
    if now < TriggerNextFireAt then
        return
    end

    local origin = Camera.CFrame.Position
    local dir = Camera.CFrame.LookVector * Config.Aimbot.MaxDistance
    local ignore = { Camera }
    if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
    for _, folderName in ipairs({ "DroppedItems", "StuckArrows", "FirearmsTracers", "BowEffects" }) do
        local f = Workspace:FindFirstChild(folderName)
        if f then table.insert(ignore, f) end
    end
    RayParams.FilterDescendantsInstances = ignore

    local hitModel = nil
    for _ = 1, 5 do
        local res = Workspace:Raycast(origin, dir, RayParams)
        if not res then break end
        local inst = res.Instance
        if not inst.CanQuery or (not inst.CanCollide and inst.Transparency >= 0.45) then
            table.insert(ignore, inst)
            RayParams.FilterDescendantsInstances = ignore
        else
            hitModel = inst:FindFirstAncestorOfClass("Model")
            while hitModel and not hitModel:FindFirstChildOfClass("Humanoid") and not EntityPool[hitModel] do
                hitModel = hitModel:FindFirstAncestorOfClass("Model")
            end
            break
        end
    end

    if hitModel and IsValidTriggerModel(hitModel) then
        if not TriggerHoverSince then
            TriggerHoverSince = now
        end
        if (now - TriggerHoverSince) * 1000 >= Config.Aimbot.TriggerDelayMs then
            if isBow then
                TriggerNextFireAt = now + 0.18
                FireSyntheticBowShot()
            else
                TriggerNextFireAt = now + 0.10
                TriggerBotPulse = true
                LocalPlayer:SetAttribute("TestForceFire", true)
                FireSyntheticBowShot() -- also triggers DoubleBarrel / click-based guns
                if type(mouse1press) == "function" and type(mouse1release) == "function" and not TouchInputMod then
                    pcall(mouse1press)
                end
                task.delay(0.045, function()
                    TriggerBotPulse = false
                    LocalPlayer:SetAttribute("TestForceFire", false)
                    if type(mouse1release) == "function" and not TouchInputMod then
                        pcall(mouse1release)
                    end
                end)
            end
        end
    else
        TriggerHoverSince = nil
        TriggerBotPulse = false
        if LocalPlayer:GetAttribute("TestForceFire") == true then
            LocalPlayer:SetAttribute("TestForceFire", false)
        end
    end
end

-- FPS Booster / Potato Graphics
local PotatoBackup = {
    Parts = setmetatable({}, { __mode = "k" }),
    Effects = setmetatable({}, { __mode = "k" }),
    Lighting = nil,
    Terrain = nil,
    Conn = nil,
    Quality = nil,
}

local function IsCharacterDescendant(inst)
    local m = inst:FindFirstAncestorOfClass("Model")
    while m do
        if m == LocalPlayer.Character or Players:GetPlayerFromCharacter(m) or EntityPool[m] then
            return true
        end
        m = m:FindFirstAncestorOfClass("Model")
    end
    return false
end

local function ApplyPotatoToInstance(inst)
    if Tracers.Folder and inst:IsDescendantOf(Tracers.Folder) then return end
    if inst:IsA("BasePart") then
        if IsCharacterDescendant(inst) then return end
        if not PotatoBackup.Parts[inst] then
            PotatoBackup.Parts[inst] = {
                Material = inst.Material,
                Reflectance = inst.Reflectance,
                CastShadow = inst.CastShadow,
            }
        end
        inst.Material = Enum.Material.SmoothPlastic
        inst.Reflectance = 0
        inst.CastShadow = false
    elseif inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Smoke") or inst:IsA("Fire") or inst:IsA("Sparkles") then
        if not PotatoBackup.Effects[inst] then
            PotatoBackup.Effects[inst] = inst.Enabled
        end
        inst.Enabled = false
    elseif inst:IsA("PostEffect") then
        if not PotatoBackup.Effects[inst] then
            PotatoBackup.Effects[inst] = inst.Enabled
        end
        inst.Enabled = false
    end
end

local function ApplyPotatoGraphics(enable)
    if enable then
        if not PotatoBackup.Lighting then
            PotatoBackup.Lighting = { GlobalShadows = Lighting.GlobalShadows }
        end
        Lighting.GlobalShadows = false

        pcall(function()
            local r = settings().Rendering
            if not PotatoBackup.Quality then
                PotatoBackup.Quality = r.QualityLevel
            end
            r.QualityLevel = Enum.QualityLevel.Level01
        end)

        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            if not PotatoBackup.Terrain then
                local deco = true
                if type(gethiddenproperty) == "function" then
                    local ok, val = pcall(gethiddenproperty, terrain, "Decoration")
                    if ok then deco = val end
                end
                PotatoBackup.Terrain = {
                    WaterWaveSize = terrain.WaterWaveSize,
                    WaterWaveSpeed = terrain.WaterWaveSpeed,
                    WaterReflectance = terrain.WaterReflectance,
                    WaterTransparency = terrain.WaterTransparency,
                    Decoration = deco,
                }
            end
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 0
            if type(sethiddenproperty) == "function" then
                pcall(sethiddenproperty, terrain, "Decoration", false)
            end
        end

        for _, inst in ipairs(Workspace:GetDescendants()) do
            ApplyPotatoToInstance(inst)
        end
        for _, inst in ipairs(Lighting:GetDescendants()) do
            ApplyPotatoToInstance(inst)
        end

        if not PotatoBackup.Conn then
            PotatoBackup.Conn = Workspace.DescendantAdded:Connect(function(inst)
                if Config.Misc.PotatoGraphics then
                    ApplyPotatoToInstance(inst)
                end
            end)
        end
    else
        if PotatoBackup.Conn then
            pcall(function() PotatoBackup.Conn:Disconnect() end)
            PotatoBackup.Conn = nil
        end
        for inst, orig in pairs(PotatoBackup.Parts) do
            if inst and inst.Parent then
                pcall(function()
                    inst.Material = orig.Material
                    inst.Reflectance = orig.Reflectance
                    inst.CastShadow = orig.CastShadow
                end)
            end
        end
        table.clear(PotatoBackup.Parts)

        for inst, origEnabled in pairs(PotatoBackup.Effects) do
            if inst and inst.Parent then
                pcall(function() inst.Enabled = origEnabled end)
            end
        end
        table.clear(PotatoBackup.Effects)

        if PotatoBackup.Lighting then
            pcall(function() Lighting.GlobalShadows = PotatoBackup.Lighting.GlobalShadows end)
            PotatoBackup.Lighting = nil
        end
        if PotatoBackup.Quality then
            pcall(function() settings().Rendering.QualityLevel = PotatoBackup.Quality end)
            PotatoBackup.Quality = nil
        end
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain and PotatoBackup.Terrain then
            local t = PotatoBackup.Terrain
            pcall(function()
                terrain.WaterWaveSize = t.WaterWaveSize
                terrain.WaterWaveSpeed = t.WaterWaveSpeed
                terrain.WaterReflectance = t.WaterReflectance
                terrain.WaterTransparency = t.WaterTransparency
            end)
            if type(sethiddenproperty) == "function" then
                pcall(sethiddenproperty, terrain, "Decoration", t.Decoration)
            end
            PotatoBackup.Terrain = nil
        end
    end
end

-- Long Jump + No Jump Cooldown (bypasses JumpLimiter & uses controlled glide to avoid server rubberband)
local LongJumpConn = nil
local LongJumpUntil = 0
local SavedJumpPower = 50
local SavedJumpHeight = 7.2

local function StepNoJumpCooldown()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local jl = char:FindFirstChild("JumpLimiter")

    if Config.Misc.NoJumpCooldown then
        if jl and jl:IsA("LocalScript") and not jl.Disabled then
            jl.Disabled = true
        end
        if hum then
            if hum.JumpPower > 0 then SavedJumpPower = hum.JumpPower end
            if hum.JumpHeight > 0 then SavedJumpHeight = hum.JumpHeight end
            if hum.JumpPower == 0 then hum.JumpPower = SavedJumpPower end
            if hum.JumpHeight == 0 then hum.JumpHeight = SavedJumpHeight end
        end
    else
        if jl and jl:IsA("LocalScript") and jl.Disabled then
            jl.Disabled = false
        end
    end

    -- Gentle airborne horizontal glide for LongJump (prevents single-frame velocity spikes / rubberbanding)
    if Config.Misc.LongJump and hum and os.clock() < LongJumpUntil then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local state = hum:GetState()
            if state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall then
                local move = hum.MoveDirection
                local horiz = move.Magnitude > 0.1 and Vector3.new(move.X, 0, move.Z).Unit or nil
                if not horiz and Camera then
                    local lv = Camera.CFrame.LookVector
                    local flat = Vector3.new(lv.X, 0, lv.Z)
                    if flat.Magnitude > 0.01 then horiz = flat.Unit end
                end
                if horiz then
                    local cur = hrp.AssemblyLinearVelocity
                    local targetXZ = horiz * Config.Misc.LongJumpBoost
                    local blended = Vector3.new(cur.X, 0, cur.Z):Lerp(targetXZ, 0.45)
                    local vy = math.max(cur.Y, -16)
                    hrp.AssemblyLinearVelocity = Vector3.new(blended.X, vy, blended.Z)
                end
            else
                LongJumpUntil = 0
            end
        end
    end
end

local function BindLongJump(char)
    if LongJumpConn then
        pcall(function() LongJumpConn:Disconnect() end)
        LongJumpConn = nil
    end
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
    local hrp = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
    if not hum or not hrp then return end

    LongJumpConn = hum.StateChanged:Connect(function(_, newState)
        if not Config.Misc.LongJump or newState ~= Enum.HumanoidStateType.Jumping then
            return
        end
        LongJumpUntil = os.clock() + 0.34
        task.defer(function()
            if not hrp.Parent or not hum.Parent then return end
            local move = hum.MoveDirection
            local horiz
            if move.Magnitude > 0.1 then
                horiz = Vector3.new(move.X, 0, move.Z).Unit
            elseif Camera then
                local lv = Camera.CFrame.LookVector
                horiz = Vector3.new(lv.X, 0, lv.Z)
                horiz = horiz.Magnitude > 0.01 and horiz.Unit or Vector3.zero
            else
                horiz = Vector3.zero
            end
            local cur = hrp.AssemblyLinearVelocity
            hrp.AssemblyLinearVelocity = Vector3.new(
                horiz.X * math.min(Config.Misc.LongJumpBoost, 34),
                math.max(cur.Y, Config.Misc.LongJumpHeight),
                horiz.Z * math.min(Config.Misc.LongJumpBoost, 34)
            )
        end)
    end)
end

local SpeedBoostActiveWasOn = false
local SpeedSprintForced = false
local CachedSprintRemote = nil

local function GetSprintRemote()
    if CachedSprintRemote and CachedSprintRemote.Parent then
        return CachedSprintRemote
    end
    local remotes = ReplicatedStorage:FindFirstChild("MovementRemotes")
    local sprint = remotes and remotes:FindFirstChild("Sprint")
    if sprint and sprint:IsA("RemoteEvent") then
        CachedSprintRemote = sprint
        return sprint
    end
    return nil
end

local function SetSpeedSprint(state)
    local remote = GetSprintRemote()
    if remote and SpeedSprintForced ~= state then
        SpeedSprintForced = state
        pcall(function() remote:FireServer(state) end)
    elseif not state then
        SpeedSprintForced = false
    end
end

local function StepSpeedBoost()
    local char = LocalPlayer.Character
    if not char then
        SetSpeedSprint(false)
        return
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp or hum.Health <= 0 then
        SetSpeedSprint(false)
        return
    end

    if Config.Misc.SpeedBoost then
        SpeedBoostActiveWasOn = true
        -- Keep server Sprint flag active when moving so server uses sprint speed budget
        if hum.MoveDirection.Magnitude > 0.1 and char:GetAttribute("Sprinting") ~= true then
            SetSpeedSprint(true)
        elseif hum.MoveDirection.Magnitude <= 0.1 and SpeedSprintForced then
            SetSpeedSprint(false)
        end
        hum.WalkSpeed = Config.Misc.SpeedValue
    elseif SpeedBoostActiveWasOn then
        SpeedBoostActiveWasOn = false
        hum.WalkSpeed = 16
        SetSpeedSprint(false)
    end
end

-- Noclip (disables both character collision & nearby torso-level walls while preserving floor)
local NoclipBackup = setmetatable({}, { __mode = "k" })
local WorldNoclipBackup = setmetatable({}, { __mode = "k" })
local NoclipWasOn = false
local NoclipOverlapParams = OverlapParams.new()
NoclipOverlapParams.FilterType = Enum.RaycastFilterType.Exclude
local NoclipRayParams = RaycastParams.new()
NoclipRayParams.FilterType = Enum.RaycastFilterType.Exclude

local function RestoreNoclip()
    for part, orig in pairs(NoclipBackup) do
        if part and part.Parent then
            pcall(function() part.CanCollide = orig end)
        end
    end
    table.clear(NoclipBackup)
    for part, orig in pairs(WorldNoclipBackup) do
        if part and part.Parent then
            pcall(function() part.CanCollide = orig end)
        end
    end
    table.clear(WorldNoclipBackup)
end

local function IsCharacterPart(part)
    local model = part:FindFirstAncestorOfClass("Model")
    return model and model:FindFirstChildOfClass("Humanoid") ~= nil
end

local function StepNoclip()
    local char = LocalPlayer.Character
    if not Config.Misc.Noclip then
        if NoclipWasOn then
            NoclipWasOn = false
            RestoreNoclip()
        end
        return
    end
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    NoclipWasOn = true

    for _, inst in ipairs(char:GetDescendants()) do
        if inst:IsA("BasePart") then
            if NoclipBackup[inst] == nil then
                NoclipBackup[inst] = inst.CanCollide
            end
            if inst.CanCollide then
                inst.CanCollide = false
            end
        end
    end

    if not hrp or not hum then return end
    NoclipRayParams.FilterDescendantsInstances = { char }
    local floorDist = hum.HipHeight + hrp.Size.Y * 0.5 + 1.5
    local floorHit = Workspace:Raycast(hrp.Position, Vector3.new(0, -floorDist, 0), NoclipRayParams)
    local floorInst = floorHit and floorHit.Instance or nil

    NoclipOverlapParams.FilterDescendantsInstances = { char, Workspace.Terrain }
    local boxCenter = hrp.Position + Vector3.new(0, 1.35, 0)
    local nearParts = Workspace:GetPartBoundsInBox(CFrame.new(boxCenter), Vector3.new(5.5, 3.6, 5.5), NoclipOverlapParams)
    local seenNow = {}

    for _, part in ipairs(nearParts) do
        if part:IsA("BasePart") and part ~= floorInst and not IsCharacterPart(part) then
            seenNow[part] = true
            if WorldNoclipBackup[part] == nil then
                if part.CanCollide then
                    WorldNoclipBackup[part] = true
                    part.CanCollide = false
                end
            elseif part.CanCollide then
                part.CanCollide = false
            end
        end
    end

    for part, orig in pairs(WorldNoclipBackup) do
        if not seenNow[part] then
            if part and part.Parent then
                pcall(function() part.CanCollide = orig end)
            end
            WorldNoclipBackup[part] = nil
        end
    end
end

-- Spider (Wall Climb)
local SpiderRayParams = RaycastParams.new()
SpiderRayParams.FilterType = Enum.RaycastFilterType.Exclude

local function StepSpider()
    if not Config.Misc.Spider then return end
    local char = LocalPlayer.Character
    if not char or char:GetAttribute("Downed") == true then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp or hum.Health <= 0 or hum.Sit or hum.SeatPart then return end

    local move = hum.MoveDirection
    local horiz = Vector3.new(move.X, 0, move.Z)
    if horiz.Magnitude < 0.05 then return end
    local dir = horiz.Unit

    SpiderRayParams.FilterDescendantsInstances = { char }
    local hit = Workspace:Raycast(hrp.Position, dir * 2.6, SpiderRayParams)
        or Workspace:Raycast(hrp.Position + Vector3.new(0, 1.5, 0), dir * 2.6, SpiderRayParams)
    if not hit then return end

    local inst = hit.Instance
    if not inst or (inst ~= Workspace.Terrain and not inst.CanCollide) then return end
    if math.abs(hit.Normal.Y) < 0.65 and dir:Dot(-hit.Normal) > 0.15 then
        local cur = hrp.AssemblyLinearVelocity
        hrp.AssemblyLinearVelocity = Vector3.new(cur.X, Config.Misc.SpiderSpeed, cur.Z)
    end
end

-- Invisibility (FE Sink underground desync on Heartbeat->Pre/Stepped, or Local visual)
local InvisSavedCF = nil
local InvisSunk = false
local InvisWasOn = false

local function RestoreInvis()
    local char = LocalPlayer.Character
    if InvisSunk and InvisSavedCF and char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = InvisSavedCF
        end
    end
    InvisSunk = false
    InvisSavedCF = nil
    if InvisWasOn and char then
        InvisWasOn = false
        for _, inst in ipairs(char:GetDescendants()) do
            if inst:IsA("BasePart") and inst.Name ~= "HumanoidRootPart" then
                inst.LocalTransparencyModifier = 0
            elseif inst:IsA("Decal") then
                inst.Transparency = 0
            end
        end
    end
end

local function StepInvisPre()
    if not InvisSunk or not InvisSavedCF then return end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.CFrame = InvisSavedCF
    end
    InvisSunk = false
    InvisSavedCF = nil
end

local function StepInvisPost()
    local char = LocalPlayer.Character
    if not Config.Misc.Invisibility then
        if InvisWasOn or InvisSunk or InvisSavedCF then
            RestoreInvis()
        end
        return
    end
    if not char then
        InvisSunk = false
        InvisSavedCF = nil
        return
    end
    InvisWasOn = true

    if Config.Misc.InvisMode == "FE Sink" and not InvisSunk then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hrp and hum and hum.Health > 0 then
            local curCF = hrp.CFrame
            local minSafeY = Workspace.FallenPartsDestroyHeight + 25
            local targetY = math.max(curCF.Position.Y - Config.Misc.InvisSinkDepth, minSafeY)
            InvisSavedCF = curCF
            InvisSunk = true
            hrp.CFrame = CFrame.new(curCF.Position.X, targetY, curCF.Position.Z) * (curCF - curCF.Position)
        end
    end
end

local function RestoreAllMisc()
    Config.Aimbot.TriggerBot = false
    TriggerBotPulse = false
    if LocalPlayer:GetAttribute("TestForceFire") == true then
        LocalPlayer:SetAttribute("TestForceFire", false)
    end
    if TouchInputMod and OrigIsMouseBtnPressed then
        TouchInputMod.isMouseButtonPressed = OrigIsMouseBtnPressed
    end
    Config.Misc.NoRecoil = false
    Config.Misc.NoSpread = false
    ApplyAllWeapons()
    Config.Misc.PotatoGraphics = false
    ApplyPotatoGraphics(false)
    Config.Misc.Fullbright = false
    StepFullbright()
    Config.Misc.ThirdPerson = false
    StepThirdPerson()
    Config.Misc.AntiAim = false
    StepAntiAim(0)
    RestoreAntiAimMotors(LocalPlayer.Character)
    Config.Misc.SpeedBoost = false
    StepSpeedBoost()
    Config.Misc.Noclip = false
    StepNoclip()
    Config.Misc.Spider = false
    Config.Misc.Invisibility = false
    RestoreInvis()
    Config.Misc.NoJumpCooldown = false
    StepNoJumpCooldown()
    Config.Misc.LongJump = false
    LongJumpUntil = 0
    if LongJumpConn then
        pcall(function() LongJumpConn:Disconnect() end)
        LongJumpConn = nil
    end
end

-- ============================================================================
-- OCEL-HUB MONOCHROME UI (MOBILE-FIRST + PC, LOCKED SAFE-AREA LAYOUT + COLORS)
-- ============================================================================
local UI = (function()
local UI = {}
local DefaultTheme = {
    Bg = Color3.fromRGB(11, 11, 13),
    Surface = Color3.fromRGB(19, 19, 22),
    SurfaceHover = Color3.fromRGB(28, 28, 33),
    Border = Color3.fromRGB(48, 48, 56),
    Accent = Color3.fromRGB(255, 255, 255),
    AccentMuted = Color3.fromRGB(155, 155, 165),
    Text = Color3.fromRGB(246, 246, 248),
    TextDim = Color3.fromRGB(145, 145, 155),
    Track = Color3.fromRGB(38, 38, 44),
}

local Theme = {}
for k, v in pairs(DefaultTheme) do
    Theme[k] = v
end
UI.Theme = Theme

local DefaultColors = {
    ESP = {
        Enemy = Color3.fromRGB(255, 72, 72),
        EnemyVisible = Color3.fromRGB(255, 200, 70),
        Teammate = Color3.fromRGB(90, 215, 130),
        Downed = Color3.fromRGB(190, 125, 255),
        Bot = Color3.fromRGB(80, 190, 255),
        BotVisible = Color3.fromRGB(150, 235, 255),
        Sleeper = Color3.fromRGB(170, 178, 195),
        Skeleton = Color3.fromRGB(245, 245, 245),
        SkeletonDowned = Color3.fromRGB(190, 125, 255),
        SkeletonBot = Color3.fromRGB(185, 235, 255),
        SkeletonSleeper = Color3.fromRGB(185, 195, 210),
        Text = Color3.fromRGB(245, 245, 245),
        SubText = Color3.fromRGB(210, 210, 210),
        Outline = Color3.fromRGB(10, 10, 10),
        HPFull = Color3.fromRGB(70, 235, 65),
        HPLow = Color3.fromRGB(245, 55, 55),
    },
    Aimbot = {
        FOVColor = Color3.fromRGB(255, 255, 255),
        SnaplineColor = Color3.fromRGB(255, 255, 255),
        LockColor = Color3.fromRGB(90, 230, 130),
    },
    Tracers = {
        OwnColor = Color3.fromRGB(110, 225, 255),
        HitColor = Color3.fromRGB(120, 255, 145),
        EnemyColor = Color3.fromRGB(255, 85, 85),
    },
}

local ThemeSyncCallbacks = {}
local ColorSyncCallbacks = {}
local function RegisterThemeSync(fn)
    table.insert(ThemeSyncCallbacks, fn)
end

UI.GuiRoot = GuiRoot

local function BindTap(btn, fn)
    local downInput, startPos, moved = nil, nil, false
    local lastFire, lastDragAt = 0, 0
    local scrollParent = btn:FindFirstAncestorOfClass("ScrollingFrame")
    local startCanvasY = 0
    local function fire()
        local now = os.clock()
        if (now - lastFire) < 0.12 or (now - lastDragAt) < 0.25 then return end
        if scrollParent and math.abs(scrollParent.CanvasPosition.Y - startCanvasY) > 2 then
            return
        end
        lastFire = now
        fn()
    end
    AddConn(btn.InputBegan:Connect(function(input)
        if IsPointerDownInput(input) then
            downInput = input
            startPos = input.Position
            moved = false
            if scrollParent then
                startCanvasY = scrollParent.CanvasPosition.Y
            end
        end
    end))
    AddConn(UserInputService.InputChanged:Connect(function(input)
        if not downInput or not startPos then return end
        local sameTouch = (downInput.UserInputType == Enum.UserInputType.Touch and input == downInput)
        local mouseMove = (downInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
        if (sameTouch or mouseMove) and (input.Position - startPos).Magnitude > 8 then
            moved = true
            lastDragAt = os.clock()
        end
    end))
    local function finish(input)
        if downInput and (input == downInput or (downInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
            local wasMoved = moved
            downInput = nil
            if not wasMoved then
                fire()
            end
        end
    end
    AddConn(btn.InputEnded:Connect(finish))
    AddConn(UserInputService.InputEnded:Connect(finish))
    AddConn(btn.MouseButton1Click:Connect(fire))
end
UI.BindTap = BindTap

local function GetSafeBounds()
    local vp = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
    if vp.X < 100 or vp.Y < 100 then
        vp = Vector2.new(1280, 720)
    end
    local ok, topLeft, bottomRight = pcall(function()
        return GuiService:GetGuiInset()
    end)
    local insetTop = (ok and topLeft and topLeft.Y) or (IsMobile and 48 or 36)
    local insetLeft = (ok and topLeft and topLeft.X) or 0
    local insetBottom = (ok and bottomRight and bottomRight.Y) or 0
    local insetRight = (ok and bottomRight and bottomRight.X) or 0

    local minX = math.max(IsMobile and 14 or 10, insetLeft + 8)
    local maxX = vp.X - math.max(IsMobile and 14 or 10, insetRight + 8)
    local minY = math.max(insetTop + 6, 10)
    local maxY = vp.Y - math.max(IsMobile and 10 or 10, insetBottom + 8)
    return vp, minX, minY, maxX, maxY
end

local function ClampToSafeBounds(uiObj, isPanel)
    local vp, minX, minY, maxX, maxY = GetSafeBounds()
    local w = uiObj.Size.X.Offset
    local h = uiObj.Size.Y.Offset
    if w <= 1 then w = math.max(1, uiObj.AbsoluteSize.X) end
    if h <= 1 then h = math.max(1, uiObj.AbsoluteSize.Y) end

    local curX = uiObj.Position.X.Offset
    local curY = uiObj.Position.Y.Offset
    if uiObj.Position.X.Scale ~= 0 or uiObj.Position.Y.Scale ~= 0 then
        curX = uiObj.AbsolutePosition.X
        curY = uiObj.AbsolutePosition.Y
    end

    local clampedX, clampedY
    if isPanel then
        -- Allow dragging the panel freely up to top edge (Y=4) and keep header reachable on-screen
        clampedX = math.clamp(curX, 4, math.max(4, vp.X - w - 4))
        clampedY = math.clamp(curY, 4, math.max(4, vp.Y - 40))
    else
        clampedX = math.clamp(curX, minX, math.max(minX, maxX - w))
        clampedY = math.clamp(curY, minY, math.max(minY, maxY - h))
    end
    uiObj.Position = UDim2.fromOffset(math.floor(clampedX + 0.5), math.floor(clampedY + 0.5))
end
UI.ClampToSafeBounds = function(uiObj)
    ClampToSafeBounds(uiObj, uiObj == UI.Panel)
end

-- Draggable helper (multi-touch safe, zero-jump threshold, offset-based to avoid jitter)
local function MakeDraggable(handle, target, onTap, canDragFn, isPanel)
    local activeInput, moved, dragStart, startX, startY = nil, false, nil, 0, 0
    AddConn(handle.InputBegan:Connect(function(input)
        if not activeInput and IsPointerDownInput(input) then
            activeInput = input
            moved = false
            dragStart = input.Position
            startX = target.Position.X.Offset
            startY = target.Position.Y.Offset
        end
    end))
    AddConn(UserInputService.InputChanged:Connect(function(input)
        if not activeInput then return end
        local sameTouch = (activeInput.UserInputType == Enum.UserInputType.Touch and input == activeInput)
        local mouseMove = (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
        if sameTouch or mouseMove then
            if canDragFn and not canDragFn() then
                return
            end
            local delta = input.Position - dragStart
            if not moved then
                if delta.Magnitude > (IsMobile and 8 or 5) then
                    moved = true
                    dragStart = input.Position
                    startX = target.Position.X.Offset
                    startY = target.Position.Y.Offset
                end
                return
            end
            target.Position = UDim2.fromOffset(startX + delta.X, startY + delta.Y)
            ClampToSafeBounds(target, isPanel)
        end
    end))
    local function finishDrag(input)
        if activeInput and (input == activeInput or (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
            activeInput = nil
            if not moved and onTap then
                onTap()
            end
        end
    end
    AddConn(handle.InputEnded:Connect(finishDrag))
    AddConn(UserInputService.InputEnded:Connect(finishDrag))
end

-- Floating OCEL pill (always accessible on mobile!)
local TogglePill = Instance.new("TextButton")
TogglePill.Size = IsMobile and UDim2.fromOffset(72, 30) or UDim2.fromOffset(78, 30)
TogglePill.BackgroundColor3 = Theme.Bg
TogglePill.BorderSizePixel = 0
TogglePill.Font = Enum.Font.GothamBold
TogglePill.TextSize = 12
TogglePill.TextColor3 = Theme.Accent
TogglePill.Text = "OCEL"
TogglePill.AutoButtonColor = false
TogglePill.Active = true
TogglePill.ZIndex = 5
TogglePill.Parent = GuiRoot
Instance.new("UICorner", TogglePill).CornerRadius = UDim.new(1, 0)
local PillStroke = Instance.new("UIStroke", TogglePill)
PillStroke.Color = Theme.Accent
PillStroke.Thickness = 1.2
PillStroke.Transparency = 0.35

-- Monochrome Player Counter pill (top-center, locked by default on mobile)
local CounterPill = Instance.new("TextLabel")
CounterPill.Size = IsMobile and UDim2.fromOffset(210, 24) or UDim2.fromOffset(230, 26)
CounterPill.BackgroundColor3 = Theme.Bg
CounterPill.BackgroundTransparency = 0.12
CounterPill.BorderSizePixel = 0
CounterPill.Font = Enum.Font.GothamBold
CounterPill.TextSize = IsMobile and 10 or 11
CounterPill.TextColor3 = Theme.Text
CounterPill.Text = "PLAYERS: 0 · NEAR: 0 · BOTS: 0"
CounterPill.Visible = Config.ESP.PlayerCounter
CounterPill.Active = true
CounterPill.ZIndex = 5
CounterPill.Parent = GuiRoot
Instance.new("UICorner", CounterPill).CornerRadius = UDim.new(1, 0)
local CounterStroke = Instance.new("UIStroke", CounterPill)
CounterStroke.Color = Theme.Border
CounterStroke.Thickness = 1
UI.CounterPill = CounterPill

MakeDraggable(CounterPill, CounterPill, nil, function() return not Config.UI.LockHUD end)

-- Floating AIM button (shown when TriggerMode == "Button")
local AimFloatBtn = Instance.new("TextButton")
AimFloatBtn.Size = IsMobile and UDim2.fromOffset(56, 56) or UDim2.fromOffset(64, 64)
AimFloatBtn.BackgroundColor3 = Theme.Bg
AimFloatBtn.BackgroundTransparency = 0.2
AimFloatBtn.BorderSizePixel = 0
AimFloatBtn.Font = Enum.Font.GothamBold
AimFloatBtn.TextSize = 13
AimFloatBtn.TextColor3 = Theme.Accent
AimFloatBtn.Text = "AIM"
AimFloatBtn.AutoButtonColor = false
AimFloatBtn.Active = true
AimFloatBtn.ZIndex = 5
AimFloatBtn.Visible = Config.Aimbot.Enabled and Config.Aimbot.TriggerMode == "Button"
AimFloatBtn.Parent = GuiRoot
Instance.new("UICorner", AimFloatBtn).CornerRadius = UDim.new(1, 0)
local AimFloatStroke = Instance.new("UIStroke", AimFloatBtn)
AimFloatStroke.Color = Theme.Border
AimFloatStroke.Thickness = 1.8
UI.AimFloatBtn = AimFloatBtn
UI.AimFloatStroke = AimFloatStroke

do
    local dragStart, startX, startY, moved, activeInput = nil, 0, 0, false, nil
    AddConn(AimFloatBtn.InputBegan:Connect(function(input)
        if not activeInput and IsPointerDownInput(input) then
            activeInput = input
            dragStart = input.Position
            startX = AimFloatBtn.Position.X.Offset
            startY = AimFloatBtn.Position.Y.Offset
            moved = false
            if Config.Aimbot.ButtonMode == "Hold" then
                AimButtonHeld = true
            end
        end
    end))
    AddConn(UserInputService.InputChanged:Connect(function(input)
        if not activeInput then return end
        local sameTouch = (activeInput.UserInputType == Enum.UserInputType.Touch and input == activeInput)
        local mouseMove = (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
        if sameTouch or mouseMove then
            if Config.UI.LockHUD then return end
            local delta = input.Position - dragStart
            if not moved then
                if delta.Magnitude > 10 then
                    moved = true
                    dragStart = input.Position
                    startX = AimFloatBtn.Position.X.Offset
                    startY = AimFloatBtn.Position.Y.Offset
                end
                return
            end
            AimFloatBtn.Position = UDim2.fromOffset(startX + delta.X, startY + delta.Y)
            ClampToSafeBounds(AimFloatBtn, false)
        end
    end))
    local function finishAim(input)
        if activeInput and (input == activeInput or (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
            activeInput = nil
            AimButtonHeld = false
            if not moved and Config.Aimbot.ButtonMode == "Toggle" then
                AimButtonToggled = not AimButtonToggled
            end
        end
    end
    AddConn(AimFloatBtn.InputEnded:Connect(finishAim))
    AddConn(UserInputService.InputEnded:Connect(finishAim))
end

-- Main Ocel-hub Panel
local Panel = Instance.new("Frame")
Panel.Size = UDim2.fromOffset(320, 420)
Panel.BackgroundColor3 = Theme.Bg
Panel.BorderSizePixel = 0
Panel.Active = true
Panel.ClipsDescendants = true
Panel.ZIndex = 10
Panel.Visible = Config.UI.Open
Panel.Parent = GuiRoot
Instance.new("UICorner", Panel).CornerRadius = UDim.new(0, 10)
local PanelStroke = Instance.new("UIStroke", Panel)
PanelStroke.Color = Theme.Border
PanelStroke.Thickness = 1
UI.Panel = Panel

local function LayoutUI(resetPositions)
    local vp, minX, minY, maxX, maxY = GetSafeBounds()
    local availW = math.max(240, maxX - minX)
    local availH = math.max(220, maxY - minY)

    local compactPhone = IsMobile or vp.Y < 520 or vp.X < 620
    local panelW = compactPhone and math.clamp(math.floor(availW * (vp.X < 520 and 0.94 or 0.56)), 260, 340) or math.min(340, availW)
    local panelH = compactPhone and math.clamp(math.floor(vp.Y * 0.72), 210, 340) or math.min(450, availH - 12)
    Panel.Size = UDim2.fromOffset(panelW, panelH)

    local counterW = math.clamp(math.floor(availW * 0.42), 185, 240)
    CounterPill.Size = UDim2.fromOffset(counterW, compactPhone and 24 or 26)

    if resetPositions then
        TogglePill.Position = UDim2.fromOffset(minX, minY + 4)
        CounterPill.Position = UDim2.fromOffset(math.floor((vp.X - counterW) * 0.5), minY)
        local aimSz = AimFloatBtn.Size.X.Offset
        AimFloatBtn.Position = UDim2.fromOffset(
            maxX - aimSz - 4,
            math.clamp(math.floor(vp.Y * 0.40), minY + 34, math.max(minY + 34, maxY - aimSz - (compactPhone and 100 or 20)))
        )
        local px = compactPhone and math.floor((vp.X - panelW) * 0.5) or (minX + 8)
        local py = math.floor((vp.Y - panelH) * 0.5)
        Panel.Position = UDim2.fromOffset(px, py)
    end

    ClampToSafeBounds(TogglePill, false)
    ClampToSafeBounds(CounterPill, false)
    ClampToSafeBounds(AimFloatBtn, false)
    ClampToSafeBounds(Panel, true)
end
UI.LayoutUI = LayoutUI

LayoutUI(true)

local function BindViewportListener(cam)
    if not cam then return end
    AddConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        LayoutUI(false)
    end))
end
UI.BindViewportListener = BindViewportListener
BindViewportListener(Camera)

MakeDraggable(TogglePill, TogglePill, function()
    Config.UI.Open = not Config.UI.Open
    Panel.Visible = Config.UI.Open
    if Config.UI.Open then
        ClampToSafeBounds(Panel, true)
    end
end, function() return not Config.UI.LockHUD end, false)

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 38)
Header.BackgroundColor3 = Theme.Surface
Header.BorderSizePixel = 0
Header.Active = true
Header.Parent = Panel
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 10)

local HeaderCover = Instance.new("Frame")
HeaderCover.Size = UDim2.new(1, 0, 0, 10)
HeaderCover.Position = UDim2.new(0, 0, 1, -10)
HeaderCover.BackgroundColor3 = Theme.Surface
HeaderCover.BorderSizePixel = 0
HeaderCover.Parent = Header

local BrandTitle = Instance.new("TextLabel")
BrandTitle.Size = UDim2.new(0.45, 0, 1, 0)
BrandTitle.Position = UDim2.fromOffset(12, 0)
BrandTitle.BackgroundTransparency = 1
BrandTitle.Font = Enum.Font.GothamBold
BrandTitle.TextSize = 14
BrandTitle.TextXAlignment = Enum.TextXAlignment.Left
BrandTitle.TextColor3 = Theme.Accent
BrandTitle.Text = "OCEL-HUB"
BrandTitle.Parent = Header

local SubBrand = Instance.new("TextLabel")
SubBrand.Size = UDim2.new(0.25, 0, 1, 0)
SubBrand.Position = UDim2.fromOffset(86, 1)
SubBrand.BackgroundTransparency = 1
SubBrand.Font = Enum.Font.Gotham
SubBrand.TextSize = 10
SubBrand.TextXAlignment = Enum.TextXAlignment.Left
SubBrand.TextColor3 = Theme.TextDim
SubBrand.Text = IsMobile and "MOBILE" or "DESKTOP"
SubBrand.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(26, 26)
CloseBtn.Position = UDim2.new(1, -34, 0.5, -13)
CloseBtn.BackgroundColor3 = Theme.Track
CloseBtn.BorderSizePixel = 0
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.TextColor3 = Theme.Text
CloseBtn.Text = "—"
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)
BindTap(CloseBtn, function()
    Config.UI.Open = false
    Panel.Visible = false
end)

local UnloadBtn = Instance.new("TextButton")
UnloadBtn.Size = UDim2.fromOffset(54, 26)
UnloadBtn.Position = UDim2.new(1, -94, 0.5, -13)
UnloadBtn.BackgroundColor3 = Theme.Track
UnloadBtn.BorderSizePixel = 0
UnloadBtn.Font = Enum.Font.GothamSemibold
UnloadBtn.TextSize = 10
UnloadBtn.TextColor3 = Theme.TextDim
UnloadBtn.Text = "UNLOAD"
UnloadBtn.Parent = Header
Instance.new("UICorner", UnloadBtn).CornerRadius = UDim.new(0, 6)
UI.UnloadBtn = UnloadBtn

MakeDraggable(Header, Panel, nil, function() return true end, true)

-- Divider
local Divider = Instance.new("Frame")
Divider.Size = UDim2.new(1, 0, 0, 1)
Divider.Position = UDim2.fromOffset(0, 38)
Divider.BackgroundColor3 = Theme.Border
Divider.BorderSizePixel = 0
Divider.Parent = Panel

-- Tab Bar (4 tabs: ESP, AIM, MISC, COLORS)
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -16, 0, 30)
TabBar.Position = UDim2.fromOffset(8, 45)
TabBar.BackgroundColor3 = Theme.Surface
TabBar.BorderSizePixel = 0
TabBar.Active = false
TabBar.Parent = Panel
Instance.new("UICorner", TabBar).CornerRadius = UDim.new(0, 7)

local function MakeTabPage(visible)
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -16, 1, -88)
    page.Position = UDim2.fromOffset(8, 82)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = IsMobile and 3 or 2
    page.ScrollBarImageColor3 = Theme.AccentMuted
    page.CanvasSize = UDim2.fromOffset(0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.ElasticBehavior = Enum.ElasticBehavior.Never
    page.ScrollingDirection = Enum.ScrollingDirection.Y
    page.Active = false
    page.Visible = visible
    page.Parent = Panel

    local list = Instance.new("UIListLayout", page)
    list.Padding = UDim.new(0, 6)
    list.SortOrder = Enum.SortOrder.LayoutOrder

    local pad = Instance.new("UIPadding", page)
    pad.PaddingBottom = UDim.new(0, 8)
    return page
end

local ESPTabPage = MakeTabPage(true)
local AimTabPage = MakeTabPage(false)
local MiscTabPage = MakeTabPage(false)
local ColorsTabPage = MakeTabPage(false)

local function MakeTabButton(text, idx, total, onClick)
    local btn = Instance.new("TextButton")
    local w = 1 / total
    btn.Size = UDim2.new(w, -4, 1, -4)
    btn.Position = UDim2.new((idx - 1) * w, 2, 0, 2)
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = IsMobile and 10 or 11
    btn.AutoButtonColor = false
    btn.Text = text
    btn.Parent = TabBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    BindTap(btn, onClick)
    return btn
end

local CurrentTab = "ESP"
local TabBtnESP, TabBtnAim, TabBtnMisc, TabBtnColors

local function SyncTabsTheme()
    local tabs = {
        { btn = TabBtnESP, id = "ESP", page = ESPTabPage },
        { btn = TabBtnAim, id = "AIM", page = AimTabPage },
        { btn = TabBtnMisc, id = "MISC", page = MiscTabPage },
        { btn = TabBtnColors, id = "COLORS", page = ColorsTabPage },
    }
    for _, t in ipairs(tabs) do
        local on = (CurrentTab == t.id)
        t.page.Visible = on
        t.btn.BackgroundColor3 = on and Theme.Accent or Theme.Surface
        t.btn.TextColor3 = on and Theme.Bg or Theme.TextDim
    end
end

local function SelectTab(which)
    CurrentTab = which
    if UI.PickerOverlay then
        UI.PickerOverlay.Visible = false
    end
    SyncTabsTheme()
end

TabBtnESP = MakeTabButton("ESP", 1, 4, function() SelectTab("ESP") end)
TabBtnAim = MakeTabButton("AIM", 2, 4, function() SelectTab("AIM") end)
TabBtnMisc = MakeTabButton("MISC", 3, 4, function() SelectTab("MISC") end)
TabBtnColors = MakeTabButton("COLORS", 4, 4, function() SelectTab("COLORS") end)
SelectTab("ESP")

local function RefreshTheme()
    Panel.BackgroundColor3 = Theme.Bg
    PanelStroke.Color = Theme.Border
    Header.BackgroundColor3 = Theme.Surface
    HeaderCover.BackgroundColor3 = Theme.Surface
    BrandTitle.TextColor3 = Theme.Accent
    SubBrand.TextColor3 = Theme.TextDim
    CloseBtn.BackgroundColor3 = Theme.Track
    CloseBtn.TextColor3 = Theme.Text
    UnloadBtn.BackgroundColor3 = Theme.Track
    UnloadBtn.TextColor3 = Theme.TextDim
    Divider.BackgroundColor3 = Theme.Border
    TabBar.BackgroundColor3 = Theme.Surface
    TogglePill.BackgroundColor3 = Theme.Bg
    TogglePill.TextColor3 = Theme.Accent
    PillStroke.Color = Theme.Accent
    CounterPill.BackgroundColor3 = Theme.Bg
    CounterPill.TextColor3 = Theme.Text
    CounterStroke.Color = Theme.Border
    AimFloatBtn.BackgroundColor3 = Theme.Bg
    AimFloatBtn.TextColor3 = Theme.Accent
    AimFloatStroke.Color = Theme.Border
    SyncTabsTheme()
    for _, fn in ipairs(ThemeSyncCallbacks) do
        pcall(fn)
    end
end

local function SyncAimFloatVisibility()
    AimFloatBtn.Visible = Config.Aimbot.Enabled and Config.Aimbot.TriggerMode == "Button"
    if AimFloatBtn.Visible then
        ClampToSafeBounds(AimFloatBtn)
    end
end

local ROW_H = IsMobile and 38 or 34
local SLIDER_H = IsMobile and 50 or 44

local function AddSectionHeader(parent, title)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -4, 0, 20)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Theme.AccentMuted
    lbl.Text = "  " .. string.upper(title)
    lbl.Parent = parent
    RegisterThemeSync(function()
        lbl.TextColor3 = Theme.AccentMuted
    end)
end

local function AddActionBtn(parent, label, onClick)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -4, 0, ROW_H)
    btn.BackgroundColor3 = Theme.Surface
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.TextColor3 = Theme.Accent
    btn.Text = label
    btn.AutoButtonColor = false
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
    local stroke = Instance.new("UIStroke", btn)
    stroke.Color = Theme.Border
    stroke.Thickness = 1

    RegisterThemeSync(function()
        btn.BackgroundColor3 = Theme.Surface
        btn.TextColor3 = Theme.Accent
        stroke.Color = Theme.Border
    end)
    BindTap(btn, onClick)
    return btn
end

local function AddToggle(parent, label, getVal, setVal)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -4, 0, ROW_H)
    row.BackgroundColor3 = Theme.Surface
    row.BorderSizePixel = 0
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -58, 1, 0)
    lbl.Position = UDim2.fromOffset(12, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.TextColor3 = Theme.Text
    lbl.Text = label
    lbl.Parent = row

    local pill = Instance.new("Frame")
    pill.Size = UDim2.fromOffset(36, 18)
    pill.Position = UDim2.new(1, -46, 0.5, -9)
    pill.BorderSizePixel = 0
    pill.Parent = row
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(12, 12)
    knob.BorderSizePixel = 0
    knob.Parent = pill
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local function sync()
        local on = getVal()
        row.BackgroundColor3 = Theme.Surface
        lbl.TextColor3 = Theme.Text
        pill.BackgroundColor3 = on and Theme.Accent or Theme.Track
        knob.BackgroundColor3 = on and Theme.Bg or Theme.TextDim
        knob.Position = on and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
    end
    sync()
    RegisterThemeSync(sync)

    BindTap(row, function()
        setVal(not getVal())
        sync()
    end)
end

local function AddCycle(parent, label, options, getVal, setVal)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -4, 0, ROW_H)
    row.BackgroundColor3 = Theme.Surface
    row.BorderSizePixel = 0
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -108, 1, 0)
    lbl.Position = UDim2.fromOffset(12, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.TextColor3 = Theme.Text
    lbl.Text = label
    lbl.Parent = row

    local badge = Instance.new("TextLabel")
    badge.Size = UDim2.fromOffset(88, 22)
    badge.Position = UDim2.new(1, -96, 0.5, -11)
    badge.BackgroundColor3 = Theme.Track
    badge.BorderSizePixel = 0
    badge.Font = Enum.Font.GothamBold
    badge.TextSize = 11
    badge.TextColor3 = Theme.Accent
    badge.Text = tostring(getVal())
    badge.Parent = row
    Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 5)

    local function syncTheme()
        row.BackgroundColor3 = Theme.Surface
        lbl.TextColor3 = Theme.Text
        badge.BackgroundColor3 = Theme.Track
        badge.TextColor3 = Theme.Accent
    end
    RegisterThemeSync(syncTheme)

    BindTap(row, function()
        local cur = getVal()
        local idx = 1
        for i, v in ipairs(options) do
            if v == cur then idx = i break end
        end
        local nextVal = options[(idx % #options) + 1]
        setVal(nextVal)
        badge.Text = tostring(nextVal)
    end)
end

local function AddSlider(parent, label, minV, maxV, step, getVal, setVal)
    local box = Instance.new("Frame")
    box.Size = UDim2.new(1, -4, 0, SLIDER_H)
    box.BackgroundColor3 = Theme.Surface
    box.BorderSizePixel = 0
    box.Active = true
    box.Parent = parent
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.68, 0, 0, 20)
    lbl.Position = UDim2.fromOffset(12, 4)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.TextColor3 = Theme.Text
    lbl.Text = label
    lbl.Parent = box

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0.28, -12, 0, 20)
    valLbl.Position = UDim2.new(0.72, 0, 0, 4)
    valLbl.BackgroundTransparency = 1
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextSize = 11
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.TextColor3 = Theme.Accent
    valLbl.Parent = box

    -- Large touch-friendly hit area around the visual slider track
    local hitArea = Instance.new("TextButton")
    hitArea.Size = UDim2.new(1, -24, 0, IsMobile and 24 or 18)
    hitArea.Position = UDim2.fromOffset(12, IsMobile and 22 or 22)
    hitArea.BackgroundTransparency = 1
    hitArea.Text = ""
    hitArea.AutoButtonColor = false
    hitArea.Active = true
    hitArea.Parent = box

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, 0, 0, 8)
    track.Position = UDim2.new(0, 0, 0.5, -4)
    track.BackgroundColor3 = Theme.Track
    track.BorderSizePixel = 0
    track.Parent = hitArea
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Theme.Accent
    fill.BorderSizePixel = 0
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local thumb = Instance.new("Frame")
    thumb.Size = UDim2.fromOffset(14, 14)
    thumb.AnchorPoint = Vector2.new(0.5, 0.5)
    thumb.Position = UDim2.new(0, 0, 0.5, 0)
    thumb.BackgroundColor3 = Theme.Accent
    thumb.BorderSizePixel = 0
    thumb.Parent = track
    Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)
    local thumbStroke = Instance.new("UIStroke", thumb)
    thumbStroke.Color = Theme.Bg
    thumbStroke.Thickness = 1.5

    local function sync()
        local v = getVal()
        local ratio = math.clamp((v - minV) / (maxV - minV), 0, 1)
        fill.Size = UDim2.new(ratio, 0, 1, 0)
        thumb.Position = UDim2.new(ratio, 0, 0.5, 0)
        valLbl.Text = string.format(step < 0.1 and "%.2f" or (step < 1 and "%.1f" or "%d"), v)
        box.BackgroundColor3 = Theme.Surface
        lbl.TextColor3 = Theme.Text
        valLbl.TextColor3 = Theme.Accent
        track.BackgroundColor3 = Theme.Track
        fill.BackgroundColor3 = Theme.Accent
        thumb.BackgroundColor3 = Theme.Accent
        thumbStroke.Color = Theme.Bg
    end
    sync()
    RegisterThemeSync(sync)

    local activeInput = nil
    local function applyX(px)
        local ratio = math.clamp((px - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
        local raw = minV + (maxV - minV) * ratio
        local snapped = math.floor(raw / step + 0.5) * step
        setVal(math.clamp(snapped, minV, maxV))
        sync()
    end

    AddConn(hitArea.InputBegan:Connect(function(input)
        if not activeInput and IsPointerDownInput(input) then
            activeInput = input
            if parent:IsA("ScrollingFrame") then
                parent.ScrollingEnabled = false
            end
            applyX(input.Position.X)
        end
    end))
    AddConn(UserInputService.InputChanged:Connect(function(input)
        if not activeInput then return end
        local sameTouch = (activeInput.UserInputType == Enum.UserInputType.Touch and input == activeInput)
        local mouseMove = (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
        if sameTouch or mouseMove then
            applyX(input.Position.X)
        end
    end))
    local function finishSlider(input)
        if activeInput and (input == activeInput or (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
            activeInput = nil
            if parent:IsA("ScrollingFrame") then
                parent.ScrollingEnabled = true
            end
        end
    end
    AddConn(hitArea.InputEnded:Connect(finishSlider))
    AddConn(UserInputService.InputEnded:Connect(finishSlider))
end

-- ============================================================================
-- IN-PANEL HSV COLOR PICKER MODAL (MOBILE-SAFE, NEVER FLOATS OFF-SCREEN)
-- ============================================================================
local OpenColorPicker = (function()
local ColorToHex = function(c)
    return string.format("#%02X%02X%02X", math.clamp(math.round(c.R * 255), 0, 255), math.clamp(math.round(c.G * 255), 0, 255), math.clamp(math.round(c.B * 255), 0, 255))
end

local HexToColor = function(hex)
    local clean = string.gsub(tostring(hex or ""), "#", "")
    if #clean ~= 6 then return nil end
    local r = tonumber(string.sub(clean, 1, 2), 16)
    local g = tonumber(string.sub(clean, 3, 4), 16)
    local b = tonumber(string.sub(clean, 5, 6), 16)
    if r and g and b then
        return Color3.fromRGB(r, g, b)
    end
    return nil
end

local PickerOverlay = Instance.new("Frame")
PickerOverlay.Size = UDim2.new(1, 0, 1, -39)
PickerOverlay.Position = UDim2.fromOffset(0, 39)
PickerOverlay.BackgroundColor3 = Theme.Bg
PickerOverlay.BackgroundTransparency = 0.04
PickerOverlay.BorderSizePixel = 0
PickerOverlay.Active = true
PickerOverlay.Visible = false
PickerOverlay.ZIndex = 20
PickerOverlay.Parent = Panel
UI.PickerOverlay = PickerOverlay

local PickerHeader = Instance.new("Frame")
PickerHeader.Size = UDim2.new(1, -16, 0, 32)
PickerHeader.Position = UDim2.fromOffset(8, 8)
PickerHeader.BackgroundColor3 = Theme.Surface
PickerHeader.BorderSizePixel = 0
PickerHeader.ZIndex = 21
PickerHeader.Parent = PickerOverlay
Instance.new("UICorner", PickerHeader).CornerRadius = UDim.new(0, 7)

local PickerTitle = Instance.new("TextLabel")
PickerTitle.Size = UDim2.new(1, -116, 1, 0)
PickerTitle.Position = UDim2.fromOffset(10, 0)
PickerTitle.BackgroundTransparency = 1
PickerTitle.Font = Enum.Font.GothamBold
PickerTitle.TextSize = 11
PickerTitle.TextXAlignment = Enum.TextXAlignment.Left
PickerTitle.TextTruncate = Enum.TextTruncate.AtEnd
PickerTitle.TextColor3 = Theme.Text
PickerTitle.Text = "COLOR"
PickerTitle.ZIndex = 22
PickerTitle.Parent = PickerHeader

local PickerPreview = Instance.new("Frame")
PickerPreview.Size = UDim2.fromOffset(28, 20)
PickerPreview.Position = UDim2.new(1, -104, 0.5, -10)
PickerPreview.BorderSizePixel = 0
PickerPreview.ZIndex = 22
PickerPreview.Parent = PickerHeader
Instance.new("UICorner", PickerPreview).CornerRadius = UDim.new(0, 4)
local PickerPrevStroke = Instance.new("UIStroke", PickerPreview)
PickerPrevStroke.Color = Theme.Border
PickerPrevStroke.Thickness = 1

local PickerDoneBtn = Instance.new("TextButton")
PickerDoneBtn.Size = UDim2.fromOffset(64, 22)
PickerDoneBtn.Position = UDim2.new(1, -70, 0.5, -11)
PickerDoneBtn.BackgroundColor3 = Theme.Accent
PickerDoneBtn.BorderSizePixel = 0
PickerDoneBtn.Font = Enum.Font.GothamBold
PickerDoneBtn.TextSize = 11
PickerDoneBtn.TextColor3 = Theme.Bg
PickerDoneBtn.Text = "DONE"
PickerDoneBtn.AutoButtonColor = false
PickerDoneBtn.ZIndex = 22
PickerDoneBtn.Parent = PickerHeader
Instance.new("UICorner", PickerDoneBtn).CornerRadius = UDim.new(0, 5)
BindTap(PickerDoneBtn, function()
    PickerOverlay.Visible = false
end)

-- 2D Saturation/Value Square
local SVPad = Instance.new("TextButton")
SVPad.Size = UDim2.new(1, -50, 1, -114)
SVPad.Position = UDim2.fromOffset(8, 48)
SVPad.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
SVPad.BorderSizePixel = 0
SVPad.Text = ""
SVPad.AutoButtonColor = false
SVPad.Active = true
SVPad.ZIndex = 21
SVPad.Parent = PickerOverlay
Instance.new("UICorner", SVPad).CornerRadius = UDim.new(0, 6)

local SVWhite = Instance.new("Frame")
SVWhite.Size = UDim2.fromScale(1, 1)
SVWhite.BackgroundColor3 = Color3.new(1, 1, 1)
SVWhite.BorderSizePixel = 0
SVWhite.ZIndex = 22
SVWhite.Parent = SVPad
Instance.new("UICorner", SVWhite).CornerRadius = UDim.new(0, 6)
local SVWhiteGrad = Instance.new("UIGradient", SVWhite)
SVWhiteGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0),
    NumberSequenceKeypoint.new(1, 1),
})

local SVBlack = Instance.new("Frame")
SVBlack.Size = UDim2.fromScale(1, 1)
SVBlack.BackgroundColor3 = Color3.new(0, 0, 0)
SVBlack.BorderSizePixel = 0
SVBlack.ZIndex = 23
SVBlack.Parent = SVPad
Instance.new("UICorner", SVBlack).CornerRadius = UDim.new(0, 6)
local SVBlackGrad = Instance.new("UIGradient", SVBlack)
SVBlackGrad.Rotation = 90
SVBlackGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1),
    NumberSequenceKeypoint.new(1, 0),
})

local SVCursor = Instance.new("Frame")
SVCursor.Size = UDim2.fromOffset(12, 12)
SVCursor.AnchorPoint = Vector2.new(0.5, 0.5)
SVCursor.BackgroundColor3 = Color3.new(1, 1, 1)
SVCursor.BorderSizePixel = 0
SVCursor.ZIndex = 24
SVCursor.Parent = SVPad
Instance.new("UICorner", SVCursor).CornerRadius = UDim.new(1, 0)
local SVCursorStroke = Instance.new("UIStroke", SVCursor)
SVCursorStroke.Color = Color3.new(0, 0, 0)
SVCursorStroke.Thickness = 1.5

-- Vertical Hue Bar
local HueBar = Instance.new("TextButton")
HueBar.Size = UDim2.new(0, 28, 1, -114)
HueBar.Position = UDim2.new(1, -36, 0, 48)
HueBar.BackgroundColor3 = Color3.new(1, 1, 1)
HueBar.BorderSizePixel = 0
HueBar.Text = ""
HueBar.AutoButtonColor = false
HueBar.Active = true
HueBar.ZIndex = 21
HueBar.Parent = PickerOverlay
Instance.new("UICorner", HueBar).CornerRadius = UDim.new(0, 6)
local HueGrad = Instance.new("UIGradient", HueBar)
HueGrad.Rotation = 90
HueGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
})

local HueCursor = Instance.new("Frame")
HueCursor.Size = UDim2.new(1, 4, 0, 5)
HueCursor.AnchorPoint = Vector2.new(0.5, 0.5)
HueCursor.Position = UDim2.new(0.5, 0, 0, 0)
HueCursor.BackgroundColor3 = Color3.new(1, 1, 1)
HueCursor.BorderSizePixel = 0
HueCursor.ZIndex = 23
HueCursor.Parent = HueBar
Instance.new("UICorner", HueCursor).CornerRadius = UDim.new(1, 0)
local HueCursorStroke = Instance.new("UIStroke", HueCursor)
HueCursorStroke.Color = Color3.new(0, 0, 0)
HueCursorStroke.Thickness = 1

-- Quick Presets + Hex Input Footer
local PresetRow = Instance.new("Frame")
PresetRow.Size = UDim2.new(1, -16, 0, 24)
PresetRow.Position = UDim2.new(0, 8, 1, -58)
PresetRow.BackgroundTransparency = 1
PresetRow.ZIndex = 21
PresetRow.Parent = PickerOverlay

local HexBox = Instance.new("TextBox")
HexBox.Size = UDim2.new(1, -16, 0, 26)
HexBox.Position = UDim2.new(0, 8, 1, -30)
HexBox.BackgroundColor3 = Theme.Surface
HexBox.BorderSizePixel = 0
HexBox.Font = Enum.Font.GothamBold
HexBox.TextSize = 11
HexBox.TextColor3 = Theme.Text
HexBox.PlaceholderText = "#FFFFFF"
HexBox.ClearTextOnFocus = false
HexBox.ZIndex = 21
HexBox.Parent = PickerOverlay
Instance.new("UICorner", HexBox).CornerRadius = UDim.new(0, 6)
local HexStroke = Instance.new("UIStroke", HexBox)
HexStroke.Color = Theme.Border
HexStroke.Thickness = 1

RegisterThemeSync(function()
    PickerOverlay.BackgroundColor3 = Theme.Bg
    PickerHeader.BackgroundColor3 = Theme.Surface
    PickerTitle.TextColor3 = Theme.Text
    PickerPrevStroke.Color = Theme.Border
    PickerDoneBtn.BackgroundColor3 = Theme.Accent
    PickerDoneBtn.TextColor3 = Theme.Bg
    HexBox.BackgroundColor3 = Theme.Surface
    HexBox.TextColor3 = Theme.Text
    HexStroke.Color = Theme.Border
end)

local PickerState = {
    h = 0, s = 1, v = 1,
    onChange = nil,
}

local function ApplyPickerHSV()
    local c = Color3.fromHSV(PickerState.h, PickerState.s, PickerState.v)
    SVPad.BackgroundColor3 = Color3.fromHSV(PickerState.h, 1, 1)
    SVCursor.Position = UDim2.new(PickerState.s, 0, 1 - PickerState.v, 0)
    HueCursor.Position = UDim2.new(0.5, 0, PickerState.h, 0)
    PickerPreview.BackgroundColor3 = c
    if not HexBox:IsFocused() then
        HexBox.Text = ColorToHex(c)
    end
    if PickerState.onChange then
        PickerState.onChange(c)
    end
end

local function SetPickerColor(col)
    local h, s, v = Color3.toHSV(col)
    PickerState.h, PickerState.s, PickerState.v = h, s, v
    ApplyPickerHSV()
end

do
    local presets = {
        Color3.fromRGB(255, 255, 255),
        Color3.fromRGB(15, 15, 18),
        Color3.fromRGB(255, 72, 72),
        Color3.fromRGB(255, 170, 55),
        Color3.fromRGB(255, 230, 75),
        Color3.fromRGB(90, 230, 130),
        Color3.fromRGB(95, 225, 255),
        Color3.fromRGB(95, 140, 255),
        Color3.fromRGB(190, 125, 255),
    }
    local layout = Instance.new("UIListLayout", PresetRow)
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.Padding = UDim.new(0, 4)
    layout.VerticalAlignment = Enum.VerticalAlignment.Center

    for _, pc in ipairs(presets) do
        local sw = Instance.new("TextButton")
        sw.Size = UDim2.new(1 / #presets, -4, 1, 0)
        sw.BackgroundColor3 = pc
        sw.BorderSizePixel = 0
        sw.Text = ""
        sw.AutoButtonColor = false
        sw.ZIndex = 22
        sw.Parent = PresetRow
        Instance.new("UICorner", sw).CornerRadius = UDim.new(0, 4)
        local st = Instance.new("UIStroke", sw)
        st.Color = Theme.Border
        st.Thickness = 1
        BindTap(sw, function()
            SetPickerColor(pc)
        end)
    end
end

do
    local svInput, hueInput = nil, nil
    local function updateSV(pos)
        PickerState.s = math.clamp((pos.X - SVPad.AbsolutePosition.X) / math.max(1, SVPad.AbsoluteSize.X), 0, 1)
        PickerState.v = 1 - math.clamp((pos.Y - SVPad.AbsolutePosition.Y) / math.max(1, SVPad.AbsoluteSize.Y), 0, 1)
        ApplyPickerHSV()
    end
    local function updateHue(pos)
        PickerState.h = math.clamp((pos.Y - HueBar.AbsolutePosition.Y) / math.max(1, HueBar.AbsoluteSize.Y), 0, 1)
        ApplyPickerHSV()
    end

    AddConn(SVPad.InputBegan:Connect(function(input)
        if not svInput and IsPointerDownInput(input) then
            svInput = input
            updateSV(input.Position)
        end
    end))
    AddConn(HueBar.InputBegan:Connect(function(input)
        if not hueInput and IsPointerDownInput(input) then
            hueInput = input
            updateHue(input.Position)
        end
    end))
    AddConn(UserInputService.InputChanged:Connect(function(input)
        if svInput then
            local sameT = (svInput.UserInputType == Enum.UserInputType.Touch and input == svInput)
            local mouseM = (svInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
            if sameT or mouseM then updateSV(input.Position) end
        end
        if hueInput then
            local sameT = (hueInput.UserInputType == Enum.UserInputType.Touch and input == hueInput)
            local mouseM = (hueInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
            if sameT or mouseM then updateHue(input.Position) end
        end
    end))
    AddConn(UserInputService.InputEnded:Connect(function(input)
        if svInput and (input == svInput or (svInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then svInput = nil end
        if hueInput and (input == hueInput or (hueInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then hueInput = nil end
    end))
    AddConn(HexBox.FocusLost:Connect(function()
        local parsed = HexToColor(HexBox.Text)
        if parsed then
            SetPickerColor(parsed)
        else
            HexBox.Text = ColorToHex(Color3.fromHSV(PickerState.h, PickerState.s, PickerState.v))
        end
    end))
end

return function(title, getColor, setColor, onUpdate)
    PickerTitle.Text = string.upper(title)
    PickerState.onChange = function(c)
        setColor(c)
        if onUpdate then onUpdate(c) end
    end
    SetPickerColor(getColor())
    PickerOverlay.Visible = true
end
end)()

local function AddColorRow(parent, label, getColor, setColor, afterChange)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -4, 0, ROW_H)
    row.BackgroundColor3 = Theme.Surface
    row.BorderSizePixel = 0
    row.Active = false
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -76, 1, 0)
    lbl.Position = UDim2.fromOffset(12, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.TextColor3 = Theme.Text
    lbl.Text = label
    lbl.Parent = row

    local swatch = Instance.new("TextButton")
    swatch.Size = IsMobile and UDim2.fromOffset(54, 24) or UDim2.fromOffset(46, 22)
    swatch.Position = IsMobile and UDim2.new(1, -64, 0.5, -12) or UDim2.new(1, -56, 0.5, -11)
    swatch.BackgroundColor3 = getColor()
    swatch.BorderSizePixel = 0
    swatch.Text = ""
    swatch.AutoButtonColor = false
    swatch.Parent = row
    Instance.new("UICorner", swatch).CornerRadius = UDim.new(0, 5)
    local swStroke = Instance.new("UIStroke", swatch)
    swStroke.Color = Theme.Border
    swStroke.Thickness = 1

    local function syncSwatch()
        swatch.BackgroundColor3 = getColor()
    end
    table.insert(ColorSyncCallbacks, syncSwatch)

    RegisterThemeSync(function()
        row.BackgroundColor3 = Theme.Surface
        lbl.TextColor3 = Theme.Text
        swStroke.Color = Theme.Border
    end)

    BindTap(swatch, function()
        OpenColorPicker(label, getColor, function(c)
            setColor(c)
            swatch.BackgroundColor3 = c
            if afterChange then afterChange(c) end
        end)
    end)
end

-- Populate ESP tab
AddToggle(ESPTabPage, "ESP Enabled", function() return Config.ESP.Enabled end, function(v) Config.ESP.Enabled = v end)
AddToggle(ESPTabPage, "Boxes", function() return Config.ESP.Box end, function(v) Config.ESP.Box = v end)
AddCycle(ESPTabPage, "Box Style", { "Corners", "Full" }, function() return Config.ESP.BoxStyle end, function(v) Config.ESP.BoxStyle = v end)
AddToggle(ESPTabPage, "Box Fill", function() return Config.ESP.BoxFill end, function(v) Config.ESP.BoxFill = v end)
AddToggle(ESPTabPage, "Skeletons", function() return Config.ESP.Skeleton end, function(v) Config.ESP.Skeleton = v end)
AddSlider(ESPTabPage, "Skeleton Min Height (px)", 12, 80, 2, function() return Config.ESP.SkeletonMinHeight end, function(v) Config.ESP.SkeletonMinHeight = v end)
AddToggle(ESPTabPage, "Head Dot", function() return Config.ESP.HeadDot end, function(v) Config.ESP.HeadDot = v end)
AddToggle(ESPTabPage, "Names & Status", function() return Config.ESP.Name end, function(v) Config.ESP.Name = v end)
AddToggle(ESPTabPage, "Distance (m)", function() return Config.ESP.Distance end, function(v) Config.ESP.Distance = v end)
AddToggle(ESPTabPage, "Held Weapon", function() return Config.ESP.Weapon end, function(v) Config.ESP.Weapon = v end)
AddToggle(ESPTabPage, "HP Bar", function() return Config.ESP.HealthBar end, function(v) Config.ESP.HealthBar = v end)
AddToggle(ESPTabPage, "Show Bots (Scientists)", function() return Config.ESP.ShowBots end, function(v) Config.ESP.ShowBots = v end)
AddToggle(ESPTabPage, "Show Sleepers", function() return Config.ESP.ShowSleepers end, function(v) Config.ESP.ShowSleepers = v end)
AddToggle(ESPTabPage, "Show Teammates", function() return Config.ESP.ShowTeammates end, function(v) Config.ESP.ShowTeammates = v end)
AddToggle(ESPTabPage, "Player Counter", function() return Config.ESP.PlayerCounter end, function(v)
    Config.ESP.PlayerCounter = v
    CounterPill.Visible = v
end)
AddSlider(ESPTabPage, "Max Distance (studs)", 200, 2500, 50, function() return Config.ESP.MaxDistance end, function(v) Config.ESP.MaxDistance = v end)

-- Populate Aimbot tab
AddToggle(AimTabPage, "Silent Aim", function() return Config.Aimbot.SilentAim end, function(v) Config.Aimbot.SilentAim = v end)
AddCycle(AimTabPage, "Silent Method", { "Hook+View", "ViewSpoof", "Hook" }, function() return Config.Aimbot.SilentMethod end, function(v) Config.Aimbot.SilentMethod = v end)
AddToggle(AimTabPage, "Silent Snapline", function() return Config.Aimbot.SilentSnapline end, function(v) Config.Aimbot.SilentSnapline = v end)
AddSlider(AimTabPage, "Silent Hit Chance (%)", 10, 100, 5, function() return Config.Aimbot.SilentHitChance end, function(v) Config.Aimbot.SilentHitChance = v end)
AddToggle(AimTabPage, "Aimbot Enabled", function() return Config.Aimbot.Enabled end, function(v)
    Config.Aimbot.Enabled = v
    SyncAimFloatVisibility()
end)
AddCycle(AimTabPage, "Aim Trigger", { "Button", "ADS", "Always" }, function() return Config.Aimbot.TriggerMode end, function(v)
    Config.Aimbot.TriggerMode = v
    AimButtonHeld = false
    AimButtonToggled = false
    SyncAimFloatVisibility()
end)
AddCycle(AimTabPage, "Aim Button Mode", { "Hold", "Toggle" }, function() return Config.Aimbot.ButtonMode end, function(v)
    Config.Aimbot.ButtonMode = v
    AimButtonHeld = false
    AimButtonToggled = false
end)
AddCycle(AimTabPage, "Target Bone", { "Head", "UpperTorso", "Closest", "LowerTorso" }, function() return Config.Aimbot.TargetPart end, function(v) Config.Aimbot.TargetPart = v end)
AddToggle(AimTabPage, "Target Players", function() return Config.Aimbot.TargetPlayers end, function(v) Config.Aimbot.TargetPlayers = v end)
AddToggle(AimTabPage, "Target Bots", function() return Config.Aimbot.TargetBots end, function(v) Config.Aimbot.TargetBots = v end)
AddToggle(AimTabPage, "Target Sleepers", function() return Config.Aimbot.TargetSleepers end, function(v) Config.Aimbot.TargetSleepers = v end)
AddToggle(AimTabPage, "Show FOV Circle", function() return Config.Aimbot.ShowFOV end, function(v) Config.Aimbot.ShowFOV = v end)
AddToggle(AimTabPage, "Full Screen FOV", function() return Config.Aimbot.FullScreenFOV end, function(v) Config.Aimbot.FullScreenFOV = v end)
AddSlider(AimTabPage, "FOV Radius (px)", 30, 1200, 10, function() return Config.Aimbot.FOV end, function(v) Config.Aimbot.FOV = v end)
AddToggle(AimTabPage, "Trigger Bot", function() return Config.Aimbot.TriggerBot end, function(v) Config.Aimbot.TriggerBot = v end)
AddSlider(AimTabPage, "Trigger Delay (ms)", 0, 250, 5, function() return Config.Aimbot.TriggerDelayMs end, function(v) Config.Aimbot.TriggerDelayMs = v end)
AddSlider(AimTabPage, "Smoothness (1=snap)", 1, 16, 0.5, function() return Config.Aimbot.Smoothness end, function(v) Config.Aimbot.Smoothness = v end)
AddSlider(AimTabPage, "Max Turn (deg/s)", 200, 1500, 25, function() return Config.Aimbot.MaxDegPerSec end, function(v) Config.Aimbot.MaxDegPerSec = v end)
AddToggle(AimTabPage, "Visibility Check", function() return Config.Aimbot.VisibilityCheck end, function(v) Config.Aimbot.VisibilityCheck = v end)
AddToggle(AimTabPage, "Team Check", function() return Config.Aimbot.TeamCheck end, function(v) Config.Aimbot.TeamCheck = v end)
AddToggle(AimTabPage, "Ignore Downed", function() return Config.Aimbot.IgnoreDowned end, function(v) Config.Aimbot.IgnoreDowned = v end)
AddToggle(AimTabPage, "Ballistic Prediction", function() return Config.Aimbot.Prediction end, function(v) Config.Aimbot.Prediction = v end)
AddToggle(AimTabPage, "Bullet Drop Comp", function() return Config.Aimbot.GravityComp end, function(v) Config.Aimbot.GravityComp = v end)
AddToggle(AimTabPage, "Sticky Target", function() return Config.Aimbot.StickyTarget end, function(v) Config.Aimbot.StickyTarget = v end)

-- Populate Misc tab (Bullet Tracers + Combat/Visuals + Movement + Mobile HUD)
AddSectionHeader(MiscTabPage, "Bullet Tracers")
AddToggle(MiscTabPage, "Bullet Tracers", function() return Config.Tracers.Enabled end, function(v)
    Config.Tracers.Enabled = v
    if not v then Tracers.Clear() end
end)
AddToggle(MiscTabPage, "Own Tracers", function() return Config.Tracers.OwnTracers end, function(v) Config.Tracers.OwnTracers = v end)
AddToggle(MiscTabPage, "Enemy Tracers", function() return Config.Tracers.EnemyTracers end, function(v) Config.Tracers.EnemyTracers = v end)
AddToggle(MiscTabPage, "Bow / Arrow Tracers", function() return Config.Tracers.BowTracers end, function(v) Config.Tracers.BowTracers = v end)
AddToggle(MiscTabPage, "Highlight Hit Target", function() return Config.Tracers.HighlightHits end, function(v) Config.Tracers.HighlightHits = v end)
AddToggle(MiscTabPage, "Impact Marker", function() return Config.Tracers.ShowImpact end, function(v) Config.Tracers.ShowImpact = v end)
AddCycle(MiscTabPage, "Tracer Style", { "3D Beam", "2D Line" }, function() return Config.Tracers.Style end, function(v)
    Config.Tracers.Style = v
    Tracers.Clear()
end)
AddSlider(MiscTabPage, "Tracer Lifetime (s)", 0.2, 3.0, 0.05, function() return Config.Tracers.Lifetime end, function(v) Config.Tracers.Lifetime = v end)
AddSlider(MiscTabPage, "Tracer Width", 0.05, 0.50, 0.05, function() return Config.Tracers.Width end, function(v) Config.Tracers.Width = v end)

AddSectionHeader(MiscTabPage, "HUD & Mobile")
AddToggle(MiscTabPage, "Lock HUD Buttons", function() return Config.UI.LockHUD end, function(v) Config.UI.LockHUD = v end)
AddActionBtn(MiscTabPage, "Reset HUD Positions", function()
    LayoutUI(true)
end)

AddSectionHeader(MiscTabPage, "Combat & Visuals")
AddToggle(MiscTabPage, "No Recoil", function() return Config.Misc.NoRecoil end, function(v)
    Config.Misc.NoRecoil = v
    ApplyAllWeapons()
end)
AddToggle(MiscTabPage, "No Spread", function() return Config.Misc.NoSpread end, function(v)
    Config.Misc.NoSpread = v
    ApplyAllWeapons()
end)
AddToggle(MiscTabPage, "3rd Person", function() return Config.Misc.ThirdPerson end, function(v)
    Config.Misc.ThirdPerson = v
    StepThirdPerson()
end)
AddSlider(MiscTabPage, "3rd Person Dist", 4, 24, 1, function() return Config.Misc.ThirdPersonDist end, function(v)
    Config.Misc.ThirdPersonDist = v
    if Config.Misc.ThirdPerson then
        StepThirdPerson()
    end
end)
AddToggle(MiscTabPage, "Fullbright", function() return Config.Misc.Fullbright end, function(v)
    Config.Misc.Fullbright = v
    StepFullbright()
end)
AddToggle(MiscTabPage, "Anti-Aim", function() return Config.Misc.AntiAim end, function(v)
    Config.Misc.AntiAim = v
    if not v then
        StepAntiAim(0)
    end
end)
AddCycle(MiscTabPage, "AA Mode", { "Spin", "Jitter", "Backwards", "Random" }, function() return Config.Misc.AntiAimMode end, function(v) Config.Misc.AntiAimMode = v end)
AddSlider(MiscTabPage, "AA Spin Speed", 5, 45, 1, function() return Config.Misc.AntiAimSpeed end, function(v) Config.Misc.AntiAimSpeed = v end)
AddCycle(MiscTabPage, "AA Pitch", { "Down", "Up", "Jitter", "Off" }, function() return Config.Misc.AntiAimPitch end, function(v) Config.Misc.AntiAimPitch = v end)
AddToggle(MiscTabPage, "Potato Graphics (FPS)", function() return Config.Misc.PotatoGraphics end, function(v)
    Config.Misc.PotatoGraphics = v
    ApplyPotatoGraphics(v)
end)

AddSectionHeader(MiscTabPage, "Movement")
AddToggle(MiscTabPage, "No Jump Cooldown", function() return Config.Misc.NoJumpCooldown end, function(v)
    Config.Misc.NoJumpCooldown = v
    StepNoJumpCooldown()
end)
AddToggle(MiscTabPage, "Speed Boost", function() return Config.Misc.SpeedBoost end, function(v)
    Config.Misc.SpeedBoost = v
    if not v then StepSpeedBoost() end
end)
AddSlider(MiscTabPage, "Speed Value", 16, 30, 0.5, function() return Config.Misc.SpeedValue end, function(v) Config.Misc.SpeedValue = v end)
AddToggle(MiscTabPage, "Long Jump", function() return Config.Misc.LongJump end, function(v) Config.Misc.LongJump = v end)
AddSlider(MiscTabPage, "Long Jump Boost", 20, 42, 1, function() return Config.Misc.LongJumpBoost end, function(v) Config.Misc.LongJumpBoost = v end)
AddSlider(MiscTabPage, "Long Jump Height", 42, 68, 1, function() return Config.Misc.LongJumpHeight end, function(v) Config.Misc.LongJumpHeight = v end)
AddToggle(MiscTabPage, "Noclip", function() return Config.Misc.Noclip end, function(v)
    Config.Misc.Noclip = v
    if not v then RestoreNoclip() end
end)
AddToggle(MiscTabPage, "Spider (Wall Climb)", function() return Config.Misc.Spider end, function(v) Config.Misc.Spider = v end)
AddSlider(MiscTabPage, "Spider Speed", 12, 30, 1, function() return Config.Misc.SpiderSpeed end, function(v) Config.Misc.SpiderSpeed = v end)
AddToggle(MiscTabPage, "Invisibility", function() return Config.Misc.Invisibility end, function(v)
    Config.Misc.Invisibility = v
    if not v then RestoreInvis() end
end)
AddCycle(MiscTabPage, "Invis Mode", { "FE Sink", "Local" }, function() return Config.Misc.InvisMode end, function(v)
    Config.Misc.InvisMode = v
    if Config.Misc.Invisibility then
        RestoreInvis()
        Config.Misc.Invisibility = true
    end
end)
AddSlider(MiscTabPage, "Invis Sink Depth", 4, 24, 1, function() return Config.Misc.InvisSinkDepth end, function(v) Config.Misc.InvisSinkDepth = v end)

-- Populate Colors tab (Full customization for everything)
AddActionBtn(ColorsTabPage, "Reset All Colors", function()
    for k, v in pairs(DefaultColors.ESP) do Config.ESP.Colors[k] = v end
    for k, v in pairs(DefaultColors.Aimbot) do Config.Aimbot[k] = v end
    for k, v in pairs(DefaultColors.Tracers) do Config.Tracers[k] = v end
    for k, v in pairs(DefaultTheme) do Theme[k] = v end
    RefreshTheme()
    for _, fn in ipairs(ColorSyncCallbacks) do
        pcall(fn)
    end
end)

AddSectionHeader(ColorsTabPage, "Bullet Tracers")
AddColorRow(ColorsTabPage, "Own Tracer", function() return Config.Tracers.OwnColor end, function(v) Config.Tracers.OwnColor = v end)
AddColorRow(ColorsTabPage, "Hit Tracer", function() return Config.Tracers.HitColor end, function(v) Config.Tracers.HitColor = v end)
AddColorRow(ColorsTabPage, "Enemy Tracer", function() return Config.Tracers.EnemyColor end, function(v) Config.Tracers.EnemyColor = v end)

AddSectionHeader(ColorsTabPage, "Aimbot & FOV")
AddColorRow(ColorsTabPage, "FOV Circle", function() return Config.Aimbot.FOVColor end, function(v) Config.Aimbot.FOVColor = v end)
AddColorRow(ColorsTabPage, "Silent Snapline", function() return Config.Aimbot.SnaplineColor end, function(v) Config.Aimbot.SnaplineColor = v end)
AddColorRow(ColorsTabPage, "Aim Lock Ring", function() return Config.Aimbot.LockColor end, function(v) Config.Aimbot.LockColor = v end)

AddSectionHeader(ColorsTabPage, "ESP Players")
AddColorRow(ColorsTabPage, "Enemy Box", function() return Config.ESP.Colors.Enemy end, function(v) Config.ESP.Colors.Enemy = v end)
AddColorRow(ColorsTabPage, "Enemy Visible", function() return Config.ESP.Colors.EnemyVisible end, function(v) Config.ESP.Colors.EnemyVisible = v end)
AddColorRow(ColorsTabPage, "Teammate", function() return Config.ESP.Colors.Teammate end, function(v) Config.ESP.Colors.Teammate = v end)
AddColorRow(ColorsTabPage, "Downed", function() return Config.ESP.Colors.Downed end, function(v) Config.ESP.Colors.Downed = v end)
AddColorRow(ColorsTabPage, "Skeleton (Player)", function() return Config.ESP.Colors.Skeleton end, function(v) Config.ESP.Colors.Skeleton = v end)
AddColorRow(ColorsTabPage, "Skeleton (Downed)", function() return Config.ESP.Colors.SkeletonDowned end, function(v) Config.ESP.Colors.SkeletonDowned = v end)

AddSectionHeader(ColorsTabPage, "ESP Bots & Sleepers")
AddColorRow(ColorsTabPage, "Bot", function() return Config.ESP.Colors.Bot end, function(v) Config.ESP.Colors.Bot = v end)
AddColorRow(ColorsTabPage, "Bot Visible", function() return Config.ESP.Colors.BotVisible end, function(v) Config.ESP.Colors.BotVisible = v end)
AddColorRow(ColorsTabPage, "Skeleton (Bot)", function() return Config.ESP.Colors.SkeletonBot end, function(v) Config.ESP.Colors.SkeletonBot = v end)
AddColorRow(ColorsTabPage, "Sleeper", function() return Config.ESP.Colors.Sleeper end, function(v) Config.ESP.Colors.Sleeper = v end)
AddColorRow(ColorsTabPage, "Skeleton (Sleeper)", function() return Config.ESP.Colors.SkeletonSleeper end, function(v) Config.ESP.Colors.SkeletonSleeper = v end)

AddSectionHeader(ColorsTabPage, "ESP Text & Health")
AddColorRow(ColorsTabPage, "Name Text", function() return Config.ESP.Colors.Text end, function(v) Config.ESP.Colors.Text = v end)
AddColorRow(ColorsTabPage, "Distance & Weapon", function() return Config.ESP.Colors.SubText end, function(v) Config.ESP.Colors.SubText = v end)
AddColorRow(ColorsTabPage, "ESP Outline", function() return Config.ESP.Colors.Outline end, function(v) Config.ESP.Colors.Outline = v end)
AddColorRow(ColorsTabPage, "HP Bar Full", function() return Config.ESP.Colors.HPFull end, function(v) Config.ESP.Colors.HPFull = v end)
AddColorRow(ColorsTabPage, "HP Bar Low", function() return Config.ESP.Colors.HPLow end, function(v) Config.ESP.Colors.HPLow = v end)

AddSectionHeader(ColorsTabPage, "UI Theme")
AddColorRow(ColorsTabPage, "UI Accent", function() return Theme.Accent end, function(v) Theme.Accent = v end, RefreshTheme)
AddColorRow(ColorsTabPage, "UI Background", function() return Theme.Bg end, function(v) Theme.Bg = v end, RefreshTheme)
AddColorRow(ColorsTabPage, "UI Surface", function() return Theme.Surface end, function(v) Theme.Surface = v end, RefreshTheme)
AddColorRow(ColorsTabPage, "UI Border", function() return Theme.Border end, function(v) Theme.Border = v end, RefreshTheme)
AddColorRow(ColorsTabPage, "UI Text", function() return Theme.Text end, function(v) Theme.Text = v end, RefreshTheme)
return UI
end)()

-- ============================================================================
-- LIFECYCLE & RENDER STEP
-- ============================================================================
local function EnsurePlayerESP(player)
    if player ~= LocalPlayer and not ESPPool[player] then
        ESPPool[player] = CreateESPEntry()
    end
end

local function EnsureEntityESP(model, kind)
    if model and model:IsA("Model") and not EntityPool[model] then
        EntityPool[model] = { entry = CreateESPEntry(), kind = kind }
    end
end

local function RemoveEntityESP(model)
    local info = EntityPool[model]
    if info then
        DestroyESPEntry(info.entry)
        EntityPool[model] = nil
    end
    VelocityCache[model] = nil
    VisibilityCache[model] = nil
    if LockedTarget == model then
        LockedTarget = nil
    end
end

local function BindFolder(folder, kind)
    for _, child in ipairs(folder:GetChildren()) do
        EnsureEntityESP(child, kind)
    end
    AddConn(folder.ChildAdded:Connect(function(child)
        EnsureEntityESP(child, kind)
    end))
    AddConn(folder.ChildRemoved:Connect(function(child)
        RemoveEntityESP(child)
    end))
end

local function WatchEntityFolder(folderName, kind)
    local existing = Workspace:FindFirstChild(folderName)
    if existing then
        BindFolder(existing, kind)
    end
    AddConn(Workspace.ChildAdded:Connect(function(child)
        if child.Name == folderName then
            BindFolder(child, kind)
        end
    end))
end

for _, p in ipairs(Players:GetPlayers()) do
    EnsurePlayerESP(p)
end

AddConn(Players.PlayerAdded:Connect(EnsurePlayerESP))
AddConn(Players.PlayerRemoving:Connect(function(player)
    local entry = ESPPool[player]
    if entry then
        DestroyESPEntry(entry)
        ESPPool[player] = nil
    end
    if LockedTarget == player then
        LockedTarget = nil
    end
end))

WatchEntityFolder("Scientists", "Bot")
WatchEntityFolder("Sleepers", "Sleeper")

RefreshTeammates()
AddConn(LocalPlayer:GetAttributeChangedSignal("TeamMates"):Connect(RefreshTeammates))

AddConn(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = Workspace.CurrentCamera
    UI.BindViewportListener(Camera)
    UI.LayoutUI(false)
end))

AddConn(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Config.UI.ToggleKey or input.KeyCode == Config.UI.AltToggleKey then
        Config.UI.Open = not Config.UI.Open
        UI.Panel.Visible = Config.UI.Open
        if Config.UI.Open then
            UI.ClampToSafeBounds(UI.Panel)
        end
    end
end))

InstallViewSpoof()
InstallSilentHook()
BindBowFlightListener()
Tracers.BindEnemyListeners()
InstallTriggerBotHook()

WatchWeaponContainer(LocalPlayer:FindFirstChildOfClass("Backpack"))
if LocalPlayer.Character then
    WatchWeaponContainer(LocalPlayer.Character)
    BindLongJump(LocalPlayer.Character)
end
AddConn(LocalPlayer.CharacterAdded:Connect(function(char)
    InvisSunk = false
    InvisSavedCF = nil
    SpeedSprintForced = false
    RestoreNoclip()
    WatchWeaponContainer(char)
    BindLongJump(char)
    task.defer(function()
        local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
        if bp then WatchWeaponContainer(bp) end
        ApplyAllWeapons()
    end)
end))

-- Bind at Last - 1 so CameraModule & SmoothLookPost run first and AimWatchLook runs after
local STEP_NAME = "OcelHubRenderStep"
local POST_BODY_NAME = "OcelHubPostBody"
local PRE_INVIS_NAME = "OcelHubPreInvis"
local LastCounterAt = 0

local function UpdatePlayerCounter()
    UI.CounterPill.Visible = Config.ESP.PlayerCounter
    if not Config.ESP.PlayerCounter or not Camera then return end
    local now = os.clock()
    if now - LastCounterAt < 0.2 then return end
    LastCounterAt = now

    local totalPlayers = math.max(0, #Players:GetPlayers() - 1)
    local nearEnemies = 0
    local nearBots = 0
    local camPos = Camera.CFrame.Position

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and not IsTeammate(p) then
            local c = p.Character
            if c then
                local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Head")
                local hp, _, hasHp = GetModelHealth(c, false)
                if r and hasHp and hp > 0 and c:GetAttribute("Dead") ~= true then
                    if (r.Position - camPos).Magnitude <= Config.ESP.MaxDistance then
                        nearEnemies = nearEnemies + 1
                    end
                end
            end
        end
    end

    for model, info in pairs(EntityPool) do
        if info.kind == "Bot" and model.Parent then
            local r = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
            local hp, _, hasHp = GetModelHealth(model, false)
            if r and hasHp and hp > 0 and model:GetAttribute("Dead") ~= true then
                if (r.Position - camPos).Magnitude <= Config.ESP.MaxDistance then
                    nearBots = nearBots + 1
                end
            end
        end
    end

    UI.CounterPill.Text = string.format("PLAYERS: %d · NEAR: %d · BOTS: %d", totalPlayers, nearEnemies, nearBots)
end

RunService:BindToRenderStep(STEP_NAME, Enum.RenderPriority.Last.Value - 1, function(dt)
    Camera = Workspace.CurrentCamera
    if not Camera then return end

    -- Run Aimbot first so ESP projects using the final Camera.CFrame of this frame
    StepAimbot(dt)

    for player, entry in pairs(ESPPool) do
        if player.Parent == Players then
            UpdatePlayerESP(player, entry)
        else
            HideESPEntry(entry)
        end
    end

    for model, info in pairs(EntityPool) do
        if model.Parent then
            UpdateEntityESP(model, info)
        else
            RemoveEntityESP(model)
        end
    end

    Tracers.Step()
    StepTriggerBot()
    StepFullbright()
    StepThirdPerson()
    StepAntiAim(dt)
    StepSpeedBoost()
    StepNoJumpCooldown()
    UpdatePlayerCounter()

    if UI.AimFloatBtn.Visible then
        local active = IsAimActive()
        UI.AimFloatBtn.BackgroundColor3 = active and UI.Theme.Accent or UI.Theme.Bg
        UI.AimFloatBtn.TextColor3 = active and UI.Theme.Bg or UI.Theme.Accent
        UI.AimFloatStroke.Color = AimHasLock and Config.Aimbot.LockColor or (active and UI.Theme.Accent or UI.Theme.Border)
    end
end)

RunService:BindToRenderStep(PRE_INVIS_NAME, Enum.RenderPriority.First.Value, StepInvisPre)

AddConn(RunService.Heartbeat:Connect(StepInvisPost))

AddConn(RunService.Stepped:Connect(function()
    StepInvisPre()
    StepSpeedBoost()
    StepNoclip()
    StepSpider()
    if Config.Misc.AntiAim and Config.Misc.AntiAimPitch ~= "Off" and LocalPlayer.Character then
        ApplyAntiAimPose(LocalPlayer.Character)
    end
end))

-- Runs after MovementClient's FirstPersonBody (Last.Value) so 3rd person character & head tilt stay applied
RunService:BindToRenderStep(POST_BODY_NAME, Enum.RenderPriority.Last.Value + 1, function()
    local char = LocalPlayer.Character
    if not char then return end
    if Config.Misc.AntiAim and Config.Misc.AntiAimPitch ~= "Off" then
        ApplyAntiAimPose(char)
    end
    local invis = Config.Misc.Invisibility
    if not invis and not Config.Misc.ThirdPerson then return end
    local targetTransp = invis and (Config.Misc.InvisMode == "Local" and 1 or 0.55) or 0
    for _, inst in ipairs(char:GetDescendants()) do
        if inst:IsA("BasePart") and inst.Name ~= "HumanoidRootPart" then
            if inst.LocalTransparencyModifier ~= targetTransp then
                inst.LocalTransparencyModifier = targetTransp
            end
        elseif invis and Config.Misc.InvisMode == "Local" and inst:IsA("Decal") then
            if inst.Transparency ~= 1 then
                inst.Transparency = 1
            end
        end
    end
end)

local function Unload()
    local sharedRegistry = getgenv and getgenv() or _G
    if sharedRegistry._OcelSilentHook then
        sharedRegistry._OcelSilentHook.enabled = false
    end
    if sharedRegistry._OcelOrigHeldView ~= nil then
        local orig = sharedRegistry._OcelOrigHeldView
        GameShared.HeldViewCFrame = (type(orig) == "function") and orig or nil
        sharedRegistry._OcelOrigHeldView = nil
    end

    RestoreAllMisc()
    pcall(function() RunService:UnbindFromRenderStep(PRE_INVIS_NAME) end)
    pcall(function() RunService:UnbindFromRenderStep(STEP_NAME) end)
    pcall(function() RunService:UnbindFromRenderStep(POST_BODY_NAME) end)
    for _, conn in ipairs(Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(Connections)

    for _, entry in pairs(ESPPool) do
        DestroyESPEntry(entry)
    end
    table.clear(ESPPool)

    for _, info in pairs(EntityPool) do
        DestroyESPEntry(info.entry)
    end
    table.clear(EntityPool)
    table.clear(VelocityCache)
    table.clear(VisibilityCache)

    Tracers.Clear()
    pcall(function() if Tracers.Folder then Tracers.Folder:Destroy() end end)

    pcall(function() GuiRoot:Destroy() end)

    if getgenv and getgenv()._OcelHubUnload == Unload then
        getgenv()._OcelHubUnload = nil
    end
end

if getgenv then
    getgenv()._OcelHubUnload = Unload
end
UI.BindTap(UI.UnloadBtn, Unload)
