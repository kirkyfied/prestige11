--// Prestige — Da Hood Edition v2
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Stats = game:GetService("Stats")
local VirtualUser = game:GetService("VirtualUser")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local lp = Players.LocalPlayer
local camera = workspace.CurrentCamera
local rng = Random.new()

local conns = {}
local function bind(signal, fn)
	local c = signal:Connect(fn)
	table.insert(conns, c)
	return c
end
bind(workspace:GetPropertyChangedSignal("CurrentCamera"), function() camera = workspace.CurrentCamera end)

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local WHITE = rgb(255, 255, 255)

-- Da Hood remotes (copies use these names)
local MainEvent, MainEvent2
do
	local ok, ev = pcall(function() return ReplicatedStorage:WaitForChild("MainEvent", 5) end)
	MainEvent = ok and ev or nil
	local ok2, ev2 = pcall(function() return ReplicatedStorage:WaitForChild("MainEvent2", 3) end)
	MainEvent2 = ok2 and ev2 or nil
end

-- jitter helper for anti-detection
local function jitter(base, spread)
	return base + (rng:NextNumber(-spread, spread))
end

------------------------------------------------------------------
-- Config
------------------------------------------------------------------
local Config = {
	-- Lock Aim (camera/mouse)
	LockAimbot = false, LockKey = Enum.KeyCode.Q, LockBindMode = "Toggle", LockSticky = true,
	LockAimType = "Camera", LockTeamCheck = false, LockVisibleCheck = false, LockHealthCheck = true,
	LockOnlyTargeted = false, LockPreferPrioritized = true, LockHitPart = "Head",
	LockSmoothness = 0, LockPrediction = false, LockPredictionAmount = 0.12, LockYOffset = -0.6, LockDistance = 10000,
	LockShowFOV = true, LockFOVRadius = 120, LockFOVThickness = 1,
	LockFOVIdleColor = rgb(255, 0, 0), LockFOVTargetColor = rgb(0, 255, 0),

	-- Silent Aim
	SilentAim = false, SilentKey = Enum.KeyCode.E, SilentBindMode = "Toggle",
	SilentTeamCheck = false, SilentVisibleCheck = false, SilentHealthCheck = true,
	SilentOnlyTargeted = false, SilentPreferPrioritized = true, SilentHitPart = "Head",
	SilentDistance = 10000, SilentAutoFire = true,
	SilentShowFOV = true, SilentFOVRadius = 100, SilentFOVThickness = 1,
	SilentFOVIdleColor = rgb(255, 100, 255), SilentFOVTargetColor = rgb(0, 255, 255),
	SilentUseMouseClosest = true,

	-- Triggerbot
	TriggerBot = false, TriggerKey = Enum.KeyCode.T, TriggerMode = "Hold",
	TriggerDelay = 0, TriggerInterval = 60, TriggerHitbox = 1.0, TriggerPart = "Any",
	TriggerVisible = true, TriggerTeam = false, TriggerOnlyTargeted = false,
	TriggerDistance = 1000, TriggerNeedTool = true,

	-- Rapid fire
	RapidFire = false, FireRate = 20, RapidFireBurst = false,
	BurstCount = 3, BurstInterval = 30,

	-- Autoclicker
	AutoClicker = false, AutoClickKey = Enum.KeyCode.R, AutoClickBindMode = "Toggle",
	AutoClickCPS = 100, AutoClickJitter = 0.2,

	-- Wallbang
	Wallbang = false, WallbangAimbot = true, WallbangTrigger = true,

	-- Hitbox expander
	HitboxExpander = false, HitboxSize = 20, HitboxPart = "HumanoidRootPart",
	HitboxTeam = false, HitboxVisibleOnly = false, HitboxTransparency = 0.5,

	-- Desync
	Desync = false, DesyncKey = Enum.KeyCode.X, DesyncMode = "Freeze",

	-- ESP
	ESP = true, ESPKey = Enum.KeyCode.Z, ESPMode = "All", ESPDistance = 2000, TeamColors = false,
	Box = true, BoxStyle = "Full", BoxThickness = 1, BoxColor = WHITE,
	NameESP = true, NameMode = "Display", NameColor = WHITE,
	DistanceESP = true, ToolESP = false, TextColor = rgb(200, 200, 200), TextSize = 13, TextFont = "Plex",
	HealthESP = true, HealthText = true, HealthPos = "Left",
	HealthFullColor = rgb(0, 255, 0), HealthLowColor = rgb(255, 0, 0),
	HeadDot = false, HeadDotColor = rgb(255, 60, 60),
	Highlight = true, HighlightFill = WHITE, HighlightOutline = WHITE, HighlightFillT = 0.6,
	Tracers = false, TracerMode = "Highlighted", TracerOrigin = "Bottom", TracerColor = WHITE, TracerThickness = 1.5,
	Crosshair = false, CrosshairSize = 8, CrosshairGap = 4, CrosshairColor = WHITE, CrosshairDot = true,
	Radar = false, RadarSize = 150, RadarRange = 250, RadarColor = rgb(255, 60, 60),

	-- World
	NoFog = false, Fullbright = false, TimeLock = false, TimeValue = 14, NoShadows = false,
	CamFOVOn = false, CamFOV = 90,

	-- Character
	Speedwalk = false, Speed = 30, SpeedMode = "CFrame",
	JumpOn = false, JumpPower = 100, InfJump = false, Noclip = false,
	Fly = false, FlySpeed = 60, GravityOn = false, Gravity = 100, ClickTP = false,

	-- Misc
	StatsHUD = false, KeybindHUD = false, AntiAFK = true, FPSCap = false, FPSValue = 144,

	-- Settings
	MenuKey = Enum.KeyCode.RightShift,
	MenuBlur = true, BlurMode = "While Open", BlurSize = 14, BlurFade = 0.4,
	OpenAnim = true, MenuOpacity = 96, MenuScale = 100,
	Snow = true, SnowAmount = 45, SnowSpeed = 1,
	ScreenSnow = false, ScreenSnowAmount = 80, ScreenSnowSpeed = 1,
	Notify = true,
}

local BIND_KEYS = { "LockKey", "SilentKey", "ESPKey", "SpeedKey", "TriggerKey", "FlyKey", "NoclipKey", "MenuKey", "DesyncKey", "AutoClickKey" }
local Defaults = {}
for k, v in pairs(Config) do Defaults[k] = v end

local SWATCHES = {
	rgb(255, 255, 255), rgb(255, 60, 60), rgb(60, 255, 100), rgb(70, 140, 255), rgb(255, 220, 60),
	rgb(170, 100, 255), rgb(255, 150, 50), rgb(60, 230, 255), rgb(255, 100, 200), rgb(0, 0, 0),
}
local DRAW_FONTS = { UI = 0, System = 1, Plex = 2, Monospace = 3 }
local GUI_FONTS = {
	UI = Enum.Font.Gotham, System = Enum.Font.SourceSans,
	Plex = Enum.Font.Code, Monospace = Enum.Font.RobotoMono,
}

local hasDrawing do
	local ok, d = pcall(function() return Drawing.new end)
	hasDrawing = ok and d ~= nil
end
if not hasDrawing then
	Config.NameESP, Config.HealthESP, Config.Tracers, Config.Box = false, false, false, false
	Config.DistanceESP, Config.HeadDot, Config.Crosshair = false, false, false
end
local fsOk = (writefile and readfile and isfile and isfolder and makefolder and listfiles) and true or false

local function notify(title, msg)
	if not Config.Notify then return end
	pcall(function()
		StarterGui:SetCore("SendNotification", { Title = title, Text = msg, Duration = 2 })
	end)
end

local activeTw = setmetatable({}, { __mode = "k" })
local function tw(inst, t, props, style, dir)
	if activeTw[inst] then activeTw[inst]:Cancel() end
	local tween = TweenService:Create(inst, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	activeTw[inst] = tween
	tween:Play()
	return tween
end

------------------------------------------------------------------
-- State
------------------------------------------------------------------
local highlighted, targeted, whitelist = {}, {}, {}
local lockActive, stickyPlr = false, nil
local silentActive = false
local mouseHeld, lastShot = false, 0
local trigHeld, trigToggled, trigAcquired, lastTrig = false, false, nil, 0
local autoClickActive, autoClickAccum = false, 0
local highlights, espDraw, refreshers = {}, {}, {}
local spectating, selPlr = nil, nil
local menuOpen, currentTab = false, nil
local rebuildPlayers, updatePlayersUI, updatePreview, unload
local hitboxOriginals = {}
local desyncActive, desyncConn, desyncFrozenCF = false, nil, nil
local rapidBurstActive = false

local function refreshAll() for _, f in ipairs(refreshers) do f() end end

local function stopSpectate()
	spectating = nil
	local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
	if hum and camera then camera.CameraSubject = hum end
end
local function startSpectate(plr)
	local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
	if not hum then notify("Prestige", plr.Name .. " has no character right now") return end
	spectating = plr
	camera.CameraSubject = hum
end

------------------------------------------------------------------
-- Da Hood gun helpers
------------------------------------------------------------------
local function getGunHandle()
	local char = lp.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if not tool then return nil, nil end
	local handle = tool:FindFirstChild("Handle")
	return tool, handle
end

local function fireShootGun(hitPos, hitPart)
	local tool, handle = getGunHandle()
	if not handle then return false end
	local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	if not myRoot then return false end
	local fired = false
	if MainEvent then
		pcall(function()
			MainEvent:FireServer("ShootGun", handle, myRoot.Position, hitPos, hitPart, Vector3.new(0, 0, -1))
		end)
		fired = true
	end
	if MainEvent2 then
		pcall(function()
			MainEvent2:FireServer("ShootGun", handle, myRoot.Position, hitPos, hitPart, Vector3.new(0, 0, -1))
		end)
		fired = true
	end
	if not fired then
		-- fallback: direct tool activation
		pcall(function() tool:Activate() end)
	end
	return fired
end

local function fireAtTarget(plr)
	local char = plr and plr.Character
	if not char then return false end
	local head = char:FindFirstChild("Head")
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return false end
	local hitPart = (Config.SilentHitPart == "Head" and head) or root
	local hitPos = hitPart and hitPart.Position or root.Position
	return fireShootGun(hitPos, hitPart)
end

------------------------------------------------------------------
-- Targeting
------------------------------------------------------------------
local function getPart(char, origin, hitPartCfg)
	if not char then return nil end
	local m = hitPartCfg or "Head"
	if m == "Head" then return char:FindFirstChild("Head") end
	if m == "Torso" then return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") end
	origin = origin or (camera.ViewportSize / 2)
	local best, bd = nil, math.huge
	for _, p in ipairs(char:GetChildren()) do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
			local v = camera:WorldToViewportPoint(p.Position)
			if v.Z > 0 then
				local d = (Vector2.new(v.X, v.Y) - origin).Magnitude
				if d < bd then best, bd = p, d end
			end
		end
	end
	return best
end

local function isVisible(part)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { lp.Character }
	local origin = camera.CFrame.Position
	local result = workspace:Raycast(origin, part.Position - origin, params)
	return result == nil or result.Instance:IsDescendantOf(part.Parent)
end

local function getScreenBox(hum, head, root)
	local feet = (hum.RigType == Enum.HumanoidRigType.R15) and (hum.HipHeight + root.Size.Y / 2) or 3
	local t = camera:WorldToViewportPoint(head.Position + Vector3.new(0, head.Size.Y / 2 + 0.1, 0))
	local b = camera:WorldToViewportPoint(root.Position - Vector3.new(0, feet, 0))
	if t.Z <= 0 or b.Z <= 0 then return nil end
	local height = b.Y - t.Y
	if height < 2 or height > camera.ViewportSize.Y * 3 then return nil end
	return t, b, height
end

-- Lock aim scan (origin = screen center)
local function scanLock(origin, radius, onlyPrio)
	local best, bestPart, bestDist = nil, nil, radius
	local camPos = camera.CFrame.Position
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= lp and not whitelist[plr] and plr.Character and (not onlyPrio or targeted[plr])
			and not (Config.LockTeamCheck and plr.Team ~= nil and plr.Team == lp.Team) then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			if hum and (not Config.LockHealthCheck or hum.Health > 0) then
				local part = getPart(plr.Character, origin, Config.LockHitPart)
				if part and (part.Position - camPos).Magnitude <= Config.LockDistance then
					local pos, onScreen = camera:WorldToViewportPoint(part.Position)
					if onScreen then
						local mag = (Vector2.new(pos.X, pos.Y) - origin).Magnitude
						if mag < bestDist and (not Config.LockVisibleCheck or isVisible(part) or Config.Wallbang) then
							best, bestPart, bestDist = plr, part, mag
						end
					end
				end
			end
		end
	end
	return best, bestPart
end

local function pickLockTarget(origin, radius)
	if Config.LockOnlyTargeted then return scanLock(origin, radius, true) end
	if Config.LockPreferPrioritized and next(targeted) then
		local p, part = scanLock(origin, radius, true)
		if p then return p, part end
	end
	return scanLock(origin, radius, false)
end

-- Silent aim scan (origin = mouse cursor or screen center, fov = radius)
local function scanSilent(origin, radius, onlyPrio)
	local best, bestPart, bestDist = nil, nil, math.huge
	local camPos = camera.CFrame.Position
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= lp and not whitelist[plr] and plr.Character and (not onlyPrio or targeted[plr])
			and not (Config.SilentTeamCheck and plr.Team ~= nil and plr.Team == lp.Team) then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			if hum and (not Config.SilentHealthCheck or hum.Health > 0) then
				local part = getPart(plr.Character, origin, Config.SilentHitPart)
				if part and (part.Position - camPos).Magnitude <= Config.SilentDistance then
					local pos, onScreen = camera:WorldToViewportPoint(part.Position)
					if onScreen then
						local mag = (Vector2.new(pos.X, pos.Y) - origin).Magnitude
						if mag <= radius and (not Config.SilentVisibleCheck or isVisible(part) or Config.Wallbang) then
							if mag < bestDist then
								best, bestPart, bestDist = plr, part, mag
							end
						end
					end
				end
			end
		end
	end
	return best, bestPart
end

local function pickSilentTarget()
	local origin
	if Config.SilentUseMouseClosest then
		origin = UIS:GetMouseLocation()
	else
		origin = camera.ViewportSize / 2
	end
	local radius = Config.SilentFOVRadius
	if Config.SilentOnlyTargeted then return scanSilent(origin, radius, true) end
	if Config.SilentPreferPrioritized and next(targeted) then
		local p, part = scanSilent(origin, radius, true)
		if p then return p, part end
	end
	return scanSilent(origin, radius, false)
end

local function setLock(on)
	if on == lockActive then return end
	if on then
		if Config.LockSticky then
			local p = pickLockTarget(camera.ViewportSize / 2, Config.LockFOVRadius)
			if not p then return end
			stickyPlr = p
			notify("Prestige", "Locked onto: " .. p.Name)
		end
		lockActive = true
	else
		lockActive = false
		stickyPlr = nil
		notify("Prestige", "Unlocked")
	end
end

local function setSilent(on)
	if on == silentActive then return end
	silentActive = on
	notify("Prestige", "Silent aim " .. (on and "ON" or "OFF"))
end

local function triggerTarget()
	local m = UIS:GetMouseLocation()
	local camPos = camera.CFrame.Position
	local mul = Config.TriggerHitbox
	local best, bestDist = nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= lp and not whitelist[plr] and plr.Character
			and (not Config.TriggerOnlyTargeted or targeted[plr])
			and not (Config.TriggerTeam and plr.Team ~= nil and plr.Team == lp.Team) then
			local char = plr.Character
			local hum = char:FindFirstChildOfClass("Humanoid")
			local head = char:FindFirstChild("Head")
			local root = char:FindFirstChild("HumanoidRootPart")
			if hum and head and root and hum.Health > 0 then
				local dist = (root.Position - camPos).Magnitude
				if dist <= Config.TriggerDistance and dist < bestDist then
					local hit = false
					if Config.TriggerPart == "Head" then
						local p = camera:WorldToViewportPoint(head.Position)
						if p.Z > 0 then
							local e = camera:WorldToViewportPoint(head.Position + Vector3.new(0, head.Size.Y / 2, 0))
							local r = math.max(math.abs(e.Y - p.Y) * 1.1, 2) * mul
							hit = (Vector2.new(p.X, p.Y) - m).Magnitude <= r
						end
					else
						local t, b, height = getScreenBox(hum, head, root)
						if t then
							local cx, cy = (t.X + b.X) / 2, (t.Y + b.Y) / 2
							hit = math.abs(m.X - cx) <= height * 0.28 * mul and math.abs(m.Y - cy) <= height / 2 * mul
						end
					end
					if hit and (not Config.TriggerVisible or isVisible(Config.TriggerPart == "Head" and head or root) or Config.WallbangTrigger) then
						best, bestDist = plr, dist
					end
				end
			end
		end
	end
	return best
end

------------------------------------------------------------------
-- Hitbox / Desync / RapidFire
------------------------------------------------------------------
local function applyHitbox(plr)
	local char = plr.Character
	if not char then return end
	local partName = Config.HitboxPart
	local part = char:FindFirstChild(partName)
	if not part or not part:IsA("BasePart") then
		part = char:FindFirstChild("HumanoidRootPart")
		if not part then return end
	end
	local store = hitboxOriginals[plr]
	if not store then store = {} hitboxOriginals[plr] = store end
	if not store[part] then store[part] = part.Size end
	part.Size = Vector3.new(Config.HitboxSize, Config.HitboxSize, Config.HitboxSize)
	part.Transparency = Config.HitboxTransparency
	part.CanCollide = false
end

local function restoreHitbox(plr)
	local store = hitboxOriginals[plr]
	if not store then return end
	for part, sz in pairs(store) do
		if part and part.Parent then
			part.Size = sz
			part.Transparency = 0
		end
	end
	hitboxOriginals[plr] = nil
end

local function restoreAllHitboxes()
	for plr in pairs(hitboxOriginals) do restoreHitbox(plr) end
	hitboxOriginals = {}
end

local function hitboxAllowed(plr)
	if plr == lp or whitelist[plr] then return false end
	if Config.HitboxTeam and plr.Team ~= nil and plr.Team == lp.Team then return false end
	if Config.HitboxVisibleOnly then
		local char = plr.Character
		local head = char and char:FindFirstChild("Head")
		if not head then return false end
		if not isVisible(head) then return false end
	end
	return true
end

local function updateHitboxes()
	for _, plr in ipairs(Players:GetPlayers()) do
		if Config.HitboxExpander and hitboxAllowed(plr) then
			applyHitbox(plr)
		elseif hitboxOriginals[plr] then
			restoreHitbox(plr)
		end
	end
end

local function stopDesync()
	if desyncConn then desyncConn:Disconnect() desyncConn = nil end
	desyncActive = false
	desyncFrozenCF = nil
	local char = lp.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then root.Anchored = false end
end

local function startDesync()
	local char = lp.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	desyncActive = true
	desyncFrozenCF = root.CFrame
	root.Anchored = true
	if desyncConn then desyncConn:Disconnect() end
	desyncConn = RunService.Heartbeat:Connect(function()
		if not desyncActive then return end
		local c = lp.Character
		local r = c and c:FindFirstChild("HumanoidRootPart")
		if not r then stopDesync() return end
		if Config.DesyncMode == "Freeze" then
			r.CFrame = desyncFrozenCF
		elseif Config.DesyncMode == "Jitter" then
			local base = desyncFrozenCF
			local off = Vector3.new(
				(rng:NextNumber() - 0.5) * 4,
				(rng:NextNumber() - 0.5) * 4,
				(rng:NextNumber() - 0.5) * 4
			)
			r.CFrame = base + off
		elseif Config.DesyncMode == "Velocity" then
			r.Velocity = Vector3.new(
				(rng:NextNumber() - 0.5) * 200,
				(rng:NextNumber() - 0.5) * 200,
				(rng:NextNumber() - 0.5) * 200
			)
		end
	end)
end

local function toggleDesync()
	if desyncActive then
		stopDesync()
		notify("Prestige", "Desync OFF")
	else
		startDesync()
		notify("Prestige", "Desync ON (" .. Config.DesyncMode .. ")")
	end
end

local function rapidFireTick(target)
	if menuOpen then return end
	local tool, handle = getGunHandle()
	if not handle then return end
	if target then
		fireAtTarget(target)
	else
		local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if myRoot then
			local dir = camera.CFrame.LookVector * 100
			fireShootGun(myRoot.Position + dir, nil)
		end
	end
end

local function startRapidBurst(target)
	if not Config.RapidFireBurst then return end
	rapidBurstActive = true
	local count = Config.BurstCount
	for i = 1, count do
		local delay = (i - 1) * (Config.BurstInterval / 1000) + jitter(0, 0.005)
		task.delay(math.max(delay, 0), function()
			if not rapidBurstActive then return end
			rapidFireTick(target)
		end)
	end
	task.delay(count * (Config.BurstInterval / 1000), function() rapidBurstActive = false end)
end

-- Autoclicker
local function autoClickTick()
	local cps = Config.AutoClickCPS
	if cps <= 0 then return end
	local interval = 1 / cps
	autoClickAccum += interval
	local clicks = math.floor(autoClickAccum)
	if clicks > 0 then
		autoClickAccum -= clicks
		-- cap per-frame clicks to avoid lag
		local maxPerFrame = math.min(clicks, 50)
		for i = 1, maxPerFrame do
			if mouse1click then
				pcall(mouse1click)
			else
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton1(Vector2.new())
				end)
			end
		end
	end
