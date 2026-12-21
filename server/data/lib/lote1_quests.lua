-- Lote 1: Order of the Cobra (Cobra Bastion / Scarlett Etzel) & Order of the Lion (Bounac / Drume)

CobraBastion = CobraBastion or {
	ARMOR_ID = 36119,
	METAL_WALL_ID = 36106,
	MIRRORS = { 36111, 36112, 36113, 36114 },
	LEVER_ID = 36121,
	FLASK_FULL_ID = 36096,
	FLASK_EMPTY_ID = 36097,
	CASKS = { 36092, 36093, 36094, 36095 },
	FOG_ID = 36155,
	COOLDOWN = 20 * 3600,
	TIME_TO_DEFEAT = 10 * 60,
	ROOM_FROM = Position(33385, 32638, 6),
	ROOM_TO = Position(33406, 32660, 6),
	ROOM_CENTER = Position(33396, 32649, 6),
	BOSS_POS = Position(33396, 32643, 6),
	ARMOR_POS = Position(33398, 32640, 6),
	EXIT_POS = Position(33395, 32665, 6),
	PLAYER_POSITIONS = {
		{ pos = Position(33395, 32661, 6), dest = Position(33396, 32651, 6) },
		{ pos = Position(33394, 32662, 6), dest = Position(33396, 32651, 6) },
		{ pos = Position(33396, 32662, 6), dest = Position(33396, 32651, 6) },
		{ pos = Position(33395, 32662, 6), dest = Position(33396, 32651, 6) },
		{ pos = Position(33395, 32663, 6), dest = Position(33396, 32651, 6) },
	},
	state = nil,
	timeoutEvent = nil,
	uglyMonsterId = nil,
	uglyRemoveEvent = nil,
	uglyTriggered = {},
}

function CobraBastion.createArmor()
	local tile = Tile(CobraBastion.ARMOR_POS)
	if tile and not tile:getItemById(CobraBastion.ARMOR_ID) then
		local item = Game.createItem(CobraBastion.ARMOR_ID, 1, CobraBastion.ARMOR_POS)
		if item then
			item:setActionId(40003)
		end
	end
end

function CobraBastion.scarlettMirrors(boss)
	local pos = boss:getPosition()
	for x = 33390, 33398, 4 do
		for y = 32642, 32650, 4 do
			if pos.x >= x and pos.x <= x + 4 and pos.y >= y and pos.y <= y + 4 then
				local a = Tile(Position(x, y, 6))
				local b = Tile(Position(x + 4, y, 6))
				local c = Tile(Position(x, y + 4, 6))
				local d = Tile(Position(x + 4, y + 4, 6))
				if a and b and c and d
					and a:getItemById(36111)
					and b:getItemById(36112)
					and c:getItemById(36114)
					and d:getItemById(36113) then
					return true
				end
			end
		end
	end
	return false
end

function CobraBastion.clearRoom(kickPlayers)
	if CobraBastion.timeoutEvent then
		stopEvent(CobraBastion.timeoutEvent)
		CobraBastion.timeoutEvent = nil
	end
	local specs = Game.getSpectators(CobraBastion.ROOM_CENTER, false, false, 12, 12, 12, 12)
	for i = 1, #specs do
		local s = specs[i]
		if s:isMonster() then
			s:remove()
		elseif kickPlayers and s:isPlayer() then
			s:teleportTo(CobraBastion.EXIT_POS)
			s:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Your time to defeat Scarlett Etzel has expired.")
		end
	end
	CobraBastion.createArmor()
	CobraBastion.state = nil
end

function CobraBastion.startScarlett(players)
	CobraBastion.clearRoom(false)
	local boss = Game.createMonster("Scarlett Etzel", CobraBastion.BOSS_POS, false, true)
	if not boss then
		return false
	end
	if boss.setReward and boss:getType():isRewardBoss() then
		boss:setReward(true)
	end
	CobraBastion.state = {
		bossId = boss:getId(),
		elapsed = 0,
		vulnerableUntil = nil,
		armorAt = nil,
	}
	for i = 1, #players do
		local p = players[i]
		p:setStorageValue(Storage.TheOrderOfTheCobra.ScarlettTimer, os.time() + CobraBastion.COOLDOWN)
		p:getPosition():sendMagicEffect(CONST_ME_POFF)
		p:teleportTo(Position(33396, 32651, 6))
	end
	Position(33396, 32651, 6):sendMagicEffect(CONST_ME_TELEPORT)
	CobraBastion.createArmor()
	local token = boss:getId()
	CobraBastion.timeoutEvent = addEvent(function()
		if CobraBastion.state and CobraBastion.state.bossId == token then
			CobraBastion.clearRoom(true)
		end
	end, CobraBastion.TIME_TO_DEFEAT * 1000)
	return true
end

function CobraBastion.useArmor(player, item)
	local st = CobraBastion.state
	local boss = st and Monster(st.bossId)
	if not boss or st.armorAt then
		return false
	end
	if not item:remove(1) then
		return false
	end
	st.vulnerableUntil = st.elapsed + 8000
	st.armorAt = st.elapsed + 30000
	boss:setMoveLocked(true)
	boss:say("Galthen... is that you?", TALKTYPE_MONSTER_SAY)
	return true
end

