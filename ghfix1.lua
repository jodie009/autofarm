--!nocheck
pcall(function() print("[PVP-ONLY] Memulai skrip PVP Mobile 960x540...") end)

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local _, VIM = pcall(function() return game:GetService("VirtualInputManager") end)

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 15)

local C = {
	refW = 960, refH = 540, panelW = 210, minH = 112, maxH = 490,
	titleH = 24, cardGap = 4, hdrH = 16, btnH = 22, txtSz = 11,
	defMiniX = 10, defMiniY = 32,
	spawnPos = Vector3.new(0.0, 204.5, 0.0), simaPos = Vector3.new(0.0, 400.0, 4200.0),
	spawnRadius = 45, respawnEquipDelay = 2.0,
	defaultH = 9, savedH = 9, h = 9,
	slot1Weapon = "", kerisPos = Vector2.new(575, 415), ultPos = Vector2.new(305, 405),
	autoUlt = true, ultCd = 1.5, ultKey = Enum.KeyCode.R,
	detectRadius = 3500, expandHb = true, hbSize = Vector3.new(10, 10, 10),
	autoDodge = true, dodgeKey = Enum.KeyCode.Q, dodgeCd = 1.1,
	antiFling = true, maxLinVel = 65, maxAngVel = 12,
	cfgFile = "PvpAuto_Mobile960x540_Configs.json",
	kw = {
		veg = { "leaf", "leaves", "daun", "grass", "rumput", "bush", "semak", "foliage", "tree", "pohon", "plant", "tanaman", "vine", "fern", "flora", "weed", "moss", "lumut" },
		visual = { "effect", "efek", "vfx", "aura", "glow", "spark", "smoke", "asap", "debris", "puing", "rock", "batu", "flower", "bunga", "petal", "kelopak", "cloud", "awan", "dust", "debu", "ember", "magic", "sihir", "shockwave", "ring", "beam", "trail", "particle" },
	},
}

local S = {
	pvpEnabled = false, -- Toggle PVP ON / OFF
	closed = false, elapsed = 0, lastTick = nil,
	statusLine = "Status: PVP OFF", activeModel = nil, activePart = nil,
	lastSlotKey = 0, lastEquipTry = 0, lastUlt = 0, lastDodge = 0, lastHealth = nil, lockedSlot1 = nil,
	lastExpandedModel = nil, cachedUltRemote = nil, lastHbDodge = 0,
	selectedConfig = "Default",
	worldPvp = "UNKNOWN", pvpSource = "-", lastPvpLog = 0,
	minimizedMode = false, miniPos = Vector2.new(C.defMiniX, C.defMiniY),
	collisionDisabled = false, fpsEnabled = false, orig = {}, fpsQueue = {}, fpsQueueIdx = 1, fpsWorkerRunning = false,
	respawnWaitUntil = 0, respawnWaitReason = "", deadFlagged = false,
}

local S_PERF = { lastUltSearch = 0, lastHbLight = 0 }

local M = {
	conn = {}, charConn = {}, subCtrls = {}, expParts = {}, savedCollide = {},
	fpsEffects = {}, fpsVeg = {}, fpsMats = {},
	cfgs = { activeName = "Default", items = {} },
}

local UI, F = {}, {}

local function hasKw(low, list)
	if not low or low == "" then return false end
	for _, kw in ipairs(list) do if string.find(low, kw, 1, true) then return true end end
	return false
end

local function getChar()
	local c = player.Character
	if not c then return nil, nil, nil end
	local hrp = c:FindFirstChild("HumanoidRootPart")
	local hum = c:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		if hrp and hrp.Parent then hrp.Anchored = false end
		return nil, nil, nil
	end
	return c, hrp, hum
end

local function clearRespawnHold() S.respawnWaitUntil = 0; S.respawnWaitReason = ""; S.deadFlagged = false end

local function beginRespawnEquipHold(reason, delaySec)
	if S.closed or not S.pvpEnabled then return end
	S.respawnWaitUntil = os.clock() + math.max(0.5, tonumber(delaySec) or C.respawnEquipDelay or 2.0)
	S.respawnWaitReason = tostring(reason or "Menunggu respawn & equip weapon")
	S.activeModel = nil; S.activePart = nil
	local _, hrp = getChar()
	if hrp and hrp.Parent then hrp.Anchored = false end
end

local function getRespawnWaitLeft()
	if S.closed or not S.pvpEnabled then clearRespawnHold(); return 0, "" end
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

local function setStatus(txt)
	if type(txt) == "string" and txt ~= "" then S.statusLine = txt end
	if F.renderStatus then F.renderStatus() end
end

local function onClick(btn, fn)
	if not btn then return end
	btn.Active = true
	if btn:IsA("TextButton") or btn:IsA("ImageButton") then btn.AutoButtonColor = true end
	local busy = false
	table.insert(M.conn, btn.Activated:Connect(function()
		if busy then return end; busy = true; pcall(fn); task.delay(0.08, function() busy = false end)
	end))
end

local function getViewport()
	local cam = Workspace.CurrentCamera
	return cam and cam.ViewportSize or Vector2.new(C.refW, C.refH)
end

local function clampPanelPos(target, posPx)
	local vp = getViewport()
	local sz = target.AbsoluteSize
	local w = (sz.X > 0) and sz.X or C.panelW
	local h = (sz.Y > 0) and sz.Y or 120
	local maxX = math.max(4, vp.X - w - 4)
	local maxY = math.max(4, vp.Y - h - 4)
	return Vector2.new(math.floor(math.clamp(posPx.X, 4, maxX)), math.floor(math.clamp(posPx.Y, 4, maxY)))
end

local function applyPanelPos(target, posPx)
	if not target or not target.Parent then return Vector2.zero end
	local clamped = clampPanelPos(target, posPx)
	target.AnchorPoint = Vector2.new(0, 0)
	target.Position = UDim2.fromOffset(clamped.X, clamped.Y)
	S.miniPos = clamped
	return clamped
end

local function makeDraggable(handle, target)
	if not handle or not target then return end
	handle.Active = true
	local dragging, dragInput, dragStart, startTopLeft = false, nil, Vector2.zero, Vector2.zero

	table.insert(M.conn, handle.InputBegan:Connect(function(inp)
		if S.closed or not target.Visible then return end
		if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
		dragging = true
		dragInput = inp
		dragStart = Vector2.new(inp.Position.X, inp.Position.Y)
		startTopLeft = target.AbsolutePosition
		table.insert(M.conn, inp.Changed:Connect(function()
			if inp.UserInputState == Enum.UserInputState.End and dragInput == inp then
				dragging = false; dragInput = nil
				applyPanelPos(target, target.AbsolutePosition)
			end
		end))
	end))

	table.insert(M.conn, UserInputService.InputChanged:Connect(function(inp)
		if not dragging or inp ~= dragInput or S.closed then return end
		if inp.UserInputType ~= Enum.UserInputType.MouseMovement and inp.UserInputType ~= Enum.UserInputType.Touch then return end
		applyPanelPos(target, startTopLeft + (Vector2.new(inp.Position.X, inp.Position.Y) - dragStart))
	end))

	table.insert(M.conn, UserInputService.InputEnded:Connect(function(inp)
		if inp == dragInput then
			dragging = false; dragInput = nil
			applyPanelPos(target, target.AbsolutePosition)
		end
	end))
