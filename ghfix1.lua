--!nocheck
pcall(function() print("[BUTO] Memulai skrip (Waypoint Jembatan + Hold Durga Sampai Spawn + Srigala Kresna Stop Next WP + Save/Resume Titik + Reward All)...") end)

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local _, VIM = pcall(function() return game:GetService("VirtualInputManager") end)
local _, VirtualUser = pcall(function() return game:GetService("VirtualUser") end)

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 15)

local PANEL_W = 210
local MIN_H = 112
local MAX_H = 520
local TITLE_H = 24
local TAB_H = 24
local CARD_GAP = 4
local HDR_H = 16
local BTN_H = 22
local TXT_SZ = 11

local SPAWN_ORIGIN_POS = Vector3.new(0.0, 204.5, 0.0)
local SPAWN_TRIGGER_RADIUS = 45

local WAYPOINT_SCAN_RADIUS = 300
local WAYPOINT_ARRIVE_DIST = 22
local WAYPOINT_CLEAR_DELAY = 2.5
local TELEPORT_DELAY_DURATION = 11.5
local SPAWN_RESUME_COOLDOWN = 1.5

local DUNGEON_WAYPOINTS = {
	Vector3.new(434.0, 220.2, -88.1),
	Vector3.new(806.4, 239.3, 78.6),
	Vector3.new(1209.5, 256.6, -98.9),
	Vector3.new(1528.6, 282.6, -494.9),
	Vector3.new(1489.0, 304.4, -902.0),
	Vector3.new(1114.5, 351.8, -1183.1),
	Vector3.new(721.3, 351.4, -1091.5),
	Vector3.new(441.1, 347.2, -1249.6), -- Jembatan 1
	Vector3.new(156.0, 380.6, -1434.8),
	Vector3.new(-276.8, 397.6, -1311.9),
	Vector3.new(-620.0, 449.3, -1533.3),
	Vector3.new(-1008.4, 453.5, -1389.0),
	Vector3.new(-1409.0, 471.9, -1600.0),
	Vector3.new(-1717.4, 498.4, -1335.9),
	Vector3.new(-1614.6, 524.5, -926.2),
	Vector3.new(-1251.4, 577.3, -757.5),
	Vector3.new(-884.6, 579.4, -892.2),
	Vector3.new(-561.0, 616.4, -667.5),
	Vector3.new(-360.5, 644.0, -215.8),
	Vector3.new(-720.9, 667.4, -63.7),
	Vector3.new(-1104.8, 692.1, -210.0),
	Vector3.new(-1518.8, 716.1, -86.6),
	Vector3.new(-1282.0, 817.0, 429.0), -- Jembatan 2
	Vector3.new(-1571.4, 822.4, 360.2),
	Vector3.new(-1970.4, 793.4, 395.9),
	Vector3.new(-2201.3, 789.9, 47.3),
	Vector3.new(-1904.2, 740.4, -268.7),
	Vector3.new(-933.7, 844.9, 529.4),
	Vector3.new(-541.3, 874.3, 437.5),
	Vector3.new(-217.6, 920.2, 608.4),
	Vector3.new(-350.0, 925.3, 963.8),
	Vector3.new(-741.6, 953.6, 902.9),
	Vector3.new(-1143.4, 977.4, 983.6),
	Vector3.new(-1534.0, 1032.6, 891.6),
	Vector3.new(-1806.2, 1059.8, 1188.0),
	Vector3.new(-1454.7, 1062.5, 1385.3),
	Vector3.new(-1034.5, 1101.4, 1482.6), -- Bathari Durga
}

local DURGA_PEAK_POS = DUNGEON_WAYPOINTS[#DUNGEON_WAYPOINTS]
local DURGA_PEAK_RADIUS = 85

local cfg = {
	defaultHeight = 9,
	savedHeight = 9,
	height = 9,
	bogadentaHeight = 2,
	penyihirHeight = 8,
	indrajitHeight = 7,
	kumbakarnaHeight = 9,
	dynamicHeight = false,
	prioKumbakarna = true,
	prioIndrajit = true,
	prioSrigala = true,
	slot1Weapon = "",
	kerisPos = Vector2.new(540, 260),
	ultPos = Vector2.new(677, 506),
	autoUlt = true,
	ultCooldown = 1.5,
	ultKey = Enum.KeyCode.R,
	enemyDetectRadius = 3500,
	expandHitbox = true,
	hitboxSize = Vector3.new(14, 18, 14),
	autoDodge = true,
	dodgeKey = Enum.KeyCode.Q,
	dodgeCooldown = 1.1,
	antiFling = true,
	maxLinearVel = 65,
	maxAngularVel = 12,
	fallbackScanInterval = 3.0,
	configFile = "ButoAutoFarm_Configs.json",
}

local KEYWORDS = {
	veg = { "leaf", "leaves", "daun", "grass", "rumput", "bush", "semak", "foliage", "tree", "pohon", "plant", "tanaman", "vine", "fern", "flora", "weed", "moss", "lumut" },
	visual = { "effect", "efek", "vfx", "aura", "glow", "spark", "smoke", "asap", "debris", "puing", "rock", "batu", "flower", "bunga", "petal", "kelopak", "cloud", "awan", "dust", "debu", "ember", "magic", "sihir", "shockwave", "ring", "beam", "trail", "particle" },
	excluded = { "animrig", "anim_rig", "animationrig", "animation_rig", "rig_anim", "riganim", "riganimasi", "rig_animasi", "dummy", "viewmodel", "view_model", "previewrig", "preview_rig", "boneka latihan", "bonekalatihan", "boneka_latihan", "boneka", "latihan", "training dummy", "training_dummy", "trainingdummy", "practice dummy", "practice_dummy", "practicedummy", "punching bag", "punching_bag" },
	durgaArea = { "gapura_batharidurga", "batharidurga", "gapura bathari durga", "gapura_bathari_durga", "gapurabatharidurga", "bathari durga", "bathari_durga", "pasetran durga", "pasetran_durga", "pasetrandurga", "pasetran", "durga" },
}

local routeState = {
	index = 1,
	savedIndex = 1,
	lastVisitedIndex = 1,
	clearedAt = nil,
	teleportDelayUntil = 0,
	teleportDelayReason = "",
	armedForLastEnemy = false,
	lastEnemyModel = nil,
	lastEnemyHum = nil,
	lastSpawnResumeClock = 0,
}

local srigalaHoldState = {
	activeModel = nil,
	activeHum = nil,
	resumeIndex = nil,
}

local durgaWatchState = {
	lastAksi = nil,
	lastAksiDur = nil,
	lastDodgeClock = 0,
}

local state = {
	mode = "tengah",
	running = false,
	closed = false,
	elapsed = 0,
	lastTick = nil,
	statusLine = "Status: Idle",
	activeModel = nil,
	activePart = nil,
	lastSlotKey = 0,
	lastUlt = 0,
	lastDodge = 0,
	lastHealth = nil,
	lockedSlot1 = nil,
	lastExpandedModel = nil,
	lastEnemyCache = 0,
	lastFallbackScan = 0,
	cachedUltRemote = nil,
	lastHbDodge = 0,
	selectedConfig = "Default",
	lastLocName = nil,
	lastLocLog = 0,
	pvpStatus = "UNKNOWN",
	prevPvpStatus = nil,
	pvpSource = "-",
	lastPvpLog = 0,
	durgaDefeatedPvpOn = false,
	lastRewardText = "-",
	rewardHistory = {},
	minimizedMode = false,
	bathariDurgaDefeated = false,
	holdUntilSpawn = false,
	spawnResetDoneForVisit = false,
	chestClaimedThisOpening = false,
	lastRewardStamp = 0,
	lastRecordedRewardNorm = "",
	pendingRewardCandidate = nil,
	pendingRewardObj = nil,
	pendingRewardToken = 0,
	lastAliveLocCacheClock = 0,
	cachedAliveLocs = {},
	lastGuiStagePoll = 0,
	cachedGuiStage = nil,
	collisionDisabledActive = false,
	fpsEnabled = false,
	origShadows = nil,
	origFogEnd = nil,
	origFogStart = nil,
	origDiff = nil,
	origSpec = nil,
	origTerrainDeco = nil,
	origWaterWave = nil,
	origWaterRefl = nil,
	fpsQueue = {},
	fpsQueueIdx = 1,
	fpsWorkerRunning = false,
	logPosLast = nil,
	logPosPrint = 0,
	logNoChar = false,
	logStageSig = nil,
	logStagePoll = 0,
	logS1Sig = nil,
	logS1Print = 0,
	logDelaySig = nil,
	logDelayClock = 0,
}

local collections = {
	connections = {},
	configListConnections = {},
	charConnections = {},
	subMenuControllers = {},
	expandedPartsCache = {},
	savedCharCollide = {},
	cachedEnemyEntries = {},
	trackedHumanoids = {},
	fpsEffects = {},
	fpsVeg = {},
	fpsMats = {},
	hookedRewardObjects = setmetatable({}, { __mode = "k" }),
	configsStore = { activeName = "Default", items = {} },
}

local ui = {}
local app = {}

local function getMyChar()
	local c = player.Character
	if not c then
		return nil, nil, nil
	end
	local hrp = c:FindFirstChild("HumanoidRootPart")
	local hum = c:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		if hrp and hrp.Parent then
			hrp.Anchored = false
		end
		return nil, nil, nil
	end
	return c, hrp, hum
end

local function isNearSpawnOrigin(hrp)
	return hrp and hrp.Parent and (hrp.Position - SPAWN_ORIGIN_POS).Magnitude <= SPAWN_TRIGGER_RADIUS
end

local function setStatusText(txt)
	if type(txt) == "string" and txt ~= "" then
		state.statusLine = txt
	end
	if app and app.renderStatusPanel then
		app.renderStatusPanel()
	end
end

local function bindClick(btn, fn)
	if not btn then
		return
	end
	btn.Active = true
	if btn:IsA("TextButton") or btn:IsA("ImageButton") then
		btn.AutoButtonColor = true
	end
	local busy = false
	table.insert(collections.connections, btn.Activated:Connect(function()
		if busy then
			return
		end
		busy = true
		pcall(fn)
		task.delay(0.08, function()
			busy = false
		end)
	end))
end

local function hasKeyword(nameLower, list)
	if not nameLower or nameLower == "" then
		return false
	end
	for _, kw in ipairs(list) do
		if string.find(nameLower, kw, 1, true) then
			return true
		end
	end
	return false
end

local function isExcludedTarget(model, hum)
	if not model then
		return true
	end
	local n = model.Name:lower()
	return hasKeyword(n, KEYWORDS.excluded)
		or n == "rig"
		or string.sub(n, 1, 4) == "rig_"
		or string.sub(n, -4) == "_rig"
		or model:GetAttribute("IsAnimRig") == true
		or model:GetAttribute("AnimRig") == true
		or model:GetAttribute("IsDummy") == true
		or (hum and (hum:GetAttribute("IsAnimRig") == true or hum:GetAttribute("AnimRig") == true or hum:GetAttribute("IsDummy") == true))
end

local function isBathariDurgaModel(m)
	if not m or not m.Parent or isExcludedTarget(m, nil) then
		return false
	end
	if m:GetAttribute("DungeonFinalBoss") == true or m:GetAttribute("BathariDurga") == true then
		return true
	end
	local n = m.Name:lower()
	if n == "bathari durga" or string.find(n, "bathari", 1, true) or string.find(n, "durga", 1, true) then
		local musuhFolder = Workspace:FindFirstChild("Musuh")
		if not musuhFolder or m:IsDescendantOf(musuhFolder) then
			return true
		end
	end
	return false
end

local function isSrigalaKresnaModel(model)
	if not model or not model.Parent or isExcludedTarget(model, nil) then
		return false
	end
	local jenis = tostring(model:GetAttribute("Jenis") or ""):lower()
	local rig = tostring(model:GetAttribute("Rig") or ""):lower()
	if jenis == "srigala_kresna" or string.find(jenis, "srigala", 1, true) or string.find(rig, "srigala", 1, true) then
		return true
	end
	local n = model.Name:lower()
	return string.find(n, "serigala kresna", 1, true) ~= nil
		or string.find(n, "srigala kresna", 1, true) ~= nil
end

local function hasAliveBathariDurga()
	local musuhFolder = Workspace:FindFirstChild("Musuh")
	if musuhFolder then
		for _, child in ipairs(musuhFolder:GetChildren()) do
			if isBathariDurgaModel(child) then
				local hum = child:FindFirstChildOfClass("Humanoid") or child:FindFirstChildWhichIsA("Humanoid", true)
				if hum and hum.Health > 0 then
					return true, child
				end
			end
		end
	end
	for _, entry in ipairs(collections.cachedEnemyEntries) do
		if entry.isDurga and entry.model and entry.model.Parent and entry.hum and entry.hum.Health > 0 then
			return true, entry.model
		end
	end
	return false, nil
end

local function getBathariDurgaActiveModel()
	local alive, model = hasAliveBathariDurga()
	if alive and model then
		local hum = model:FindFirstChildOfClass("Humanoid") or model:FindFirstChildWhichIsA("Humanoid", true)
		if hum and hum.Health > 0 then
			return model, hum
		end
	end
	return nil, nil
end

local function isAtDurgaPeakArea(hrp)
	if routeState.index >= #DUNGEON_WAYPOINTS then
		return true
	end
	if hrp and hrp.Parent and (hrp.Position - DURGA_PEAK_POS).Magnitude <= DURGA_PEAK_RADIUS then
		return true
	end
	return false
end

local function formatDurationHMS(totalSec)
	local sec = math.max(0, math.floor(tonumber(totalSec) or 0))
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	local s = sec % 60
	return string.format("%02d:%02d:%02d", h, m, s)
end

local function parseRemainingEnemyFromText(plain)
	if not plain or plain == "" then
		return nil
	end
	local countStr = string.match(plain, "(%d+)%s*musuh%s*tersisa")
		or string.match(plain, "sisa%s*musuh%s*[:%-]?%s*(%d+)")
		or string.match(plain, "musuh%s*tersisa%s*[:%-]?%s*(%d+)")
		or string.match(plain, "sisa%s*[:%-]?%s*(%d+)")
		or string.match(plain, "musuh%s*[:%-]?%s*(%d+)")
	if countStr then
		return tonumber(countStr)
	end
	if string.find(plain, "musuh", 1, true) and (string.find(plain, "habis", 1, true) or string.find(plain, "selesai", 1, true) or string.find(plain, "bersih", 1, true)) then
		return 0
	end
	return nil
end

local function getRemainingDungeonEnemiesFromGui()
	if not playerGui then
		return nil
	end
	local function scanContainer(root)
		for _, desc in ipairs(root:GetDescendants()) do
			if desc:IsA("TextLabel") or desc:IsA("TextButton") then
				local plain = tostring(desc.Text or ""):gsub("<[^>]+>", ""):lower()
				plain = plain:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
				local parsed = parseRemainingEnemyFromText(plain)
				if parsed ~= nil then
					return parsed
				end
			end
		end
		return nil
	end
	local infoGui = playerGui:FindFirstChild("InfoDungeon")
	if infoGui then
		local found = scanContainer(infoGui)
		if found ~= nil then
			return found
		end
	end
	return scanContainer(playerGui)
end

local function logTeleportDelay(tag, remainingSec, reason)
	if state.closed then
		return
	end
	local now = os.clock()
	local sig = string.format("%s|%d|%.1f|%s", tostring(tag), routeState.index, tonumber(remainingSec) or 0, tostring(reason or ""))
	if sig == state.logDelaySig and (now - state.logDelayClock) < 1.0 then
		return
	end
	state.logDelaySig = sig
	state.logDelayClock = now
	pcall(function()
		print(string.format(
			"[BUTO][TP-DELAY][%s] Titik:%d/%d | Sisa:%.1fs | %s",
			tostring(tag),
			routeState.index,
			#DUNGEON_WAYPOINTS,
			math.max(0, tonumber(remainingSec) or 0),
			tostring(reason or "")
		))
	end)
end

local function startTeleportDelay(durationSec, reason)
	if state.holdUntilSpawn or state.bathariDurgaDefeated or srigalaHoldState.activeModel ~= nil or srigalaHoldState.resumeIndex ~= nil then
		return
	end
	local dur = math.max(1, tonumber(durationSec) or TELEPORT_DELAY_DURATION)
	local now = os.clock()
	routeState.teleportDelayUntil = now + dur
	routeState.teleportDelayReason = tostring(reason or "Musuh terakhir kalah")
	routeState.armedForLastEnemy = false
	routeState.lastEnemyModel = nil
	routeState.lastEnemyHum = nil
	logTeleportDelay("START", dur, routeState.teleportDelayReason)
end

local function getActiveTeleportDelayRemaining()
	if state.holdUntilSpawn or state.bathariDurgaDefeated or srigalaHoldState.activeModel ~= nil or srigalaHoldState.resumeIndex ~= nil then
		routeState.teleportDelayUntil = 0
		routeState.teleportDelayReason = ""
		return 0, ""
	end
	local left = (routeState.teleportDelayUntil or 0) - os.clock()
	if left > 0 then
		return left, routeState.teleportDelayReason
	end
	if routeState.teleportDelayUntil > 0 then
		routeState.teleportDelayUntil = 0
		routeState.teleportDelayReason = ""
		logTeleportDelay("DONE", 0, "Jeda teleport selesai")
	end
	return 0, ""
end

local function isDurgaDefeatedContext(hrp, model, remGui)
	if hasAliveBathariDurga() then
		return false
	end
	if isBathariDurgaModel(model) then
		return true
	end
	if isAtDurgaPeakArea(hrp) and (remGui == nil or remGui <= 0) then
		return true
	end
	return false
end

local function clearDurgaDefeatHold()
	state.bathariDurgaDefeated = false
	state.holdUntilSpawn = false
	state.durgaDefeatedPvpOn = false
end

local function activateDurgaDefeatHold(hrp, reasonText)
	if state.closed or isNearSpawnOrigin(hrp) then
		return false
	end
	state.bathariDurgaDefeated = true
	state.holdUntilSpawn = true
	state.activeModel = nil
	state.activePart = nil
	routeState.clearedAt = nil
	routeState.teleportDelayUntil = 0
	routeState.teleportDelayReason = ""
	routeState.armedForLastEnemy = false
	routeState.lastEnemyModel = nil
	routeState.lastEnemyHum = nil
	if hrp and hrp.Parent then
		hrp.Anchored = false
	end
	setStatusText(reasonText or "Bathari Durga kalah -> Hold TP waypoint sampai kembali ke spawn...")
	return true
end

local function trackLastEnemyDefeat(remGui, currentEnemyModel, currentEnemyHum)
	if state.holdUntilSpawn or state.bathariDurgaDefeated then
		return
	end

	if remGui == 1 or isBathariDurgaModel(currentEnemyModel) then
		routeState.armedForLastEnemy = true
		if currentEnemyModel and currentEnemyModel.Parent then
			routeState.lastEnemyModel = currentEnemyModel
			routeState.lastEnemyHum = currentEnemyHum or (currentEnemyModel:FindFirstChildOfClass("Humanoid") or currentEnemyModel:FindFirstChildWhichIsA("Humanoid", true))
		end
		return
	end

	if not routeState.armedForLastEnemy then
		return
	end

	local trackedModel = routeState.lastEnemyModel
	local trackedHum = routeState.lastEnemyHum
	local enemyDefeated = false

	if trackedModel then
		if not trackedModel.Parent then
			enemyDefeated = true
		else
			local h = (trackedHum and trackedHum.Parent) and trackedHum or (trackedModel:FindFirstChildOfClass("Humanoid") or trackedModel:FindFirstChildWhichIsA("Humanoid", true))
			if not h or h.Health <= 0 then
				enemyDefeated = true
			end
		end
	elseif remGui == nil or remGui ~= 1 then
		enemyDefeated = true
	end

	if enemyDefeated then
		routeState.armedForLastEnemy = false
		routeState.lastEnemyModel = nil
		routeState.lastEnemyHum = nil
		local _, myHrp = getMyChar()
		if isDurgaDefeatedContext(myHrp, trackedModel, remGui) then
			activateDurgaDefeatHold(myHrp, "Bathari Durga kalah -> Hold TP waypoint sampai kembali ke spawn...")
			return
		end
		startTeleportDelay(TELEPORT_DELAY_DURATION, string.format("Musuh terakhir kalah (GUI:%s)", tostring(remGui)))
	elseif remGui ~= nil and remGui > 1 then
		routeState.armedForLastEnemy = false
		routeState.lastEnemyModel = nil
		routeState.lastEnemyHum = nil
	end
end

local function tapPos(pos, allowBottomHud)
	if state.closed then
		return
	end
	local cam = Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(540, 960)
	local maxY = allowBottomHud and math.max(120, vp.Y - 12) or math.max(120, math.min(vp.Y * 0.72, vp.Y - 120))
	local targetPos = Vector2.new(math.clamp(pos.X, 20, math.max(80, vp.X - 20)), math.clamp(pos.Y, 40, maxY))
	if VIM then
		pcall(function()
			VIM:SendMouseButtonEvent(targetPos.X, targetPos.Y, 0, true, game, 1)
			VIM:SendMouseButtonEvent(targetPos.X, targetPos.Y, 0, false, game, 1)
		end)
	end
	if VirtualUser then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton1(targetPos)
		end)
	end