end

------------------------------------------------------------------
-- ESP
------------------------------------------------------------------
local function espAllowed(plr)
	if plr == lp or whitelist[plr] then return false end
	if Config.ESPMode == "Highlighted" and not highlighted[plr] then return false end
	return true
end
local function tracerAllowed(plr)
	if plr == lp or whitelist[plr] then return false end
	return Config.TracerMode == "All" or highlighted[plr] == true
end

local function setHighlight(plr, want)
	local h = highlights[plr]
	local char = plr.Character
	if not (want and char) then
		if h then h:Destroy() highlights[plr] = nil end
		return
	end
	if not (h and h.Parent == char) then
		if h then h:Destroy() end
		h = Instance.new("Highlight")
		h.Name = "PrestigeESP"
		h.Adornee = char
		h.OutlineTransparency = 0
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.Parent = char
		highlights[plr] = h
	end
	h.FillColor = Config.HighlightFill
	h.OutlineColor = Config.HighlightOutline
	h.FillTransparency = Config.HighlightFillT
end

local function getDraw(plr)
	local d = espDraw[plr]
	if d then return d end
	local all = {}
	local function mk(kind)
		local o = Drawing.new(kind)
		o.Visible = false
		all[#all + 1] = o
		return o
	end
	d = {
		all = all, box = mk("Square"), corners = {}, name = mk("Text"), dist = mk("Text"),
		tool = mk("Text"), hp = mk("Text"), barBG = mk("Line"), barFill = mk("Line"),
		headDot = mk("Circle"), tracer = mk("Line"),
	}
	for i = 1, 8 do d.corners[i] = mk("Line") end
	for _, t in ipairs({ d.name, d.dist, d.tool, d.hp }) do t.Center = true t.Outline = true end
	d.box.Filled = false
	d.headDot.Filled = false
	d.headDot.NumSides = 16
	espDraw[plr] = d
	return d
end
local function hideDraw(d) for _, o in ipairs(d.all) do o.Visible = false end end
local function removeDraw(plr)
	local d = espDraw[plr]
	if not d then return end
	for _, o in ipairs(d.all) do pcall(function() o:Remove() end) end
	espDraw[plr] = nil
end

local function drawPlayer(plr)
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local head = char and char:FindFirstChild("Head")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local alive = hum and hum.Health > 0 and head and root

	local dist = alive and (root.Position - camera.CFrame.Position).Magnitude or math.huge
	local espOn = alive and Config.ESP and espAllowed(plr) and dist <= Config.ESPDistance
	setHighlight(plr, espOn and Config.Highlight)
	if not hasDrawing then return end

	local tracerOn = alive and Config.Tracers and tracerAllowed(plr)
	if not (espOn or tracerOn) then
		local d = espDraw[plr]
		if d then hideDraw(d) end
		return
	end

	local d = getDraw(plr)
	hideDraw(d)
	if d.font ~= Config.TextFont then
		d.font = Config.TextFont
		pcall(function()
			local f = DRAW_FONTS[Config.TextFont]
			d.name.Font, d.dist.Font, d.tool.Font, d.hp.Font = f, f, f, f
		end)
	end

	local tc = Config.TeamColors and plr.Team and plr.TeamColor.Color or nil
	local size = Config.TextSize
	local t, b, height
	if espOn then t, b, height = getScreenBox(hum, head, root) end

	if t then
		local cx = (t.X + b.X) / 2
		local w = height * 0.6
		local left, right, top, bottom = cx - w / 2, cx + w / 2, t.Y, b.Y

		if Config.Box then
			local col = tc or Config.BoxColor
			if Config.BoxStyle == "Full" then
				d.box.Position = Vector2.new(left, top)
				d.box.Size = Vector2.new(w, height)
				d.box.Color = col
				d.box.Thickness = Config.BoxThickness
				d.box.Visible = true
			else
				local len = math.min(w, height) * 0.28
				local pts = {
					{ left, top, left + len, top }, { left, top, left, top + len },
					{ right, top, right - len, top }, { right, top, right, top + len },
					{ left, bottom, left + len, bottom }, { left, bottom, left, bottom - len },
					{ right, bottom, right - len, bottom }, { right, bottom, right, bottom - len },
				}
				for i, p in ipairs(pts) do
					local l = d.corners[i]
					l.From = Vector2.new(p[1], p[2])
					l.To = Vector2.new(p[3], p[4])
					l.Color = col
					l.Thickness = Config.BoxThickness
					l.Visible = true
				end
			end
		end

		if Config.NameESP then
			local txt = Config.NameMode == "Username" and plr.Name
				or (Config.NameMode == "Both" and (plr.DisplayName .. " (@" .. plr.Name .. ")") or plr.DisplayName)
			d.name.Text = txt
			d.name.Size = size
			d.name.Color = tc or Config.NameColor
			d.name.Position = Vector2.new(cx, top - size - 3)
			d.name.Visible = true
		end

		local y = bottom + 2
		if Config.DistanceESP then
			d.dist.Text = math.floor(dist) .. "m"
			d.dist.Size = size - 1
			d.dist.Color = Config.TextColor
			d.dist.Position = Vector2.new(cx, y)
			d.dist.Visible = true
			y += size
		end
		if Config.ToolESP then
			local tool = char:FindFirstChildOfClass("Tool")
			if tool then
				d.tool.Text = "[" .. tool.Name .. "]"
				d.tool.Size = size - 1
				d.tool.Color = Config.TextColor
				d.tool.Position = Vector2.new(cx, y)
				d.tool.Visible = true
			end
		end

		if Config.HealthESP then
			local left_ = Config.HealthPos == "Left"
			local x = left_ and (left - 5) or (right + 5)
			local maxH = hum.MaxHealth
			if maxH ~= maxH or maxH == math.huge or maxH <= 0 then maxH = 100 end
			local frac = math.clamp(hum.Health / maxH, 0, 1)
			local thick = math.clamp(height / 60, 2, 4)
			d.barBG.From = Vector2.new(x, top - 1)
			d.barBG.To = Vector2.new(x, bottom + 1)
			d.barBG.Color = Color3.new(0, 0, 0)
			d.barBG.Thickness = thick + 2
			d.barBG.Visible = true
			local fillTop = bottom - height * frac
			d.barFill.From = Vector2.new(x, bottom)
			d.barFill.To = Vector2.new(x, fillTop)
			d.barFill.Color = Config.HealthLowColor:Lerp(Config.HealthFullColor, frac)
			d.barFill.Thickness = thick
			d.barFill.Visible = frac > 0
			if Config.HealthText then
				d.hp.Text = tostring(math.floor(hum.Health + 0.5))
				d.hp.Size = math.max(size - 2, 8)
				d.hp.Color = Config.TextColor
				d.hp.Position = Vector2.new(x + (left_ and -14 or 14), fillTop - size / 2)
				d.hp.Visible = true
			end
		end

		if Config.HeadDot then
			local hp3 = camera:WorldToViewportPoint(head.Position)
			if hp3.Z > 0 then
				d.headDot.Position = Vector2.new(hp3.X, hp3.Y)
				d.headDot.Radius = math.max(height * 0.06, 2)
				d.headDot.Color = Config.HeadDotColor
				d.headDot.Thickness = 1
				d.headDot.Visible = true
			end
		end
	end

	if tracerOn then
		local p = camera:WorldToViewportPoint(root.Position)
		if p.Z > 0 then
			local vs = camera.ViewportSize
			local from
			if Config.TracerOrigin == "Bottom" then from = Vector2.new(vs.X / 2, vs.Y)
			elseif Config.TracerOrigin == "Center" then from = vs / 2
			else from = UIS:GetMouseLocation() end
			d.tracer.From = from
			d.tracer.To = Vector2.new(p.X, p.Y)
			d.tracer.Color = Config.TracerColor
			d.tracer.Thickness = Config.TracerThickness
			d.tracer.Visible = true
		end
	end
end

local cross
local function updateCrosshair()
	if not hasDrawing then return end
	if not Config.Crosshair then
		if cross then for _, o in ipairs(cross) do o.Visible = false end end
		return
	end
	if not cross then
		cross = {}
		for i = 1, 4 do cross[i] = Drawing.new("Line") end
		cross[5] = Drawing.new("Circle")
		cross[5].Filled = true
		cross[5].Radius = 1.5
	end
	local c = camera.ViewportSize / 2
	local g, s = Config.CrosshairGap, Config.CrosshairSize
	local dirs = { Vector2.new(1, 0), Vector2.new(-1, 0), Vector2.new(0, 1), Vector2.new(0, -1) }
	for i = 1, 4 do
		local l = cross[i]
		l.From = c + dirs[i] * g
		l.To = c + dirs[i] * (g + s)
		l.Color = Config.CrosshairColor
		l.Thickness = 1.5
		l.Visible = true
	end
	cross[5].Position = c
	cross[5].Color = Config.CrosshairColor
	cross[5].Visible = Config.CrosshairDot
end

------------------------------------------------------------------
-- World
------------------------------------------------------------------
local origLighting = {
	FogStart = Lighting.FogStart, FogEnd = Lighting.FogEnd, ClockTime = Lighting.ClockTime,
	Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
	Brightness = Lighting.Brightness, GlobalShadows = Lighting.GlobalShadows,
}
local origFOV = camera.FieldOfView
local origGravity = workspace.Gravity
local atmoSaved = {}
local worldOn = {}

local function enforceFog()
	Lighting.FogEnd = 1e6
	for _, v in ipairs(Lighting:GetChildren()) do
		if v:IsA("Atmosphere") and v.Name ~= "PrestigeAtmo" then
			if not atmoSaved[v] then atmoSaved[v] = { Density = v.Density, Haze = v.Haze } end
			v.Density = 0
			v.Haze = 0
		end
	end
end
local function restoreFog()
	Lighting.FogStart = origLighting.FogStart
	Lighting.FogEnd = origLighting.FogEnd
	for atmo, saved in pairs(atmoSaved) do
		if atmo.Parent then atmo.Density = saved.Density atmo.Haze = saved.Haze end
	end
	atmoSaved = {}
end

local function syncWorld()
	if Config.NoFog then enforceFog() worldOn.fog = true
	elseif worldOn.fog then restoreFog() worldOn.fog = false end
	if Config.Fullbright then
		Lighting.Brightness = 2
		Lighting.Ambient = rgb(178, 178, 178)
		Lighting.OutdoorAmbient = rgb(178, 178, 178)
		worldOn.fb = true
	elseif worldOn.fb then
		Lighting.Brightness = origLighting.Brightness
		Lighting.Ambient = origLighting.Ambient
		Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
		worldOn.fb = false
	end
	if Config.TimeLock then Lighting.ClockTime = Config.TimeValue end
	if Config.NoShadows then Lighting.GlobalShadows = false worldOn.sh = true
	elseif worldOn.sh then Lighting.GlobalShadows = origLighting.GlobalShadows worldOn.sh = false end
	if Config.CamFOVOn then camera.FieldOfView = Config.CamFOV worldOn.fov = true
	elseif worldOn.fov then camera.FieldOfView = origFOV worldOn.fov = false end
	if Config.GravityOn then workspace.Gravity = Config.Gravity worldOn.grav = true
	elseif worldOn.grav then workspace.Gravity = origGravity worldOn.grav = false end
end

local stashed, ourSky, ourAtmo, currentSky = {}, nil, nil, nil
local function stashOriginals()
	if #stashed > 0 then return end
	for _, v in ipairs(Lighting:GetChildren()) do
		if v:IsA("Sky") or v:IsA("Atmosphere") then
			table.insert(stashed, v)
			v.Parent = nil
		end
	end
end
local function resetSky()
	if ourSky then ourSky:Destroy() ourSky = nil end
	if ourAtmo then ourAtmo:Destroy() ourAtmo = nil end
	for _, v in ipairs(stashed) do v.Parent = Lighting end
	stashed = {}
	Lighting.ClockTime = origLighting.ClockTime
	Lighting.Ambient = origLighting.Ambient
	Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
	currentSky = nil
end
local function mkSky(name, clock, stars, ambient, color, decay, density, haze, blank)
	return {
		name = name, clock = clock, stars = stars, ambient = ambient, blank = blank,
		atmo = color and { Color = color, Decay = decay, Density = density, Offset = 0.2, Glare = 0.3, Haze = haze } or nil,
	}
end
local SKIES = {
	mkSky("Sunset", 18, 0, rgb(140, 100, 90), rgb(255, 175, 120), rgb(255, 95, 60), 0.32, 1.8),
	mkSky("Night", 0, 3000, rgb(40, 45, 75), rgb(25, 30, 70), rgb(10, 10, 35), 0.25, 0.4),
	mkSky("Dawn", 5.8, 500, rgb(150, 120, 130), rgb(255, 190, 200), rgb(180, 120, 200), 0.3, 1.5),
	mkSky("Overcast", 13, 0, rgb(120, 125, 130), rgb(170, 175, 180), rgb(130, 135, 140), 0.45, 2.5),
	mkSky("Purple Haze", 20.5, 1500, rgb(90, 60, 130), rgb(190, 120, 255), rgb(90, 40, 150), 0.35, 1.8),
	mkSky("Toxic Green", 16, 0, rgb(70, 120, 70), rgb(140, 255, 120), rgb(40, 120, 40), 0.4, 2),
	mkSky("Candy", 15, 0, rgb(190, 140, 180), rgb(255, 170, 230), rgb(255, 120, 200), 0.35, 1.6),
	mkSky("Blood Moon", 0, 3500, rgb(90, 30, 30), rgb(120, 20, 20), rgb(60, 0, 0), 0.4, 1.2),
	mkSky("Midday", 12, 0, rgb(150, 150, 150), rgb(130, 190, 255), rgb(200, 230, 255), 0.15, 0.4),
	mkSky("Winter", 9, 800, rgb(170, 185, 200), rgb(200, 225, 255), rgb(160, 190, 220), 0.4, 2.2),
	mkSky("Void", 0, 4000, rgb(30, 30, 40), nil, nil, nil, nil, true),
}
local function applySky(preset)
	stashOriginals()
	if ourSky then ourSky:Destroy() end
	if ourAtmo then ourAtmo:Destroy() ourAtmo = nil end
	local sky = Instance.new("Sky")
	sky.Name = "PrestigeSky"
	sky.StarCount = preset.stars or 3000
	if preset.blank then
		sky.SkyboxBk, sky.SkyboxDn, sky.SkyboxFt = "", "", ""
		sky.SkyboxLf, sky.SkyboxRt, sky.SkyboxUp = "", "", ""
		sky.SunTextureId, sky.MoonTextureId = "", ""
	elseif preset.bk then
		sky.SkyboxBk = "rbxassetid://" .. preset.bk
		sky.SkyboxDn = "rbxassetid://" .. preset.dn
		sky.SkyboxFt = "rbxassetid://" .. preset.ft
		sky.SkyboxLf = "rbxassetid://" .. preset.lf
		sky.SkyboxRt = "rbxassetid://" .. preset.rt
		sky.SkyboxUp = "rbxassetid://" .. preset.up
	end
	sky.Parent = Lighting
	ourSky = sky
	if preset.atmo then
		local a = Instance.new("Atmosphere")
		a.Name = "PrestigeAtmo"
		for k, v in pairs(preset.atmo) do a[k] = v end
		a.Parent = Lighting
		ourAtmo = a
	end
	if preset.clock then Lighting.ClockTime = preset.clock end
	if preset.ambient then
		Lighting.Ambient = preset.ambient
		Lighting.OutdoorAmbient = preset.ambient
	end
	currentSky = preset.name
end

------------------------------------------------------------------
-- GUI base
------------------------------------------------------------------
local C = {
	bg = rgb(10, 10, 12), top = rgb(14, 14, 17), section = rgb(17, 17, 21), item = rgb(27, 27, 32),
	off = rgb(38, 38, 45), border = rgb(42, 42, 50), sel = rgb(48, 48, 55), white = WHITE,
	black = rgb(0, 0, 0), text = rgb(235, 235, 240), dim = rgb(125, 125, 135),
}
local orderCounter = 0
local function nextOrder() orderCounter += 1 return orderCounter end
local function corner(inst, r) Instance.new("UICorner", inst).CornerRadius = UDim.new(0, r or 6) end
local function outline(inst)
	local s = Instance.new("UIStroke", inst)
	s.Color = C.border
	s.Thickness = 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	return s
end

local gui = Instance.new("ScreenGui")
gui.Name = "PrestigeGui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.Parent = lp:WaitForChild("PlayerGui")

local function makeSnowLayer(parent, max, minSize, maxSize)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromScale(1, 1)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = true
	holder.Parent = parent
	local fl = {}
	for i = 1, max do
		local s = math.random(minSize, maxSize)
		local f = Instance.new("Frame")
		f.Size = UDim2.fromOffset(s, s)
		f.BackgroundColor3 = WHITE
		f.BackgroundTransparency = 0.25 + math.random() * 0.45
		f.BorderSizePixel = 0
		f.Visible = false
		f.Parent = holder
		corner(f, 999)
		fl[i] = { f = f, x = math.random(), y = math.random() * 600, v = 25 + math.random() * 35,
			ph = math.random() * 6.28, amp = 4 + math.random() * 8, fr = 0.5 + math.random() }
	end
	local layer = { holder = holder, shown = false }
	function layer.update(dt, t, enabled, amount, speed)
		if not enabled and not layer.shown then return end
		layer.shown = enabled
		local h = holder.AbsoluteSize.Y
		if h <= 0 then h = 500 end
		for i = 1, max do
			local s = fl[i]
			if enabled and i <= amount then
				s.f.Visible = true
				s.y += s.v * speed * dt
				if s.y > h + 6 then s.y = -6 s.x = math.random() end
				s.f.Position = UDim2.new(s.x, math.sin(t * s.fr + s.ph) * s.amp, 0, s.y)
			else
				s.f.Visible = false
			end
		end
	end
	return layer
end

local screenSnow = makeSnowLayer(gui, 200, 2, 5)

local lockCircle = Instance.new("Frame")
lockCircle.AnchorPoint = Vector2.new(0.5, 0.5)
lockCircle.BackgroundTransparency = 1
lockCircle.Parent = gui
corner(lockCircle, 999)
local lockStroke = Instance.new("UIStroke", lockCircle)
lockStroke.Thickness = 1

local silentCircle = Instance.new("Frame")
silentCircle.AnchorPoint = Vector2.new(0.5, 0.5)
silentCircle.BackgroundTransparency = 1
silentCircle.Parent = gui
corner(silentCircle, 999)
local silentStroke = Instance.new("UIStroke", silentCircle)
silentStroke.Thickness = 1

local radar = Instance.new("Frame")
radar.Position = UDim2.fromOffset(16, 70)
radar.BackgroundColor3 = C.black
radar.BackgroundTransparency = 0.35
radar.BorderSizePixel = 0
radar.Visible = false
radar.Parent = gui
corner(radar, 999)
outline(radar)
local radarCenter = Instance.new("Frame")
radarCenter.AnchorPoint = Vector2.new(0.5, 0.5)
radarCenter.Position = UDim2.fromScale(0.5, 0.5)
radarCenter.Size = UDim2.fromOffset(5, 5)
radarCenter.BackgroundColor3 = WHITE
radarCenter.BorderSizePixel = 0
radarCenter.Parent = radar
corner(radarCenter, 999)
local radarDots = {}

local statsLbl = Instance.new("TextLabel")
statsLbl.AnchorPoint = Vector2.new(1, 0)
statsLbl.Position = UDim2.new(1, -12, 0, 10)
statsLbl.AutomaticSize = Enum.AutomaticSize.XY
statsLbl.BackgroundColor3 = C.black
statsLbl.BackgroundTransparency = 0.35
statsLbl.TextColor3 = C.text
statsLbl.Font = Enum.Font.GothamMedium
statsLbl.TextSize = 12
statsLbl.Visible = false
statsLbl.Parent = gui
corner(statsLbl, 5)
Instance.new("UIPadding", statsLbl).PaddingLeft = UDim.new(0, 8)
statsLbl:FindFirstChildOfClass("UIPadding").PaddingRight = UDim.new(0, 8)
statsLbl:FindFirstChildOfClass("UIPadding").PaddingTop = UDim.new(0, 4)
statsLbl:FindFirstChildOfClass("UIPadding").PaddingBottom = UDim.new(0, 4)

local kbLbl = Instance.new("TextLabel")
kbLbl.AnchorPoint = Vector2.new(0, 0.5)
kbLbl.Position = UDim2.new(0, 12, 0.5, 0)
kbLbl.AutomaticSize = Enum.AutomaticSize.XY
kbLbl.BackgroundColor3 = C.black
kbLbl.BackgroundTransparency = 0.35
kbLbl.TextColor3 = C.text
kbLbl.Font = Enum.Font.Gotham
kbLbl.TextSize = 12
kbLbl.TextXAlignment = Enum.TextXAlignment.Left
kbLbl.Visible = false
kbLbl.Parent = gui
corner(kbLbl, 5)
do
	local p = Instance.new("UIPadding", kbLbl)
	p.PaddingLeft, p.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	p.PaddingTop, p.PaddingBottom = UDim.new(0, 5), UDim.new(0, 5)
end

local MENU_HOME = UDim2.fromScale(0.5, 0.5)
local menuHome = MENU_HOME

local main = Instance.new("CanvasGroup")
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Size = UDim2.fromOffset(700, 480)
main.Position = menuHome
main.BackgroundColor3 = C.bg
main.BorderSizePixel = 0
main.GroupTransparency = 1
main.Active = true
main.Visible = false
main.Parent = gui
corner(main, 8)
outline(main)
local menuScale = Instance.new("UIScale", main)

local modal = Instance.new("TextButton")
modal.Size = UDim2.fromOffset(0, 0)
modal.BackgroundTransparency = 1
modal.Text = ""
modal.Modal = true
modal.Parent = main

local menuSnow = makeSnowLayer(main, 120, 2, 4)

local topbar = Instance.new("Frame")
topbar.Size = UDim2.new(1, 0, 0, 32)
topbar.BackgroundColor3 = C.top
topbar.BorderSizePixel = 0
topbar.Parent = main
corner(topbar, 8)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(0, 200, 1, 0)
titleLbl.Position = UDim2.fromOffset(12, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "Prestige"
titleLbl.TextColor3 = C.white
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 15
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = topbar

local hintLbl = Instance.new("TextLabel")
hintLbl.Size = UDim2.new(0, 220, 1, 0)
hintLbl.Position = UDim2.new(1, -232, 0, 0)
hintLbl.BackgroundTransparency = 1
hintLbl.TextColor3 = C.dim
hintLbl.Font = Enum.Font.Gotham
hintLbl.TextSize = 11
hintLbl.TextXAlignment = Enum.TextXAlignment.Right
hintLbl.Parent = topbar
table.insert(refreshers, function()
	hintLbl.Text = (Config.MenuKey and Config.MenuKey.Name or "?") .. ": hide / show"
end)

local dragStart, startPos
topbar.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		dragStart, startPos = i.Position, main.Position
	end
end)
bind(UIS.InputChanged, function(i)
	if dragStart and i.UserInputType == Enum.UserInputType.MouseMovement then
		local d = (i.Position - dragStart) / menuScale.Scale
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		menuHome = main.Position
	end
end)
bind(UIS.InputEnded, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then dragStart = nil end
end)

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -16, 0, 28)
tabBar.Position = UDim2.fromOffset(8, 38)
tabBar.BackgroundTransparency = 1
tabBar.Parent = main
local tabLayout = Instance.new("UIListLayout", tabBar)
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 6)