end

local function fmtHMS(sec)
	local t = math.max(0, math.floor(tonumber(sec) or 0))
	return string.format("%02d:%02d:%02d", math.floor(t / 3600), math.floor((t % 3600) / 60), t % 60)
end

local function getPlayerCount()
	local ok, list = pcall(function() return Players:GetPlayers() end)
	local cur = (ok and type(list) == "table") and #list or 1
	local maxP = tonumber(Players.MaxPlayers)
	return (maxP and maxP > 0) and string.format("%d/%d", cur, maxP) or tostring(cur)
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

local function tpPos(hrp, pos)
	if S.closed or not hrp or not hrp.Parent or typeof(pos) ~= "Vector3" or getRespawnWaitLeft() > 0 then return end
	local hOff = tonumber(C.h) or 9
	hrp.Anchored = false; hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.lookAt(pos + Vector3.new(0, hOff, 0), pos)
	hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
end

local function triggerAttack(tool)
	if tool then pcall(function() tool:Activate() end) end
	tapPos(C.kerisPos, true)
end

local function mountGui(sg)
	local gh = (typeof(gethui) == "function") and gethui() or nil
	for _, parent in ipairs({ playerGui, gh, game:GetService("CoreGui") }) do
		if parent then
			local ok = false
			pcall(function()
				local old = parent:FindFirstChild("PvpAutoGui")
				if old then old:Destroy() end
				sg.Parent = parent; ok = (sg.Parent == parent)
			end)
			if ok then return true end
		end
	end
	return false
end

UI.gui = Instance.new("ScreenGui")
UI.gui.Name = "PvpAutoGui"; UI.gui.ResetOnSpawn = false; UI.gui.IgnoreGuiInset = true
UI.gui.DisplayOrder = 2147483647; UI.gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; UI.gui.Enabled = true
if not mountGui(UI.gui) then return end

local function corner(inst, r) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 5); c.Parent = inst end
local function pad(inst, px, py)
	local p = Instance.new("UIPadding"); p.PaddingTop = UDim.new(0, py or 3); p.PaddingBottom = UDim.new(0, py or 3)
	p.PaddingLeft = UDim.new(0, px or 4); p.PaddingRight = UDim.new(0, px or 4); p.Parent = inst
end

UI.frame = Instance.new("Frame")
UI.frame.Size = UDim2.fromOffset(C.panelW, 180); UI.frame.AnchorPoint = Vector2.new(0.5, 0.5); UI.frame.Position = UDim2.new(0.5, 0, 0.5, 0)
UI.frame.BackgroundColor3 = Color3.fromRGB(24, 24, 32); UI.frame.BorderSizePixel = 0; UI.frame.Active = true; UI.frame.ZIndex = 10; UI.frame.Parent = UI.gui; corner(UI.frame, 6)

UI.titleBar = Instance.new("Frame")
UI.titleBar.Size = UDim2.new(1, 0, 0, C.titleH); UI.titleBar.BackgroundColor3 = Color3.fromRGB(58, 38, 48); UI.titleBar.BorderSizePixel = 0; UI.titleBar.ZIndex = 11; UI.titleBar.Parent = UI.frame; corner(UI.titleBar, 6)

UI.title = Instance.new("TextLabel")
UI.title.Size = UDim2.new(1, -40, 1, 0); UI.title.Position = UDim2.new(0, 6, 0, 0); UI.title.BackgroundTransparency = 1
UI.title.TextColor3 = Color3.fromRGB(255, 255, 255); UI.title.Text = "PVP Only Menu (960x540)"; UI.title.TextXAlignment = Enum.TextXAlignment.Left
UI.title.Font = Enum.Font.SourceSansBold; UI.title.TextSize = C.txtSz; UI.title.ZIndex = 12; UI.title.Parent = UI.titleBar

local function topBtn(txt, xOff, col)
	local b = Instance.new("TextButton"); b.Size = UDim2.fromOffset(16, C.titleH - 4); b.Position = UDim2.new(1, xOff, 0, 2)
	b.BackgroundColor3 = col; b.TextColor3 = Color3.fromRGB(255, 255, 255); b.Text = txt; b.Font = Enum.Font.SourceSansBold; b.TextSize = C.txtSz; b.ZIndex = 12; b.Parent = UI.titleBar; corner(b, 3); return b
end
UI.miniBtn = topBtn("-", -36, Color3.fromRGB(70, 74, 96)); UI.closeBtn = topBtn("X", -18, Color3.fromRGB(170, 50, 50))

UI.restoreBtn = Instance.new("TextButton")
UI.restoreBtn.Size = UDim2.fromOffset(72, 28); UI.restoreBtn.Position = UDim2.new(0.5, 0, 0, 8); UI.restoreBtn.AnchorPoint = Vector2.new(0.5, 0)
UI.restoreBtn.BackgroundColor3 = Color3.fromRGB(58, 38, 48); UI.restoreBtn.TextColor3 = Color3.fromRGB(255, 255, 255); UI.restoreBtn.Text = "PVP Menu"
UI.restoreBtn.Font = Enum.Font.SourceSansBold; UI.restoreBtn.TextSize = C.txtSz; UI.restoreBtn.Visible = false; UI.restoreBtn.ZIndex = 50; UI.restoreBtn.Parent = UI.gui; corner(UI.restoreBtn, 6)

local topY = C.titleH + 4
UI.mainContent = Instance.new("ScrollingFrame")
UI.mainContent.Size = UDim2.new(1, -6, 1, -(topY + 3)); UI.mainContent.Position = UDim2.new(0, 3, 0, topY)
UI.mainContent.BackgroundTransparency = 1; UI.mainContent.BorderSizePixel = 0; UI.mainContent.ScrollBarThickness = 3; UI.mainContent.ZIndex = 11; UI.mainContent.Parent = UI.frame
local mainLay = Instance.new("UIListLayout"); mainLay.Padding = UDim.new(0, C.cardGap); mainLay.SortOrder = Enum.SortOrder.LayoutOrder; mainLay.Parent = UI.mainContent