end

local function releaseVimKey(kc)
	if VIM and kc then
		pcall(function()
			VIM:SendKeyEvent(false, kc, false, game)
		end)
	end
end

local function releaseVirtualUserKeyR()
	if VirtualUser then
		pcall(function()
			VirtualUser:SetKeyUp("r")
		end)
	end
end

local function pressKeyCode(keyCode)
	if not keyCode then
		return false
	end
	if VIM then
		pcall(function()
			VIM:SendKeyEvent(true, keyCode, false, game)
		end)
		task.delay(0.05, releaseVimKey, keyCode)
		return true
	end
	if VirtualUser then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:SetKeyDown("r")
		end)
		task.delay(0.05, releaseVirtualUserKeyR)
		return true
	end
	return false
end

-- UI Construction
local function mountGui(screenGui)
	local gethuiFn = (typeof(gethui) == "function") and gethui() or nil
	for _, parentTarget in ipairs({ playerGui, gethuiFn, game:GetService("CoreGui") }) do
		if parentTarget then
			local mounted = false
			pcall(function()
				local old = parentTarget:FindFirstChild("ButoAuto")
				if old then
					old:Destroy()
				end
				screenGui.Parent = parentTarget
				mounted = (screenGui.Parent == parentTarget)
			end)
			if mounted then
				return true
			end
		end
	end
	return false
end

ui.gui = Instance.new("ScreenGui")
ui.gui.Name = "ButoAuto"
ui.gui.ResetOnSpawn = false
ui.gui.IgnoreGuiInset = true
ui.gui.DisplayOrder = 2147483647
ui.gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ui.gui.Enabled = true
if not mountGui(ui.gui) then
	warn("[BUTO] Gagal mount ScreenGui.")
	return
end

local function addCorner(inst, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 5)
	c.Parent = inst
	return c
end

local function addPadding(inst, padX, padY)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, padY or 3)
	p.PaddingBottom = UDim.new(0, padY or 3)
	p.PaddingLeft = UDim.new(0, padX or 4)
	p.PaddingRight = UDim.new(0, padX or 4)
	p.Parent = inst
	return p
end

ui.frame = Instance.new("Frame")
ui.frame.Name = "MainMenuFrame"
ui.frame.Size = UDim2.fromOffset(PANEL_W, 134)
ui.frame.AnchorPoint = Vector2.new(0.5, 0.5)
ui.frame.Position = UDim2.new(0.5, 0, 0.5, 0)
ui.frame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
ui.frame.BorderSizePixel = 0
ui.frame.Active = true
ui.frame.Visible = true
ui.frame.ZIndex = 10
ui.frame.Parent = ui.gui
addCorner(ui.frame, 6)

ui.titleBar = Instance.new("Frame")
ui.titleBar.Size = UDim2.new(1, 0, 0, TITLE_H)
ui.titleBar.BackgroundColor3 = Color3.fromRGB(44, 46, 62)
ui.titleBar.BorderSizePixel = 0
ui.titleBar.Active = true
ui.titleBar.ZIndex = 11
ui.titleBar.Parent = ui.frame
addCorner(ui.titleBar, 6)

ui.title = Instance.new("TextLabel")
ui.title.Size = UDim2.new(1, -40, 1, 0)
ui.title.Position = UDim2.new(0, 6, 0, 0)
ui.title.BackgroundTransparency = 1
ui.title.TextColor3 = Color3.fromRGB(255, 255, 255)
ui.title.Text = "BUTO MAIN MENU"
ui.title.TextXAlignment = Enum.TextXAlignment.Left
ui.title.TextTruncate = Enum.TextTruncate.AtEnd
ui.title.Font = Enum.Font.SourceSansBold
ui.title.TextSize = TXT_SZ
ui.title.ZIndex = 12
ui.title.Parent = ui.titleBar

local function makeTopBtn(text, xOffset, bgColor)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(16, TITLE_H - 4)
	b.Position = UDim2.new(1, xOffset, 0, 2)
	b.BackgroundColor3 = bgColor
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.Text = text
	b.Font = Enum.Font.SourceSansBold
	b.TextSize = TXT_SZ
	b.Active = true
	b.ZIndex = 12
	b.Parent = ui.titleBar
	addCorner(b, 3)
	return b
end

ui.miniBtn = makeTopBtn("-", -36, Color3.fromRGB(70, 74, 96))
ui.closeBtn = makeTopBtn("X", -18, Color3.fromRGB(170, 50, 50))

ui.restoreBtn = Instance.new("TextButton")
ui.restoreBtn.Name = "RestoreMenuBtn"
ui.restoreBtn.Size = UDim2.fromOffset(72, 28)
ui.restoreBtn.Position = UDim2.new(0.5, 0, 0, 8)
ui.restoreBtn.AnchorPoint = Vector2.new(0.5, 0)
ui.restoreBtn.BackgroundColor3 = Color3.fromRGB(44, 46, 62)
ui.restoreBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ui.restoreBtn.Text = "menu"
ui.restoreBtn.Font = Enum.Font.SourceSansBold
ui.restoreBtn.TextSize = TXT_SZ
ui.restoreBtn.Active = true
ui.restoreBtn.Visible = false
ui.restoreBtn.ZIndex = 50
ui.restoreBtn.Parent = ui.gui
addCorner(ui.restoreBtn, 6)

ui.menuBar = Instance.new("Frame")
ui.menuBar.Size = UDim2.new(1, -6, 0, TAB_H)
ui.menuBar.Position = UDim2.new(0, 3, 0, TITLE_H + 2)
ui.menuBar.BackgroundColor3 = Color3.fromRGB(30, 31, 42)
ui.menuBar.BorderSizePixel = 0
ui.menuBar.ZIndex = 11
ui.menuBar.Parent = ui.frame
addCorner(ui.menuBar, 4)

ui.menuDungeonHijauBtn = Instance.new("TextButton")
ui.menuDungeonHijauBtn.Size = UDim2.new(0.5, -2, 1, -4)
ui.menuDungeonHijauBtn.Position = UDim2.new(0, 2, 0, 2)
ui.menuDungeonHijauBtn.BackgroundColor3 = Color3.fromRGB(45, 145, 85)
ui.menuDungeonHijauBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ui.menuDungeonHijauBtn.Text = "dungeon hijau"
ui.menuDungeonHijauBtn.Font = Enum.Font.SourceSansBold
ui.menuDungeonHijauBtn.TextSize = TXT_SZ
ui.menuDungeonHijauBtn.Active = true
ui.menuDungeonHijauBtn.ZIndex = 12
ui.menuDungeonHijauBtn.Parent = ui.menuBar
addCorner(ui.menuDungeonHijauBtn, 3)

ui.menuTengahBtn = Instance.new("TextButton")
ui.menuTengahBtn.Size = UDim2.new(0.5, -2, 1, -4)
ui.menuTengahBtn.Position = UDim2.new(0.5, 0, 0, 2)
ui.menuTengahBtn.BackgroundColor3 = Color3.fromRGB(55, 110, 185)
ui.menuTengahBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ui.menuTengahBtn.Text = "tengah"
ui.menuTengahBtn.Font = Enum.Font.SourceSansBold
ui.menuTengahBtn.TextSize = TXT_SZ
ui.menuTengahBtn.Active = true
ui.menuTengahBtn.ZIndex = 12
ui.menuTengahBtn.Parent = ui.menuBar
addCorner(ui.menuTengahBtn, 3)

local contentTopY = TITLE_H + TAB_H + 5
ui.mainContent = Instance.new("ScrollingFrame")
ui.mainContent.Size = UDim2.new(1, -6, 1, -(contentTopY + 3))
ui.mainContent.Position = UDim2.new(0, 3, 0, contentTopY)
ui.mainContent.BackgroundTransparency = 1
ui.mainContent.BorderSizePixel = 0
ui.mainContent.ScrollBarThickness = 3
ui.mainContent.ScrollingDirection = Enum.ScrollingDirection.Y
ui.mainContent.AutomaticCanvasSize = Enum.AutomaticSize.None
ui.mainContent.CanvasSize = UDim2.new(0, 0, 0, 0)
ui.mainContent.Visible = true
ui.mainContent.ZIndex = 11
ui.mainContent.Parent = ui.frame

ui.mainLayout = Instance.new("UIListLayout")
ui.mainLayout.FillDirection = Enum.FillDirection.Vertical
ui.mainLayout.Padding = UDim.new(0, CARD_GAP)
ui.mainLayout.SortOrder = Enum.SortOrder.LayoutOrder
ui.mainLayout.Parent = ui.mainContent

local function makeCollapsibleCard(parent, titleText, expandedHeightPx, orderIdx, accentColor, defaultCollapsed)
	local collapsedHeightPx = HDR_H + 6
	local isCollapsed = (defaultCollapsed == true)

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -2, 0, isCollapsed and collapsedHeightPx or expandedHeightPx)
	card.BackgroundColor3 = Color3.fromRGB(34, 34, 45)
	card.BorderSizePixel = 0
	card.LayoutOrder = orderIdx
	card.ClipsDescendants = true
	card.ZIndex = 12
	card.Parent = parent
	addCorner(card, 5)
	addPadding(card, 4, 3)

	local hdr = Instance.new("TextLabel")
	hdr.Size = UDim2.new(1, -20, 0, HDR_H)
	hdr.BackgroundTransparency = 1
	hdr.TextColor3 = accentColor or Color3.fromRGB(165, 190, 245)
	hdr.Text = titleText
	hdr.TextXAlignment = Enum.TextXAlignment.Left
	hdr.TextTruncate = Enum.TextTruncate.AtEnd
	hdr.Font = Enum.Font.SourceSansBold
	hdr.TextSize = TXT_SZ
	hdr.ZIndex = 13
	hdr.Parent = card

	local subMiniBtn = Instance.new("TextButton")
	subMiniBtn.Size = UDim2.fromOffset(16, HDR_H)
	subMiniBtn.Position = UDim2.new(1, -16, 0, 0)
	subMiniBtn.BackgroundColor3 = Color3.fromRGB(56, 60, 78)
	subMiniBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	subMiniBtn.Text = isCollapsed and "+" or "-"
	subMiniBtn.Font = Enum.Font.SourceSansBold
	subMiniBtn.TextSize = TXT_SZ
	subMiniBtn.Active = true
	subMiniBtn.ZIndex = 14
	subMiniBtn.Parent = card
	addCorner(subMiniBtn, 3)

	local bodyTop = HDR_H + 2
	local body = Instance.new("Frame")
	body.Size = UDim2.new(1, 0, 1, -bodyTop)
	body.Position = UDim2.new(0, 0, 0, bodyTop)
	body.BackgroundTransparency = 1
	body.Visible = not isCollapsed
	body.ZIndex = 13
	body.Parent = card

	local ctrl = {
		card = card,
		body = body,
		expandedHeight = expandedHeightPx,
		collapsedHeight = collapsedHeightPx,
		setCollapsed = function(collapsed)
			isCollapsed = (collapsed == true)
			body.Visible = not isCollapsed
			subMiniBtn.Text = isCollapsed and "+" or "-"
			card.Size = UDim2.new(1, -2, 0, isCollapsed and collapsedHeightPx or expandedHeightPx)
			if app.syncMainMenuHeight then
				app.syncMainMenuHeight()
			end
		end,
		isCollapsed = function()
			return isCollapsed
		end,
	}

	bindClick(subMiniBtn, function()
		if not state.closed then
			ctrl.setCollapsed(not isCollapsed)
		end
	end)

	table.insert(collections.subMenuControllers, ctrl)
	return card, body, ctrl
end

local function collapseAllSubMenus()
	for _, ctrl in ipairs(collections.subMenuControllers) do
		if ctrl and ctrl.setCollapsed then
			ctrl.setCollapsed(true)
		end
	end
	if app.syncMainMenuHeight then
		app.syncMainMenuHeight()
	end
end

local function centerMainMenu()
	if not state.closed and ui.frame and ui.frame.Parent then
		ui.frame.AnchorPoint = Vector2.new(0.5, 0.5)
		ui.frame.Position = UDim2.new(0.5, 0, 0.5, 0)
	end
end

