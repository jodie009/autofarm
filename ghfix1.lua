local function isBridgeEnemyModel(model)
	if not model or not model.Parent then
		return false
	end
	local n = model.Name:lower()
	return string.find(n, "penyihir", 1, true) ~= nil or string.find(n, "witch", 1, true) ~= nil
end

local function triggerBridgeSpawnAndWait(hrp, hum, targetBridge)
	if not hrp or not hrp.Parent or not hum or not targetBridge then
		return nil, nil, nil
	end

	state.triggeringBridge = true
	state.activeModel = nil
	state.activePart = nil
	hrp.Anchored = false
	updateHeightForTarget(nil)
	restoreExpandedHitboxes()

	local basePos = targetBridge.pos
	setStatusText(string.format("Menginjak %s (trigger penyihir)...", targetBridge.name))

	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.new(basePos + Vector3.new(0, 3, 0))
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero

	local deadline = os.clock() + 1.6
	local stepDir = 1
	while os.clock() < deadline and state.running and not state.closed do
		local _, curHrp, curHum = getMyChar()
		if not curHrp or not curHum then
			break
		end

		-- Pijak/geser sedikit di atas jembatan agar trigger sentuh aktif
		local offset = Vector3.new(3 * stepDir, 0, 2 * stepDir)
		stepDir = -stepDir
		curHum:MoveTo(basePos + offset)

		local foundModel, foundDist, foundRoot = findNearestEnemyAround(basePos, cfg.bridgeHumRadius, true)
		if foundModel and foundRoot then
			state.triggeringBridge = false
			return foundModel, foundDist, foundRoot
		end

		task.wait(0.25)
	end

	state.triggeringBridge = false
	local finalModel, finalDist, finalRoot = findNearestEnemyAround(basePos, cfg.bridgeHumRadius, true)
	return finalModel, finalDist, finalRoot
end

local function processBridgeCheckWhenEmpty(hrp, hum, tool, dodged, forceFourRemaining)
	if state.bathariDurgaDefeated or handleBridge1Stuck15s(hrp) then
		return not state.bathariDurgaDefeated
	end
	if state.mode ~= "dungeon hijau" or state.closed or not state.running or not hrp or not hum then
		return false
	end
	if isInPasetranDurga(hrp) or (state.durgaDefeatedPvpOn and state.pvpStatus == "ON") then
		setStatusText("Gapura_BathariDurga / PVP ON -> Cek jembatan 1 & 2 OFF.")
		return false
	end
	if isAtLawangKori(hrp) then
		state.bridge1Stopped = true
	end

	local b1HasEnemy = hasEnemyNearBridge1()
	if not state.bridge1Stopped and b1HasEnemy then
		state.checkingBridgeId = 1
		local bEnemy, bDist, bRoot = findNearestEnemyAround(FIXED_BRIDGES[1].pos, JEMBATAN_1_LOCK_RADIUS, false)
		if bEnemy and bRoot then
			state.activeModel = bEnemy
			state.activePart = bRoot
			updateHeightForTarget(bEnemy)
			applyEnemyHitboxExpansion(bEnemy)
			teleportToLocation(hrp, bRoot.Position)
			if tool then
				pcall(function()
					tool:Activate()
				end)
			end
			tapPos(cfg.kerisPos)
			setStatusText(string.format("Lock Jembatan 1: %s (%.0fm | Atas:%d)%s", bEnemy.Name, bDist, cfg.height, dodged and " | DODGE" or ""))
			return true
		end
	end

	if (not forceFourRemaining) and hasAnyDetectedEnemy(false) and not (not state.bridge1Stopped and b1HasEnemy) then
		state.emptyWaitStart = nil
		state.checkingBridgeId = nil
		return false
	end

	local targetBridge = (not state.bridge1Stopped and FIXED_BRIDGES[1])
		or ((not b1HasEnemy and not state.bridge2Stopped) and FIXED_BRIDGES[2])
		or nil

	if not targetBridge then
		state.activeModel = nil
		state.activePart = nil
		state.checkingBridgeId = nil
		updateHeightForTarget(nil)
		setStatusText("Cek Jembatan 1 & 2 selesai.")
		return false
	end

	state.checkingBridgeId = targetBridge.id

	local bEnemy, bDist, bRoot
	if (hrp.Position - targetBridge.pos).Magnitude > cfg.bridgeRadius then
		local zeroPaused, zeroMsg = checkZeroEnemyTeleportPause(targetBridge.name)
		if zeroPaused then
			setStatusText(zeroMsg)
			return true
		end
		bEnemy, bDist, bRoot = triggerBridgeSpawnAndWait(hrp, hum, targetBridge)
	else
		bEnemy, bDist, bRoot = findNearestEnemyAround(targetBridge.pos, cfg.bridgeHumRadius, true)
		if not (bEnemy and bRoot) then
			bEnemy, bDist, bRoot = triggerBridgeSpawnAndWait(hrp, hum, targetBridge)
		end
	end

	if bEnemy and bRoot then
		state.activeModel = bEnemy
		state.activePart = bRoot
		updateHeightForTarget(bEnemy)
		applyEnemyHitboxExpansion(bEnemy)
		teleportToLocation(hrp, bRoot.Position)
		if tool then
			pcall(function()
				tool:Activate()
			end)
		end
		tapPos(cfg.kerisPos)
		setStatusText(string.format("%s: %s (%.0fm | Atas:%d)%s", targetBridge.name, bEnemy.Name, bDist, cfg.height, dodged and " | DODGE" or ""))
		return true
	end

	if targetBridge.id == 1 and hasEnemyNearBridge1() then
		setStatusText("Masih ada musuh di area Jembatan 1 -> Fokus Jembatan 1")
		return true
	end

	state.activeModel = nil
	state.activePart = nil
	state.checkingBridgeId = nil
	updateHeightForTarget(nil)
	restoreExpandedHitboxes()
	if targetBridge.id == 1 then
		state.bridge1Stopped = true
	else
		state.bridge2Stopped = true
	end
	setStatusText(string.format("%s habis -> Stop cek.", targetBridge.name))
	return forceFourRemaining
end