local function makeCard(titleTxt, expH, order, accCol, startExpanded)
	local colH, collapsed = C.hdrH + 6, (startExpanded ~= true)
	local card = Instance.new("Frame"); card.Size = UDim2.new(1, -2, 0, collapsed and colH or expH)
	card.BackgroundColor3 = Color3.fromRGB(34, 34, 45); card.BorderSizePixel = 0; card.LayoutOrder = order; card.ClipsDescendants = true; card.ZIndex = 12; card.Parent = UI.mainContent; corner(card, 5); pad(card, 4, 3)

	local hdr = Instance.new("TextLabel"); hdr.Size = UDim2.new(1, -20, 0, C.hdrH); hdr.BackgroundTransparency = 1; hdr.TextColor3 = accCol; hdr.Text = titleTxt
	hdr.TextXAlignment = Enum.TextXAlignment.Left; hdr.Font = Enum.Font.SourceSansBold; hdr.TextSize = C.txtSz; hdr.ZIndex = 13; hdr.Parent = card

	local btn = Instance.new("TextButton"); btn.Size = UDim2.fromOffset(16, C.hdrH); btn.Position = UDim2.new(1, -16, 0, 0)
	btn.BackgroundColor3 = Color3.fromRGB(56, 60, 78); btn.TextColor3 = Color3.fromRGB(255, 255, 255); btn.Text = collapsed and "+" or "-"
	btn.Font = Enum.Font.SourceSansBold; btn.TextSize = C.txtSz; btn.ZIndex = 14; btn.Parent = card; corner(btn, 3)

	local body = Instance.new("Frame"); body.Size = UDim2.new(1, 0, 1, -(C.hdrH + 2)); body.Position = UDim2.new(0, 0, 0, C.hdrH + 2)
	body.BackgroundTransparency = 1; body.Visible = not collapsed; body.ZIndex = 13; body.Parent = card

	local ctrl = {
		card = card, expH = expH, colH = colH,
		isCol = function() return collapsed end,
		setCol = function(v)
			collapsed = (v == true); body.Visible = not collapsed; btn.Text = collapsed and "+" or "-"
			card.Size = UDim2.new(1, -2, 0, collapsed and colH or expH)
			if F.syncMenuH then F.syncMenuH() end
		end,
	}
	onClick(btn, function() if not S.closed then ctrl.setCol(not collapsed) end end)
	table.insert(M.subCtrls, ctrl)
	return body
end

local function centerMain()
	if not S.closed and UI.frame and UI.frame.Parent then
		UI.frame.AnchorPoint = Vector2.new(0.5, 0.5)
		UI.frame.Position = UDim2.new(0.5, 0, 0.5, 0)
	end
end

F.syncMenuH = function()
	if S.closed or not UI.frame or not UI.frame.Parent then return end
	local tot, cnt = 0, 0
	for _, c in ipairs(M.subCtrls) do if c.card and c.card.Visible then tot += c.isCol() and c.colH or c.expH; cnt += 1 end end
	if cnt > 1 then tot += (cnt - 1) * C.cardGap end
	centerMain()
	UI.frame.Size = UDim2.fromOffset(C.panelW, math.clamp(topY + 3 + tot + 4, C.minH, C.maxH))
	UI.mainContent.CanvasSize = UDim2.new(0, 0, 0, tot + 2)
end

-- Kartu 1: Auto PVP ON / OFF & Tinggi Atas (Terbuka secara default)
local bPvp = makeCard("Auto PVP & Atas", 72, 1, Color3.fromRGB(255, 130, 145), true)
local r2 = C.btnH + 3
UI.pvpToggleBtn = Instance.new("TextButton"); UI.pvpToggleBtn.Size = UDim2.new(1, 0, 0, C.btnH); UI.pvpToggleBtn.BackgroundColor3 = Color3.fromRGB(175, 45, 45); UI.pvpToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255); UI.pvpToggleBtn.Text = "PVP: OFF"; UI.pvpToggleBtn.Font = Enum.Font.SourceSansBold; UI.pvpToggleBtn.TextSize = C.txtSz; UI.pvpToggleBtn.ZIndex = 14; UI.pvpToggleBtn.Parent = bPvp; corner(UI.pvpToggleBtn, 4)
UI.hMinus = Instance.new("TextButton"); UI.hMinus.Size = UDim2.new(0.22, -2, 0, C.btnH); UI.hMinus.Position = UDim2.new(0, 0, 0, r2); UI.hMinus.BackgroundColor3 = Color3.fromRGB(72, 76, 98); UI.hMinus.TextColor3 = Color3.fromRGB(255, 255, 255); UI.hMinus.Text = "-"; UI.hMinus.Font = Enum.Font.SourceSansBold; UI.hMinus.TextSize = C.txtSz + 1; UI.hMinus.ZIndex = 14; UI.hMinus.Parent = bPvp; corner(UI.hMinus, 3)
UI.hLabel = Instance.new("TextLabel"); UI.hLabel.Size = UDim2.new(0.56, -2, 0, C.btnH); UI.hLabel.Position = UDim2.new(0.22, 1, 0, r2); UI.hLabel.BackgroundColor3 = Color3.fromRGB(46, 48, 64); UI.hLabel.TextColor3 = Color3.fromRGB(255, 255, 255); UI.hLabel.Text = "Atas: 9"; UI.hLabel.Font = Enum.Font.SourceSansBold; UI.hLabel.TextSize = C.txtSz; UI.hLabel.ZIndex = 14; UI.hLabel.Parent = bPvp; corner(UI.hLabel, 3)
UI.hPlus = Instance.new("TextButton"); UI.hPlus.Size = UDim2.new(0.22, -2, 0, C.btnH); UI.hPlus.Position = UDim2.new(0.78, 2, 0, r2); UI.hPlus.BackgroundColor3 = Color3.fromRGB(72, 76, 98); UI.hPlus.TextColor3 = Color3.fromRGB(255, 255, 255); UI.hPlus.Text = "+"; UI.hPlus.Font = Enum.Font.SourceSansBold; UI.hPlus.TextSize = C.txtSz + 1; UI.hPlus.ZIndex = 14; UI.hPlus.Parent = bPvp; corner(UI.hPlus, 3)

-- Kartu 2: Tele Arena Sima
local bSima = makeCard("Tele Arena Sima", 44, 2, Color3.fromRGB(255, 175, 115), false)
UI.teleSimaBtn = Instance.new("TextButton"); UI.teleSimaBtn.Size = UDim2.new(1, 0, 0, C.btnH); UI.teleSimaBtn.BackgroundColor3 = Color3.fromRGB(185, 92, 42); UI.teleSimaBtn.TextColor3 = Color3.fromRGB(255, 255, 255); UI.teleSimaBtn.Text = "TP ke Arena Sima"; UI.teleSimaBtn.Font = Enum.Font.SourceSansBold; UI.teleSimaBtn.TextSize = C.txtSz; UI.teleSimaBtn.ZIndex = 14; UI.teleSimaBtn.Parent = bSima; corner(UI.teleSimaBtn, 4)

