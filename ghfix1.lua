--!nocheck
pcall(function() print("[BUTO-PVP] Memulai skrip FULL Mobile 960x540 (Sidebar Kiri + Switch UI + 4 Tab + Fix Parser)...") end)

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local _, VIM = pcall(function() return game:GetService("VirtualInputManager") end)

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 15)

local THEME = {
	bgMain = Color3.fromRGB(15, 17, 24), bgTitle = Color3.fromRGB(23, 26, 37), bgSidebar = Color3.fromRGB(18, 20, 29),
	bgCard = Color3.fromRGB(23, 26, 36), bgInput = Color3.fromRGB(32, 36, 50), bgSubPanel = Color3.fromRGB(17, 19, 27),
	strokeSubtle = Color3.fromRGB(62, 69, 96), strokeAccent = Color3.fromRGB(104, 134, 204),
	strokeActive = Color3.fromRGB(92, 232, 162), strokeDanger = Color3.fromRGB(238, 102, 118),
	textPrimary = Color3.fromRGB(246, 248, 255), textMuted = Color3.fromRGB(160, 169, 194),
	btnIdle = Color3.fromRGB(39, 44, 62), btnOn = Color3.fromRGB(24, 138, 90), btnOff = Color3.fromRGB(132, 40, 52),
	btnBlue = Color3.fromRGB(44, 102, 188), btnAmber = Color3.fromRGB(178, 118, 30), btnPurple = Color3.fromRGB(82, 68, 146),
	swOffTrack = Color3.fromRGB(54, 59, 78), swOnTrack = Color3.fromRGB(28, 152, 98), swKnob = Color3.fromRGB(248, 250, 255),
}

local C = {
	refW = 960, refH = 540, panelW = 336, panelH = 278, sidebarW = 74, titleH = 26,
	btnH = 22, swRowH = 24, txtSz = 11, defMiniX = 10, defMiniY = 34, defHistX = 354, defHistY = 34,
	spawnPos = Vector3.new(0.0, 204.5, 0.0), simaPos = Vector3.new(0.0, 400.0, 4200.0),
	hutanDungeonPos = Vector3.new(155.8, 138.1, -584.5),
	hutanBossPos = Vector3.new(-2.6, 234.1, -868.4),
	spawnRadius = 45, wpScanRadius = 300, wpArriveDist = 22, wpClearDelay = 2.5,
	tpDelayDur = 11.5, durgaHoldDur = 76.0, spawnResumeCd = 1.5, respawnEquipDelay = 2.0,
	defaultH = 9, savedH = 9, h = 9,
	bogadentaH = 2, penyihirH = 8, indrajitH = 9, kumbakarnaH = 9, prabuSalyaH = 9, butoPrabuSalyaH = 5,
	dynH = false, prioPrabuSalya = false, prioKumbakarna = true, prioIndrajit = true, prioSrigala = true,
	slot1Weapon = "", kerisPos = Vector2.new(575, 415), ultPos = Vector2.new(305, 405),
	autoUlt = true, ultCd = 1.5, ultKey = Enum.KeyCode.R,
	detectRadius = 3500, hutanDetectRadius = 7500, expandHb = true, hbSize = Vector3.new(10, 10, 10),
	autoDodge = true, dodgeKey = Enum.KeyCode.Q, dodgeCd = 1.1,
	kumbaDodgeRange = 46, kumbaDodgeCd = 0.55,
	antiFling = true, maxLinVel = 65, maxAngVel = 12, scanInterval = 3.0,
	antiAfkEnabled = true, antiAfkInterval = 55, cfgFile = "ButoAutoFarm_Mobile960x540_Configs.json",
	waypoints = {
		Vector3.new(434.0, 220.2, -88.1), Vector3.new(806.4, 239.3, 78.6), Vector3.new(1209.5, 256.6, -98.9),
		Vector3.new(1528.6, 282.6, -494.9), Vector3.new(1489.0, 304.4, -902.0), Vector3.new(1114.5, 351.8, -1183.1),
		Vector3.new(721.3, 351.4, -1091.5), Vector3.new(441.1, 347.2, -1249.6), Vector3.new(156.0, 380.6, -1434.8),
		Vector3.new(-276.8, 397.6, -1311.9), Vector3.new(-620.0, 449.3, -1533.3), Vector3.new(-1008.4, 453.5, -1389.0),
		Vector3.new(-1409.0, 471.9, -1600.0), Vector3.new(-1717.4, 498.4, -1335.9), Vector3.new(-1614.6, 524.5, -926.2),
		Vector3.new(-1251.4, 577.3, -757.5), Vector3.new(-884.6, 579.4, -892.2), Vector3.new(-561.0, 616.4, -667.5),
		Vector3.new(-360.5, 644.0, -215.8), Vector3.new(-720.9, 667.4, -63.7), Vector3.new(-1104.8, 692.1, -210.0),
		Vector3.new(-1518.8, 716.1, -86.6), Vector3.new(-1282.0, 817.0, 429.0), Vector3.new(-1571.4, 822.4, 360.2),
		Vector3.new(-1970.4, 793.4, 395.9), Vector3.new(-2201.3, 789.9, 47.3), Vector3.new(-1904.2, 740.4, -268.7),
		Vector3.new(-933.7, 844.9, 529.4), Vector3.new(-541.3, 874.3, 437.5), Vector3.new(-217.6, 920.2, 608.4),
		Vector3.new(-350.0, 925.3, 963.8), Vector3.new(-741.6, 953.6, 902.9), Vector3.new(-1143.4, 977.4, 983.6),
		Vector3.new(-1534.0, 1032.6, 891.6), Vector3.new(-1806.2, 1059.8, 1188.0), Vector3.new(-1454.7, 1062.5, 1385.3),
		Vector3.new(-1034.5, 1101.4, 1482.6),
	},
	hutanWaypoints = {
		Vector3.new(-18.6, 114.2, -869.9),
		Vector3.new(-145.6, 114.1, -1000.1),
		Vector3.new(-219.9, 118.1, -1039.5),
		Vector3.new(24.5, 121.5, -1105.4),
		Vector3.new(132.3, 125.5, -1008.9),
		Vector3.new(236.7, 130.9, -791.1),
		Vector3.new(89.3, 125.8, -686.0),
		Vector3.new(13.6, 126.0, -632.4),
		Vector3.new(-112.8, 122.1, -721.3),
		Vector3.new(-200.4, 123.0, -695.8),
		Vector3.new(-2.6, 234.1, -868.4), -- Boss Hutan
	},
	kw = {
		veg = { "leaf", "leaves", "daun", "grass", "rumput", "bush", "semak", "foliage", "tree", "pohon", "plant", "tanaman", "vine", "fern", "flora", "weed", "moss", "lumut" },
		visual = { "effect", "efek", "vfx", "aura", "glow", "spark", "smoke", "asap", "debris", "puing", "rock", "batu", "flower", "bunga", "petal", "kelopak", "cloud", "awan", "dust", "debu", "ember", "magic", "sihir", "shockwave", "ring", "beam", "trail", "particle" },
		excl = { "animrig", "anim_rig", "animationrig", "animation_rig", "rig_anim", "riganim", "riganimasi", "rig_animasi", "dummy", "viewmodel", "view_model", "previewrig", "preview_rig", "boneka latihan", "bonekalatihan", "boneka_latihan", "boneka", "latihan", "training dummy", "training_dummy", "trainingdummy", "practice dummy", "practice_dummy", "practicedummy", "punching bag", "punching_bag" },
	},
}
C.durgaPeakPos = C.waypoints[#C.waypoints]
C.durgaPeakRadius = 140

local S = {
	mode = "Tengah", activeTab = "Tengah", running = false, pvpAttack = false, hijauAttack = true, closed = false,
	elapsed = 0, lastTick = nil, statusLine = "Status: Idle", activeModel = nil, activePart = nil, lastDurgaModel = nil,
	lastSlotKey = 0, lastEquipTry = 0, lastUlt = 0, lastDodge = 0, lastHealth = nil, lockedSlot1 = nil,
	lastExpandedModel = nil, lastEnemyCache = 0, lastFallbackScan = 0, cachedUltRemote = nil,
	lastHbDodge = 0, selectedConfig = "Default", pvpStatus = "OFF", prevPvpStatus = nil, pvpSource = "-", lastPvpLog = 0,
	lastRewardText = "-", rewardHistory = {}, minimizedMode = false,
	miniPos = Vector2.new(C.defMiniX, C.defMiniY), histPos = Vector2.new(C.defHistX, C.defHistY),
	durgaDefeated = false, holdUntilSpawn = false, rewardHoldActive = false, durgaHoldEnd = 0, soloWaitingChest = false,
	spawnResetDone = false, chestClaimed = false, lastRewardStamp = 0, lastRewardNorm = "",
	pendingReward = nil, pendingRewardObj = nil, pendingRewardToken = 0,
	collisionDisabled = false, fpsEnabled = false, orig = {}, fpsQueue = {}, fpsQueueIdx = 1, fpsWorkerRunning = false,
	logDelaySig = nil, logDelayClock = 0, respawnWaitUntil = 0, respawnWaitReason = "", deadFlagged = false, lastAntiAfk = 0,
	wp = { index = 1, savedIndex = 1, lastVisited = 1, clearedAt = nil, delayUntil = 0, delayReason = "", armedLast = false, lastEnemyModel = nil, lastEnemyHum = nil, lastSpawnResume = 0 },
	hwp = { index = 1, savedIndex = 1, lastVisited = 1, clearedAt = nil, delayUntil = 0, delayReason = "", armedLast = false, lastEnemyModel = nil, lastEnemyHum = nil },
	srigala = { model = nil, hum = nil, resumeIndex = nil },
	durgaWatch = { lastAksi = nil, lastAksiDur = nil, lastDodge = 0 },
	kumbaWatch = { model = nil, hum = nil, root = nil, lastAksi = nil, lastAksiDur = nil, lastCombo = 0, lastDodge = 0, hooked = setmetatable({}, { __mode = "k" }) },
	batch = { locked = false, queue = {}, currentModel = nil },
	perf = { lastGuiScan = 0, cachedRemLbl = nil, lastUltSearch = 0, lastFullWorldScan = 0, lastHbLight = 0, seenAnimIds = {} },
}

local M = {
	conn = {}, charConn = {}, afkConn = {}, switches = {}, expParts = {}, savedCollide = {},
	enemyCache = {}, trackedHum = {}, fpsEffects = {}, fpsVeg = {}, fpsMats = {},
	hookedReward = setmetatable({}, { __mode = "k" }), cfgs = { activeName = "Default", items = {} },
}

local UI, F = {}, {}

local function normMode(m)
	local l = tostring(m or ""):lower():gsub("[%s_]+", " "):gsub("^%s+", ""):gsub("%s+$", "")
	if l == "dungeon hijau" or l == "hijau" then return "Dungeon Hijau"
	elseif l == "dungeon hutan" or l == "hutan" then return "Dungeon Hutan"
	else return "Tengah" end
end

local function normTab(t)
	local l = tostring(t or ""):lower():gsub("[%s_]+", " "):gsub("^%s+", ""):gsub("%s+$", "")
	if l == "tools" or l == "tool" then return "Tools"
	elseif l == "dungeon hijau" or l == "hijau" then return "Hijau"
	elseif l == "dungeon hutan" or l == "hutan" then return "Hutan"
	else return "Tengah" end
end

local function isModeHijau() return normMode(S.mode) == "Dungeon Hijau" end
local function isModeHutan() return normMode(S.mode) == "Dungeon Hutan" end
local function getDetectRadius()
	if isModeHutan() then
		return tonumber(C.hutanDetectRadius) or (tonumber(C.detectRadius) or 3500)
	end
	return tonumber(C.detectRadius) or 3500
end
local function canAttackPvp() return (not isModeHutan()) and (S.pvpAttack == true) and (S.pvpStatus == "ON") end
local function canAttackHijau() return (not isModeHijau()) or (S.hijauAttack == true) end
local function isPlayerModel(m) return m ~= nil and Players:GetPlayerFromCharacter(m) ~= nil end

local function getChar()
	local c = player.Character
	if not c then return nil, nil, nil end
	local hrp, hum = c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		if hrp and hrp.Parent then hrp.Anchored = false end
		return nil, nil, nil
	end
	return c, hrp, hum
end

local function clearPvpTarget()
	if isPlayerModel(S.activeModel) then S.activeModel = nil; S.activePart = nil end
	if isPlayerModel(S.batch.currentModel) then S.batch.currentModel = nil end
	local _, hrp = getChar()
	if hrp and hrp.Parent then hrp.Anchored = false end
end

local function getPlayerCountNum()
	local ok, list = pcall(function() return Players:GetPlayers() end)
	return (ok and type(list) == "table") and #list or 1
end

local function isSoloDungeon() return getPlayerCountNum() <= 1 end
local function normName(model) return model.Name:lower():gsub("[%s_]+", " "):gsub("^%s+", ""):gsub("%s+$", "") end
local function hasKw(low, list)
	if not low or low == "" then return false end
	for _, kw in ipairs(list) do if string.find(low, kw, 1, true) then return true end end
	return false
end

local function isButoPrabuSalya(model)
	if not model or not model.Parent then return false end
	local n, j, b = normName(model), tostring(model:GetAttribute("Jenis") or ""):lower():gsub("[%s_]+", " "), tostring(model:GetAttribute("Boss") or model:GetAttribute("Tipe") or ""):lower():gsub("[%s_]+", " ")
	return string.find(n, "buto prabu salya", 1, true) ~= nil or string.find(j, "buto prabu salya", 1, true) ~= nil or string.find(b, "buto prabu salya", 1, true) ~= nil
end

local function isPrabuSalya(model)
	if not model or not model.Parent then return false end
	local n, j, b = normName(model), tostring(model:GetAttribute("Jenis") or ""):lower():gsub("[%s_]+", " "), tostring(model:GetAttribute("Boss") or model:GetAttribute("Tipe") or ""):lower():gsub("[%s_]+", " ")
	return isButoPrabuSalya(model) or string.find(n, "prabu salya", 1, true) ~= nil or string.find(j, "prabu salya", 1, true) ~= nil or string.find(b, "prabu salya", 1, true) ~= nil
end

local function isHutanTarget(model)
	if not model or not model.Parent or isPrabuSalya(model) then return false end
	local n = model.Name:lower():gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
	return n == "buto cakil" or n == "buto cakil raksasa" or n == "aswatama" or n == "aswatama raksasa"
end

local function isHutanAllowed(e) return not isModeHutan() or (e and e.model and isHutanTarget(e.model) or false) end

local function clearHutanSalyaTarget()
	if not isModeHutan() then return end
	if S.activeModel and isPrabuSalya(S.activeModel) then S.activeModel = nil; S.activePart = nil end
	if S.batch.currentModel and isPrabuSalya(S.batch.currentModel) then S.batch.currentModel = nil; S.batch.locked = false; table.clear(S.batch.queue) end
	if S.hwp.lastEnemyModel and isPrabuSalya(S.hwp.lastEnemyModel) then S.hwp.lastEnemyModel = nil; S.hwp.lastEnemyHum = nil; S.hwp.armedLast = false end
end

local function isExcluded(model, hum)
	if not model then return true end
	local n = model.Name:lower()
	return hasKw(n, C.kw.excl) or n == "rig" or string.sub(n, 1, 4) == "rig_" or string.sub(n, -4) == "_rig"
		or model:GetAttribute("IsAnimRig") == true or model:GetAttribute("AnimRig") == true or model:GetAttribute("IsDummy") == true
		or (hum and (hum:GetAttribute("IsAnimRig") == true or hum:GetAttribute("AnimRig") == true or hum:GetAttribute("IsDummy") == true))
end

local function isSrigala(model)
	if not model or not model.Parent or isExcluded(model, nil) then return false end
	local j, r = tostring(model:GetAttribute("Jenis") or ""):lower(), tostring(model:GetAttribute("Rig") or ""):lower()
	if j == "srigala_kresna" or string.find(j, "srigala", 1, true) or string.find(r, "srigala", 1, true) then return true end
	local n = normName(model)
	return string.find(n, "serigala kresna", 1, true) ~= nil or string.find(n, "srigala kresna", 1, true) ~= nil
		or string.find(n, "serigala salju", 1, true) ~= nil or string.find(n, "srigala salju", 1, true) ~= nil
		or string.find(n, "srigala", 1, true) ~= nil or string.find(n, "serigala", 1, true) ~= nil
end

local function clearHijauNonSrigalaTargetWhenOff()
	if isModeHijau() and not canAttackHijau() then
		if S.activeModel and not isPlayerModel(S.activeModel) and not isSrigala(S.activeModel) then S.activeModel = nil; S.activePart = nil end
		S.wp.armedLast = false; S.wp.lastEnemyModel = nil; S.wp.lastEnemyHum = nil; S.wp.delayUntil = 0; S.wp.delayReason = ""
	end
end

local function clearRespawnHold() S.respawnWaitUntil = 0; S.respawnWaitReason = ""; S.deadFlagged = false end

local function beginRespawnEquipHold(reason, delaySec)
	if S.closed or not S.running then return end
	S.respawnWaitUntil = os.clock() + math.max(0.5, tonumber(delaySec) or C.respawnEquipDelay or 2.0)
	S.respawnWaitReason = tostring(reason or "Menunggu respawn & equip weapon")
	S.activeModel = nil; S.activePart = nil; S.batch.locked = false; S.batch.currentModel = nil; table.clear(S.batch.queue)
	local _, hrp = getChar()
	if hrp and hrp.Parent then hrp.Anchored = false end
end

local function getRespawnWaitLeft()
	if S.closed or not S.running then clearRespawnHold(); return 0, "" end
	local left = (S.respawnWaitUntil or 0) - os.clock()
	if left > 0 then return left, S.respawnWaitReason end
	if S.respawnWaitUntil > 0 then S.respawnWaitUntil = 0; S.respawnWaitReason = ""; S.deadFlagged = false end
	return 0, ""
end

local function nearSpawn(posOrPart)
	if not posOrPart then return false end
	local p = typeof(posOrPart) == "Vector3" and posOrPart or (posOrPart:IsA("BasePart") and posOrPart.Position or nil)
	return p ~= nil and (p - C.spawnPos).Magnitude <= C.spawnRadius
end

local function setStatus(txt) if type(txt) == "string" and txt ~= "" then S.statusLine = txt end; if F.renderStatus then F.renderStatus() end end

local function corner(inst, r) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 5); c.Parent = inst end
local function pad(inst, px, py)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, py or 4); p.PaddingBottom = UDim.new(0, py or 4)
	p.PaddingLeft = UDim.new(0, px or 5); p.PaddingRight = UDim.new(0, px or 5); p.Parent = inst
end

local function styleSurface(inst, opts)
	if not inst then return nil end
	opts = opts or {}
	local stroke = inst:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	stroke.Color = opts.strokeColor or THEME.strokeSubtle
	stroke.Thickness = opts.strokeThickness or 1
	stroke.Transparency = opts.strokeTransparency or 0.35
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = inst

	if opts.topHighlight and (inst:IsA("TextButton") or inst:IsA("ImageButton") or inst:IsA("Frame")) then
		local topLine = inst:FindFirstChild("TopHighlight") or Instance.new("Frame")
		topLine.Name = "TopHighlight"; topLine.Size = UDim2.new(1, -6, 0, 1); topLine.Position = UDim2.new(0, 3, 0, 1)
		topLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255); topLine.BackgroundTransparency = opts.topAlpha or 0.86
		topLine.BorderSizePixel = 0; topLine.ZIndex = (inst.ZIndex or 10) + 1; topLine.Parent = inst
	end

	local uiScale = nil
	if opts.scaleOnPress and (inst:IsA("TextButton") or inst:IsA("ImageButton")) then
		uiScale = inst:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
		uiScale.Scale = 1; uiScale.Parent = inst
	end

	if inst:IsA("TextButton") or inst:IsA("ImageButton") then
		inst.AutoButtonColor = false
		inst:SetAttribute("BaseColor", inst.BackgroundColor3)
		inst:SetAttribute("StrokeActive", false)
		local twFast = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local twSmooth = TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		table.insert(M.conn, inst.InputBegan:Connect(function(inp)
			if S.closed or not inst.Active then return end
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				local curBase = inst:GetAttribute("BaseColor") or inst.BackgroundColor3
				pcall(function() TweenService:Create(inst, twFast, { BackgroundColor3 = curBase:Lerp(Color3.fromRGB(0, 0, 0), 0.22) }):Play() end)
				if uiScale then pcall(function() TweenService:Create(uiScale, twFast, { Scale = 0.965 }):Play() end) end
			end
		end))
		table.insert(M.conn, inst.InputEnded:Connect(function(inp)
			if S.closed then return end
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				local curBase = inst:GetAttribute("BaseColor") or inst.BackgroundColor3
				pcall(function() TweenService:Create(inst, twSmooth, { BackgroundColor3 = curBase }):Play() end)
				if uiScale then pcall(function() TweenService:Create(uiScale, twSmooth, { Scale = 1 }):Play() end) end
			end
		end))
	end
	return stroke
end