app.syncMainMenuHeight = function()
	if state.closed or not ui.frame or not ui.frame.Parent then
		return
	end
	local totalH = 0
	local visibleCount = 0
	for _, ctrl in ipairs(collections.subMenuControllers) do
		if ctrl and ctrl.card and ctrl.card.Parent and ctrl.card.Visible then
			totalH += ctrl.isCollapsed() and ctrl.collapsedHeight or ctrl.expandedHeight
			visibleCount += 1
		end
	end
	if visibleCount > 1 then
		totalH += (visibleCount - 1) * CARD_GAP
	end
	centerMainMenu()
	ui.frame.Size = UDim2.fromOffset(PANEL_W, math.clamp(contentTopY + 3 + totalH + 4, MIN_H, MAX_H))
	ui.mainContent.CanvasSize = UDim2.new(0, 0, 0, totalH + 2)
end

local _, controlHeightBody = makeCollapsibleCard(ui.mainContent, "AUTO FARM & ATAS", 72, 1, Color3.fromRGB(140, 215, 165), true)
local row2Y = BTN_H + 3

ui.toggleBtn = Instance.new("TextButton")
ui.toggleBtn.Size = UDim2.new(1, 0, 0, BTN_H)
ui.toggleBtn.BackgroundColor3 = Color3.fromRGB(175, 45, 45)
ui.toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ui.toggleBtn.Text = "FARM: OFF"
ui.toggleBtn.Font = Enum.Font.SourceSansBold
ui.toggleBtn.TextSize = TXT_SZ
ui.toggleBtn.Active = true
ui.toggleBtn.ZIndex = 14
ui.toggleBtn.Parent = controlHeightBody
addCorner(ui.toggleBtn, 4)

ui.hMinus = Instance.new("TextButton")
ui.hMinus.Size = UDim2.new(0.22, -2, 0, BTN_H)
ui.hMinus.Position = UDim2.new(0, 0, 0, row2Y)
ui.hMinus.BackgroundColor3 = Color3.fromRGB(72, 76, 98)
ui.hMinus.TextColor3 = Color3.fromRGB(255, 255, 255)
ui.hMinus.Text = "-"
ui.hMinus.Font = Enum.Font.SourceSansBold
ui.hMinus.TextSize = TXT_SZ + 1
ui.hMinus.Active = true
ui.hMinus.ZIndex = 14
ui.hMinus.Parent = controlHeightBody
addCorner(ui.hMinus, 3)

ui.hLabel = Instance.new("TextLabel")
ui.hLabel.Size = UDim2.new(0.56, -2, 0, BTN_H)
ui.hLabel.Position = UDim2.new(0.22, 1, 0, row2Y)
ui.hLabel.BackgroundColor3 = Color3.fromRGB(46, 48, 64)
ui.hLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
ui.hLabel.Text = "ATAS: 9"
ui.hLabel.Font = Enum.Font.SourceSansBold
ui.hLabel.TextSize = TXT_SZ
ui.hLabel.ZIndex = 14
ui.hLabel.Parent = controlHeightBody
addCorner(ui.hLabel, 3)

ui.hPlus = Instance.new("TextButton")
ui.hPlus.Size = UDim2.new(0.22, -2, 0, BTN_H)
ui.hPlus.Position = UDim2.new(0.78, 2, 0, row2Y)
ui.hPlus.BackgroundColor3 = Color3.fromRGB(72, 76, 98)
ui.hPlus.TextColor3 = Color3.fromRGB(255, 255, 255)
ui.hPlus.Text = "+"
ui.hPlus.Font = Enum.Font.SourceSansBold
ui.hPlus.TextSize = TXT_SZ + 1
ui.hPlus.Active = true
ui.hPlus.ZIndex = 14
ui.hPlus.Parent = controlHeightBody
addCorner(ui.hPlus, 3)

local _, fpsBody = makeCollapsibleCard(ui.mainContent, "FPS BOOST", 44, 2, Color3.fromRGB(130, 200, 255), true)
ui.fpsBoostBtn = Instance.new("TextButton")
ui.fpsBoostBtn.Size = UDim2.new(1, 0, 0, BTN_H)
ui.fpsBoostBtn.BackgroundColor3 = Color3.fromRGB(55, 62, 86)
ui.fpsBoostBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ui.fpsBoostBtn.Text = "FPS BOOST: OFF"
ui.fpsBoostBtn.Font = Enum.Font.SourceSansBold
ui.fpsBoostBtn.TextSize = TXT_SZ
ui.fpsBoostBtn.Active = true
ui.fpsBoostBtn.ZIndex = 14
ui.fpsBoostBtn.Parent = fpsBody
addCorner(ui.fpsBoostBtn, 4)

local _, configBody = makeCollapsibleCard(ui.mainContent, "CONFIG", 116, 3, Color3.fromRGB(130, 220, 175), true)
ui.configNameBox = Instance.new("TextBox")
ui.configNameBox.Size = UDim2.new(1, 0, 0, 18)
ui.configNameBox.BackgroundColor3 = Color3.fromRGB(42, 42, 56)
ui.configNameBox.TextColor3 = Color3.fromRGB(255, 255, 255)
ui.configNameBox.PlaceholderText = "Nama config..."
ui.configNameBox.PlaceholderColor3 = Color3.fromRGB(150, 155, 175)
ui.configNameBox.Text = "Default"
ui.configNameBox.ClearTextOnFocus = false
ui.configNameBox.Font = Enum.Font.SourceSans
ui.configNameBox.TextSize = TXT_SZ
ui.configNameBox.ZIndex = 14
ui.configNameBox.Parent = configBody
addCorner(ui.configNameBox, 3)

local function makeCfgActBtn(text, wScale, xScale, xOff, bgColor)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(wScale, -2, 0, 18)
	b.Position = UDim2.new(xScale, xOff, 0, 20)
	b.BackgroundColor3 = bgColor
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.Text = text
	b.Font = Enum.Font.SourceSansBold
	b.TextSize = TXT_SZ
	b.Active = true
	b.ZIndex = 14
	b.Parent = configBody
	addCorner(b, 3)
	return b
end

ui.saveCfgBtn = makeCfgActBtn("Save", 0.34, 0, 0, Color3.fromRGB(45, 135, 88))
ui.editCfgBtn = makeCfgActBtn("Edit", 0.33, 0.34, 1, Color3.fromRGB(170, 128, 35))
ui.delCfgBtn = makeCfgActBtn("Del", 0.33, 0.67, 2, Color3.fromRGB(170, 48, 48))

ui.configScroll = Instance.new("ScrollingFrame")
ui.configScroll.Size = UDim2.new(1, 0, 1, -41)
ui.configScroll.Position = UDim2.new(0, 0, 0, 41)
ui.configScroll.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
ui.configScroll.BorderSizePixel = 0
ui.configScroll.ScrollBarThickness = 2
ui.configScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ui.configScroll.ZIndex = 14
ui.configScroll.Parent = configBody
addCorner(ui.configScroll, 3)

ui.configLayout = Instance.new("UIListLayout")
ui.configLayout.Padding = UDim.new(0, 2)
ui.configLayout.SortOrder = Enum.SortOrder.LayoutOrder
ui.configLayout.Parent = ui.configScroll

local _, statusBody = makeCollapsibleCard(ui.mainContent, "STATUS", 116, 4, Color3.fromRGB(235, 195, 120), true)
ui.infoLabel = Instance.new("TextLabel")
ui.infoLabel.Size = UDim2.new(1, 0, 0, 72)
ui.infoLabel.Position = UDim2.new(0, 0, 0, 0)
ui.infoLabel.BackgroundTransparency = 1
ui.infoLabel.TextColor3 = Color3.fromRGB(235, 235, 240)
ui.infoLabel.Text = "Menu: tengah\nPVP: UNKNOWN\nHadiah: -\nStatus: Idle\nDurasi: 00:00:00"
ui.infoLabel.TextXAlignment = Enum.TextXAlignment.Left
ui.infoLabel.TextYAlignment = Enum.TextYAlignment.Top
ui.infoLabel.TextWrapped = true
ui.infoLabel.Font = Enum.Font.SourceSans
ui.infoLabel.TextSize = TXT_SZ
ui.infoLabel.ZIndex = 14
ui.infoLabel.Parent = statusBody

ui.historyBtn = Instance.new("TextButton")
ui.historyBtn.Size = UDim2.new(1, 0, 0, 18)
ui.historyBtn.Position = UDim2.new(0, 0, 0, 74)
ui.historyBtn.BackgroundColor3 = Color3.fromRGB(68, 92, 148)
ui.historyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ui.historyBtn.Text = "History (0)"
ui.historyBtn.Font = Enum.Font.SourceSansBold
ui.historyBtn.TextSize = TXT_SZ
ui.historyBtn.Active = true
ui.historyBtn.ZIndex = 14
ui.historyBtn.Parent = statusBody
addCorner(ui.historyBtn, 3)

ui.miniStatusFrame = Instance.new("Frame")
ui.miniStatusFrame.Name = "MiniStatusPanel"
ui.miniStatusFrame.Size = UDim2.fromOffset(PANEL_W, 114)
ui.miniStatusFrame.Position = UDim2.fromOffset(12, 44)
ui.miniStatusFrame.AnchorPoint = Vector2.new(0, 0)
ui.miniStatusFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
ui.miniStatusFrame.BorderSizePixel = 0
ui.miniStatusFrame.Active = true
ui.miniStatusFrame.Visible = false
ui.miniStatusFrame.ZIndex = 20
ui.miniStatusFrame.Parent = ui.gui
addCorner(ui.miniStatusFrame, 6)

ui.miniStatusTitleBar = Instance.new("Frame")
ui.miniStatusTitleBar.Size = UDim2.new(1, 0, 0, TITLE_H)
ui.miniStatusTitleBar.BackgroundColor3 = Color3.fromRGB(62, 54, 36)
ui.miniStatusTitleBar.BorderSizePixel = 0
ui.miniStatusTitleBar.ZIndex = 21
ui.miniStatusTitleBar.Parent = ui.miniStatusFrame
addCorner(ui.miniStatusTitleBar, 6)

ui.miniStatusTitle = Instance.new("TextLabel")
ui.miniStatusTitle.Size = UDim2.new(1, -12, 1, 0)
ui.miniStatusTitle.Position = UDim2.new(0, 6, 0, 0)
ui.miniStatusTitle.BackgroundTransparency = 1
ui.miniStatusTitle.TextColor3 = Color3.fromRGB(245, 210, 135)
ui.miniStatusTitle.Text = "STATUS"
ui.miniStatusTitle.TextXAlignment = Enum.TextXAlignment.Left
ui.miniStatusTitle.Font = Enum.Font.SourceSansBold
ui.miniStatusTitle.TextSize = TXT_SZ
ui.miniStatusTitle.ZIndex = 22
ui.miniStatusTitle.Parent = ui.miniStatusTitleBar

ui.miniStatusLabel = Instance.new("TextLabel")
ui.miniStatusLabel.Size = UDim2.new(1, -10, 1, -(TITLE_H + 4))
ui.miniStatusLabel.Position = UDim2.new(0, 5, 0, TITLE_H + 2)
ui.miniStatusLabel.BackgroundTransparency = 1
ui.miniStatusLabel.TextColor3 = Color3.fromRGB(235, 235, 240)
ui.miniStatusLabel.Text = "Menu: tengah\nPVP: UNKNOWN\nHadiah: -\nStatus: Idle\nDurasi: 00:00:00"
ui.miniStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
ui.miniStatusLabel.TextYAlignment = Enum.TextYAlignment.Top
ui.miniStatusLabel.TextWrapped = true
ui.miniStatusLabel.Font = Enum.Font.SourceSans
ui.miniStatusLabel.TextSize = TXT_SZ
ui.miniStatusLabel.ZIndex = 22
ui.miniStatusLabel.Parent = ui.miniStatusFrame

ui.historyFrame = Instance.new("Frame")
ui.historyFrame.Name = "RewardHistoryMenu"
ui.historyFrame.Size = UDim2.fromOffset(PANEL_W, 210)
ui.historyFrame.Position = UDim2.fromOffset(258, 80)
ui.historyFrame.AnchorPoint = Vector2.new(0, 0)
ui.historyFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
ui.historyFrame.BorderSizePixel = 0
ui.historyFrame.Active = true
ui.historyFrame.Visible = false
ui.historyFrame.ZIndex = 20
ui.historyFrame.Parent = ui.gui
addCorner(ui.historyFrame, 6)

ui.histTitleBar = Instance.new("Frame")
ui.histTitleBar.Size = UDim2.new(1, 0, 0, TITLE_H)
ui.histTitleBar.BackgroundColor3 = Color3.fromRGB(48, 56, 82)
ui.histTitleBar.BorderSizePixel = 0
ui.histTitleBar.ZIndex = 21
ui.histTitleBar.Parent = ui.historyFrame
addCorner(ui.histTitleBar, 6)

ui.histTitle = Instance.new("TextLabel")
ui.histTitle.Size = UDim2.new(1, -24, 1, 0)
ui.histTitle.Position = UDim2.new(0, 6, 0, 0)
ui.histTitle.BackgroundTransparency = 1
ui.histTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
ui.histTitle.Text = "HISTORY HADIAH"
ui.histTitle.TextXAlignment = Enum.TextXAlignment.Left
ui.histTitle.Font = Enum.Font.SourceSansBold
ui.histTitle.TextSize = TXT_SZ
ui.histTitle.ZIndex = 22
ui.histTitle.Parent = ui.histTitleBar

ui.histCloseBtn = Instance.new("TextButton")
ui.histCloseBtn.Size = UDim2.fromOffset(16, TITLE_H - 4)
ui.histCloseBtn.Position = UDim2.new(1, -18, 0, 2)
ui.histCloseBtn.BackgroundColor3 = Color3.fromRGB(170, 50, 50)
ui.histCloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ui.histCloseBtn.Text = "X"
ui.histCloseBtn.Font = Enum.Font.SourceSansBold
ui.histCloseBtn.TextSize = TXT_SZ
ui.histCloseBtn.Active = true
ui.histCloseBtn.ZIndex = 22
ui.histCloseBtn.Parent = ui.histTitleBar
addCorner(ui.histCloseBtn, 3)

ui.historyScroll = Instance.new("ScrollingFrame")
ui.historyScroll.Size = UDim2.new(1, -8, 1, -(TITLE_H + 8))
ui.historyScroll.Position = UDim2.new(0, 4, 0, TITLE_H + 4)
ui.historyScroll.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
ui.historyScroll.BorderSizePixel = 0
ui.historyScroll.ScrollBarThickness = 3
ui.historyScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ui.historyScroll.ZIndex = 21
ui.historyScroll.Parent = ui.historyFrame
addCorner(ui.historyScroll, 4)
addPadding(ui.historyScroll, 4, 4)

ui.historyListLayout = Instance.new("UIListLayout")
ui.historyListLayout.FillDirection = Enum.FillDirection.Vertical
ui.historyListLayout.Padding = UDim.new(0, 3)
ui.historyListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ui.historyListLayout.Parent = ui.historyScroll

local function positionMinimizedStatusAndHistory()
	if state.closed then
		return
	end
	local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
	local statusX = math.clamp(12, 4, math.max(4, vp.X - PANEL_W - 4))
	local statusY = math.clamp(44, 4, math.max(4, vp.Y - ui.miniStatusFrame.Size.Y.Offset - 4))
	ui.miniStatusFrame.Position = UDim2.fromOffset(statusX, statusY)

	local histX = statusX + PANEL_W + 8
	local histY = statusY
	if histX + PANEL_W > vp.X - 4 then
		histX = statusX
		histY = math.min(math.max(4, vp.Y - ui.historyFrame.Size.Y.Offset - 4), statusY + ui.miniStatusFrame.Size.Y.Offset + 6)
	end
	ui.historyFrame.Position = UDim2.fromOffset(math.floor(histX), math.floor(histY))
end

app.syncMainMenuHeight()
centerMainMenu()

local function syncMenuTabsUI()
	local isGreen = (state.mode == "dungeon hijau")
	ui.menuDungeonHijauBtn.BackgroundColor3 = isGreen and Color3.fromRGB(45, 145, 85) or Color3.fromRGB(52, 56, 76)
	ui.menuDungeonHijauBtn.TextColor3 = isGreen and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(215, 220, 238)
	ui.menuTengahBtn.BackgroundColor3 = (not isGreen) and Color3.fromRGB(55, 110, 185) or Color3.fromRGB(52, 56, 76)
	ui.menuTengahBtn.TextColor3 = (not isGreen) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(215, 220, 238)
end

local function syncHeightLabel()
	if ui.hLabel and ui.hLabel.Parent then
		ui.hLabel.Text = "ATAS: " .. tostring(cfg.height)
	end
end