-- Kartu 3: FPS Boost & Fitur
local bFps = makeCard("FPS Boost & Fitur", 86, 3, Color3.fromRGB(130, 200, 255), false)
UI.fpsBtn = Instance.new("TextButton"); UI.fpsBtn.Size = UDim2.new(1, 0, 0, 18); UI.fpsBtn.BackgroundColor3 = Color3.fromRGB(55, 62, 86); UI.fpsBtn.TextColor3 = Color3.fromRGB(255, 255, 255); UI.fpsBtn.Text = "FPS Boost: OFF"; UI.fpsBtn.Font = Enum.Font.SourceSansBold; UI.fpsBtn.TextSize = C.txtSz; UI.fpsBtn.ZIndex = 14; UI.fpsBtn.Parent = bFps; corner(UI.fpsBtn, 3)
UI.dodgeTgl = Instance.new("TextButton"); UI.dodgeTgl.Size = UDim2.new(0.5, -1, 0, 18); UI.dodgeTgl.Position = UDim2.new(0, 0, 0, 21); UI.dodgeTgl.TextColor3 = Color3.fromRGB(255, 255, 255); UI.dodgeTgl.Font = Enum.Font.SourceSansBold; UI.dodgeTgl.TextSize = C.txtSz; UI.dodgeTgl.ZIndex = 14; UI.dodgeTgl.Parent = bFps; corner(UI.dodgeTgl, 3)
UI.ultTgl = Instance.new("TextButton"); UI.ultTgl.Size = UDim2.new(0.5, -1, 0, 18); UI.ultTgl.Position = UDim2.new(0.5, 1, 0, 21); UI.ultTgl.TextColor3 = Color3.fromRGB(255, 255, 255); UI.ultTgl.Font = Enum.Font.SourceSansBold; UI.ultTgl.TextSize = C.txtSz; UI.ultTgl.ZIndex = 14; UI.ultTgl.Parent = bFps; corner(UI.ultTgl, 3)
UI.hbTgl = Instance.new("TextButton"); UI.hbTgl.Size = UDim2.new(0.5, -1, 0, 18); UI.hbTgl.Position = UDim2.new(0, 0, 0, 42); UI.hbTgl.TextColor3 = Color3.fromRGB(255, 255, 255); UI.hbTgl.Font = Enum.Font.SourceSansBold; UI.hbTgl.TextSize = C.txtSz; UI.hbTgl.ZIndex = 14; UI.hbTgl.Parent = bFps; corner(UI.hbTgl, 3)
UI.resetUiBtn = Instance.new("TextButton"); UI.resetUiBtn.Size = UDim2.new(0.5, -1, 0, 18); UI.resetUiBtn.Position = UDim2.new(0.5, 1, 0, 42); UI.resetUiBtn.BackgroundColor3 = Color3.fromRGB(78, 72, 118); UI.resetUiBtn.TextColor3 = Color3.fromRGB(255, 255, 255); UI.resetUiBtn.Text = "Reset UI"; UI.resetUiBtn.Font = Enum.Font.SourceSansBold; UI.resetUiBtn.TextSize = C.txtSz; UI.resetUiBtn.ZIndex = 14; UI.resetUiBtn.Parent = bFps; corner(UI.resetUiBtn, 3)

-- Kartu 4: Config
local bCfg = makeCard("Config", 116, 4, Color3.fromRGB(130, 220, 175), false)
UI.cfgBox = Instance.new("TextBox"); UI.cfgBox.Size = UDim2.new(1, 0, 0, 18); UI.cfgBox.BackgroundColor3 = Color3.fromRGB(42, 42, 56); UI.cfgBox.TextColor3 = Color3.fromRGB(255, 255, 255); UI.cfgBox.Text = "Default"; UI.cfgBox.ClearTextOnFocus = false; UI.cfgBox.Font = Enum.Font.SourceSans; UI.cfgBox.TextSize = C.txtSz; UI.cfgBox.ZIndex = 14; UI.cfgBox.Parent = bCfg; corner(UI.cfgBox, 3)

local function cfgBtn(txt, w, xs, xo, col)
	local b = Instance.new("TextButton"); b.Size = UDim2.new(w, -2, 0, 18); b.Position = UDim2.new(xs, xo, 0, 20); b.BackgroundColor3 = col; b.TextColor3 = Color3.fromRGB(255, 255, 255); b.Text = txt; b.Font = Enum.Font.SourceSansBold; b.TextSize = C.txtSz; b.ZIndex = 14; b.Parent = bCfg; corner(b, 3); return b
end
UI.saveCfg = cfgBtn("Save", 0.34, 0, 0, Color3.fromRGB(45, 135, 88))
UI.editCfg = cfgBtn("Edit", 0.33, 0.34, 1, Color3.fromRGB(170, 128, 35))
UI.delCfg = cfgBtn("Del", 0.33, 0.67, 2, Color3.fromRGB(170, 48, 48))

UI.cfgScroll = Instance.new("ScrollingFrame"); UI.cfgScroll.Size = UDim2.new(1, 0, 1, -41); UI.cfgScroll.Position = UDim2.new(0, 0, 0, 41); UI.cfgScroll.BackgroundColor3 = Color3.fromRGB(22, 22, 30); UI.cfgScroll.BorderSizePixel = 0; UI.cfgScroll.ScrollBarThickness = 2; UI.cfgScroll.ZIndex = 14; UI.cfgScroll.Parent = bCfg; corner(UI.cfgScroll, 3)
local cfgLay = Instance.new("UIListLayout"); cfgLay.Padding = UDim.new(0, 2); cfgLay.SortOrder = Enum.SortOrder.LayoutOrder; cfgLay.Parent = UI.cfgScroll

-- Kartu 5: Status
local bStat = makeCard("Status", 104, 5, Color3.fromRGB(235, 195, 120), true)
UI.infoLbl = Instance.new("TextLabel"); UI.infoLbl.Size = UDim2.new(1, 0, 1, 0); UI.infoLbl.BackgroundTransparency = 1; UI.infoLbl.TextColor3 = Color3.fromRGB(235, 235, 240); UI.infoLbl.TextXAlignment = Enum.TextXAlignment.Left; UI.infoLbl.TextYAlignment = Enum.TextYAlignment.Top; UI.infoLbl.TextWrapped = true; UI.infoLbl.Font = Enum.Font.SourceSans; UI.infoLbl.TextSize = C.txtSz; UI.infoLbl.ZIndex = 14; UI.infoLbl.Parent = bStat

