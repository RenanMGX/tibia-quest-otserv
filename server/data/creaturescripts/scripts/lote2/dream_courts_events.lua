-- Lote 2: The Dream Courts Boss Events (Death, Faceless Bane Phases, Izcandar Forms, Maxxenius Generator Shield)

HuntVaults = HuntVaults or {}
HuntVaults._facelessWaves = HuntVaults._facelessWaves or {}
HuntVaults._izcandarCooldown = HuntVaults._izcandarCooldown or {}
HuntVaults._alptramunSummons = HuntVaults._alptramunSummons or 0

local DREAMSCAR_BOSSES = {
	["plagueroot"] = Storage.TheDreamCourts.PlaguerootTimer,
	["malofur mangrinder"] = Storage.TheDreamCourts.MalofurTimer,
	["maxxenius"] = Storage.TheDreamCourts.MaxxeniusTimer,
	["alptramun"] = Storage.TheDreamCourts.AlptramunTimer,
	["izcandar the banished"] = Storage.TheDreamCourts.IzcandarTimer,
	["izcandar champion of winter"] = Storage.TheDreamCourts.IzcandarTimer,
	["izcandar champion of summer"] = Storage.TheDreamCourts.IzcandarTimer,
}

local function rewardArenaPlayers(creature, fromPos, toPos, callback)
	local credited = {}
	local function handlePlayer(p)
		if not p or credited[p:getId()] then
			return
		end
		credited[p:getId()] = true
		callback(p)
	end
	for pid, _ in pairs(creature:getDamageMap()) do
		handlePlayer(Player(pid))
	end
	if fromPos and toPos and SoulWar and SoulWar.getSpectatorsInBox then
		for _, p in ipairs(SoulWar.getSpectatorsInBox(fromPos, toPos, true)) do
			handlePlayer(p)
		end
	end
end

local function clearArenaSummons(fromPos, toPos)
	if not (fromPos and toPos and SoulWar and SoulWar.getSpectatorsInBox) then
		return
	end
	for _, c in ipairs(SoulWar.getSpectatorsInBox(fromPos, toPos, false)) do
		if c:isMonster() then
			c:remove()
		end
	end
end

function onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	if not creature or creature:isPlayer() then
		return true
	end
	local cname = creature:getName()
	local low = cname:lower()

	-- 1. Faceless Bane (Buried Cathedral)
	if low == "faceless bane" then
		HuntVaults._facelessWaves[creature:getId()] = nil
		rewardArenaPlayers(creature, Position(33605, 32552, 13), Position(33629, 32572, 13), function(p)
			p:setStorageValue(Storage.TheDreamCourts.FacelessKilled, 1)
			p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You defeated Faceless Bane inside the Buried Cathedral!")
		end)
		return true
	end

	-- 2. The Nightmare Beast (Final Boss)
	if low == "the nightmare beast" then
		rewardArenaPlayers(creature, Position(32195, 32035, 15), Position(32222, 32057, 15), function(p)
			p:setStorageValue(Storage.TheDreamCourts.NightmareKilled, 1)
			if not p:hasOutfit(1146, 3) then
				p:addOutfitAddon(1146, 3)
				p:addOutfitAddon(1147, 3)
				p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You defeated The Nightmare Beast and unlocked the full Dream Warrior Outfit!")
			else
				p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You defeated The Nightmare Beast!")
			end
		end)
		return true
	end

	-- 3. Daily Rotating Dream Scar Bosses
	if DREAMSCAR_BOSSES[low] then
		local dsFrom, dsTo = Position(32197, 32037, 14), Position(32217, 32059, 14)
		rewardArenaPlayers(creature, dsFrom, dsTo, function(p)
			local cnt = math.max(0, p:getStorageValue(Storage.TheDreamCourts.DreamScarBossCount)) + 1
			p:setStorageValue(Storage.TheDreamCourts.DreamScarBossCount, cnt)
			p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You defeated %s in the Dream Scar! (Dream Scar victories: %d)", cname, cnt))
		end)
		addEvent(function()
			clearArenaSummons(dsFrom, dsTo)
		end, 1500)
		return true
	end

	-- 4. Alptramun escalating dream summons (Unpleasant -> Horrible -> Nightmarish -> Mind-Wrecking)
	if low == "unpleasant dream" or low == "horrible dream" or low == "nightmarish dream" or low == "mind-wrecking dream" then
		local boss = Creature("Alptramun")
		if boss then
			local count = (HuntVaults._alptramunSummons or 0) + 1
			HuntVaults._alptramunSummons = count
			if count <= 18 then
				local nextName = "Unpleasant Dream"
				if count > 12 then
					nextName = "Mind-Wrecking Dream"
				elseif count > 8 then
					nextName = "Nightmarish Dream"
				elseif count > 4 then
					nextName = "Horrible Dream"
				end
				addEvent(function(mn)
					if Creature("Alptramun") then
						Game.createMonster(mn, Position(32208, 32048, 14), true, true)
					end
				end, 3000, nextName)
			end
		end
		return true
	end

	-- 5. Plant Abomination summons two Plant Attendants on death if Plagueroot lives
	if low == "plant abomination" and Creature("Plagueroot") then
		local pos = creature:getPosition()
		Game.createMonster("Plant Attendant", pos, true, true)
		Game.createMonster("Plant Attendant", pos, true, true)
		return true
	end

	return true