local pagesHolder = Instance.new("Frame")
pagesHolder.Size = UDim2.new(1, -16, 1, -76)
pagesHolder.Position = UDim2.fromOffset(8, 70)
pagesHolder.BackgroundTransparency = 1
pagesHolder.Parent = main

local pages, tabButtons, sectionFrames = {}, {}, {}

local function sectionTransparency() return math.clamp(0.3 + (1 - Config.MenuOpacity / 100), 0, 0.9) end
local function applyOpacity()
	main.BackgroundTransparency = 1 - Config.MenuOpacity / 100
	local st = sectionTransparency()
	for _, s in ipairs(sectionFrames) do s.BackgroundTransparency = st end
end
local function applyScale() menuScale.Scale = Config.MenuScale / 100 end

local blur = Instance.new("BlurEffect")
blur.Name = "PrestigeBlur"
blur.Size = 0
blur.Parent = Lighting
local blurTween
local function tweenBlur(size, t)
	if blurTween then blurTween:Cancel() end
	if t <= 0.02 then blur.Size = size return end
	blurTween = TweenService:Create(blur, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = size })
	blurTween:Play()
end
local function blurFor(open)
	if not Config.MenuBlur then tweenBlur(0, Config.BlurFade) return end
	if Config.BlurMode == "While Open" then
		tweenBlur(open and Config.BlurSize or 0, Config.BlurFade)
	else
		blur.Size = Config.BlurSize
		tweenBlur(0, Config.BlurFade)
	end
