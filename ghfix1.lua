--!nocheck
pcall(function() print("[BUTO] Memulai skrip penuh (Waypoint Dungeon Hijau + Delay Clear 3.5d + Pause Cutscene + Resume Spawn)...") end)

--------------------------------------------------------------------------------
-- 1. SERVICES & CORE REFERENCES
--------------------------------------------------------------------------------
local Players, Workspace, Lighting, RunService, HttpService, ReplicatedStorage =
	game:GetService("Players"), game:GetService("Workspace"), game:GetService("Lighting"),
	game:GetService("RunService"), game:GetService("HttpService"), game:GetService("ReplicatedStorage")

local _, VIM = pcall(function() return game:GetService("VirtualInputManager") end)
local _, VirtualUser = pcall(function() return game:GetService("VirtualUser") end)

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 15)

--------------------------------------------------------------------------------
-- 2. CONSTANTS, CONFIGURATION & STATE
--------------------------------------------------------------------------------
local PANEL_W, MIN_H, MAX_H, TITLE_H, TAB_H, CARD_GAP, HDR_H, BTN_H, TXT_SZ = 210, 112, 520, 24, 24, 4, 16, 22, 11
local JEMBATAN_1_LOCK_RADIUS = 2600
local SPAWN_ORIGIN_POS = Vector3.new(0.0, 204.5, 0.0)
local SPAWN_TRIGGER_RADIUS = 45
local BRIDGE1_STUCK_WARP_POS = Vector3.new(-1259.4, 473.5, -1509.2)
local BRIDGE1_STUCK_SECONDS = 15.0
local BRIDGE1_STUCK_AREA_RADIUS = 180.0
local BRIDGE1_STUCK_MOVE_THRESHOLD = 3.5

-- Konfigurasi Rute Waypoint Dungeon Hijau (34 Titik Berurutan)
local WAYPOINT_SCAN_RADIUS = 135
local WAYPOINT_ARRIVE_DIST = 22
local WAYPOINT_CLEAR_DELAY = 3.5     -- Ditambah menjadi 3.5 detik setelah musuh di titik tersebut habis
local SPAWN_RESUME_COOLDOWN = 1.5

local DUNGEON_WAYPOINTS = {
	Vector3.new(434.0, 220.2, -88.1),
	Vector3.new(806.4, 239.3, 78.6),
	Vector3.new(1209.5, 256.6, -98.9),
	Vector3.new(1528.6, 282.6, -494.9),
	Vector3.new(1489.0, 304.4, -902.0),
	Vector3.new(1114.5, 351.8, -1183.1),
	Vector3.new(721.3, 351.4, -1091.5),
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
}

local cfg = {
	defaultHeight = 9, savedHeight = 9, height = 9,
	bogadentaHeight = 2, penyihirHeight = 8, indrajitHeight = 7, kumbakarnaHeight = 9,
	dynamicHeight = false, prioKumbakarna = true, prioIndrajit = true, prioSrigala = true,
	slot1Weapon = "", kerisPos = Vector2.new(540, 260), ultPos = Vector2.new(677, 506),
	autoUlt = true, ultCooldown = 1.5, ultKey = Enum.KeyCode.R,
	enemyDetectRadius = 3500, bridgeRadius = 24, bridgeHumRadius = 260, bridgeDelay = 15,
	expandHitbox = true, hitboxSize = Vector3.new(14, 18, 14),
	autoDodge = true, dodgeKey = Enum.KeyCode.Q, dodgeCooldown = 1.1, dodgeRadius = 22,
	antiFling = true, maxLinearVel = 65, maxAngularVel = 12,
	fallbackScanInterval = 3.0,
	configFile = "ButoAutoFarm_Configs.json",
}

local FIXED_BRIDGES = {
	{ id = 1, name = "Jembatan 1", pos = Vector3.new(584, 351, -1143) },
	{ id = 2, name = "Jembatan 2", pos = Vector3.new(-1282, 817, 429) },
	lawangKoriPos = Vector3.new(-1030, 580, -866),
	lawangKoriReached = false, pasetranDurgaReached = false, lastDurgaCheck = 0,
}

local KEYWORDS = {
	veg = { "leaf", "leaves", "daun", "grass", "rumput", "bush", "semak", "foliage", "tree", "pohon", "plant", "tanaman", "vine", "fern", "flora", "weed", "moss", "lumut" },
	visual = { "effect", "efek", "vfx", "aura", "glow", "spark", "smoke", "asap", "debris", "puing", "rock", "batu", "flower", "bunga", "petal", "kelopak", "cloud", "awan", "dust", "debu", "ember", "magic", "sihir", "shockwave", "ring", "beam", "trail", "particle" },
	threat = { "arrow", "panah", "projectile", "bullet", "slash", "hitbox", "attack", "serangan", "aoe", "danger", "hazard", "wave", "beam", "slam" },
	ult = { "ult", "ultimate", "special", "skill3", "skill_3", "skill4", "skill_4", "jurus" },
	excluded = { "animrig", "anim_rig", "animationrig", "animation_rig", "rig_anim", "riganim", "riganimasi", "rig_animasi", "dummy", "viewmodel", "view_model", "previewrig", "preview_rig", "boneka latihan", "bonekalatihan", "boneka_latihan", "boneka", "latihan", "training dummy", "training_dummy", "trainingdummy", "practice dummy", "practice_dummy", "practicedummy", "punching bag", "punching_bag" },
	durgaArea = { "gapura_batharidurga", "batharidurga", "gapura bathari durga", "gapura_bathari_durga", "gapurabatharidurga", "bathari durga", "bathari_durga", "pasetran durga", "pasetran_durga", "pasetrandurga", "pasetran", "durga" },
	lawangKoriArea = { "jembatan_16_lawangkori", "lawangkori", "lawang kori", "lawang_kori" },
	cutsceneGui = { "cutscene", "cinematic", "sinematik", "gerbang", "gate", "skip", "letterbox", "blackbar" },
}

local routeState = {
	index = 1,
	lastVisitedIndex = 1,
	clearedAt = nil,
	lastSpawnResumeClock = 0,
}

local cutsceneState = {
	active = false,
	startedAt = 0,
	lastDetectedAt = 0,
	maxPauseSeconds = 8.0,
	graceSeconds = 0.6,
}

local state = {
	mode = "tengah",
	running = false, closed = false, elapsed = 0, lastTick = nil, statusLine = "Status: Idle",
	emptyWaitStart = nil, activeModel = nil, activePart = nil, triggeringBridge = false,
	bridge1Stopped = false, bridge2Stopped = false, checkingBridgeId = nil,
	lastSlotKey = 0, lastUlt = 0, lastDodge = 0, lastHealth = nil, lockedSlot1 = nil,
	lastExpandedModel = nil, lastEnemyCache = 0, lastFallbackScan = 0,
	lastUltCheck = 0, lastUltReady = false, cachedUltBtn = nil, cachedUltRemote = nil, lastHbDodge = 0,
	selectedConfig = "Default", lastLocName = nil, lastLocLog = 0,
	pvpStatus = "UNKNOWN", prevPvpStatus = nil, pvpSource = "-", lastPvpLog = 0,
	durgaDefeatedPvpOn = false, lastRewardText = "-", rewardHistory = {},
	minimizedMode = false,
	witchGateHoldUntil = 0,
	bathariDurgaDefeated = false,
	spawnResetDoneForVisit = false,
	preparedSafePos = nil,
	lastGoodPos = nil,
	lastSafeSaveClock = 0,
	lastSpawnResetClock = 0,
	bridge1StuckAnchorPos = nil,
	bridge1StuckSince = nil,
	bridge1LastWarpClock = 0,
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
	cachedGuiS1 = nil,
	collisionDisabledActive = false,
}

local fps = {
	enabled = false, origShadows = nil, origFogEnd = nil, origFogStart = nil,
	origDiff = nil, origSpec = nil, origTerrainDeco = nil, origWaterWave = nil, origWaterRefl = nil,
	queue = {}, queueIdx = 1, workerRunning = false, hooked = false, effects = {}, veg = {}, mats = {},
}

local logState = {
	pos = { lastPos = nil, lastPrint = 0, moveThreshold = 2.0, minInterval = 1.0, noCharLogged = false },
	stage = { lastSignature = nil, lastPoll = 0 },
	scanStage1 = { lastSignature = nil, lastPrint = 0, cooldown = 2.0 },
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
	hookedRewardObjects = setmetatable({}, { __mode = "k" }),
	configsStore = { activeName = "Default", items = {} },
}

local ui = {}
local app = {}

--------------------------------------------------------------------------------
-- 3. SHARED UTILITIES & CUTSCENE DETECTOR
--------------------------------------------------------------------------------
local function bindClick(btn, fn)
	if not btn then return end
	btn.Active = true
	if btn:IsA("TextButton") or btn:IsA("ImageButton") then btn.AutoButtonColor = true end
	local busy = false
	table.insert(collections.connections, btn.Activated:Connect(function()
		if busy then return end
		busy = true
		pcall(fn)
		task.delay(0.08, function() busy = false end)
	end))
end

local function hasKeyword(nameLower, list)
	if not nameLower or nameLower == "" then return false end
	for _, kw in ipairs(list) do
		if string.find(nameLower, kw, 1, true) ~= nil then return true end
	end
	return false
end

local function clampVec3Magnitude(vec, maxMag)
	local mag = vec.Magnitude
	return (mag > maxMag and mag > 0) and (vec.Unit * maxMag) or vec
end

local function formatDurationHMS(totalSec)
	local sec = math.max(0, math.floor(tonumber(totalSec) or 0))
	return string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
end

local function isCutsceneActive(hrp)
	local now = os.clock()

	if cutsceneState.active and (now - cutsceneState.startedAt) >= cutsceneState.maxPauseSeconds then
		cutsceneState.active = false
		return false
	end

	local detected = false
	local cam = Workspace.CurrentCamera

	if cam and (cam.CameraType == Enum.CameraType.Scriptable or cam.CameraType == Enum.CameraType.Fixed) then
		detected = true
	end

	if not detected and cam and hrp and hrp.Parent then
		if (cam.CFrame.Position - hrp.Position).Magnitude > 65 then
			detected = true
		end
	end

	if not detected and playerGui then
		for _, desc in ipairs(playerGui:GetDescendants()) do
			if desc:IsA("GuiObject") and desc.Visible and desc ~= ui.gui and not desc:IsDescendantOf(ui.gui) then
				local nLow = desc.Name:lower()
				if hasKeyword(nLow, KEYWORDS.cutsceneGui) then
					detected = true
					break
				end
				if desc:IsA("TextLabel") or desc:IsA("TextButton") then
					local tLow = tostring(desc.Text or ""):lower()
					if string.find(tLow, "gerbang", 1, true) or string.find(tLow, "terbuka", 1, true) or string.find(tLow, "cutscene", 1, true) then
						detected = true
						break
					end
				end
			end
		end
	end

	if detected then
		if not cutsceneState.active then
			cutsceneState.active = true
			cutsceneState.startedAt = now
		end
		cutsceneState.lastDetectedAt = now
		return true
	end

	if cutsceneState.active then
		if (now - cutsceneState.lastDetectedAt) < cutsceneState.graceSeconds then
			return true
		end
		cutsceneState.active = false
	end

	return false
end

local function tapPos(pos, allowBottomHud)
	if state.closed then return end
	local cam = Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(540, 960)
	local maxY = allowBottomHud and math.max(120, vp.Y - 12) or math.max(120, math.min(vp.Y * 0.72, vp.Y - 120))
	local targetPos = Vector2.new(
		math.clamp(pos.X, 20, math.max(80, vp.X - 20)),
		math.clamp(pos.Y, 40, maxY)
	)
	if VIM then
		pcall(function()
			VIM:SendMouseButtonEvent(targetPos.X, targetPos.Y, 0, true, game, 1)
			VIM:SendMouseButtonEvent(targetPos.X, targetPos.Y, 0, false, game, 1)
		end)
	end
	if VirtualUser then
		pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton1(targetPos) end)
	end
end

local function pressKeyCode(keyCode)
	if not keyCode then return false end
	local sent = false
	if VIM then
		pcall(function()
			VIM:SendKeyEvent(true, keyCode, false, game)
			sent = true
		end)
		task.delay(0.05, function()
			pcall(function()
				if VIM then VIM:SendKeyEvent(false, keyCode, false, game) end
			end)
		end)
	end
	if not sent and VirtualUser then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:SetKeyDown("r")
			task.delay(0.05, function()
				pcall(function() VirtualUser:SetKeyUp("r") end)
			end)
			sent = true
		end)
	end
	return sent
end

--------------------------------------------------------------------------------
-- 4. UI CONSTRUCTION & LAYOUT HELPERS
--------------------------------------------------------------------------------
local function mountGui(screenGui)
	local mounted = false
	for _, parentTarget in ipairs({ playerGui, (typeof(gethui) == "function") and gethui() or nil, game:GetService("CoreGui") }) do
		if parentTarget and not mounted then
			pcall(function()
				local old = parentTarget:FindFirstChild("ButoAuto")
				if old then old:Destroy() end
				screenGui.Parent = parentTarget
				if screenGui.Parent == parentTarget then mounted = true end
			end)
		end
	end
	return mounted
end

ui.gui = Instance.new("ScreenGui")
ui.gui.Name, ui.gui.ResetOnSpawn, ui.gui.IgnoreGuiInset, ui.gui.DisplayOrder, ui.gui.ZIndexBehavior, ui.gui.Enabled =
	"ButoAuto", false, true, 2147483647, Enum.ZIndexBehavior.Sibling, true

if not mountGui(ui.gui) then warn("[BUTO] Gagal mount ScreenGui.") return end

local function addCorner(inst, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius, c.Parent = UDim.new(0, radius or 5), inst
	return c
end

local function addPadding(inst, padX, padY)
	local p = Instance.new("UIPadding")
	p.PaddingTop, p.PaddingBottom, p.PaddingLeft, p.PaddingRight, p.Parent =
		UDim.new(0, padY or 3), UDim.new(0, padY or 3), UDim.new(0, padX or 4), UDim.new(0, padX or 4), inst
	return p
end

ui.frame, ui.titleBar, ui.title = Instance.new("Frame"), Instance.new("Frame"), Instance.new("TextLabel")
ui.frame.Name, ui.frame.Size, ui.frame.AnchorPoint, ui.frame.Position, ui.frame.BackgroundColor3, ui.frame.BorderSizePixel, ui.frame.Active, ui.frame.Visible, ui.frame.ZIndex, ui.frame.Parent =
	"MainMenuFrame", UDim2.fromOffset(PANEL_W, 134), Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0), Color3.fromRGB(24, 24, 32), 0, true, true, 10, ui.gui
ui.titleBar.Size, ui.titleBar.BackgroundColor3, ui.titleBar.BorderSizePixel, ui.titleBar.Active, ui.titleBar.ZIndex, ui.titleBar.Parent =
	UDim2.new(1, 0, 0, TITLE_H), Color3.fromRGB(44, 46, 62), 0, true, 11, ui.frame
ui.title.Size, ui.title.Position, ui.title.BackgroundTransparency, ui.title.TextColor3, ui.title.Text, ui.title.TextXAlignment, ui.title.TextTruncate, ui.title.Font, ui.title.TextSize, ui.title.ZIndex, ui.title.Parent =
	UDim2.new(1, -40, 1, 0), UDim2.new(0, 6, 0, 0), 1, Color3.fromRGB(255, 255, 255), "BUTO MAIN MENU", Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd, Enum.Font.SourceSansBold, TXT_SZ, 12, ui.titleBar
addCorner(ui.frame, 6); addCorner(ui.titleBar, 6)

local function makeTopBtn(text, xOffset, bgColor)
	local b = Instance.new("TextButton")
	b.Size, b.Position, b.BackgroundColor3, b.TextColor3, b.Text, b.Font, b.TextSize, b.Active, b.ZIndex, b.Parent =
		UDim2.fromOffset(16, TITLE_H - 4), UDim2.new(1, xOffset, 0, 2), bgColor, Color3.fromRGB(255, 255, 255), text, Enum.Font.SourceSansBold, TXT_SZ, true, 12, ui.titleBar
	addCorner(b, 3)
	return b
end

ui.miniBtn, ui.closeBtn, ui.restoreBtn = makeTopBtn("-", -36, Color3.fromRGB(70, 74, 96)), makeTopBtn("X", -18, Color3.fromRGB(170, 50, 50)), Instance.new("TextButton")
ui.restoreBtn.Name, ui.restoreBtn.Size, ui.restoreBtn.Position, ui.restoreBtn.AnchorPoint, ui.restoreBtn.BackgroundColor3, ui.restoreBtn.TextColor3, ui.restoreBtn.Text, ui.restoreBtn.Font, ui.restoreBtn.TextSize, ui.restoreBtn.Active, ui.restoreBtn.Visible, ui.restoreBtn.ZIndex, ui.restoreBtn.Parent =
	"RestoreMenuBtn", UDim2.fromOffset(72, 28), UDim2.new(0.5, 0, 0, 8), Vector2.new(0.5, 0), Color3.fromRGB(44, 46, 62), Color3.fromRGB(255, 255, 255), "menu", Enum.Font.SourceSansBold, TXT_SZ, true, false, 50, ui.gui
addCorner(ui.restoreBtn, 6)

ui.menuBar, ui.menuDungeonHijauBtn, ui.menuTengahBtn = Instance.new("Frame"), Instance.new("TextButton"), Instance.new("TextButton")
ui.menuBar.Size, ui.menuBar.Position, ui.menuBar.BackgroundColor3, ui.menuBar.BorderSizePixel, ui.menuBar.ZIndex, ui.menuBar.Parent =
	UDim2.new(1, -6, 0, TAB_H), UDim2.new(0, 3, 0, TITLE_H + 2), Color3.fromRGB(30, 31, 42), 0, 11, ui.frame
ui.menuDungeonHijauBtn.Size, ui.menuDungeonHijauBtn.Position, ui.menuDungeonHijauBtn.BackgroundColor3, ui.menuDungeonHijauBtn.TextColor3, ui.menuDungeonHijauBtn.Text, ui.menuDungeonHijauBtn.Font, ui.menuDungeonHijauBtn.TextSize, ui.menuDungeonHijauBtn.Active, ui.menuDungeonHijauBtn.ZIndex, ui.menuDungeonHijauBtn.Parent =
	UDim2.new(0.5, -2, 1, -4), UDim2.new(0, 2, 0, 2), Color3.fromRGB(45, 145, 85), Color3.fromRGB(255, 255, 255), "dungeon hijau", Enum.Font.SourceSansBold, TXT_SZ, true, 12, ui.menuBar