-- Mini Panel saat Minimize
UI.miniFrame = Instance.new("Frame"); UI.miniFrame.Size = UDim2.fromOffset(C.panelW, 114); UI.miniFrame.Position = UDim2.fromOffset(C.defMiniX, C.defMiniY); UI.miniFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 32); UI.miniFrame.BorderSizePixel = 0; UI.miniFrame.Visible = false; UI.miniFrame.ZIndex = 20; UI.miniFrame.Parent = UI.gui; corner(UI.miniFrame, 6)
local mBar = Instance.new("Frame"); mBar.Size = UDim2.new(1, 0, 0, C.titleH); mBar.BackgroundColor3 = Color3.fromRGB(62, 54, 36); mBar.BorderSizePixel = 0; mBar.ZIndex = 21; mBar.Parent = UI.miniFrame; corner(mBar, 6)
local mTit = Instance.new("TextLabel"); mTit.Size = UDim2.new(1, -12, 1, 0); mTit.Position = UDim2.new(0, 6, 0, 0); mTit.BackgroundTransparency = 1; mTit.TextColor3 = Color3.fromRGB(245, 210, 135); mTit.Text = "Status PVP"; mTit.TextXAlignment = Enum.TextXAlignment.Left; mTit.Font = Enum.Font.SourceSansBold; mTit.TextSize = C.txtSz; mTit.ZIndex = 22; mTit.Parent = mBar
UI.miniLbl = Instance.new("TextLabel"); UI.miniLbl.Size = UDim2.new(1, -10, 1, -(C.titleH + 4)); UI.miniLbl.Position = UDim2.new(0, 5, 0, C.titleH + 2); UI.miniLbl.BackgroundTransparency = 1; UI.miniLbl.TextColor3 = Color3.fromRGB(235, 235, 240); UI.miniLbl.TextXAlignment = Enum.TextXAlignment.Left; UI.miniLbl.TextYAlignment = Enum.TextYAlignment.Top; UI.miniLbl.TextWrapped = true; UI.miniLbl.Font = Enum.Font.SourceSans; UI.miniLbl.TextSize = C.txtSz; UI.miniLbl.ZIndex = 22; UI.miniLbl.Parent = UI.miniFrame

makeDraggable(mBar, UI.miniFrame)
F.syncMenuH(); centerMain()

local function syncH() if UI.hLabel and UI.hLabel.Parent then UI.hLabel.Text = "Atas: " .. tostring(C.h) end end

local function paintToggle(btn, label, on)
	if not btn or not btn.Parent then return end
	btn.Text = string.format("%s: %s", label, on and "ON" or "OFF")
	btn.BackgroundColor3 = on and Color3.fromRGB(35, 145, 95) or Color3.fromRGB(92, 48, 54)
end

local function syncFeatureToggles()
	paintToggle(UI.dodgeTgl, "Dodge", C.autoDodge)
	paintToggle(UI.ultTgl, "Ult", C.autoUlt)
	paintToggle(UI.hbTgl, "HB", C.expandHb)
end

local function syncFpsBtn()
	if UI.fpsBtn and UI.fpsBtn.Parent then
		UI.fpsBtn.Text = S.fpsEnabled and "FPS Boost: ON" or "FPS Boost: OFF"
		UI.fpsBtn.BackgroundColor3 = S.fpsEnabled and Color3.fromRGB(35, 155, 105) or Color3.fromRGB(55, 62, 86)
	end
end

local function resetUiPositions()
	if S.closed then return end
	S.minimizedMode = false
	UI.restoreBtn.Visible = false
	S.miniPos = Vector2.new(C.defMiniX, C.defMiniY)
	applyPanelPos(UI.miniFrame, S.miniPos)
	UI.miniFrame.Visible = false
	for i, c in ipairs(M.subCtrls) do c.setCol(i ~= 1 and i ~= 5) end
	F.syncMenuH()
	centerMain()
	UI.frame.Visible = true
end

local function tickDur()
	local now = os.clock()
	if S.pvpEnabled and not S.closed then
		if S.lastTick then S.elapsed += math.max(0, now - S.lastTick) end
		S.lastTick = now
	else
		S.lastTick = nil
	end
end

F.renderStatus = function()
	if S.closed then return end
	tickDur()
	local txt = string.format("Mode: PVP Only (%s)\nPlayer: %s | Map PVP: %s\n%s\nDurasi: %s", S.pvpEnabled and "ON" or "OFF", getPlayerCount(), tostring(S.worldPvp or "UNKNOWN"), S.statusLine, fmtHMS(S.elapsed))
	if UI.infoLbl and UI.infoLbl.Parent then UI.infoLbl.Text = txt end
	if UI.miniLbl and UI.miniLbl.Parent then UI.miniLbl.Text = txt end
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

local function detectWorldPvp()
	local wpPvp = Workspace:GetAttribute("PvP")
	if wpPvp ~= nil then local p = parsePvp(wpPvp); if p then return p, "Attr:Workspace.PvP" end end
	for _, cont in ipairs({ Workspace, player, player.Character }) do
		if cont then
			for k, v in pairs(cont:GetAttributes()) do
				if string.find(tostring(k):lower(), "pvp", 1, true) then local p = parsePvp(v); if p then return p, "Attr:" .. cont.Name .. "." .. tostring(k) end end
			end
		end
	end
	return "UNKNOWN", "-"
end

local function syncWorldPvp(force)
	local now = os.clock()
	if not force and (now - S.lastPvpLog) < 1.2 then return end
	local st, src = detectWorldPvp()
	if force or st ~= S.worldPvp or src ~= S.pvpSource then
		S.worldPvp = st; S.pvpSource = src; S.lastPvpLog = now
		F.renderStatus()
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
	S.fpsEnabled = (en == true); syncFpsBtn()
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
	local mPos = clampPanelPos(UI.miniFrame, S.miniPos)
	return {
		miniX = mPos.X, miniY = mPos.Y,
		heightOffset = C.h, slot1WeaponName = S.lockedSlot1 or C.slot1Weapon,
		kerisX = C.kerisPos.X, kerisY = C.kerisPos.Y, ultX = C.ultPos.X, ultY = C.ultPos.Y,
		autoUltEnabled = C.autoUlt, ultCooldown = C.ultCd, ultKeyName = C.ultKey.Name,
		autoDodgeEnabled = C.autoDodge, dodgeKeyName = C.dodgeKey.Name,
		expandHitboxEnabled = C.expandHb, hitboxExpandX = C.hbSize.X, hitboxExpandY = C.hbSize.Y, hitboxExpandZ = C.hbSize.Z,
		fpsBoostEnabled = S.fpsEnabled,
	}
end