end
local function applyBlur()
	if Config.MenuBlur and menuOpen and Config.BlurMode == "While Open" then
		tweenBlur(Config.BlurSize, 0.2)
	else
		tweenBlur(0, 0.15)
	end
end

local SLIDE = UDim2.fromOffset(0, 16)
local function setMenu(open)
	if menuOpen == open then return end
	menuOpen = open
	if open then
		if not main.Visible then
			main.Visible = true
			main.GroupTransparency = 1
			main.Position = menuHome + SLIDE
		end
		if Config.OpenAnim then
			tw(main, 0.22, { GroupTransparency = 0, Position = menuHome })
		else
			main.GroupTransparency = 0
			main.Position = menuHome
		end
	else
		if Config.OpenAnim then
			local t = tw(main, 0.18, { GroupTransparency = 1, Position = menuHome + SLIDE }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			t.Completed:Connect(function(state)
				if not menuOpen and state == Enum.PlaybackState.Completed then main.Visible = false end
			end)
		else
			main.Visible = false
		end
	end
	blurFor(open)
end

local function showTab(name, instant)
	if name == currentTab then return end
	local old = currentTab and pages[currentTab]
	currentTab = name
	for n, b in pairs(tabButtons) do
		local on = (n == name)
		tw(b, instant and 0 or 0.15, { BackgroundColor3 = on and C.sel or C.section, TextColor3 = on and C.white or C.dim })
	end
	local new = pages[name]
	if old and not instant then
		tw(old, 0.12, { GroupTransparency = 1 })
		task.delay(0.13, function()
			if pages[currentTab] ~= old then old.Visible = false end
		end)
	end
	new.Visible = true
	if instant then
		new.GroupTransparency = 0
		new.Position = UDim2.fromOffset(0, 0)
	else
		new.GroupTransparency = 1
		new.Position = UDim2.fromOffset(0, 10)
		tw(new, 0.2, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) })
	end
end

local function makeColumn(parent, right)
	local sf = Instance.new("ScrollingFrame")
	sf.Size = UDim2.new(0.5, -4, 1, 0)
	sf.Position = right and UDim2.new(0.5, 4, 0, 0) or UDim2.new(0, 0, 0, 0)
	sf.BackgroundTransparency = 1
	sf.BorderSizePixel = 0
	sf.ScrollBarThickness = 3
	sf.ScrollBarImageColor3 = C.dim
	sf.CanvasSize = UDim2.new()
	sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sf.Parent = parent
	local l = Instance.new("UIListLayout", sf)
	l.Padding = UDim.new(0, 6)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	return sf
end

local function makePage(name)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(80, 28)
	btn.BackgroundColor3 = C.section
	btn.Text = name
	btn.TextColor3 = C.dim
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 12
	btn.BorderSizePixel = 0
	btn.Parent = tabBar
	corner(btn, 6)
	outline(btn)
	tabButtons[name] = btn

	local page = Instance.new("CanvasGroup")
	page.Size = UDim2.fromScale(1, 1)
	page.BackgroundTransparency = 1
	page.GroupTransparency = 1
	page.Visible = false
	page.Parent = pagesHolder
	pages[name] = page

	btn.Activated:Connect(function() showTab(name) end)
	return makeColumn(page, false), makeColumn(page, true)
end

local function section(col, title)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -6, 0, 0)
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.BackgroundColor3 = C.section
	f.BackgroundTransparency = sectionTransparency()
	f.BorderSizePixel = 0
	f.LayoutOrder = nextOrder()
	f.Parent = col
	corner(f, 6)
	outline(f)
	table.insert(sectionFrames, f)
	local pad = Instance.new("UIPadding", f)
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	local l = Instance.new("UIListLayout", f)
	l.Padding = UDim.new(0, 5)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	local h = Instance.new("TextLabel")
	h.Size = UDim2.new(1, 0, 0, 16)
	h.BackgroundTransparency = 1
	h.Text = title
	h.TextColor3 = C.white
	h.Font = Enum.Font.GothamBold
	h.TextSize = 12
	h.TextXAlignment = Enum.TextXAlignment.Left
	h.LayoutOrder = nextOrder()
	h.Parent = f
	return f
end

local function label(sec, text)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 0, 0)
	l.AutomaticSize = Enum.AutomaticSize.Y
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = C.dim
	l.Font = Enum.Font.Gotham
	l.TextSize = 11
	l.TextWrapped = true
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.LayoutOrder = nextOrder()
	l.Parent = sec
	return l
end

local function setActive(b, on)
	b:SetAttribute("active", on)
	tw(b, 0.12, { BackgroundColor3 = on and C.white or C.item, TextColor3 = on and C.black or C.text })
end

local function makeButton(parent, text, callback)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 24)
	b.BackgroundColor3 = C.item
	b.TextColor3 = C.text
	b.Font = Enum.Font.Gotham
	b.TextSize = 12
	b.Text = text
	b.BorderSizePixel = 0
	b.AutoButtonColor = false
	b.Parent = parent
	corner(b, 5)
	outline(b)
	b.MouseEnter:Connect(function()
		if b:GetAttribute("active") ~= true then tw(b, 0.1, { BackgroundColor3 = C.sel }) end
	end)
	b.MouseLeave:Connect(function()
		if b:GetAttribute("active") ~= true then tw(b, 0.1, { BackgroundColor3 = C.item }) end
	end)
	if callback then b.Activated:Connect(callback) end
	return b
end
local function button(sec, text, callback)
	local b = makeButton(sec, text, callback)
	b.LayoutOrder = nextOrder()
	return b
end

local function textbox(sec, placeholder, height, multiline)
	local tb = Instance.new("TextBox")
	tb.Size = UDim2.new(1, 0, 0, height or 24)
	tb.BackgroundColor3 = C.item
	tb.TextColor3 = C.text
	tb.PlaceholderText = placeholder
	tb.PlaceholderColor3 = C.dim
	tb.Font = Enum.Font.Gotham
	tb.TextSize = 12
	tb.Text = ""
	tb.ClearTextOnFocus = false
	tb.MultiLine = multiline or false
	tb.TextWrapped = multiline or false
	tb.TextXAlignment = Enum.TextXAlignment.Left
	tb.TextYAlignment = multiline and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
	tb.BorderSizePixel = 0
	tb.LayoutOrder = nextOrder()
	tb.Parent = sec
	corner(tb, 5)
	outline(tb)
	local pad = Instance.new("UIPadding", tb)
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 6), UDim.new(0, 6)
	pad.PaddingTop = UDim.new(0, multiline and 4 or 0)
	return tb
end

local function toggle(sec, text, key, onChange, needsDrawing)
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, 0, 0, 22)
	row.BackgroundTransparency = 1
	row.Text = ""
	row.LayoutOrder = nextOrder()
	row.Parent = sec
	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(14, 14)
	box.Position = UDim2.new(0, 0, 0.5, -7)
	box.BorderSizePixel = 0
	box.Parent = row
	corner(box, 3)
	outline(box)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -22, 1, 0)
	lbl.Position = UDim2.fromOffset(22, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = C.text
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row
	local first = true
	local function upd()
		local col = Config[key] and C.white or C.off
		if first then box.BackgroundColor3 = col first = false
		else tw(box, 0.12, { BackgroundColor3 = col }) end
	end
	row.Activated:Connect(function()
		if needsDrawing and not hasDrawing and not Config[key] then
			notify("Prestige", text .. " needs the Drawing library (not available here)")
			return
		end
		Config[key] = not Config[key]
		upd()
		if onChange then onChange(Config[key]) end
	end)
	table.insert(refreshers, upd)
	upd()
end

local function slider(sec, text, key, min, max, step, onChange)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 32)
	row.BackgroundTransparency = 1
	row.LayoutOrder = nextOrder()
	row.Parent = sec
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.65, 0, 0, 14)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = C.text
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row
	local val = Instance.new("TextLabel")
	val.Size = UDim2.new(0.35, 0, 0, 14)
	val.Position = UDim2.fromScale(0.65, 0)
	val.BackgroundTransparency = 1
	val.TextColor3 = C.dim
	val.Font = Enum.Font.Gotham
	val.TextSize = 12
	val.TextXAlignment = Enum.TextXAlignment.Right
	val.Parent = row
	local bar = Instance.new("TextButton")
	bar.Size = UDim2.new(1, 0, 0, 8)
	bar.Position = UDim2.fromOffset(0, 19)
	bar.BackgroundColor3 = C.off
	bar.Text = ""
	bar.AutoButtonColor = false
	bar.BorderSizePixel = 0
	bar.Parent = row
	corner(bar, 4)
	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = C.white
	fill.BorderSizePixel = 0
	fill.Parent = bar
	corner(fill, 4)
	local function upd()
		local v = Config[key]
		fill.Size = UDim2.new(math.clamp((v - min) / (max - min), 0, 1), 0, 1, 0)
		val.Text = tostring(math.floor(v * 100 + 0.5) / 100)
	end
	local dragging = false
	local function setFromX(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		local v = math.floor((min + a * (max - min)) / step + 0.5) * step
		Config[key] = math.clamp(v, min, max)
		upd()
		if onChange then onChange(Config[key]) end
	end
	bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			setFromX(i.Position.X)
		end
	end)
	bind(UIS.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			setFromX(i.Position.X)
		end
	end)
	bind(UIS.InputEnded, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	table.insert(refreshers, upd)
	upd()
end

local CycleOptions = {}
local function cycle(sec, text, key, options, onChange)
	CycleOptions[key] = options
	local b
	local function upd() b.Text = text .. ": " .. tostring(Config[key]) end
	b = button(sec, "", function()
		local idx = table.find(options, Config[key]) or 0
		Config[key] = options[idx % #options + 1]
		upd()
		if onChange then onChange(Config[key]) end
	end)
	table.insert(refreshers, upd)
	upd()
end

local listening = nil
local function keybind(sec, text, key, onChange)
	local b
	local function upd()
		if listening and listening.key == key then b.Text = text .. ": press a key..."
		else b.Text = text .. ": [" .. (Config[key] and Config[key].Name or "None") .. "]" end
	end
	b = button(sec, "", function()
		listening = { key = key, upd = upd, onChange = onChange }
		upd()
	end)
	table.insert(refreshers, upd)
	upd()
end

local function colorPick(sec, text, key, onChange)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 38)
	row.BackgroundTransparency = 1
	row.LayoutOrder = nextOrder()
	row.Parent = sec
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 14)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = C.text
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 18)
	holder.Position = UDim2.fromOffset(0, 18)
	holder.BackgroundTransparency = 1
	holder.Parent = row
	local hl = Instance.new("UIListLayout", holder)
	hl.FillDirection = Enum.FillDirection.Horizontal
	hl.Padding = UDim.new(0, 4)
	local strokes = {}
	local function upd()
		for col, st in pairs(strokes) do st.Enabled = (Config[key] == col) end
	end
	for _, col in ipairs(SWATCHES) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(18, 18)
		b.BackgroundColor3 = col
		b.Text = ""
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.Parent = holder
		corner(b, 4)
		local st = Instance.new("UIStroke", b)
		st.Color = rgb(150, 150, 165)
		st.Thickness = 2
		st.Enabled = false
		strokes[col] = st
		b.Activated:Connect(function()
			Config[key] = col
			upd()
			if onChange then onChange() end
		end)
	end
	table.insert(refreshers, upd)
	upd()
end

------------------------------------------------------------------
-- Config persistence
------------------------------------------------------------------
local CONFIG_DIR = "Prestige/configs"
local AUTOLOAD_FILE = "Prestige/autoload.txt"
local memStore = {}
local function ensureDirs()
	if not isfolder("Prestige") then makefolder("Prestige") end
	if not isfolder(CONFIG_DIR) then makefolder(CONFIG_DIR) end
end

local function serialize()
	local out = {}
	for k, v in pairs(Config) do
		local t = typeof(v)
		if t == "boolean" or t == "number" or t == "string" then out[k] = v
		elseif t == "Color3" then
			out[k] = { math.floor(v.R * 255 + 0.5), math.floor(v.G * 255 + 0.5), math.floor(v.B * 255 + 0.5) }
		end
	end
	for _, k in ipairs(BIND_KEYS) do
		local v = Config[k]
		out[k] = v and { enum = (v.EnumType == Enum.KeyCode) and "KeyCode" or "UserInputType", name = v.Name } or false
	end
	return HttpService:JSONEncode(out)
end

local function afterConfigApplied()
	if not Config.MenuKey or Config.MenuKey.EnumType ~= Enum.KeyCode then Config.MenuKey = Enum.KeyCode.RightShift end
	if not hasDrawing then
		Config.NameESP, Config.HealthESP, Config.Tracers, Config.Box = false, false, false, false
		Config.DistanceESP, Config.HeadDot, Config.Crosshair = false, false, false
	end
	setLock(false)
	setSilent(false)
	trigHeld, trigToggled = false, false
	applyBlur()
	applyOpacity()
	applyScale()
	refreshAll()
end

local function deserialize(json)
	local ok, data = pcall(function() return HttpService:JSONDecode(json) end)
	if not ok or type(data) ~= "table" then return false end
	for k, v in pairs(data) do
		if table.find(BIND_KEYS, k) then
			if v == false then Config[k] = nil
			elseif type(v) == "table" then
				local enum = (v.enum == "KeyCode" and Enum.KeyCode) or (v.enum == "UserInputType" and Enum.UserInputType)
				if enum then
					local okE, item = pcall(function() return enum[v.name] end)
					if okE and item then Config[k] = item end
				end
			end
		elseif typeof(Defaults[k]) == "Color3" then
			if type(v) == "table" and #v == 3 then Config[k] = Color3.fromRGB(v[1], v[2], v[3]) end
		elseif Defaults[k] ~= nil and type(Defaults[k]) == type(v) then
			local opts = CycleOptions[k]
			if not opts or table.find(opts, v) then Config[k] = v end
		end
	end
	afterConfigApplied()
	return true
end

local function resetDefaults()
	for k, v in pairs(Defaults) do Config[k] = v end
	for _, k in ipairs(BIND_KEYS) do Config[k] = Defaults[k] end
	afterConfigApplied()