local function syncFpsBoostButton()
	if ui.fpsBoostBtn and ui.fpsBoostBtn.Parent then
		ui.fpsBoostBtn.Text = state.fpsEnabled and "FPS BOOST: ON" or "FPS BOOST: OFF"
		ui.fpsBoostBtn.BackgroundColor3 = state.fpsEnabled and Color3.fromRGB(35, 155, 105) or Color3.fromRGB(55, 62, 86)
	end
end

local function updateFarmDurationTracker()
	local now = os.clock()
	if state.running and not state.closed then
		if state.lastTick then
			state.elapsed += math.max(0, now - state.lastTick)
		end
		state.lastTick = now
	else
		state.lastTick = nil
	end
end

app.renderStatusPanel = function()
	if state.closed then
		return
	end
	updateFarmDurationTracker()
	local pvpText = (state.durgaDefeatedPvpOn and state.pvpStatus == "ON") and "ON (PVP->andariwxyz)" or tostring(state.pvpStatus or "UNKNOWN")
	local txt = string.format(
		"Menu: %s\nPVP: %s\nHadiah: %s\n%s\nDurasi: %s",
		state.mode,
		pvpText,
		tostring(state.lastRewardText or "-"),
		state.statusLine,
		formatDurationHMS(state.elapsed)
	)
	if ui.infoLabel and ui.infoLabel.Parent then
		ui.infoLabel.Text = txt
	end
	if ui.miniStatusLabel and ui.miniStatusLabel.Parent then
		ui.miniStatusLabel.Text = txt
	end
end