local function setBtnState(btn, col, activeStrokeCol)
	if not btn or not btn.Parent then return end
	btn:SetAttribute("BaseColor", col)
	pcall(function() TweenService:Create(btn, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = col }):Play() end)
	local stroke = btn:FindFirstChildOfClass("UIStroke")
	if stroke then
		if activeStrokeCol then
			btn:SetAttribute("StrokeActive", true)
			pcall(function() TweenService:Create(stroke, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Color = activeStrokeCol, Transparency = 0.12 }):Play() end)
		else
			btn:SetAttribute("StrokeActive", false)
			pcall(function() TweenService:Create(stroke, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Color = THEME.strokeSubtle, Transparency = 0.42 }):Play() end)
		end
	end
end

local function onClick(btn, fn)
	if not btn then return end
	btn.Active = true
	local busy = false
	table.insert(M.conn, btn.Activated:Connect(function()
		if busy then return end; busy = true; pcall(fn); task.delay(0.08, function() busy = false end)
	end))
end

local function makeSwitchRow(parent, yPos, labelTxt, zIdx, onToggle)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, C.swRowH); row.Position = UDim2.new(0, 0, 0, yPos)
	row.BackgroundColor3 = THEME.bgSubPanel; row.BorderSizePixel = 0; row.ZIndex = zIdx; row.Parent = parent
	corner(row, 5); styleSurface(row, { strokeTransparency = 0.52 })

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -48, 1, 0); lbl.Position = UDim2.new(0, 8, 0, 0)
	lbl.BackgroundTransparency = 1; lbl.TextColor3 = THEME.textPrimary; lbl.Text = labelTxt
	lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Font = Enum.Font.SourceSansBold; lbl.TextSize = C.txtSz
	lbl.ZIndex = zIdx + 1; lbl.Parent = row

	local track = Instance.new("TextButton")
	track.Size = UDim2.fromOffset(34, 16); track.Position = UDim2.new(1, -40, 0.5, -8)
	track.BackgroundColor3 = THEME.swOffTrack; track.Text = ""; track.BorderSizePixel = 0
	track.ZIndex = zIdx + 1; track.Parent = row
	corner(track, 8)
	local tStroke = styleSurface(track, { strokeColor = THEME.strokeSubtle, strokeTransparency = 0.35 })

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(12, 12); knob.Position = UDim2.fromOffset(2, 2)
	knob.BackgroundColor3 = THEME.swKnob; knob.BorderSizePixel = 0; knob.ZIndex = zIdx + 2; knob.Parent = track
	corner(knob, 6)

	local hitBtn = Instance.new("TextButton")
	hitBtn.Size = UDim2.new(1, 0, 1, 0); hitBtn.BackgroundTransparency = 1; hitBtn.Text = ""
	hitBtn.ZIndex = zIdx + 3; hitBtn.Parent = row

	local swObj = {
		row = row, label = lbl, track = track, knob = knob, stroke = tStroke,
		setState = function(on)
			local active = (on == true)
			pcall(function()
				TweenService:Create(track, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					BackgroundColor3 = active and THEME.swOnTrack or THEME.swOffTrack
				}):Play()
				TweenService:Create(knob, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = active and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)
				}):Play()
				if tStroke then
					tStroke.Color = active and THEME.strokeActive or THEME.strokeSubtle
					tStroke.Transparency = active and 0.15 or 0.45
				end
			end)
		end,
	}
	onClick(hitBtn, function() if not S.closed and onToggle then onToggle() end end)
	onClick(track, function() if not S.closed and onToggle then onToggle() end end)
	table.insert(M.switches, swObj)
	return swObj
end

local function makeActionBtn(parent, pos, size, txt, bgCol, zIdx, txtSz)
	local b = Instance.new("TextButton")
	b.Position = pos; b.Size = size; b.BackgroundColor3 = bgCol or THEME.btnIdle
	b.TextColor3 = THEME.textPrimary; b.Text = txt or ""; b.Font = Enum.Font.SourceSansBold
	b.TextSize = txtSz or C.txtSz; b.ZIndex = zIdx; b.Parent = parent
	corner(b, 4); styleSurface(b, { strokeTransparency = 0.4, topHighlight = true, topAlpha = 0.84, scaleOnPress = true })
	return b
end

local function makeHeightBar(parent, yPos, zIdx)
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, 0, 0, C.btnH); bar.Position = UDim2.new(0, 0, 0, yPos)
	bar.BackgroundTransparency = 1; bar.ZIndex = zIdx; bar.Parent = parent

	local minus = makeActionBtn(bar, UDim2.new(0, 0, 0, 0), UDim2.new(0.22, -2, 1, 0), "-", THEME.btnIdle, zIdx + 1, C.txtSz + 2)
	local valLbl = Instance.new("TextLabel")
	valLbl.Size = UDim2.new(0.56, -2, 1, 0); valLbl.Position = UDim2.new(0.22, 1, 0, 0)
	valLbl.BackgroundColor3 = THEME.bgInput; valLbl.TextColor3 = THEME.textPrimary
	valLbl.Text = "Atas: " .. tostring(C.h); valLbl.Font = Enum.Font.SourceSansBold; valLbl.TextSize = C.txtSz
	valLbl.ZIndex = zIdx + 1; valLbl.Parent = bar
	corner(valLbl, 4); styleSurface(valLbl, { strokeTransparency = 0.55 })
	local plus = makeActionBtn(bar, UDim2.new(0.78, 2, 0, 0), UDim2.new(0.22, -2, 1, 0), "+", THEME.btnIdle, zIdx + 1, C.txtSz + 2)
	return minus, valLbl, plus
end

local function getViewport()
	local cam = Workspace.CurrentCamera
	return cam and cam.ViewportSize or Vector2.new(C.refW, C.refH)
end

local function clampPanelPos(target, posPx)
	local vp, sz = getViewport(), target.AbsoluteSize
	local w, h = (sz.X > 0) and sz.X or C.panelW, (sz.Y > 0) and sz.Y or 120
	return Vector2.new(math.floor(math.clamp(posPx.X, 4, math.max(4, vp.X - w - 4))), math.floor(math.clamp(posPx.Y, 4, math.max(4, vp.Y - h - 4))))
end

local function applyPanelPos(target, posPx, kind)
	if not target or not target.Parent then return Vector2.zero end
	local clamped = clampPanelPos(target, posPx)
	target.AnchorPoint = Vector2.new(0, 0); target.Position = UDim2.fromOffset(clamped.X, clamped.Y)
	if kind == "mini" then S.miniPos = clamped elseif kind == "hist" then S.histPos = clamped end
	return clamped
end

local function makeDraggable(handle, target, ignoreSet, kind)
	if not handle or not target then return end
	handle.Active = true
	local dragging, dragInput, dragStart, startTopLeft = false, nil, Vector2.zero, Vector2.zero

	table.insert(M.conn, handle.InputBegan:Connect(function(inp)
		if S.closed or not target.Visible then return end
		if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
		if ignoreSet then
			for _, btn in ipairs(ignoreSet) do
				if btn and btn.Visible and btn.AbsoluteSize.X > 0 and btn.AbsoluteSize.Y > 0 then
					local p0, p1 = btn.AbsolutePosition, btn.AbsolutePosition + btn.AbsoluteSize
					if inp.Position.X >= p0.X and inp.Position.X <= p1.X and inp.Position.Y >= p0.Y and inp.Position.Y <= p1.Y then return end
				end
			end
		end
		dragging = true; dragInput = inp; dragStart = Vector2.new(inp.Position.X, inp.Position.Y); startTopLeft = target.AbsolutePosition
		table.insert(M.conn, inp.Changed:Connect(function()
			if inp.UserInputState == Enum.UserInputState.End and dragInput == inp then dragging = false; dragInput = nil; applyPanelPos(target, target.AbsolutePosition, kind) end
		end))
	end))
	table.insert(M.conn, UserInputService.InputChanged:Connect(function(inp)
		if not dragging or inp ~= dragInput or S.closed then return end
		if inp.UserInputType ~= Enum.UserInputType.MouseMovement and inp.UserInputType ~= Enum.UserInputType.Touch then return end
		applyPanelPos(target, startTopLeft + (Vector2.new(inp.Position.X, inp.Position.Y) - dragStart), kind)
	end))
	table.insert(M.conn, UserInputService.InputEnded:Connect(function(inp)
		if inp == dragInput then dragging = false; dragInput = nil; applyPanelPos(target, target.AbsolutePosition, kind) end
	end))
end

local function isDurga(m)
	if not m or not m.Parent or isExcluded(m, nil) then return false end
	if m:GetAttribute("DungeonFinalBoss") == true or m:GetAttribute("BathariDurga") == true then return true end
	local n = m.Name:lower()
	if n == "bathari durga" or string.find(n, "bathari", 1, true) or string.find(n, "durga", 1, true) then
		local mf = Workspace:FindFirstChild("Musuh")
		return (not mf) or m:IsDescendantOf(mf)
	end
	return false
end

local function isKumbakarnaBoss(model)
	if not model or not model.Parent or isExcluded(model, nil) then return false end
	return tostring(model:GetAttribute("Jenis") or ""):lower() == "kumbakarna" or string.find(model.Name:lower(), "kumbakarna", 1, true) ~= nil
end

local function getActiveDurga()
	local mf = Workspace:FindFirstChild("Musuh")
	if mf then
		for _, ch in ipairs(mf:GetChildren()) do
			if isDurga(ch) then
				local h = ch:FindFirstChildOfClass("Humanoid") or ch:FindFirstChildWhichIsA("Humanoid", true)
				if h and h.Health > 0 then S.lastDurgaModel = ch; return ch, h end
			end
		end
	end
	for _, e in ipairs(M.enemyCache) do
		if e.isDurga and e.model and e.model.Parent and e.hum and e.hum.Health > 0 then S.lastDurgaModel = e.model; return e.model, e.hum end
	end
	return nil, nil
end

local function clearPostRewardLock()
	S.durgaDefeated = false; S.holdUntilSpawn = false; S.rewardHoldActive = false; S.durgaHoldEnd = 0
	S.soloWaitingChest = false; S.chestClaimed = false; S.pendingReward = nil; S.pendingRewardObj = nil
end

local function isWaitingDungeonReset() return S.holdUntilSpawn == true or S.rewardHoldActive == true or S.soloWaitingChest == true end

local function getDurgaHoldLeft()
	if not isWaitingDungeonReset() and not S.durgaDefeated then return 0 end
	local now = os.clock()
	if (S.durgaHoldEnd or 0) <= now then S.durgaHoldEnd = now + (C.durgaHoldDur or 76.0) end
	return math.max(0, (S.durgaHoldEnd or now) - now)
end

local function isPostRewardLocked()
	if not isWaitingDungeonReset() then return false end
	local now = os.clock()
	if (S.durgaHoldEnd or 0) <= now then clearPostRewardLock(); return false end
	return now < (S.durgaHoldEnd or 0)
end

local function startDurgaResetCountdown(hrp, msg)
	if S.closed then return false end
	local now = os.clock()
	if not S.holdUntilSpawn or not S.rewardHoldActive or (S.durgaHoldEnd or 0) <= now then S.durgaHoldEnd = now + (C.durgaHoldDur or 76.0) end
	S.durgaDefeated = true; S.holdUntilSpawn = true; S.rewardHoldActive = true; S.soloWaitingChest = false
	S.activeModel = nil; S.activePart = nil; S.wp.clearedAt = nil; S.wp.delayUntil = 0; S.wp.delayReason = ""; S.wp.armedLast = false; S.wp.lastEnemyModel = nil; S.wp.lastEnemyHum = nil
	S.hwp.clearedAt = nil; S.hwp.delayUntil = 0; S.hwp.delayReason = ""; S.hwp.armedLast = false; S.hwp.lastEnemyModel = nil; S.hwp.lastEnemyHum = nil
	if hrp and hrp.Parent then hrp.Anchored = false end
	setStatus(msg or string.format("Tunggu reset dungeon ~%.1fs -> Auto TP Spawn (No WP)", getDurgaHoldLeft()))
	return true
end

local function triggerDurgaDefeatedFlow(hrp, _)
	if S.closed then return false end
	S.durgaDefeated = true; S.wp.armedLast = false; S.wp.lastEnemyModel = nil; S.wp.lastEnemyHum = nil; S.wp.delayUntil = 0; S.wp.delayReason = ""; S.wp.clearedAt = nil
	if S.chestClaimed then return startDurgaResetCountdown(hrp, string.format("Hadiah diterima -> Tunggu reset ~%.1fs ke spawn (No WP)", C.durgaHoldDur)) end
	if isSoloDungeon() then
		S.soloWaitingChest = true; S.holdUntilSpawn = false; S.rewardHoldActive = false
		if (S.durgaHoldEnd or 0) <= os.clock() then S.durgaHoldEnd = os.clock() + (C.durgaHoldDur or 76.0) end
		S.activeModel = nil; S.activePart = nil
		if hrp and hrp.Parent then hrp.Anchored = false end
		setStatus("Bathari Durga kalah (Solo) -> Tunggu hadiah chest (No WP)")
		return true
	else
		S.soloWaitingChest = false
		if canAttackPvp() then
			S.holdUntilSpawn = false; S.rewardHoldActive = false
			setStatus("Bathari Durga kalah (Group/Duo) -> PVP dulu sebelum reset ~76s")
			return false
		else
			return startDurgaResetCountdown(hrp, string.format("Bathari Durga kalah -> Tunggu reset ~%.1fs ke spawn (No WP)", C.durgaHoldDur))
		end
	end
end

local function isDurgaDefeatedCtx(hrp, model, remGui)
	if isModeHutan() then return false end
	if isModeHijau() and not canAttackHijau() then return false end
	if getActiveDurga() then return false end
	if not (isDurga(model) or isDurga(S.lastDurgaModel)) then return false end
	if S.durgaDefeated or S.chestClaimed or isWaitingDungeonReset() then return true end
	if isModeHijau() and hrp and hrp.Parent and (hrp.Position - C.durgaPeakPos).Magnitude <= (C.durgaPeakRadius or 140) and (remGui == 0 or S.wp.armedLast) then return true end
	return false
end

local function fmtHMS(sec)
	local t = math.max(0, math.floor(tonumber(sec) or 0))
	return string.format("%02d:%02d:%02d", math.floor(t / 3600), math.floor((t % 3600) / 60), t % 60)
end

local function getPlayerCount()
	local cur, maxP = getPlayerCountNum(), tonumber(Players.MaxPlayers)
	return (maxP and maxP > 0) and string.format("%d/%d", cur, maxP) or tostring(cur)
end

local function parseRemGuiText(plain)
	if not plain or plain == "" then return nil end
	local n = string.match(plain, "(%d+)%s*musuh%s*tersisa") or string.match(plain, "sisa%s*musuh%s*[:%-]?%s*(%d+)")
		or string.match(plain, "musuh%s*tersisa%s*[:%-]?%s*(%d+)") or string.match(plain, "sisa%s*[:%-]?%s*(%d+)") or string.match(plain, "musuh%s*[:%-]?%s*(%d+)")
	if n then return tonumber(n) end
	if string.find(plain, "musuh", 1, true) and (string.find(plain, "habis", 1, true) or string.find(plain, "selesai", 1, true) or string.find(plain, "bersih", 1, true)) then return 0 end
	return nil
end