end

local function cleanName(n)
	n = (n or ""):gsub("[^%w_%- ]", ""):gsub("^%s+", ""):gsub("%s+$", "")
	return n
end
local function listConfigs()
	local names = {}
	if fsOk then
		pcall(function()
			ensureDirs()
			for _, path in ipairs(listfiles(CONFIG_DIR)) do
				local name = path:match("([^/\\]+)%.json$")
				if name then table.insert(names, name) end
			end
		end)
	else
		for n in pairs(memStore) do table.insert(names, n) end
	end
	table.sort(names)
	return names
end
local function saveConfig(name)
	local json = serialize()
	if fsOk then
		return pcall(function() ensureDirs() writefile(CONFIG_DIR .. "/" .. name .. ".json", json) end)
	end
	memStore[name] = json
	return true
end
local function loadConfig(name)
	local json
	if fsOk then
		pcall(function()
			local path = CONFIG_DIR .. "/" .. name .. ".json"
			if isfile(path) then json = readfile(path) end
		end)
	else
		json = memStore[name]
	end
	if not json then return false end
	return deserialize(json)
end
local function deleteConfig(name)
	if fsOk then
		if not delfile then return false end
		return pcall(function() delfile(CONFIG_DIR .. "/" .. name .. ".json") end)
	end
	memStore[name] = nil
	return true
end
local function getAutoload()
	if not fsOk then return nil end
	local name
	pcall(function() if isfile(AUTOLOAD_FILE) then name = readfile(AUTOLOAD_FILE) end end)
	if name and name ~= "" then return name end
	return nil
end
local function setAutoload(name)
	if not fsOk then return false end
	return pcall(function() ensureDirs() writefile(AUTOLOAD_FILE, name or "") end)
end

------------------------------------------------------------------
-- Waypoints
------------------------------------------------------------------
local waypoints = {}
local wpFile = "Prestige/waypoints_" .. tostring(game.PlaceId) .. ".json"
local function saveWaypoints()
	if not fsOk then return end
	pcall(function()
		ensureDirs()
		local out = {}
		for _, w in ipairs(waypoints) do table.insert(out, { name = w.name, c = { w.cf:GetComponents() } }) end
		writefile(wpFile, HttpService:JSONEncode(out))
	end)
end
local function loadWaypoints()
	if not fsOk then return end
	pcall(function()
		if not isfile(wpFile) then return end
		for _, w in ipairs(HttpService:JSONDecode(readfile(wpFile))) do
			table.insert(waypoints, { name = w.name, cf = CFrame.new(table.unpack(w.c)) })
		end
	end)
end
loadWaypoints()

------------------------------------------------------------------
-- Pages
------------------------------------------------------------------
local combatL, combatR = makePage("Combat")
local visualsL, visualsR = makePage("Visuals")
local worldL, worldR = makePage("World")
local playersL, playersR = makePage("Players")
local charL, charR = makePage("Character")
local miscL, miscR = makePage("Misc")
local settingsL, settingsR = makePage("Settings")
local configsL, configsR = makePage("Configs")

-- COMBAT
do
	local la = section(combatL, "LOCK AIM")
	toggle(la, "Enabled", "LockAimbot", function(on) if not on then setLock(false) end end)
	keybind(la, "Keybind", "LockKey")
	cycle(la, "Bind Mode", "LockBindMode", { "Toggle", "Hold" }, function() setLock(false) end)
	toggle(la, "Sticky Aim", "LockSticky", function() setLock(false) end)
	cycle(la, "Aim Type", "LockAimType", { "Camera", "Mouse" })
	cycle(la, "Hit Part", "LockHitPart", { "Head", "Torso", "Closest" }, function() setLock(false) end)
	toggle(la, "Team Check", "LockTeamCheck")
	toggle(la, "Visible Check", "LockVisibleCheck")
	toggle(la, "Health Check", "LockHealthCheck")
	toggle(la, "Prefer Prioritized Players", "LockPreferPrioritized")
	toggle(la, "Only Prioritized Players", "LockOnlyTargeted")
	label(la, "Moves your camera or mouse toward the target. Sticky keeps the lock until unlocked.")

	local sa = section(combatL, "SILENT AIM")
	toggle(sa, "Enabled", "SilentAim", function(on) setSilent(on) end)
	keybind(sa, "Keybind", "SilentKey")
	cycle(sa, "Bind Mode", "SilentBindMode", { "Toggle", "Hold" }, function() setSilent(false) end)
	toggle(sa, "Auto-fire on target", "SilentAutoFire")
	cycle(sa, "Hit Part", "SilentHitPart", { "Head", "Torso" })
	toggle(sa, "Team Check", "SilentTeamCheck")
	toggle(sa, "Visible Check", "SilentVisibleCheck")
	toggle(sa, "Health Check", "SilentHealthCheck")
	toggle(sa, "Prefer Prioritized Players", "SilentPreferPrioritized")
	toggle(sa, "Only Prioritized Players", "SilentOnlyTargeted")
	toggle(sa, "Target closest to mouse cursor", "SilentUseMouseClosest")
	slider(sa, "Max Distance", "SilentDistance", 50, 10000, 50)
	label(sa, "Hooks MainEvent ShootGun directly. Fires at any target inside the FOV circle. Never moves your camera.")

	local sf = section(sa, "SILENT AIM — FOV")
	toggle(sf, "Show FOV Circle", "SilentShowFOV")
	slider(sf, "FOV Radius", "SilentFOVRadius", 25, 500, 5)
	slider(sf, "FOV Thickness", "SilentFOVThickness", 1, 5, 0.5)
	colorPick(sf, "Idle color", "SilentFOVIdleColor")
	colorPick(sf, "Target color", "SilentFOVTargetColor")

	local lf = section(la, "LOCK AIM — FOV")
	toggle(lf, "Show FOV Circle", "LockShowFOV")
	slider(lf, "FOV Radius", "LockFOVRadius", 25, 500, 5)
	slider(lf, "FOV Thickness", "LockFOVThickness", 1, 5, 0.5)
	colorPick(lf, "Idle color", "LockFOVIdleColor")
	colorPick(lf, "Target color", "LockFOVTargetColor")

	local lt = section(la, "LOCK AIM — TUNING")
	slider(lt, "Smoothness (0 = snap)", "LockSmoothness", 0, 100, 1)
	toggle(lt, "Prediction", "LockPrediction")
	slider(lt, "Prediction Amount", "LockPredictionAmount", 0, 0.5, 0.01)
	slider(lt, "Y Offset", "LockYOffset", -3, 3, 0.1)
	slider(lt, "Max Distance", "LockDistance", 50, 10000, 50)

	local t = section(combatL, "TRIGGERBOT")
	toggle(t, "Enabled", "TriggerBot")
	keybind(t, "Keybind", "TriggerKey")
	cycle(t, "Mode", "TriggerMode", { "Hold", "Toggle", "Always" }, function() trigHeld, trigToggled = false, false end)
	slider(t, "Delay (ms)", "TriggerDelay", 0, 500, 5)
	slider(t, "Fire interval (ms)", "TriggerInterval", 10, 1000, 5)
	slider(t, "Hitbox multiplier", "TriggerHitbox", 0.5, 3, 0.05)
	cycle(t, "Hit Part", "TriggerPart", { "Any", "Head" })
	slider(t, "Max Distance", "TriggerDistance", 25, 2000, 25)
	toggle(t, "Visible Check", "TriggerVisible")
	toggle(t, "Team Check", "TriggerTeam")
	toggle(t, "Only Prioritized Players", "TriggerOnlyTargeted")
	toggle(t, "Require held tool", "TriggerNeedTool")

	local r = section(combatR, "RAPID FIRE")
	toggle(r, "Enabled (hold left mouse)", "RapidFire")
	slider(r, "Shots per second", "FireRate", 1, 60, 1)
	toggle(r, "Burst mode", "RapidFireBurst")
	slider(r, "Shots per burst", "BurstCount", 2, 20, 1)
	slider(r, "Burst interval (ms)", "BurstInterval", 5, 200, 5)
	label(r, "Hooks MainEvent ShootGun directly. No cooldowns. FireRate applies when burst is off.")

	local ac = section(combatR, "AUTOCLICKER")
	toggle(ac, "Enabled", "AutoClicker")
	keybind(ac, "Keybind", "AutoClickKey")
	cycle(ac, "Bind Mode", "AutoClickBindMode", { "Toggle", "Hold" })
	slider(ac, "Clicks per second", "AutoClickCPS", 1, 5000, 1)
	slider(ac, "Timing jitter", "AutoClickJitter", 0, 0.5, 0.01)
	label(ac, "Spams left click. Caps at 50 clicks per frame to prevent lag. Jitter randomizes timing to avoid detection.")

	local wb = section(combatR, "WALLBANG")
	toggle(wb, "Enabled", "Wallbang")
	toggle(wb, "Aimbot through walls", "WallbangAimbot")
	toggle(wb, "Triggerbot through walls", "WallbangTrigger")
	label(wb, "MainEvent trusts hit position. Passes target position through walls.")

	local hb = section(combatL, "HITBOX EXPANDER")
	toggle(hb, "Enabled", "HitboxExpander", function()
		if not Config.HitboxExpander then restoreAllHitboxes() end
	end)
	cycle(hb, "Part", "HitboxPart", { "HumanoidRootPart", "Head", "UpperTorso", "Torso" })
	slider(hb, "Size (studs)", "HitboxSize", 1, 50, 1)
	slider(hb, "Transparency", "HitboxTransparency", 0, 1, 0.05)
	toggle(hb, "Team check", "HitboxTeam")
	toggle(hb, "Visible only", "HitboxVisibleOnly")
	label(hb, "Resizes target hitboxes. Da Hood default 20. Restores on disable.")

	local ds = section(combatR, "DESYNC")
	toggle(ds, "Enabled", "Desync", function(on)
		if not on then stopDesync() end
	end)
	keybind(ds, "Toggle keybind", "DesyncKey")
	cycle(ds, "Mode", "DesyncMode", { "Freeze", "Jitter", "Velocity" }, function()
		if desyncActive then stopDesync() startDesync() end
	end)
	label(ds, "Freeze anchors server position. Jitter adds noise. Velocity spams random velocity.")
end