app.refreshHistoryMenuUI = function()
	if state.closed or not ui.historyScroll or not ui.historyScroll.Parent then
		return
	end
	for _, ch in ipairs(ui.historyScroll:GetChildren()) do
		if ch:IsA("Frame") then
			ch:Destroy()
		end
	end
	local count = #state.rewardHistory
	for idx = count, 1, -1 do
		local entry = state.rewardHistory[idx]
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -4, 0, 26)
		row.BackgroundColor3 = Color3.fromRGB(40, 40, 54)
		row.BorderSizePixel = 0
		row.LayoutOrder = (count - idx) + 1
		row.ZIndex = 22
		row.Parent = ui.historyScroll
		addCorner(row, 3)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -6, 1, 0)
		lbl.Position = UDim2.new(0, 3, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextColor3 = Color3.fromRGB(240, 240, 248)
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextWrapped = true
		lbl.Font = Enum.Font.SourceSans
		lbl.TextSize = TXT_SZ
		lbl.Text = string.format("#%d [%s] %s", idx, tostring(entry.time), tostring(entry.text))
		lbl.ZIndex = 23
		lbl.Parent = row
	end
	ui.historyScroll.CanvasSize = UDim2.new(0, 0, 0, math.max(0, count * 29))
end

-- Zone & Waypoint State
local function resetDungeonRoute(startIndex, resetProgress)
	local idx = math.clamp(startIndex or 1, 1, #DUNGEON_WAYPOINTS)
	routeState.index = idx
	routeState.clearedAt = nil
	routeState.teleportDelayUntil = 0
	routeState.teleportDelayReason = ""
	routeState.armedForLastEnemy = false
	routeState.lastEnemyModel = nil
	routeState.lastEnemyHum = nil
	srigalaHoldState.activeModel = nil
	srigalaHoldState.activeHum = nil
	srigalaHoldState.resumeIndex = nil
	if resetProgress then
		routeState.lastVisitedIndex = idx
		routeState.savedIndex = idx
	end
end

local function saveCurrentWaypointProgress()
	local idx = math.clamp(srigalaHoldState.resumeIndex or routeState.index or routeState.lastVisitedIndex or routeState.savedIndex or 1, 1, #DUNGEON_WAYPOINTS)
	routeState.savedIndex = idx
	routeState.lastVisitedIndex = idx
	routeState.clearedAt = nil
end

local function resetChestRewardLock()
	state.chestClaimedThisOpening = false
	state.pendingRewardCandidate = nil
	state.pendingRewardObj = nil
	state.pendingRewardToken += 1
end

local function resetStateOnReturnToSpawn()
	clearDurgaDefeatHold()
	srigalaHoldState.activeModel = nil
	srigalaHoldState.activeHum = nil
	srigalaHoldState.resumeIndex = nil
	state.lastLocName = nil
	resetChestRewardLock()
end

local function isNearOrAtDurgaLocation(hrp)
	if state.lastLocName and hasKeyword(state.lastLocName:lower(), KEYWORDS.durgaArea) then
		return true
	end
	if hrp and hrp.Parent then
		for _, child in ipairs(Workspace:GetChildren()) do
			if child ~= player.Character and hasKeyword(child.Name:lower(), KEYWORDS.durgaArea) then
				local p = child:IsA("BasePart") and child or (child:IsA("Model") and (child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart")) or nil)
				if p and (hrp.Position - p.Position).Magnitude <= 160 then
					return true
				end
			end
		end
	end
	return false
end

local function parsePvpFlagFromValue(val)
	if type(val) == "boolean" then
		return val and "ON" or "OFF"
	elseif type(val) == "number" then
		return (val ~= 0) and "ON" or "OFF"
	elseif type(val) == "string" then
		local low = val:lower()
		if string.find(low, "off", 1, true) or string.find(low, "disable", 1, true) or string.find(low, "nonaktif", 1, true) or string.find(low, "safe", 1, true) then
			return "OFF"
		elseif string.find(low, "on", 1, true) or string.find(low, "enable", 1, true) or string.find(low, "aktif", 1, true) or string.find(low, "combat", 1, true) then
			return "ON"
		end
	end
	return nil
end

local function detectPvpStatus()
	local wsPvp = Workspace:GetAttribute("PvP")
	if wsPvp ~= nil then
		local parsed = parsePvpFlagFromValue(wsPvp)
		if parsed then
			return parsed, "Attr:Workspace.PvP"
		end
	end
	for _, container in ipairs({ Workspace, player, player.Character }) do
		if container then
			for attrName, attrVal in pairs(container:GetAttributes()) do
				if string.find(tostring(attrName):lower(), "pvp", 1, true) then
					local parsed = parsePvpFlagFromValue(attrVal)
					if parsed then
						return parsed, "Attr:" .. container.Name .. "." .. tostring(attrName)
					end
				end
			end
		end
	end
	return "UNKNOWN", "Workspace.PvP tidak ditemukan"
end

local function logPvpStatusIfChanged(force)
	local now = os.clock()
	if not force and (now - state.lastPvpLog) < 1.2 then
		return
	end
	local status, src = detectPvpStatus()
	if force or status ~= state.pvpStatus or src ~= state.pvpSource then
		local prev = state.pvpStatus
		state.prevPvpStatus = prev
		state.pvpStatus = status
		state.pvpSource = src
		state.lastPvpLog = now
		local _, hrp = getMyChar()
		if isNearSpawnOrigin(hrp) or (status == "OFF" and (prev == "ON" or state.durgaDefeatedPvpOn or state.bathariDurgaDefeated)) then
			resetStateOnReturnToSpawn()
		end
		app.renderStatusPanel()
	end
end

local function getCurrentLocationName(hrp)
	if not hrp or not hrp.Parent then
		return nil
	end
	local attrLoc = player:GetAttribute("Location") or player:GetAttribute("Zone") or player:GetAttribute("Area")
		or (player.Character and (player.Character:GetAttribute("Location") or player.Character:GetAttribute("Zone") or player.Character:GetAttribute("Area")))
	if type(attrLoc) == "string" and attrLoc ~= "" then
		return attrLoc
	end
	return nil
end

-- Chest Reward Listener (Solusi 2)
local function isInsideDurgaChestGui(obj)
	if not obj or not obj.Parent or obj == ui.gui or obj:IsDescendantOf(ui.gui) then
		return false
	end
	local anc = obj.Parent
	while anc and anc ~= playerGui do
		local low = anc.Name:lower()
		if string.find(low, "sinematikpetihadiah", 1, true)
			or string.find(low, "petihadiah", 1, true)
			or string.find(low, "peti_hadiah", 1, true)
			or string.find(low, "peti bathari durga", 1, true)
			or string.find(low, "batharidurga", 1, true)
			or string.find(low, "durga", 1, true)
			or string.find(low, "chest", 1, true)
		then
			return true
		end
		anc = anc.Parent
	end
	return false
end

local function isValidChestReward(rawText)
	local clean = tostring(rawText or ""):gsub("<[^>]+>", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
	if clean == "" or #clean > 45 then
		return nil
	end

	local low = clean:lower()

	-- Abaikan teks keterangan/narasi UI yang bukan nama atau nominal hadiah utama
	if string.find(low, "pemenang", 1, true)
		or string.find(low, "diterima", 1, true)
		or string.find(low, "saldo diperbarui", 1, true)
		or string.find(low, "putaran gratis", 1, true)
		or string.find(low, "untuk mendapatkan", 1, true)
		or string.find(low, "peti anugerah", 1, true)
		or string.find(low, "takdir harta", 1, true)
		or string.find(low, "tersimpan di data peran", 1, true)
		or string.find(low, "klik", 1, true)
		or string.find(low, "tutup", 1, true)
		or string.find(low, "@", 1, true)
		or string.find(clean, "·", 1, true)
	then
		return nil
	end

	-- Abaikan tanda baca/angka kosong yang tidak bermakna
	if string.match(clean, "^[%p%s]+$") or string.match(low, "^%d+$") then
		return nil
	end

	-- Normalisasi Putaran Peran agar bisa digabung dengan pengali 1x-5x
	local multA = string.match(low, "^putaran%s*peran%s*([1-5])%s*x$")
		or string.match(low, "^putaran%s*peran%s*x%s*([1-5])$")
		or string.match(low, "^putaran%s*peran%s*%(([1-5])x?%)$")
	if multA then
		return string.format("Putaran Peran %sx", multA), true
	end

	local multB = string.match(low, "^([1-5])%s*x%s*putaran%s*peran$")
		or string.match(low, "^x%s*([1-5])%s*putaran%s*peran$")
	if multB then
		return string.format("Putaran Peran %sx", multB), true
	end

	if low == "putaran peran" then
		return "Putaran Peran", false
	end

	return clean, true
end

local function findSiblingRewardPair(obj)
	local container = obj and obj.Parent
	local mult = nil
	local detail = nil
	for _ = 1, 3 do
		if not container or container == playerGui then
			break
		end
		for _, desc in ipairs(container:GetDescendants()) do
			if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and desc ~= obj then
				local txt = tostring(desc.Text or ""):gsub("<[^>]+>", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
				local low = txt:lower()
				if not mult then
					local m = string.match(low, "^([1-5])%s*x$") or string.match(low, "^x%s*([1-5])$")
					if m then
						mult = m
					end
				end
				if not detail and txt ~= "" then
					local validExtra = isValidChestReward(txt)
					if validExtra and validExtra:lower() ~= tostring(obj.Text or ""):lower() then
						detail = validExtra
					end
				end
			end
		end
		if mult or detail then
			break
		end
		container = container.Parent
	end
	return mult, detail
end

local function commitRewardObtained(finalText)
	if state.chestClaimedThisOpening or not finalText then
		return
	end
	local low = finalText:lower()
	local now = os.clock()
	if low == state.lastRecordedRewardNorm and (now - state.lastRewardStamp) < 3.0 then
		return
	end
	state.chestClaimedThisOpening = true
	state.lastRecordedRewardNorm = low
	state.lastRewardStamp = now
	state.lastRewardText = finalText
	state.pendingRewardCandidate = nil
	state.pendingRewardObj = nil
	table.insert(state.rewardHistory, { time = os.date("%H:%M:%S"), text = finalText })
	if #state.rewardHistory > 50 then
		table.remove(state.rewardHistory, 1)
	end
	if ui.historyBtn and ui.historyBtn.Parent then
		ui.historyBtn.Text = string.format("History (%d)", #state.rewardHistory)
	end
	if ui.historyFrame.Visible then
		app.refreshHistoryMenuUI()
	end
	app.renderStatusPanel()
end

local function recordRewardObtained(rewardText, sourceObj)
	if state.chestClaimedThisOpening then
		return
	end
	local extracted, isComplete = isValidChestReward(rewardText)
	if not extracted then
		return
	end
	local mult, detail = findSiblingRewardPair(sourceObj)
	if not isComplete and extracted == "Putaran Peran" and mult then
		extracted = string.format("Putaran Peran %sx", mult)
	elseif detail and not string.find(extracted:lower(), detail:lower(), 1, true) then
		if string.match(extracted, "^%+") and not string.match(detail, "^%+") then
			extracted = string.format("%s (%s)", detail, extracted)
		else
			extracted = string.format("%s (%s)", extracted, detail)
		end
	end
	state.pendingRewardCandidate = extracted
	state.pendingRewardObj = sourceObj
	state.pendingRewardToken += 1
	local myToken = state.pendingRewardToken
	task.delay(0.65, function()
		if state.closed or state.chestClaimedThisOpening or myToken ~= state.pendingRewardToken then
			return
		end
		local finalText = state.pendingRewardCandidate
		if finalText == "Putaran Peran" then
			local m = select(1, findSiblingRewardPair(state.pendingRewardObj))
			finalText = m and string.format("Putaran Peran %sx", m) or "Putaran Peran 1x"
		end
		commitRewardObtained(finalText)
	end)
end

local function hookRewardListeners()
	local function checkObj(obj)
		if obj and not state.closed and not state.chestClaimedThisOpening and obj ~= ui.gui and not obj:IsDescendantOf(ui.gui) then
			if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Visible and isInsideDurgaChestGui(obj) then
				recordRewardObtained(obj.Text, obj)
			end
		end
	end
	local function attach(desc)
		if not desc or state.closed or desc == ui.gui or desc:IsDescendantOf(ui.gui) then
			return
		end
		if isInsideDurgaChestGui(desc) and (desc:IsA("GuiObject") or desc:IsA("ScreenGui")) then
			if desc:IsA("GuiObject") then
				table.insert(collections.connections, desc:GetPropertyChangedSignal("Visible"):Connect(function()
					if not desc.Visible then
						resetChestRewardLock()
					elseif desc:IsA("TextLabel") or desc:IsA("TextButton") then
						checkObj(desc)
					end
				end))
			end
			table.insert(collections.connections, desc.AncestryChanged:Connect(function(_, p)
				if not p then
					resetChestRewardLock()
				end
			end))
		end
		if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and isInsideDurgaChestGui(desc) and not collections.hookedRewardObjects[desc] then
			collections.hookedRewardObjects[desc] = true
			task.defer(function()
				checkObj(desc)
			end)
			table.insert(collections.connections, desc:GetPropertyChangedSignal("Text"):Connect(function()
				checkObj(desc)
			end))
		end
	end
	if playerGui then
		for _, desc in ipairs(playerGui:GetDescendants()) do
			attach(desc)
		end
		table.insert(collections.connections, playerGui.DescendantAdded:Connect(function(desc)
			if not state.closed then
				attach(desc)
			end
		end))
	end
end

-- FPS Boost
local function isProtectedGameplayObject(inst)
	return not inst
		or inst == ui.gui
		or inst:IsDescendantOf(ui.gui)
		or (player.Character and (inst == player.Character or inst:IsDescendantOf(player.Character)))
		or inst:FindFirstAncestorOfClass("Humanoid") ~= nil
end

local function isVegetationOrUselessVisualPart(inst)
	if not inst or not inst:IsA("BasePart") or isProtectedGameplayObject(inst) then
		return false
	end
	if hasKeyword(inst.Name:lower(), KEYWORDS.veg) or hasKeyword(inst.Name:lower(), KEYWORDS.visual) then
		return true
	end
	local anc = inst.Parent
	local depth = 0
	while anc and anc ~= Workspace and depth < 4 do
		if hasKeyword(anc.Name:lower(), KEYWORDS.veg) or hasKeyword(anc.Name:lower(), KEYWORDS.visual) then
			return true
		end
		anc = anc.Parent
		depth += 1
	end
	return false
end

local function optimizeVisualInstance(inst)
	if not inst or not inst.Parent or inst:IsDescendantOf(ui.gui) then
		return
	end
	if inst:IsA("Atmosphere") then
		if collections.fpsEffects[inst] == nil then
			collections.fpsEffects[inst] = { kind = "atmosphere", density = inst.Density }
		end
		inst.Density = 0
	elseif inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Fire") or inst:IsA("Smoke") or inst:IsA("Sparkles") or inst:IsA("SelectionBox") or inst:IsA("Highlight") or inst:IsA("PostEffect") or inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then
		if collections.fpsEffects[inst] == nil then
			collections.fpsEffects[inst] = { kind = "enabled", enabled = inst.Enabled }
		end
		inst.Enabled = false
	elseif (inst:IsA("BillboardGui") or inst:IsA("SurfaceGui")) and not isProtectedGameplayObject(inst) then
		if collections.fpsEffects[inst] == nil then
			collections.fpsEffects[inst] = { kind = "enabled", enabled = inst.Enabled }
		end
		inst.Enabled = false
	elseif (inst:IsA("Decal") or inst:IsA("Texture")) and not isProtectedGameplayObject(inst) then
		if collections.fpsEffects[inst] == nil then
			collections.fpsEffects[inst] = { kind = "tex", transparency = inst.Transparency }
		end
		inst.Transparency = 1
	elseif inst:IsA("BasePart") or inst:IsA("SpecialMesh") then
		if inst:IsA("BasePart") and isVegetationOrUselessVisualPart(inst) then
			if collections.fpsVeg[inst] == nil then
				collections.fpsVeg[inst] = {
					localMod = inst.LocalTransparencyModifier,
					canCollide = inst.CanCollide,
					castShadow = inst.CastShadow,
					transparency = inst.Transparency,
				}
			end
			inst.CastShadow = false
			inst.LocalTransparencyModifier = 1
			inst.Transparency = 1
			inst.CanCollide = false
		elseif inst:IsA("BasePart") and not isProtectedGameplayObject(inst) then
			if collections.fpsMats[inst] == nil then
				collections.fpsMats[inst] = {
					material = inst.Material,
					reflectance = inst.Reflectance,
					castShadow = inst.CastShadow,
				}
			end
			inst.CastShadow = false
			inst.Reflectance = 0
			if inst.Material ~= Enum.Material.SmoothPlastic and inst.Material ~= Enum.Material.Neon then
				inst.Material = Enum.Material.SmoothPlastic
			end
		end
	end
end

local function enqueueFpsRoot(root)
	task.spawn(function()
		if not root or not root.Parent or not state.fpsEnabled or state.closed then
			return
		end
		local ok, descList = pcall(function()
			return root:GetDescendants()
		end)
		if not ok or not descList then
			return
		end
		for i = 1, #descList do
			if not state.fpsEnabled or state.closed then
				return
			end
			state.fpsQueue[#state.fpsQueue + 1] = descList[i]
			if i % 600 == 0 then
				task.wait()
			end
		end
		if not state.fpsWorkerRunning then
			state.fpsWorkerRunning = true
			while state.fpsEnabled and not state.closed and state.fpsQueueIdx <= #state.fpsQueue do
				local count = 0
				while state.fpsEnabled and not state.closed and state.fpsQueueIdx <= #state.fpsQueue and count < 60 do
					local item = state.fpsQueue[state.fpsQueueIdx]
					state.fpsQueue[state.fpsQueueIdx] = nil
					state.fpsQueueIdx += 1
					count += 1
					if item then
						pcall(optimizeVisualInstance, item)
					end
				end
				if state.fpsQueueIdx > #state.fpsQueue then
					break
				end
				RunService.Heartbeat:Wait()
			end
			table.clear(state.fpsQueue)
			state.fpsQueueIdx = 1
			state.fpsWorkerRunning = false
		end
	end)
end

app.applyFpsBoost = function(enabled)
	state.fpsEnabled = (enabled == true)
	syncFpsBoostButton()
	local terrain = Workspace:FindFirstChildOfClass("Terrain")
	if state.fpsEnabled then
		if state.origShadows == nil then
			pcall(function()
				state.origShadows = Lighting.GlobalShadows
				state.origFogEnd = Lighting.FogEnd
				state.origFogStart = Lighting.FogStart
				state.origDiff = Lighting.EnvironmentDiffuseScale
				state.origSpec = Lighting.EnvironmentSpecularScale
				if terrain then
					state.origTerrainDeco = terrain.Decoration
					state.origWaterWave = terrain.WaterWaveSize
					state.origWaterRefl = terrain.WaterReflectance
				end
			end)
		end
		pcall(function()
			Lighting.GlobalShadows = false
			Lighting.FogStart = 100000
			Lighting.FogEnd = 100000
			Lighting.EnvironmentDiffuseScale = 0
			Lighting.EnvironmentSpecularScale = 0
			if terrain then
				terrain.Decoration = false
				terrain.WaterWaveSize = 0
				terrain.WaterReflectance = 0
			end
		end)
		enqueueFpsRoot(Workspace)
		enqueueFpsRoot(Lighting)
	else
		table.clear(state.fpsQueue)
		state.fpsQueueIdx = 1
		state.fpsWorkerRunning = false
		pcall(function()
			if state.origShadows ~= nil then
				Lighting.GlobalShadows = state.origShadows
			end
			if state.origFogEnd ~= nil then
				Lighting.FogEnd = state.origFogEnd
			end
			if state.origFogStart ~= nil then
				Lighting.FogStart = state.origFogStart
			end
			if state.origDiff ~= nil then
				Lighting.EnvironmentDiffuseScale = state.origDiff
			end
			if state.origSpec ~= nil then
				Lighting.EnvironmentSpecularScale = state.origSpec
			end
			if terrain then
				if state.origTerrainDeco ~= nil then
					terrain.Decoration = state.origTerrainDeco
				end
				if state.origWaterWave ~= nil then
					terrain.WaterWaveSize = state.origWaterWave
				end
				if state.origWaterRefl ~= nil then
					terrain.WaterReflectance = state.origWaterRefl
				end
			end
		end)
		for inst, saved in pairs(collections.fpsEffects) do
			if inst and inst.Parent then
				if saved.kind == "enabled" then
					pcall(function() inst.Enabled = saved.enabled end)
				elseif saved.kind == "atmosphere" then
					pcall(function() inst.Density = saved.density or 0 end)
				elseif saved.kind == "tex" then
					pcall(function() inst.Transparency = saved.transparency end)
				end
			end
			collections.fpsEffects[inst] = nil
		end
		for part, saved in pairs(collections.fpsVeg) do
			if part and part.Parent and part:IsA("BasePart") then
				pcall(function()
					part.LocalTransparencyModifier = saved.localMod or 0
					part.CanCollide = saved.canCollide
					part.CastShadow = saved.castShadow
					if saved.transparency ~= nil then
						part.Transparency = saved.transparency
					end
				end)
			end
			collections.fpsVeg[part] = nil
		end
		for part, saved in pairs(collections.fpsMats) do
			if part and part.Parent and part:IsA("BasePart") then
				pcall(function()
					part.Material = saved.material
					part.Reflectance = saved.reflectance or 0
					part.CastShadow = saved.castShadow
				end)
			end
			collections.fpsMats[part] = nil
		end
	end
end

-- Config
local function buildCurrentConfigData()
	return {
		menuMode = state.mode,
		heightOffset = cfg.dynamicHeight and cfg.savedHeight or cfg.height,
		slot1WeaponName = state.lockedSlot1 or cfg.slot1Weapon,
		kerisX = cfg.kerisPos.X,
		kerisY = cfg.kerisPos.Y,
		ultX = cfg.ultPos.X,
		ultY = cfg.ultPos.Y,
		autoUltEnabled = cfg.autoUlt,
		ultCooldown = cfg.ultCooldown,
		ultKeyName = cfg.ultKey and cfg.ultKey.Name or "R",
		autoDodgeEnabled = cfg.autoDodge,
		dodgeKeyName = cfg.dodgeKey and cfg.dodgeKey.Name or "Q",
		expandHitboxEnabled = cfg.expandHitbox,
		hitboxExpandX = cfg.hitboxSize.X,
		hitboxExpandY = cfg.hitboxSize.Y,
		hitboxExpandZ = cfg.hitboxSize.Z,
		fpsBoostEnabled = state.fpsEnabled,
	}
end

local function applyConfigData(data)
	if type(data) ~= "table" then
		return
	end
	if data.menuMode == "dungeon hijau" or data.menuMode == "tengah" then
		state.mode = data.menuMode
		syncMenuTabsUI()
	end
	cfg.savedHeight = (type(data.heightOffset) == "number") and math.clamp(data.heightOffset, 1, 24) or cfg.defaultHeight
	cfg.dynamicHeight = false
	cfg.height = cfg.savedHeight
	syncHeightLabel()
	if type(data.slot1WeaponName) == "string" then
		cfg.slot1Weapon = data.slot1WeaponName
		if data.slot1WeaponName ~= "" then
			state.lockedSlot1 = data.slot1WeaponName
		end
	end
	if type(data.kerisX) == "number" and type(data.kerisY) == "number" then
		cfg.kerisPos = Vector2.new(data.kerisX, data.kerisY)
	end
	if type(data.ultX) == "number" and type(data.ultY) == "number" then
		cfg.ultPos = Vector2.new(data.ultX, data.ultY)
	end
	if type(data.autoUltEnabled) == "boolean" then
		cfg.autoUlt = data.autoUltEnabled
	end
	if type(data.ultCooldown) == "number" then
		cfg.ultCooldown = math.max(0.2, data.ultCooldown)
	end
	if type(data.ultKeyName) == "string" and Enum.KeyCode[data.ultKeyName] then
		cfg.ultKey = Enum.KeyCode[data.ultKeyName]
	end
	if type(data.autoDodgeEnabled) == "boolean" then
		cfg.autoDodge = data.autoDodgeEnabled
	end
	if type(data.dodgeKeyName) == "string" and Enum.KeyCode[data.dodgeKeyName] then
		cfg.dodgeKey = Enum.KeyCode[data.dodgeKeyName]
	end
	if type(data.expandHitboxEnabled) == "boolean" then
		cfg.expandHitbox = data.expandHitboxEnabled
	end
	if type(data.hitboxExpandX) == "number" and type(data.hitboxExpandY) == "number" and type(data.hitboxExpandZ) == "number" then
		cfg.hitboxSize = Vector3.new(
			math.clamp(data.hitboxExpandX, 4, 40),
			math.clamp(data.hitboxExpandY, 4, 40),
			math.clamp(data.hitboxExpandZ, 4, 40)
		)
	end
	if type(data.fpsBoostEnabled) == "boolean" then
		app.applyFpsBoost(data.fpsBoostEnabled)
	end
end

local function persistConfigsToStorage()
	local ok, encoded = pcall(function()
		return HttpService:JSONEncode(collections.configsStore)
	end)
	if not ok or not encoded then
		return false
	end
	pcall(function()
		player:SetAttribute("ButoAutoConfigs", encoded)
	end)
	if typeof(writefile) == "function" then
		pcall(function()
			writefile(cfg.configFile, encoded)
		end)
	end
	return true
end

local function loadConfigsFromStorage()
	local raw = nil
	if typeof(isfile) == "function" and typeof(readfile) == "function" then
		local okF, exists = pcall(isfile, cfg.configFile)
		if okF and exists then
			local okR, content = pcall(readfile, cfg.configFile)
			if okR and type(content) == "string" and content ~= "" then
				raw = content
			end
		end
	end
	if not raw then
		local attrVal = player:GetAttribute("ButoAutoConfigs")
		if type(attrVal) == "string" and attrVal ~= "" then
			raw = attrVal
		end
	end
	if raw then
		local okD, decoded = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if okD and type(decoded) == "table" and type(decoded.items) == "table" then
			collections.configsStore.activeName = type(decoded.activeName) == "string" and decoded.activeName or "Default"
			collections.configsStore.items = decoded.items
		end
	end
	if not collections.configsStore.items["Default"] then
		collections.configsStore.items["Default"] = buildCurrentConfigData()
		persistConfigsToStorage()
	end
	local targetName = collections.configsStore.items[collections.configsStore.activeName] and collections.configsStore.activeName or "Default"
	state.selectedConfig = targetName
	ui.configNameBox.Text = targetName
	applyConfigData(collections.configsStore.items[targetName])
end

app.refreshConfigListUI = function()
	if state.closed then
		return
	end
	for _, conn in ipairs(collections.configListConnections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(collections.configListConnections)
	for _, child in ipairs(ui.configScroll:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	local names = {}
	local rowH = 16
	for name in pairs(collections.configsStore.items) do
		table.insert(names, name)
	end
	table.sort(names)
	for idx, cfgName in ipairs(names) do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -3, 0, rowH)
		row.BackgroundColor3 = (cfgName == state.selectedConfig) and Color3.fromRGB(45, 115, 75) or Color3.fromRGB(36, 36, 48)
		row.BorderSizePixel = 0
		row.LayoutOrder = idx
		row.ZIndex = 15
		row.Parent = ui.configScroll
		addCorner(row, 3)

		local loadBtn = Instance.new("TextButton")
		loadBtn.Size = UDim2.new(1, -4, 1, 0)
		loadBtn.Position = UDim2.new(0, 2, 0, 0)
		loadBtn.BackgroundTransparency = 1
		loadBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		loadBtn.TextXAlignment = Enum.TextXAlignment.Left
		loadBtn.TextTruncate = Enum.TextTruncate.AtEnd
		loadBtn.Font = Enum.Font.SourceSans
		loadBtn.TextSize = TXT_SZ
		loadBtn.Text = cfgName
		loadBtn.Active = true
		loadBtn.ZIndex = 16
		loadBtn.Parent = row

		bindClick(loadBtn, function()
			state.selectedConfig = cfgName
			ui.configNameBox.Text = cfgName
			collections.configsStore.activeName = cfgName
			applyConfigData(collections.configsStore.items[cfgName])
			app.refreshConfigListUI()
			persistConfigsToStorage()
			setStatusText("Config dimuat: " .. cfgName)
		end)
	end
	ui.configScroll.CanvasSize = UDim2.new(0, 0, 0, #names * (rowH + 2))
end

-- Character, Anti-Fling, Weapon, Dodge & Ult
local function setCharacterCollisionForFarm(char, disableCollide)
	if not char then
		return
	end
	if disableCollide then
		if state.collisionDisabledActive then
			return
		end
		state.collisionDisabledActive = true
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
				if collections.savedCharCollide[part] == nil then
					collections.savedCharCollide[part] = part.CanCollide
				end
				part.CanCollide = false
			end
		end
	else
		state.collisionDisabledActive = false
		for part, origCollide in pairs(collections.savedCharCollide) do
			if part and part.Parent and part:IsA("BasePart") then
				part.CanCollide = origCollide
			end
			collections.savedCharCollide[part] = nil
		end
	end
end

local function handleSpawnOriginRules(hrp, hum)
	if state.closed or not state.running or not hrp or not hrp.Parent or not hum or hum.Health <= 0 then
		return false
	end
	if not isNearSpawnOrigin(hrp) then
		state.spawnResetDoneForVisit = false
		return false
	end
	local now = os.clock()
	if (now - routeState.lastSpawnResumeClock) < SPAWN_RESUME_COOLDOWN then
		return true
	end
	routeState.lastSpawnResumeClock = now

	local wasHoldingDurga = state.holdUntilSpawn or state.bathariDurgaDefeated
	resetStateOnReturnToSpawn()
	state.spawnResetDoneForVisit = true

	if state.mode == "dungeon hijau" then
		local resumeIdx = math.clamp(routeState.savedIndex or routeState.lastVisitedIndex or routeState.index or 1, 1, #DUNGEON_WAYPOINTS)
		routeState.index = resumeIdx
		routeState.savedIndex = resumeIdx
		routeState.lastVisitedIndex = resumeIdx
		routeState.clearedAt = nil
		local resumePos = DUNGEON_WAYPOINTS[resumeIdx]
		if resumePos then
			hrp.Anchored = false
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			hrp.CFrame = CFrame.new(resumePos + Vector3.new(0, math.max(2, tonumber(cfg.height) or 9), 0))
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			setStatusText(string.format(
				"%s -> TP waypoint aktif (Titik %d/%d)",
				wasHoldingDurga and "Kembali ke spawn setelah Durga kalah" or "Di titik spawn",
				resumeIdx,
				#DUNGEON_WAYPOINTS
			))
			return true
		end
	end

	setStatusText("Di titik spawn -> Hold TP direset, waypoint siap aktif.")
	return false
end

local function stabilizeCharacterAntiFling(hrp, hum)
	if state.closed or not cfg.antiFling or not hrp then
		return
	end
	if hrp.AssemblyLinearVelocity.Magnitude > cfg.maxLinearVel then
		hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity.Unit * cfg.maxLinearVel
	end
	if hrp.AssemblyAngularVelocity.Magnitude > cfg.maxAngularVel then
		hrp.AssemblyAngularVelocity = hrp.AssemblyAngularVelocity.Unit * cfg.maxAngularVel
	end
	if hum and hum:GetState() == Enum.HumanoidStateType.FallingDown then
		hum:ChangeState(Enum.HumanoidStateType.Running)
	end
end

local function isBowOrArrowTool(tool)
	if not tool or not tool:IsA("Tool") then
		return false
	end
	local n = tool.Name:lower()
	return string.find(n, "bow", 1, true) or string.find(n, "panah", 1, true) or string.find(n, "arrow", 1, true) or string.find(n, "busur", 1, true)
end

local function setActiveWeaponChoice(tool)
	if tool and tool:IsA("Tool") and not isBowOrArrowTool(tool) then
		state.lockedSlot1 = tool.Name
		cfg.slot1Weapon = tool.Name
	end
end

local function lockSlotOneWeapon(char, hum)
	if not char or not hum then
		return nil
	end
	local bp = player:FindFirstChild("Backpack")
	for _, item in ipairs(char:GetChildren()) do
		if item:IsA("Tool") and isBowOrArrowTool(item) and bp then
			item.Parent = bp
		end
	end
	local currentTool = char:FindFirstChildOfClass("Tool")
	if currentTool and not isBowOrArrowTool(currentTool) and state.lockedSlot1 and currentTool.Name ~= state.lockedSlot1 then
		setActiveWeaponChoice(currentTool)
		return currentTool
	end
	local allTools = {}
	for _, item in ipairs(char:GetChildren()) do
		if item:IsA("Tool") and not isBowOrArrowTool(item) then
			table.insert(allTools, item)
		end
	end
	if bp then
		for _, item in ipairs(bp:GetChildren()) do
			if item:IsA("Tool") and not isBowOrArrowTool(item) then
				table.insert(allTools, item)
			end
		end
	end
	local targetTool = nil
	if state.lockedSlot1 and state.lockedSlot1 ~= "" then
		for _, t in ipairs(allTools) do
			if t.Name == state.lockedSlot1 then
				targetTool = t
				break
			end
		end
	end
	if not targetTool and cfg.slot1Weapon ~= "" then
		for _, t in ipairs(allTools) do
			if string.find(t.Name:lower(), cfg.slot1Weapon:lower(), 1, true) then
				targetTool = t
				break
			end
		end
	end
	targetTool = targetTool or allTools[1]
	if targetTool then
		setActiveWeaponChoice(targetTool)
		if currentTool ~= targetTool then
			if currentTool and bp then
				currentTool.Parent = bp
			end
			hum:EquipTool(targetTool)
			if VIM and (os.clock() - state.lastSlotKey) > 0.45 then
				state.lastSlotKey = os.clock()
				pcall(function()
					VIM:SendKeyEvent(true, Enum.KeyCode.One, false, game)
					task.wait(0.03)
					VIM:SendKeyEvent(false, Enum.KeyCode.One, false, game)
				end)
			end
		end
		return char:FindFirstChildOfClass("Tool") or targetTool
	end
	return currentTool
end

local function getTargetRoot(model)
	if not model then
		return nil
	end
	local hrp = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("HumanoidRootPart", true)
	if hrp and hrp:IsA("BasePart") then
		return hrp
	end
	if model.PrimaryPart and model.PrimaryPart:IsA("BasePart") then
		return model.PrimaryPart
	end
	for _, partName in ipairs({ "UpperTorso", "Torso", "Head" }) do
		local p = model:FindFirstChild(partName) or model:FindFirstChild(partName, true)
		if p and p:IsA("BasePart") then
			return p
		end
	end
	return model:FindFirstChildWhichIsA("BasePart", true)
end

local function isDurgaAttacking(durgaModel, hrp)
	if not durgaModel or not durgaModel.Parent or not hrp or not hrp.Parent then
		return false, ""
	end
	local root = getTargetRoot(durgaModel)
	local dist = root and (root.Position - hrp.Position).Magnitude or math.huge
	local aksi = tostring(durgaModel:GetAttribute("Aksi") or "")
	local aksiDur = tonumber(durgaModel:GetAttribute("AksiDur")) or 0
	local stunned = durgaModel:GetAttribute("Stunned") == true

	local aksiChanged = (aksi ~= "" and aksi:lower() ~= "diam" and aksi ~= durgaWatchState.lastAksi)
	local durChanged = (aksiDur > 0 and aksiDur ~= durgaWatchState.lastAksiDur and aksi:lower() ~= "diam")

	durgaWatchState.lastAksi = aksi
	durgaWatchState.lastAksiDur = aksiDur

	if stunned then
		return false, ""
	end

	if dist <= 28 and (aksiChanged or durChanged or (aksi ~= "" and aksi:lower() ~= "diam" and aksiDur > 0)) then
		return true, string.format("Aksi:%s Dur:%.2f Jarak:%.0f", aksi, aksiDur, dist)
	end

	if root and dist <= 18 then
		local dirToPlayer = (hrp.Position - root.Position)
		if dirToPlayer.Magnitude > 0.01 then
			local facingDot = root.CFrame.LookVector:Dot(dirToPlayer.Unit)
			if facingDot > 0.72 and aksi:lower() ~= "diam" then
				return true, string.format("Hadap:%.2f Aksi:%s", facingDot, aksi)
			end
		end
	end

	return false, ""
end

local function triggerBathariDurgaDodge(hrp, hum)
	if state.closed or not cfg.autoDodge or not hrp or not hum or hum.Health <= 0 then
		return false
	end
	local durgaModel, durgaHum = getBathariDurgaActiveModel()
	if not durgaModel or not durgaHum or durgaHum.Health <= 0 then
		return false
	end
	local now = os.clock()
	local cooldown = math.max(0.45, (tonumber(cfg.dodgeCooldown) or 1.1) * 0.65)
	if (now - durgaWatchState.lastDodgeClock) < cooldown then
		return false
	end
	local curHp = hum.Health
	local hpDropped = (state.lastHealth ~= nil and curHp < state.lastHealth)
	state.lastHealth = curHp

	local attacking, reason = isDurgaAttacking(durgaModel, hrp)
	if not attacking and not hpDropped then
		return false
	end

	durgaWatchState.lastDodgeClock = now
	state.lastDodge = now
	if VIM and cfg.dodgeKey then
		pcall(function()
			VIM:SendKeyEvent(true, cfg.dodgeKey, false, game)
			task.delay(0.04, function()
				pcall(function()
					VIM:SendKeyEvent(false, cfg.dodgeKey, false, game)
				end)
			end)
		end)
		pcall(function()
			print(string.format("[BUTO][DURGA-DODGE] Tombol %s ditekan | %s", tostring(cfg.dodgeKey and cfg.dodgeKey.Name or "Q"), hpDropped and "HP turun" or reason))
		end)
		return true
	end
	return false
end

local function triggerAutoDodge(hrp, hum)
	if state.closed or not cfg.autoDodge or not hrp or not hum or (os.clock() - state.lastDodge) < cfg.dodgeCooldown then
		return false
	end
	if triggerBathariDurgaDodge(hrp, hum) then
		return true
	end
	local curHp = hum.Health
	local hit = (state.lastHealth ~= nil and curHp < state.lastHealth)
		or (state.activePart and state.activePart.Parent and (state.activePart.Position - hrp.Position).Magnitude <= 13
			and state.activePart.CFrame.LookVector:Dot((hrp.Position - state.activePart.Position).Unit) > 0.65)
	state.lastHealth = curHp
	if not hit then
		return false
	end
	state.lastDodge = os.clock()
	if VIM and cfg.dodgeKey then
		pcall(function()
			VIM:SendKeyEvent(true, cfg.dodgeKey, false, game)
			task.wait(0.03)
			VIM:SendKeyEvent(false, cfg.dodgeKey, false, game)
		end)
	end
	return true
end

local function triggerUltimateIfReady()
	if state.mode ~= "tengah" or state.closed or not cfg.autoUlt or (os.clock() - state.lastUlt) < cfg.ultCooldown then
		return false
	end
	state.lastUlt = os.clock()
	local fired = pressKeyCode(cfg.ultKey or Enum.KeyCode.R)
	if not (state.cachedUltRemote and state.cachedUltRemote.Parent) then
		state.cachedUltRemote = nil
		for _, root in ipairs({ ReplicatedStorage, player.Character, player:FindFirstChild("Backpack") }) do
			if root then
				for _, desc in ipairs(root:GetDescendants()) do
					if desc:IsA("RemoteEvent") and (string.find(desc.Name:lower(), "ult", 1, true) or string.find(desc.Name:lower(), "ultimate", 1, true) or string.find(desc.Name:lower(), "skill3", 1, true) or string.find(desc.Name:lower(), "skill_3", 1, true)) then
						state.cachedUltRemote = desc
						break
					end
				end
			end
			if state.cachedUltRemote then
				break
			end
		end
	end
	if state.cachedUltRemote then
		pcall(function()
			state.cachedUltRemote:FireServer()
		end)
		fired = true
	end
	return fired
end

local function restoreExpandedHitboxes()
	state.lastExpandedModel = nil
	for part, origSize in pairs(collections.expandedPartsCache) do
		if part and part.Parent and part:IsA("BasePart") and typeof(origSize) == "Vector3" then
			part.Size = origSize
			part.Transparency = 1
		end
		collections.expandedPartsCache[part] = nil
	end
end

local function applyEnemyHitboxExpansion(targetModel)
	if state.closed or not cfg.expandHitbox or not targetModel or not targetModel.Parent then
		return
	end
	local hrp = targetModel:FindFirstChild("HumanoidRootPart") or targetModel:FindFirstChild("HumanoidRootPart", true)
	if not hrp or not hrp:IsA("BasePart") or (state.lastExpandedModel == targetModel and collections.expandedPartsCache[hrp] ~= nil) then
		return
	end
	if collections.expandedPartsCache[hrp] == nil then
		collections.expandedPartsCache[hrp] = hrp.Size
	end
	hrp.Size = cfg.hitboxSize
	hrp.CanCollide = false
	hrp.Transparency = 1
	state.lastExpandedModel = targetModel
end

-- Enemy Discovery & Height
local function isKumbakarnaModel(m)
	return m and m.Parent and string.find(m.Name:lower(), "kumbakarna", 1, true) ~= nil
end

local function isIndrajitModel(m)
	return m and m.Parent and string.find(m.Name:lower(), "indrajit", 1, true) ~= nil
end

local function updateHeightForTarget(targetModel)
	local normalH = math.clamp(tonumber(cfg.savedHeight) or cfg.defaultHeight, 1, 24)
	cfg.savedHeight = normalH
	local overrideH = nil
	if targetModel and targetModel.Parent then
		local hum = targetModel:FindFirstChildOfClass("Humanoid") or targetModel:FindFirstChildWhichIsA("Humanoid", true)
		if hum and hum.Health > 0 then
			local n = targetModel.Name:lower()
			if string.find(n, "bogadenta", 1, true) or string.find(n, "prabu", 1, true) then
				overrideH = cfg.bogadentaHeight
			elseif string.find(n, "penyihir", 1, true) or string.find(n, "witch", 1, true) then
				overrideH = cfg.penyihirHeight
			elseif isKumbakarnaModel(targetModel) then
				overrideH = cfg.kumbakarnaHeight
			elseif isIndrajitModel(targetModel) then
				overrideH = cfg.indrajitHeight
			end
		end
	end
	if overrideH then
		cfg.dynamicHeight = true
		if cfg.height ~= overrideH then
			cfg.height = overrideH
			syncHeightLabel()
		end
	elseif cfg.dynamicHeight or cfg.height ~= normalH then
		cfg.dynamicHeight = false
		cfg.height = normalH
		syncHeightLabel()
	end
end

local function findEnemyModelAncestor(inst)
	local cur = inst and inst.Parent
	while cur and cur ~= Workspace do
		if cur:IsA("Model") and cur ~= player.Character and not Players:GetPlayerFromCharacter(cur) then
			return cur
		end
		cur = cur.Parent
	end
	return nil
end

local function scanWorkspaceForEnemies()
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("Humanoid") and desc.Health > 0 then
			local m = (desc.Parent and desc.Parent:IsA("Model")) and desc.Parent or findEnemyModelAncestor(desc)
			if m and m ~= player.Character and not Players:GetPlayerFromCharacter(m) and not isExcludedTarget(m, desc) then
				collections.trackedHumanoids[m] = desc
			end
		end
	end
end

local function refreshEnemyCache(force)
	local now = os.clock()
	if not force and (now - state.lastEnemyCache) < 0.35 and #collections.cachedEnemyEntries > 0 then
		return collections.cachedEnemyEntries
	end
	state.lastEnemyCache = now
	if state.running and (force or (now - state.lastFallbackScan) >= (cfg.fallbackScanInterval or 3.0)) then
		state.lastFallbackScan = now
		scanWorkspaceForEnemies()
	end
	local list = {}
	for obj, hum in pairs(collections.trackedHumanoids) do
		if not obj or not obj.Parent or not hum or not hum.Parent or hum.Health <= 0 or obj == player.Character or isExcludedTarget(obj, hum) then
			collections.trackedHumanoids[obj] = nil
		else
			local root = getTargetRoot(obj)
			if root then
				local nLow = obj.Name:lower()
				local isDurga = isBathariDurgaModel(obj)
				if isDurga and hum.Health > 0 then
					clearDurgaDefeatHold()
				end
				table.insert(list, {
					model = obj,
					hum = hum,
					root = root,
					isKumbakarna = isKumbakarnaModel(obj),
					isIndrajit = isIndrajitModel(obj),
					isSrigala = isSrigalaKresnaModel(obj)
						or string.find(nLow, "srigala seta", 1, true) ~= nil
						or string.find(nLow, "serigala seta", 1, true) ~= nil,
					isDurga = isDurga,
				})
			end
		end
	end
	collections.cachedEnemyEntries = list
	return list
end

local function findAliveSrigalaKresna()
	local musuhFolder = Workspace:FindFirstChild("Musuh")
	if musuhFolder then
		for _, child in ipairs(musuhFolder:GetChildren()) do
			if isSrigalaKresnaModel(child) then
				local hum = child:FindFirstChildOfClass("Humanoid") or child:FindFirstChildWhichIsA("Humanoid", true)
				if hum and hum.Health > 0 then
					return child, hum
				end
			end
		end
	end
	for _, entry in ipairs(collections.cachedEnemyEntries) do
		if entry.model and entry.model.Parent and isSrigalaKresnaModel(entry.model) and entry.hum and entry.hum.Health > 0 then
			return entry.model, entry.hum
		end
	end
	for _, entry in ipairs(refreshEnemyCache(false)) do
		if entry.model and entry.model.Parent and isSrigalaKresnaModel(entry.model) and entry.hum and entry.hum.Health > 0 then
			return entry.model, entry.hum
		end
	end
	return nil, nil
end

local function clearSrigalaKresnaHold()
	local savedIdx = srigalaHoldState.resumeIndex
	srigalaHoldState.activeModel = nil
	srigalaHoldState.activeHum = nil
	srigalaHoldState.resumeIndex = nil
	if savedIdx then
		local clamped = math.clamp(savedIdx, 1, #DUNGEON_WAYPOINTS)
		routeState.index = clamped
		routeState.savedIndex = clamped
		routeState.lastVisitedIndex = clamped
	end
end

app.collectAllAliveEnemyLocations = function()
	local now = os.clock()
	if (now - state.lastAliveLocCacheClock) < 0.5 and #state.cachedAliveLocs > 0 then
		return state.cachedAliveLocs
	end
	state.lastAliveLocCacheClock = now
	local list = {}
	local seen = {}
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("Humanoid") and desc.Health > 0 then
			local m = desc.Parent and desc.Parent:IsA("Model") and desc.Parent or desc:FindFirstAncestorOfClass("Model")
			if m and not seen[m] and m ~= player.Character and not Players:GetPlayerFromCharacter(m) and not isExcludedTarget(m, desc) then
				local root = getTargetRoot(m)
				if root and root.Parent then
					seen[m] = true
					collections.trackedHumanoids[m] = desc
					table.insert(list, { model = m, hum = desc, root = root, pos = root.Position, name = m.Name })
				end
			end
		end
	end
	state.cachedAliveLocs = list
	return list
end

local function teleportToLocation(hrp, targetPos)
	if state.closed or not hrp or not hrp.Parent or typeof(targetPos) ~= "Vector3" then
		return
	end
	hrp.Anchored = false
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.lookAt(targetPos + Vector3.new(0, tonumber(cfg.height) or 9, 0), targetPos)
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
end

local function findNearestEnemyAround(centerPos, radius, forceRefresh)
	if not centerPos then
		return nil, math.huge, nil
	end
	local bestModel = nil
	local bestDist = radius or WAYPOINT_SCAN_RADIUS
	local bestRoot = nil
	for _, entry in ipairs(refreshEnemyCache(forceRefresh == true)) do
		if entry.model and entry.model.Parent and entry.root and entry.root.Parent and entry.hum and entry.hum.Health > 0 then
			local d = (entry.root.Position - centerPos).Magnitude
			if d <= bestDist then
				bestDist = d
				bestModel = entry.model
				bestRoot = entry.root
			end
		end
	end
	return bestModel, bestDist, bestRoot
end

-- Navigation & Farm Loop
local function stepDungeonWaypointRoute(hrp, tool, dodged)
	local totalWp = #DUNGEON_WAYPOINTS
	if routeState.index < 1 or routeState.index > totalWp then
		resetDungeonRoute(routeState.savedIndex or 1, false)
	end
	local wpPos = DUNGEON_WAYPOINTS[routeState.index]
	if not wpPos then
		return
	end

	routeState.lastVisitedIndex = routeState.index
	routeState.savedIndex = routeState.index

	-- Hold TP waypoint setelah Bathari Durga kalah sampai karakter kembali ke spawn
	if state.holdUntilSpawn and state.bathariDurgaDefeated then
		if isNearSpawnOrigin(hrp) then
			resetStateOnReturnToSpawn()
			setStatusText("Sudah di spawn -> TP waypoint diaktifkan kembali.")
		else
			state.activeModel = nil
			state.activePart = nil
			updateHeightForTarget(nil)
			restoreExpandedHitboxes()
			setStatusText(string.format(
				"Bathari Durga kalah -> Hold TP waypoint (Jarak Spawn: %.0fm)",
				(hrp.Position - SPAWN_ORIGIN_POS).Magnitude
			))
			return
		end
	end

	-- Stop next waypoint saat Srigala Kresna terdeteksi; lanjut dari titik waypoint terakhir setelah kalah
	local srigalaModel, srigalaHum = findAliveSrigalaKresna()
	if srigalaModel and srigalaHum and srigalaHum.Health > 0 then
		if not srigalaHoldState.resumeIndex then
			srigalaHoldState.resumeIndex = routeState.savedIndex or routeState.lastVisitedIndex or routeState.index or 1
		end
		srigalaHoldState.activeModel = srigalaModel
		srigalaHoldState.activeHum = srigalaHum
		routeState.clearedAt = nil
		routeState.teleportDelayUntil = 0
		routeState.teleportDelayReason = ""

		local srigalaRoot = getTargetRoot(srigalaModel)
		if srigalaRoot and srigalaRoot.Parent then
			state.activeModel = srigalaModel
			state.activePart = srigalaRoot
			updateHeightForTarget(srigalaModel)
			applyEnemyHitboxExpansion(srigalaModel)
			teleportToLocation(hrp, srigalaRoot.Position)
			setStatusText(string.format(
				"[STOP NEXT WP | Srigala Kresna] Titik %d/%d (%.0fm)\nTool: %s | Atas: %d%s",
				srigalaHoldState.resumeIndex,
				totalWp,
				(hrp.Position - srigalaRoot.Position).Magnitude,
				tool and tool.Name or "None",
				cfg.height,
				dodged and " | DODGE" or ""
			))
			if tool then
				pcall(function() tool:Activate() end)
			end
			tapPos(cfg.kerisPos)
		else
			setStatusText(string.format("Serigala Kresna terdeteksi -> Stop next waypoint (Titik %d/%d)", srigalaHoldState.resumeIndex, totalWp))
		end
		return
	elseif srigalaHoldState.activeModel ~= nil or srigalaHoldState.resumeIndex ~= nil then
		local resumedFrom = math.clamp(srigalaHoldState.resumeIndex or routeState.savedIndex or routeState.index or 1, 1, totalWp)
		clearSrigalaKresnaHold()
		routeState.clearedAt = nil
		local resumePos = DUNGEON_WAYPOINTS[resumedFrom]
		if resumePos then
			teleportToLocation(hrp, resumePos)
		end
		setStatusText(string.format("Srigala Kresna kalah -> Lanjut dari Titik %d/%d", resumedFrom, totalWp))
		return
	end

	local remGui = getRemainingDungeonEnemiesFromGui()
	trackLastEnemyDefeat(remGui, state.activeModel, state.activeModel and (state.activeModel:FindFirstChildOfClass("Humanoid") or state.activeModel:FindFirstChildWhichIsA("Humanoid", true)))
	if state.holdUntilSpawn or state.bathariDurgaDefeated then
		return
	end

	local delayLeft, delayReason = getActiveTeleportDelayRemaining()
	if delayLeft > 0 then
		state.activeModel = nil
		state.activePart = nil
		updateHeightForTarget(nil)
		restoreExpandedHitboxes()
		logTeleportDelay("HOLD", delayLeft, delayReason)
		setStatusText(string.format("Titik %d/%d | %s -> Jeda TP %.1fd", routeState.index, totalWp, delayReason, delayLeft))
		return
	end

	local enemyModel, enemyRoot, enemyHum = nil, nil, nil

	if state.activeModel and state.activeModel.Parent and not isExcludedTarget(state.activeModel) then
		local curHum = state.activeModel:FindFirstChildOfClass("Humanoid") or state.activeModel:FindFirstChildWhichIsA("Humanoid", true)
		local curRoot = getTargetRoot(state.activeModel)
		if curHum and curHum.Health > 0 and curRoot and curRoot.Parent and (hrp.Position - curRoot.Position).Magnitude <= 650 then
			enemyModel, enemyRoot, enemyHum = state.activeModel, curRoot, curHum
		end
	end

	if not enemyModel then
		local foundModel, _, foundRoot = findNearestEnemyAround(wpPos, WAYPOINT_SCAN_RADIUS, true)
		local foundHum = foundModel and (foundModel:FindFirstChildOfClass("Humanoid") or foundModel:FindFirstChildWhichIsA("Humanoid", true))
		if foundModel and foundRoot and foundHum and foundHum.Health > 0 then
			enemyModel, enemyRoot, enemyHum = foundModel, foundRoot, foundHum
		end
	end

	if enemyModel and enemyRoot and enemyHum and enemyHum.Health > 0 then
		routeState.clearedAt = nil
		state.activeModel = enemyModel
		state.activePart = enemyRoot
		if remGui == 1 or isBathariDurgaModel(enemyModel) then
			routeState.armedForLastEnemy = true
			routeState.lastEnemyModel = enemyModel
			routeState.lastEnemyHum = enemyHum
		end
		updateHeightForTarget(enemyModel)
		applyEnemyHitboxExpansion(enemyModel)
		teleportToLocation(hrp, enemyRoot.Position)
		setStatusText(string.format(
			"[Titik %d/%d] %s (%.0fm)\nTool: %s | Atas: %d%s",
			routeState.index,
			totalWp,
			enemyModel.Name,
			(hrp.Position - enemyRoot.Position).Magnitude,
			tool and tool.Name or "None",
			cfg.height,
			dodged and " | DODGE" or ""
		))
		if tool then
			pcall(function() tool:Activate() end)
		end
		tapPos(cfg.kerisPos)
		return
	end

	state.activeModel = nil
	state.activePart = nil
	updateHeightForTarget(nil)
	restoreExpandedHitboxes()

	if (hrp.Position - wpPos).Magnitude > WAYPOINT_ARRIVE_DIST then
		routeState.clearedAt = nil
		teleportToLocation(hrp, wpPos)
		setStatusText(string.format("TP Titik %d/%d (%.0f, %.0f, %.0f)", routeState.index, totalWp, wpPos.X, wpPos.Y, wpPos.Z))
		return
	end

	local now = os.clock()
	routeState.clearedAt = routeState.clearedAt or now
	local waited = now - routeState.clearedAt
	if waited < WAYPOINT_CLEAR_DELAY then
		setStatusText(string.format("Titik %d/%d bersih -> Lanjut dalam %.1fd", routeState.index, totalWp, math.max(0.1, WAYPOINT_CLEAR_DELAY - waited)))
		return
	end

	routeState.clearedAt = nil
	if routeState.index < totalWp then
		routeState.index += 1
		routeState.lastVisitedIndex = routeState.index
		routeState.savedIndex = routeState.index
		teleportToLocation(hrp, DUNGEON_WAYPOINTS[routeState.index])
		setStatusText(string.format("Lanjut ke Titik %d/%d", routeState.index, totalWp))
	else
		resetDungeonRoute(1, true)
		teleportToLocation(hrp, DUNGEON_WAYPOINTS[1])
		setStatusText(string.format("Rute %d/%d selesai -> Ulang dari Titik 1/%d", totalWp, totalWp, totalWp))
	end
end

local function resetFarmRuntimeStates()
	state.activeModel = nil
	state.activePart = nil
	state.lastExpandedModel = nil
	state.lastHealth = nil
	routeState.teleportDelayUntil = 0
	routeState.teleportDelayReason = ""
	routeState.armedForLastEnemy = false
	routeState.lastEnemyModel = nil
	routeState.lastEnemyHum = nil
	srigalaHoldState.activeModel = nil
	srigalaHoldState.activeHum = nil
	srigalaHoldState.resumeIndex = nil
	local _, hrp = getMyChar()
	if hrp and hrp.Parent then
		hrp.Anchored = false
	end
	if isNearSpawnOrigin(hrp) or (not isNearOrAtDurgaLocation(hrp) and state.pvpStatus ~= "ON") then
		resetStateOnReturnToSpawn()
	end
	state.lastEnemyCache = 0
	state.lastFallbackScan = 0
	state.lastAliveLocCacheClock = 0
	updateHeightForTarget(nil)
end

local function clearFarmActiveState()
	state.activeModel = nil
	state.activePart = nil
	state.lastHealth = nil
	local char, hrp = getMyChar()
	if hrp and hrp.Parent then
		hrp.Anchored = false
	end
	updateHeightForTarget(nil)
	setCharacterCollisionForFarm(char, false)
	restoreExpandedHitboxes()
end

-- Batch Scan & Farm Step
local scanBatchState = { locked = false, queue = {}, currentModel = nil }

function scanBatchState.isValid(entry, myPos)
	return entry
		and entry.model
		and entry.model.Parent
		and entry.hum
		and entry.hum.Parent
		and entry.hum.Health > 0
		and entry.root
		and entry.root.Parent
		and (not myPos or (myPos - entry.root.Position).Magnitude <= cfg.enemyDetectRadius)
end

function scanBatchState.reset()
	scanBatchState.locked = false
	scanBatchState.currentModel = nil
	table.clear(scanBatchState.queue)
end

function scanBatchState.prune(myPos)
	local alive = {}
	local still = false
	for _, entry in ipairs(scanBatchState.queue) do
		if scanBatchState.isValid(entry, myPos) then
			table.insert(alive, entry)
			if entry.model == scanBatchState.currentModel then
				still = true
			end
		end
	end
	scanBatchState.queue = alive
	if not still then
		scanBatchState.currentModel = nil
	end
	if #scanBatchState.queue == 0 then
		scanBatchState.locked = false
		scanBatchState.currentModel = nil
	end
end

function scanBatchState.step(char, hrp, hum)
	if not char or not hrp or not hum or hum.Health <= 0 then
		scanBatchState.reset()
		clearFarmActiveState()
		setStatusText("Waiting character...")
		return
	end
	setCharacterCollisionForFarm(char, true)
	stabilizeCharacterAntiFling(hrp, hum)
	if handleSpawnOriginRules(hrp, hum) then
		return
	end
	if state.lastHealth == nil then
		state.lastHealth = hum.Health
	end
	local dodged = triggerAutoDodge(hrp, hum)
	local tool = lockSlotOneWeapon(char, hum)

	if state.mode == "dungeon hijau" then
		stepDungeonWaypointRoute(hrp, tool, dodged)
		return
	end

	local myPos = hrp.Position
	scanBatchState.prune(myPos)
	if not scanBatchState.locked and #scanBatchState.queue == 0 then
		local cand = {}
		for _, e in ipairs(refreshEnemyCache(true)) do
			if scanBatchState.isValid(e, myPos) then
				table.insert(cand, {
					model = e.model,
					hum = e.hum,
					root = e.root,
					dist = (myPos - e.root.Position).Magnitude,
					isKumbakarna = e.isKumbakarna,
					isIndrajit = e.isIndrajit,
					isSrigala = e.isSrigala,
					isDurga = e.isDurga,
				})
			end
		end
		table.sort(cand, function(a, b)
			if a.isDurga ~= b.isDurga then
				return a.isDurga
			end
			if cfg.prioKumbakarna and a.isKumbakarna ~= b.isKumbakarna then
				return a.isKumbakarna
			end
			if cfg.prioIndrajit and a.isIndrajit ~= b.isIndrajit then
				return a.isIndrajit
			end
			if cfg.prioSrigala and a.isSrigala ~= b.isSrigala then
				return a.isSrigala
			end
			return a.dist < b.dist
		end)
		scanBatchState.queue = cand
		scanBatchState.locked = (#cand > 0)
		scanBatchState.currentModel = cand[1] and cand[1].model or nil
	end

	local chosen = scanBatchState.queue[1]
	if chosen and chosen.hum and chosen.hum.Health > 0 then
		scanBatchState.currentModel = chosen.model
		state.activeModel = chosen.model
		state.activePart = chosen.root
		updateHeightForTarget(chosen.model)
		applyEnemyHitboxExpansion(chosen.model)
		teleportToLocation(hrp, chosen.root.Position)
		local ultFired = triggerUltimateIfReady()
		setStatusText(string.format(
			"[SCAN STOP | Sisa:%d] %s (%.0fm)\nTool: %s | Atas: %d%s%s",
			#scanBatchState.queue,
			chosen.model.Name,
			(myPos - chosen.root.Position).Magnitude,
			tool and tool.Name or "None",
			cfg.height,
			ultFired and " | ULT:R" or "",
			dodged and " | DODGE" or ""
		))
		if tool then
			pcall(function() tool:Activate() end)
		end
		tapPos(cfg.kerisPos)
	else
		scanBatchState.prune(myPos)
		state.activeModel = nil
		state.activePart = nil
		updateHeightForTarget(nil)
		restoreExpandedHitboxes()
		triggerUltimateIfReady()
		if not scanBatchState.locked and #scanBatchState.queue == 0 then
			setStatusText("Musuh batch habis -> Scan ulang...")
		end
		setStatusText(string.format("Cari Kumbakarna/Indrajit (Tengah)%s", dodged and " | DODGE" or ""))
	end
end

-- Events & UI Bindings
local function hookCharacterLifecycle(newChar)
	for _, conn in ipairs(collections.charConnections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(collections.charConnections)
	if not newChar then
		return
	end
	table.insert(collections.charConnections, newChar.ChildAdded:Connect(function(child)
		if state.closed or not child:IsA("Tool") then
			return
		end
		if isBowOrArrowTool(child) and state.running then
			task.defer(function()
				local bp = player:FindFirstChild("Backpack")
				if not state.closed and state.running and child.Parent == newChar and bp then
					child.Parent = bp
				end
				local hum = newChar:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then
					lockSlotOneWeapon(newChar, hum)
				end
			end)
		else
			setActiveWeaponChoice(child)
		end
	end))
end

local function switchMenuMode(newMode)
	if state.closed or state.mode == newMode then
		return
	end
	state.mode = newMode
	routeState.clearedAt = nil
	scanBatchState.reset()
	syncMenuTabsUI()
	local _, hrp = getMyChar()
	if hrp and hrp.Parent then
		hrp.Anchored = false
	end
	if isNearSpawnOrigin(hrp) or (not isNearOrAtDurgaLocation(hrp) and state.pvpStatus ~= "ON") then
		resetStateOnReturnToSpawn()
	end
	setStatusText(state.running and ("Pindah ke menu: " .. newMode) or "Status: Idle")
end

bindClick(ui.menuDungeonHijauBtn, function() switchMenuMode("dungeon hijau") end)
bindClick(ui.menuTengahBtn, function() switchMenuMode("tengah") end)

bindClick(ui.miniBtn, function()
	if state.closed then
		return
	end
	state.minimizedMode = true
	ui.frame.Visible = false
	ui.restoreBtn.AnchorPoint = Vector2.new(0.5, 0)
	ui.restoreBtn.Position = UDim2.new(0.5, 0, 0, 8)
	ui.restoreBtn.Visible = true
	app.renderStatusPanel()
	app.refreshHistoryMenuUI()
	positionMinimizedStatusAndHistory()
	ui.miniStatusFrame.Visible = true
	ui.historyFrame.Visible = true
end)

bindClick(ui.restoreBtn, function()
	if state.closed then
		return
	end
	state.minimizedMode = false
	ui.restoreBtn.Visible = false
	ui.miniStatusFrame.Visible = false
	ui.historyFrame.Visible = false
	app.syncMainMenuHeight()
	centerMainMenu()
	ui.frame.Visible = true
end)

bindClick(ui.closeBtn, function()
	if state.closed then
		return
	end
	updateFarmDurationTracker()
	scanBatchState.reset()
	state.closed = true
	state.running = false
	state.activeModel = nil
	state.activePart = nil
	state.minimizedMode = false
	setCharacterCollisionForFarm(player.Character, false)
	restoreExpandedHitboxes()
	if state.fpsEnabled then
		app.applyFpsBoost(false)
	end
	for _, list in ipairs({ collections.charConnections, collections.configListConnections, collections.connections }) do
		for _, conn in ipairs(list) do
			pcall(function() conn:Disconnect() end)
		end
		table.clear(list)
	end
	pcall(function() ui.gui:Destroy() end)
end)

bindClick(ui.historyBtn, function()
	if state.closed then
		return
	end
	ui.historyFrame.Visible = not ui.historyFrame.Visible
	if ui.historyFrame.Visible then
		if state.minimizedMode then
			positionMinimizedStatusAndHistory()
		else
			local mainPos = ui.frame.AbsolutePosition
			local mainSize = ui.frame.AbsoluteSize
			local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
			local x = mainPos.X + mainSize.X + 8
			if x + PANEL_W > vp.X - 4 then
				x = math.max(4, mainPos.X - PANEL_W - 8)
			end
			ui.historyFrame.Position = UDim2.fromOffset(math.floor(x), math.floor(mainPos.Y))
		end
		app.refreshHistoryMenuUI()
	end
end)

bindClick(ui.histCloseBtn, function()
	ui.historyFrame.Visible = false
end)

bindClick(ui.fpsBoostBtn, function()
	if not state.closed then
		app.applyFpsBoost(not state.fpsEnabled)
		setStatusText(state.fpsEnabled and "FPS Boost Ekstrem: ON" or "FPS Boost Ekstrem: OFF")
	end
end)

bindClick(ui.hMinus, function()
	local v = math.clamp((cfg.dynamicHeight and cfg.savedHeight or cfg.height) - 1, 1, 24)
	cfg.savedHeight = v
	if not cfg.dynamicHeight then
		cfg.height = v
		syncHeightLabel()
	end
end)

bindClick(ui.hPlus, function()
	local v = math.clamp((cfg.dynamicHeight and cfg.savedHeight or cfg.height) + 1, 1, 24)
	cfg.savedHeight = v
	if not cfg.dynamicHeight then
		cfg.height = v
		syncHeightLabel()
	end
end)

bindClick(ui.saveCfgBtn, function()
	if state.closed then
		return
	end
	local name = ui.configNameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
	if name == "" then
		setStatusText("Nama config tidak boleh kosong.")
		return
	end
	collections.configsStore.items[name] = buildCurrentConfigData()
	collections.configsStore.activeName = name
	state.selectedConfig = name
	persistConfigsToStorage()
	app.refreshConfigListUI()
	setStatusText("Config disimpan: " .. name)
end)

bindClick(ui.editCfgBtn, function()
	if state.closed then
		return
	end
	local newName = ui.configNameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
	if newName == "" then
		setStatusText("Isi nama config untuk di-edit.")
		return
	end
	if state.selectedConfig and collections.configsStore.items[state.selectedConfig] and state.selectedConfig ~= newName then
		collections.configsStore.items[state.selectedConfig] = nil
	end
	collections.configsStore.items[newName] = buildCurrentConfigData()
	collections.configsStore.activeName = newName
	state.selectedConfig = newName
	persistConfigsToStorage()
	app.refreshConfigListUI()
	setStatusText("Config di-edit: " .. newName)
end)

bindClick(ui.delCfgBtn, function()
	if state.closed then
		return
	end
	local targetName = ui.configNameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
	if targetName == "" then
		targetName = state.selectedConfig
	end
	if not targetName or not collections.configsStore.items[targetName] then
		setStatusText("Config tidak ditemukan.")
		return
	end
	collections.configsStore.items[targetName] = nil
	local rem = {}
	for k in pairs(collections.configsStore.items) do
		table.insert(rem, k)
	end
	table.sort(rem)
	if #rem > 0 then
		state.selectedConfig = rem[1]
		collections.configsStore.activeName = rem[1]
		ui.configNameBox.Text = rem[1]
		applyConfigData(collections.configsStore.items[rem[1]])
	else
		state.selectedConfig = "Default"
		collections.configsStore.activeName = "Default"
		ui.configNameBox.Text = "Default"
		collections.configsStore.items["Default"] = buildCurrentConfigData()
	end
	persistConfigsToStorage()
	app.refreshConfigListUI()
	setStatusText("Config dihapus: " .. targetName)
end)

bindClick(ui.toggleBtn, function()
	if state.closed then
		return
	end
	state.running = not state.running
	if state.running then
		local resumeIdx = math.clamp(routeState.savedIndex or routeState.lastVisitedIndex or routeState.index or 1, 1, #DUNGEON_WAYPOINTS)
		routeState.index = resumeIdx
		routeState.savedIndex = resumeIdx
		routeState.lastVisitedIndex = resumeIdx
		routeState.clearedAt = nil
		state.elapsed = 0
		state.lastTick = os.clock()
		scanBatchState.reset()
		resetFarmRuntimeStates()
		setCharacterCollisionForFarm(player.Character, true)
		scanWorkspaceForEnemies()
		ui.toggleBtn.Text = "FARM: ON"
		ui.toggleBtn.BackgroundColor3 = Color3.fromRGB(45, 160, 75)
		app.renderStatusPanel()
		task.spawn(function()
			while state.running and not state.closed do
				local okTick, errTick = pcall(function()
					local char, hrp, hum = getMyChar()
					if char and hrp and hum then
						scanBatchState.step(char, hrp, hum)
					else
						scanBatchState.reset()
						clearFarmActiveState()
						setStatusText("Waiting character...")
					end
					app.renderStatusPanel()
				end)
				if not okTick then
					setStatusText("Loop recover: " .. tostring(errTick):sub(1, 32))
				end
				task.wait(0.35)
			end
			scanBatchState.reset()
			updateFarmDurationTracker()
			clearFarmActiveState()
			setStatusText("Status: Idle")
		end)
	else
		saveCurrentWaypointProgress()
		scanBatchState.reset()
		updateFarmDurationTracker()
		ui.toggleBtn.Text = "FARM: OFF"
		ui.toggleBtn.BackgroundColor3 = Color3.fromRGB(175, 45, 45)
		clearFarmActiveState()
		setStatusText(string.format("Status: Idle (Save Titik %d/%d)", routeState.savedIndex, #DUNGEON_WAYPOINTS))
	end
end)

if player.Character then
	hookCharacterLifecycle(player.Character)
end

table.insert(collections.connections, Workspace:GetAttributeChangedSignal("PvP"):Connect(function()
	if not state.closed then
		logPvpStatusIfChanged(true)
	end
end))

table.insert(collections.connections, player.CharacterAdded:Connect(function(newChar)
	state.collisionDisabledActive = false
	table.clear(collections.savedCharCollide)
	scanBatchState.reset()
	hookCharacterLifecycle(newChar)
	task.spawn(function()
		local hrp = newChar:WaitForChild("HumanoidRootPart", 10)
		local hum = newChar:FindFirstChildOfClass("Humanoid") or newChar:WaitForChild("Humanoid", 10)
		if hrp and not state.closed then
			resetFarmRuntimeStates()
			if state.running and hum then
				handleSpawnOriginRules(hrp, hum)
			end
		end
	end)
	logPvpStatusIfChanged(true)
end))

table.insert(collections.connections, Workspace.DescendantAdded:Connect(function(desc)
	if state.closed then
		return
	end
	if desc:IsA("Humanoid") then
		local m = (desc.Parent and desc.Parent:IsA("Model")) and desc.Parent or findEnemyModelAncestor(desc)
		if m and m ~= player.Character and not Players:GetPlayerFromCharacter(m) and not isExcludedTarget(m, desc) then
			collections.trackedHumanoids[m] = desc
		end
	elseif desc:IsA("Model") and not Players:GetPlayerFromCharacter(desc) then
		local hum = desc:FindFirstChildOfClass("Humanoid") or desc:FindFirstChildWhichIsA("Humanoid", true)
		if hum and hum.Health > 0 and not isExcludedTarget(desc, hum) then
			collections.trackedHumanoids[desc] = hum
		end
	end
end))

table.insert(collections.connections, RunService.Heartbeat:Connect(function()
	if state.closed then
		return
	end
	if state.running then
		updateFarmDurationTracker()
	end
	logPvpStatusIfChanged(false)
	local _, hrp, hum = getMyChar()
	if not hrp or not hum then
		return
	end
	if state.holdUntilSpawn and isNearSpawnOrigin(hrp) then
		resetStateOnReturnToSpawn()
	end
	if state.running then
		setCharacterCollisionForFarm(player.Character, true)
		stabilizeCharacterAntiFling(hrp, hum)
		if handleSpawnOriginRules(hrp, hum) then
			return
		end
	end

	local now = os.clock()
	if (now - state.lastLocLog) >= 2.0 then
		state.lastLocLog = now
		local locName = getCurrentLocationName(hrp)
		if locName and locName ~= state.lastLocName then
			state.lastLocName = locName
		end
	end

	if not state.running then
		return
	end
	if (now - state.lastHbDodge) >= 0.25 then
		state.lastHbDodge = now
		triggerAutoDodge(hrp, hum)
	end

	if state.activeModel and state.activeModel.Parent and state.activePart and state.activePart.Parent then
		local aHum = state.activeModel:FindFirstChildOfClass("Humanoid") or state.activeModel:FindFirstChildWhichIsA("Humanoid", true)
		if aHum and aHum.Health > 0 then
			updateHeightForTarget(state.activeModel)
			teleportToLocation(hrp, state.activePart.Position)
		else
			local remGui = getRemainingDungeonEnemiesFromGui()
			if not state.spawnResetDoneForVisit and isDurgaDefeatedContext(hrp, state.activeModel, remGui) then
				activateDurgaDefeatHold(hrp, "Bathari Durga kalah -> Hold TP waypoint sampai kembali ke spawn...")
			elseif state.mode == "dungeon hijau" and routeState.armedForLastEnemy then
				startTeleportDelay(TELEPORT_DELAY_DURATION, "Musuh terakhir (1) kalah")
			end
			state.activeModel = nil
			state.activePart = nil
			state.lastEnemyCache = 0
			updateHeightForTarget(nil)
		end
	else
		state.activeModel = nil
		state.activePart = nil
		updateHeightForTarget(nil)
		hrp.Anchored = false
	end
end))

-- Console Log
local function extractStageText(raw)
	if type(raw) ~= "string" then
		return nil
	end
	local clean = raw:gsub("^%s+", ""):gsub("%s+$", "")
	if clean == "" or string.find(clean:lower(), "level", 1, true) then
		return nil
	end
	for _, prefix in ipairs({ "Stage", "Tingkat", "Tahap", "Wave" }) do
		local m = string.match(clean, "[" .. prefix:sub(1, 1):lower() .. prefix:sub(1, 1):upper() .. "]" .. prefix:sub(2) .. "%s*[:#%-]?%s*[%w%s%-]+")
		if m then
			return m:gsub("%s+$", "")
		end
	end
	return nil
end

local function logPlayerCoordinate(force)
	if state.closed then
		return
	end
	local now = os.clock()
	if not force and (now - state.logPosPrint) < 1.0 then
		return
	end
	local _, hrp = getMyChar()
	if not hrp then
		if not state.logNoChar then
			state.logNoChar = true
			pcall(function() print("[BUTO][POS] Menunggu karakter / HumanoidRootPart...") end)
		end
		return
	end
	state.logNoChar = false
	if not force and state.logPosLast and (hrp.Position - state.logPosLast).Magnitude < 2.0 then
		return
	end
	state.logPosLast = hrp.Position
	state.logPosPrint = now
	pcall(function()
		print(string.format(
			"[BUTO][POS] X: %.1f | Y: %.1f | Z: %.1f | Zona: %s | Waypoint: %d/%d",
			hrp.Position.X,
			hrp.Position.Y,
			hrp.Position.Z,
			tostring(getCurrentLocationName(hrp) or state.lastLocName or "-"),
			routeState.index,
			#DUNGEON_WAYPOINTS
		))
	end)
end

local function detectStage()
	local now = os.clock()
	if (now - state.lastGuiStagePoll) < 1.0 and state.cachedGuiStage then
		return state.cachedGuiStage.stage, state.cachedGuiStage.src
	end
	state.lastGuiStagePoll = now
	for _, obj in ipairs({ Workspace, player, player.Character }) do
		if obj and typeof(obj) == "Instance" then
			for k, v in pairs(obj:GetAttributes()) do
				local aLow = tostring(k):lower()
				local valStr = tostring(v)
				if valStr ~= "" and not string.find(aLow, "level", 1, true)
					and (string.find(aLow, "stage", 1, true)
						or string.find(aLow, "tingkat", 1, true)
						or string.find(aLow, "tahap", 1, true)
						or string.find(aLow, "wave", 1, true)
						or string.find(aLow, "zone", 1, true)
						or string.find(aLow, "area", 1, true)
						or string.find(aLow, "location", 1, true))
				then
					local prefix = (string.find(aLow, "tingkat", 1, true) and "Tingkat ")
						or (string.find(aLow, "tahap", 1, true) and "Tahap ")
						or (string.find(aLow, "wave", 1, true) and "Wave ")
						or "Stage "
					local lbl = extractStageText(valStr) or (prefix .. valStr)
					state.cachedGuiStage = { stage = lbl, src = "Attr:" .. obj.Name .. "." .. tostring(k) }
					return state.cachedGuiStage.stage, state.cachedGuiStage.src
				end
			end
		end
	end
	if playerGui then
		for _, desc in ipairs(playerGui:GetDescendants()) do
			if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and desc.Visible then
				local parsed = extractStageText(desc.Text)
				if parsed then
					state.cachedGuiStage = { stage = parsed, src = "GUI:" .. desc.Name }
					return parsed, state.cachedGuiStage.src
				end
			end
		end
	end
	local lbl, src
	if state.bathariDurgaDefeated then
		lbl, src = "Tingkat Puncak (Gapura Bathari Durga)", "Zona:Durga"
	elseif state.mode == "dungeon hijau" then
		lbl, src = string.format("Stage Dungeon Hijau (Titik %d/%d)", routeState.index, #DUNGEON_WAYPOINTS), "Mode:DungeonHijau"
	else
		lbl, src = "Stage Area Tengah", "Mode:Tengah"
	end

	state.cachedGuiStage = { stage = lbl, src = src }
	return lbl, src
end

local function logStage(force)
	if state.closed then
		return
	end
	local now = os.clock()
	if not force and (now - state.logStagePoll) < 1.0 then
		return
	end
	state.logStagePoll = now
	local stageName, src = detectStage()
	local sisaMusuh = getRemainingDungeonEnemiesFromGui()
	if type(sisaMusuh) == "number" and sisaMusuh > 0 and state.bathariDurgaDefeated then
		clearDurgaDefeatHold()
	end
	local sig = tostring(stageName) .. "|" .. tostring(src) .. "|" .. tostring(sisaMusuh) .. "|" .. tostring(state.bathariDurgaDefeated)
	if force or sig ~= state.logStageSig then
		state.logStageSig = sig
		pcall(function()
			print(string.format(
				"[BUTO][STAGE] Posisi saat ini: %s%s (%s) | DurgaKalah:%s",
				tostring(stageName),
				sisaMusuh and (" | Sisa Musuh: " .. tostring(sisaMusuh)) or "",
				tostring(src),
				tostring(state.bathariDurgaDefeated)
			))
		end)
	end
end

-- Init
task.spawn(scanWorkspaceForEnemies)

local function handleTrackedAttributeChanged()
	if state.closed then
		return
	end
	state.cachedGuiStage = nil
	pcall(function()
		logStage(false)
	end)
end

xpcall(function()
	syncMenuTabsUI()
	loadConfigsFromStorage()
	state.mode = "tengah"
	syncMenuTabsUI()
	app.refreshConfigListUI()
	collapseAllSubMenus()
	hookRewardListeners()
	app.refreshHistoryMenuUI()
	logPvpStatusIfChanged(true)
	app.renderStatusPanel()
	app.syncMainMenuHeight()
	centerMainMenu()
	logPlayerCoordinate(true)
	logStage(true)

	pcall(function()
		local connWs = Workspace.AttributeChanged:Connect(handleTrackedAttributeChanged)
		local connPlr = player.AttributeChanged:Connect(handleTrackedAttributeChanged)
		table.insert(collections.connections, connWs)
		table.insert(collections.connections, connPlr)
	end)

	task.spawn(function()
		while not state.closed do
			logPlayerCoordinate(false)
			logStage(false)
			task.wait(1.0)
		end
	end)

	print("[BUTO] Main Menu aktif (Waypoint Jembatan + Hold Durga Sampai Spawn + Srigala Kresna Stop Next WP + Save/Resume Titik + Reward All)")
end, function(err)
	warn("[BUTO] Init error: " .. tostring(err))
end)