LionBastion = LionBastion or {
	CENTER_POS = Position(32439, 32523, 7),
	EXIT_POS = Position(32453, 32503, 7),
	ENTER_POS = Position(32453, 32510, 7),
	FIRST_PLAYER_POS = Position(32457, 32508, 6),
	RANGE_X = 22,
	RANGE_Y = 16,
	TIME_TO_KILL = 20 * 60,
	COOLDOWN = 10 * 3600,
	LION_POSITIONS = {
		Position(32444, 32512, 7),
		Position(32449, 32516, 7),
		Position(32444, 32520, 7),
	},
	USURPER_POSITIONS = {
		Position(32450, 32520, 7),
		Position(32444, 32516, 7),
		Position(32448, 32512, 7),
	},
	timeoutEvent = nil,
	skirmishEvent = nil,
	sessionToken = 0,
}

function LionBastion.clearRoom(kickPlayers)
	if LionBastion.timeoutEvent then
		stopEvent(LionBastion.timeoutEvent)
		LionBastion.timeoutEvent = nil
	end
	if LionBastion.skirmishEvent then
		stopEvent(LionBastion.skirmishEvent)
		LionBastion.skirmishEvent = nil
	end
	local specs = Game.getSpectators(LionBastion.CENTER_POS, false, false, LionBastion.RANGE_X, LionBastion.RANGE_X, LionBastion.RANGE_Y, LionBastion.RANGE_Y)
	for i = 1, #specs do
		local s = specs[i]
		if s:isMonster() then
			s:remove()
		elseif kickPlayers and s:isPlayer() then
			s:teleportTo(LionBastion.EXIT_POS)
			s:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Your time in the skirmish is over.")
		end
	end
	Game.setStorageValue(GlobalStorage.TheOrderOfTheLion.DrumeActive, -1)
	Game.setStorageValue(GlobalStorage.TheOrderOfTheLion.TotalLionCommanders, 0)
	Game.setStorageValue(GlobalStorage.TheOrderOfTheLion.TotalUsurperCommanders, 0)
end

function LionBastion.skirmishTick(token)
	if LionBastion.sessionToken ~= token then
		return
	end
	local specs = Game.getSpectators(LionBastion.CENTER_POS, false, false, LionBastion.RANGE_X, LionBastion.RANGE_X, LionBastion.RANGE_Y, LionBastion.RANGE_Y)
	local lions, usurpers, players = {}, {}, 0
	for i = 1, #specs do
		local s = specs[i]
		if s:isPlayer() then
			players = players + 1
		elseif s:isMonster() then
			local nm = s:getName():lower()
			if nm == "lion commander" then
				lions[#lions + 1] = s
			elseif nm == "usurper commander" then
				usurpers[#usurpers + 1] = s
			end
		end
	end
	if players == 0 then
		LionBastion.clearRoom(false)
		return
	end
	-- Simulate faction clash: Usurper Commanders pressure Lion Commanders, and Lion Commanders strike back
	if #lions > 0 and #usurpers > 0 then
		local targetLion = lions[math.random(#lions)]
		local dmg = math.random(220, 420) * #usurpers
		targetLion:getPosition():sendMagicEffect(CONST_ME_DRAWBLOOD)
		doTargetCombatHealth(0, targetLion, COMBAT_PHYSICALDAMAGE, -dmg, -dmg, CONST_ME_DRAWBLOOD)
		local targetUsurper = usurpers[math.random(#usurpers)]
		if targetUsurper then
			local hdmg = math.random(120, 260) * #lions
			doTargetCombatHealth(0, targetUsurper, COMBAT_HOLYDAMAGE, -hdmg, -hdmg, CONST_ME_HOLYDAMAGE)
		end
	end
	LionBastion.skirmishEvent = addEvent(LionBastion.skirmishTick, 4000, token)
end

function LionBastion.startDrume(players)
	LionBastion.clearRoom(false)
	LionBastion.sessionToken = LionBastion.sessionToken + 1
	local token = LionBastion.sessionToken

	local totalLion, totalUsurper = 0, 0
	for _, pos in ipairs(LionBastion.LION_POSITIONS) do
		local m = Game.createMonster("Lion Commander", pos, false, true)
		if m then totalLion = totalLion + 1 end
	end
	for _, pos in ipairs(LionBastion.USURPER_POSITIONS) do
		local m = Game.createMonster("Usurper Commander", pos, false, true)
		if m then totalUsurper = totalUsurper + 1 end
	end
	if totalLion == 0 or totalUsurper == 0 then
		LionBastion.clearRoom(false)
		return false
	end

	local now = os.time()
	for i = 1, #players do
		local p = players[i]
		p:setStorageValue(Storage.TheOrderOfTheLion.DrumeTimer, now + LionBastion.COOLDOWN)
		p:teleportTo(LionBastion.ENTER_POS)
		p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have 20 minutes to defeat the Usurper Commanders and Drume! Protect the Lion Commanders.")
	end
	LionBastion.ENTER_POS:sendMagicEffect(CONST_ME_TELEPORT)
	Game.setStorageValue(GlobalStorage.TheOrderOfTheLion.TotalLionCommanders, totalLion)
	Game.setStorageValue(GlobalStorage.TheOrderOfTheLion.TotalUsurperCommanders, totalUsurper)
	Game.setStorageValue(GlobalStorage.TheOrderOfTheLion.DrumeActive, 1)

	LionBastion.skirmishEvent = addEvent(LionBastion.skirmishTick, 4000, token)
	LionBastion.timeoutEvent = addEvent(function()
		if LionBastion.sessionToken == token then
			LionBastion.clearRoom(true)
		end
	end, LionBastion.TIME_TO_KILL * 1000)
	return true
end