-- VISUALS
do
	local s = section(visualsL, "ESP")
	toggle(s, "Enabled", "ESP")
	keybind(s, "ESP Keybind", "ESPKey")
	cycle(s, "Show On", "ESPMode", { "All", "Highlighted" })
	slider(s, "ESP Distance", "ESPDistance", 100, 5000, 100)
	toggle(s, "Use team colors", "TeamColors")
	local bx = section(visualsL, "BOX")
	toggle(bx, "Box", "Box", nil, true)
	cycle(bx, "Style", "BoxStyle", { "Full", "Corner" })
	slider(bx, "Thickness", "BoxThickness", 1, 4, 0.5)
	colorPick(bx, "Box color", "BoxColor")
	local tx = section(visualsL, "TEXT")
	toggle(tx, "Name", "NameESP", nil, true)
	cycle(tx, "Name Mode", "NameMode", { "Display", "Username", "Both" })
	colorPick(tx, "Name color", "NameColor")
	toggle(tx, "Distance", "DistanceESP", nil, true)
	toggle(tx, "Held tool", "ToolESP", nil, true)
	colorPick(tx, "Distance / tool color", "TextColor")
	slider(tx, "Text size", "TextSize", 9, 22, 1)
	cycle(tx, "Font", "TextFont", { "UI", "System", "Plex", "Monospace" })
	local hp = section(visualsL, "HEALTH BAR")
	toggle(hp, "Health bar", "HealthESP", nil, true)
	toggle(hp, "Health number", "HealthText")
	cycle(hp, "Position", "HealthPos", { "Left", "Right" })
	colorPick(hp, "Full health color", "HealthFullColor")
	colorPick(hp, "Low health color", "HealthLowColor")

	-- ESP PREVIEW (restored)
	local pv = section(visualsR, "ESP PREVIEW")
	local stage = Instance.new("Frame")
	stage.Size = UDim2.new(1, 0, 0, 236)
	stage.BackgroundColor3 = C.bg
	stage.BorderSizePixel = 0
	stage.ClipsDescendants = true
	stage.LayoutOrder = nextOrder()
	stage.Parent = pv
	corner(stage, 5)
	outline(stage)
	local cont = Instance.new("Frame")
	cont.Size = UDim2.fromScale(1, 1)
	cont.BackgroundTransparency = 1
	cont.Parent = stage
	local function pf(parent, x, y, w, h, col, r)
		local f = Instance.new("Frame")
		f.Position = UDim2.fromOffset(x, y)
		f.Size = UDim2.fromOffset(w, h)
		f.BackgroundColor3 = col
		f.BorderSizePixel = 0
		f.Parent = parent
		if r then corner(f, r) end
		return f
	end
	local tracerPv = Instance.new("Frame")
	tracerPv.AnchorPoint = Vector2.new(0.5, 0)
	tracerPv.Position = UDim2.new(0.5, 0, 0, 115)
	tracerPv.Size = UDim2.new(0, 1, 1, -115)
	tracerPv.BorderSizePixel = 0
	tracerPv.Parent = cont
	local char = Instance.new("Frame")
	char.AnchorPoint = Vector2.new(0.5, 0)
	char.Position = UDim2.new(0.5, 0, 0, 40)
	char.Size = UDim2.fromOffset(96, 150)
	char.BackgroundTransparency = 1
	char.Parent = cont
	local body = {
		{ pf(char, 35, 6, 26, 26, rgb(205, 205, 212), 3), rgb(205, 205, 212) },
		{ pf(char, 28, 34, 40, 52, rgb(28, 28, 34)), rgb(28, 28, 34) },
		{ pf(char, 16, 34, 11, 50, rgb(28, 28, 34)), rgb(28, 28, 34) },
		{ pf(char, 69, 34, 11, 50, rgb(28, 28, 34)), rgb(28, 28, 34) },
		{ pf(char, 28, 86, 19, 58, rgb(22, 22, 28)), rgb(22, 22, 28) },
		{ pf(char, 49, 86, 19, 58, rgb(22, 22, 28)), rgb(22, 22, 28) },
	}
	for _, b in ipairs(body) do
		local st = Instance.new("UIStroke", b[1])
		st.Thickness = 1.5
		st.Enabled = false
		b[3] = st
	end
	local boxF = Instance.new("Frame")
	boxF.Position = UDim2.fromOffset(6, 0)
	boxF.Size = UDim2.new(1, -12, 1, 0)
	boxF.BackgroundTransparency = 1
	boxF.Parent = char
	local boxStroke = Instance.new("UIStroke", boxF)
	local cornerFrames = {}
	local cdefs = {
		{ 0, 0, "h", 0 }, { 0, 0, "v", 0 }, { 1, 0, "h", 1 }, { 1, 0, "v", 1 },
		{ 0, 1, "h", 0 }, { 0, 1, "v", 1 }, { 1, 1, "h", 1 }, { 1, 1, "v", 1 },
	}
	for i, c in ipairs(cdefs) do
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.AnchorPoint = Vector2.new(c[1], c[2])
		f.Position = UDim2.fromScale(c[1], c[2])
		f.Parent = boxF
		cornerFrames[i] = { f = f, kind = c[3] }
	end
	local function tl(parent, x, y, w, h, ax)
		local l = Instance.new("TextLabel")
		l.AnchorPoint = Vector2.new(ax or 0.5, 0)
		l.Position = UDim2.new(0.5, x, 0, y)
		l.Size = UDim2.fromOffset(w, h)
		l.BackgroundTransparency = 1
		l.Parent = parent
		return l
	end
	local nameL = tl(cont, 0, 18, 220, 16)
	local distL = tl(cont, 0, 192, 160, 14)
	local toolL = tl(cont, 0, 206, 160, 14)
	local barTrack = Instance.new("Frame")
	barTrack.Size = UDim2.new(0, 4, 1, 0)
	barTrack.BackgroundColor3 = C.black
	barTrack.BorderSizePixel = 0
	barTrack.Parent = char
	local barFillF = Instance.new("Frame")
	barFillF.AnchorPoint = Vector2.new(0, 1)
	barFillF.Position = UDim2.fromScale(0, 1)
	barFillF.BorderSizePixel = 0
	barFillF.Parent = barTrack
	local hpL = Instance.new("TextLabel")
	hpL.Size = UDim2.fromOffset(24, 14)
	hpL.BackgroundTransparency = 1
	hpL.Parent = char
	local headDot = Instance.new("Frame")
	headDot.Position = UDim2.fromOffset(44, 15)
	headDot.Size = UDim2.fromOffset(8, 8)
	headDot.BackgroundTransparency = 1
	headDot.Parent = char
	corner(headDot, 999)
	local hdStroke = Instance.new("UIStroke", headDot)
	hdStroke.Thickness = 1.5
	local offL = Instance.new("TextLabel")
	offL.Size = UDim2.fromScale(1, 1)
	offL.BackgroundColor3 = C.bg
	offL.BackgroundTransparency = 0.25
	offL.Text = "ESP is off"
	offL.TextColor3 = C.dim
	offL.Font = Enum.Font.GothamBold
	offL.TextSize = 14
	offL.Visible = false
	offL.ZIndex = 5
	offL.Parent = cont
	local hideBtn = Instance.new("TextButton")
	hideBtn.Size = UDim2.fromOffset(40, 16)
	hideBtn.Position = UDim2.new(1, -46, 0, 4)
	hideBtn.BackgroundTransparency = 1
	hideBtn.Text = "hide"
	hideBtn.TextColor3 = C.dim
	hideBtn.Font = Enum.Font.Gotham
	hideBtn.TextSize = 11
	hideBtn.ZIndex = 10
	hideBtn.Parent = stage
	local pvLbl = Instance.new("TextLabel")
	pvLbl.Position = UDim2.fromOffset(8, 4)
	pvLbl.Size = UDim2.fromOffset(100, 16)
	pvLbl.BackgroundTransparency = 1
	pvLbl.Text = "ESP preview"
	pvLbl.TextColor3 = C.dim
	pvLbl.Font = Enum.Font.Gotham
	pvLbl.TextSize = 11
	pvLbl.TextXAlignment = Enum.TextXAlignment.Left
	pvLbl.ZIndex = 10
	pvLbl.Parent = stage
	local shown = true
	hideBtn.Activated:Connect(function()
		shown = not shown
		hideBtn.Text = shown and "hide" or "show"
		cont.Visible = shown
		tw(stage, 0.2, { Size = UDim2.new(1, 0, 0, shown and 236 or 24) })
	end)
	updatePreview = function()
		if not shown then return end
		local on = Config.ESP
		offL.Visible = not on
		local font = GUI_FONTS[Config.TextFont]
		local size = Config.TextSize
		local col = Config.BoxColor
		for _, b in ipairs(body) do
			if on and Config.Highlight then
				b[1].BackgroundColor3 = b[2]:Lerp(Config.HighlightFill, 1 - Config.HighlightFillT)
				b[3].Color = Config.HighlightOutline
				b[3].Enabled = true
			else
				b[1].BackgroundColor3 = b[2]
				b[3].Enabled = false
			end
		end
		local boxOn = on and Config.Box
		boxStroke.Enabled = boxOn and Config.BoxStyle == "Full"
		boxStroke.Color = col
		boxStroke.Thickness = Config.BoxThickness
		for _, c in ipairs(cornerFrames) do
			c.f.Visible = boxOn and Config.BoxStyle == "Corner"
			c.f.BackgroundColor3 = col
			local th = math.max(Config.BoxThickness, 1)
			if c.kind == "h" then c.f.Size = UDim2.new(0.28, 0, 0, th)
			else c.f.Size = UDim2.new(0, th, 0.2, 0) end
		end
		nameL.Visible = on and Config.NameESP
		nameL.Font, nameL.TextSize, nameL.TextColor3 = font, size, Config.NameColor
		nameL.Text = Config.NameMode == "Username" and "67warrior"
			or (Config.NameMode == "Both" and "Warrior (@67warrior)" or "Warrior")
		distL.Visible = on and Config.DistanceESP
		distL.Font, distL.TextSize, distL.TextColor3, distL.Text = font, size - 1, Config.TextColor, "42m"
		toolL.Visible = on and Config.ToolESP
		toolL.Font, toolL.TextSize, toolL.TextColor3, toolL.Text = font, size - 1, Config.TextColor, "[Revolver]"
		toolL.Position = UDim2.new(0.5, 0, 0, Config.DistanceESP and 206 or 192)
		local frac = 0.75
		local right = Config.HealthPos == "Right"
		barTrack.Visible = on and Config.HealthESP
		barTrack.Position = UDim2.new(0, right and 92 or 0, 0, 0)
		barFillF.Size = UDim2.new(1, 0, frac, 0)
		barFillF.BackgroundColor3 = Config.HealthLowColor:Lerp(Config.HealthFullColor, frac)
		hpL.Visible = on and Config.HealthESP and Config.HealthText
		hpL.Text = "75"
		hpL.Font, hpL.TextSize, hpL.TextColor3 = font, math.max(size - 2, 8), Config.TextColor
		hpL.TextXAlignment = right and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
		hpL.Position = UDim2.new(0, right and 98 or -26, 1 - frac, -7)
		headDot.Visible = on and Config.HeadDot
		hdStroke.Color = Config.HeadDotColor
		tracerPv.Visible = Config.Tracers
		tracerPv.BackgroundColor3 = Config.TracerColor
	end
	table.insert(refreshers, function() if updatePreview then updatePreview() end end)

	local hl = section(visualsR, "HIGHLIGHT")
	toggle(hl, "Highlight", "Highlight")
	colorPick(hl, "Fill color", "HighlightFill")
	colorPick(hl, "Outline color", "HighlightOutline")
	slider(hl, "Fill transparency", "HighlightFillT", 0, 1, 0.05)
	local tr = section(visualsR, "TRACERS")
	toggle(tr, "Enabled", "Tracers", nil, true)
	cycle(tr, "Tracers For", "TracerMode", { "Highlighted", "All" })
	cycle(tr, "Origin", "TracerOrigin", { "Bottom", "Center", "Mouse" })
	slider(tr, "Thickness", "TracerThickness", 1, 5, 0.5)
	colorPick(tr, "Tracer color", "TracerColor")
	local ex = section(visualsR, "EXTRAS")
	toggle(ex, "Head dot", "HeadDot", nil, true)
	colorPick(ex, "Head dot color", "HeadDotColor")
	toggle(ex, "Custom crosshair", "Crosshair", nil, true)
	slider(ex, "Crosshair size", "CrosshairSize", 2, 30, 1)
	slider(ex, "Crosshair gap", "CrosshairGap", 0, 20, 1)
	toggle(ex, "Crosshair dot", "CrosshairDot")
	colorPick(ex, "Crosshair color", "CrosshairColor")
	toggle(ex, "Radar", "Radar")
	slider(ex, "Radar size", "RadarSize", 100, 250, 5)
	slider(ex, "Radar range (studs)", "RadarRange", 50, 1000, 10)
	colorPick(ex, "Radar dot color", "RadarColor")
end

-- WORLD
do
	local f = section(worldL, "LIGHTING")
	toggle(f, "Disable Fog", "NoFog")
	toggle(f, "Fullbright", "Fullbright")
	toggle(f, "Disable shadows", "NoShadows")
	toggle(f, "Lock time of day", "TimeLock")
	slider(f, "Time of day", "TimeValue", 0, 24, 0.1)
	local c = section(worldL, "CAMERA")
	toggle(c, "Custom field of view", "CamFOVOn")
	slider(c, "Field of view", "CamFOV", 30, 120, 1)
	local s = section(worldR, "SKYBOX")
	local skyButtons = {}
	local function markSky()
		for name, b in pairs(skyButtons) do setActive(b, name == currentSky) end
	end
	for _, preset in ipairs(SKIES) do
		skyButtons[preset.name] = button(s, preset.name, function()
			applySky(preset)
			markSky()
		end)
	end
	button(s, "Reset to Original", function()
		resetSky()
		markSky()
	end)
end