end

function onThink(creature, interval)
	if not creature or not creature:isMonster() then
		return true
	end
	local cname = creature:getName():lower()

	-- Faceless Bane: up to 3 regeneration + Spectre waves at <= 25% HP
	if cname == "faceless bane" then
		local id = creature:getId()
		local waves = HuntVaults._facelessWaves[id] or 0
		if waves < 3 and (creature:getHealth() / math.max(1, creature:getMaxHealth())) <= 0.25 then
			HuntVaults._facelessWaves[id] = waves + 1
			creature:addHealth(creature:getMaxHealth())
			local pos = creature:getPosition()
			pos:sendMagicEffect(CONST_ME_MORTAREA)
			creature:say("The shadows of the cathedral sustain me!", TALKTYPE_MONSTER_YELL)
			Game.createMonster("Burster Spectre", pos, true, true)
			Game.createMonster("Gazer Spectre", pos, true, true)
			Game.createMonster("Ripper Spectre", pos, true, true)
		end
		return true
	end

	-- Izcandar Form Swap (East x >= 32208 -> Winter, West x <= 32207 -> Summer)
	if cname == "izcandar the banished" or cname == "izcandar champion of winter" or cname == "izcandar champion of summer" then
		local now = os.time()
		if now - (HuntVaults._izcandarCooldown.last or 0) < 8 then
			return true
		end
		local pos = creature:getPosition()
		local targetForm = (pos.x >= 32208) and "Izcandar Champion Of Winter" or "Izcandar Champion Of Summer"
		if cname == targetForm:lower() then
			return true
		end
		HuntVaults._izcandarCooldown.last = now
		local curHp = math.max(1, creature:getHealth())
		creature:remove()
		local nextBoss = Game.createMonster(targetForm, pos, true, true)
		if nextBoss then
			if curHp < nextBoss:getMaxHealth() then
				nextBoss:addHealth(-(nextBoss:getMaxHealth() - curHp))
			end
			pos:sendMagicEffect(pos.x >= 32208 and CONST_ME_ICEATTACK or CONST_ME_FIREAREA)
		end
		return true
	end

	return true
end

function onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	if not creature or not creature:isMonster() then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local cname = creature:getName():lower()

	-- Maxxenius takes 50% reduced damage while Generators are still active in the arena
	if cname == "maxxenius" and (primaryDamage > 0 or secondaryDamage > 0) then
		if Creature("Generator") then
			return math.floor(primaryDamage * 0.5), primaryType, math.floor(secondaryDamage * 0.5), secondaryType
		end
	end

	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