ui.menuTengahBtn.Size, ui.menuTengahBtn.Position, ui.menuTengahBtn.BackgroundColor3, ui.menuTengahBtn.TextColor3, ui.menuTengahBtn.Text, ui.menuTengahBtn.Font, ui.menuTengahBtn.TextSize, ui.menuTengahBtn.Active, ui.menuTengahBtn.ZIndex, ui.menuTengahBtn.Parent =
	UDim2.new(0.5, -2, 1, -4), UDim2.new(0.5, 0, 0, 2), Color3.fromRGB(55, 110, 185), Color3.fromRGB(255, 255, 255), "tengah", Enum.Font.SourceSansBold, TXT_SZ, true, 12, ui.menuBar
addCorner(ui.menuBar, 4); addCorner(ui.menuDungeonHijauBtn, 3); addCorner(ui.menuTengahBtn, 3)

local contentTopY = TITLE_H + TAB_H + 5
ui.mainContent, ui.mainLayout = Instance.new("ScrollingFrame"), Instance.new("UIListLayout")
ui.mainContent.Size, ui.mainContent.Position, ui.mainContent.BackgroundTransparency, ui.mainContent.BorderSizePixel, ui.mainContent.ScrollBarThickness, ui.mainContent.ScrollingDirection, ui.mainContent.AutomaticCanvasSize, ui.mainContent.CanvasSize, ui.mainContent.Visible, ui.mainContent.ZIndex, ui.mainContent.Parent =
	UDim2.new(1, -6, 1, -(contentTopY + 3)), UDim2.new(0, 3, 0, contentTopY), 1, 0, 3, Enum.ScrollingDirection.Y, Enum.AutomaticSize.None, UDim2.new(0, 0, 0, 0), true, 11, ui.frame
ui.mainLayout.FillDirection, ui.mainLayout.Padding, ui.mainLayout.SortOrder, ui.mainLayout.Parent =
	Enum.FillDirection.Vertical, UDim.new(0, CARD_GAP), Enum.SortOrder.LayoutOrder, ui.mainContent

local function makeCollapsibleCard(parent, titleText, expandedHeightPx, orderIdx, accentColor, defaultCollapsed)
	local collapsedHeightPx, isCollapsed = HDR_H + 6, (defaultCollapsed == true)
	local card, hdr, subMiniBtn, body = Instance.new("Frame"), Instance.new("TextLabel"), Instance.new("TextButton"), Instance.new("Frame")

	card.Size, card.BackgroundColor3, card.BorderSizePixel, card.LayoutOrder, card.ClipsDescendants, card.ZIndex, card.Parent =
		UDim2.new(1, -2, 0, isCollapsed and collapsedHeightPx or expandedHeightPx), Color3.fromRGB(34, 34, 45), 0, orderIdx, true, 12, parent
	hdr.Size, hdr.BackgroundTransparency, hdr.TextColor3, hdr.Text, hdr.TextXAlignment, hdr.TextTruncate, hdr.Font, hdr.TextSize, hdr.ZIndex, hdr.Parent =
		UDim2.new(1, -20, 0, HDR_H), 1, accentColor or Color3.fromRGB(165, 190, 245), titleText, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd, Enum.Font.SourceSansBold, TXT_SZ, 13, card
	subMiniBtn.Size, subMiniBtn.Position, subMiniBtn.BackgroundColor3, subMiniBtn.TextColor3, subMiniBtn.Text, subMiniBtn.Font, subMiniBtn.TextSize, subMiniBtn.Active, subMiniBtn.ZIndex, subMiniBtn.Parent =
		UDim2.fromOffset(16, HDR_H), UDim2.new(1, -16, 0, 0), Color3.fromRGB(56, 60, 78), Color3.fromRGB(255, 255, 255), isCollapsed and "+" or "-", Enum.Font.SourceSansBold, TXT_SZ, true, 14, card
	addCorner(card, 5); addPadding(card, 4, 3); addCorner(subMiniBtn, 3)

	local bodyTop = HDR_H + 2
	body.Size, body.Position, body.BackgroundTransparency, body.Visible, body.ZIndex, body.Parent =
		UDim2.new(1, 0, 1, -bodyTop), UDim2.new(0, 0, 0, bodyTop), 1, not isCollapsed, 13, card

	local ctrl = {
		card = card, body = body, expandedHeight = expandedHeightPx, collapsedHeight = collapsedHeightPx,
		setCollapsed = function(collapsed)
			isCollapsed = (collapsed == true)
			body.Visible, subMiniBtn.Text = not isCollapsed, isCollapsed and "+" or "-"
			card.Size = UDim2.new(1, -2, 0, isCollapsed and collapsedHeightPx or expandedHeightPx)
			if app.syncMainMenuHeight then app.syncMainMenuHeight() end
		end,
		isCollapsed = function() return isCollapsed end,
	}
	bindClick(subMiniBtn, function() if not state.closed then ctrl.setCollapsed(not isCollapsed) end end)
	table.insert(collections.subMenuControllers, ctrl)
	return card, body, ctrl
end

local function collapseAllSubMenus()
	for _, ctrl in ipairs(collections.subMenuControllers) do
		if ctrl and ctrl.setCollapsed then ctrl.setCollapsed(true) end
	end
	if app.syncMainMenuHeight then app.syncMainMenuHeight() end
end

local function centerMainMenu()
	if state.closed or not ui.frame or not ui.frame.Parent then return end
	ui.frame.AnchorPoint, ui.frame.Position = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0)
end

app.syncMainMenuHeight = function()
	if state.closed or not ui.frame or not ui.frame.Parent then return end
	local totalH, visibleCount = 0, 0
	for _, ctrl in ipairs(collections.subMenuControllers) do
		if ctrl and ctrl.card and ctrl.card.Parent and ctrl.card.Visible then
			totalH += ctrl.isCollapsed() and ctrl.collapsedHeight or ctrl.expandedHeight
			visibleCount += 1
		end
	end
	if visibleCount > 1 then totalH += (visibleCount - 1) * CARD_GAP end
	ui.frame.AnchorPoint, ui.frame.Position = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0)
	ui.frame.Size = UDim2.fromOffset(PANEL_W, math.clamp(contentTopY + 3 + totalH + 4, MIN_H, MAX_H))
	ui.mainContent.CanvasSize = UDim2.new(0, 0, 0, totalH + 2)
end

-- Cards: Auto Farm, FPS Boost, Config, Status & History Popup
local _, controlHeightBody = makeCollapsibleCard(ui.mainContent, "AUTO FARM & ATAS", 72, 1, Color3.fromRGB(140, 215, 165), true)
local row2Y = BTN_H + 3
ui.toggleBtn, ui.hMinus, ui.hLabel, ui.hPlus = Instance.new("TextButton"), Instance.new("TextButton"), Instance.new("TextLabel"), Instance.new("TextButton")
ui.toggleBtn.Size, ui.toggleBtn.BackgroundColor3, ui.toggleBtn.TextColor3, ui.toggleBtn.Text, ui.toggleBtn.Font, ui.toggleBtn.TextSize, ui.toggleBtn.Active, ui.toggleBtn.ZIndex, ui.toggleBtn.Parent =
	UDim2.new(1, 0, 0, BTN_H), Color3.fromRGB(175, 45, 45), Color3.fromRGB(255, 255, 255), "FARM: OFF", Enum.Font.SourceSansBold, TXT_SZ, true, 14, controlHeightBody
ui.hMinus.Size, ui.hMinus.Position, ui.hMinus.BackgroundColor3, ui.hMinus.TextColor3, ui.hMinus.Text, ui.hMinus.Font, ui.hMinus.TextSize, ui.hMinus.Active, ui.hMinus.ZIndex, ui.hMinus.Parent =
	UDim2.new(0.22, -2, 0, BTN_H), UDim2.new(0, 0, 0, row2Y), Color3.fromRGB(72, 76, 98), Color3.fromRGB(255, 255, 255), "-", Enum.Font.SourceSansBold, TXT_SZ + 1, true, 14, controlHeightBody
ui.hLabel.Size, ui.hLabel.Position, ui.hLabel.BackgroundColor3, ui.hLabel.TextColor3, ui.hLabel.Text, ui.hLabel.Font, ui.hLabel.TextSize, ui.hLabel.ZIndex, ui.hLabel.Parent =
	UDim2.new(0.56, -2, 0, BTN_H), UDim2.new(0.22, 1, 0, row2Y), Color3.fromRGB(46, 48, 64), Color3.fromRGB(255, 255, 255), "ATAS: 9", Enum.Font.SourceSansBold, TXT_SZ, 14, controlHeightBody
ui.hPlus.Size, ui.hPlus.Position, ui.hPlus.BackgroundColor3, ui.hPlus.TextColor3, ui.hPlus.Text, ui.hPlus.Font, ui.hPlus.TextSize, ui.hPlus.Active, ui.hPlus.ZIndex, ui.hPlus.Parent =
	UDim2.new(0.22, -2, 0, BTN_H), UDim2.new(0.78, 2, 0, row2Y), Color3.fromRGB(72, 76, 98), Color3.fromRGB(255, 255, 255), "+", Enum.Font.SourceSansBold, TXT_SZ + 1, true, 14, controlHeightBody
addCorner(ui.toggleBtn, 4); addCorner(ui.hMinus, 3); addCorner(ui.hLabel, 3); addCorner(ui.hPlus, 3)

local _, fpsBody = makeCollapsibleCard(ui.mainContent, "FPS BOOST", 44, 2, Color3.fromRGB(130, 200, 255), true)
ui.fpsBoostBtn = Instance.new("TextButton")
ui.fpsBoostBtn.Size, ui.fpsBoostBtn.BackgroundColor3, ui.fpsBoostBtn.TextColor3, ui.fpsBoostBtn.Text, ui.fpsBoostBtn.Font, ui.fpsBoostBtn.TextSize, ui.fpsBoostBtn.Active, ui.fpsBoostBtn.ZIndex, ui.fpsBoostBtn.Parent =
	UDim2.new(1, 0, 0, BTN_H), Color3.fromRGB(55, 62, 86), Color3.fromRGB(255, 255, 255), "FPS BOOST: OFF", Enum.Font.SourceSansBold, TXT_SZ, true, 14, fpsBody
addCorner(ui.fpsBoostBtn, 4)

local _, configBody = makeCollapsibleCard(ui.mainContent, "CONFIG", 116, 3, Color3.fromRGB(130, 220, 175), true)
ui.configNameBox = Instance.new("TextBox")
ui.configNameBox.Size, ui.configNameBox.BackgroundColor3, ui.configNameBox.TextColor3, ui.configNameBox.PlaceholderText, ui.configNameBox.PlaceholderColor3, ui.configNameBox.Text, ui.configNameBox.ClearTextOnFocus, ui.configNameBox.Font, ui.configNameBox.TextSize, ui.configNameBox.ZIndex, ui.configNameBox.Parent =
	UDim2.new(1, 0, 0, 18), Color3.fromRGB(42, 42, 56), Color3.fromRGB(255, 255, 255), "Nama config...", Color3.fromRGB(150, 155, 175), "Default", false, Enum.Font.SourceSans, TXT_SZ, 14, configBody
addCorner(ui.configNameBox, 3)

local function makeCfgActBtn(text, wScale, xScale, xOff, bgColor)
	local b = Instance.new("TextButton")
	b.Size, b.Position, b.BackgroundColor3, b.TextColor3, b.Text, b.Font, b.TextSize, b.Active, b.ZIndex, b.Parent =
		UDim2.new(wScale, -2, 0, 18), UDim2.new(xScale, xOff, 0, 20), bgColor, Color3.fromRGB(255, 255, 255), text, Enum.Font.SourceSansBold, TXT_SZ, true, 14, configBody
	addCorner(b, 3)
	return b
end

ui.saveCfgBtn, ui.editCfgBtn, ui.delCfgBtn =
	makeCfgActBtn("Save", 0.34, 0, 0, Color3.fromRGB(45, 135, 88)),
	makeCfgActBtn("Edit", 0.33, 0.34, 1, Color3.fromRGB(170, 128, 35)),
	makeCfgActBtn("Del", 0.33, 0.67, 2, Color3.fromRGB(170, 48, 48))

ui.configScroll, ui.configLayout = Instance.new("ScrollingFrame"), Instance.new("UIListLayout")
ui.configScroll.Size, ui.configScroll.Position, ui.configScroll.BackgroundColor3, ui.configScroll.BorderSizePixel, ui.configScroll.ScrollBarThickness, ui.configScroll.CanvasSize, ui.configScroll.ZIndex, ui.configScroll.Parent =
	UDim2.new(1, 0, 1, -41), UDim2.new(0, 0, 0, 41), Color3.fromRGB(22, 22, 30), 0, 2, UDim2.new(0, 0, 0, 0), 14, configBody
ui.configLayout.Padding, ui.configLayout.SortOrder, ui.configLayout.Parent = UDim.new(0, 2), Enum.SortOrder.LayoutOrder, ui.configScroll
addCorner(ui.configScroll, 3)

local _, statusBody = makeCollapsibleCard(ui.mainContent, "STATUS", 116, 4, Color3.fromRGB(235, 195, 120), true)
ui.infoLabel, ui.historyBtn = Instance.new("TextLabel"), Instance.new("TextButton")
ui.infoLabel.Size, ui.infoLabel.Position, ui.infoLabel.BackgroundTransparency, ui.infoLabel.TextColor3, ui.infoLabel.Text, ui.infoLabel.TextXAlignment, ui.infoLabel.TextYAlignment, ui.infoLabel.TextWrapped, ui.infoLabel.Font, ui.infoLabel.TextSize, ui.infoLabel.ZIndex, ui.infoLabel.Parent =
	UDim2.new(1, 0, 0, 72), UDim2.new(0, 0, 0, 0), 1, Color3.fromRGB(235, 235, 240), "Menu: tengah\nPVP: UNKNOWN\nHadiah: -\nStatus: Idle\nDurasi: 00:00:00", Enum.TextXAlignment.Left, Enum.TextYAlignment.Top, true, Enum.Font.SourceSans, TXT_SZ, 14, statusBody
ui.historyBtn.Size, ui.historyBtn.Position, ui.historyBtn.BackgroundColor3, ui.historyBtn.TextColor3, ui.historyBtn.Text, ui.historyBtn.Font, ui.historyBtn.TextSize, ui.historyBtn.Active, ui.historyBtn.ZIndex, ui.historyBtn.Parent =
	UDim2.new(1, 0, 0, 18), UDim2.new(0, 0, 0, 74), Color3.fromRGB(68, 92, 148), Color3.fromRGB(255, 255, 255), "History (0)", Enum.Font.SourceSansBold, TXT_SZ, true, 14, statusBody
addCorner(ui.historyBtn, 3)

-- Floating Status Panel when Main Menu is minimized
ui.miniStatusFrame, ui.miniStatusTitleBar, ui.miniStatusTitle, ui.miniStatusLabel =
	Instance.new("Frame"), Instance.new("Frame"), Instance.new("TextLabel"), Instance.new("TextLabel")
ui.miniStatusFrame.Name, ui.miniStatusFrame.Size, ui.miniStatusFrame.Position, ui.miniStatusFrame.AnchorPoint, ui.miniStatusFrame.BackgroundColor3, ui.miniStatusFrame.BorderSizePixel, ui.miniStatusFrame.Active, ui.miniStatusFrame.Visible, ui.miniStatusFrame.ZIndex, ui.miniStatusFrame.Parent =
	"MiniStatusPanel", UDim2.fromOffset(PANEL_W, 114), UDim2.fromOffset(12, 44), Vector2.new(0, 0), Color3.fromRGB(24, 24, 32), 0, true, false, 20, ui.gui
ui.miniStatusTitleBar.Size, ui.miniStatusTitleBar.BackgroundColor3, ui.miniStatusTitleBar.BorderSizePixel, ui.miniStatusTitleBar.ZIndex, ui.miniStatusTitleBar.Parent =
	UDim2.new(1, 0, 0, TITLE_H), Color3.fromRGB(62, 54, 36), 0, 21, ui.miniStatusFrame
ui.miniStatusTitle.Size, ui.miniStatusTitle.Position, ui.miniStatusTitle.BackgroundTransparency, ui.miniStatusTitle.TextColor3, ui.miniStatusTitle.Text, ui.miniStatusTitle.TextXAlignment, ui.miniStatusTitle.Font, ui.miniStatusTitle.TextSize, ui.miniStatusTitle.ZIndex, ui.miniStatusTitle.Parent =
	UDim2.new(1, -12, 1, 0), UDim2.new(0, 6, 0, 0), 1, Color3.fromRGB(245, 210, 135), "STATUS", Enum.TextXAlignment.Left, Enum.Font.SourceSansBold, TXT_SZ, 22, ui.miniStatusTitleBar
ui.miniStatusLabel.Size, ui.miniStatusLabel.Position, ui.miniStatusLabel.BackgroundTransparency, ui.miniStatusLabel.TextColor3, ui.miniStatusLabel.Text, ui.miniStatusLabel.TextXAlignment, ui.miniStatusLabel.TextYAlignment, ui.miniStatusLabel.TextWrapped, ui.miniStatusLabel.Font, ui.miniStatusLabel.TextSize, ui.miniStatusLabel.ZIndex, ui.miniStatusLabel.Parent =
	UDim2.new(1, -10, 1, -(TITLE_H + 4)), UDim2.new(0, 5, 0, TITLE_H + 2), 1, Color3.fromRGB(235, 235, 240), "Menu: tengah\nPVP: UNKNOWN\nHadiah: -\nStatus: Idle\nDurasi: 00:00:00", Enum.TextXAlignment.Left, Enum.TextYAlignment.Top, true, Enum.Font.SourceSans, TXT_SZ, 22, ui.miniStatusFrame
addCorner(ui.miniStatusFrame, 6); addCorner(ui.miniStatusTitleBar, 6)

ui.historyFrame, ui.histTitleBar, ui.histTitle, ui.histCloseBtn, ui.historyScroll, ui.historyListLayout =
	Instance.new("Frame"), Instance.new("Frame"), Instance.new("TextLabel"), Instance.new("TextButton"), Instance.new("ScrollingFrame"), Instance.new("UIListLayout")