local function getRemEnemiesGui()
	if not playerGui then return nil end
	if S.perf.cachedRemLbl and S.perf.cachedRemLbl.Parent then
		local v = parseRemGuiText(tostring(S.perf.cachedRemLbl.Text or ""):gsub("<[^>]+>", ""):lower():gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", ""))
		if v ~= nil then return v end
	end
	local now = os.clock()
	if (now - S.perf.lastGuiScan) < 0.45 then return nil end
	S.perf.lastGuiScan = now
	local function scan(root)
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("TextLabel") or d:IsA("TextButton") then
				local v = parseRemGuiText(tostring(d.Text or ""):gsub("<[^>]+>", ""):lower():gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", ""))
				if v ~= nil then S.perf.cachedRemLbl = d; return v end
			end
		end
		return nil
	end
	local ig = playerGui:FindFirstChild("InfoDungeon")
	return (ig and scan(ig)) or scan(playerGui)
end

local function logTpDelay(tag, left, reason)
	if S.closed then return end
	local now = os.clock()
	local wpList = isModeHutan() and C.hutanWaypoints or C.waypoints
	local wpIdx = isModeHutan() and S.hwp.index or S.wp.index
	local sig = string.format("%s|%d|%.1f|%s", tostring(tag), wpIdx, tonumber(left) or 0, tostring(reason or ""))
	if sig == S.logDelaySig and (now - S.logDelayClock) < 1.0 then return end
	S.logDelaySig = sig; S.logDelayClock = now
	pcall(function() print(string.format("[BUTO][TP-DELAY][%s] Titik:%d/%d | Sisa:%.1fs | %s", tostring(tag), wpIdx, #wpList, math.max(0, tonumber(left) or 0), tostring(reason or ""))) end)
end

local function startTpDelay(dur, reason)
	if isWaitingDungeonReset() or S.durgaDefeated or S.chestClaimed or S.srigala.model ~= nil or S.srigala.resumeIndex ~= nil then return end
	local st = isModeHutan() and S.hwp or S.wp
	st.delayUntil = os.clock() + math.max(1, tonumber(dur) or C.tpDelayDur)
	st.delayReason = tostring(reason or "Musuh terakhir kalah")
	st.armedLast = false; st.lastEnemyModel = nil; st.lastEnemyHum = nil
	logTpDelay("START", math.max(1, tonumber(dur) or C.tpDelayDur), st.delayReason)
end

local function getTpDelayLeft()
	if isWaitingDungeonReset() or S.durgaDefeated or S.chestClaimed or S.srigala.model ~= nil or S.srigala.resumeIndex ~= nil then
		S.wp.delayUntil = 0; S.wp.delayReason = ""; S.hwp.delayUntil = 0; S.hwp.delayReason = ""; return 0, ""
	end
	local st = isModeHutan() and S.hwp or S.wp
	local left = (st.delayUntil or 0) - os.clock()
	if left > 0 then return left, st.delayReason end
	if st.delayUntil > 0 then st.delayUntil = 0; st.delayReason = ""; logTpDelay("DONE", 0, "Jeda teleport selesai") end
	return 0, ""
end

local function trackLastEnemy(remGui, curModel, curHum)
	if isModeHutan() and isPrabuSalya(curModel) then return end
	if isModeHijau() and not canAttackHijau() then S.wp.armedLast = false; S.wp.lastEnemyModel = nil; S.wp.lastEnemyHum = nil; return end
	if isWaitingDungeonReset() or S.durgaDefeated or S.chestClaimed then return end
	local st = isModeHutan() and S.hwp or S.wp
	if isDurga(curModel) and curModel and curModel.Parent then S.lastDurgaModel = curModel end
	if remGui == 1 or (not isModeHutan() and isDurga(curModel)) then
		st.armedLast = true
		if curModel and curModel.Parent then
			st.lastEnemyModel = curModel
			st.lastEnemyHum = curHum or (curModel:FindFirstChildOfClass("Humanoid") or curModel:FindFirstChildWhichIsA("Humanoid", true))
		end
		return
	end
	if not st.armedLast then return end
	local tm, th, defeated = st.lastEnemyModel, st.lastEnemyHum, false
	if tm then
		if not tm.Parent then defeated = true
		else
			local h = (th and th.Parent) and th or (tm:FindFirstChildOfClass("Humanoid") or tm:FindFirstChildWhichIsA("Humanoid", true))
			if not h or h.Health <= 0 then defeated = true end
		end
	elseif remGui == nil or remGui ~= 1 then defeated = true end
	if defeated then
		st.armedLast = false; st.lastEnemyModel = nil; st.lastEnemyHum = nil
		local _, hrp = getChar()
		if isDurgaDefeatedCtx(hrp, tm, remGui) then triggerDurgaDefeatedFlow(hrp, "Bathari Durga kalah"); return end
		startTpDelay(C.tpDelayDur, "Musuh terakhir kalah (GUI:" .. tostring(remGui) .. ")")
	elseif remGui ~= nil and remGui > 1 then
		st.armedLast = false; st.lastEnemyModel = nil; st.lastEnemyHum = nil
	end
end

local function tapPos(pos, allowBottom)
	if S.closed or not VIM then return end
	local cam = Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(C.refW, C.refH)
	local sx, sy = (vp.X > 0) and (vp.X / C.refW) or 1, (vp.Y > 0) and (vp.Y / C.refH) or 1
	local maxY = allowBottom and math.max(120, vp.Y - 4) or math.max(120, math.min(vp.Y * 0.85, vp.Y - 30))
	local tp = Vector2.new(math.clamp(pos.X * sx, 10, math.max(80, vp.X - 10)), math.clamp(pos.Y * sy, 20, maxY))
	pcall(function() VIM:SendMouseButtonEvent(tp.X, tp.Y, 0, true, game, 1); VIM:SendMouseButtonEvent(tp.X, tp.Y, 0, false, game, 1) end)
end

local function pressKey(kc)
	if not kc or not VIM then return false end
	pcall(function() VIM:SendKeyEvent(true, kc, false, game) end)
	task.delay(0.05, function() if VIM then pcall(function() VIM:SendKeyEvent(false, kc, false, game) end) end end)
	return true
end

local function tpPos(hrp, pos, allowAfterDurga)
	if S.closed or not hrp or not hrp.Parent or typeof(pos) ~= "Vector3" or getRespawnWaitLeft() > 0 then return end
	if isPostRewardLocked() and not allowAfterDurga then return end
	if (isWaitingDungeonReset() or S.durgaDefeated) and not allowAfterDurga then return end
	local hOff = tonumber(C.h) or 9
	hrp.Anchored = false; hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.lookAt(pos + Vector3.new(0, hOff, 0), pos)
	hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
end

local function triggerAttack(tool)
	if tool then pcall(function() tool:Activate() end) end
	tapPos(C.kerisPos, true)
end

local function sendAntiAfkPing()
	if S.closed or not C.antiAfkEnabled then return end
	S.lastAntiAfk = os.clock()
	pcall(function()
		local vu = rawget(_G, "VirtualUser") or (typeof(getgenv) == "function" and getgenv().VirtualUser)
		if vu and vu.CaptureController and vu.ClickButton2 then vu:CaptureController(); vu:ClickButton2(Vector2.zero) end
	end)
	tapPos(C.kerisPos, true)
end

local function initAntiAfk()
	for _, c in ipairs(M.afkConn) do pcall(function() c:Disconnect() end) end
	table.clear(M.afkConn)
	table.insert(M.afkConn, player.Idled:Connect(function() if not S.closed and C.antiAfkEnabled then sendAntiAfkPing() end end))
	task.spawn(function()
		while not S.closed do
			if C.antiAfkEnabled and (os.clock() - (S.lastAntiAfk or 0)) >= (tonumber(C.antiAfkInterval) or 55) then sendAntiAfkPing() end
			task.wait(5)
		end
	end)
end

local function mountGui(sg)
	local gh = (typeof(gethui) == "function") and gethui() or nil
	for _, parent in ipairs({ playerGui, gh, game:GetService("CoreGui") }) do
		if parent then
			local ok = false
			pcall(function()
				local old = parent:FindFirstChild("ButoAuto")
				if old then old:Destroy() end
				sg.Parent = parent; ok = (sg.Parent == parent)
			end)
			if ok then return true end
		end
	end
	return false
end

UI.gui = Instance.new("ScreenGui")
UI.gui.Name = "ButoAuto"; UI.gui.ResetOnSpawn = false; UI.gui.IgnoreGuiInset = true
UI.gui.DisplayOrder = 2147483647; UI.gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; UI.gui.Enabled = true
if not mountGui(UI.gui) then return end

UI.frame = Instance.new("Frame")
UI.frame.Size = UDim2.fromOffset(C.panelW, C.panelH); UI.frame.AnchorPoint = Vector2.new(0.5, 0.5); UI.frame.Position = UDim2.new(0.5, 0, 0.5, 0)
UI.frame.BackgroundColor3 = THEME.bgMain; UI.frame.BorderSizePixel = 0; UI.frame.Active = true; UI.frame.ZIndex = 10; UI.frame.Parent = UI.gui
corner(UI.frame, 8); styleSurface(UI.frame, { strokeColor = THEME.strokeSubtle, strokeTransparency = 0.22, topHighlight = true, topAlpha = 0.88 })

UI.titleBar = Instance.new("Frame")
UI.titleBar.Size = UDim2.new(1, 0, 0, C.titleH); UI.titleBar.BackgroundColor3 = THEME.bgTitle; UI.titleBar.BorderSizePixel = 0; UI.titleBar.ZIndex = 11; UI.titleBar.Parent = UI.frame
corner(UI.titleBar, 8); styleSurface(UI.titleBar, { strokeColor = THEME.strokeSubtle, strokeTransparency = 0.65, topHighlight = true, topAlpha = 0.84 })

local titleAccent = Instance.new("Frame")
titleAccent.Size = UDim2.fromOffset(3, 12); titleAccent.Position = UDim2.new(0, 7, 0.5, -6)
titleAccent.BackgroundColor3 = THEME.strokeAccent; titleAccent.BorderSizePixel = 0; titleAccent.ZIndex = 12; titleAccent.Parent = UI.titleBar; corner(titleAccent, 2)

UI.title = Instance.new("TextLabel")
UI.title.Size = UDim2.new(1, -64, 1, 0); UI.title.Position = UDim2.new(0, 14, 0, 0); UI.title.BackgroundTransparency = 1
UI.title.TextColor3 = THEME.textPrimary; UI.title.Text = "Buto Menu · 960x540"; UI.title.TextXAlignment = Enum.TextXAlignment.Left
UI.title.Font = Enum.Font.SourceSansBold; UI.title.TextSize = C.txtSz + 1; UI.title.ZIndex = 12; UI.title.Parent = UI.titleBar

UI.miniBtn = makeActionBtn(UI.titleBar, UDim2.new(1, -42, 0, 3), UDim2.fromOffset(18, C.titleH - 6), "-", THEME.btnIdle, 12)
UI.closeBtn = makeActionBtn(UI.titleBar, UDim2.new(1, -21, 0, 3), UDim2.fromOffset(18, C.titleH - 6), "X", THEME.btnOff, 12)

UI.restoreBtn = makeActionBtn(UI.gui, UDim2.new(0.5, 0, 0, 8), UDim2.fromOffset(86, 28), "Buto Menu", THEME.bgTitle, 50)
UI.restoreBtn.AnchorPoint = Vector2.new(0.5, 0); UI.restoreBtn.Visible = false

UI.sidebar = Instance.new("Frame")
UI.sidebar.Size = UDim2.new(0, C.sidebarW, 1, -(C.titleH + 8)); UI.sidebar.Position = UDim2.new(0, 4, 0, C.titleH + 4)
UI.sidebar.BackgroundColor3 = THEME.bgSidebar; UI.sidebar.BorderSizePixel = 0; UI.sidebar.ZIndex = 11; UI.sidebar.Parent = UI.frame
corner(UI.sidebar, 6); styleSurface(UI.sidebar, { strokeColor = THEME.strokeSubtle, strokeTransparency = 0.52 })

local sideLay = Instance.new("UIListLayout")
sideLay.Padding = UDim.new(0, 4); sideLay.SortOrder = Enum.SortOrder.LayoutOrder; sideLay.Parent = UI.sidebar
pad(UI.sidebar, 4, 4)

local function makeSideTab(txt, order)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 28); b.LayoutOrder = order; b.BackgroundColor3 = THEME.btnIdle
	b.TextColor3 = THEME.textPrimary; b.Text = txt; b.Font = Enum.Font.SourceSansBold; b.TextSize = C.txtSz
	b.ZIndex = 12; b.Parent = UI.sidebar
	corner(b, 5); styleSurface(b, { strokeTransparency = 0.42, topHighlight = true, topAlpha = 0.84, scaleOnPress = true })
	return b
end
UI.tabHijau = makeSideTab("Hijau", 1)
UI.tabTengah = makeSideTab("Tengah", 2)
UI.tabHutan = makeSideTab("Hutan", 3)
UI.tabTools = makeSideTab("Tools", 4)

UI.contentArea = Instance.new("Frame")
UI.contentArea.Size = UDim2.new(1, -(C.sidebarW + 12), 1, -(C.titleH + 8))
UI.contentArea.Position = UDim2.new(0, C.sidebarW + 8, 0, C.titleH + 4)
UI.contentArea.BackgroundColor3 = THEME.bgCard; UI.contentArea.BorderSizePixel = 0; UI.contentArea.ZIndex = 11; UI.contentArea.Parent = UI.frame
corner(UI.contentArea, 6); styleSurface(UI.contentArea, { strokeColor = THEME.strokeSubtle, strokeTransparency = 0.45, topHighlight = true, topAlpha = 0.9 })

local function makePage(accCol)
	local sf = Instance.new("ScrollingFrame")
	sf.Size = UDim2.new(1, -8, 1, -8); sf.Position = UDim2.new(0, 4, 0, 4)
	sf.BackgroundTransparency = 1; sf.BorderSizePixel = 0; sf.ScrollBarThickness = 3
	sf.ScrollBarImageColor3 = THEME.strokeAccent; sf.Visible = false; sf.ZIndex = 12; sf.Parent = UI.contentArea

	local banner = Instance.new("Frame")
	banner.Size = UDim2.new(1, 0, 0, 20); banner.BackgroundColor3 = THEME.bgSubPanel; banner.BorderSizePixel = 0
	banner.ZIndex = 13; banner.Parent = sf; corner(banner, 4); styleSurface(banner, { strokeColor = accCol, strokeTransparency = 0.35 })

	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromOffset(3, 12); bar.Position = UDim2.new(0, 5, 0.5, -6)
	bar.BackgroundColor3 = accCol; bar.BorderSizePixel = 0; bar.ZIndex = 14; bar.Parent = banner; corner(bar, 2)

	local bLbl = Instance.new("TextLabel")
	bLbl.Size = UDim2.new(1, -14, 1, 0); bLbl.Position = UDim2.new(0, 12, 0, 0); bLbl.BackgroundTransparency = 1
	bLbl.TextColor3 = accCol; bLbl.TextXAlignment = Enum.TextXAlignment.Left; bLbl.Font = Enum.Font.SourceSansBold
	bLbl.TextSize = C.txtSz; bLbl.ZIndex = 14; bLbl.Parent = banner
	return sf, bLbl
end

-- Page 1: Hijau
UI.pageHijau, UI.bannerHijau = makePage(Color3.fromRGB(134, 222, 168))
UI.bannerHijau.Text = "HIJAU · Waypoint + Srigala + PVP"
UI.swFarmHijau = makeSwitchRow(UI.pageHijau, 24, "Auto Farm", 13, function() F.toggleFarm() end)
UI.swPvpHijau = makeSwitchRow(UI.pageHijau, 52, "PVP Attack", 13, function() F.togglePvp() end)
UI.swAtkHijau = makeSwitchRow(UI.pageHijau, 80, "Atk Musuh WP", 13, function() F.toggleHijauAtk() end)
UI.hMinusHijau, UI.hLabelHijau, UI.hPlusHijau = makeHeightBar(UI.pageHijau, 108, 13)
UI.infoHijau = Instance.new("TextLabel")
UI.infoHijau.Size = UDim2.new(1, 0, 0, 52); UI.infoHijau.Position = UDim2.new(0, 0, 0, 134)
UI.infoHijau.BackgroundColor3 = THEME.bgSubPanel; UI.infoHijau.TextColor3 = THEME.textMuted
UI.infoHijau.TextXAlignment = Enum.TextXAlignment.Left; UI.infoHijau.TextYAlignment = Enum.TextYAlignment.Top
UI.infoHijau.TextWrapped = true; UI.infoHijau.Font = Enum.Font.SourceSans; UI.infoHijau.TextSize = C.txtSz
UI.infoHijau.ZIndex = 13; UI.infoHijau.Parent = UI.pageHijau; corner(UI.infoHijau, 4); pad(UI.infoHijau, 6, 4)

-- Page 2: Tengah
UI.pageTengah, UI.bannerTengah = makePage(Color3.fromRGB(138, 186, 255))
UI.bannerTengah.Text = "TENGAH · Boss & PVP"
UI.swFarmTengah = makeSwitchRow(UI.pageTengah, 24, "Auto Farm", 13, function() F.toggleFarm() end)
UI.swPvpTengah = makeSwitchRow(UI.pageTengah, 52, "PVP Attack", 13, function() F.togglePvp() end)
UI.hMinusTengah, UI.hLabelTengah, UI.hPlusTengah = makeHeightBar(UI.pageTengah, 80, 13)
UI.infoTengah = Instance.new("TextLabel")
UI.infoTengah.Size = UDim2.new(1, 0, 0, 80); UI.infoTengah.Position = UDim2.new(0, 0, 0, 106)
UI.infoTengah.BackgroundColor3 = THEME.bgSubPanel; UI.infoTengah.TextColor3 = THEME.textMuted
UI.infoTengah.TextXAlignment = Enum.TextXAlignment.Left; UI.infoTengah.TextYAlignment = Enum.TextYAlignment.Top
UI.infoTengah.TextWrapped = true; UI.infoTengah.Font = Enum.Font.SourceSans; UI.infoTengah.TextSize = C.txtSz
UI.infoTengah.ZIndex = 13; UI.infoTengah.Parent = UI.pageTengah; corner(UI.infoTengah, 4); pad(UI.infoTengah, 6, 4)

-- Page 3: Hutan (Waypoint Hutan + Skip Salya + TP Hutan + Arena Sima)
UI.pageHutan, UI.bannerHutan = makePage(Color3.fromRGB(255, 182, 118))
UI.bannerHutan.Text = "HUTAN · WP + Skip Salya & Sima"
UI.swFarmHutan = makeSwitchRow(UI.pageHutan, 24, "Auto Farm", 13, function() F.toggleFarm() end)
UI.hMinusHutan, UI.hLabelHutan, UI.hPlusHutan = makeHeightBar(UI.pageHutan, 52, 13)
UI.teleHutanBtn = makeActionBtn(UI.pageHutan, UDim2.new(0, 0, 0, 78), UDim2.new(0.5, -2, 0, C.btnH), "TP Dungeon Hutan", THEME.btnOn, 13)
UI.teleSimaBtn = makeActionBtn(UI.pageHutan, UDim2.new(0.5, 2, 0, 78), UDim2.new(0.5, -2, 0, C.btnH), "TP ke Arena Sima", THEME.btnAmber, 13)
UI.infoHutan = Instance.new("TextLabel")
UI.infoHutan.Size = UDim2.new(1, 0, 0, 82); UI.infoHutan.Position = UDim2.new(0, 0, 0, 104)
UI.infoHutan.BackgroundColor3 = THEME.bgSubPanel; UI.infoHutan.TextColor3 = THEME.textMuted
UI.infoHutan.TextXAlignment = Enum.TextXAlignment.Left; UI.infoHutan.TextYAlignment = Enum.TextYAlignment.Top
UI.infoHutan.TextWrapped = true; UI.infoHutan.Font = Enum.Font.SourceSans; UI.infoHutan.TextSize = C.txtSz
UI.infoHutan.ZIndex = 13; UI.infoHutan.Parent = UI.pageHutan; corner(UI.infoHutan, 4); pad(UI.infoHutan, 6, 4)

-- Page 4: Tools (FPS Boost & Fitur + Config + Status)
UI.pageTools, UI.bannerTools = makePage(Color3.fromRGB(238, 198, 122))
UI.bannerTools.Text = "TOOLS · Fitur, Config & Status"
UI.swFps = makeSwitchRow(UI.pageTools, 24, "FPS Boost", 13, function() F.applyFps(not S.fpsEnabled); setStatus(S.fpsEnabled and "FPS Boost: ON" or "FPS Boost: OFF") end)
UI.swDodge = makeSwitchRow(UI.pageTools, 52, "Auto Dodge", 13, function() C.autoDodge = not C.autoDodge; F.syncAllUI(); setStatus(C.autoDodge and "Auto Dodge: ON" or "Auto Dodge: OFF") end)
UI.swUlt = makeSwitchRow(UI.pageTools, 80, "Auto Ult", 13, function() C.autoUlt = not C.autoUlt; F.syncAllUI(); setStatus(C.autoUlt and "Auto Ult: ON" or "Auto Ult: OFF") end)
UI.swHb = makeSwitchRow(UI.pageTools, 108, "Expand HB", 13, function()
	C.expandHb = not C.expandHb
	if not C.expandHb then F.clearHb() elseif S.activeModel then F.expandHb(S.activeModel) end
	F.syncAllUI(); setStatus(C.expandHb and "Expand Hitbox: ON" or "Expand Hitbox: OFF")
end)
UI.swAfk = makeSwitchRow(UI.pageTools, 136, "Anti-AFK", 13, function()
	C.antiAfkEnabled = not C.antiAfkEnabled; F.syncAllUI()
	if C.antiAfkEnabled then sendAntiAfkPing() end
	setStatus(C.antiAfkEnabled and "Anti-AFK: ON" or "Anti-AFK: OFF")
end)
UI.resetUiBtn = makeActionBtn(UI.pageTools, UDim2.new(0, 0, 0, 164), UDim2.new(1, 0, 0, 20), "Reset Posisi UI", THEME.btnPurple, 13)

local cfgHdr = Instance.new("TextLabel")
cfgHdr.Size = UDim2.new(1, 0, 0, 15); cfgHdr.Position = UDim2.new(0, 0, 0, 190); cfgHdr.BackgroundTransparency = 1
cfgHdr.TextColor3 = Color3.fromRGB(130, 220, 175); cfgHdr.Text = "Config"; cfgHdr.TextXAlignment = Enum.TextXAlignment.Left
cfgHdr.Font = Enum.Font.SourceSansBold; cfgHdr.TextSize = C.txtSz; cfgHdr.ZIndex = 13; cfgHdr.Parent = UI.pageTools

UI.cfgBox = Instance.new("TextBox")
UI.cfgBox.Size = UDim2.new(1, 0, 0, 19); UI.cfgBox.Position = UDim2.new(0, 0, 0, 206)
UI.cfgBox.BackgroundColor3 = THEME.bgInput; UI.cfgBox.TextColor3 = THEME.textPrimary; UI.cfgBox.Text = "Default"
UI.cfgBox.ClearTextOnFocus = false; UI.cfgBox.Font = Enum.Font.SourceSans; UI.cfgBox.TextSize = C.txtSz
UI.cfgBox.ZIndex = 13; UI.cfgBox.Parent = UI.pageTools; corner(UI.cfgBox, 4); styleSurface(UI.cfgBox, { strokeTransparency = 0.5 })

UI.saveCfg = makeActionBtn(UI.pageTools, UDim2.new(0, 0, 0, 229), UDim2.new(0.34, -2, 0, 19), "Save", THEME.btnOn, 13)
UI.editCfg = makeActionBtn(UI.pageTools, UDim2.new(0.34, 1, 0, 229), UDim2.new(0.33, -2, 0, 19), "Edit", THEME.btnAmber, 13)
UI.delCfg = makeActionBtn(UI.pageTools, UDim2.new(0.67, 2, 0, 229), UDim2.new(0.33, -2, 0, 19), "Del", THEME.btnOff, 13)

UI.cfgScroll = Instance.new("ScrollingFrame")
UI.cfgScroll.Size = UDim2.new(1, 0, 0, 54); UI.cfgScroll.Position = UDim2.new(0, 0, 0, 252)
UI.cfgScroll.BackgroundColor3 = THEME.bgSubPanel; UI.cfgScroll.BorderSizePixel = 0; UI.cfgScroll.ScrollBarThickness = 2
UI.cfgScroll.ZIndex = 13; UI.cfgScroll.Parent = UI.pageTools; corner(UI.cfgScroll, 4); styleSurface(UI.cfgScroll, { strokeTransparency = 0.55 })
local cfgLay = Instance.new("UIListLayout"); cfgLay.Padding = UDim.new(0, 2); cfgLay.SortOrder = Enum.SortOrder.LayoutOrder; cfgLay.Parent = UI.cfgScroll

local stHdr = Instance.new("TextLabel")
stHdr.Size = UDim2.new(1, 0, 0, 15); stHdr.Position = UDim2.new(0, 0, 0, 312); stHdr.BackgroundTransparency = 1
stHdr.TextColor3 = Color3.fromRGB(238, 198, 122); stHdr.Text = "Status"; stHdr.TextXAlignment = Enum.TextXAlignment.Left
stHdr.Font = Enum.Font.SourceSansBold; stHdr.TextSize = C.txtSz; stHdr.ZIndex = 13; stHdr.Parent = UI.pageTools

UI.infoLbl = Instance.new("TextLabel")
UI.infoLbl.Size = UDim2.new(1, 0, 0, 88); UI.infoLbl.Position = UDim2.new(0, 0, 0, 328)
UI.infoLbl.BackgroundColor3 = THEME.bgSubPanel; UI.infoLbl.TextColor3 = THEME.textPrimary
UI.infoLbl.TextXAlignment = Enum.TextXAlignment.Left; UI.infoLbl.TextYAlignment = Enum.TextYAlignment.Top
UI.infoLbl.TextWrapped = true; UI.infoLbl.Font = Enum.Font.SourceSans; UI.infoLbl.TextSize = C.txtSz
UI.infoLbl.ZIndex = 13; UI.infoLbl.Parent = UI.pageTools; corner(UI.infoLbl, 4); pad(UI.infoLbl, 6, 4)

UI.histBtn = makeActionBtn(UI.pageTools, UDim2.new(0, 0, 0, 420), UDim2.new(1, 0, 0, 20), "History (0)", THEME.btnBlue, 13)
UI.pageTools.CanvasSize = UDim2.new(0, 0, 0, 446)

UI.miniFrame = Instance.new("Frame")
UI.miniFrame.Size = UDim2.fromOffset(220, 128); UI.miniFrame.Position = UDim2.fromOffset(C.defMiniX, C.defMiniY)
UI.miniFrame.BackgroundColor3 = THEME.bgMain; UI.miniFrame.BorderSizePixel = 0; UI.miniFrame.Visible = false; UI.miniFrame.ZIndex = 20; UI.miniFrame.Parent = UI.gui
corner(UI.miniFrame, 8); styleSurface(UI.miniFrame, { strokeColor = THEME.strokeSubtle, strokeTransparency = 0.25, topHighlight = true, topAlpha = 0.88 })
local mBar = Instance.new("Frame"); mBar.Size = UDim2.new(1, 0, 0, C.titleH); mBar.BackgroundColor3 = Color3.fromRGB(54, 48, 34); mBar.BorderSizePixel = 0; mBar.ZIndex = 21; mBar.Parent = UI.miniFrame; corner(mBar, 8)
local mTit = Instance.new("TextLabel"); mTit.Size = UDim2.new(1, -12, 1, 0); mTit.Position = UDim2.new(0, 8, 0, 0); mTit.BackgroundTransparency = 1; mTit.TextColor3 = Color3.fromRGB(246, 212, 138); mTit.Text = "Live Status"; mTit.TextXAlignment = Enum.TextXAlignment.Left; mTit.Font = Enum.Font.SourceSansBold; mTit.TextSize = C.txtSz; mTit.ZIndex = 22; mTit.Parent = mBar
UI.miniLbl = Instance.new("TextLabel"); UI.miniLbl.Size = UDim2.new(1, -12, 1, -(C.titleH + 6)); UI.miniLbl.Position = UDim2.new(0, 6, 0, C.titleH + 3); UI.miniLbl.BackgroundTransparency = 1; UI.miniLbl.TextColor3 = THEME.textPrimary; UI.miniLbl.TextXAlignment = Enum.TextXAlignment.Left; UI.miniLbl.TextYAlignment = Enum.TextYAlignment.Top; UI.miniLbl.TextWrapped = true; UI.miniLbl.Font = Enum.Font.SourceSans; UI.miniLbl.TextSize = C.txtSz; UI.miniLbl.ZIndex = 22; UI.miniLbl.Parent = UI.miniFrame

UI.histFrame = Instance.new("Frame")
UI.histFrame.Size = UDim2.fromOffset(220, 202); UI.histFrame.Position = UDim2.fromOffset(C.defHistX, C.defHistY)
UI.histFrame.BackgroundColor3 = THEME.bgMain; UI.histFrame.BorderSizePixel = 0; UI.histFrame.Visible = false; UI.histFrame.ZIndex = 20; UI.histFrame.Parent = UI.gui
corner(UI.histFrame, 8); styleSurface(UI.histFrame, { strokeColor = THEME.strokeSubtle, strokeTransparency = 0.25, topHighlight = true, topAlpha = 0.88 })
local hBar = Instance.new("Frame"); hBar.Size = UDim2.new(1, 0, 0, C.titleH); hBar.BackgroundColor3 = THEME.bgTitle; hBar.BorderSizePixel = 0; hBar.ZIndex = 21; hBar.Parent = UI.histFrame; corner(hBar, 8)
local hTit = Instance.new("TextLabel"); hTit.Size = UDim2.new(1, -28, 1, 0); hTit.Position = UDim2.new(0, 8, 0, 0); hTit.BackgroundTransparency = 1; hTit.TextColor3 = THEME.textPrimary; hTit.Text = "History Hadiah"; hTit.TextXAlignment = Enum.TextXAlignment.Left; hTit.Font = Enum.Font.SourceSansBold; hTit.TextSize = C.txtSz; hTit.ZIndex = 22; hTit.Parent = hBar
UI.histClose = makeActionBtn(hBar, UDim2.new(1, -21, 0, 3), UDim2.fromOffset(18, C.titleH - 6), "X", THEME.btnOff, 22)
UI.histScroll = Instance.new("ScrollingFrame"); UI.histScroll.Size = UDim2.new(1, -8, 1, -(C.titleH + 8)); UI.histScroll.Position = UDim2.new(0, 4, 0, C.titleH + 4); UI.histScroll.BackgroundColor3 = THEME.bgSubPanel; UI.histScroll.BorderSizePixel = 0; UI.histScroll.ScrollBarThickness = 3; UI.histScroll.ZIndex = 21; UI.histScroll.Parent = UI.histFrame; corner(UI.histScroll, 5); pad(UI.histScroll, 4, 4); styleSurface(UI.histScroll, { strokeTransparency = 0.55 })
local hLay = Instance.new("UIListLayout"); hLay.Padding = UDim.new(0, 3); hLay.SortOrder = Enum.SortOrder.LayoutOrder; hLay.Parent = UI.histScroll

makeDraggable(mBar, UI.miniFrame, nil, "mini")
makeDraggable(hBar, UI.histFrame, { UI.histClose }, "hist")

local function centerMain()
	if not S.closed and UI.frame and UI.frame.Parent then
		UI.frame.AnchorPoint = Vector2.new(0.5, 0.5); UI.frame.Position = UDim2.new(0.5, 0, 0.5, 0)
	end
end

local function syncPageHeights()
	local vp = getViewport()
	local maxPanelH = math.clamp(vp.Y - 24, 190, 340)
	UI.frame.Size = UDim2.fromOffset(C.panelW, maxPanelH)
	UI.pageHijau.CanvasSize = UDim2.new(0, 0, 0, 192)
	UI.pageTengah.CanvasSize = UDim2.new(0, 0, 0, 192)
	UI.pageHutan.CanvasSize = UDim2.new(0, 0, 0, 192)
	UI.pageTools.CanvasSize = UDim2.new(0, 0, 0, 446)
end

F.resetUiPositions = function()
	if S.closed then return end
	S.minimizedMode = false; UI.restoreBtn.Visible = false
	S.miniPos = Vector2.new(C.defMiniX, C.defMiniY); S.histPos = Vector2.new(C.defHistX, C.defHistY)
	applyPanelPos(UI.miniFrame, S.miniPos, "mini"); applyPanelPos(UI.histFrame, S.histPos, "hist")
	UI.miniFrame.Visible = false; UI.histFrame.Visible = false
	syncPageHeights(); centerMain(); UI.frame.Visible = true
end

local function selectTab(tabName)
	local t = normTab(tabName)
	S.activeTab = t
	if t == "Hijau" or t == "Tengah" or t == "Hutan" then
		local targetMode = normMode(t)
		if normMode(S.mode) ~= targetMode then
			S.mode = targetMode; S.wp.clearedAt = nil; S.hwp.clearedAt = nil; S.lastEnemyCache = 0
			S.batch.locked = false; S.batch.currentModel = nil; table.clear(S.batch.queue)
			clearHutanSalyaTarget(); clearHijauNonSrigalaTargetWhenOff()
			if isModeHutan() then clearPvpTarget() end
			local ch, hrp, hum = getChar()
			if hrp and hrp.Parent then hrp.Anchored = false end
			if ch and hum then F.equipSlot1Guarded(ch, hum) end
			if nearSpawn(hrp) and not isWaitingDungeonReset() then F.resetOnSpawn() end
			setStatus(S.running and ("Pindah ke menu: " .. targetMode) or "Status: Idle")
		end
	end
	UI.pageHijau.Visible = (t == "Hijau")
	UI.pageTengah.Visible = (t == "Tengah")
	UI.pageHutan.Visible = (t == "Hutan")
	UI.pageTools.Visible = (t == "Tools")
	if t == "Hijau" then UI.pageHijau.CanvasPosition = Vector2.zero
	elseif t == "Tengah" then UI.pageTengah.CanvasPosition = Vector2.zero
	elseif t == "Hutan" then UI.pageHutan.CanvasPosition = Vector2.zero
	elseif t == "Tools" then UI.pageTools.CanvasPosition = Vector2.zero end

	setBtnState(UI.tabHijau, (t == "Hijau") and THEME.btnOn or THEME.btnIdle, (t == "Hijau") and THEME.strokeActive or nil)
	setBtnState(UI.tabTengah, (t == "Tengah") and THEME.btnBlue or THEME.btnIdle, (t == "Tengah") and THEME.strokeAccent or nil)
	setBtnState(UI.tabHutan, (t == "Hutan") and THEME.btnAmber or THEME.btnIdle, (t == "Hutan") and THEME.strokeAccent or nil)
	setBtnState(UI.tabTools, (t == "Tools") and THEME.btnPurple or THEME.btnIdle, (t == "Tools") and THEME.strokeAccent or nil)
	if F.renderStatus then F.renderStatus() end
end

local function syncH()
	local txt = "Atas: " .. tostring(C.h)
	for _, lbl in ipairs({ UI.hLabelHijau, UI.hLabelTengah, UI.hLabelHutan }) do
		if lbl and lbl.Parent then lbl.Text = txt end
	end
end

F.syncAllUI = function()
	UI.swFarmHijau.setState(S.running); UI.swFarmTengah.setState(S.running); UI.swFarmHutan.setState(S.running)
	UI.swPvpHijau.setState(S.pvpAttack); UI.swPvpTengah.setState(S.pvpAttack)
	UI.swAtkHijau.setState(S.hijauAttack)
	UI.swFps.setState(S.fpsEnabled); UI.swDodge.setState(C.autoDodge); UI.swUlt.setState(C.autoUlt)
	UI.swHb.setState(C.expandHb); UI.swAfk.setState(C.antiAfkEnabled)
	syncH()
end

local function applySavedPanelPositions(showMini, showHist)
	if S.closed then return end
	if showMini then UI.miniFrame.Visible = true; applyPanelPos(UI.miniFrame, S.miniPos, "mini") end
	if showHist then UI.histFrame.Visible = true; applyPanelPos(UI.histFrame, S.histPos, "hist") end
end

local function tickDur()
	local now = os.clock()
	if S.running and not S.closed then if S.lastTick then S.elapsed += math.max(0, now - S.lastTick) end; S.lastTick = now
	else S.lastTick = nil end
end

F.renderStatus = function()
	if S.closed then return end
	tickDur()
	local pvpSt, atkTag = tostring(S.pvpStatus or "OFF"), S.pvpAttack and "ON" or "OFF"
	local modeTag = isModeHijau() and string.format("Dungeon Hijau (Atk:%s)", S.hijauAttack and "ON" or "OFF") or normMode(S.mode)
	local pvpLine = isModeHutan() and "PVP: N/A (Hutan)" or string.format("PVP: %s (Atk:%s)", pvpSt, atkTag)
	local txt = string.format("Mode: %s | Plr: %s\n%s\nHadiah: %s\n%s\nDurasi: %s", modeTag, getPlayerCount(), pvpLine, tostring(S.lastRewardText or "-"), S.statusLine, fmtHMS(S.elapsed))
	if UI.infoLbl and UI.infoLbl.Parent then UI.infoLbl.Text = txt end
	if UI.miniLbl and UI.miniLbl.Parent then UI.miniLbl.Text = txt end
	if UI.infoHijau and UI.infoHijau.Parent then UI.infoHijau.Text = string.format("WP: %d/%d · %s\nSrigala: %s", S.wp.index, #C.waypoints, S.hijauAttack and "WP + Musuh" or "WP Only", S.srigala.model and "Aktif" or "Standby") end
	if UI.infoTengah and UI.infoTengah.Parent then UI.infoTengah.Text = string.format("Fokus Boss & PVP\nPVP Gate: %s · %s", pvpSt, S.statusLine) end
	if UI.infoHutan and UI.infoHutan.Parent then
		local hTag = (S.hwp.index == #C.hutanWaypoints) and "Boss" or tostring(S.hwp.index)
		UI.infoHutan.Text = string.format("WP Hutan: %s/%d · Skip Salya\n%s", hTag, #C.hutanWaypoints, S.statusLine)
	end
end

F.refreshHist = function()
	if S.closed or not UI.histScroll or not UI.histScroll.Parent then return end
	for _, ch in ipairs(UI.histScroll:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
	local n = #S.rewardHistory
	for i = n, 1, -1 do
		local e = S.rewardHistory[i]
		local row = Instance.new("Frame"); row.Size = UDim2.new(1, -4, 0, 26); row.BackgroundColor3 = THEME.bgCard; row.BorderSizePixel = 0; row.LayoutOrder = (n - i) + 1; row.ZIndex = 22; row.Parent = UI.histScroll; corner(row, 4); styleSurface(row, { strokeTransparency = 0.5 })
		local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -8, 1, 0); lbl.Position = UDim2.new(0, 4, 0, 0); lbl.BackgroundTransparency = 1; lbl.TextColor3 = THEME.textPrimary; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextWrapped = true; lbl.Font = Enum.Font.SourceSans; lbl.TextSize = C.txtSz; lbl.Text = string.format("#%d [%s] %s", i, tostring(e.time), tostring(e.text)); lbl.ZIndex = 23; lbl.Parent = row
	end
	UI.histScroll.CanvasSize = UDim2.new(0, 0, 0, math.max(0, n * 29))
end

local function resetRoute(startIdx, resetProg)
	local idx = math.clamp(startIdx or 1, 1, #C.waypoints)
	S.wp.index = idx; S.wp.clearedAt = nil; S.wp.delayUntil = 0; S.wp.delayReason = ""; S.wp.armedLast = false; S.wp.lastEnemyModel = nil; S.wp.lastEnemyHum = nil
	S.srigala.model = nil; S.srigala.hum = nil; S.srigala.resumeIndex = nil
	if resetProg then S.wp.lastVisited = idx; S.wp.savedIndex = idx end
end

local function resetHutanRoute(startIdx, resetProg)
	local idx = math.clamp(startIdx or 1, 1, #C.hutanWaypoints)
	S.hwp.index = idx; S.hwp.clearedAt = nil; S.hwp.delayUntil = 0; S.hwp.delayReason = ""; S.hwp.armedLast = false; S.hwp.lastEnemyModel = nil; S.hwp.lastEnemyHum = nil
	if resetProg then S.hwp.lastVisited = idx; S.hwp.savedIndex = idx end
end

local function saveWpProg()
	local idx = math.clamp(S.srigala.resumeIndex or S.wp.index or S.wp.lastVisited or S.wp.savedIndex or 1, 1, #C.waypoints)
	S.wp.savedIndex = idx; S.wp.lastVisited = idx; S.wp.clearedAt = nil
	local hIdx = math.clamp(S.hwp.index or S.hwp.lastVisited or S.hwp.savedIndex or 1, 1, #C.hutanWaypoints)
	S.hwp.savedIndex = hIdx; S.hwp.lastVisited = hIdx; S.hwp.clearedAt = nil
end

F.resetOnSpawn = function()
	clearPostRewardLock(); S.lastDurgaModel = nil
	S.srigala.model = nil; S.srigala.hum = nil; S.srigala.resumeIndex = nil
	S.kumbaWatch.model = nil; S.kumbaWatch.hum = nil; S.kumbaWatch.root = nil; S.kumbaWatch.lastAksi = nil; S.kumbaWatch.lastAksiDur = nil; S.kumbaWatch.lastCombo = 0
	S.pendingRewardToken += 1
end

local function parsePvp(v)
	if type(v) == "boolean" then return v and "ON" or "OFF"
	elseif type(v) == "number" then return (v ~= 0) and "ON" or "OFF"
	elseif type(v) == "string" then
		local l = v:lower()
		if string.find(l, "off", 1, true) or string.find(l, "disable", 1, true) or string.find(l, "nonaktif", 1, true) or string.find(l, "safe", 1, true) then return "OFF" end
		if string.find(l, "on", 1, true) or string.find(l, "enable", 1, true) or string.find(l, "aktif", 1, true) or string.find(l, "combat", 1, true) then return "ON" end
	end
	return nil
end

local function detectPvp()
	local wpPvp = Workspace:GetAttribute("PvP")
	if wpPvp ~= nil then local p = parsePvp(wpPvp); if p then return p, "Attr:Workspace.PvP" end end
	for _, cont in ipairs({ Workspace, player, player.Character, ReplicatedStorage }) do
		if cont then
			for k, v in pairs(cont:GetAttributes()) do
				if string.find(tostring(k):lower(), "pvp", 1, true) then local p = parsePvp(v); if p then return p, "Attr:" .. cont.Name .. "." .. tostring(k) end end
			end
			for _, d in ipairs(cont:GetDescendants()) do
				if (d:IsA("BoolValue") or d:IsA("StringValue") or d:IsA("IntValue") or d:IsA("NumberValue")) and string.find(d.Name:lower(), "pvp", 1, true) then
					local p = parsePvp(d.Value); if p then return p, "Val:" .. d.Name end
				end
			end
		end
	end
	return "OFF", "Default:PVP tidak aktif"
end

local function syncPvp(force)
	local now = os.clock()
	if not force and (now - S.lastPvpLog) < 1.2 then return end
	local st, src = detectPvp()
	if force or st ~= S.pvpStatus or src ~= S.pvpSource then
		S.prevPvpStatus = S.pvpStatus; S.pvpStatus = st; S.pvpSource = src; S.lastPvpLog = now
		if not canAttackPvp() then clearPvpTarget() end
		F.renderStatus()
	end
end

local function isInsideChestGui(obj)
	if not obj or not obj.Parent or obj == UI.gui or obj:IsDescendantOf(UI.gui) then return false end
	local anc = obj.Parent
	while anc and anc ~= playerGui do
		if anc:IsA("GuiObject") and not anc.Visible then return false end
		local l = anc.Name:lower()
		if string.find(l, "sinematikpetihadiah", 1, true) or string.find(l, "petihadiah", 1, true) or string.find(l, "peti_hadiah", 1, true) or string.find(l, "peti bathari durga", 1, true) or string.find(l, "batharidurga", 1, true) then return true end
		anc = anc.Parent
	end
	return false
end

local function isRewardAmount(txt)
	local clean = tostring(txt or ""):gsub("<[^>]+>", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
	if clean == "" or #clean > 40 then return false end
	local l = clean:lower()
	if string.find(l, "diterima", 1, true) or string.find(l, "saldo diperbarui", 1, true) or string.find(l, "pemenang", 1, true) or string.find(clean, "·", 1, true) then return false end
	if string.find(l, "koin", 1, true) or string.find(l, "coin", 1, true) or string.find(l, "uang", 1, true) or string.find(l, "rp", 1, true) then return true end
	return string.match(clean, "^[%+%-]?%d[%d%.,%s]*%a*$") ~= nil
end

local function parseRewardText(raw)
	local clean = tostring(raw or ""):gsub("<[^>]+>", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
	if clean == "" or #clean > 45 then return nil end
	local l = clean:lower()
	if string.find(l, "pemenang", 1, true) or string.find(l, "diterima", 1, true) or string.find(l, "saldo diperbarui", 1, true) or string.find(l, "putaran gratis", 1, true) or string.find(l, "untuk mendapatkan", 1, true) or string.find(l, "peti anugerah", 1, true) or string.find(l, "takdir harta", 1, true) or string.find(l, "tersimpan di data peran", 1, true) or string.find(l, "klik", 1, true) or string.find(l, "tutup", 1, true) or string.find(l, "@", 1, true) or string.find(clean, "·", 1, true) then return nil end
	if string.match(clean, "^[%p%s]+$") or string.match(l, "^%d+$") then return nil end
	local mA = string.match(l, "^putaran%s*peran%s*([1-5])%s*x$") or string.match(l, "^putaran%s*peran%s*x%s*([1-5])$") or string.match(l, "^putaran%s*peran%s*%(([1-5])x?%)$")
	if mA then return string.format("Putaran Peran %sx", mA), true end
	local mB = string.match(l, "^([1-5])%s*x%s*putaran%s*peran$") or string.match(l, "^x%s*([1-5])%s*putaran%s*peran$")
	if mB then return string.format("Putaran Peran %sx", mB), true end
	if l == "putaran peran" then return "Putaran Peran", false end
	return clean, true
end

local function findRewardPair(obj)
	local mult, detail, cont = nil, nil, obj and obj.Parent
	for _ = 1, 5 do
		if not cont or cont == playerGui then break end
		for _, d in ipairs(cont:GetDescendants()) do
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d ~= obj then
				local t = tostring(d.Text or ""):gsub("<[^>]+>", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
				if not mult then local m = string.match(t:lower(), "^([1-5])%s*x$") or string.match(t:lower(), "^x%s*([1-5])$"); if m then mult = m end end
				if not detail and t ~= "" then
					if isRewardAmount(t) then detail = t
					else local ex = parseRewardText(t); if ex and ex:lower() ~= tostring(obj.Text or ""):lower() then detail = ex end end
				end
			end
		end
		if mult and detail then break end
		cont = cont.Parent
	end
	if not detail then
		local sin = playerGui and playerGui:FindFirstChild("SinematikPetiHadiah", true)
		if sin then
			for _, d in ipairs(sin:GetDescendants()) do
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and d ~= obj and d.Visible then
					local t = tostring(d.Text or ""):gsub("<[^>]+>", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
					if isRewardAmount(t) then detail = t; break end
				end
			end
		end
	end
	return mult, detail
end

local function commitReward(finalTxt)
	if S.chestClaimed or not finalTxt then return end
	if not isDurga(S.lastDurgaModel) and not getActiveDurga() and not S.durgaDefeated then return end
	local l, now = finalTxt:lower(), os.clock()
	if l == S.lastRewardNorm and (now - S.lastRewardStamp) < 3.0 then return end
	S.chestClaimed = true; S.rewardHoldActive = true; S.holdUntilSpawn = true; S.durgaDefeated = true; S.soloWaitingChest = false
	S.durgaHoldEnd = now + (C.durgaHoldDur or 76.0); S.lastRewardNorm = l; S.lastRewardStamp = now; S.lastRewardText = finalTxt; S.pendingReward = nil; S.pendingRewardObj = nil
	table.insert(S.rewardHistory, { time = os.date("%H:%M:%S"), text = finalTxt })
	if #S.rewardHistory > 50 then table.remove(S.rewardHistory, 1) end
	if UI.histBtn and UI.histBtn.Parent then UI.histBtn.Text = string.format("History (%d)", #S.rewardHistory) end
	if UI.histFrame.Visible then F.refreshHist() end
	local _, hrp = getChar()
	startDurgaResetCountdown(hrp, string.format("Hadiah diterima -> Tunggu reset ~%.1fs ke spawn (No WP)", C.durgaHoldDur))
	F.renderStatus()
end

local function queueReward(rawTxt, srcObj)
	if S.chestClaimed or (not isDurga(S.lastDurgaModel) and not getActiveDurga() and not S.durgaDefeated) then return end
	local ex, complete = parseRewardText(rawTxt)
	if not ex then return end
	S.pendingReward = ex; S.pendingRewardObj = srcObj; S.pendingRewardToken += 1
	local tok = S.pendingRewardToken
	task.delay(1.0, function()
		if S.closed or S.chestClaimed or tok ~= S.pendingRewardToken then return end
		if not isDurga(S.lastDurgaModel) and not getActiveDurga() and not S.durgaDefeated then return end
		local base, mult, detail = S.pendingReward, select(1, findRewardPair(S.pendingRewardObj)), select(2, findRewardPair(S.pendingRewardObj))
		if base == "Putaran Peran" and not complete then base = mult and string.format("Putaran Peran %sx", mult) or "Putaran Peran 1x"
		elseif detail and not string.find(base:lower(), detail:lower(), 1, true) then base = string.format("%s (%s)", base, detail) end
		commitReward(base)
	end)
end

local function hookRewards()
	local function check(obj)
		if obj and not S.closed and not S.chestClaimed and obj ~= UI.gui and not obj:IsDescendantOf(UI.gui) and (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Visible and isInsideChestGui(obj) then queueReward(obj.Text, obj) end
	end
	local function attach(d)
		if not d or S.closed or d == UI.gui or d:IsDescendantOf(UI.gui) then return end
		if isInsideChestGui(d) and (d:IsA("GuiObject") or d:IsA("ScreenGui")) then
			if d:IsA("GuiObject") then table.insert(M.conn, d:GetPropertyChangedSignal("Visible"):Connect(function() if not d.Visible then S.pendingReward = nil; S.pendingRewardObj = nil elseif d:IsA("TextLabel") or d:IsA("TextButton") then check(d) end end)) end
			table.insert(M.conn, d.AncestryChanged:Connect(function(_, p) if not p then S.pendingReward = nil; S.pendingRewardObj = nil end end))
		end
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and isInsideChestGui(d) and not M.hookedReward[d] then
			M.hookedReward[d] = true; task.defer(function() check(d) end)
			table.insert(M.conn, d:GetPropertyChangedSignal("Text"):Connect(function() check(d) end))
		end
	end
	if playerGui then
		for _, d in ipairs(playerGui:GetDescendants()) do attach(d) end
		table.insert(M.conn, playerGui.DescendantAdded:Connect(function(d) if not S.closed then attach(d) end end))
	end
end

local function isProtected(inst)
	return not inst or inst == UI.gui or inst:IsDescendantOf(UI.gui) or (player.Character and (inst == player.Character or inst:IsDescendantOf(player.Character))) or inst:FindFirstAncestorOfClass("Humanoid") ~= nil
end

local function isVegOrVis(inst)
	if not inst or not inst:IsA("BasePart") or isProtected(inst) then return false end
	if hasKw(inst.Name:lower(), C.kw.veg) or hasKw(inst.Name:lower(), C.kw.visual) then return true end
	local anc, depth = inst.Parent, 0
	while anc and anc ~= Workspace and depth < 4 do
		if hasKw(anc.Name:lower(), C.kw.veg) or hasKw(anc.Name:lower(), C.kw.visual) then return true end
		anc = anc.Parent; depth += 1
	end
	return false
end

local function optVisual(inst)
	if not inst or not inst.Parent or inst:IsDescendantOf(UI.gui) then return end
	if inst:IsA("Atmosphere") then if M.fpsEffects[inst] == nil then M.fpsEffects[inst] = { k = "atm", d = inst.Density } end; inst.Density = 0
	elseif inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Fire") or inst:IsA("Smoke") or inst:IsA("Sparkles") or inst:IsA("SelectionBox") or inst:IsA("Highlight") or inst:IsA("PostEffect") or inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then if M.fpsEffects[inst] == nil then M.fpsEffects[inst] = { k = "en", v = inst.Enabled } end; inst.Enabled = false
	elseif (inst:IsA("BillboardGui") or inst:IsA("SurfaceGui")) and not isProtected(inst) then if M.fpsEffects[inst] == nil then M.fpsEffects[inst] = { k = "en", v = inst.Enabled } end; inst.Enabled = false
	elseif (inst:IsA("Decal") or inst:IsA("Texture")) and not isProtected(inst) then if M.fpsEffects[inst] == nil then M.fpsEffects[inst] = { k = "tex", v = inst.Transparency } end; inst.Transparency = 1
	elseif inst:IsA("BasePart") and isVegOrVis(inst) then if M.fpsVeg[inst] == nil then M.fpsVeg[inst] = { lm = inst.LocalTransparencyModifier, cc = inst.CanCollide, cs = inst.CastShadow, tr = inst.Transparency } end; inst.CastShadow = false; inst.LocalTransparencyModifier = 1; inst.Transparency = 1; inst.CanCollide = false
	elseif inst:IsA("BasePart") and not isProtected(inst) then if M.fpsMats[inst] == nil then M.fpsMats[inst] = { mat = inst.Material, ref = inst.Reflectance, cs = inst.CastShadow } end; inst.CastShadow = false; inst.Reflectance = 0; if inst.Material ~= Enum.Material.SmoothPlastic and inst.Material ~= Enum.Material.Neon then inst.Material = Enum.Material.SmoothPlastic end end
end

local function enqueueFps(root)
	task.spawn(function()
		if not root or not root.Parent or not S.fpsEnabled or S.closed then return end
		local ok, list = pcall(function() return root:GetDescendants() end)
		if not ok or not list then return end
		for i = 1, #list do if not S.fpsEnabled or S.closed then return end; S.fpsQueue[#S.fpsQueue + 1] = list[i]; if i % 600 == 0 then task.wait() end end
		if not S.fpsWorkerRunning then
			S.fpsWorkerRunning = true
			while S.fpsEnabled and not S.closed and S.fpsQueueIdx <= #S.fpsQueue do
				local n = 0
				while S.fpsEnabled and not S.closed and S.fpsQueueIdx <= #S.fpsQueue and n < 60 do
					local item = S.fpsQueue[S.fpsQueueIdx]; S.fpsQueue[S.fpsQueueIdx] = nil; S.fpsQueueIdx += 1; n += 1
					if item then pcall(optVisual, item) end
				end
				if S.fpsQueueIdx > #S.fpsQueue then break end
				RunService.Heartbeat:Wait()
			end
			table.clear(S.fpsQueue); S.fpsQueueIdx = 1; S.fpsWorkerRunning = false
		end
	end)
end

F.applyFps = function(en)
	S.fpsEnabled = (en == true); F.syncAllUI()
	local ter = Workspace:FindFirstChildOfClass("Terrain")
	if S.fpsEnabled then
		if S.orig.shadows == nil then
			pcall(function()
				S.orig.shadows = Lighting.GlobalShadows; S.orig.fogEnd = Lighting.FogEnd; S.orig.fogStart = Lighting.FogStart; S.orig.diff = Lighting.EnvironmentDiffuseScale; S.orig.spec = Lighting.EnvironmentSpecularScale
				if ter then S.orig.deco = ter.Decoration; S.orig.wave = ter.WaterWaveSize; S.orig.refl = ter.WaterReflectance end
			end)
		end
		pcall(function()
			Lighting.GlobalShadows = false; Lighting.FogStart = 100000; Lighting.FogEnd = 100000; Lighting.EnvironmentDiffuseScale = 0; Lighting.EnvironmentSpecularScale = 0
			if ter then ter.Decoration = false; ter.WaterWaveSize = 0; ter.WaterReflectance = 0 end
		end)
		enqueueFps(Workspace); enqueueFps(Lighting)
	else
		table.clear(S.fpsQueue); S.fpsQueueIdx = 1; S.fpsWorkerRunning = false
		pcall(function()
			if S.orig.shadows ~= nil then Lighting.GlobalShadows = S.orig.shadows end; if S.orig.fogEnd ~= nil then Lighting.FogEnd = S.orig.fogEnd end; if S.orig.fogStart ~= nil then Lighting.FogStart = S.orig.fogStart end; if S.orig.diff ~= nil then Lighting.EnvironmentDiffuseScale = S.orig.diff end; if S.orig.spec ~= nil then Lighting.EnvironmentSpecularScale = S.orig.spec end
			if ter then if S.orig.deco ~= nil then ter.Decoration = S.orig.deco end; if S.orig.wave ~= nil then ter.WaterWaveSize = S.orig.wave end; if S.orig.refl ~= nil then ter.WaterReflectance = S.orig.refl end end
		end)
		for inst, sv in pairs(M.fpsEffects) do if inst and inst.Parent then if sv.k == "en" then pcall(function() inst.Enabled = sv.v end) elseif sv.k == "atm" then pcall(function() inst.Density = sv.d or 0 end) elseif sv.k == "tex" then pcall(function() inst.Transparency = sv.v end) end end; M.fpsEffects[inst] = nil end
		for p, sv in pairs(M.fpsVeg) do if p and p.Parent and p:IsA("BasePart") then pcall(function() p.LocalTransparencyModifier = sv.lm or 0; p.CanCollide = sv.cc; p.CastShadow = sv.cs; if sv.tr ~= nil then p.Transparency = sv.tr end end) end; M.fpsVeg[p] = nil end
		for p, sv in pairs(M.fpsMats) do if p and p.Parent and p:IsA("BasePart") then pcall(function() p.Material = sv.mat; p.Reflectance = sv.ref or 0; p.CastShadow = sv.cs end) end; M.fpsMats[p] = nil end
	end
end

local function packCfg()
	local mPos, hPos = clampPanelPos(UI.miniFrame, S.miniPos), clampPanelPos(UI.histFrame, S.histPos)
	return {
		menuMode = normMode(S.mode), pvpAttackEnabled = S.pvpAttack, hijauAttackEnabled = S.hijauAttack,
		miniX = mPos.X, miniY = mPos.Y, histX = hPos.X, histY = hPos.Y,
		heightOffset = C.dynH and C.savedH or C.h, slot1WeaponName = S.lockedSlot1 or C.slot1Weapon,
		kerisX = C.kerisPos.X, kerisY = C.kerisPos.Y, ultX = C.ultPos.X, ultY = C.ultPos.Y,
		autoUltEnabled = C.autoUlt, ultCooldown = C.ultCd, ultKeyName = C.ultKey.Name,
		autoDodgeEnabled = C.autoDodge, dodgeKeyName = C.dodgeKey.Name,
		expandHitboxEnabled = C.expandHb, hitboxExpandX = C.hbSize.X, hitboxExpandY = C.hbSize.Y, hitboxExpandZ = C.hbSize.Z,
		fpsBoostEnabled = S.fpsEnabled, antiAfkEnabled = C.antiAfkEnabled,
	}
end

local function applyCfg(d)
	if type(d) ~= "table" then return end
	if type(d.menuMode) == "string" and d.menuMode ~= "" then S.mode = normMode(d.menuMode); selectTab(normTab(S.mode)) end
	if type(d.pvpAttackEnabled) == "boolean" then S.pvpAttack = d.pvpAttackEnabled end
	if type(d.hijauAttackEnabled) == "boolean" then S.hijauAttack = d.hijauAttackEnabled end
	if type(d.miniX) == "number" and type(d.miniY) == "number" then S.miniPos = Vector2.new(d.miniX, d.miniY); applyPanelPos(UI.miniFrame, S.miniPos, "mini") end
	if type(d.histX) == "number" and type(d.histY) == "number" then S.histPos = Vector2.new(d.histX, d.histY); applyPanelPos(UI.histFrame, S.histPos, "hist") end
	C.savedH = (type(d.heightOffset) == "number") and math.clamp(d.heightOffset, 1, 24) or C.defaultH; C.dynH = false; C.h = C.savedH
	if type(d.slot1WeaponName) == "string" then C.slot1Weapon = d.slot1WeaponName; if d.slot1WeaponName ~= "" then S.lockedSlot1 = d.slot1WeaponName end end
	if type(d.kerisX) == "number" and type(d.kerisY) == "number" then C.kerisPos = Vector2.new(d.kerisX, d.kerisY) end
	if type(d.ultX) == "number" and type(d.ultY) == "number" then C.ultPos = Vector2.new(d.ultX, d.ultY) end
	if type(d.autoUltEnabled) == "boolean" then C.autoUlt = d.autoUltEnabled end
	if type(d.ultCooldown) == "number" then C.ultCd = math.max(0.2, d.ultCooldown) end
	if type(d.ultKeyName) == "string" and Enum.KeyCode[d.ultKeyName] then C.ultKey = Enum.KeyCode[d.ultKeyName] end
	if type(d.autoDodgeEnabled) == "boolean" then C.autoDodge = d.autoDodgeEnabled end
	if type(d.dodgeKeyName) == "string" and Enum.KeyCode[d.dodgeKeyName] then C.dodgeKey = Enum.KeyCode[d.dodgeKeyName] end
	if type(d.expandHitboxEnabled) == "boolean" then C.expandHb = d.expandHitboxEnabled end
	if type(d.hitboxExpandX) == "number" and type(d.hitboxExpandY) == "number" and type(d.hitboxExpandZ) == "number" then C.hbSize = Vector3.new(math.clamp(d.hitboxExpandX, 4, 40), math.clamp(d.hitboxExpandY, 4, 40), math.clamp(d.hitboxExpandZ, 4, 40)) end
	if type(d.fpsBoostEnabled) == "boolean" then F.applyFps(d.fpsBoostEnabled) end
	if type(d.antiAfkEnabled) == "boolean" then C.antiAfkEnabled = d.antiAfkEnabled end
	F.syncAllUI()
end

local function saveCfgs()
	local ok, enc = pcall(function() return HttpService:JSONEncode(M.cfgs) end)
	if not ok or not enc then return false end
	pcall(function() player:SetAttribute("ButoAutoConfigs", enc) end)
	if typeof(writefile) == "function" then pcall(function() writefile(C.cfgFile, enc) end) end
	return true
end

local function loadCfgs()
	local raw = nil
	if typeof(isfile) == "function" and typeof(readfile) == "function" then
		local okF, ex = pcall(isfile, C.cfgFile)
		if okF and ex then local okR, ct = pcall(readfile, C.cfgFile); if okR and type(ct) == "string" and ct ~= "" then raw = ct end end
	end
	if not raw then local a = player:GetAttribute("ButoAutoConfigs"); if type(a) == "string" and a ~= "" then raw = a end end
	if raw then
		local okD, dec = pcall(function() return HttpService:JSONDecode(raw) end)
		if okD and type(dec) == "table" and type(dec.items) == "table" then M.cfgs.activeName = type(dec.activeName) == "string" and dec.activeName or "Default"; M.cfgs.items = dec.items end
	end
	if not M.cfgs.items["Default"] then M.cfgs.items["Default"] = packCfg(); saveCfgs() end
	local tgt = M.cfgs.items[M.cfgs.activeName] and M.cfgs.activeName or "Default"
	S.selectedConfig = tgt; UI.cfgBox.Text = tgt; applyCfg(M.cfgs.items[tgt])
end

F.refreshCfgs = function()
	if S.closed then return end
	for _, ch in ipairs(UI.cfgScroll:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
	local names = {}; for k in pairs(M.cfgs.items) do table.insert(names, k) end; table.sort(names)
	for i, nm in ipairs(names) do
		local isSel = (nm == S.selectedConfig)
		local row = Instance.new("Frame"); row.Size = UDim2.new(1, -3, 0, 17); row.BackgroundColor3 = isSel and THEME.btnOn or THEME.bgCard; row.BorderSizePixel = 0; row.LayoutOrder = i; row.ZIndex = 14; row.Parent = UI.cfgScroll; corner(row, 4); styleSurface(row, { strokeColor = isSel and THEME.strokeActive or THEME.strokeSubtle, strokeTransparency = isSel and 0.15 or 0.5 })
		local b = Instance.new("TextButton"); b.Size = UDim2.new(1, -6, 1, 0); b.Position = UDim2.new(0, 3, 0, 0); b.BackgroundTransparency = 1; b.TextColor3 = THEME.textPrimary; b.TextXAlignment = Enum.TextXAlignment.Left; b.TextTruncate = Enum.TextTruncate.AtEnd; b.Font = Enum.Font.SourceSans; b.TextSize = C.txtSz; b.Text = nm; b.ZIndex = 15; b.Parent = row
		onClick(b, function() S.selectedConfig = nm; UI.cfgBox.Text = nm; M.cfgs.activeName = nm; applyCfg(M.cfgs.items[nm]); F.refreshCfgs(); saveCfgs(); setStatus("Config dimuat: " .. nm) end)
	end
	UI.cfgScroll.CanvasSize = UDim2.new(0, 0, 0, #names * 19)
end

local function setFarmCollide(char, dis)
	if not char then return end
	if dis then
		if S.collisionDisabled then return end; S.collisionDisabled = true
		for _, p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then if M.savedCollide[p] == nil then M.savedCollide[p] = p.CanCollide end; p.CanCollide = false end end
	else
		S.collisionDisabled = false
		for p, v in pairs(M.savedCollide) do if p and p.Parent and p:IsA("BasePart") then p.CanCollide = v end; M.savedCollide[p] = nil end
	end
end

local function handleSpawn(hrp, hum)
	if S.closed or not S.running or not hrp or not hrp.Parent or not hum or hum.Health <= 0 then return false end
	if not nearSpawn(hrp) then S.spawnResetDone = false; return false end
	local now = os.clock()
	if (now - S.wp.lastSpawnResume) < C.spawnResumeCd then return true end
	S.wp.lastSpawnResume = now
	if isWaitingDungeonReset() then clearPostRewardLock(); S.spawnResetDone = true; setStatus("Tiba di titik spawn -> Reset selesai, lanjut normal."); return false end
	F.resetOnSpawn(); S.spawnResetDone = true
	if isModeHijau() then
		local idx = math.clamp(S.wp.savedIndex or S.wp.lastVisited or S.wp.index or 1, 1, #C.waypoints)
		S.wp.index = idx; S.wp.savedIndex = idx; S.wp.lastVisited = idx; S.wp.clearedAt = nil
		local pos = C.waypoints[idx]
		if pos then
			hrp.Anchored = false; hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
			hrp.CFrame = CFrame.new(pos + Vector3.new(0, math.max(2, tonumber(C.h) or 9), 0))
			hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
			setStatus(string.format("Di titik spawn -> TP waypoint aktif (Titik %d/%d)", idx, #C.waypoints))
			return true
		end
	elseif isModeHutan() then
		local idx = math.clamp(S.hwp.savedIndex or S.hwp.lastVisited or S.hwp.index or 1, 1, #C.hutanWaypoints)
		S.hwp.index = idx; S.hwp.savedIndex = idx; S.hwp.lastVisited = idx; S.hwp.clearedAt = nil
		local pos = C.hutanWaypoints[idx]
		if pos then
			hrp.Anchored = false; hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
			hrp.CFrame = CFrame.new(pos + Vector3.new(0, math.max(2, tonumber(C.h) or 9), 0))
			hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
			setStatus(string.format("Di titik spawn -> TP waypoint Hutan (Titik %d/%d)", idx, #C.hutanWaypoints))
			return true
		end
	end
	setStatus("Di titik spawn -> Hold TP direset."); return false
end

local function antiFling(hrp, hum)
	if S.closed or not C.antiFling or not hrp then return end
	if hrp.AssemblyLinearVelocity.Magnitude > C.maxLinVel then hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity.Unit * C.maxLinVel end
	if hrp.AssemblyAngularVelocity.Magnitude > C.maxAngVel then hrp.AssemblyAngularVelocity = hrp.AssemblyAngularVelocity.Unit * C.maxAngVel end
	if hum and hum:GetState() == Enum.HumanoidStateType.FallingDown then hum:ChangeState(Enum.HumanoidStateType.Running) end
end

local function isBowTool(t)
	if not t or not t:IsA("Tool") then return false end
	if t:GetAttribute("PanahGrade") ~= nil or t:GetAttribute("PanahLuck") ~= nil then return true end
	local n = t.Name:lower()
	return string.find(n, "busur", 1, true) ~= nil or string.find(n, "bow", 1, true) ~= nil or string.find(n, "panah", 1, true) ~= nil or string.find(n, "arrow", 1, true) ~= nil
end

local function isCombatWeapon(t)
	if not t or not t:IsA("Tool") or isBowTool(t) then return false end
	return t:GetAttribute("CombatStyle") ~= nil or t:GetAttribute("PusakaPeran") ~= nil or t:GetAttribute("Pusakaperan") ~= nil or string.find(t.Name:lower(), "pedang", 1, true) ~= nil or string.find(t.Name:lower(), "keris", 1, true) ~= nil
end

F.equipSlot1Guarded = function(char, hum)
	if not char or not char.Parent or not hum or hum.Health <= 0 then return nil end
	if hum.PlatformStand or hum:GetState() == Enum.HumanoidStateType.Physics then return char:FindFirstChildOfClass("Tool") end
	local bp = player:FindFirstChild("Backpack")
	for _, it in ipairs(char:GetChildren()) do if it:IsA("Tool") and isBowTool(it) and bp then pcall(function() it.Parent = bp end) end end
	local cur = char:FindFirstChildOfClass("Tool")
	if cur and not isBowTool(cur) and (not S.lockedSlot1 or S.lockedSlot1 == "") then S.lockedSlot1 = cur.Name; if C.slot1Weapon == "" then C.slot1Weapon = cur.Name end end
	local pool, fallback = {}, nil
	for _, cont in ipairs({ bp, char }) do
		if cont then
			for _, it in ipairs(cont:GetChildren()) do
				if it:IsA("Tool") and not isBowTool(it) then
					if isCombatWeapon(it) then table.insert(pool, it) elseif not fallback then fallback = it end
				end
			end
		end
	end
	local tgt, pref = nil, (S.lockedSlot1 and S.lockedSlot1 ~= "" and S.lockedSlot1) or C.slot1Weapon
	if pref and pref ~= "" then
		local pLow = pref:lower()
		for _, t in ipairs(pool) do if t.Name == pref then tgt = t; break end end
		if not tgt then for _, t in ipairs(pool) do if string.find(t.Name:lower(), pLow, 1, true) then tgt = t; break end end end
	end
	if not tgt then for _, t in ipairs(pool) do if string.find(t.Name:lower(), "wisanggeni", 1, true) then tgt = t; break end end end
	tgt = tgt or pool[1] or (cur and not isBowTool(cur) and cur) or fallback
	if tgt then
		S.lockedSlot1 = tgt.Name; C.slot1Weapon = tgt.Name
		local equipped = char:FindFirstChildOfClass("Tool")
		if equipped ~= tgt or isBowTool(equipped) then
			local now = os.clock()
			if (now - S.lastEquipTry) >= 0.22 then
				S.lastEquipTry = now
				if equipped and equipped ~= tgt and bp and equipped.Parent == char then pcall(function() equipped.Parent = bp end) end
				if bp and tgt.Parent == bp then pcall(function() hum:EquipTool(tgt) end) end
				if char:FindFirstChildOfClass("Tool") ~= tgt and tgt.Parent ~= char then pcall(function() tgt.Parent = char end) end
				if char:FindFirstChildOfClass("Tool") ~= tgt and VIM and (now - S.lastSlotKey) >= 0.28 then
					S.lastSlotKey = now
					pcall(function() VIM:SendKeyEvent(true, Enum.KeyCode.One, false, game); VIM:SendKeyEvent(false, Enum.KeyCode.One, false, game) end)
				end
			end
		end
		return char:FindFirstChildOfClass("Tool") or tgt
	end
	return cur
end

local function targetRoot(m)
	if not m then return nil end
	local hrp = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("HumanoidRootPart", true)
	if hrp and hrp:IsA("BasePart") then return hrp end
	if m.PrimaryPart and m.PrimaryPart:IsA("BasePart") then return m.PrimaryPart end
	for _, nm in ipairs({ "UpperTorso", "Torso", "Head" }) do local p = m:FindFirstChild(nm) or m:FindFirstChild(nm, true); if p and p:IsA("BasePart") then return p end end
	return m:FindFirstChildWhichIsA("BasePart", true)
end

local function isAtkAnimName(nm)
	local l = tostring(nm or ""):lower()
	if l == "" or string.find(l, "idle", 1, true) or string.find(l, "walk", 1, true) or string.find(l, "run", 1, true) or string.find(l, "fall", 1, true) or string.find(l, "jump", 1, true) or string.find(l, "swim", 1, true) then return false end
	return string.find(l, "atk", 1, true) ~= nil or string.find(l, "attack", 1, true) ~= nil or string.find(l, "slam", 1, true) ~= nil or string.find(l, "smash", 1, true) ~= nil or string.find(l, "slash", 1, true) ~= nil or string.find(l, "swing", 1, true) ~= nil or string.find(l, "serang", 1, true) ~= nil or string.find(l, "hentak", 1, true) ~= nil or string.find(l, "banting", 1, true) ~= nil or string.find(l, "skill", 1, true) ~= nil or string.find(l, "combo", 1, true) ~= nil or string.find(l, "aoe", 1, true) ~= nil
end

local function hasAttackAnimTrack(model, hum)
	local h = hum or (model and (model:FindFirstChildOfClass("Humanoid") or model:FindFirstChildWhichIsA("Humanoid", true)))
	local animator = h and h:FindFirstChildOfClass("Animator")
	if not animator then return false end
	local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
	if not ok or type(tracks) ~= "table" then return false end
	for _, tr in ipairs(tracks) do
		if tr.IsPlaying and tr.WeightCurrent > 0.15 then
			local anim = tr.Animation
			local id = anim and tostring(anim.AnimationId or "") or ""
			if id ~= "" and S.perf.seenAnimIds[id] == true then return true end
			local nm = (anim and anim.Name ~= "" and anim.Name) or tr.Name or ""
			if isAtkAnimName(nm) then if id ~= "" then S.perf.seenAnimIds[id] = true end; return true end
		end
	end
	return false
end

local function durgaAttacking(dm, hrp)
	if not dm or not dm.Parent or not hrp or not hrp.Parent then return false end
	local dh, rt = dm:FindFirstChildOfClass("Humanoid") or dm:FindFirstChildWhichIsA("Humanoid", true), targetRoot(dm)
	local dist = rt and (rt.Position - hrp.Position).Magnitude or math.huge
	local aksi, dur = tostring(dm:GetAttribute("Aksi") or ""), tonumber(dm:GetAttribute("AksiDur")) or 0
	local chg = (aksi ~= "" and aksi:lower() ~= "diam" and (aksi ~= S.durgaWatch.lastAksi or (dur > 0 and dur ~= S.durgaWatch.lastAksiDur)))
	S.durgaWatch.lastAksi = aksi; S.durgaWatch.lastAksiDur = dur
	if dm:GetAttribute("Stunned") == true then return false end
	if dist <= 32 and hasAttackAnimTrack(dm, dh) then return true end
	if dist <= 28 and (chg or (aksi ~= "" and aksi:lower() ~= "diam" and dur > 0)) then return true end
	if rt and dist <= 18 then local d = hrp.Position - rt.Position; if d.Magnitude > 0.01 and rt.CFrame.LookVector:Dot(d.Unit) > 0.72 and aksi:lower() ~= "diam" then return true end end
	return false
end

local function hookKumbakarnaWatch(km)
	if not km or not km:IsA("Model") or S.kumbaWatch.hooked[km] then return end
	S.kumbaWatch.hooked[km] = true; S.kumbaWatch.model = km
	S.kumbaWatch.hum = km:FindFirstChildOfClass("Humanoid") or km:FindFirstChildWhichIsA("Humanoid", true); S.kumbaWatch.root = targetRoot(km)
end

local function getActiveKumbakarna()
	local w = S.kumbaWatch
	if w.model and w.model.Parent and w.hum and w.hum.Parent and w.hum.Health > 0 then if not (w.root and w.root.Parent) then w.root = targetRoot(w.model) end; return w.model, w.hum, w.root end
	w.model = nil; w.hum = nil; w.root = nil
	if S.activeModel and S.activeModel.Parent and isKumbakarnaBoss(S.activeModel) then
		local h = S.activeModel:FindFirstChildOfClass("Humanoid") or S.activeModel:FindFirstChildWhichIsA("Humanoid", true)
		if h and h.Health > 0 then hookKumbakarnaWatch(S.activeModel); return w.model, w.hum, w.root end
	end
	for _, e in ipairs(M.enemyCache) do if e.isKumbakarna and e.model and e.model.Parent and e.hum and e.hum.Health > 0 then hookKumbakarnaWatch(e.model); return w.model, w.hum, w.root end end
	local mf = Workspace:FindFirstChild("Musuh")
	if mf then for _, ch in ipairs(mf:GetChildren()) do if isKumbakarnaBoss(ch) then local h = ch:FindFirstChildOfClass("Humanoid") or ch:FindFirstChildWhichIsA("Humanoid", true); if h and h.Health > 0 then hookKumbakarnaWatch(ch); return w.model, w.hum, w.root end end end end
	return nil, nil, nil
end

local function isSlamStr(s)
	local l = tostring(s or ""):lower()
	return l ~= "" and (string.find(l, "slam", 1, true) ~= nil or string.find(l, "ground", 1, true) ~= nil or string.find(l, "banting", 1, true) ~= nil or string.find(l, "hentak", 1, true) ~= nil or string.find(l, "smash", 1, true) ~= nil or string.find(l, "stomp", 1, true) ~= nil)
end

local function kumbakarnaAttacking(km, kh, kr, hrp)
	if not km or not km.Parent or not kr or not kr.Parent or not hrp or not hrp.Parent then return false end
	if km:GetAttribute("Stunned") == true or km:GetAttribute("Tidur") == true then return false end
	local dist = (kr.Position - hrp.Position).Magnitude
	if dist > C.kumbaDodgeRange then return false end
	local aksi, dur, combo = tostring(km:GetAttribute("Aksi") or ""), tonumber(km:GetAttribute("AksiDur")) or 0, tonumber(km:GetAttribute("Combo")) or 0
	local slamAttr = isSlamStr(aksi) or isSlamStr(km:GetAttribute("Serangan")) or isSlamStr(km:GetAttribute("Skill")) or isSlamStr(km:GetAttribute("Status")) or km:GetAttribute("GroundSlam") == true or km:GetAttribute("Slam") == true
	local chg = (aksi ~= "" and aksi:lower() ~= "diam" and (aksi ~= S.kumbaWatch.lastAksi or (dur > 0 and dur ~= S.kumbaWatch.lastAksiDur))) or (combo > 0 and combo ~= S.kumbaWatch.lastCombo)
	S.kumbaWatch.lastAksi = aksi; S.kumbaWatch.lastAksiDur = dur; S.kumbaWatch.lastCombo = combo
	if hasAttackAnimTrack(km, kh) or (slamAttr and (dur > 0 or chg or dist <= C.kumbaDodgeRange)) or chg or (aksi ~= "" and aksi:lower() ~= "diam" and dur > 0) then return true end
	if dist <= 26 then local d = hrp.Position - kr.Position; if d.Magnitude > 0.01 and kr.CFrame.LookVector:Dot(d.Unit) > 0.65 and aksi:lower() ~= "diam" then return true end end
	return false
end

local function tryDodge(hrp, hum)
	if S.closed or not C.autoDodge or not hrp or not hum or hum.Health <= 0 then return false end
	if isModeHijau() and not canAttackHijau() and not isSrigala(S.activeModel) then return false end
	local now = os.clock()
	if not isModeHijau() and not isModeHutan() and (now - S.kumbaWatch.lastDodge) >= C.kumbaDodgeCd then
		local km, kh, kr = getActiveKumbakarna()
		if km and kh and kr and (kr.Position - hrp.Position).Magnitude <= (C.kumbaDodgeRange + 10) then
			local hp, drop = hum.Health, (S.lastHealth ~= nil and hum.Health < S.lastHealth); S.lastHealth = hp
			if kumbakarnaAttacking(km, kh, kr, hrp) or drop then S.kumbaWatch.lastDodge = now; S.lastDodge = now; pressKey(C.dodgeKey); return true end
		end
	end
	if not isModeHutan() then
		local dm, dh = getActiveDurga()
		if dm and dh and dh.Health > 0 and (now - S.durgaWatch.lastDodge) >= math.max(0.45, C.dodgeCd * 0.65) then
			local hp, drop = hum.Health, (S.lastHealth ~= nil and hum.Health < S.lastHealth); S.lastHealth = hp
			if durgaAttacking(dm, hrp) or drop then S.durgaWatch.lastDodge = now; S.lastDodge = now; pressKey(C.dodgeKey); return true end
		end
	end
	if (now - S.lastDodge) < C.dodgeCd then return false end
	local hp = hum.Health
	local hit = (S.lastHealth ~= nil and hp < S.lastHealth) or (S.activePart and S.activePart.Parent and (S.activePart.Position - hrp.Position).Magnitude <= 13 and S.activePart.CFrame.LookVector:Dot((hrp.Position - S.activePart.Position).Unit) > 0.65)
	S.lastHealth = hp
	if not hit then return false end
	S.lastDodge = now; pressKey(C.dodgeKey); return true
end

local function tryUlt()
	if S.closed or not C.autoUlt or (os.clock() - S.lastUlt) < C.ultCd then return false end
	S.lastUlt = os.clock(); local fired, now = pressKey(C.ultKey or Enum.KeyCode.R), os.clock(); tapPos(C.ultPos, true)
	if not (S.cachedUltRemote and S.cachedUltRemote.Parent) and (now - S.perf.lastUltSearch) >= 5.0 then
		S.perf.lastUltSearch = now; S.cachedUltRemote = nil
		for _, r in ipairs({ ReplicatedStorage, player.Character, player:FindFirstChild("Backpack") }) do
			if r then
				for _, d in ipairs(r:GetDescendants()) do
					if d:IsA("RemoteEvent") then
						local ln = d.Name:lower()
						if string.find(ln, "ult", 1, true) or string.find(ln, "ultimate", 1, true) or string.find(ln, "skill3", 1, true) or string.find(ln, "skill_3", 1, true) then S.cachedUltRemote = d; break end
					end
				end
			end
			if S.cachedUltRemote then break end
		end
	end
	if S.cachedUltRemote then pcall(function() S.cachedUltRemote:FireServer() end); fired = true end
	return fired
end

F.clearHb = function()
	S.lastExpandedModel = nil
	for p, sz in pairs(M.expParts) do if p and p.Parent and p:IsA("BasePart") and typeof(sz) == "Vector3" then p.Size = sz; p.Transparency = 1 end; M.expParts[p] = nil end
end

F.expandHb = function(m)
	if S.closed or not C.expandHb then F.clearHb(); return end
	if not m or not m.Parent then return end
	if isPlayerModel(m) and not canAttackPvp() then F.clearHb(); return end
	if isModeHutan() and (isPrabuSalya(m) or not isHutanTarget(m)) then F.clearHb(); return end
	if isModeHijau() and not canAttackHijau() and not isSrigala(m) then F.clearHb(); return end
	local rt = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("HumanoidRootPart", true)
	if not rt or not rt:IsA("BasePart") or (S.lastExpandedModel == m and M.expParts[rt] ~= nil) then return end
	if M.expParts[rt] == nil then M.expParts[rt] = rt.Size end
	rt.Size = C.hbSize; rt.CanCollide = false; rt.Transparency = 1; S.lastExpandedModel = m
end

local function updHeight(m)
	local norm, ov = math.clamp(tonumber(C.savedH) or C.defaultH, 1, 24), nil; C.savedH = norm
	if m and m.Parent and not isPlayerModel(m) and not (isModeHutan() and isPrabuSalya(m)) then
		local h = m:FindFirstChildOfClass("Humanoid") or m:FindFirstChildWhichIsA("Humanoid", true)
		if h and h.Health > 0 then
			local n = m.Name:lower()
			if isButoPrabuSalya(m) then ov = C.butoPrabuSalyaH
			elseif string.find(n, "bogadenta", 1, true) or string.find(n, "prabu", 1, true) then ov = isPrabuSalya(m) and C.prabuSalyaH or C.bogadentaH
			elseif string.find(n, "penyihir", 1, true) or string.find(n, "witch", 1, true) then ov = C.penyihirH
			elseif string.find(n, "kumbakarna", 1, true) then ov = C.kumbakarnaH
			elseif string.find(n, "indrajit", 1, true) then ov = C.indrajitH end
		end
	end
	if ov then C.dynH = true; if C.h ~= ov then C.h = ov; syncH() end
	elseif C.dynH or C.h ~= norm then C.dynH = false; C.h = norm; syncH() end
end

local function findEnemyAnc(inst)
	local cur = inst and inst.Parent
	while cur and cur ~= Workspace do if cur:IsA("Model") and cur ~= player.Character and not Players:GetPlayerFromCharacter(cur) then return cur end; cur = cur.Parent end
	return nil
end

local function scanEnemies(allowFullWorld)
	local mf = Workspace:FindFirstChild("Musuh")
	if mf then
		for _, d in ipairs(mf:GetDescendants()) do
			if d:IsA("Humanoid") and d.Health > 0 then
				local m = (d.Parent and d.Parent:IsA("Model")) and d.Parent or findEnemyAnc(d)
				if m and m ~= player.Character and not Players:GetPlayerFromCharacter(m) and not isExcluded(m, d) then
					M.trackedHum[m] = d; if isDurga(m) then S.lastDurgaModel = m end; if isKumbakarnaBoss(m) then hookKumbakarnaWatch(m) end
				end
			end
		end
		return
	end
	local now = os.clock()
	if not allowFullWorld and (now - S.perf.lastFullWorldScan) < math.max(6.0, (C.scanInterval or 3.0) * 2) then return end
	S.perf.lastFullWorldScan = now
	local t0, scanned = os.clock(), 0
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("Humanoid") and d.Health > 0 then
			local m = (d.Parent and d.Parent:IsA("Model")) and d.Parent or findEnemyAnc(d)
			if m and m ~= player.Character and not Players:GetPlayerFromCharacter(m) and not isExcluded(m, d) then
				M.trackedHum[m] = d; if isDurga(m) then S.lastDurgaModel = m end; if isKumbakarnaBoss(m) then hookKumbakarnaWatch(m) end
			end
		end
		scanned += 1
		if scanned % 600 == 0 or (os.clock() - t0) >= 0.006 then t0 = os.clock(); task.wait() end
	end
end

local function getEnemies(force)
	local now = os.clock()
	if not force and (now - S.lastEnemyCache) < 0.35 and #M.enemyCache > 0 then return M.enemyCache end
	S.lastEnemyCache = now
	if S.running and (force or (now - S.lastFallbackScan) >= C.scanInterval) then S.lastFallbackScan = now; scanEnemies(force == true) end
	local list = {}
	for m, h in pairs(M.trackedHum) do
		if not m or not m.Parent or not h or not h.Parent or h.Health <= 0 or m == player.Character or isExcluded(m, h) then M.trackedHum[m] = nil
		elseif not isModeHutan() or isHutanTarget(m) then
			local rt = targetRoot(m)
			if rt then
				local nl, dg = m.Name:lower(), isDurga(m)
				if dg and h.Health > 0 and not isModeHutan() then S.lastDurgaModel = m; if not S.chestClaimed and not isWaitingDungeonReset() then clearPostRewardLock() end end
				if isKumbakarnaBoss(m) then hookKumbakarnaWatch(m) end
				table.insert(list, { model = m, hum = h, root = rt, isDurga = dg, isPrabuSalya = isPrabuSalya(m), isButoPrabuSalya = isButoPrabuSalya(m), isKumbakarna = string.find(nl, "kumbakarna", 1, true) ~= nil, isIndrajit = string.find(nl, "indrajit", 1, true) ~= nil, isSrigala = isSrigala(m) })
			end
		end
	end
	M.enemyCache = list; return list
end

local function getNearestPvpPlayer(hrp)
	if not canAttackPvp() or not hrp or not hrp.Parent then return nil, nil, nil end
	local bestChar, bestRoot, bestHum, bestDist = nil, nil, nil, getDetectRadius()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character and plr.Character.Parent then
			local ch, pHum, pRoot = plr.Character, plr.Character:FindFirstChildOfClass("Humanoid"), targetRoot(plr.Character)
			if pHum and pHum.Health > 0 and pRoot and pRoot.Parent and not nearSpawn(pRoot) then
				local d = (pRoot.Position - hrp.Position).Magnitude
				if d < bestDist then bestDist = d; bestChar = ch; bestRoot = pRoot; bestHum = pHum end
			end
		end
	end
	return bestChar, bestRoot, bestHum
end

local function findSrigala(forceScan)
	if isModeHutan() then return nil, nil end
	local mf = Workspace:FindFirstChild("Musuh")
	if mf then for _, ch in ipairs(mf:GetChildren()) do if isSrigala(ch) then local h = ch:FindFirstChildOfClass("Humanoid") or ch:FindFirstChildWhichIsA("Humanoid", true); if h and h.Health > 0 then return ch, h end end end end
	for _, e in ipairs(getEnemies(forceScan == true)) do if e.model and e.model.Parent and isSrigala(e.model) and e.hum and e.hum.Health > 0 then return e.model, e.hum end end
	return nil, nil
end

local function teleToDungeonHutan()
	if S.closed then return end
	local _, hrp, hum = getChar()
	if not hrp or not hum or hum.Health <= 0 then setStatus("Gagal TP Hutan: Karakter belum siap."); return end
	if S.running then S.running = false; clearRespawnHold(); saveWpProg(); tickDur(); F.syncAllUI() end
	S.activeModel = nil; S.activePart = nil; F.clearHb()
	local target = C.hutanDungeonPos or Vector3.new(155.8, 138.1, -584.5)
	hrp.Anchored = false; hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.new(target + Vector3.new(0, 3, 0))
	hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	setStatus(string.format("TP Dungeon Hutan (%.1f, %.1f, %.1f)", target.X, target.Y, target.Z))
end

local function teleToArenaSima()
	if S.closed then return end
	local _, hrp, hum = getChar()
	if not hrp or not hum or hum.Health <= 0 then setStatus("Gagal TP Sima: Karakter belum siap."); return end
	if S.running then S.running = false; clearRespawnHold(); saveWpProg(); tickDur(); F.syncAllUI() end
	S.activeModel = nil; S.activePart = nil; F.clearHb()
	local target, sima = C.simaPos, Workspace:FindFirstChild("ArenaSima")
	if sima then
		local pusat = sima:GetAttribute("Pusat")
		if typeof(pusat) == "Vector3" then target = pusat
		elseif type(pusat) == "string" then local x, y, z = string.match(pusat, "([%-%.%d]+)%s*,%s*([%-%.%d]+)%s*,%s*([%-%.%d]+)"); if x and y and z then target = Vector3.new(tonumber(x), tonumber(y), tonumber(z)) end end
	end
	hrp.Anchored = false; hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.new(target + Vector3.new(0, 5, 0))
	hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	setStatus(string.format("TP ArenaSima (%.0f, %.0f, %.0f)", target.X, target.Y, target.Z))
end

local function nearestEnemy(center, rad, force)
	if not center then return nil, math.huge, nil end
	local bm, bd, br = nil, rad or C.wpScanRadius, nil
	for _, e in ipairs(getEnemies(force == true)) do
		if e.model and e.model.Parent and e.root and e.root.Parent and e.hum and e.hum.Health > 0 and isHutanAllowed(e) then
			local d = (e.root.Position - center).Magnitude; if d <= bd then bd = d; bm = e.model; br = e.root end
		end
	end
	return bm, bd, br
end

local function checkDurgaPostLogic(hrp, tool, dodged)
	if not canAttackPvp() then clearPvpTarget() end
	if nearSpawn(hrp) and isWaitingDungeonReset() then clearPostRewardLock(); S.spawnResetDone = true; setStatus("Sudah di titik spawn -> Reset selesai, lanjut normal."); return false end
	if not isWaitingDungeonReset() and not S.durgaDefeated then return false end
	if isSoloDungeon() then
		if S.chestClaimed or S.holdUntilSpawn or S.rewardHoldActive then
			S.soloWaitingChest = false; S.holdUntilSpawn = true; S.rewardHoldActive = true
			if (S.durgaHoldEnd or 0) <= os.clock() then S.durgaHoldEnd = os.clock() + (C.durgaHoldDur or 76.0) end
			S.activeModel = nil; S.activePart = nil; updHeight(nil); F.clearHb()
			setStatus(string.format("Solo + Hadiah -> Tunggu reset ~%.1fs ke spawn (No WP)", getDurgaHoldLeft()))
			return true
		else
			S.soloWaitingChest = true; S.activeModel = nil; S.activePart = nil; updHeight(nil); F.clearHb()
			setStatus("Bathari Durga kalah (Solo) -> Tunggu hadiah chest (No WP)")
			return true
		end
	else
		S.soloWaitingChest = false
		if canAttackPvp() then
			local pvpChar, pvpRoot, pvpHum = getNearestPvpPlayer(hrp)
			if pvpChar and pvpRoot and pvpHum and pvpHum.Health > 0 then
				S.activeModel = pvpChar; S.activePart = pvpRoot; updHeight(nil); F.expandHb(pvpChar); tpPos(hrp, pvpRoot.Position, true)
				local uf = tryUlt()
				setStatus(string.format("[Durga Kalah -> PVP] %s (%.0fm)\nTool: %s%s%s", pvpChar.Name, (hrp.Position - pvpRoot.Position).Magnitude, tool and tool.Name or "None", uf and " | ULT:R" or "", dodged and " | DODGE" or ""))
				triggerAttack(tool); return true
			end
		end
		S.holdUntilSpawn = true; S.rewardHoldActive = true
		if (S.durgaHoldEnd or 0) <= os.clock() then S.durgaHoldEnd = os.clock() + (C.durgaHoldDur or 76.0) end
		S.activeModel = nil; S.activePart = nil; updHeight(nil); F.clearHb()
		setStatus(string.format("Durga kalah & PVP selesai -> Tunggu reset ~%.1fs ke spawn (No WP)", getDurgaHoldLeft()))
		return true
	end
end

local function stepHutanWp(hrp, tool, dodged)
	local list = C.hutanWaypoints
	local tot = #list
	if S.hwp.index < 1 or S.hwp.index > tot then resetHutanRoute(S.hwp.savedIndex or 1, false) end
	local wpPos = list[S.hwp.index]; if not wpPos then return end
	local isBossWp = (S.hwp.index == tot)
	local wpLabel = isBossWp and "Boss" or tostring(S.hwp.index)
	S.hwp.lastVisited = S.hwp.index; S.hwp.savedIndex = S.hwp.index

	local remGui = getRemEnemiesGui()
	local curHum = S.activeModel and S.activeModel.Parent and (S.activeModel:FindFirstChildOfClass("Humanoid") or S.activeModel:FindFirstChildWhichIsA("Humanoid", true))
	trackLastEnemy(remGui, S.activeModel, curHum)

	local dLeft, dReason = getTpDelayLeft()
	if dLeft > 0 then
		if (os.clock() - (S.lastEnemyCache or 0)) >= 0.4 then getEnemies(true) end
		local scanRad = isBossWp and math.max(C.wpScanRadius or 300, 1200) or (C.wpScanRadius or 300)
		local m1, _, r1 = nearestEnemy(wpPos, scanRad, false)
		local h1 = m1 and (m1:FindFirstChildOfClass("Humanoid") or m1:FindFirstChildWhichIsA("Humanoid", true))
		if m1 and isHutanTarget(m1) and r1 and h1 and h1.Health > 0 then
			S.hwp.delayUntil = 0; S.hwp.delayReason = ""; S.hwp.clearedAt = nil; S.activeModel = m1; S.activePart = r1
			if remGui == 1 then S.hwp.armedLast = true; S.hwp.lastEnemyModel = m1; S.hwp.lastEnemyHum = h1 end
			updHeight(m1); F.expandHb(m1); tpPos(hrp, r1.Position)
			local uf = tryUlt()
			setStatus(string.format("[Hutan %s/%d] %s (%.0fm)\nTool: %s | Atas: %d%s%s", wpLabel, tot, m1.Name, (hrp.Position - r1.Position).Magnitude, tool and tool.Name or "None", C.h, uf and " | ULT:R" or "", dodged and " | DODGE" or ""))
			triggerAttack(tool); return
		end
		S.activeModel = nil; S.activePart = nil; updHeight(nil); F.clearHb(); logTpDelay("HOLD", dLeft, dReason)
		setStatus(string.format("Hutan %s/%d | %s -> Jeda TP %.1fd", wpLabel, tot, dReason, dLeft)); return
	end

	local em, er, eh = nil, nil, nil
	if S.activeModel and S.activeModel.Parent and isHutanTarget(S.activeModel) and not isPlayerModel(S.activeModel) and not isExcluded(S.activeModel) then
		local ch, cr = S.activeModel:FindFirstChildOfClass("Humanoid") or S.activeModel:FindFirstChildWhichIsA("Humanoid", true), targetRoot(S.activeModel)
		if ch and ch.Health > 0 and cr and cr.Parent and (hrp.Position - cr.Position).Magnitude <= 650 then em, er, eh = S.activeModel, cr, ch end
	end
	if not em then
		local scanRad = isBossWp and math.max(C.wpScanRadius or 300, 900) or C.wpScanRadius
		local fm, _, fr = nearestEnemy(wpPos, scanRad, false)
		local fh = fm and (fm:FindFirstChildOfClass("Humanoid") or fm:FindFirstChildWhichIsA("Humanoid", true))
		if fm and isHutanTarget(fm) and fr and fh and fh.Health > 0 then em, er, eh = fm, fr, fh end
	end
	if em and isHutanTarget(em) and er and eh and eh.Health > 0 then
		S.hwp.clearedAt = nil; S.activeModel = em; S.activePart = er
		if remGui == 1 then S.hwp.armedLast = true; S.hwp.lastEnemyModel = em; S.hwp.lastEnemyHum = eh end
		updHeight(em); F.expandHb(em); tpPos(hrp, er.Position)
		local uf = tryUlt()
		setStatus(string.format("[Hutan %s/%d] %s (%.0fm)\nTool: %s | Atas: %d%s%s", wpLabel, tot, em.Name, (hrp.Position - er.Position).Magnitude, tool and tool.Name or "None", C.h, uf and " | ULT:R" or "", dodged and " | DODGE" or ""))
		triggerAttack(tool); return
	end

	S.activeModel = nil; S.activePart = nil; updHeight(nil); F.clearHb()
	if (hrp.Position - wpPos).Magnitude > C.wpArriveDist then
		S.hwp.clearedAt = nil; tpPos(hrp, wpPos)
		setStatus(string.format("[Hutan] TP %s/%d", wpLabel, tot)); return
	end
	local now = os.clock(); S.hwp.clearedAt = S.hwp.clearedAt or now; local waited = now - S.hwp.clearedAt
	if waited < C.wpClearDelay then
		setStatus(string.format("[Hutan] %s/%d bersih -> Lanjut %.1fd", wpLabel, tot, math.max(0.1, C.wpClearDelay - waited))); return
	end
	S.hwp.clearedAt = nil
	if S.hwp.index < tot then
		S.hwp.index += 1; S.hwp.lastVisited = S.hwp.index; S.hwp.savedIndex = S.hwp.index
		local nxtLabel = (S.hwp.index == tot) and "Boss" or tostring(S.hwp.index)
		tpPos(hrp, list[S.hwp.index])
		setStatus(string.format("[Hutan] Lanjut ke %s/%d", nxtLabel, tot))
	else
		resetHutanRoute(1, true); tpPos(hrp, list[1])
		setStatus(string.format("[Hutan] Rute %d/%d selesai -> Ulang 1/%d", tot, tot, tot))
	end
end

local function stepWp(hrp, tool, dodged)
	local atkAllowed = canAttackHijau()
	if atkAllowed and (checkDurgaPostLogic(hrp, tool, dodged) or isWaitingDungeonReset() or S.durgaDefeated) then return end
	local tot = #C.waypoints
	if S.wp.index < 1 or S.wp.index > tot then resetRoute(S.wp.savedIndex or 1, false) end
	local wpPos = C.waypoints[S.wp.index]; if not wpPos then return end
	S.wp.lastVisited = S.wp.index; S.wp.savedIndex = S.wp.index
	local sm, sh = findSrigala(not atkAllowed)
	if sm and sh and sh.Health > 0 then
		if not S.srigala.resumeIndex then S.srigala.resumeIndex = S.wp.savedIndex or S.wp.lastVisited or S.wp.index or 1 end
		S.srigala.model = sm; S.srigala.hum = sh; S.wp.clearedAt = nil; S.wp.delayUntil = 0; S.wp.delayReason = ""
		local sr = targetRoot(sm)
		if sr and sr.Parent then
			S.activeModel = sm; S.activePart = sr; updHeight(sm); F.expandHb(sm); tpPos(hrp, sr.Position)
			local uf = tryUlt()
			setStatus(string.format("[Stop Next WP | %s] Titik %d/%d (%.0fm)\nTool: %s | Atas: %d%s%s", sm.Name, S.srigala.resumeIndex, tot, (hrp.Position - sr.Position).Magnitude, tool and tool.Name or "None", C.h, uf and " | ULT:R" or "", dodged and " | DODGE" or ""))
			triggerAttack(tool)
		end
		return
	elseif S.srigala.model ~= nil or S.srigala.resumeIndex ~= nil then
		local resIdx = math.clamp(S.srigala.resumeIndex or S.wp.savedIndex or S.wp.index or 1, 1, tot)
		S.srigala.model = nil; S.srigala.hum = nil; S.srigala.resumeIndex = nil
		if S.activeModel and isSrigala(S.activeModel) then S.activeModel = nil; S.activePart = nil end
		F.clearHb(); updHeight(nil); S.wp.index = resIdx; S.wp.savedIndex = resIdx; S.wp.lastVisited = resIdx; S.wp.clearedAt = nil
		if C.waypoints[resIdx] then tpPos(hrp, C.waypoints[resIdx]) end
		setStatus(string.format("Srigala kalah -> Lanjut TP waypoint Titik %d/%d", resIdx, tot)); return
	end

	if not atkAllowed then
		S.activeModel = nil; S.activePart = nil; S.wp.armedLast = false; S.wp.lastEnemyModel = nil; S.wp.lastEnemyHum = nil; updHeight(nil); F.clearHb()
		if (hrp.Position - wpPos).Magnitude > C.wpArriveDist then S.wp.clearedAt = nil; tpPos(hrp, wpPos); setStatus(string.format("[Atk OFF | WP Only] TP Titik %d/%d", S.wp.index, tot)); return end
		local now = os.clock(); S.wp.clearedAt = S.wp.clearedAt or now; local waited = now - S.wp.clearedAt
		if waited < C.wpClearDelay then setStatus(string.format("[Atk OFF | WP Only] Titik %d/%d -> Lanjut %.1fd", S.wp.index, tot, math.max(0.1, C.wpClearDelay - waited))); return end
		S.wp.clearedAt = nil
		if S.wp.index < tot then S.wp.index += 1; S.wp.lastVisited = S.wp.index; S.wp.savedIndex = S.wp.index; tpPos(hrp, C.waypoints[S.wp.index]); setStatus(string.format("[Atk OFF | WP Only] Lanjut ke Titik %d/%d", S.wp.index, tot))
		else resetRoute(1, true); tpPos(hrp, C.waypoints[1]); setStatus(string.format("[Atk OFF | WP Only] Rute %d/%d selesai -> Ulang Titik 1/%d", tot, tot, tot)) end
		return
	end

	local remGui = getRemEnemiesGui()
	trackLastEnemy(remGui, S.activeModel, S.activeModel and (S.activeModel:FindFirstChildOfClass("Humanoid") or S.activeModel:FindFirstChildWhichIsA("Humanoid", true)))
	if checkDurgaPostLogic(hrp, tool, dodged) or isWaitingDungeonReset() or S.durgaDefeated then return end

	local dLeft, dReason = getTpDelayLeft()
	if dLeft > 0 then
		if (os.clock() - (S.lastEnemyCache or 0)) >= 0.4 then getEnemies(true) end
		local m1, _, r1 = nearestEnemy(wpPos, math.max(C.wpScanRadius or 300, 1200), false)
		local h1 = m1 and (m1:FindFirstChildOfClass("Humanoid") or m1:FindFirstChildWhichIsA("Humanoid", true))
		if m1 and r1 and h1 and h1.Health > 0 then
			S.wp.delayUntil = 0; S.wp.delayReason = ""; S.wp.clearedAt = nil; S.activeModel = m1; S.activePart = r1
			if isDurga(m1) then S.lastDurgaModel = m1 end
			if remGui == 1 or isDurga(m1) then S.wp.armedLast = true; S.wp.lastEnemyModel = m1; S.wp.lastEnemyHum = h1 end
			updHeight(m1); F.expandHb(m1); tpPos(hrp, r1.Position)
			local uf = tryUlt()
			setStatus(string.format("[Titik %d/%d] %s (%.0fm)\nTool: %s | Atas: %d%s%s", S.wp.index, tot, m1.Name, (hrp.Position - r1.Position).Magnitude, tool and tool.Name or "None", C.h, uf and " | ULT:R" or "", dodged and " | DODGE" or ""))
			triggerAttack(tool); return
		end
		S.activeModel = nil; S.activePart = nil; updHeight(nil); F.clearHb(); logTpDelay("HOLD", dLeft, dReason); setStatus(string.format("Titik %d/%d | %s -> Jeda TP %.1fd", S.wp.index, tot, dReason, dLeft)); return
	end

	local em, er, eh = nil, nil, nil
	if S.activeModel and S.activeModel.Parent and not isPlayerModel(S.activeModel) and not isExcluded(S.activeModel) then
		local ch, cr = S.activeModel:FindFirstChildOfClass("Humanoid") or S.activeModel:FindFirstChildWhichIsA("Humanoid", true), targetRoot(S.activeModel)
		if ch and ch.Health > 0 and cr and cr.Parent and (hrp.Position - cr.Position).Magnitude <= 650 then em, er, eh = S.activeModel, cr, ch end
	end
	if not em then
		local fm, _, fr = nearestEnemy(wpPos, C.wpScanRadius, false)
		local fh = fm and (fm:FindFirstChildOfClass("Humanoid") or fm:FindFirstChildWhichIsA("Humanoid", true))
		if fm and fr and fh and fh.Health > 0 then em, er, eh = fm, fr, fh end
	end
	if em and er and eh and eh.Health > 0 then
		S.wp.clearedAt = nil; S.activeModel = em; S.activePart = er
		if isDurga(em) then S.lastDurgaModel = em end
		if remGui == 1 or isDurga(em) then S.wp.armedLast = true; S.wp.lastEnemyModel = em; S.wp.lastEnemyHum = eh end
		updHeight(em); F.expandHb(em); tpPos(hrp, er.Position)
		local uf = tryUlt()
		setStatus(string.format("[Titik %d/%d] %s (%.0fm)\nTool: %s | Atas: %d%s%s", S.wp.index, tot, em.Name, (hrp.Position - er.Position).Magnitude, tool and tool.Name or "None", C.h, uf and " | ULT:R" or "", dodged and " | DODGE" or ""))
		triggerAttack(tool); return
	end
	S.activeModel = nil; S.activePart = nil; updHeight(nil); F.clearHb()
	if isDurgaDefeatedCtx(hrp, S.lastDurgaModel, remGui) then triggerDurgaDefeatedFlow(hrp, "Bathari Durga kalah"); return end
	if isWaitingDungeonReset() or S.durgaDefeated then return end
	if (hrp.Position - wpPos).Magnitude > C.wpArriveDist then S.wp.clearedAt = nil; tpPos(hrp, wpPos); setStatus(string.format("TP Titik %d/%d", S.wp.index, tot)); return end
	local now = os.clock(); S.wp.clearedAt = S.wp.clearedAt or now; local waited = now - S.wp.clearedAt
	if waited < C.wpClearDelay then setStatus(string.format("Titik %d/%d bersih -> Lanjut %.1fd", S.wp.index, tot, math.max(0.1, C.wpClearDelay - waited))); return end
	S.wp.clearedAt = nil
	if S.wp.index < tot then S.wp.index += 1; S.wp.lastVisited = S.wp.index; S.wp.savedIndex = S.wp.index; tpPos(hrp, C.waypoints[S.wp.index]); setStatus(string.format("Lanjut ke Titik %d/%d", S.wp.index, tot))
	else resetRoute(1, true); tpPos(hrp, C.waypoints[1]); setStatus(string.format("Rute %d/%d selesai -> Ulang Titik 1/%d", tot, tot, tot)) end
end

local function resetRuntime()
	S.activeModel = nil; S.activePart = nil; S.lastExpandedModel = nil; S.lastHealth = nil
	S.wp.delayUntil = 0; S.wp.delayReason = ""; S.wp.armedLast = false; S.wp.lastEnemyModel = nil; S.wp.lastEnemyHum = nil
	S.hwp.delayUntil = 0; S.hwp.delayReason = ""; S.hwp.armedLast = false; S.hwp.lastEnemyModel = nil; S.hwp.lastEnemyHum = nil
	S.srigala.model = nil; S.srigala.hum = nil; S.srigala.resumeIndex = nil
	S.kumbaWatch.model = nil; S.kumbaWatch.hum = nil; S.kumbaWatch.root = nil; S.kumbaWatch.lastAksi = nil; S.kumbaWatch.lastAksiDur = nil; S.kumbaWatch.lastCombo = 0
	local _, hrp = getChar()
	if hrp and hrp.Parent then hrp.Anchored = false end
	if nearSpawn(hrp) and not isWaitingDungeonReset() then F.resetOnSpawn() end
	S.lastEnemyCache = 0; S.lastFallbackScan = 0; updHeight(nil)
end

local function clearActive()
	S.activeModel = nil; S.activePart = nil; S.lastHealth = nil
	local char, hrp = getChar()
	if hrp and hrp.Parent then hrp.Anchored = false end
	updHeight(nil); setFarmCollide(char, false); F.clearHb()
end

local function validBatch(e, pos)
	local maxDist = getDetectRadius()
	return e and e.model and e.model.Parent and not isPlayerModel(e.model)
		and e.hum and e.hum.Parent and e.hum.Health > 0
		and e.root and e.root.Parent and isHutanAllowed(e)
		and (not pos or (pos - e.root.Position).Magnitude <= maxDist)
end
local function resetBatch() S.batch.locked = false; S.batch.currentModel = nil; table.clear(S.batch.queue) end

local function pruneBatch(pos)
	local alive, still = {}, false
	for _, e in ipairs(S.batch.queue) do if validBatch(e, pos) then table.insert(alive, e); if e.model == S.batch.currentModel then still = true end end end
	S.batch.queue = alive; if not still then S.batch.currentModel = nil end; if #S.batch.queue == 0 then S.batch.locked = false; S.batch.currentModel = nil end
end

local function hasHigherHutanSalyaFromList(list, pos, curModel)
	if isModeHutan() or not C.prioPrabuSalya or not list then return false end
	for _, e in ipairs(list) do if e.isPrabuSalya and validBatch(e, pos) and e.model ~= curModel then return true end end
	return false
end

local function farmStep(char, hrp, hum)
	if not char or not hrp or not hum or hum.Health <= 0 then
		if S.running and not S.deadFlagged then S.deadFlagged = true; beginRespawnEquipHold("Karakter mati -> Tunggu hidup & equip weapon", C.respawnEquipDelay) end
		resetBatch(); clearActive(); setStatus("Waiting character..."); return
	end
	if not canAttackPvp() then clearPvpTarget() end
	clearHutanSalyaTarget(); clearHijauNonSrigalaTargetWhenOff()
	setFarmCollide(char, true); antiFling(hrp, hum)
	local waitLeft, waitReason = getRespawnWaitLeft()
	if waitLeft > 0 then local eqTool = F.equipSlot1Guarded(char, hum); setStatus(string.format("%s (%.1fd) | Tool: %s", waitReason, waitLeft, eqTool and eqTool.Name or "None")); return end
	if handleSpawn(hrp, hum) then return end
	if S.lastHealth == nil then S.lastHealth = hum.Health end
	local dodged = tryDodge(hrp, hum)
	local needWeapon = not isModeHijau() or canAttackHijau() or (findSrigala(false) ~= nil) or canAttackPvp()
	local tool = needWeapon and F.equipSlot1Guarded(char, hum) or char:FindFirstChildOfClass("Tool")
	if canAttackPvp() then
		local pvpChar, pvpRoot, pvpHum = getNearestPvpPlayer(hrp)
		if pvpChar and pvpRoot and pvpHum and pvpHum.Health > 0 then
			S.activeModel = pvpChar; S.activePart = pvpRoot; updHeight(nil); F.expandHb(pvpChar); tpPos(hrp, pvpRoot.Position, true)
			local uf = tryUlt()
			setStatus(string.format("[PVP ON] %s (%.0fm)\nTool: %s | Atas: %d%s%s", pvpChar.Name, (hrp.Position - pvpRoot.Position).Magnitude, tool and tool.Name or "None", C.h, uf and " | ULT:R" or "", dodged and " | DODGE" or ""))
			triggerAttack(tool); return
		end
	else
		clearPvpTarget()
	end
	if isModeHijau() then
		if canAttackHijau() and (isWaitingDungeonReset() or S.durgaDefeated) and checkDurgaPostLogic(hrp, tool, dodged) then return end
		stepWp(hrp, tool, dodged); return
	end
	if isModeHutan() then
		stepHutanWp(hrp, tool, dodged); return
	end
	if (isWaitingDungeonReset() or S.durgaDefeated) and checkDurgaPostLogic(hrp, tool, dodged) then return end
	local pos = hrp.Position; pruneBatch(pos)
	local needScan = (not S.batch.locked and #S.batch.queue == 0) or (not isModeHutan() and C.prioPrabuSalya)
	local enemies = needScan and getEnemies(false) or M.enemyCache
	if hasHigherHutanSalyaFromList(enemies, pos, S.batch.currentModel) then resetBatch() end
	if not S.batch.locked and #S.batch.queue == 0 then
		local cand = {}
		for _, e in ipairs(enemies) do
			if validBatch(e, pos) then table.insert(cand, { model = e.model, hum = e.hum, root = e.root, dist = (pos - e.root.Position).Magnitude, isPrabuSalya = e.isPrabuSalya, isButoPrabuSalya = e.isButoPrabuSalya, isKumbakarna = e.isKumbakarna, isIndrajit = e.isIndrajit, isSrigala = e.isSrigala, isDurga = e.isDurga }) end
		end
		table.sort(cand, function(a, b)
			if a.isDurga ~= b.isDurga then return a.isDurga end
			if not isModeHutan() and C.prioPrabuSalya and a.isPrabuSalya ~= b.isPrabuSalya then return a.isPrabuSalya end
			if C.prioKumbakarna and a.isKumbakarna ~= b.isKumbakarna then return a.isKumbakarna end
			if C.prioIndrajit and a.isIndrajit ~= b.isIndrajit then return a.isIndrajit end
			if C.prioSrigala and a.isSrigala ~= b.isSrigala then return a.isSrigala end
			return a.dist < b.dist
		end)
		S.batch.queue = cand; S.batch.locked = (#cand > 0); S.batch.currentModel = cand[1] and cand[1].model or nil
	end
	local ch = S.batch.queue[1]
	if ch and ch.hum and ch.hum.Health > 0 then
		S.batch.currentModel = ch.model; S.activeModel = ch.model; S.activePart = ch.root
		if isKumbakarnaBoss(ch.model) then hookKumbakarnaWatch(ch.model) end
		updHeight(ch.model); F.expandHb(ch.model); tpPos(hrp, ch.root.Position); local uf = tryUlt()
		local tagSalya = (not isModeHutan() and ch.isPrabuSalya) and (ch.isButoPrabuSalya and " [Buto Prabu Salya]" or " [Prabu Salya]") or ""
		setStatus(string.format("[Scan Stop | Sisa:%d]%s %s (%.0fm)\nTool: %s | Atas: %d%s%s", #S.batch.queue, tagSalya, ch.model.Name, (pos - ch.root.Position).Magnitude, tool and tool.Name or "None", C.h, uf and " | ULT:R" or "", dodged and " | DODGE" or ""))
		triggerAttack(tool)
	else
		pruneBatch(pos); S.activeModel = nil; S.activePart = nil; updHeight(nil); F.clearHb(); tryUlt()
		setStatus(string.format("%s%s", "Cari Kumbakarna/Indrajit (Tengah)", dodged and " | DODGE" or ""))
	end
end

local function hookChar(nc)
	for _, c in ipairs(M.charConn) do pcall(function() c:Disconnect() end) end; table.clear(M.charConn)
	if not nc then return end
	local humInit = nc:FindFirstChildOfClass("Humanoid") or nc:WaitForChild("Humanoid", 10)
	if humInit then table.insert(M.charConn, humInit.Died:Connect(function() if not S.closed and S.running then S.deadFlagged = true; beginRespawnEquipHold("Karakter mati -> Tunggu hidup & equip weapon", C.respawnEquipDelay) end end)) end
	table.insert(M.charConn, nc.ChildAdded:Connect(function(ch)
		if S.closed or not ch:IsA("Tool") then return end
		if isBowTool(ch) and S.running then
			task.defer(function()
				local bp = player:FindFirstChild("Backpack")
				if not S.closed and S.running and ch.Parent == nc and bp then pcall(function() ch.Parent = bp end) end
				local h = nc:FindFirstChildOfClass("Humanoid")
				if h and h.Health > 0 then F.equipSlot1Guarded(nc, h) end
			end)
		elseif not isBowTool(ch) then S.lockedSlot1 = ch.Name; C.slot1Weapon = ch.Name end
	end))
end

F.toggleFarm = function()
	if S.closed then return end
	S.running = not S.running
	if S.running then
		clearRespawnHold()
		local idx = math.clamp(S.wp.savedIndex or S.wp.lastVisited or S.wp.index or 1, 1, #C.waypoints)
		S.wp.index = idx; S.wp.savedIndex = idx; S.wp.lastVisited = idx; S.wp.clearedAt = nil
		local hIdx = math.clamp(S.hwp.savedIndex or S.hwp.lastVisited or S.hwp.index or 1, 1, #C.hutanWaypoints)
		S.hwp.index = hIdx; S.hwp.savedIndex = hIdx; S.hwp.lastVisited = hIdx; S.hwp.clearedAt = nil
		S.elapsed = 0; S.lastTick = os.clock()
		resetBatch(); resetRuntime(); setFarmCollide(player.Character, true); scanEnemies(true)
		local chInit, _, humInit = getChar()
		if chInit and humInit and (not isModeHijau() or canAttackHijau() or findSrigala(false) ~= nil) then F.equipSlot1Guarded(chInit, humInit) end
		F.syncAllUI(); F.renderStatus()
		task.spawn(function()
			while S.running and not S.closed do
				local ok, err = pcall(function()
					local ch, hrp, hum = getChar()
					if ch and hrp and hum then farmStep(ch, hrp, hum)
					elseif S.deadFlagged or S.respawnWaitUntil > os.clock() then local wLeft, wReason = getRespawnWaitLeft(); setStatus(string.format("%s (%.1fd)", wReason ~= "" and wReason or "Menunggu respawn", math.max(0.1, wLeft)))
					else resetBatch(); clearActive(); setStatus("Waiting character...") end
					F.renderStatus()
				end)
				if not ok then setStatus("Loop recover: " .. tostring(err):sub(1, 32)) end
				task.wait(0.35)
			end
			clearRespawnHold(); resetBatch(); tickDur(); clearActive(); setStatus("Status: Idle")
		end)
	else
		clearRespawnHold(); saveWpProg(); resetBatch(); tickDur(); F.syncAllUI(); clearActive()
		local saveTag = isModeHutan() and string.format("Hutan %s/%d", (S.hwp.savedIndex == #C.hutanWaypoints) and "Boss" or tostring(S.hwp.savedIndex), #C.hutanWaypoints) or string.format("Titik %d/%d", S.wp.savedIndex, #C.waypoints)
		setStatus(string.format("Status: Idle (Save %s)", saveTag))
	end
end

F.togglePvp = function()
	if S.closed or isModeHutan() then return end
	S.pvpAttack = not S.pvpAttack; F.syncAllUI(); syncPvp(true)
	if S.pvpAttack then setStatus(S.pvpStatus == "ON" and "Serang Player (PVP): ON" or "Serang Player (PVP): ON (Menunggu status PVP sistem ON)")
	else clearPvpTarget(); F.clearHb(); setStatus("Serang Player (PVP): OFF") end
end

F.toggleHijauAtk = function()
	if S.closed then return end
	S.hijauAttack = not S.hijauAttack; F.syncAllUI(); clearHijauNonSrigalaTargetWhenOff()
	setStatus(S.hijauAttack and "Hijau Atk: ON (WP + Semua Musuh)" or "Hijau Atk: OFF (WP Only, Atk Srigala)")
end

onClick(UI.tabHijau, function() selectTab("Hijau") end)
onClick(UI.tabTengah, function() selectTab("Tengah") end)
onClick(UI.tabHutan, function() selectTab("Hutan") end)
onClick(UI.tabTools, function() selectTab("Tools") end)
onClick(UI.teleHutanBtn, function() teleToDungeonHutan() end)
onClick(UI.teleSimaBtn, function() teleToArenaSima() end)
onClick(UI.resetUiBtn, function()
	if not S.closed then
		F.resetUiPositions()
		setStatus("Posisi panel UI direset ke default.")
	end
end)
onClick(UI.miniBtn, function()
	if not S.closed then
		S.minimizedMode = true
		UI.frame.Visible = false
		UI.restoreBtn.Visible = true
		F.renderStatus()
		F.refreshHist()
		applySavedPanelPositions(true, true)
	end
end)

onClick(UI.restoreBtn, function()
	if not S.closed then
		S.minimizedMode = false
		UI.restoreBtn.Visible = false
		UI.miniFrame.Visible = false
		UI.histFrame.Visible = false
		syncPageHeights()
		centerMain()
		UI.frame.Visible = true
	end
end)
onClick(UI.closeBtn, function()
	if S.closed then return end
	tickDur(); clearRespawnHold(); resetBatch(); S.closed = true; S.running = false; S.activeModel = nil; S.activePart = nil; S.minimizedMode = false
	setFarmCollide(player.Character, false); F.clearHb(); if S.fpsEnabled then F.applyFps(false) end
	for _, lst in ipairs({ M.charConn, M.conn, M.afkConn }) do for _, c in ipairs(lst) do pcall(function() c:Disconnect() end) end; table.clear(lst) end
	pcall(function() UI.gui:Destroy() end)
end)
onClick(UI.histBtn, function()
	if not S.closed then
		UI.histFrame.Visible = not UI.histFrame.Visible
		if UI.histFrame.Visible then
			if not S.minimizedMode then
				applyPanelPos(UI.histFrame, S.histPos, "hist")
			end
			F.refreshHist()
		end
	end
end)
onClick(UI.histClose, function() UI.histFrame.Visible = false end)

for _, b in ipairs({ UI.hMinusHijau, UI.hMinusTengah, UI.hMinusHutan }) do
	onClick(b, function() local v = math.clamp((C.dynH and C.savedH or C.h) - 1, 1, 24); C.savedH = v; if not C.dynH then C.h = v; syncH() end end)
end
for _, b in ipairs({ UI.hPlusHijau, UI.hPlusTengah, UI.hPlusHutan }) do
	onClick(b, function() local v = math.clamp((C.dynH and C.savedH or C.h) + 1, 1, 24); C.savedH = v; if not C.dynH then C.h = v; syncH() end end)
end

onClick(UI.saveCfg, function() if S.closed then return end; local nm = UI.cfgBox.Text:gsub("^%s+", ""):gsub("%s+$", ""); if nm == "" then setStatus("Nama config kosong."); return end; M.cfgs.items[nm] = packCfg(); M.cfgs.activeName = nm; S.selectedConfig = nm; saveCfgs(); F.refreshCfgs(); setStatus("Config disimpan: " .. nm) end)
onClick(UI.editCfg, function() if S.closed then return end; local nm = UI.cfgBox.Text:gsub("^%s+", ""):gsub("%s+$", ""); if nm == "" then setStatus("Isi nama config."); return end; if S.selectedConfig and M.cfgs.items[S.selectedConfig] and S.selectedConfig ~= nm then M.cfgs.items[S.selectedConfig] = nil end; M.cfgs.items[nm] = packCfg(); M.cfgs.activeName = nm; S.selectedConfig = nm; saveCfgs(); F.refreshCfgs(); setStatus("Config di-edit: " .. nm) end)
onClick(UI.delCfg, function()
	if S.closed then return end; local tgt = UI.cfgBox.Text:gsub("^%s+", ""):gsub("%s+$", ""); if tgt == "" then tgt = S.selectedConfig end
	if not tgt or not M.cfgs.items[tgt] then setStatus("Config tidak ditemukan."); return end; M.cfgs.items[tgt] = nil
	local rem = {}; for k in pairs(M.cfgs.items) do table.insert(rem, k) end; table.sort(rem)
	if #rem > 0 then S.selectedConfig = rem[1]; M.cfgs.activeName = rem[1]; UI.cfgBox.Text = rem[1]; applyCfg(M.cfgs.items[rem[1]]) else S.selectedConfig = "Default"; M.cfgs.activeName = "Default"; UI.cfgBox.Text = "Default"; M.cfgs.items["Default"] = packCfg() end
	saveCfgs(); F.refreshCfgs(); setStatus("Config dihapus: " .. tgt)
end)

if player.Character then hookChar(player.Character) end
table.insert(M.conn, Players.PlayerAdded:Connect(function() if not S.closed and F.renderStatus then F.renderStatus() end end))
table.insert(M.conn, Players.PlayerRemoving:Connect(function() if not S.closed and F.renderStatus then F.renderStatus() end end))
table.insert(M.conn, Workspace:GetAttributeChangedSignal("PvP"):Connect(function() if not S.closed then syncPvp(true) end end))
table.insert(M.conn, player.CharacterAdded:Connect(function(nc)
	S.collisionDisabled = false; table.clear(M.savedCollide); resetBatch(); hookChar(nc)
	task.spawn(function()
		local hrp, hum = nc:WaitForChild("HumanoidRootPart", 10), nc:FindFirstChildOfClass("Humanoid") or nc:WaitForChild("Humanoid", 10)
		if hrp and not S.closed then
			resetRuntime()
			if S.running then
				beginRespawnEquipHold("Karakter hidup -> Jeda equip weapon sebelum lawan", C.respawnEquipDelay)
				if hum and (not isModeHijau() or canAttackHijau() or findSrigala(false) ~= nil) then
					for _ = 1, 5 do
						task.wait(0.35)
						if S.closed or not S.running or not nc.Parent or hum.Health <= 0 then break end
						F.equipSlot1Guarded(nc, hum)
						local curTool = nc:FindFirstChildOfClass("Tool")
						if curTool and not isBowTool(curTool) then break end
					end
				end
			end
		end
	end)
	syncPvp(true)
end))

table.insert(M.conn, Workspace.DescendantAdded:Connect(function(d)
	if S.closed then return end
	if d:IsA("Humanoid") then
		local m = (d.Parent and d.Parent:IsA("Model")) and d.Parent or findEnemyAnc(d)
		if m and m ~= player.Character and not Players:GetPlayerFromCharacter(m) and not isExcluded(m, d) then
			M.trackedHum[m] = d; if isDurga(m) and not isModeHutan() then S.lastDurgaModel = m end; if isKumbakarnaBoss(m) then hookKumbakarnaWatch(m) end
			if not isModeHutan() and C.prioPrabuSalya and isPrabuSalya(m) then S.lastEnemyCache = 0; resetBatch() end
		end
	elseif d:IsA("Model") and not Players:GetPlayerFromCharacter(d) then
		local h = d:FindFirstChildOfClass("Humanoid")
		if h and h.Health > 0 and not isExcluded(d, h) then
			M.trackedHum[d] = h; if isDurga(d) and not isModeHutan() then S.lastDurgaModel = d end; if isKumbakarnaBoss(d) then hookKumbakarnaWatch(d) end
			if not isModeHutan() and C.prioPrabuSalya and isPrabuSalya(d) then S.lastEnemyCache = 0; resetBatch() end
		end
	end
end))

table.insert(M.conn, RunService.Heartbeat:Connect(function()
	if S.closed then return end
	local now = os.clock()
	if S.running then tickDur() end
	if (now - S.perf.lastHbLight) >= 0.15 then S.perf.lastHbLight = now; syncPvp(false) end
	local _, hrp, hum = getChar(); if not hrp or not hum or getRespawnWaitLeft() > 0 then return end
	if not canAttackPvp() then clearPvpTarget() end
	clearHutanSalyaTarget(); clearHijauNonSrigalaTargetWhenOff()
	if isWaitingDungeonReset() and nearSpawn(hrp) then F.resetOnSpawn(); S.spawnResetDone = true end
	if S.running then antiFling(hrp, hum); if handleSpawn(hrp, hum) then return end else return end
	if (now - S.lastHbDodge) >= 0.25 then S.lastHbDodge = now; tryDodge(hrp, hum) end
	if S.activeModel and S.activeModel.Parent and S.activePart and S.activePart.Parent then
		if (isPlayerModel(S.activeModel) and not canAttackPvp()) or (isModeHutan() and (isPrabuSalya(S.activeModel) or not isHutanTarget(S.activeModel))) or (isModeHijau() and not canAttackHijau() and not isSrigala(S.activeModel)) then
			clearPvpTarget(); clearHutanSalyaTarget(); clearHijauNonSrigalaTargetWhenOff(); return
		end
		local ah = S.activeModel:FindFirstChildOfClass("Humanoid") or S.activeModel:FindFirstChildWhichIsA("Humanoid", true)
		if ah and ah.Health > 0 and (not isModeHutan() or isHutanTarget(S.activeModel)) then
			updHeight(S.activeModel)
			if not isWaitingDungeonReset() or (isPlayerModel(S.activeModel) and canAttackPvp()) then tpPos(hrp, S.activePart.Position, isPlayerModel(S.activeModel) and canAttackPvp()) end
		else
			local wasSrigala, remGui = isSrigala(S.activeModel), getRemEnemiesGui()
			if wasSrigala and S.srigala.resumeIndex then
				local resIdx = math.clamp(S.srigala.resumeIndex, 1, #C.waypoints)
				S.srigala.model = nil; S.srigala.hum = nil; S.srigala.resumeIndex = nil
				S.wp.index = resIdx; S.wp.savedIndex = resIdx; S.wp.lastVisited = resIdx; S.wp.clearedAt = nil
			elseif (not isModeHijau() or canAttackHijau()) and not S.spawnResetDone and isDurgaDefeatedCtx(hrp, S.activeModel, remGui) then
				triggerDurgaDefeatedFlow(hrp, "Bathari Durga kalah")
			elseif isModeHijau() and canAttackHijau() and S.wp.armedLast and not S.durgaDefeated and not isWaitingDungeonReset() then startTpDelay(C.tpDelayDur, "Musuh terakhir (1) kalah")
			elseif isModeHutan() and S.hwp.armedLast and not S.durgaDefeated and not isWaitingDungeonReset() then startTpDelay(C.tpDelayDur, "Musuh terakhir Hutan kalah") end
			S.activeModel = nil; S.activePart = nil; S.lastEnemyCache = 0; updHeight(nil)
		end
	else S.activeModel = nil; S.activePart = nil; updHeight(nil); hrp.Anchored = false end
end))

initAntiAfk()
task.spawn(scanEnemies)
xpcall(function()
	syncPageHeights(); loadCfgs(); S.mode = "Tengah"; selectTab("Tengah"); F.syncAllUI(); F.refreshCfgs()
	hookRewards(); F.refreshHist(); syncPvp(true); F.renderStatus(); centerMain()
	print("[BUTO-PVP] Sidebar Kiri + Switch UI + 4 Tab siap digunakan.")
end, function(err) warn("[BUTO-PVP] Init error: " .. tostring(err)) end)