local function applyCfg(d)
	if type(d) ~= "table" then return end
	if type(d.miniX) == "number" and type(d.miniY) == "number" then
		S.miniPos = Vector2.new(d.miniX, d.miniY)
		applyPanelPos(UI.miniFrame, S.miniPos)
	end
	C.savedH = (type(d.heightOffset) == "number") and math.clamp(d.heightOffset, 1, 24) or C.defaultH; C.h = C.savedH; syncH()
	if type(d.slot1WeaponName) == "string" then C.slot1Weapon = d.slot1WeaponName; if d.slot1WeaponName ~= "" then S.lockedSlot1 = d.slot1WeaponName end end
	if type(d.kerisX) == "number" and type(d.kerisY) == "number" then C.kerisPos = Vector2.new(d.kerisX, d.kerisY) end
	if type(d.ultX) == "number" and type(d.ultY) == "number" then C.ultPos = Vector2.new(d.ultX, d.ultY) end
	if type(d.autoUltEnabled) == "boolean" then C.autoUlt = d.autoUltEnabled end; if type(d.ultCooldown) == "number" then C.ultCd = math.max(0.2, d.ultCooldown) end
	if type(d.ultKeyName) == "string" and Enum.KeyCode[d.ultKeyName] then C.ultKey = Enum.KeyCode[d.ultKeyName] end
	if type(d.autoDodgeEnabled) == "boolean" then C.autoDodge = d.autoDodgeEnabled end; if type(d.dodgeKeyName) == "string" and Enum.KeyCode[d.dodgeKeyName] then C.dodgeKey = Enum.KeyCode[d.dodgeKeyName] end
	if type(d.expandHitboxEnabled) == "boolean" then C.expandHb = d.expandHitboxEnabled end
	if type(d.hitboxExpandX) == "number" and type(d.hitboxExpandY) == "number" and type(d.hitboxExpandZ) == "number" then C.hbSize = Vector3.new(math.clamp(d.hitboxExpandX, 4, 40), math.clamp(d.hitboxExpandY, 4, 40), math.clamp(d.hitboxExpandZ, 4, 40)) end
	if type(d.fpsBoostEnabled) == "boolean" then F.applyFps(d.fpsBoostEnabled) end
	syncFeatureToggles()
end

local function saveCfgs()
	local ok, enc = pcall(function() return HttpService:JSONEncode(M.cfgs) end)
	if not ok or not enc then return false end
	pcall(function() player:SetAttribute("PvpAutoConfigs", enc) end)
	if typeof(writefile) == "function" then pcall(function() writefile(C.cfgFile, enc) end) end
	return true
end