ui.historyFrame.Name, ui.historyFrame.Size, ui.historyFrame.Position, ui.historyFrame.AnchorPoint, ui.historyFrame.BackgroundColor3, ui.historyFrame.BorderSizePixel, ui.historyFrame.Active, ui.historyFrame.Visible, ui.historyFrame.ZIndex, ui.historyFrame.Parent =
	"RewardHistoryMenu", UDim2.fromOffset(PANEL_W, 210), UDim2.fromOffset(258, 80), Vector2.new(0, 0), Color3.fromRGB(24, 24, 32), 0, true, false, 20, ui.gui
ui.histTitleBar.Size, ui.histTitleBar.BackgroundColor3, ui.histTitleBar.BorderSizePixel, ui.histTitleBar.ZIndex, ui.histTitleBar.Parent =
	UDim2.new(1, 0, 0, TITLE_H), Color3.fromRGB(48, 56, 82), 0, 21, ui.historyFrame
ui.histTitle.Size, ui.histTitle.Position, ui.histTitle.BackgroundTransparency, ui.histTitle.TextColor3, ui.histTitle.Text, ui.histTitle.TextXAlignment, ui.histTitle.Font, ui.histTitle.TextSize, ui.histTitle.ZIndex, ui.histTitle.Parent =
	UDim2.new(1, -24, 1, 0), UDim2.new(0, 6, 0, 0), 1, Color3.fromRGB(255, 255, 255), "HISTORY HADIAH", Enum.TextXAlignment.Left, Enum.Font.SourceSansBold, TXT_SZ, 22, ui.histTitleBar
ui.histCloseBtn.Size, ui.histCloseBtn.Position, ui.histCloseBtn.BackgroundColor3, ui.histCloseBtn.TextColor3, ui.histCloseBtn.Text, ui.histCloseBtn.Font, ui.histCloseBtn.TextSize, ui.histCloseBtn.Active, ui.histCloseBtn.ZIndex, ui.histCloseBtn.Parent =
	UDim2.fromOffset(16, TITLE_H - 4), UDim2.new(1, -18, 0, 2), Color3.fromRGB(170, 50, 50), Color3.fromRGB(255, 255, 255), "X", Enum.Font.SourceSansBold, TXT_SZ, true, 22, ui.histTitleBar
ui.historyScroll.Size, ui.historyScroll.Position, ui.historyScroll.BackgroundColor3, ui.historyScroll.BorderSizePixel, ui.historyScroll.ScrollBarThickness, ui.historyScroll.CanvasSize, ui.historyScroll.ZIndex, ui.historyScroll.Parent =
	UDim2.new(1, -8, 1, -(TITLE_H + 8)), UDim2.new(0, 4, 0, TITLE_H + 4), Color3.fromRGB(30, 30, 40), 0, 3, UDim2.new(0, 0, 0, 0), 21, ui.historyFrame
ui.historyListLayout.FillDirection, ui.historyListLayout.Padding, ui.historyListLayout.SortOrder, ui.historyListLayout.Parent =
	Enum.FillDirection.Vertical, UDim.new(0, 3), Enum.SortOrder.LayoutOrder, ui.historyScroll
addCorner(ui.historyFrame, 6); addCorner(ui.histTitleBar, 6); addCorner(ui.histCloseBtn, 3); addCorner(ui.historyScroll, 4); addPadding(ui.historyScroll, 4, 4)

local function positionMinimizedStatusAndHistory()
	if state.closed then return end
	local cam = Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(800, 600)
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

--------------------------------------------------------------------------------
-- 5. UI STATE SYNCHRONIZATION & TELEMETRY
--------------------------------------------------------------------------------
local function syncMenuTabsUI()
	local isGreen = (state.mode == "dungeon hijau")
	ui.menuDungeonHijauBtn.BackgroundColor3, ui.menuDungeonHijauBtn.TextColor3 =
		isGreen and Color3.fromRGB(45, 145, 85) or Color3.fromRGB(52, 56, 76), isGreen and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(215, 220, 238)
	ui.menuTengahBtn.BackgroundColor3, ui.menuTengahBtn.TextColor3 =
		(not isGreen) and Color3.fromRGB(55, 110, 185) or Color3.fromRGB(52, 56, 76), (not isGreen) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(215, 220, 238)
end

local function syncHeightLabel()
	if ui.hLabel and ui.hLabel.Parent then ui.hLabel.Text = "ATAS: " .. tostring(cfg.height) end
end

local function syncFpsBoostButton()
	if ui.fpsBoostBtn and ui.fpsBoostBtn.Parent then
		ui.fpsBoostBtn.Text, ui.fpsBoostBtn.BackgroundColor3 =
			fps.enabled and "FPS BOOST: ON" or "FPS BOOST: OFF", fps.enabled and Color3.fromRGB(35, 155, 105) or Color3.fromRGB(55, 62, 86)
	end
end

local function updateFarmDurationTracker()
	local now = os.clock()
	if state.running and not state.closed then
		if state.lastTick ~= nil then state.elapsed += math.max(0, now - state.lastTick) end
		state.lastTick = now
	else
		state.lastTick = nil
	end
end

app.renderStatusPanel = function()
	if state.closed then return end
	updateFarmDurationTracker()
	local pvpText = (state.durgaDefeatedPvpOn and state.pvpStatus == "ON") and "ON (PVP->andariwxyz)" or tostring(state.pvpStatus or "UNKNOWN")
	local formattedText = string.format("Menu: %s\nPVP: %s\nHadiah: %s\n%s\nDurasi: %s", state.mode, pvpText, tostring(state.lastRewardText or "-"), state.statusLine, formatDurationHMS(state.elapsed))
	if ui.infoLabel and ui.infoLabel.Parent then ui.infoLabel.Text = formattedText end
	if ui.miniStatusLabel and ui.miniStatusLabel.Parent then ui.miniStatusLabel.Text = formattedText end
end

local function setStatusText(txt)
	if type(txt) == "string" and txt ~= "" then state.statusLine = txt end
	if app.renderStatusPanel then app.renderStatusPanel() end
end

app.refreshHistoryMenuUI = function()
	if state.closed or not ui.historyScroll or not ui.historyScroll.Parent then return end
	for _, ch in ipairs(ui.historyScroll:GetChildren()) do
		if ch:IsA("Frame") then ch:Destroy() end
	end
	local count = #state.rewardHistory
	for idx = count, 1, -1 do
		local entry, itemRow, lbl = state.rewardHistory[idx], Instance.new("Frame"), Instance.new("TextLabel")
		itemRow.Size, itemRow.BackgroundColor3, itemRow.BorderSizePixel, itemRow.LayoutOrder, itemRow.ZIndex, itemRow.Parent =
			UDim2.new(1, -4, 0, 26), Color3.fromRGB(40, 40, 54), 0, (count - idx) + 1, 22, ui.historyScroll
		addCorner(itemRow, 3)
		lbl.Size, lbl.Position, lbl.BackgroundTransparency, lbl.TextColor3, lbl.TextXAlignment, lbl.TextWrapped, lbl.Font, lbl.TextSize, lbl.Text, lbl.ZIndex, lbl.Parent =
			UDim2.new(1, -6, 1, 0), UDim2.new(0, 3, 0, 0), 1, Color3.fromRGB(240, 240, 248), Enum.TextXAlignment.Left, true, Enum.Font.SourceSans, TXT_SZ, string.format("#%d [%s] %s", idx, tostring(entry.time), tostring(entry.text)), 23, itemRow
	end
	ui.historyScroll.CanvasSize = UDim2.new(0, 0, 0, math.max(0, count * 29))
end