-- PLAYERS
do
	local s = section(playersL, "PLAYER LIST")
	local countLbl = label(s, "")
	local search = textbox(s, "Search players...", 24, false)
	local listFrame = Instance.new("ScrollingFrame")
	listFrame.Size = UDim2.new(1, 0, 0, 250)
	listFrame.BackgroundTransparency = 1
	listFrame.BorderSizePixel = 0
	listFrame.ScrollBarThickness = 3
	listFrame.ScrollBarImageColor3 = C.dim
	listFrame.CanvasSize = UDim2.new()
	listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	listFrame.LayoutOrder = nextOrder()
	listFrame.Parent = s
	local ll = Instance.new("UIListLayout", listFrame)
	ll.Padding = UDim.new(0, 4)
	ll.SortOrder = Enum.SortOrder.Name
	local grid = Instance.new("Frame")
	grid.Size = UDim2.new(1, 0, 0, 56)
	grid.BackgroundTransparency = 1
	grid.LayoutOrder = nextOrder()
	grid.Parent = s
	local gl = Instance.new("UIGridLayout", grid)
	gl.CellSize = UDim2.new(0.5, -3, 0, 26)
	gl.CellPadding = UDim2.fromOffset(6, 4)
	gl.SortOrder = Enum.SortOrder.LayoutOrder
	local rows = {}
	local function hpColor(f)
		if f > 0.6 then return rgb(60, 220, 90) elseif f > 0.3 then return rgb(255, 170, 50) end
		return rgb(235, 70, 70)
	end
	local function styleRows()
		for p, r in pairs(rows) do
			local sel = (p == selPlr)
			tw(r.frame, 0.12, { BackgroundColor3 = sel and C.sel or C.item })
			r.stroke.Enabled = sel
			r.name.Text = (targeted[p] and "★ " or "") .. p.DisplayName
			r.name.TextColor3 = whitelist[p] and C.dim or C.text
			r.dot.Visible = highlighted[p] == true
		end
	end
	local btnTP, btnSpec, btnWL, btnPrio
	local infoName, infoStat, infoAvatar, infoHL
	updatePlayersUI = function()
		for p, r in pairs(rows) do
			local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
			local hp, maxH = hum and hum.Health or 0, hum and hum.MaxHealth or 100
			if maxH ~= maxH or maxH == math.huge or maxH <= 0 then maxH = 100 end
			local f = math.clamp(hp / maxH, 0, 1)
			r.fill.Size = UDim2.new(f, 0, 1, 0)
			r.fill.BackgroundColor3 = hpColor(f)
			r.hp.Text = math.floor(hp + 0.5) .. " HP"
		end
		local p = selPlr
		btnSpec.Text = (p and spectating == p) and "Unspectate" or "Spectate"
		btnWL.Text = (p and whitelist[p]) and "Unwhitelist" or "Whitelist"
		btnPrio.Text = (p and targeted[p]) and "Unprioritize" or "Prioritize"
		infoHL.Text = (p and highlighted[p]) and "Remove highlight" or "Highlight player"
		if p then
			local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
			local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
			local dist = (root and myRoot) and math.floor((root.Position - myRoot.Position).Magnitude) .. " studs" or "?"
			local tags = {}
			if highlighted[p] then table.insert(tags, "highlighted") end
			if targeted[p] then table.insert(tags, "prioritized") end
			if whitelist[p] then table.insert(tags, "whitelisted") end
			infoName.Text = p.DisplayName .. "  (@" .. p.Name .. ")"
			infoStat.Text = "Health: " .. (hum and math.floor(hum.Health + 0.5) or 0) .. "   Distance: " .. dist
				.. "\nTeam: " .. (p.Team and p.Team.Name or "none")
				.. "\nStatus: " .. (#tags > 0 and table.concat(tags, ", ") or "none")
		else
			infoName.Text = "No player selected"
			infoStat.Text = "Click a player in the list."
		end
	end
	local function refreshSelectionUI()
		styleRows()
		if updatePlayersUI then updatePlayersUI() end
		if selPlr then
			infoAvatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. selPlr.UserId .. "&w=150&h=150"
		else
			infoAvatar.Image = ""
		end
	end
	rebuildPlayers = function()
		for _, r in pairs(rows) do r.frame:Destroy() end
		rows = {}
		local filter = search.Text:lower()
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= lp and (filter == "" or p.Name:lower():find(filter, 1, true) or p.DisplayName:lower():find(filter, 1, true)) then
				local row = Instance.new("TextButton")
				row.Name = p.Name
				row.Size = UDim2.new(1, -6, 0, 42)
				row.BackgroundColor3 = C.item
				row.Text = ""
				row.AutoButtonColor = false
				row.BorderSizePixel = 0
				row.Parent = listFrame
				corner(row, 6)
				local st = Instance.new("UIStroke", row)
				st.Color = C.white
				st.Thickness = 1
				st.Enabled = false
				local av = Instance.new("ImageLabel")
				av.Position = UDim2.fromOffset(5, 5)
				av.Size = UDim2.fromOffset(32, 32)
				av.BackgroundColor3 = C.off
				av.Image = "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=48&h=48"
				av.BorderSizePixel = 0
				av.Parent = row
				corner(av, 999)
				local nameL = Instance.new("TextLabel")
				nameL.Position = UDim2.fromOffset(44, 4)
				nameL.Size = UDim2.new(1, -70, 0, 16)
				nameL.BackgroundTransparency = 1
				nameL.Font = Enum.Font.GothamBold
				nameL.TextSize = 12
				nameL.TextXAlignment = Enum.TextXAlignment.Left
				nameL.TextTruncate = Enum.TextTruncate.AtEnd
				nameL.Parent = row
				local track = Instance.new("Frame")
				track.Position = UDim2.fromOffset(44, 26)
				track.Size = UDim2.new(1, -108, 0, 6)
				track.BackgroundColor3 = C.off
				track.BorderSizePixel = 0
				track.Parent = row
				corner(track, 3)
				local fill = Instance.new("Frame")
				fill.Size = UDim2.fromScale(1, 1)
				fill.BorderSizePixel = 0
				fill.Parent = track
				corner(fill, 3)
				local hpL = Instance.new("TextLabel")
				hpL.AnchorPoint = Vector2.new(1, 0)
				hpL.Position = UDim2.new(1, -8, 0, 21)
				hpL.Size = UDim2.fromOffset(54, 16)
				hpL.BackgroundTransparency = 1
				hpL.TextColor3 = C.dim
				hpL.Font = Enum.Font.Gotham
				hpL.TextSize = 11
				hpL.TextXAlignment = Enum.TextXAlignment.Right
				hpL.Parent = row
				local dot = Instance.new("Frame")
				dot.AnchorPoint = Vector2.new(1, 0)
				dot.Position = UDim2.new(1, -8, 0, 6)
				dot.Size = UDim2.fromOffset(8, 8)
				dot.BackgroundColor3 = C.white
				dot.BorderSizePixel = 0
				dot.Visible = false
				dot.Parent = row
				corner(dot, 999)
				rows[p] = { frame = row, stroke = st, name = nameL, fill = fill, hp = hpL, dot = dot }
				row.Activated:Connect(function()
					selPlr = (selPlr == p) and nil or p
					refreshSelectionUI()
				end)
			end
		end
		countLbl.Text = #Players:GetPlayers() .. "/" .. Players.MaxPlayers .. " players"
		refreshSelectionUI()
	end
	search:GetPropertyChangedSignal("Text"):Connect(function() rebuildPlayers() end)
	local function needSel()
		if not selPlr then notify("Players", "Click a player first") return false end
		return true
	end
	btnTP = makeButton(grid, "Teleport", function()
		if not needSel() then return end
		local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		local tr = selPlr.Character and selPlr.Character:FindFirstChild("HumanoidRootPart")
		if root and tr then root.CFrame = tr.CFrame * CFrame.new(0, 0, 3) end
	end)
	btnSpec = makeButton(grid, "Spectate", function()
		if not needSel() then return end
		if spectating == selPlr then stopSpectate() else startSpectate(selPlr) end
		updatePlayersUI()
	end)
	btnWL = makeButton(grid, "Whitelist", function()
		if not needSel() then return end
		if whitelist[selPlr] then
			whitelist[selPlr] = nil
		else
			whitelist[selPlr] = true
			highlighted[selPlr], targeted[selPlr] = nil, nil
			if stickyPlr == selPlr then setLock(false) end
		end
		refreshSelectionUI()
	end)
	btnPrio = makeButton(grid, "Prioritize", function()
		if not needSel() then return end
		if targeted[selPlr] then
			targeted[selPlr] = nil
		else
			targeted[selPlr] = true
			whitelist[selPlr] = nil
		end
		refreshSelectionUI()
	end)
	for i, b in ipairs({ btnTP, btnSpec, btnWL, btnPrio }) do b.LayoutOrder = i end
	local info = section(playersR, "SELECTED PLAYER")
	infoAvatar = Instance.new("ImageLabel")
	infoAvatar.Size = UDim2.fromOffset(64, 64)
	infoAvatar.BackgroundColor3 = C.off
	infoAvatar.BorderSizePixel = 0
	infoAvatar.LayoutOrder = nextOrder()
	infoAvatar.Parent = info
	corner(infoAvatar, 999)
	infoName = label(info, "")
	infoName.TextColor3 = C.text
	infoName.Font = Enum.Font.GothamBold
	infoStat = label(info, "")
	infoHL = button(info, "Highlight player", function()
		if not needSel() then return end
		if highlighted[selPlr] then
			highlighted[selPlr] = nil
		else
			highlighted[selPlr] = true
			whitelist[selPlr] = nil
		end
		refreshSelectionUI()
	end)
	local a = section(playersR, "BULK ACTIONS")
	button(a, "Highlight everyone", function()
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= lp and not whitelist[p] then highlighted[p] = true end
		end
		refreshSelectionUI()
	end)
	button(a, "Clear highlights", function() highlighted = {} refreshSelectionUI() end)
	button(a, "Clear priority", function() targeted = {} refreshSelectionUI() end)
	button(a, "Clear whitelist", function() whitelist = {} refreshSelectionUI() end)
	button(a, "Stop spectating", function() stopSpectate() updatePlayersUI() end)
end

-- CHARACTER
do
	local s = section(charL, "SPEEDWALK")
	toggle(s, "Enabled", "Speedwalk")
	slider(s, "Speed", "Speed", 1, 500, 1)
	cycle(s, "Method", "SpeedMode", { "CFrame", "WalkSpeed" })
	keybind(s, "Toggle Keybind", "SpeedKey")
	local j = section(charL, "JUMP")
	toggle(j, "Custom jump power", "JumpOn")
	slider(j, "Jump power", "JumpPower", 0, 500, 1)
	toggle(j, "Infinite jump", "InfJump")
	local f = section(charR, "FLY")
	toggle(f, "Enabled", "Fly", function(on) if not on then
		local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		if h then h.PlatformStand = false end
	end end)
	slider(f, "Fly speed", "FlySpeed", 10, 300, 5)
	keybind(f, "Toggle Keybind", "FlyKey")
	local m = section(charR, "MOVEMENT")
	toggle(m, "Noclip", "Noclip")
	keybind(m, "Noclip Keybind", "NoclipKey")
	toggle(m, "Custom gravity", "GravityOn")
	slider(m, "Gravity", "Gravity", 0, 400, 1)
	toggle(m, "Click teleport (hold Left Ctrl + click)", "ClickTP")
end

-- MISC
do
	local h = section(miscL, "HUD")
	toggle(h, "Stats (FPS / ping / players)", "StatsHUD")
	toggle(h, "Active keybinds list", "KeybindHUD")
	local g = section(miscL, "GAME")
	toggle(g, "Anti-AFK", "AntiAFK")
	toggle(g, "FPS cap", "FPSCap", function() if setfpscap then setfpscap(Config.FPSCap and Config.FPSValue or 0) end end)
	slider(g, "FPS cap value", "FPSValue", 15, 360, 1, function()
		if setfpscap and Config.FPSCap then setfpscap(Config.FPSValue) end
	end)
	button(g, "Rejoin / new server", function() pcall(function() TeleportService:Teleport(game.PlaceId, lp) end) end)
	button(g, "Copy place ID", function()
		if setclipboard then setclipboard(tostring(game.PlaceId)) notify("Prestige", "Copied place ID") end
	end)
	local w = section(miscR, "WAYPOINTS")
	local wpName = textbox(w, "Waypoint name", 24, false)
	local wpList = Instance.new("ScrollingFrame")
	wpList.Size = UDim2.new(1, 0, 0, 170)
	wpList.BackgroundColor3 = C.bg
	wpList.BorderSizePixel = 0
	wpList.ScrollBarThickness = 3
	wpList.CanvasSize = UDim2.new()
	wpList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	wpList.LayoutOrder = nextOrder()
	local wl = Instance.new("UIListLayout", wpList)
	wl.Padding = UDim.new(0, 4)
	local wpPad = Instance.new("UIPadding", wpList)
	wpPad.PaddingTop, wpPad.PaddingLeft = UDim.new(0, 4), UDim.new(0, 4)
	local function rebuildWaypoints()
		for _, c in ipairs(wpList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
		for i, wp in ipairs(waypoints) do
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -10, 0, 26)
			row.BackgroundColor3 = C.item
			row.BorderSizePixel = 0
			row.Parent = wpList
			corner(row, 5)
			local n = Instance.new("TextLabel")
			n.Size = UDim2.new(1, -80, 1, 0)
			n.Position = UDim2.fromOffset(8, 0)
			n.BackgroundTransparency = 1
			n.Text = wp.name
			n.TextColor3 = C.text
			n.Font = Enum.Font.Gotham
			n.TextSize = 12
			n.TextXAlignment = Enum.TextXAlignment.Left
			n.TextTruncate = Enum.TextTruncate.AtEnd
			n.Parent = row
			local tp = Instance.new("TextButton")
			tp.Size = UDim2.fromOffset(34, 20)
			tp.Position = UDim2.new(1, -72, 0, 3)
			tp.BackgroundColor3 = C.white
			tp.TextColor3 = C.black
			tp.Text = "TP"
			tp.Font = Enum.Font.GothamBold
			tp.TextSize = 11
			tp.BorderSizePixel = 0
			tp.Parent = row
			corner(tp, 4)
			local del = Instance.new("TextButton")
			del.Size = UDim2.fromOffset(28, 20)
			del.Position = UDim2.new(1, -34, 0, 3)
			del.BackgroundColor3 = C.off
			del.TextColor3 = C.text
			del.Text = "X"
			del.Font = Enum.Font.GothamBold
			del.TextSize = 11
			del.BorderSizePixel = 0
			del.Parent = row
			corner(del, 4)
			tp.Activated:Connect(function()
				local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
				if root then root.CFrame = wp.cf end
			end)
			del.Activated:Connect(function()
				table.remove(waypoints, i)
				saveWaypoints()
				rebuildWaypoints()
			end)
		end
	end
	button(w, "Add waypoint here", function()
		local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if not root then return end
		local name = cleanName(wpName.Text)
		if name == "" then name = "Waypoint " .. (#waypoints + 1) end
		table.insert(waypoints, { name = name, cf = root.CFrame })
		wpName.Text = ""
		saveWaypoints()
		rebuildWaypoints()
	end)
	wpList.Parent = w
	rebuildWaypoints()
end

-- SETTINGS
do
	local m = section(settingsL, "MENU")
	keybind(m, "Menu Key", "MenuKey", function()
		if not Config.MenuKey or Config.MenuKey.EnumType ~= Enum.KeyCode then
			Config.MenuKey = Enum.KeyCode.RightShift
			notify("Prestige", "Menu key must be a keyboard key")
			refreshAll()
		end
	end)
	toggle(m, "Open / close animation", "OpenAnim")
	slider(m, "Menu opacity %", "MenuOpacity", 60, 100, 1, applyOpacity)
	slider(m, "Menu scale %", "MenuScale", 70, 130, 1, applyScale)
	toggle(m, "Notifications", "Notify")
	local b = section(settingsL, "MOTION BLUR")
	toggle(b, "Blur game view with the menu", "MenuBlur", applyBlur)
	cycle(b, "Blur mode", "BlurMode", { "While Open", "Pulse" }, applyBlur)
	slider(b, "Blur amount", "BlurSize", 2, 40, 1, applyBlur)
	slider(b, "Blur fade time (s)", "BlurFade", 0, 2, 0.05)
	local sn = section(settingsR, "MENU SNOW")
	toggle(sn, "Snow inside the menu", "Snow")
	slider(sn, "Snowflakes", "SnowAmount", 0, 120, 1)
	slider(sn, "Snow speed", "SnowSpeed", 0.2, 3, 0.1)
	local ss = section(settingsR, "SCREEN SNOW")
	toggle(ss, "Snow over the whole screen", "ScreenSnow")
	slider(ss, "Snowflakes", "ScreenSnowAmount", 0, 200, 1)
	slider(ss, "Snow speed", "ScreenSnowSpeed", 0.2, 3, 0.1)
	local g = section(settingsR, "GENERAL")
	button(g, "Reset menu position", function()
		menuHome = MENU_HOME
		tw(main, 0.2, { Position = menuHome })
	end)
	button(g, "Unload Prestige", function() if unload then unload() end end)
end

-- CONFIGS
do
	local cfgSelected, cfgNameBox, cfgListFrame, autoLbl
	local s = section(configsL, "SAVE / LOAD")
	cfgNameBox = textbox(s, "Config name", 24, false)
	local function rebuildConfigList()
		for _, c in ipairs(cfgListFrame:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
		local auto = getAutoload()
		for _, name in ipairs(listConfigs()) do
			local b = makeButton(cfgListFrame, name .. ((auto == name) and "   (autoload)" or ""), function()
				cfgSelected = name
				cfgNameBox.Text = name
				rebuildConfigList()
			end)
			b.Name = name
			b.Size = UDim2.new(1, -6, 0, 24)
			setActive(b, name == cfgSelected)
		end
		if autoLbl then
			autoLbl.Text = fsOk and ("Autoload: " .. (auto or "none")) or "Autoload needs file access"
		end
	end
	local function currentName()
		local n = cleanName(cfgNameBox.Text)
		if n == "" and cfgSelected then n = cfgSelected end
		return n
	end
	button(s, "Save (current settings)", function()
		local n = currentName()
		if n == "" then notify("Configs", "Type a config name first") return end
		if saveConfig(n) then cfgSelected = n notify("Configs", "Saved: " .. n)
		else notify("Configs", "Couldn't save") end
		rebuildConfigList()
	end)
	button(s, "Load selected", function()
		local n = currentName()
		if n == "" then notify("Configs", "Select or type a config name") return end
		if loadConfig(n) then notify("Configs", "Loaded: " .. n) else notify("Configs", "Couldn't load: " .. n) end
	end)
	button(s, "Delete selected", function()
		local n = currentName()
		if n == "" then return end
		if deleteConfig(n) then
			notify("Configs", "Deleted: " .. n)
			if cfgSelected == n then cfgSelected = nil end
			cfgNameBox.Text = ""
		else
			notify("Configs", "Couldn't delete")
		end
		rebuildConfigList()
	end)
	cfgListFrame = Instance.new("ScrollingFrame")
	cfgListFrame.Size = UDim2.new(1, 0, 0, 120)
	cfgListFrame.BackgroundColor3 = C.bg
	cfgListFrame.BorderSizePixel = 0
	cfgListFrame.ScrollBarThickness = 3
	cfgListFrame.CanvasSize = UDim2.new()
	cfgListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	cfgListFrame.LayoutOrder = nextOrder()
	cfgListFrame.Parent = s
	corner(cfgListFrame, 5)
	local cl = Instance.new("UIListLayout", cfgListFrame)
	cl.Padding = UDim.new(0, 4)
	cl.SortOrder = Enum.SortOrder.Name
	local cp = Instance.new("UIPadding", cfgListFrame)
	cp.PaddingTop, cp.PaddingLeft = UDim.new(0, 4), UDim.new(0, 4)
	button(s, "Refresh list", rebuildConfigList)
	local ie = section(configsR, "IMPORT / EXPORT")
	local box = textbox(ie, "Paste a config here to import", 150, true)
	button(ie, "Export current -> box + clipboard", function()
		local json = serialize()
		box.Text = json
		if setclipboard then pcall(setclipboard, json) notify("Configs", "Exported and copied to clipboard")
		else notify("Configs", "Exported to the box") end
	end)
	button(ie, "Import from box", function()
		if box.Text == "" then notify("Configs", "Paste a config into the box first") return end
		if deserialize(box.Text) then notify("Configs", "Imported config") else notify("Configs", "That isn't a valid config") end
	end)
	button(ie, "Reset to defaults", function() resetDefaults() notify("Configs", "Settings reset to defaults") end)
	local au = section(configsR, "AUTOLOAD")
	autoLbl = label(au, "")
	button(au, "Autoload selected on start", function()
		local n = currentName()
		if n == "" then notify("Configs", "Select a config first") return end
		if setAutoload(n) then notify("Configs", "Autoload: " .. n) else notify("Configs", "Autoload needs file access") end
		rebuildConfigList()
	end)
	button(au, "Clear autoload", function() setAutoload(nil) rebuildConfigList() end)
	rebuildConfigList()
	local auto = getAutoload()
	if auto then loadConfig(auto) end
end

showTab("Combat", true)
refreshAll()
applyOpacity()
applyScale()
setMenu(true)

------------------------------------------------------------------
-- Player events
------------------------------------------------------------------
bind(Players.PlayerAdded, function() rebuildPlayers() end)
bind(Players.PlayerRemoving, function(leaving)
	highlighted[leaving], targeted[leaving], whitelist[leaving] = nil, nil, nil
	if leaving == stickyPlr then setLock(false) end
	if leaving == selPlr then selPlr = nil end
	if leaving == spectating then stopSpectate() end
	if highlights[leaving] then highlights[leaving]:Destroy() highlights[leaving] = nil end
	restoreHitbox(leaving)
	hitboxOriginals[leaving] = nil
	removeDraw(leaving)
	task.defer(rebuildPlayers)
end)
rebuildPlayers()

------------------------------------------------------------------
-- Input
------------------------------------------------------------------
local function matches(input, bind_)
	if not bind_ then return false end
	if bind_.EnumType == Enum.KeyCode then return input.KeyCode == bind_ end
	return input.UserInputType == bind_
end

bind(UIS.InputBegan, function(input, gpe)
	if listening then
		local t = input.UserInputType
		local l = listening
		if t == Enum.UserInputType.Keyboard then
			Config[l.key] = (input.KeyCode ~= Enum.KeyCode.Escape) and input.KeyCode or nil
		elseif t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.MouseButton2
			or t == Enum.UserInputType.MouseButton3 then
			Config[l.key] = t
		else
			return
		end
		listening = nil
		l.upd()
		if l.onChange then l.onChange() end
		return
	end
	if gpe or UIS:GetFocusedTextBox() then return end
	if input.KeyCode == Config.MenuKey then
		setMenu(not menuOpen)
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		mouseHeld = true
		if Config.ClickTP and UIS:IsKeyDown(Enum.KeyCode.LeftControl) and not menuOpen then
			local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
			if root then
				local loc = UIS:GetMouseLocation()
				local ray = camera:ViewportPointToRay(loc.X, loc.Y)
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { lp.Character }
				local res = workspace:Raycast(ray.Origin, ray.Direction * 5000, params)
				if res then root.CFrame = CFrame.new(res.Position + Vector3.new(0, 3, 0)) end
			end
		end
	end
	if matches(input, Config.LockKey) and Config.LockAimbot then
		if Config.LockBindMode == "Hold" then setLock(true) else setLock(not lockActive) end
	end
	if matches(input, Config.SilentKey) and Config.SilentAim then
		if Config.SilentBindMode == "Hold" then setSilent(true) else setSilent(not silentActive) end
	end
	if matches(input, Config.AutoClickKey) then
		if Config.AutoClickBindMode == "Hold" then
			autoClickActive = true
		else
			autoClickActive = not autoClickActive
			notify("Prestige", "Autoclicker " .. (autoClickActive and "ON" or "OFF"))
		end
	end
	if matches(input, Config.TriggerKey) then
		if Config.TriggerMode == "Hold" then
			trigHeld = true
		elseif Config.TriggerMode == "Toggle" then
			trigToggled = not trigToggled
			notify("Prestige", "Triggerbot " .. (trigToggled and "ON" or "OFF"))
		end
	end
	if matches(input, Config.ESPKey) then
		Config.ESP = not Config.ESP
		refreshAll()
		notify("Prestige", "ESP " .. (Config.ESP and "ON" or "OFF"))
	end
	if matches(input, Config.SpeedKey) then
		Config.Speedwalk = not Config.Speedwalk
		refreshAll()
		notify("Prestige", "Speedwalk " .. (Config.Speedwalk and "ON" or "OFF"))
	end
	if matches(input, Config.FlyKey) then
		Config.Fly = not Config.Fly
		if not Config.Fly then
			local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
			if h then h.PlatformStand = false end
		end
		refreshAll()
		notify("Prestige", "Fly " .. (Config.Fly and "ON" or "OFF"))
	end
	if matches(input, Config.NoclipKey) then
		Config.Noclip = not Config.Noclip
		refreshAll()
		notify("Prestige", "Noclip " .. (Config.Noclip and "ON" or "OFF"))
	end
	if matches(input, Config.DesyncKey) then
		toggleDesync()
	end
end)

bind(UIS.InputEnded, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		mouseHeld = false
		rapidBurstActive = false
	end
	if matches(input, Config.LockKey) and Config.LockBindMode == "Hold" then setLock(false) end
	if matches(input, Config.SilentKey) and Config.SilentBindMode == "Hold" then setSilent(false) end
	if matches(input, Config.AutoClickKey) and Config.AutoClickBindMode == "Hold" then autoClickActive = false end
	if matches(input, Config.TriggerKey) and Config.TriggerMode == "Hold" then trigHeld = false end
end)

------------------------------------------------------------------
-- Main loop
------------------------------------------------------------------
local fpsCount, fpsTimer, fpsVal = 0, 0, 60
local snowT = 0

bind(RunService.RenderStepped, function(dt)
	snowT += dt
	fpsCount += 1
	fpsTimer += dt
	if fpsTimer >= 0.5 then
		fpsVal = math.floor(fpsCount / fpsTimer + 0.5)
		fpsCount, fpsTimer = 0, 0
		if Config.StatsHUD then
			local ping = 0
			pcall(function()
				local ok, stat = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
				if ok and stat then ping = math.floor(stat) end
			end)
			statsLbl.Text = "FPS " .. fpsVal .. "   Ping " .. ping .. "ms   Players " .. #Players:GetPlayers()
		end
	end
	statsLbl.Visible = Config.StatsHUD

	if Config.HitboxExpander then updateHitboxes() else restoreAllHitboxes() end

	-- Autoclicker
	if autoClickActive and Config.AutoClicker then
		autoClickTick()
	end

	-- Rapid fire
	if mouseHeld and Config.RapidFire and not menuOpen then
		local now = tick()
		local interval = 1 / Config.FireRate
		interval = jitter(interval, interval * Config.AutoClickJitter)
		if now - lastShot >= interval then
			lastShot = now
			local target = stickyPlr or pickSilentTarget()
			if Config.RapidFireBurst then startRapidBurst(target) else rapidFireTick(target) end
		end
	end

	-- Lock aim
	if lockActive and Config.LockAimbot and not menuOpen then
		local origin = camera.ViewportSize / 2
		local target
		if Config.LockSticky and stickyPlr and stickyPlr.Character then
			local hum = stickyPlr.Character:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then target = stickyPlr else setLock(false) end
		end
		if not target then
			target = pickLockTarget(origin, Config.LockFOVRadius)
			if target and Config.LockSticky then stickyPlr = target end
		end
		if target and target.Character then
			local part = getPart(target.Character, origin, Config.LockHitPart)
			if part then
				local pos = part.Position
				if Config.LockPrediction then
					local root = target.Character:FindFirstChild("HumanoidRootPart")
					if root then pos = pos + root.Velocity * Config.LockPredictionAmount end
				end
				pos = pos + Vector3.new(0, Config.LockYOffset, 0)
				if Config.LockAimType == "Camera" then
					local smooth = 1
					if Config.LockSmoothness > 0 then
						smooth = math.clamp(1 - Config.LockSmoothness / 100, 0.01, 1)
					end
					camera.CFrame = camera.CFrame:Lerp(CFrame.new(camera.CFrame.Position, pos), smooth)
				else
					local screen = camera:WorldToViewportPoint(pos)
					if screen.Z > 0 and mousemoverel then
						local center = camera.ViewportSize / 2
						pcall(mousemoverel, screen.X - center.X, screen.Y - center.Y)
					end
				end
			end
		end
	end

	-- Silent aim: fires on any target in FOV
	if silentActive and Config.SilentAim and not menuOpen then
		local target = pickSilentTarget()
		if target then
			if Config.SilentAutoFire or mouseHeld then
				local now = tick()
				if now - lastShot >= 0.05 then
					lastShot = now
					fireAtTarget(target)
				end
			end
		end
	end

	-- Triggerbot
	local trigOn = Config.TriggerBot and not menuOpen and not spectating
	if trigOn then
		local active = Config.TriggerMode == "Always" or trigHeld or trigToggled
		if active then
			local now = tick()
			if now - lastTrig >= (Config.TriggerInterval / 1000) then
				local target = triggerTarget()
				if target then
					if not trigAcquired then
						trigAcquired = target
						task.delay(Config.TriggerDelay / 1000, function()
							if trigAcquired ~= target then return end
							local tool = getGunHandle()
							if Config.TriggerNeedTool and not tool then return end
							if not menuOpen then fireAtTarget(target) end
							lastTrig = tick()
						end)
					end
				else
					trigAcquired = nil
				end
			end
		end
	end

	-- Lock FOV circle
	local lockFov = Config.LockShowFOV and Config.LockAimbot
	lockCircle.Visible = lockFov
	if lockFov then
		local r = Config.LockFOVRadius
		lockCircle.Size = UDim2.fromOffset(r * 2, r * 2)
		lockCircle.Position = UDim2.fromOffset(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
		lockStroke.Thickness = Config.LockFOVThickness
		lockStroke.Color = (lockActive and stickyPlr) and Config.LockFOVTargetColor or Config.LockFOVIdleColor
	end

	-- Silent FOV circle
	local silentFov = Config.SilentShowFOV and Config.SilentAim
	silentCircle.Visible = silentFov
	if silentFov then
		local r = Config.SilentFOVRadius
		silentCircle.Size = UDim2.fromOffset(r * 2, r * 2)
		local origin
		if Config.SilentUseMouseClosest then
			local m = UIS:GetMouseLocation()
			origin = Vector2.new(m.X, m.Y)
		else
			origin = camera.ViewportSize / 2
		end
		silentCircle.Position = origin
		silentStroke.Thickness = Config.SilentFOVThickness
		local hasTarget = silentActive and pickSilentTarget()
		silentStroke.Color = hasTarget and Config.SilentFOVTargetColor or Config.SilentFOVIdleColor
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= lp then drawPlayer(plr) end
	end

	updateCrosshair()

	radar.Visible = Config.Radar
	if Config.Radar then
		radar.Size = UDim2.fromOffset(Config.RadarSize, Config.RadarSize)
		local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if myRoot then
			local myPos = myRoot.Position
			local myLook = camera.CFrame.LookVector
			local myRight = camera.CFrame.RightVector
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= lp and plr.Character then
					local root = plr.Character:FindFirstChild("HumanoidRootPart")
					if root then
						local delta = root.Position - myPos
						local dist = delta.Magnitude
						if dist <= Config.RadarRange then
							local rel = Vector3.new(delta:Dot(myRight), -delta:Dot(myLook), 0)
							local norm = rel / Config.RadarRange
							local dot = radarDots[plr]
							if not dot then
								dot = Instance.new("Frame")
								dot.Size = UDim2.fromOffset(4, 4)
								dot.AnchorPoint = Vector2.new(0.5, 0.5)
								dot.BackgroundColor3 = Config.RadarColor
								dot.BorderSizePixel = 0
								dot.Parent = radar
								corner(dot, 999)
								radarDots[plr] = dot
							end
							dot.Position = UDim2.fromScale(0.5 + norm.X * 0.5, 0.5 + norm.Y * 0.5)
							dot.Visible = true
						elseif radarDots[plr] then
							radarDots[plr].Visible = false
						end
					end
				end
			end
		end
	end

	syncWorld()
	menuSnow.update(dt, snowT, Config.Snow, Config.SnowAmount, Config.SnowSpeed)
	screenSnow.update(dt, snowT, Config.ScreenSnow, Config.ScreenSnowAmount, Config.ScreenSnowSpeed)

	kbLbl.Visible = Config.KeybindHUD
	if Config.KeybindHUD then
		local lines = {}
		local function add(name, key, on)
			if key then
				table.insert(lines, (on and "[ON] " or "[--] ") .. name .. " = " .. key.Name)
			end
		end
		add("Lock", Config.LockKey, Config.LockAimbot and lockActive)
		add("Silent", Config.SilentKey, Config.SilentAim and silentActive)
		add("Autoclick", Config.AutoClickKey, Config.AutoClicker and autoClickActive)
		add("Triggerbot", Config.TriggerKey, Config.TriggerBot and (trigHeld or trigToggled or Config.TriggerMode == "Always"))
		add("ESP", Config.ESPKey, Config.ESP)
		add("Speed", Config.SpeedKey, Config.Speedwalk)
		add("Fly", Config.FlyKey, Config.Fly)
		add("Noclip", Config.NoclipKey, Config.Noclip)
		add("Desync", Config.DesyncKey, desyncActive)
		kbLbl.Text = table.concat(lines, "\n")
	end

	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum and root then
		if Config.Speedwalk and not desyncActive then
			if Config.SpeedMode == "WalkSpeed" then
				hum.WalkSpeed = Config.Speed
			else
				local moveDir = hum.MoveDirection
				if moveDir.Magnitude > 0.05 then
					local base = 16
					local extra = Config.Speed - base
					root.CFrame = root.CFrame + moveDir * extra * dt
				end
			end
		elseif not Config.Speedwalk then
			if hum.WalkSpeed == Config.Speed and Config.SpeedMode == "WalkSpeed" then
				hum.WalkSpeed = 16
			end
		end
		if Config.JumpOn then
			hum.UseJumpPower = true
			hum.JumpPower = Config.JumpPower
		end
		if Config.Fly then
			hum.PlatformStand = true
			local move = Vector3.new()
			if UIS:IsKeyDown(Enum.KeyCode.W) then move += camera.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.S) then move -= camera.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.A) then move -= camera.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.D) then move += camera.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
			if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
			if move.Magnitude > 0 then move = move.Unit end
			root.Velocity = move * Config.FlySpeed
		end
		if Config.Noclip then
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
			end
		end
	end
end)

bind(RunService.Heartbeat, function()
	if Config.InfJump then
		local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum:GetState() ~= Enum.HumanoidStateType.Jumping and hum:GetState() ~= Enum.HumanoidStateType.Freefall then
			if UIS:IsKeyDown(Enum.KeyCode.Space) then
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end
	end
end)

bind(Players.LocalPlayer.CharacterAdded, function()
	stopDesync()
	restoreAllHitboxes()
end)

bind(Players.LocalPlayer.Idled, function()
	if Config.AntiAFK then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end)

unload = function()
	stopDesync()
	restoreAllHitboxes()
	for _, c in ipairs(conns) do c:Disconnect() end
	conns = {}
	for plr, h in pairs(highlights) do if h then h:Destroy() end end
	for plr in pairs(espDraw) do removeDraw(plr) end
	if cross then for _, o in ipairs(cross) do pcall(function() o:Remove() end) end end
	resetSky()
	restoreFog()
	Lighting.Brightness = origLighting.Brightness
	Lighting.Ambient = origLighting.Ambient
	Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
	Lighting.GlobalShadows = origLighting.GlobalShadows
	camera.FieldOfView = origFOV
	workspace.Gravity = origGravity
	if blur then blur:Destroy() end
	local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = 16
		hum.PlatformStand = false
	end
	if setfpscap then pcall(setfpscap, 0) end
	if gui then gui:Destroy() end
	notify("Prestige", "Unloaded")
end