local function loadCfgs()
	local raw = nil
	if typeof(isfile) == "function" and typeof(readfile) == "function" then
		local okF, ex = pcall(isfile, C.cfgFile)
		if okF and ex then local okR, ct = pcall(readfile, C.cfgFile); if okR and type(ct) == "string" and ct ~= "" then raw = ct end end
	end
	if not raw then local a = player:GetAttribute("PvpAutoConfigs"); if type(a) == "string" and a ~= "" then raw = a end end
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
		local row = Instance.new("Frame"); row.Size = UDim2.new(1, -3, 0, 16); row.BackgroundColor3 = (nm == S.selectedConfig) and Color3.fromRGB(45, 115, 75) or Color3.fromRGB(36, 36, 48); row.BorderSizePixel = 0; row.LayoutOrder = i; row.ZIndex = 15; row.Parent = UI.cfgScroll; corner(row, 3)
		local b = Instance.new("TextButton"); b.Size = UDim2.new(1, -4, 1, 0); b.Position = UDim2.new(0, 2, 0, 0); b.BackgroundTransparency = 1; b.TextColor3 = Color3.fromRGB(255, 255, 255); b.TextXAlignment = Enum.TextXAlignment.Left; b.TextTruncate = Enum.TextTruncate.AtEnd; b.Font = Enum.Font.SourceSans; b.TextSize = C.txtSz; b.Text = nm; b.ZIndex = 16; b.Parent = row
		onClick(b, function() S.selectedConfig = nm; UI.cfgBox.Text = nm; M.cfgs.activeName = nm; applyCfg(M.cfgs.items[nm]); F.refreshCfgs(); saveCfgs(); setStatus("Config dimuat: " .. nm) end)
	end
	UI.cfgScroll.CanvasSize = UDim2.new(0, 0, 0, #names * 18)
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

local function equipSlot1Guarded(char, hum)
	if not char or not char.Parent or not hum or hum.Health <= 0 then return nil end
	if hum.PlatformStand or hum:GetState() == Enum.HumanoidStateType.Physics then return char:FindFirstChildOfClass("Tool") end
	local bp = player:FindFirstChild("Backpack")
	for _, it in ipairs(char:GetChildren()) do
		if it:IsA("Tool") and isBowTool(it) and bp then pcall(function() it.Parent = bp end) end
	end
	local cur = char:FindFirstChildOfClass("Tool")
	if cur and not isBowTool(cur) and (not S.lockedSlot1 or S.lockedSlot1 == "") then
		S.lockedSlot1 = cur.Name
		if C.slot1Weapon == "" then C.slot1Weapon = cur.Name end
	end
	local pool, fallback = {}, nil
	if bp then
		for _, it in ipairs(bp:GetChildren()) do
			if it:IsA("Tool") and not isBowTool(it) then
				if isCombatWeapon(it) then table.insert(pool, it) elseif not fallback then fallback = it end
			end
		end
	end
	for _, it in ipairs(char:GetChildren()) do
		if it:IsA("Tool") and not isBowTool(it) then
			if isCombatWeapon(it) then table.insert(pool, it) elseif not fallback then fallback = it end
		end
	end
	local tgt, pref = nil, (S.lockedSlot1 and S.lockedSlot1 ~= "" and S.lockedSlot1) or C.slot1Weapon
	if pref and pref ~= "" then
		local pLow = pref:lower()
		for _, t in ipairs(pool) do if t.Name == pref then tgt = t; break end end
		if not tgt then for _, t in ipairs(pool) do if string.find(t.Name:lower(), pLow, 1, true) then tgt = t; break end end end
	end
	if not tgt then
		for _, t in ipairs(pool) do if string.find(t.Name:lower(), "wisanggeni", 1, true) then tgt = t; break end end
	end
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

local function tryDodge(hrp, hum)
	if S.closed or not C.autoDodge or not hrp or not hum or hum.Health <= 0 then return false end
	local now = os.clock()
	if (now - S.lastDodge) < C.dodgeCd then return false end
	local hp = hum.Health
	local hit = (S.lastHealth ~= nil and hp < S.lastHealth) or (S.activePart and S.activePart.Parent and (S.activePart.Position - hrp.Position).Magnitude <= 14 and S.activePart.CFrame.LookVector:Dot((hrp.Position - S.activePart.Position).Unit) > 0.65)
	S.lastHealth = hp
	if not hit then return false end
	S.lastDodge = now; pressKey(C.dodgeKey); return true
end

local function tryUlt()
	if S.closed or not C.autoUlt or (os.clock() - S.lastUlt) < C.ultCd then return false end
	S.lastUlt = os.clock(); local fired = pressKey(C.ultKey or Enum.KeyCode.R); tapPos(C.ultPos, true)
	local now = os.clock()
	if not (S.cachedUltRemote and S.cachedUltRemote.Parent) and (now - S_PERF.lastUltSearch) >= 5.0 then
		S_PERF.lastUltSearch = now
		S.cachedUltRemote = nil
		for _, r in ipairs({ ReplicatedStorage, player.Character, player:FindFirstChild("Backpack") }) do
			if r then
				for _, d in ipairs(r:GetDescendants()) do
					if d:IsA("RemoteEvent") then
						local ln = d.Name:lower()
						if string.find(ln, "ult", 1, true) or string.find(ln, "ultimate", 1, true) or string.find(ln, "skill3", 1, true) or string.find(ln, "skill_3", 1, true) then
							S.cachedUltRemote = d; break
						end
					end
				end
			end
			if S.cachedUltRemote then break end
		end
	end
	if S.cachedUltRemote then pcall(function() S.cachedUltRemote:FireServer() end); fired = true end
	return fired
end

local function clearHb()
	S.lastExpandedModel = nil
	for p, sz in pairs(M.expParts) do if p and p.Parent and p:IsA("BasePart") and typeof(sz) == "Vector3" then p.Size = sz; p.Transparency = 1 end; M.expParts[p] = nil end
end

local function expandHb(m)
	if S.closed or not C.expandHb then clearHb(); return end
	if not m or not m.Parent then return end
	local rt = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("HumanoidRootPart", true)
	if not rt or not rt:IsA("BasePart") or (S.lastExpandedModel == m and M.expParts[rt] ~= nil) then return end
	if M.expParts[rt] == nil then M.expParts[rt] = rt.Size end
	rt.Size = C.hbSize; rt.CanCollide = false; rt.Transparency = 1; S.lastExpandedModel = m
end

local function teleToArenaSima()
	if S.closed then return end
	local _, hrp, hum = getChar()
	if not hrp or not hum or hum.Health <= 0 then setStatus("Gagal TP Sima: Karakter belum siap."); return end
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

local function isValidPvpTarget(plr, myHrp)
	if not plr or plr == player or not plr.Character or not plr.Character.Parent then return nil, nil, nil, math.huge end
	local ch = plr.Character
	local pHum = ch:FindFirstChildOfClass("Humanoid")
	local pRoot = targetRoot(ch)
	if not pHum or pHum.Health <= 0 or not pRoot or not pRoot.Parent then return nil, nil, nil, math.huge end
	if ch:FindFirstChildOfClass("ForceField") then return nil, nil, nil, math.huge end
	if nearSpawn(pRoot) then return nil, nil, nil, math.huge end
	local dist = (pRoot.Position - myHrp.Position).Magnitude
	if dist > C.detectRadius then return nil, nil, nil, math.huge end
	return ch, pRoot, pHum, dist
end

local function getNearestPvpPlayer(hrp)
	if not hrp or not hrp.Parent then return nil, nil, nil end
	-- Pertahankan target aktif selama masih hidup dan valid
	if S.activeModel and S.activeModel.Parent then
		local curPlr = Players:GetPlayerFromCharacter(S.activeModel)
		if curPlr then
			local ch, rt, hm = isValidPvpTarget(curPlr, hrp)
			if ch and rt and hm then return ch, rt, hm end
		end
	end
	local bestChar, bestRoot, bestHum, bestDist = nil, nil, nil, C.detectRadius
	for _, plr in ipairs(Players:GetPlayers()) do
		local ch, rt, hm, d = isValidPvpTarget(plr, hrp)
		if ch and rt and hm and d < bestDist then
			bestDist = d; bestChar = ch; bestRoot = rt; bestHum = hm
		end
	end
	return bestChar, bestRoot, bestHum
end

local function clearActive()
	S.activeModel = nil; S.activePart = nil; S.lastHealth = nil
	local char, hrp = getChar()
	if hrp and hrp.Parent then hrp.Anchored = false end
	setFarmCollide(char, false); clearHb()
end

local function pvpStep(char, hrp, hum)
	if not char or not hrp or not hum or hum.Health <= 0 then
		if S.pvpEnabled and not S.deadFlagged then S.deadFlagged = true; beginRespawnEquipHold("Karakter mati -> Tunggu hidup & equip weapon", C.respawnEquipDelay) end
		clearActive(); setStatus("Menunggu karakter..."); return
	end
	setFarmCollide(char, true); antiFling(hrp, hum)
	local waitLeft, waitReason = getRespawnWaitLeft()
	if waitLeft > 0 then
		local eqTool = equipSlot1Guarded(char, hum)
		setStatus(string.format("%s (%.1fd) | Tool: %s", waitReason, waitLeft, eqTool and eqTool.Name or "None"))
		return
	end
	if S.lastHealth == nil then S.lastHealth = hum.Health end
	local dodged, tool = tryDodge(hrp, hum), equipSlot1Guarded(char, hum)

	if nearSpawn(hrp) then
		S.activeModel = nil; S.activePart = nil; clearHb()
		setStatus("Berada di zona aman Spawn -> Keluar arena untuk PVP")
		return
	end

	local targetChar, targetPart, targetHum = getNearestPvpPlayer(hrp)
	if targetChar and targetPart and targetHum and targetHum.Health > 0 then
		S.activeModel = targetChar; S.activePart = targetPart
		expandHb(targetChar)
		tpPos(hrp, targetPart.Position)
		local uf = tryUlt()
		setStatus(string.format("[PVP ON] Target: %s (HP:%.0f | %.0fm)\nTool: %s | Atas: %d%s%s", targetChar.Name, targetHum.Health, (hrp.Position - targetPart.Position).Magnitude, tool and tool.Name or "None", C.h, uf and " | ULT:R" or "", dodged and " | DODGE" or ""))
		triggerAttack(tool)
	else
		S.activeModel = nil; S.activePart = nil; clearHb()
		setStatus(string.format("[PVP ON] Mencari player di luar spawn...%s", dodged and " | DODGE" or ""))
	end
end

local function hookChar(nc)
	for _, c in ipairs(M.charConn) do pcall(function() c:Disconnect() end) end; table.clear(M.charConn)
	if not nc then return end
	local humInit = nc:FindFirstChildOfClass("Humanoid") or nc:WaitForChild("Humanoid", 10)
	if humInit then
		table.insert(M.charConn, humInit.Died:Connect(function()
			if not S.closed and S.pvpEnabled then S.deadFlagged = true; beginRespawnEquipHold("Karakter mati -> Tunggu hidup & equip weapon", C.respawnEquipDelay) end
		end))
	end
	table.insert(M.charConn, nc.ChildAdded:Connect(function(ch)
		if S.closed or not ch:IsA("Tool") then return end
		if isBowTool(ch) and S.pvpEnabled then
			task.defer(function()
				local bp = player:FindFirstChild("Backpack")
				if not S.closed and S.pvpEnabled and ch.Parent == nc and bp then pcall(function() ch.Parent = bp end) end
				local h = nc:FindFirstChildOfClass("Humanoid")
				if h and h.Health > 0 then equipSlot1Guarded(nc, h) end
			end)
		elseif not isBowTool(ch) then S.lockedSlot1 = ch.Name; C.slot1Weapon = ch.Name end
	end))
end

local function setPvpMode(enable)
	if S.closed then return end
	S.pvpEnabled = (enable == true)
	if S.pvpEnabled then
		clearRespawnHold()
		S.activeModel = nil; S.activePart = nil; S.lastHealth = nil
		S.elapsed = 0; S.lastTick = os.clock()
		setFarmCollide(player.Character, true)
		local chInit, _, humInit = getChar()
		if chInit and humInit then equipSlot1Guarded(chInit, humInit) end
		UI.pvpToggleBtn.Text = "PVP: ON"
		UI.pvpToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 160, 75)
		F.renderStatus()
		task.spawn(function()
			while S.pvpEnabled and not S.closed do
				local ok, err = pcall(function()
					local ch, hrp, hum = getChar()
					if ch and hrp and hum then
						pvpStep(ch, hrp, hum)
					elseif S.deadFlagged or S.respawnWaitUntil > os.clock() then
						local wLeft, wReason = getRespawnWaitLeft()
						setStatus(string.format("%s (%.1fd)", wReason ~= "" and wReason or "Menunggu respawn", math.max(0.1, wLeft)))
					else
						clearActive(); setStatus("Menunggu karakter...")
					end
					F.renderStatus()
				end)
				if not ok then setStatus("Loop recover: " .. tostring(err):sub(1, 32)) end
				task.wait(0.25)
			end
			clearRespawnHold(); tickDur(); clearActive(); setStatus("Status: PVP OFF")
		end)
	else
		clearRespawnHold()
		tickDur()
		UI.pvpToggleBtn.Text = "PVP: OFF"
		UI.pvpToggleBtn.BackgroundColor3 = Color3.fromRGB(175, 45, 45)
		clearActive()
		setStatus("Status: PVP OFF")
	end