--------------------------------------------------------------------------------
-- 6. ZONE, BRIDGE, DURGA DEFEATED & SPAWN RESET RULES
--------------------------------------------------------------------------------
local function resetDungeonRoute(startIndex, resetProgress)
	local idx = math.clamp(startIndex or 1, 1, #DUNGEON_WAYPOINTS)
	routeState.index = idx
	routeState.clearedAt = nil
	if resetProgress then
		routeState.lastVisitedIndex = idx
	end
end

local function resetBridge1StuckTimer()
	state.bridge1StuckAnchorPos = nil
	state.bridge1StuckSince = nil
end

local function resetChestRewardLock()
	state.chestClaimedThisOpening, state.pendingRewardCandidate, state.pendingRewardObj = false, nil, nil
	state.pendingRewardToken += 1
end

local function isNearSpawnOrigin(hrp)
	if not hrp or not hrp.Parent then return false end
	return (hrp.Position - SPAWN_ORIGIN_POS).Magnitude <= SPAWN_TRIGGER_RADIUS
end

local function isNearBridge1Zone(hrp)
	if not hrp or not hrp.Parent then return false end
	local pos = hrp.Position
	local b1Pos = FIXED_BRIDGES[1] and FIXED_BRIDGES[1].pos
	if b1Pos and (pos - b1Pos).Magnitude <= BRIDGE1_STUCK_AREA_RADIUS then return true end
	if (pos - BRIDGE1_STUCK_WARP_POS).Magnitude <= BRIDGE1_STUCK_AREA_RADIUS then return true end
	return (state.checkingBridgeId == 1)
end

local function handleBridge1Stuck15s(hrp)
	if state.closed or not state.running or state.bathariDurgaDefeated or not hrp or not hrp.Parent then
		resetBridge1StuckTimer()
		return false
	end
	if isNearSpawnOrigin(hrp) or (isInPasetranDurga and isInPasetranDurga(hrp)) then
		resetBridge1StuckTimer()
		return false
	end
	if not isNearBridge1Zone(hrp) then
		resetBridge1StuckTimer()
		return false
	end

	local now = os.clock()
	local pos = hrp.Position
	if state.bridge1StuckAnchorPos == nil or state.bridge1StuckSince == nil then
		state.bridge1StuckAnchorPos = pos
		state.bridge1StuckSince = now
		return false
	end

	if (pos - state.bridge1StuckAnchorPos).Magnitude > BRIDGE1_STUCK_MOVE_THRESHOLD then
		state.bridge1StuckAnchorPos = pos
		state.bridge1StuckSince = now
		return false
	end

	if (now - state.bridge1StuckSince) >= BRIDGE1_STUCK_SECONDS and (now - state.bridge1LastWarpClock) >= 2.0 then
		if isCutsceneActive(hrp) then return false end
		resetBridge1StuckTimer()
		state.bridge1LastWarpClock = now
		state.triggeringBridge = false
		state.emptyWaitStart = nil
		local dest = BRIDGE1_STUCK_WARP_POS + Vector3.new(0, math.max(2, tonumber(cfg.height) or 9), 0)
		hrp.Anchored = false
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.CFrame = CFrame.new(dest)
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		setStatusText(string.format("Terdiam 15d di Jembatan 1 -> TP (%.1f, %.1f, %.1f)", BRIDGE1_STUCK_WARP_POS.X, BRIDGE1_STUCK_WARP_POS.Y, BRIDGE1_STUCK_WARP_POS.Z))
		pcall(function()
			print(string.format("[BUTO][BRIDGE1-STUCK] Terdiam 15 detik di Jembatan 1 -> Teleport ke X: %.1f | Y: %.1f | Z: %.1f", BRIDGE1_STUCK_WARP_POS.X, BRIDGE1_STUCK_WARP_POS.Y, BRIDGE1_STUCK_WARP_POS.Z))
		end)
		return true
	end

	return false
end

local function disableBridgeChecksAfterDurgaDefeated()
	state.bathariDurgaDefeated = true
	state.spawnResetDoneForVisit = false
	FIXED_BRIDGES.pasetranDurgaReached = true
	state.bridge1Stopped, state.bridge2Stopped = true, true
	state.checkingBridgeId, state.triggeringBridge, state.emptyWaitStart = nil, false, nil
	state.preparedSafePos = nil
	resetBridge1StuckTimer()
end

local function resetBridgeRulesOnReturnToSpawn()
	state.bathariDurgaDefeated = false
	state.durgaDefeatedPvpOn = false
	FIXED_BRIDGES.pasetranDurgaReached = false
	FIXED_BRIDGES.lawangKoriReached = false
	FIXED_BRIDGES.lastDurgaCheck = 0
	state.lastLocName = nil
	state.bridge1Stopped, state.bridge2Stopped = false, false
	state.checkingBridgeId, state.triggeringBridge, state.emptyWaitStart = nil, false, nil
	state.preparedSafePos, state.lastGoodPos = nil, nil
	resetBridge1StuckTimer()
	resetChestRewardLock()
end

local function lockLawangKoriReached()
	if state.bathariDurgaDefeated then return end
	FIXED_BRIDGES.lawangKoriReached, state.bridge1Stopped = true, true
	if state.checkingBridgeId == 1 then state.checkingBridgeId, state.triggeringBridge = nil, false end
end

local function lockDurgaReachedPermanent()
	disableBridgeChecksAfterDurgaDefeated()
end

local function resetDurgaBridgeRules()
	resetBridgeRulesOnReturnToSpawn()
end

local function isAtLawangKori(hrp)
	if state.bathariDurgaDefeated then return false end
	if FIXED_BRIDGES.lawangKoriReached then state.bridge1Stopped = true return true end
	if (state.lastLocName and hasKeyword(state.lastLocName:lower(), KEYWORDS.lawangKoriArea)) or (hrp and hrp.Parent and (hrp.Position - FIXED_BRIDGES.lawangKoriPos).Magnitude <= 140) then
		lockLawangKoriReached()
		return true
	end
	return false
end

local function findAliveDurgaModelNear(hrp, maxDist)
	local myPos = (hrp and hrp.Parent) and hrp.Position or nil
	local limit = maxDist or 600
	for _, entry in ipairs(collections.cachedEnemyEntries) do
		if entry.isDurga and entry.model and entry.model.Parent and entry.hum and entry.hum.Health > 0 and entry.root then
			if not myPos or (myPos - entry.root.Position).Magnitude <= limit then
				return entry.model, entry.root, entry.hum
			end
		end
	end
	for _, child in ipairs(Workspace:GetChildren()) do
		if child:IsA("Model") and child ~= player.Character and hasKeyword(child.Name:lower(), KEYWORDS.durgaArea) then
			local hum = child:FindFirstChildOfClass("Humanoid") or child:FindFirstChildWhichIsA("Humanoid", true)
			if hum and hum.Health > 0 then
				local root = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart")
				if root and (not myPos or (myPos - root.Position).Magnitude <= limit) then
					return child, root, hum
				end
			end
		end
	end
	return nil
end

local function isNearOrAtDurgaLocation(hrp)
	if state.lastLocName and hasKeyword(state.lastLocName:lower(), KEYWORDS.durgaArea) then return true end
	if hrp and hrp.Parent then
		local myPos = hrp.Position
		for _, child in ipairs(Workspace:GetChildren()) do
			if child ~= player.Character and hasKeyword(child.Name:lower(), KEYWORDS.durgaArea) then
				local targetPart = child:IsA("BasePart") and child or (child:IsA("Model") and (child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart")) or nil)
				if targetPart and (myPos - targetPart.Position).Magnitude <= 160 then return true end
			end
		end
	end
	return false
end

local function checkAndMarkBathariDurgaDefeated(hrp, targetModel)
	if state.spawnResetDoneForVisit or isNearSpawnOrigin(hrp) then
		resetBridgeRulesOnReturnToSpawn()
		return false
	end
	if targetModel and hasKeyword(targetModel.Name:lower(), KEYWORDS.durgaArea) then
		local tHum = targetModel:FindFirstChildOfClass("Humanoid") or targetModel:FindFirstChildWhichIsA("Humanoid", true)
		if not tHum or tHum.Health <= 0 then
			disableBridgeChecksAfterDurgaDefeated()
			pcall(function() print("[BUTO][DURGA] Bathari Durga kalah -> Cek jembatan 1 & 2 OFF.") end)
			return true
		end
	end
	return state.bathariDurgaDefeated
end

local function parsePvpFlagFromValue(val)
	if type(val) == "boolean" then return val and "ON" or "OFF"
	elseif type(val) == "number" then return (val ~= 0) and "ON" or "OFF"
	elseif type(val) == "string" then
		local low = val:lower()
		if string.find(low, "off", 1, true) or string.find(low, "disable", 1, true) or string.find(low, "nonaktif", 1, true) or string.find(low, "safe", 1, true) then return "OFF"
		elseif string.find(low, "on", 1, true) or string.find(low, "enable", 1, true) or string.find(low, "aktif", 1, true) or string.find(low, "combat", 1, true) then return "ON" end
	end
	return nil
end

local function detectPvpStatus()
	local wsPvp = Workspace:GetAttribute("PvP")
	if wsPvp ~= nil then
		local parsed = parsePvpFlagFromValue(wsPvp)
		if parsed then return parsed, "Attr:Workspace.PvP" end
	end
	for _, container in ipairs({ Workspace, player, player.Character }) do
		if container then
			for attrName, attrVal in pairs(container:GetAttributes()) do
				if string.find(tostring(attrName):lower(), "pvp", 1, true) then
					local parsed = parsePvpFlagFromValue(attrVal)
					if parsed then return parsed, "Attr:" .. container.Name .. "." .. tostring(attrName) end
				end
			end
		end
	end
	return "UNKNOWN", "Workspace.PvP tidak ditemukan"
end

local function logPvpStatusIfChanged(force)
	local now = os.clock()
	if not force and (now - state.lastPvpLog) < 1.2 then return end
	local status, src = detectPvpStatus()
	if force or status ~= state.pvpStatus or src ~= state.pvpSource then
		local prev = state.pvpStatus
		state.prevPvpStatus, state.pvpStatus, state.pvpSource, state.lastPvpLog = prev, status, src, now
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if isNearSpawnOrigin(hrp) then
			resetBridgeRulesOnReturnToSpawn()
		elseif status == "OFF" and (prev == "ON" or state.durgaDefeatedPvpOn or state.bathariDurgaDefeated) then
			resetBridgeRulesOnReturnToSpawn()
		end
		if app.renderStatusPanel then app.renderStatusPanel() end
	end
end

local function getCurrentLocationName(hrp)
	if not hrp or not hrp.Parent then return nil end
	local attrLoc = player:GetAttribute("Location") or player:GetAttribute("Zone") or player:GetAttribute("Area")
		or (player.Character and (player.Character:GetAttribute("Location") or player.Character:GetAttribute("Zone") or player.Character:GetAttribute("Area")))
	if type(attrLoc) == "string" and attrLoc ~= "" then return attrLoc end
	return ((hrp.Position - FIXED_BRIDGES.lawangKoriPos).Magnitude <= 140) and "Jembatan_16_LawangKori" or nil
end

function isInPasetranDurga(hrp)
	if findAliveDurgaModelNear(hrp, 600) then
		state.bathariDurgaDefeated = false
		return false
	end
	if state.bathariDurgaDefeated or FIXED_BRIDGES.pasetranDurgaReached then return true end
	if not hrp or not hrp.Parent then return false end
	local now = os.clock()
	if (now - (FIXED_BRIDGES.lastDurgaCheck or 0)) < 1.5 and FIXED_BRIDGES.pasetranDurgaReached then return true end
	FIXED_BRIDGES.lastDurgaCheck = now
	if isNearOrAtDurgaLocation(hrp) then
		disableBridgeChecksAfterDurgaDefeated()
		return true
	end
	return false
end

local function getRemainingDungeonEnemiesFromGui()
	local guiRoot = playerGui and playerGui:FindFirstChild("InfoDungeon")
	if not guiRoot then return nil end
	for _, desc in ipairs(guiRoot:GetDescendants()) do
		if desc:IsA("TextLabel") or desc:IsA("TextButton") then
			local countStr = string.match(tostring(desc.Text or ""):lower(), "(%d+)%s*musuh%s*tersisa")
			if countStr then return tonumber(countStr) end
		end
	end
	return nil
end

local function hasEnemyNearBridge1()
	if state.bathariDurgaDefeated then return false, nil end
	local b1Pos = FIXED_BRIDGES[1] and FIXED_BRIDGES[1].pos
	if not b1Pos or not app.collectAllAliveEnemyLocations then return false, nil end
	for _, item in ipairs(app.collectAllAliveEnemyLocations()) do
		if item.pos and (item.pos - b1Pos).Magnitude <= JEMBATAN_1_LOCK_RADIUS then
			return true, item
		end
	end
	return false, nil
end

--------------------------------------------------------------------------------
-- 7. CHEST REWARD LISTENER
--------------------------------------------------------------------------------
local function isInsideDurgaChestGui(obj)
	if not obj or not obj.Parent or obj == ui.gui or obj:IsDescendantOf(ui.gui) then return false end
	local anc = obj.Parent
	while anc and anc ~= playerGui do
		local low = anc.Name:lower()
		if string.find(low, "sinematikpetihadiah", 1, true) or string.find(low, "petihadiah", 1, true)
			or string.find(low, "peti_hadiah", 1, true) or string.find(low, "peti bathari durga", 1, true)
			or string.find(low, "batharidurga", 1, true) or string.find(low, "durga", 1, true)
			or string.find(low, "chest", 1, true)
		then return true end
		anc = anc.Parent
	end
	return false
end

local function isValidChestReward(rawText)
	local clean = tostring(rawText or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if clean == "" or #clean > 36 then return nil end
	if string.find(clean, "·", 1, true) or string.find(clean, "|", 1, true) or string.find(clean, "/", 1, true) or string.find(clean, "\n", 1, true) then
		return nil
	end
	local low = clean:lower()
	if string.find(low, "pemenang", 1, true) or string.find(low, "putaran gratis", 1, true)
		or string.find(low, "untuk mendapatkan", 1, true) or string.find(low, "peti anugerah", 1, true)
		or string.find(low, "takdir harta", 1, true) or string.find(low, "tersimpan di data peran", 1, true)
		or string.find(low, "@", 1, true)
	then return nil end

	if low == "joran naga geni" or low == "joran naga negi"
		or string.match(low, "^joran%s*naga%s*geni%s*%(?1x?%)?$")
		or string.match(low, "^1x%s*joran%s*naga%s*geni$")
	then
		return "Joran Naga Geni", true
	end

	local multA = string.match(low, "^putaran%s*peran%s*([1-5])%s*x$")
		or string.match(low, "^putaran%s*peran%s*x%s*([1-5])$")
		or string.match(low, "^putaran%s*peran%s*%(([1-5])x?%)$")
	if multA then return string.format("Putaran Peran %sx", multA), true end

	local multB = string.match(low, "^([1-5])%s*x%s*putaran%s*peran$") or string.match(low, "^x%s*([1-5])%s*putaran%s*peran$")
	if multB then return string.format("Putaran Peran %sx", multB), true end

	if low == "putaran peran" then
		return "Putaran Peran", false
	end
	return nil
end

local function findSiblingMultiplier(obj)
	local container = obj and obj.Parent
	for _ = 1, 2 do
		if not container or container == playerGui then break end
		for _, desc in ipairs(container:GetDescendants()) do
			if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and desc ~= obj and desc.Visible then
				local txt = tostring(desc.Text or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
				local m = string.match(txt, "^([1-5])%s*x$") or string.match(txt, "^x%s*([1-5])$")
				if m then return m end
			end
		end
		container = container.Parent
	end
	return nil
end

local function commitRewardObtained(finalText)
	if state.chestClaimedThisOpening or not finalText then return end
	local low, now = finalText:lower(), os.clock()
	if low == state.lastRecordedRewardNorm and (now - state.lastRewardStamp) < 3.0 then return end

	state.chestClaimedThisOpening, state.lastRecordedRewardNorm, state.lastRewardStamp, state.lastRewardText = true, low, now, finalText
	state.pendingRewardCandidate, state.pendingRewardObj = nil, nil
	table.insert(state.rewardHistory, { time = os.date("%H:%M:%S"), text = finalText })
	if #state.rewardHistory > 50 then table.remove(state.rewardHistory, 1) end
	if ui.historyBtn and ui.historyBtn.Parent then ui.historyBtn.Text = string.format("History (%d)", #state.rewardHistory) end
	if ui.historyFrame.Visible and app.refreshHistoryMenuUI then app.refreshHistoryMenuUI() end
	if app.renderStatusPanel then app.renderStatusPanel() end
end

local function recordRewardObtained(rewardText, sourceObj)
	if state.chestClaimedThisOpening then return end
	local extracted, isComplete = isValidChestReward(rewardText)
	if not extracted then return end
	if not isComplete and extracted == "Putaran Peran" then
		local sibMult = findSiblingMultiplier(sourceObj)
		if sibMult then
			extracted, isComplete = string.format("Putaran Peran %sx", sibMult), true
		end
	end
	state.pendingRewardCandidate, state.pendingRewardObj = extracted, sourceObj
	state.pendingRewardToken += 1
	local myToken = state.pendingRewardToken
	task.delay(0.65, function()
		if state.closed or state.chestClaimedThisOpening or myToken ~= state.pendingRewardToken then return end
		local finalText = state.pendingRewardCandidate
		if finalText == "Putaran Peran" then
			local sibMult = findSiblingMultiplier(state.pendingRewardObj)
			finalText = sibMult and string.format("Putaran Peran %sx", sibMult) or "Putaran Peran 1x"
		end
		commitRewardObtained(finalText)
	end)
end

local function hookRewardListeners()
	local function checkObjForReward(obj)
		if not obj or state.closed or state.chestClaimedThisOpening or obj == ui.gui or obj:IsDescendantOf(ui.gui) then return end
		if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Visible and isInsideDurgaChestGui(obj) then
			recordRewardObtained(obj.Text, obj)
		end
	end
	local function attachToChestObject(desc)
		if not desc or state.closed or desc == ui.gui or desc:IsDescendantOf(ui.gui) then return end
		if isInsideDurgaChestGui(desc) and (desc:IsA("GuiObject") or desc:IsA("ScreenGui")) then
			if desc:IsA("GuiObject") then
				table.insert(collections.connections, desc:GetPropertyChangedSignal("Visible"):Connect(function()
					if not desc.Visible then resetChestRewardLock() elseif desc:IsA("TextLabel") or desc:IsA("TextButton") then checkObjForReward(desc) end
				end))
			end
			table.insert(collections.connections, desc.AncestryChanged:Connect(function(_, parent) if not parent then resetChestRewardLock() end end))
		end
		if not (desc:IsA("TextLabel") or desc:IsA("TextButton")) or not isInsideDurgaChestGui(desc) or collections.hookedRewardObjects[desc] then return end
		collections.hookedRewardObjects[desc] = true
		task.defer(function() checkObjForReward(desc) end)
		table.insert(collections.connections, desc:GetPropertyChangedSignal("Text"):Connect(function() checkObjForReward(desc) end))
	end
	if playerGui then
		for _, desc in ipairs(playerGui:GetDescendants()) do attachToChestObject(desc) end
		table.insert(collections.connections, playerGui.DescendantAdded:Connect(function(desc) if not state.closed then attachToChestObject(desc) end end))
	end
end

--------------------------------------------------------------------------------
-- 8. FPS BOOST & VISUAL OPTIMIZER
--------------------------------------------------------------------------------
local function isProtectedGameplayObject(inst)
	return not inst or inst == ui.gui or inst:IsDescendantOf(ui.gui)
		or (player.Character and (inst == player.Character or inst:IsDescendantOf(player.Character)))
		or inst:FindFirstAncestorOfClass("Humanoid") ~= nil
end

local function isVegetationOrUselessVisualPart(inst)
	if not inst or not inst:IsA("BasePart") or isProtectedGameplayObject(inst) then return false end
	local n = inst.Name:lower()
	if hasKeyword(n, KEYWORDS.veg) or hasKeyword(n, KEYWORDS.visual) then return true end
	local anc, depth = inst.Parent, 0
	while anc and anc ~= Workspace and depth < 4 do
		local an = anc.Name:lower()
		if hasKeyword(an, KEYWORDS.veg) or hasKeyword(an, KEYWORDS.visual) then return true end
		anc, depth = anc.Parent, depth + 1
	end
	return false
end

local function hideVisualPart(inst, hideFull)
	if not inst or not inst.Parent or not inst:IsA("BasePart") then return end
	if fps.veg[inst] == nil then
		fps.veg[inst] = { localMod = inst.LocalTransparencyModifier, canCollide = inst.CanCollide, castShadow = inst.CastShadow, transparency = inst.Transparency }
	end
	inst.CastShadow = false
	if hideFull then inst.LocalTransparencyModifier, inst.Transparency, inst.CanCollide = 1, 1, false end
end

local function simplifyPartMaterial(inst)
	if not inst or not inst.Parent or not inst:IsA("BasePart") or isProtectedGameplayObject(inst) then return end
	if fps.mats[inst] == nil then fps.mats[inst] = { material = inst.Material, reflectance = inst.Reflectance, castShadow = inst.CastShadow } end
	inst.CastShadow, inst.Reflectance = false, 0
	if inst.Material ~= Enum.Material.SmoothPlastic and inst.Material ~= Enum.Material.Neon then inst.Material = Enum.Material.SmoothPlastic end
end

local function applyTerrainBoost(enabled)
	local terrain = Workspace:FindFirstChildOfClass("Terrain")
	if not terrain then return end
	if enabled then
		if fps.origTerrainDeco == nil then
			fps.origTerrainDeco, fps.origWaterWave, fps.origWaterRefl = terrain.Decoration, terrain.WaterWaveSize, terrain.WaterReflectance
		end
		terrain.Decoration, terrain.WaterWaveSize, terrain.WaterReflectance = false, 0, 0
	else
		if fps.origTerrainDeco ~= nil then terrain.Decoration = fps.origTerrainDeco end
		if fps.origWaterWave ~= nil then terrain.WaterWaveSize = fps.origWaterWave end
		if fps.origWaterRefl ~= nil then terrain.WaterReflectance = fps.origWaterRefl end
	end
end

local function optimizeVisualInstance(inst)
	if not inst or not inst.Parent or inst:IsDescendantOf(ui.gui) then return end
	if inst:IsA("Atmosphere") then
		if fps.effects[inst] == nil then fps.effects[inst] = { kind = "atmosphere", density = inst.Density } end
		inst.Density = 0
	elseif inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Fire") or inst:IsA("Smoke") or inst:IsA("Sparkles") or inst:IsA("SelectionBox") or inst:IsA("Highlight") or inst:IsA("PostEffect") or inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then
		if fps.effects[inst] == nil then fps.effects[inst] = { kind = "enabled", enabled = inst.Enabled } end
		inst.Enabled = false
	elseif (inst:IsA("BillboardGui") or inst:IsA("SurfaceGui")) and not isProtectedGameplayObject(inst) then
		if fps.effects[inst] == nil then fps.effects[inst] = { kind = "enabled", enabled = inst.Enabled } end
		inst.Enabled = false
	elseif (inst:IsA("Decal") or inst:IsA("Texture")) and not isProtectedGameplayObject(inst) then
		if fps.effects[inst] == nil then fps.effects[inst] = { kind = "tex", transparency = inst.Transparency } end
		inst.Transparency = 1
	elseif inst:IsA("SpecialMesh") or inst:IsA("MeshPart") then
		if isVegetationOrUselessVisualPart(inst) then hideVisualPart(inst, true) elseif inst:IsA("MeshPart") then simplifyPartMaterial(inst) end
	elseif inst:IsA("BasePart") then
		if isVegetationOrUselessVisualPart(inst) then hideVisualPart(inst, true) elseif not isProtectedGameplayObject(inst) then simplifyPartMaterial(inst) end
	end
end

local function startFpsQueueWorker()
	if fps.workerRunning then return end
	fps.workerRunning = true
	task.spawn(function()
		while fps.enabled and not state.closed do
			local count = 0
			while fps.enabled and not state.closed and fps.queueIdx <= #fps.queue and count < 60 do
				local item = fps.queue[fps.queueIdx]
				fps.queue[fps.queueIdx], fps.queueIdx, count = nil, fps.queueIdx + 1, count + 1
				if item then pcall(optimizeVisualInstance, item) end
			end
			if fps.queueIdx > #fps.queue then table.clear(fps.queue); fps.queueIdx, fps.workerRunning = 1, false; break end
			RunService.Heartbeat:Wait()
		end
		fps.workerRunning = false
	end)
end

local function enqueueFpsRoot(root)
	task.spawn(function()
		if not root or not root.Parent or not fps.enabled or state.closed then return end
		local ok, descList = pcall(function() return root:GetDescendants() end)
		if not ok or not descList then return end
		for i = 1, #descList do
			if not fps.enabled or state.closed then return end
			fps.queue[#fps.queue + 1] = descList[i]
			if i % 600 == 0 then task.wait() end
		end
		startFpsQueueWorker()
	end)
end

app.applyFpsBoost = function(enabled)
	fps.enabled = (enabled == true)
	syncFpsBoostButton()
	if fps.enabled then
		if fps.origShadows == nil then
			pcall(function() fps.origShadows, fps.origFogEnd, fps.origFogStart, fps.origDiff, fps.origSpec = Lighting.GlobalShadows, Lighting.FogEnd, Lighting.FogStart, Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale end)
		end
		pcall(function() Lighting.GlobalShadows, Lighting.FogStart, Lighting.FogEnd, Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = false, 100000, 100000, 0, 0 end)
		applyTerrainBoost(true); enqueueFpsRoot(Workspace); enqueueFpsRoot(Lighting)
	else
		table.clear(fps.queue); fps.queueIdx, fps.workerRunning = 1, false
		applyTerrainBoost(false)
		if fps.origShadows ~= nil then
			pcall(function()
				Lighting.GlobalShadows = fps.origShadows
				if fps.origFogEnd ~= nil then Lighting.FogEnd = fps.origFogEnd end
				if fps.origFogStart ~= nil then Lighting.FogStart = fps.origFogStart end
				if fps.origDiff ~= nil then Lighting.EnvironmentDiffuseScale = fps.origDiff end
				if fps.origSpec ~= nil then Lighting.EnvironmentSpecularScale = fps.origSpec end
			end)
		end
		for inst, saved in pairs(fps.effects) do
			if inst and inst.Parent and type(saved) == "table" then
				if saved.kind == "enabled" then pcall(function() inst.Enabled = saved.enabled end)
				elseif saved.kind == "atmosphere" then pcall(function() inst.Density = saved.density or 0 end)
				elseif saved.kind == "tex" then pcall(function() inst.Transparency = saved.transparency end) end
			end
			fps.effects[inst] = nil
		end
		for part, saved in pairs(fps.veg) do
			if part and part.Parent and part:IsA("BasePart") and type(saved) == "table" then
				pcall(function()
					part.LocalTransparencyModifier, part.CanCollide, part.CastShadow = saved.localMod or 0, saved.canCollide, saved.castShadow
					if saved.transparency ~= nil then part.Transparency = saved.transparency end
				end)
			end
			fps.veg[part] = nil
		end
		for part, saved in pairs(fps.mats) do
			if part and part.Parent and part:IsA("BasePart") and type(saved) == "table" then
				pcall(function() part.Material, part.Reflectance, part.CastShadow = saved.material, saved.reflectance or 0, saved.castShadow end)
			end
			fps.mats[part] = nil
		end
	end
end

--------------------------------------------------------------------------------
-- 9. CONFIG PERSISTENCE & PRESETS
--------------------------------------------------------------------------------
local function buildCurrentConfigData()
	return {
		menuMode = state.mode, heightOffset = cfg.dynamicHeight and cfg.savedHeight or cfg.height,
		slot1WeaponName = state.lockedSlot1 or cfg.slot1Weapon, kerisX = cfg.kerisPos.X, kerisY = cfg.kerisPos.Y,
		ultX = cfg.ultPos.X, ultY = cfg.ultPos.Y, autoUltEnabled = cfg.autoUlt, ultCooldown = cfg.ultCooldown,
		ultKeyName = cfg.ultKey and cfg.ultKey.Name or "R", autoDodgeEnabled = cfg.autoDodge,
		dodgeKeyName = cfg.dodgeKey and cfg.dodgeKey.Name or "Q", expandHitboxEnabled = cfg.expandHitbox,
		hitboxExpandX = cfg.hitboxSize.X, hitboxExpandY = cfg.hitboxSize.Y, hitboxExpandZ = cfg.hitboxSize.Z,
		fpsBoostEnabled = fps.enabled,
	}
end

local function applyConfigData(data)
	if type(data) ~= "table" then return end
	if data.menuMode == "dungeon hijau" or data.menuMode == "tengah" then state.mode = data.menuMode; syncMenuTabsUI() end
	cfg.savedHeight = (type(data.heightOffset) == "number") and math.clamp(data.heightOffset, 1, 24) or cfg.defaultHeight
	cfg.dynamicHeight, cfg.height = false, cfg.savedHeight
	syncHeightLabel()
	if type(data.slot1WeaponName) == "string" then
		cfg.slot1Weapon = data.slot1WeaponName
		if data.slot1WeaponName ~= "" then state.lockedSlot1 = data.slot1WeaponName end
	end
	if type(data.kerisX) == "number" and type(data.kerisY) == "number" then cfg.kerisPos = Vector2.new(data.kerisX, data.kerisY) end
	if type(data.ultX) == "number" and type(data.ultY) == "number" then cfg.ultPos = Vector2.new(data.ultX, data.ultY) end
	if type(data.autoUltEnabled) == "boolean" then cfg.autoUlt = data.autoUltEnabled end
	if type(data.ultCooldown) == "number" then cfg.ultCooldown = math.max(0.2, data.ultCooldown) end
	if type(data.ultKeyName) == "string" and Enum.KeyCode[data.ultKeyName] then cfg.ultKey = Enum.KeyCode[data.ultKeyName] end
	if type(data.autoDodgeEnabled) == "boolean" then cfg.autoDodge = data.autoDodgeEnabled end
	if type(data.dodgeKeyName) == "string" and Enum.KeyCode[data.dodgeKeyName] then cfg.dodgeKey = Enum.KeyCode[data.dodgeKeyName] end
	if type(data.expandHitboxEnabled) == "boolean" then cfg.expandHitbox = data.expandHitboxEnabled end
	if type(data.hitboxExpandX) == "number" and type(data.hitboxExpandY) == "number" and type(data.hitboxExpandZ) == "number" then
		cfg.hitboxSize = Vector3.new(math.clamp(data.hitboxExpandX, 4, 40), math.clamp(data.hitboxExpandY, 4, 40), math.clamp(data.hitboxExpandZ, 4, 40))
	end
	if type(data.fpsBoostEnabled) == "boolean" then app.applyFpsBoost(data.fpsBoostEnabled) end

	local durgaDone = state.bathariDurgaDefeated or FIXED_BRIDGES.pasetranDurgaReached
	state.emptyWaitStart, state.bridge1Stopped, state.bridge2Stopped, state.checkingBridgeId = nil, durgaDone or FIXED_BRIDGES.lawangKoriReached, durgaDone, nil
end

local function persistConfigsToStorage()
	local ok, encoded = pcall(function() return HttpService:JSONEncode(collections.configsStore) end)
	if not ok or not encoded then return false end
	pcall(function() player:SetAttribute("ButoAutoConfigs", encoded) end)
	if typeof(writefile) == "function" then pcall(function() writefile(cfg.configFile, encoded) end) end
	return true
end

local function loadConfigsFromStorage()
	local raw = nil
	if typeof(isfile) == "function" and typeof(readfile) == "function" then
		local okF, exists = pcall(isfile, cfg.configFile)
		if okF and exists then
			local okR, content = pcall(readfile, cfg.configFile)
			if okR and type(content) == "string" and content ~= "" then raw = content end
		end
	end
	if not raw then
		local attrVal = player:GetAttribute("ButoAutoConfigs")
		if type(attrVal) == "string" and attrVal ~= "" then raw = attrVal end
	end
	if raw then
		local okD, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
		if okD and type(decoded) == "table" and type(decoded.items) == "table" then
			collections.configsStore.activeName, collections.configsStore.items = type(decoded.activeName) == "string" and decoded.activeName or "Default", decoded.items
		end
	end
	if not collections.configsStore.items["Default"] then collections.configsStore.items["Default"] = buildCurrentConfigData(); persistConfigsToStorage() end
	local targetName = collections.configsStore.items[collections.configsStore.activeName] and collections.configsStore.activeName or "Default"
	state.selectedConfig, ui.configNameBox.Text = targetName, targetName
	applyConfigData(collections.configsStore.items[targetName])
end

app.refreshConfigListUI = function()
	if state.closed then return end
	for _, conn in ipairs(collections.configListConnections) do pcall(function() conn:Disconnect() end) end
	table.clear(collections.configListConnections)
	for _, child in ipairs(ui.configScroll:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
	local names, rowH = {}, 16
	for name in pairs(collections.configsStore.items) do table.insert(names, name) end
	table.sort(names)
	for idx, cfgName in ipairs(names) do
		local row, loadBtn = Instance.new("Frame"), Instance.new("TextButton")
		row.Size, row.BackgroundColor3, row.BorderSizePixel, row.LayoutOrder, row.ZIndex, row.Parent =
			UDim2.new(1, -3, 0, rowH), (cfgName == state.selectedConfig) and Color3.fromRGB(45, 115, 75) or Color3.fromRGB(36, 36, 48), 0, idx, 15, ui.configScroll
		addCorner(row, 3)
		loadBtn.Size, loadBtn.Position, loadBtn.BackgroundTransparency, loadBtn.TextColor3, loadBtn.TextXAlignment, loadBtn.TextTruncate, loadBtn.Font, loadBtn.TextSize, loadBtn.Text, loadBtn.Active, loadBtn.ZIndex, loadBtn.Parent =
			UDim2.new(1, -4, 1, 0), UDim2.new(0, 2, 0, 0), 1, Color3.fromRGB(255, 255, 255), Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd, Enum.Font.SourceSans, TXT_SZ, cfgName, true, 16, row
		bindClick(loadBtn, function()
			state.selectedConfig, ui.configNameBox.Text, collections.configsStore.activeName = cfgName, cfgName, cfgName
			applyConfigData(collections.configsStore.items[cfgName]); app.refreshConfigListUI(); persistConfigsToStorage()
			setStatusText("Config dimuat: " .. cfgName)
		end)
	end
	ui.configScroll.CanvasSize = UDim2.new(0, 0, 0, #names * (rowH + 2))
end

--------------------------------------------------------------------------------
-- 10. CHARACTER, TITIK AMAN ANTI-TERPENTAL/JATUH, ATURAN SPAWN & COMBAT
--------------------------------------------------------------------------------
local function setCharacterCollisionForFarm(char, disableCollide)
	if not char then return end
	if disableCollide then
		if state.collisionDisabledActive then return end
		state.collisionDisabledActive = true
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
				if collections.savedCharCollide[part] == nil then collections.savedCharCollide[part] = part.CanCollide end
				part.CanCollide = false
			end
		end
	else
		state.collisionDisabledActive = false
		for part, origCollide in pairs(collections.savedCharCollide) do
			if part and part.Parent and part:IsA("BasePart") then part.CanCollide = origCollide end
			collections.savedCharCollide[part] = nil
		end
	end
end

local function releaseWitchGateAnchor(hrp)
	if hrp and hrp.Parent then
		hrp.Anchored = false
	end
end

local function holdCharacterAtWitchOnDefeat(hrp, witchPos)
	if state.closed or not hrp or not hrp.Parent or typeof(witchPos) ~= "Vector3" then return end
	if isCutsceneActive(hrp) then return end
	local holdPos = witchPos + Vector3.new(0, tonumber(cfg.height) or 9, 0)
	state.witchGateHoldUntil = os.clock() + 3.0
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.new(holdPos)
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.Anchored = true
end

local function updateWitchGateHold(hrp)
	if not hrp or not hrp.Parent then return false end
	if os.clock() < state.witchGateHoldUntil then
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.Anchored = true
		return true
	end
	releaseWitchGateAnchor(hrp)
	return false
end

local function prepareSafePointBeforeLaunch(hrp, hum)
	if state.closed or state.bathariDurgaDefeated or not hrp or not hrp.Parent or not hum or hum.Health <= 0 then return end
	if isNearSpawnOrigin(hrp) then return end

	local pos = hrp.Position
	local now = os.clock()
	local vy = hrp.AssemblyLinearVelocity.Y
	local jumpedUpTooHigh = state.lastGoodPos and ((pos.Y - state.lastGoodPos.Y) > 22) and (vy > 15)
	local fallingFast = vy < -25
	local maxHp = (hum.MaxHealth and hum.MaxHealth > 0) and hum.MaxHealth or 100
	local hpSafe = (hum.Health / maxHp) >= 0.60

	if jumpedUpTooHigh or fallingFast or not hpSafe then return end

	state.lastGoodPos = pos
	if (now - state.lastSafeSaveClock) >= 0.4 then
		state.lastSafeSaveClock = now
		state.preparedSafePos = pos
	end
end

-- Aturan saat kembali ke titik awal spawn -> langsung teleport ke titik waypoint terakhir yang dikunjungi
local function handleSpawnOriginRules(hrp, hum)
	if state.closed or not state.running or not hrp or not hrp.Parent or not hum or hum.Health <= 0 then return false end
	if isCutsceneActive(hrp) then return false end
	if not isNearSpawnOrigin(hrp) then
		state.spawnResetDoneForVisit = false
		return false
	end

	local now = os.clock()
	if (now - routeState.lastSpawnResumeClock) < SPAWN_RESUME_COOLDOWN then
		return true
	end
	routeState.lastSpawnResumeClock = now

	resetBridgeRulesOnReturnToSpawn()
	state.spawnResetDoneForVisit = true
	state.lastSpawnResetClock = now

	if state.mode == "dungeon hijau" then
		local resumeIdx = math.clamp(routeState.lastVisitedIndex or routeState.index or 1, 1, #DUNGEON_WAYPOINTS)
		routeState.index = resumeIdx
		routeState.clearedAt = nil

		local resumePos = DUNGEON_WAYPOINTS[resumeIdx]
		if resumePos then
			local dest = resumePos + Vector3.new(0, math.max(2, tonumber(cfg.height) or 9), 0)
			releaseWitchGateAnchor(hrp)
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			hrp.CFrame = CFrame.new(dest)
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			setStatusText(string.format(
				"Kembali ke spawn -> Resume Titik %d/%d (%.1f, %.1f, %.1f)",
				resumeIdx, #DUNGEON_WAYPOINTS, resumePos.X, resumePos.Y, resumePos.Z
			))
			pcall(function()
				print(string.format(
					"[BUTO][SPAWN-RESUME] Kembali ke spawn -> Teleport ke titik terakhir #%d (X: %.1f | Y: %.1f | Z: %.1f)",
					resumeIdx, resumePos.X, resumePos.Y, resumePos.Z
				))
			end)
			return true
		end
	end

	setStatusText("Di titik spawn -> Aturan jembatan & Durga direset.")
	return false
end

local function stabilizeCharacterAntiFling(char, hrp, hum)
	if state.closed or not cfg.antiFling or not char or not hrp then return end
	local lv = hrp.AssemblyLinearVelocity
	local av = hrp.AssemblyAngularVelocity
	if lv.Magnitude > cfg.maxLinearVel then
		hrp.AssemblyLinearVelocity = lv.Unit * cfg.maxLinearVel
	end
	if av.Magnitude > cfg.maxAngularVel then
		hrp.AssemblyAngularVelocity = av.Unit * cfg.maxAngularVel
	end
	if hum and hum:GetState() == Enum.HumanoidStateType.FallingDown then
		hum:ChangeState(Enum.HumanoidStateType.Running)
	end
end

local function getMyChar()
	local c = player.Character
	if not c then return nil, nil, nil end
	local hrp, hum = c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		state.witchGateHoldUntil = 0
		resetBridge1StuckTimer()
		releaseWitchGateAnchor(hrp)
		return nil, nil, nil
	end
	return c, hrp, hum
end

local function pressSlotOneKey()
	if VIM and (os.clock() - state.lastSlotKey) > 0.45 then
		state.lastSlotKey = os.clock()
		pcall(function() VIM:SendKeyEvent(true, Enum.KeyCode.One, false, game); task.wait(0.03); VIM:SendKeyEvent(false, Enum.KeyCode.One, false, game) end)
	end
end

local function isBowOrArrowTool(tool)
	if not tool or not tool:IsA("Tool") then return false end
	local n = tool.Name:lower()
	return string.find(n, "bow", 1, true) ~= nil or string.find(n, "panah", 1, true) ~= nil or string.find(n, "arrow", 1, true) ~= nil or string.find(n, "busur", 1, true) ~= nil
end

local function setActiveWeaponChoice(tool)
	if tool and tool:IsA("Tool") and not isBowOrArrowTool(tool) then state.lockedSlot1, cfg.slot1Weapon = tool.Name, tool.Name end
end

local function lockSlotOneWeapon(char, hum)
	if not char or not hum then return nil end
	local bp = player:FindFirstChild("Backpack")
	for _, item in ipairs(char:GetChildren()) do
		if item:IsA("Tool") and isBowOrArrowTool(item) and bp then item.Parent = bp end
	end
	local currentTool = char:FindFirstChildOfClass("Tool")
	if currentTool and not isBowOrArrowTool(currentTool) and state.lockedSlot1 ~= nil and currentTool.Name ~= state.lockedSlot1 then
		setActiveWeaponChoice(currentTool)
		return currentTool
	end
	local allTools = {}
	for _, item in ipairs(char:GetChildren()) do if item:IsA("Tool") and not isBowOrArrowTool(item) then table.insert(allTools, item) end end
	if bp then
		for _, item in ipairs(bp:GetChildren()) do if item:IsA("Tool") and not isBowOrArrowTool(item) then table.insert(allTools, item) end end
	end
	local targetTool = nil
	if state.lockedSlot1 and state.lockedSlot1 ~= "" then
		for _, t in ipairs(allTools) do if t.Name == state.lockedSlot1 then targetTool = t; break end end
	end
	if not targetTool and cfg.slot1Weapon ~= "" then
		for _, t in ipairs(allTools) do if string.find(t.Name:lower(), cfg.slot1Weapon:lower(), 1, true) then targetTool = t; break end end
	end
	if not targetTool then targetTool = allTools[1] end
	if targetTool then
		setActiveWeaponChoice(targetTool)
		if currentTool ~= targetTool then
			if currentTool and bp then currentTool.Parent = bp end
			hum:EquipTool(targetTool)
			pressSlotOneKey()
		end
		return char:FindFirstChildOfClass("Tool") or targetTool
	end
	return char:FindFirstChildOfClass("Tool")
end

local function checkImmediateDodgeThreat(char, hrp, hum)
	if state.closed or not cfg.autoDodge or not char or not hrp or not hum or (os.clock() - state.lastDodge) < cfg.dodgeCooldown then return false end
	local curHp = hum.Health
	if state.lastHealth ~= nil and curHp < state.lastHealth then state.lastHealth = curHp; return true end
	state.lastHealth = curHp
	if state.activePart and state.activePart.Parent and (state.activePart.Position - hrp.Position).Magnitude <= 13 then
		if state.activePart.CFrame.LookVector:Dot((hrp.Position - state.activePart.Position).Unit) > 0.65 then return true end
	end
	return false
end

local function triggerAutoDodge(char, hrp, hum)
	if not checkImmediateDodgeThreat(char, hrp, hum) then return false end
	state.lastDodge = os.clock()
	if VIM and cfg.dodgeKey then
		pcall(function() VIM:SendKeyEvent(true, cfg.dodgeKey, false, game); task.wait(0.03); VIM:SendKeyEvent(false, cfg.dodgeKey, false, game) end)
	end
	return true
end

local function findUltRemoteEvent()
	if state.cachedUltRemote and state.cachedUltRemote.Parent then
		return state.cachedUltRemote
	end
	local searchRoots = { ReplicatedStorage, player.Character, player:FindFirstChild("Backpack") }
	for _, root in ipairs(searchRoots) do
		if root then
			for _, desc in ipairs(root:GetDescendants()) do
				if desc:IsA("RemoteEvent") then
					local low = desc.Name:lower()
					if string.find(low, "ult", 1, true) or string.find(low, "ultimate", 1, true) or string.find(low, "skill3", 1, true) or string.find(low, "skill_3", 1, true) then
						state.cachedUltRemote = desc
						return desc
					end
				end
			end
		end
	end
	return nil
end

local function triggerUltimateIfReady(char)
	if state.mode ~= "tengah" then return false end
	if state.closed or not cfg.autoUlt or (os.clock() - state.lastUlt) < cfg.ultCooldown then return false end

	state.lastUlt = os.clock()
	local keyToPress = cfg.ultKey or Enum.KeyCode.R
	local fired = pressKeyCode(keyToPress)

	local ultRemote = findUltRemoteEvent()
	if ultRemote then
		pcall(function() ultRemote:FireServer() end)
		fired = true
	end

	return fired
end

local function restoreExpandedHitboxes()
	state.lastExpandedModel = nil
	for part, origSize in pairs(collections.expandedPartsCache) do
		if part and part.Parent and part:IsA("BasePart") and typeof(origSize) == "Vector3" then
			part.Size, part.Transparency = origSize, 1
		end
		collections.expandedPartsCache[part] = nil
	end
end

local function applyEnemyHitboxExpansion(targetModel)
	if state.closed or not cfg.expandHitbox or not targetModel or not targetModel.Parent then return end
	local hrp = targetModel:FindFirstChild("HumanoidRootPart") or targetModel:FindFirstChild("HumanoidRootPart", true)
	if not hrp or not hrp:IsA("BasePart") or (state.lastExpandedModel == targetModel and collections.expandedPartsCache[hrp] ~= nil) then return end
	if collections.expandedPartsCache[hrp] == nil then collections.expandedPartsCache[hrp] = hrp.Size end
	hrp.Size, hrp.CanCollide, hrp.Transparency = cfg.hitboxSize, false, 1
	state.lastExpandedModel = targetModel
end

--------------------------------------------------------------------------------
-- 11. ENEMY DISCOVERY, CLASSIFICATION & TELEPORT LOCATION (DUNGEON HIJAU)
--------------------------------------------------------------------------------
local function isKumbakarnaModel(model) return model and model.Parent and string.find(model.Name:lower(), "kumbakarna", 1, true) ~= nil end
local function isIndrajitModel(model) return model and model.Parent and string.find(model.Name:lower(), "indrajit", 1, true) ~= nil end
local function isBathariDurgaModel(model)
	if not model or not model.Parent then return false end
	local n = model.Name:lower()
	return string.find(n, "bathari durga", 1, true) ~= nil or string.find(n, "batharidurga", 1, true) ~= nil
		or string.find(n, "bathari_durga", 1, true) ~= nil or string.find(n, "durga", 1, true) ~= nil
end
local function isBogadentaModel(model)
	if not model or not model.Parent then return false end
	local n = model.Name:lower()
	return string.find(n, "bogadenta", 1, true) ~= nil or string.find(n, "prabu", 1, true) ~= nil
end
local function isPenyihirButoModel(model)
	if not model or not model.Parent then return false end
	local n = model.Name:lower()
	return string.find(n, "penyihir", 1, true) ~= nil or string.find(n, "witch", 1, true) ~= nil
end

local function getOverrideHeightForTarget(targetModel)
	if not targetModel or not targetModel.Parent then return nil end
	local hum = targetModel:FindFirstChildOfClass("Humanoid") or targetModel:FindFirstChildWhichIsA("Humanoid", true)
	if not hum or hum.Health <= 0 then return nil end
	if isBogadentaModel(targetModel) then return cfg.bogadentaHeight
	elseif isPenyihirButoModel(targetModel) then return cfg.penyihirHeight
	elseif isKumbakarnaModel(targetModel) then return cfg.kumbakarnaHeight
	elseif isIndrajitModel(targetModel) then return cfg.indrajitHeight end
	return nil
end

local function updateHeightForTarget(targetModel)
	local normalHeight = math.clamp(tonumber(cfg.savedHeight) or cfg.defaultHeight, 1, 24)
	cfg.savedHeight = normalHeight
	local overrideHeight = getOverrideHeightForTarget(targetModel)
	if overrideHeight ~= nil then
		cfg.dynamicHeight = true
		if cfg.height ~= overrideHeight then cfg.height = overrideHeight; syncHeightLabel() end
	elseif cfg.dynamicHeight or cfg.height ~= normalHeight then
		cfg.dynamicHeight, cfg.height = false, normalHeight
		syncHeightLabel()
	end
end

local function isExcludedTarget(model, hum)
	if not model then return true end
	local n = model.Name:lower()
	return hasKeyword(n, KEYWORDS.excluded) or n == "rig" or string.sub(n, 1, 4) == "rig_" or string.sub(n, -4) == "_rig"
		or model:GetAttribute("IsAnimRig") == true or model:GetAttribute("AnimRig") == true or model:GetAttribute("IsDummy") == true
		or (hum and (hum:GetAttribute("IsAnimRig") == true or hum:GetAttribute("AnimRig") == true or hum:GetAttribute("IsDummy") == true))
end

local function getTargetRoot(model)
	if not model then return nil end
	local hrp = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("HumanoidRootPart", true)
	if hrp and hrp:IsA("BasePart") then return hrp end
	if model.PrimaryPart and model.PrimaryPart:IsA("BasePart") then return model.PrimaryPart end
	for _, name in ipairs({ "UpperTorso", "Torso", "Head" }) do
		local part = model:FindFirstChild(name) or model:FindFirstChild(name, true)
		if part and part:IsA("BasePart") then return part end
	end
	return model:FindFirstChildWhichIsA("BasePart", true)
end

local function isSrigalaTarget(nameLower)
	return nameLower and nameLower ~= "" and (
		string.find(nameLower, "srigala kresna", 1, true) ~= nil or string.find(nameLower, "serigala kresna", 1, true) ~= nil
		or string.find(nameLower, "srigala seta", 1, true) ~= nil or string.find(nameLower, "serigala seta", 1, true) ~= nil
	)
end

local function classifyButo(nameLower)
	return nameLower == "buto merah" or nameLower == "buto hijau" or nameLower == "red buto" or nameLower == "green buto"
		or nameLower == "durmuka" or nameLower == "citraksa" or nameLower == "citraksi"
		or string.find(nameLower, "buto", 1, true) ~= nil or string.find(nameLower, "penyihir", 1, true) ~= nil
		or string.find(nameLower, "witch", 1, true) ~= nil or string.find(nameLower, "bogadenta", 1, true) ~= nil
		or string.find(nameLower, "prabu", 1, true) ~= nil or hasKeyword(nameLower, KEYWORDS.durgaArea)
end

local function findEnemyModelAncestor(inst)
	local cur = inst and inst.Parent
	while cur and cur ~= Workspace do
		if cur:IsA("Model") and cur ~= player.Character and not Players:GetPlayerFromCharacter(cur) then return cur end
		cur = cur.Parent
	end
	return nil
end

local function registerPotentialEnemy(obj)
	if not obj or not obj:IsA("Model") or obj == player.Character or Players:GetPlayerFromCharacter(obj) then return end
	local hum = obj:FindFirstChildOfClass("Humanoid") or obj:FindFirstChildWhichIsA("Humanoid", true)
	if hum and hum.Health > 0 and not isExcludedTarget(obj, hum) then collections.trackedHumanoids[obj] = hum end
end

local function scanWorkspaceForEnemies()
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("Humanoid") and desc.Health > 0 then
			local enemyModel = (desc.Parent and desc.Parent:IsA("Model")) and desc.Parent or findEnemyModelAncestor(desc)
			if enemyModel and enemyModel ~= player.Character and not Players:GetPlayerFromCharacter(enemyModel) and not isExcludedTarget(enemyModel, desc) then
				collections.trackedHumanoids[enemyModel] = desc
			end
		end
	end
end

local function refreshEnemyCache(force)
	local character, now = player.Character, os.clock()
	local myRoot = character and character:FindFirstChild("HumanoidRootPart")
	if not force and (now - state.lastEnemyCache) < 0.35 and #collections.cachedEnemyEntries > 0 then return collections.cachedEnemyEntries end
	state.lastEnemyCache = now
	if state.running and (force or (now - state.lastFallbackScan) >= (cfg.fallbackScanInterval or 3.0)) then
		state.lastFallbackScan = now
		scanWorkspaceForEnemies()
	end

	local list = {}
	for obj, hum in pairs(collections.trackedHumanoids) do
		if not obj or not obj.Parent or not hum or not hum.Parent or hum.Health <= 0 or obj == character or isExcludedTarget(obj, hum) then
			collections.trackedHumanoids[obj] = nil
		else
			local root = getTargetRoot(obj)
			if root then
				local nameLower = obj.Name:lower()
				if not state.spawnResetDoneForVisit and not isNearSpawnOrigin(myRoot) then
					if not state.bathariDurgaDefeated and hasKeyword(nameLower, KEYWORDS.lawangKoriArea) and myRoot and (myRoot.Position - root.Position).Magnitude <= 140 then
						lockLawangKoriReached()
					end
				end
				local isNormal, isSrigala, isKumbakarna, isIndrajit, isDurga =
					classifyButo(nameLower), isSrigalaTarget(nameLower), isKumbakarnaModel(obj), isIndrajitModel(obj), isBathariDurgaModel(obj)
				if isDurga and hum.Health > 0 then
					state.bathariDurgaDefeated = false
				end
				table.insert(list, {
					model = obj, hum = hum, root = root,
					isEnemyTarget = (isNormal or isSrigala or isKumbakarna or isIndrajit or isDurga),
					isKumbakarna = isKumbakarna, isIndrajit = isIndrajit, isSrigala = isSrigala, isDurga = isDurga,
				})
			end
		end
	end
	collections.cachedEnemyEntries = list
	return collections.cachedEnemyEntries
end

app.collectAllAliveEnemyLocations = function()
	local now = os.clock()
	if (now - state.lastAliveLocCacheClock) < 0.5 and #state.cachedAliveLocs > 0 then
		return state.cachedAliveLocs
	end
	state.lastAliveLocCacheClock = now

	local char = player.Character
	local list, seen = {}, {}
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("Humanoid") and desc.Health > 0 then
			local model = desc.Parent and desc.Parent:IsA("Model") and desc.Parent or desc:FindFirstAncestorOfClass("Model")
			if model and not seen[model] and model ~= char and not Players:GetPlayerFromCharacter(model) then
				if not isExcludedTarget(model, desc) then
					local root = getTargetRoot(model)
					if root and root.Parent then
						seen[model] = true
						collections.trackedHumanoids[model] = desc
						table.insert(list, {
							model = model,
							hum = desc,
							root = root,
							pos = root.Position,
							name = model.Name,
						})
					end
				end
			end
		end
	end
	state.cachedAliveLocs = list
	return list
end

local function teleportToLocation(hrp, targetPos)
	if state.closed or not hrp or not hrp.Parent or typeof(targetPos) ~= "Vector3" then return end
	if isCutsceneActive(hrp) then return end
	releaseWitchGateAnchor(hrp)
	local dest = targetPos + Vector3.new(0, tonumber(cfg.height) or 9, 0)
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.lookAt(dest, targetPos)
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
end

local function hasAnyDetectedEnemy(forceRefresh)
	if state.durgaDefeatedPvpOn and state.pvpStatus == "ON" then return true end
	if state.activeModel and state.activeModel.Parent then
		local activeHum = state.activeModel:FindFirstChildOfClass("Humanoid") or state.activeModel:FindFirstChildWhichIsA("Humanoid", true)
		if activeHum and activeHum.Health > 0 then return true end
	end
	local character = player.Character
	local myRoot = character and character:FindFirstChild("HumanoidRootPart")
	for _, entry in ipairs(refreshEnemyCache(forceRefresh == true)) do
		if entry.model and entry.model.Parent and entry.root and entry.root.Parent and entry.hum and entry.hum.Health > 0 then
			if not myRoot or (myRoot.Position - entry.root.Position).Magnitude <= cfg.enemyDetectRadius then return true end
		end
	end
	return false
end

local function findNearestHumanoidAroundPos(centerPos, radius)
	if not centerPos then return nil, math.huge, nil end
	local bestModel, bestDist, bestRoot = nil, math.huge, nil
	for _, entry in ipairs(refreshEnemyCache(false)) do
		if entry.model and entry.model.Parent and entry.root and entry.root.Parent and entry.hum and entry.hum.Health > 0 then
			local distFromBridge = (entry.root.Position - centerPos).Magnitude
			if distFromBridge <= (radius or cfg.bridgeHumRadius) and distFromBridge < bestDist then
				bestDist, bestModel, bestRoot = distFromBridge, entry.model, entry.root
			end
		end
	end
	return bestModel, bestDist, bestRoot
end

-- Cari musuh terdekat dalam radius terbatas di sekitar waypoint tertentu
local function findEnemyNearWaypoint(centerPos, radius)
	if not centerPos then return nil, math.huge, nil end
	local bestModel, bestDist, bestRoot = nil, (radius or WAYPOINT_SCAN_RADIUS), nil
	for _, entry in ipairs(refreshEnemyCache(true)) do
		if entry.model and entry.model.Parent and entry.root and entry.root.Parent and entry.hum and entry.hum.Health > 0 then
			local dist = (entry.root.Position - centerPos).Magnitude
			if dist <= bestDist then
				bestDist = dist
				bestModel = entry.model
				bestRoot = entry.root
			end
		end
	end
	return bestModel, bestDist, bestRoot
end

--------------------------------------------------------------------------------
-- 12. NAVIGATION & FARM LOOP ENGINE
--------------------------------------------------------------------------------
local function hoverAbove(hrp, targetPart)
	if state.closed or not hrp or not targetPart then return end
	if isCutsceneActive(hrp) then return end
	releaseWitchGateAnchor(hrp)
	hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
	hrp.CFrame = CFrame.lookAt(targetPart.Position + Vector3.new(0, tonumber(cfg.height) or 9, 0), targetPart.Position)
	hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
end

local function processBridgeCheckWhenEmpty(char, hrp, hum, tool, dodged)
	if state.bathariDurgaDefeated then return false end
	if isCutsceneActive(hrp) then return false end
	if handleBridge1Stuck15s(hrp) then return true end
	if state.mode ~= "dungeon hijau" or state.closed or not state.running or not hrp or not hum then return false end
	if isInPasetranDurga(hrp) or (state.durgaDefeatedPvpOn and state.pvpStatus == "ON") then setStatusText("Gapura_BathariDurga / PVP ON -> Cek jembatan 1 & 2 OFF."); return false end
	if isAtLawangKori(hrp) then state.bridge1Stopped = true end

	local b1HasEnemy = hasEnemyNearBridge1()
	if not state.bridge1Stopped and b1HasEnemy then
		state.checkingBridgeId = 1
		local bridgeEnemy, bridgeDist, bridgeRoot = findNearestHumanoidAroundPos(FIXED_BRIDGES[1].pos, JEMBATAN_1_LOCK_RADIUS)
		if bridgeEnemy and bridgeRoot then
			state.activeModel, state.activePart = bridgeEnemy, bridgeRoot
			updateHeightForTarget(bridgeEnemy); applyEnemyHitboxExpansion(bridgeEnemy); hoverAbove(hrp, bridgeRoot)
			if tool then pcall(function() tool:Activate() end) end
			tapPos(cfg.kerisPos)
			setStatusText(string.format("Lock Jembatan 1: %s (%.0fm | Atas:%d)%s", bridgeEnemy.Name, bridgeDist, cfg.height, dodged and " | DODGE" or ""))
			return true
		end
	end

	if hasAnyDetectedEnemy(false) and not (not state.bridge1Stopped and b1HasEnemy) then
		state.emptyWaitStart, state.checkingBridgeId = nil, nil
		return false
	end

	local targetBridge = nil
	if not state.bridge1Stopped then
		targetBridge = FIXED_BRIDGES[1]
	elseif not b1HasEnemy and not state.bridge2Stopped then
		targetBridge = FIXED_BRIDGES[2]
	end

	if not targetBridge then
		state.activeModel, state.activePart, state.checkingBridgeId = nil, nil, nil
		updateHeightForTarget(nil); setStatusText("Cek Jembatan 1 & 2 selesai.")
		return false
	end

	state.checkingBridgeId = targetBridge.id
	if (hrp.Position - targetBridge.pos).Magnitude > cfg.bridgeRadius then
		if isCutsceneActive(hrp) then return false end
		state.triggeringBridge, state.activeModel, state.activePart = true, nil, nil
		releaseWitchGateAnchor(hrp)
		updateHeightForTarget(nil); restoreExpandedHitboxes(); setStatusText(string.format("Menuju %s...", targetBridge.name))
		hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
		hrp.CFrame = CFrame.new(targetBridge.pos + Vector3.new(0, 6, 0))
		hum:MoveTo(targetBridge.pos + Vector3.new(2, 0, 0))
		task.wait(0.25)
		state.triggeringBridge = false
		return true
	end

	local bridgeEnemy, bridgeDist, bridgeRoot = findNearestHumanoidAroundPos(targetBridge.pos, cfg.bridgeHumRadius)
	if bridgeEnemy and bridgeRoot then
		state.activeModel, state.activePart = bridgeEnemy, bridgeRoot
		updateHeightForTarget(bridgeEnemy); applyEnemyHitboxExpansion(bridgeEnemy); hoverAbove(hrp, bridgeRoot)
		if tool then pcall(function() tool:Activate() end) end
		tapPos(cfg.kerisPos)
		setStatusText(string.format("%s: %s (%.0fm | Atas:%d)%s", targetBridge.name, bridgeEnemy.Name, bridgeDist, cfg.height, dodged and " | DODGE" or ""))
		return true
	end

	if targetBridge.id == 1 and hasEnemyNearBridge1() then
		setStatusText("Masih ada musuh di area Jembatan 1 -> Fokus Jembatan 1")
		return true
	end

	state.activeModel, state.activePart = nil, nil
	updateHeightForTarget(nil); restoreExpandedHitboxes()
	if targetBridge.id == 1 then state.bridge1Stopped = true elseif targetBridge.id == 2 then state.bridge2Stopped = true end
	state.checkingBridgeId = nil
	setStatusText(string.format("%s habis -> Stop cek.", targetBridge.name))
	return false
end

local function handleEmptyTargetWithDelay(char, hrp, hum, tool, dodged)
	if isCutsceneActive(hrp) then
		setStatusText("Cutscene gerbang terbuka -> Pause teleport...")
		return false
	end
	if state.bathariDurgaDefeated then
		state.emptyWaitStart, state.checkingBridgeId = nil, nil
		setStatusText(string.format("Bathari Durga kalah -> Skip cek jembatan 1 & 2%s", dodged and " | DODGE" or ""))
		return false
	end
	if handleBridge1Stuck15s(hrp) then return true end
	if updateWitchGateHold(hrp) then
		setStatusText(string.format("Jembatan/Gerbang terbuka (anti jatuh)...%s", dodged and " | DODGE" or ""))
		return false
	end
	if state.durgaDefeatedPvpOn and state.pvpStatus == "ON" then
		state.emptyWaitStart, state.checkingBridgeId = nil, nil
		setStatusText(string.format("PVP ON: Cari andariwxyz / player tersisa%s", dodged and " | DODGE" or ""))
		return false
	end
	if state.mode == "tengah" then
		state.emptyWaitStart, state.checkingBridgeId = nil, nil
		setStatusText(string.format("Cari Kumbakarna/Indrajit (Tengah)%s", dodged and " | DODGE" or ""))
		return false
	end
	if isInPasetranDurga(hrp) then setStatusText(string.format("Gapura_BathariDurga (Skip Jembatan 1 & 2)%s", dodged and " | DODGE" or "")); return false end
	if isAtLawangKori(hrp) then state.bridge1Stopped = true end

	if not state.bridge1Stopped and hasEnemyNearBridge1() then
		state.emptyWaitStart = nil
		return processBridgeCheckWhenEmpty(char, hrp, hum, tool, dodged)
	end

	local sisaMusuh = getRemainingDungeonEnemiesFromGui()
	if sisaMusuh ~= nil and sisaMusuh > 4 then
		state.emptyWaitStart, state.checkingBridgeId = nil, nil
		setStatusText(string.format("Sisa %d musuh -> Mencari target di area", sisaMusuh))
		return false
	end
	if sisaMusuh == 4 then
		if state.bridge1Stopped and state.bridge2Stopped then state.bridge1Stopped, state.bridge2Stopped = false, false end
		state.emptyWaitStart = nil
		setStatusText("Sisa 4 musuh -> Cek Jembatan 1 & 2")
		return processBridgeCheckWhenEmpty(char, hrp, hum, tool, dodged)
	end
	if hasAnyDetectedEnemy(false) then state.emptyWaitStart = nil; return false end
	if state.bridge1Stopped and state.bridge2Stopped then state.emptyWaitStart = nil; setStatusText("Target kosong (Cek Jembatan 1 & 2 selesai)."); return false end

	local now = os.clock()
	if state.emptyWaitStart == nil then state.emptyWaitStart = now end
	local elapsed = now - state.emptyWaitStart
	if elapsed < cfg.bridgeDelay then
		setStatusText(string.format("Target kosong -> Tunggu %.1fd cek %s", math.max(0.1, cfg.bridgeDelay - elapsed), state.bridge1Stopped and "jembatan 2" or "jembatan"))
		return false
	end
	if hasAnyDetectedEnemy(false) then state.emptyWaitStart = nil; return false end
	state.emptyWaitStart = nil
	return processBridgeCheckWhenEmpty(char, hrp, hum, tool, dodged)
end

-- Step rute berurutan 34 titik khusus mode dungeon hijau
local function stepDungeonWaypointRoute(char, hrp, hum, tool, dodged)
	if isCutsceneActive(hrp) then
		setStatusText(string.format("Cutscene gerbang terbuka -> Pause TP (Titik %d/%d)", routeState.index, #DUNGEON_WAYPOINTS))
		return
	end

	local totalWp = #DUNGEON_WAYPOINTS
	if routeState.index < 1 or routeState.index > totalWp then
		resetDungeonRoute(1, true)
	end

	local wpPos = DUNGEON_WAYPOINTS[routeState.index]
	if not wpPos then return end

	-- 1. Teleport ke titik waypoint aktif jika belum dekat dengan titik tersebut
	if (hrp.Position - wpPos).Magnitude > WAYPOINT_ARRIVE_DIST and not state.activeModel then
		routeState.clearedAt = nil
		teleportToLocation(hrp, wpPos)
		setStatusText(string.format("TP Titik %d/%d (%.0f, %.0f, %.0f)", routeState.index, totalWp, wpPos.X, wpPos.Y, wpPos.Z))
		return
	end

	-- Catat titik ini sebagai titik terakhir yang berhasil dikunjungi
	routeState.lastVisitedIndex = routeState.index

	-- 2. Scan musuh hanya di sekitar titik waypoint ini (radius terbatas)
	local enemyModel, enemyDist, enemyRoot = findEnemyNearWaypoint(wpPos, WAYPOINT_SCAN_RADIUS)
	local enemyHum = enemyModel and (enemyModel:FindFirstChildOfClass("Humanoid") or enemyModel:FindFirstChildWhichIsA("Humanoid", true))

	if enemyModel and enemyRoot and enemyHum and enemyHum.Health > 0 then
		routeState.clearedAt = nil
		state.emptyWaitStart, state.checkingBridgeId = nil, nil
		state.activeModel, state.activePart = enemyModel, enemyRoot
		updateHeightForTarget(enemyModel)
		applyEnemyHitboxExpansion(enemyModel)
		teleportToLocation(hrp, enemyRoot.Position)

		setStatusText(string.format(
			"[Titik %d/%d] %s (%.0fm)\nTool: %s | Atas: %d%s",
			routeState.index, totalWp, enemyModel.Name, enemyDist,
			tool and tool.Name or "None", cfg.height,
			dodged and " | DODGE" or ""
		))

		if tool then pcall(function() tool:Activate() end) end
		tapPos(cfg.kerisPos)
		return
	end

	-- 3. Musuh di sekitar titik ini habis -> tunggu WAYPOINT_CLEAR_DELAY detik sebelum lanjut ke titik berikutnya
	state.activeModel, state.activePart = nil, nil
	updateHeightForTarget(nil)
	restoreExpandedHitboxes()

	local now = os.clock()
	if not routeState.clearedAt then
		routeState.clearedAt = now
		setStatusText(string.format("Titik %d/%d bersih -> Tunggu %.1fd...", routeState.index, totalWp, WAYPOINT_CLEAR_DELAY))
		return
	end

	local waited = now - routeState.clearedAt
	if waited < WAYPOINT_CLEAR_DELAY then
		setStatusText(string.format("Titik %d/%d bersih -> Lanjut dalam %.1fd", routeState.index, totalWp, math.max(0.1, WAYPOINT_CLEAR_DELAY - waited)))
		return
	end

	if isCutsceneActive(hrp) then
		setStatusText(string.format("Cutscene gerbang terbuka -> Pause TP (Titik %d/%d)", routeState.index, totalWp))
		return
	end

	routeState.clearedAt = nil
	if routeState.index < totalWp then
		routeState.index += 1
		routeState.lastVisitedIndex = routeState.index
		local nextPos = DUNGEON_WAYPOINTS[routeState.index]
		teleportToLocation(hrp, nextPos)
		setStatusText(string.format("Lanjut ke Titik %d/%d", routeState.index, totalWp))
	else
		resetDungeonRoute(1, true)
		teleportToLocation(hrp, DUNGEON_WAYPOINTS[1])
		setStatusText("Rute 34/34 selesai -> Ulang dari Titik 1/34")
	end
end

local function resetFarmRuntimeStates()
	state.triggeringBridge, state.emptyWaitStart, state.activeModel, state.activePart, state.lastExpandedModel, state.lastHealth = false, nil, nil, nil, nil, nil
	state.witchGateHoldUntil = 0
	resetBridge1StuckTimer()
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	releaseWitchGateAnchor(hrp)
	if isNearSpawnOrigin(hrp) then
		resetBridgeRulesOnReturnToSpawn()
	elseif not isNearOrAtDurgaLocation(hrp) and state.pvpStatus ~= "ON" then
		resetDurgaBridgeRules()
	else
		local durgaDone = FIXED_BRIDGES.pasetranDurgaReached
		state.bridge1Stopped, state.bridge2Stopped, state.checkingBridgeId = durgaDone or FIXED_BRIDGES.lawangKoriReached, durgaDone, nil
	end
	state.lastEnemyCache, state.lastFallbackScan, state.lastAliveLocCacheClock = 0, 0, 0
	updateHeightForTarget(nil)
end

local function clearFarmActiveState()
	state.emptyWaitStart, state.activeModel, state.activePart, state.lastHealth = nil, nil, nil, nil
	state.witchGateHoldUntil = 0
	resetBridge1StuckTimer()
	local char = player.Character
	releaseWitchGateAnchor(char and char:FindFirstChild("HumanoidRootPart"))
	updateHeightForTarget(nil); setCharacterCollisionForFarm(char, false); restoreExpandedHitboxes()
end

--------------------------------------------------------------------------------
-- FOKUS: SCAN -> STOP SCAN -> HABISI MUSUH -> SCAN ULANG
-- (Mode Dungeon Hijau pakai Rute Waypoint | Mode Tengah pakai Scan Area)
--------------------------------------------------------------------------------
local scanBatchState = {
	locked = false,
	queue = {},
	currentModel = nil,
}

function scanBatchState.isBathariDurgaModel(model)
	return isBathariDurgaModel(model)
end

function scanBatchState.isExcludedBossTarget(model)
	return false
end

function scanBatchState.isValidScannedEnemy(entry, myPos)
	if not entry or not entry.model or not entry.model.Parent then return false end
	if not entry.hum or not entry.hum.Parent or entry.hum.Health <= 0 then return false end
	if not entry.root or not entry.root.Parent then return false end
	if myPos and ((myPos - entry.root.Position).Magnitude > cfg.enemyDetectRadius) then return false end
	return true
end

function scanBatchState.reset()
	scanBatchState.locked = false
	scanBatchState.currentModel = nil
	table.clear(scanBatchState.queue)
end

function scanBatchState.pruneQueue(myPos)
	local aliveQueue = {}
	for _, entry in ipairs(scanBatchState.queue) do
		if scanBatchState.isValidScannedEnemy(entry, myPos) then
			table.insert(aliveQueue, entry)
		end
	end
	scanBatchState.queue = aliveQueue

	if scanBatchState.currentModel then
		local stillValid = false
		for _, entry in ipairs(scanBatchState.queue) do
			if entry.model == scanBatchState.currentModel then
				stillValid = true
				break
			end
		end
		if not stillValid then
			scanBatchState.currentModel = nil
		end
	end

	if #scanBatchState.queue == 0 then
		scanBatchState.locked = false
		scanBatchState.currentModel = nil
	end
end

function scanBatchState.performScan(myPos)
	local rawList = refreshEnemyCache(true)
	local candidates = {}

	for _, entry in ipairs(rawList) do
		if scanBatchState.isValidScannedEnemy(entry, myPos) then
			local dist = myPos and (myPos - entry.root.Position).Magnitude or 0
			table.insert(candidates, {
				model = entry.model,
				hum = entry.hum,
				root = entry.root,
				dist = dist,
				isKumbakarna = entry.isKumbakarna,
				isIndrajit = entry.isIndrajit,
				isSrigala = entry.isSrigala,
				isDurga = entry.isDurga,
			})
		end
	end

	table.sort(candidates, function(a, b)
		if a.isDurga ~= b.isDurga then return a.isDurga end
		if state.mode == "tengah" then
			if cfg.prioKumbakarna and a.isKumbakarna ~= b.isKumbakarna then return a.isKumbakarna end
			if cfg.prioIndrajit and a.isIndrajit ~= b.isIndrajit then return a.isIndrajit end
		end
		if cfg.prioSrigala and a.isSrigala ~= b.isSrigala then return a.isSrigala end
		return a.dist < b.dist
	end)

	table.clear(scanBatchState.queue)
	for _, item in ipairs(candidates) do
		table.insert(scanBatchState.queue, item)
	end

	scanBatchState.locked = (#scanBatchState.queue > 0)
	scanBatchState.currentModel = scanBatchState.queue[1] and scanBatchState.queue[1].model or nil
end

function scanBatchState.getNextTarget(myPos)
	scanBatchState.pruneQueue(myPos)

	if not scanBatchState.locked and #scanBatchState.queue == 0 then
		scanBatchState.performScan(myPos)
	end

	if #scanBatchState.queue > 0 then
		local chosen = scanBatchState.queue[1]
		scanBatchState.currentModel = chosen.model
		local d = myPos and (myPos - chosen.root.Position).Magnitude or 0
		return chosen.model, d, chosen.root, chosen.root.Position, true
	end

	return nil, math.huge, nil, nil, false
end

function scanBatchState.step(char, hrp, hum)
	if not char or not hrp or not hum or hum.Health <= 0 then
		scanBatchState.reset()
		clearFarmActiveState()
		setStatusText("Waiting character...")
		return
	end

	if isCutsceneActive(hrp) then
		setStatusText("Cutscene gerbang terbuka -> Pause teleport...")
		return
	end

	setCharacterCollisionForFarm(char, true)
	stabilizeCharacterAntiFling(char, hrp, hum)
	if handleSpawnOriginRules(hrp, hum) then return end

	if state.lastHealth == nil then state.lastHealth = hum.Health end
	local dodged = triggerAutoDodge(char, hrp, hum)
	local tool = lockSlotOneWeapon(char, hum)

	-- Mode Dungeon Hijau: ikuti rute 34 titik waypoint berurutan
	if state.mode == "dungeon hijau" then
		stepDungeonWaypointRoute(char, hrp, hum, tool, dodged)
		return
	end

	-- Mode Tengah: scan area & prioritas bos tengah
	if handleBridge1Stuck15s(hrp) then return end
	prepareSafePointBeforeLaunch(hrp, hum)

	local targetModel, targetDist, targetPart, tpPos, scanPaused = scanBatchState.getNextTarget(hrp.Position)
	local targetHum = targetModel and (targetModel:FindFirstChildOfClass("Humanoid") or targetModel:FindFirstChildWhichIsA("Humanoid", true))

	if targetModel and targetPart and targetHum and targetHum.Health > 0 then
		state.emptyWaitStart, state.checkingBridgeId = nil, nil
		state.activeModel, state.activePart = targetModel, targetPart
		updateHeightForTarget(targetModel)
		applyEnemyHitboxExpansion(targetModel)
		hoverAbove(hrp, targetPart)

		local ultFired = triggerUltimateIfReady(char)
		local sisaBatch = #scanBatchState.queue
		setStatusText(string.format(
			"[SCAN STOP | Sisa:%d] %s (%.0fm)\nTool: %s | Atas: %d%s%s",
			sisaBatch,
			targetModel.Name,
			targetDist,
			tool and tool.Name or "None",
			cfg.height,
			ultFired and " | ULT:R" or "",
			dodged and " | DODGE" or ""
		))

		if tool then pcall(function() tool:Activate() end) end
		tapPos(cfg.kerisPos)
	else
		scanBatchState.pruneQueue(hrp.Position)
		state.activeModel, state.activePart = nil, nil
		updateHeightForTarget(nil)
		restoreExpandedHitboxes()
		triggerUltimateIfReady(char)

		if not scanPaused and #scanBatchState.queue == 0 then
			setStatusText("Musuh batch habis -> Scan ulang...")
		end
		handleEmptyTargetWithDelay(char, hrp, hum, tool, dodged)
	end
end

--------------------------------------------------------------------------------
-- 13. EVENT LISTENERS & UI BINDINGS
--------------------------------------------------------------------------------
local function hookCharacterLifecycle(newChar)
	for _, conn in ipairs(collections.charConnections) do pcall(function() conn:Disconnect() end) end
	table.clear(collections.charConnections)
	if not newChar then return end
	local bp = player:FindFirstChild("Backpack")

	table.insert(collections.charConnections, newChar.ChildAdded:Connect(function(child)
		if state.closed then return end
		if child:IsA("Tool") then
			if isBowOrArrowTool(child) and state.running then
				task.defer(function()
					if state.closed or not state.running or not child.Parent then return end
					local currentBp = player:FindFirstChild("Backpack") or bp
					if currentBp and child.Parent == newChar then child.Parent = currentBp end
					local hum = newChar:FindFirstChildOfClass("Humanoid")
					if hum and hum.Health > 0 then lockSlotOneWeapon(newChar, hum) end
				end)
			else
				setActiveWeaponChoice(child)
			end
		end
	end))
end

local function switchMenuMode(newMode)
	if state.closed or state.mode == newMode then return end
	state.mode, state.emptyWaitStart, state.triggeringBridge = newMode, nil, false
	state.witchGateHoldUntil = 0
	resetBridge1StuckTimer()
	scanBatchState.reset()
	if newMode == "dungeon hijau" then
		routeState.clearedAt = nil
	end
	local char = player.Character
	releaseWitchGateAnchor(char and char:FindFirstChild("HumanoidRootPart"))
	syncMenuTabsUI()
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if isNearSpawnOrigin(hrp) then
		resetBridgeRulesOnReturnToSpawn()
	elseif not isNearOrAtDurgaLocation(hrp) and state.pvpStatus ~= "ON" then
		resetDurgaBridgeRules()
	else
		local d = FIXED_BRIDGES.pasetranDurgaReached
		state.bridge1Stopped, state.bridge2Stopped, state.checkingBridgeId = d or FIXED_BRIDGES.lawangKoriReached, d, nil
	end
	setStatusText(state.running and ("Pindah ke menu: " .. newMode) or "Status: Idle")
end

bindClick(ui.menuDungeonHijauBtn, function() switchMenuMode("dungeon hijau") end)
bindClick(ui.menuTengahBtn, function() switchMenuMode("tengah") end)

bindClick(ui.miniBtn, function()
	if state.closed then return end
	state.minimizedMode = true
	ui.frame.Visible = false
	ui.restoreBtn.AnchorPoint, ui.restoreBtn.Position, ui.restoreBtn.Visible = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 8), true
	app.renderStatusPanel()
	app.refreshHistoryMenuUI()
	positionMinimizedStatusAndHistory()
	ui.miniStatusFrame.Visible = true
	ui.historyFrame.Visible = true
end)

bindClick(ui.restoreBtn, function()
	if state.closed then return end
	state.minimizedMode = false
	ui.restoreBtn.Visible = false
	ui.miniStatusFrame.Visible = false
	ui.historyFrame.Visible = false
	app.syncMainMenuHeight(); centerMainMenu(); ui.frame.Visible = true
end)

bindClick(ui.closeBtn, function()
	if state.closed then return end
	updateFarmDurationTracker()
	scanBatchState.reset()
	state.closed, state.running, state.triggeringBridge, state.emptyWaitStart, state.activeModel, state.activePart, state.minimizedMode = true, false, false, nil, nil, nil, false
	state.witchGateHoldUntil = 0
	resetBridge1StuckTimer()
	setCharacterCollisionForFarm(player.Character, false); restoreExpandedHitboxes()
	if fps.enabled then app.applyFpsBoost(false) end
	for _, conn in ipairs(collections.charConnections) do pcall(function() conn:Disconnect() end) end
	for _, conn in ipairs(collections.configListConnections) do pcall(function() conn:Disconnect() end) end
	for _, conn in ipairs(collections.connections) do pcall(function() conn:Disconnect() end) end
	table.clear(collections.charConnections); table.clear(collections.configListConnections); table.clear(collections.connections)
	pcall(function() ui.gui:Destroy() end)
end)

bindClick(ui.historyBtn, function()
	if state.closed then return end
	ui.historyFrame.Visible = not ui.historyFrame.Visible
	if ui.historyFrame.Visible then
		if state.minimizedMode then
			positionMinimizedStatusAndHistory()
		else
			local mainPos, mainSize, cam = ui.frame.AbsolutePosition, ui.frame.AbsoluteSize, Workspace.CurrentCamera
			local vp = cam and cam.ViewportSize or Vector2.new(800, 600)
			local targetX = mainPos.X + mainSize.X + 8
			if targetX + PANEL_W > vp.X - 4 then targetX = math.max(4, mainPos.X - PANEL_W - 8) end
			ui.historyFrame.Position = UDim2.fromOffset(math.floor(targetX), math.floor(mainPos.Y))
		end
		app.refreshHistoryMenuUI()
	end
end)

bindClick(ui.histCloseBtn, function() ui.historyFrame.Visible = false end)
bindClick(ui.fpsBoostBtn, function() if not state.closed then app.applyFpsBoost(not fps.enabled); setStatusText(fps.enabled and "FPS Boost Ekstrem: ON" or "FPS Boost Ekstrem: OFF") end end)
bindClick(ui.hMinus, function() local v = math.clamp((cfg.dynamicHeight and cfg.savedHeight or cfg.height) - 1, 1, 24); cfg.savedHeight = v; if not cfg.dynamicHeight then cfg.height = v; syncHeightLabel() end end)
bindClick(ui.hPlus, function() local v = math.clamp((cfg.dynamicHeight and cfg.savedHeight or cfg.height) + 1, 1, 24); cfg.savedHeight = v; if not cfg.dynamicHeight then cfg.height = v; syncHeightLabel() end end)

bindClick(ui.saveCfgBtn, function()
	if state.closed then return end
	local name = ui.configNameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
	if name == "" then setStatusText("Nama config tidak boleh kosong.") return end
	collections.configsStore.items[name], collections.configsStore.activeName, state.selectedConfig = buildCurrentConfigData(), name, name
	persistConfigsToStorage(); app.refreshConfigListUI(); setStatusText("Config disimpan: " .. name)
end)

bindClick(ui.editCfgBtn, function()
	if state.closed then return end
	local newName = ui.configNameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
	if newName == "" then setStatusText("Isi nama config untuk di-edit.") return end
	if state.selectedConfig and collections.configsStore.items[state.selectedConfig] and state.selectedConfig ~= newName then collections.configsStore.items[state.selectedConfig] = nil end
	collections.configsStore.items[newName], collections.configsStore.activeName, state.selectedConfig = buildCurrentConfigData(), newName, newName
	persistConfigsToStorage(); app.refreshConfigListUI(); setStatusText("Config di-edit: " .. newName)
end)

bindClick(ui.delCfgBtn, function()
	if state.closed then return end
	local targetName = ui.configNameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
	if targetName == "" then targetName = state.selectedConfig end
	if not targetName or not collections.configsStore.items[targetName] then setStatusText("Config tidak ditemukan.") return end
	collections.configsStore.items[targetName] = nil
	local remaining = {}
	for k in pairs(collections.configsStore.items) do table.insert(remaining, k) end
	table.sort(remaining)
	if #remaining > 0 then
		state.selectedConfig, collections.configsStore.activeName, ui.configNameBox.Text = remaining[1], remaining[1], remaining[1]
		applyConfigData(collections.configsStore.items[remaining[1]])
	else
		state.selectedConfig, collections.configsStore.activeName, ui.configNameBox.Text, collections.configsStore.items["Default"] = "Default", "Default", "Default", buildCurrentConfigData()
	end
	persistConfigsToStorage(); app.refreshConfigListUI(); setStatusText("Config dihapus: " .. targetName)
end)

bindClick(ui.toggleBtn, function()
	if state.closed then return end
	state.running = not state.running
	if state.running then
		state.elapsed, state.lastTick = 0, os.clock()
		scanBatchState.reset()
		resetDungeonRoute(1, true)
		resetFarmRuntimeStates(); setCharacterCollisionForFarm(player.Character, true); scanWorkspaceForEnemies()
		ui.toggleBtn.Text, ui.toggleBtn.BackgroundColor3 = "FARM: ON", Color3.fromRGB(45, 160, 75)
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
				if not okTick then setStatusText("Loop recover: " .. tostring(errTick):sub(1, 32)) end
				task.wait(0.35)
			end
			scanBatchState.reset()
			updateFarmDurationTracker(); clearFarmActiveState(); setStatusText("Status: Idle")
		end)
	else
		scanBatchState.reset()
		updateFarmDurationTracker()
		ui.toggleBtn.Text, ui.toggleBtn.BackgroundColor3 = "FARM: OFF", Color3.fromRGB(175, 45, 45)
		clearFarmActiveState(); setStatusText("Status: Idle")
	end
end)

if player.Character then hookCharacterLifecycle(player.Character) end

table.insert(collections.connections, Workspace:GetAttributeChangedSignal("PvP"):Connect(function()
	if not state.closed then logPvpStatusIfChanged(true) end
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
	if state.closed then return end
	if desc:IsA("Humanoid") then
		local enemyModel = (desc.Parent and desc.Parent:IsA("Model")) and desc.Parent or findEnemyModelAncestor(desc)
		if enemyModel and enemyModel ~= player.Character and not Players:GetPlayerFromCharacter(enemyModel) and not isExcludedTarget(enemyModel, desc) then collections.trackedHumanoids[enemyModel] = desc end
	elseif desc:IsA("Model") then registerPotentialEnemy(desc) end
end))

table.insert(collections.connections, RunService.Heartbeat:Connect(function()
	if state.closed then return end
	if state.running then updateFarmDurationTracker() end
	logPvpStatusIfChanged(false)
	local char, hrp, hum = getMyChar()
	if not char or not hrp or not hum then return end
	if state.running then
		if isCutsceneActive(hrp) then
			return
		end
		setCharacterCollisionForFarm(char, true)
		stabilizeCharacterAntiFling(char, hrp, hum)
		if handleSpawnOriginRules(hrp, hum) then
			return
		end
		if state.mode ~= "dungeon hijau" then
			if handleBridge1Stuck15s(hrp) then
				return
			end
			prepareSafePointBeforeLaunch(hrp, hum)
		end
	end

	local now = os.clock()
	if (now - state.lastLocLog) >= 2.0 then
		state.lastLocLog = now
		local locName = getCurrentLocationName(hrp)
		if locName and locName ~= state.lastLocName then
			state.lastLocName = locName
			if not state.spawnResetDoneForVisit and not isNearSpawnOrigin(hrp) then
				if not state.bathariDurgaDefeated and hasKeyword(tostring(locName):lower(), KEYWORDS.lawangKoriArea) then
					lockLawangKoriReached()
				end
			end
		end
	end

	if not state.running or state.triggeringBridge then return end
	if (now - state.lastHbDodge) >= 0.25 then state.lastHbDodge = now; triggerAutoDodge(char, hrp, hum) end

	if state.activeModel and state.activeModel.Parent and state.activePart and state.activePart.Parent then
		local activeHum = state.activeModel:FindFirstChildOfClass("Humanoid") or state.activeModel:FindFirstChildWhichIsA("Humanoid", true)
		if activeHum and activeHum.Health > 0 then
			updateHeightForTarget(state.activeModel)
			if state.mode == "dungeon hijau" then
				teleportToLocation(hrp, state.activePart.Position)
			else
				hoverAbove(hrp, state.activePart)
			end
		else
			checkAndMarkBathariDurgaDefeated(hrp, state.activeModel)
			if not state.bathariDurgaDefeated and state.mode ~= "dungeon hijau" and state.checkingBridgeId ~= nil and state.activePart and state.activePart.Parent then
				holdCharacterAtWitchOnDefeat(hrp, state.activePart.Position)
			end
			state.activeModel, state.activePart, state.lastEnemyCache = nil, nil, 0
			updateHeightForTarget(nil)
		end
	else
		state.activeModel, state.activePart = nil, nil
		updateHeightForTarget(nil)
		if not state.bathariDurgaDefeated and state.mode ~= "dungeon hijau" then
			updateWitchGateHold(hrp)
		else
			releaseWitchGateAnchor(hrp)
		end
	end
end))

--------------------------------------------------------------------------------
-- 14. CONSOLE LOG: KOORDINAT, STAGE / TINGKAT & SCAN MUSUH STAGE 1 / TINGKAT 1
--------------------------------------------------------------------------------
function logState.extractStageOrTingkatFromText(raw)
	if type(raw) ~= "string" then return nil end
	local clean = raw:gsub("^%s+", ""):gsub("%s+$", "")
	if clean == "" or string.find(clean:lower(), "level", 1, true) then return nil end
	for _, prefix in ipairs({ "Stage", "Tingkat", "Tahap", "Wave" }) do
		local pat = "[" .. prefix:sub(1, 1):lower() .. prefix:sub(1, 1):upper() .. "]" .. prefix:sub(2) .. "%s*[:#%-]?%s*[%w%s%-]+"
		local m = string.match(clean, pat)
		if m then return m:gsub("%s+$", "") end
	end
	return nil
end

function logState.logPlayerCoordinate(force)
	if state.closed then return end
	local now = os.clock()
	if not force and (now - logState.pos.lastPrint) < logState.pos.minInterval then return end

	local char = player and player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp:IsA("BasePart") then
		if not logState.pos.noCharLogged then
			logState.pos.noCharLogged = true
			pcall(function() print("[BUTO][POS] Menunggu karakter / HumanoidRootPart...") end)
		end
		return
	end

	logState.pos.noCharLogged = false
	local pos = hrp.Position
	local movedEnough = (not logState.pos.lastPos) or ((pos - logState.pos.lastPos).Magnitude >= logState.pos.moveThreshold)
	if not force and not movedEnough then return end

	logState.pos.lastPos = pos
	logState.pos.lastPrint = now

	local locName = getCurrentLocationName(hrp) or state.lastLocName or "-"
	pcall(function()
		print(string.format(
			"[BUTO][POS] X: %.1f | Y: %.1f | Z: %.1f | Zona: %s | Waypoint: %d/%d",
			pos.X, pos.Y, pos.Z, tostring(locName), routeState.index, #DUNGEON_WAYPOINTS
		))
	end)
end

function logState.detectCurrentStageOrTingkat()
	local now = os.clock()
	if (now - state.lastGuiStagePoll) < 1.0 and state.cachedGuiStage ~= nil then
		return state.cachedGuiStage.stage, state.cachedGuiStage.src
	end
	state.lastGuiStagePoll = now

	local char = player and player.Character or nil
	local stageLabel, sourceLabel = nil, nil

	for _, obj in ipairs({ Workspace, player, char }) do
		if obj and typeof(obj) == "Instance" then
			for attrName, attrVal in pairs(obj:GetAttributes()) do
				local aLow = tostring(attrName):lower()
				if not string.find(aLow, "level", 1, true) and (
					string.find(aLow, "stage", 1, true) or string.find(aLow, "tingkat", 1, true)
					or string.find(aLow, "tahap", 1, true) or string.find(aLow, "wave", 1, true)
					or string.find(aLow, "zone", 1, true) or string.find(aLow, "area", 1, true)
					or string.find(aLow, "location", 1, true)
				) then
					local valStr = tostring(attrVal)
					if valStr ~= "" then
						local parsed = logState.extractStageOrTingkatFromText(valStr)
						if parsed then stageLabel = parsed
						elseif string.find(aLow, "tingkat", 1, true) then stageLabel = "Tingkat " .. valStr
						elseif string.find(aLow, "tahap", 1, true) then stageLabel = "Tahap " .. valStr
						elseif string.find(aLow, "wave", 1, true) then stageLabel = "Wave " .. valStr
						else stageLabel = "Stage " .. valStr end
						sourceLabel = "Attr:" .. obj.Name .. "." .. tostring(attrName)
						break
					end
				end
			end
		end
		if stageLabel then break end
	end

	if not stageLabel and playerGui then
		for _, desc in ipairs(playerGui:GetDescendants()) do
			if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and desc.Visible then
				local parsed = logState.extractStageOrTingkatFromText(desc.Text)
				if parsed then
					stageLabel, sourceLabel = parsed, "GUI:" .. desc.Name
					break
				end
			end
		end
	end

	if not stageLabel then
		if state.bathariDurgaDefeated or FIXED_BRIDGES.pasetranDurgaReached then
			stageLabel, sourceLabel = "Tingkat Puncak (Gapura Bathari Durga)", "Zona:Durga"
		elseif FIXED_BRIDGES.lawangKoriReached then
			stageLabel, sourceLabel = "Tingkat Lawang Kori", "Zona:LawangKori"
		elseif state.checkingBridgeId == 1 then
			stageLabel, sourceLabel = "Tingkat Jembatan 1", "Jembatan:1"
		elseif state.checkingBridgeId == 2 then
			stageLabel, sourceLabel = "Tingkat Jembatan 2", "Jembatan:2"
		elseif state.mode == "dungeon hijau" then
			stageLabel, sourceLabel = string.format("Stage Dungeon Hijau (Titik %d/%d)", routeState.index, #DUNGEON_WAYPOINTS), "Mode:DungeonHijau"
		else
			stageLabel, sourceLabel = "Stage Area Tengah", "Mode:Tengah"
		end
	end

	state.cachedGuiStage = { stage = stageLabel, src = sourceLabel }
	return stageLabel, sourceLabel
end

function logState.logStageOrTingkat(force)
	if state.closed then return end
	local now = os.clock()
	if not force and (now - logState.stage.lastPoll) < 1.0 then return end
	logState.stage.lastPoll = now

	local okDet, stageName, src = pcall(logState.detectCurrentStageOrTingkat)
	if not okDet then return end

	local sisaMusuh = getRemainingDungeonEnemiesFromGui()
	local sisaInfo = sisaMusuh and (" | Sisa Musuh: " .. tostring(sisaMusuh)) or ""
	local sig = tostring(stageName) .. "|" .. tostring(src) .. "|" .. tostring(sisaMusuh) .. "|" .. tostring(state.bathariDurgaDefeated)

	if force or sig ~= logState.stage.lastSignature then
		logState.stage.lastSignature = sig
		pcall(function()
			print(string.format("[BUTO][STAGE] Posisi saat ini: %s%s (%s) | DurgaKalah:%s", tostring(stageName), sisaInfo, tostring(src), tostring(state.bathariDurgaDefeated)))
		end)
	end
end

function logState.isStage1OrTingkat1()
	local now = os.clock()
	if state.cachedGuiS1 and (now - state.cachedGuiS1.t) < 1.0 then
		return state.cachedGuiS1.ok, state.cachedGuiS1.reason
	end

	local char = player and player.Character or nil
	for _, obj in ipairs({ Workspace, player, char }) do
		if obj and typeof(obj) == "Instance" then
			for k, v in pairs(obj:GetAttributes()) do
				local kLow, vStr = tostring(k):lower(), tostring(v):lower()
				if not string.find(kLow, "level", 1, true) and (
					string.find(kLow, "stage", 1, true) or string.find(kLow, "tingkat", 1, true)
					or string.find(kLow, "tahap", 1, true) or string.find(kLow, "wave", 1, true)
				) then
					if vStr == "1" or string.match(vStr, "^stage%s*1$") or string.match(vStr, "^tingkat%s*1$") or string.match(vStr, "^tahap%s*1$") or string.match(vStr, "^wave%s*1$") then
						state.cachedGuiS1 = { t = now, ok = true, reason = "Attr:" .. tostring(k) .. "=" .. tostring(v) }
						return true, state.cachedGuiS1.reason
					end
				end
			end
		end
	end

	if playerGui then
		for _, uiObj in ipairs(playerGui:GetDescendants()) do
			if (uiObj:IsA("TextLabel") or uiObj:IsA("TextButton")) and uiObj.Visible then
				local tLow = tostring(uiObj.Text or ""):lower()
				if not string.find(tLow, "level", 1, true) and (
					string.find(tLow, "stage 1", 1, true) or string.find(tLow, "stage: 1", 1, true)
					or string.find(tLow, "tingkat 1", 1, true) or string.find(tLow, "tingkat: 1", 1, true)
					or string.find(tLow, "tahap 1", 1, true) or string.find(tLow, "wave 1", 1, true)
				) then
					state.cachedGuiS1 = { t = now, ok = true, reason = "GUI:" .. uiObj.Name }
					return true, state.cachedGuiS1.reason
				end
			end
		end
	end

	if state.mode == "dungeon hijau" or state.mode == "tengah" then
		state.cachedGuiS1 = { t = now, ok = true, reason = "Mode:" .. tostring(state.mode) }
		return true, state.cachedGuiS1.reason
	end
	state.cachedGuiS1 = { t = now, ok = false, reason = "Bukan Stage 1 / Tingkat 1" }
	return false, state.cachedGuiS1.reason
end

function logState.scanEnemiesInStage1(force)
	if state.closed then return end
	local now = os.clock()
	if not force and (now - logState.scanStage1.lastPrint) < logState.scanStage1.cooldown then return end

	local isS1, reason = logState.isStage1OrTingkat1()
	if not isS1 then return end

	local myChar = player and player.Character or nil
	local hrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local found = {}

	for _, item in ipairs(app.collectAllAliveEnemyLocations()) do
		local distText = hrp and string.format(" | Jarak: %.0f stud", (hrp.Position - item.pos).Magnitude) or ""
		local parentName = (item.model.Parent and item.model.Parent.Name) or "Workspace"
		table.insert(found, {
			name = item.name,
			hp = math.floor(item.hum.Health),
			loc = string.format("Pos(%.0f, %.0f, %.0f) | Parent:%s%s", item.pos.X, item.pos.Y, item.pos.Z, parentName, distText),
		})
	end

	logState.scanStage1.lastPrint = now
	local sig = reason .. "|Count:" .. tostring(#found) .. (#found > 0 and ("|" .. found[1].name .. "|" .. found[1].loc) or "")
	if force or sig ~= logState.scanStage1.lastSignature then
		logState.scanStage1.lastSignature = sig
		pcall(function()
			print(string.format("[BUTO][SCAN STAGE 1] Ditemukan %d musuh hidup (%s)", #found, tostring(reason)))
			for idx, entry in ipairs(found) do
				print(string.format("  #%d %s [HP:%d] -> %s", idx, entry.name, entry.hp, entry.loc))
			end
		end)
	end
end

--------------------------------------------------------------------------------
-- 15. INITIALIZATION & BOOTSTRAP
--------------------------------------------------------------------------------
task.spawn(scanWorkspaceForEnemies)

xpcall(function()
	syncMenuTabsUI(); loadConfigsFromStorage(); state.mode = "tengah"; syncMenuTabsUI()
	app.refreshConfigListUI(); collapseAllSubMenus(); hookRewardListeners(); app.refreshHistoryMenuUI()
	logPvpStatusIfChanged(true); app.renderStatusPanel(); app.syncMainMenuHeight(); centerMainMenu()
	logState.logPlayerCoordinate(true)
	logState.logStageOrTingkat(true)
	logState.scanEnemiesInStage1(true)

	pcall(function()
		Workspace.AttributeChanged:Connect(function() if not state.closed then state.cachedGuiStage = nil; state.cachedGuiS1 = nil; logState.logStageOrTingkat(false) end end)
		player.AttributeChanged:Connect(function() if not state.closed then state.cachedGuiStage = nil; state.cachedGuiS1 = nil; logState.logStageOrTingkat(false) end end)
	end)

	task.spawn(function()
		while not state.closed do
			logState.logPlayerCoordinate(false)
			logState.logStageOrTingkat(false)
			logState.scanEnemiesInStage1(false)
			task.wait(1.0)
		end
	end)

	print("[BUTO] Main Menu aktif (Waypoint Dungeon Hijau + Delay Clear 3.5d + Pause Cutscene + Resume Spawn)")
end, function(err)
	warn("[BUTO] Init error: " .. tostring(err))
end)