end

onClick(UI.pvpToggleBtn, function() setPvpMode(not S.pvpEnabled) end)
onClick(UI.teleSimaBtn, function() teleToArenaSima() end)

onClick(UI.dodgeTgl, function()
	if S.closed then return end
	C.autoDodge = not C.autoDodge; syncFeatureToggles()
	setStatus(C.autoDodge and "Auto Dodge: ON" or "Auto Dodge: OFF")
end)

onClick(UI.ultTgl, function()
	if S.closed then return end
	C.autoUlt = not C.autoUlt; syncFeatureToggles()
	setStatus(C.autoUlt and "Auto Ult: ON" or "Auto Ult: OFF")
end)

onClick(UI.hbTgl, function()
	if S.closed then return end
	C.expandHb = not C.expandHb
	if not C.expandHb then clearHb() elseif S.activeModel then expandHb(S.activeModel) end
	syncFeatureToggles()
	setStatus(C.expandHb and "Expand Hitbox: ON" or "Expand Hitbox: OFF")
end)

onClick(UI.resetUiBtn, function()
	if S.closed then return end
	resetUiPositions(); setStatus("Posisi panel UI direset ke default.")
end)

onClick(UI.miniBtn, function()
	if S.closed then return end
	S.minimizedMode = true; UI.frame.Visible = false; UI.restoreBtn.Visible = true; F.renderStatus()
	UI.miniFrame.Visible = true; applyPanelPos(UI.miniFrame, S.miniPos)
end)

onClick(UI.restoreBtn, function()
	if not S.closed then
		S.minimizedMode = false; UI.restoreBtn.Visible = false; UI.miniFrame.Visible = false
		F.syncMenuH(); centerMain(); UI.frame.Visible = true
	end
end)

onClick(UI.closeBtn, function()
	if S.closed then return end
	tickDur(); clearRespawnHold(); S.closed = true; S.pvpEnabled = false; S.activeModel = nil; S.activePart = nil; S.minimizedMode = false
	setFarmCollide(player.Character, false); clearHb(); if S.fpsEnabled then F.applyFps(false) end
	for _, lst in ipairs({ M.charConn, M.conn }) do for _, c in ipairs(lst) do pcall(function() c:Disconnect() end) end; table.clear(lst) end
	pcall(function() UI.gui:Destroy() end)
end)

onClick(UI.fpsBtn, function() if not S.closed then F.applyFps(not S.fpsEnabled); setStatus(S.fpsEnabled and "FPS Boost: ON" or "FPS Boost: OFF") end end)
onClick(UI.hMinus, function() local v = math.clamp(C.h - 1, 1, 24); C.savedH = v; C.h = v; syncH() end)
onClick(UI.hPlus, function() local v = math.clamp(C.h + 1, 1, 24); C.savedH = v; C.h = v; syncH() end)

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
table.insert(M.conn, Workspace:GetAttributeChangedSignal("PvP"):Connect(function() if not S.closed then syncWorldPvp(true) end end))

table.insert(M.conn, player.CharacterAdded:Connect(function(nc)
	S.collisionDisabled = false; table.clear(M.savedCollide); hookChar(nc)
	task.spawn(function()
		local hrp, hum = nc:WaitForChild("HumanoidRootPart", 10), nc:FindFirstChildOfClass("Humanoid") or nc:WaitForChild("Humanoid", 10)
		if hrp and not S.closed then
			S.activeModel = nil; S.activePart = nil; S.lastHealth = nil
			if S.pvpEnabled then
				beginRespawnEquipHold("Karakter hidup -> Jeda equip weapon sebelum PVP", C.respawnEquipDelay)
				if hum then
					for _ = 1, 5 do
						task.wait(0.35)
						if S.closed or not S.pvpEnabled or not nc.Parent or hum.Health <= 0 then break end
						equipSlot1Guarded(nc, hum)
						local curTool = nc:FindFirstChildOfClass("Tool")
						if curTool and not isBowTool(curTool) then break end
					end
				end
			end
		end
	end)
	syncWorldPvp(true)
end))

table.insert(M.conn, RunService.Heartbeat:Connect(function()
	if S.closed then return end
	local now = os.clock()
	if S.pvpEnabled then tickDur() end
	if (now - S_PERF.lastHbLight) >= 0.2 then
		S_PERF.lastHbLight = now
		syncWorldPvp(false)
	end
	local char, hrp, hum = getChar(); if not hrp or not hum or getRespawnWaitLeft() > 0 then return end
	if not S.pvpEnabled then return end
	antiFling(hrp, hum)
	if (now - S.lastHbDodge) >= 0.25 then S.lastHbDodge = now; tryDodge(hrp, hum) end
	if S.activeModel and S.activeModel.Parent and S.activePart and S.activePart.Parent then
		local ah = S.activeModel:FindFirstChildOfClass("Humanoid")
		if ah and ah.Health > 0 and not nearSpawn(S.activePart) then
			tpPos(hrp, S.activePart.Position)
		else
			S.activeModel = nil; S.activePart = nil
		end
	else
		S.activeModel = nil; S.activePart = nil; hrp.Anchored = false
	end
end))

xpcall(function()
	loadCfgs(); syncFeatureToggles(); F.refreshCfgs()
	for i, c in ipairs(M.subCtrls) do c.setCol(i ~= 1 and i ~= 5) end
	syncWorldPvp(true); F.renderStatus(); F.syncMenuH(); centerMain()
	print("[PVP-ONLY] Skrip PVP Mobile 960x540 siap digunakan.")
end, function(err) warn("[PVP-ONLY] Init error: " .. tostring(err)) end)
