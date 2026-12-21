local uglyRandLoot = {
	3577, 3582, 836, 3587, 3591, 3593, 3586, 3601,
	36444, 36445, 36446
}

local killStorageMap = {
	["gaffir"] = Storage.TheOrderOfTheCobra.GaffirKilled,
	["custodian"] = Storage.TheOrderOfTheCobra.CustodianKilled,
	["guard captain quaid"] = Storage.TheOrderOfTheCobra.QuaidKilled,
	["scarlett etzel"] = Storage.TheOrderOfTheCobra.ScarlettKilled,
}

function onThink(creature, interval)
	if not creature or not creature:isMonster() then
		return true
	end
	if creature:getName():lower() == "scarlett etzel" and CobraBastion.state and CobraBastion.state.bossId == creature:getId() then
		local st = CobraBastion.state
		st.elapsed = st.elapsed + interval
		if st.vulnerableUntil and st.elapsed >= st.vulnerableUntil then
			st.vulnerableUntil = nil
			creature:setMoveLocked(false)
		end
		if st.armorAt and st.elapsed >= st.armorAt then
			CobraBastion.createArmor()
			st.armorAt = nil
		end
	end
	return true
end

function onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	if not creature or not creature:isMonster() then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local cname = creature:getName():lower()

	if cname == "kesar" then
		return 0, 0, 0, 0
	end

	if cname == "ugly monster" then
		if math.random(100) == 100 then
			local roll = math.random(100)
			local pick = roll >= 98 and uglyRandLoot[math.random(9, 11)] or uglyRandLoot[math.random(1, 8)]
			if pick then
				Game.createItem(pick, 1, creature:getPosition())
			end
		end
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	if cname == "gaffir" or cname == "guard captain quaid" then
		local cid = creature:getId()
		if not CobraBastion.uglyTriggered[cid] and Game.getStorageValue(GlobalStorage.TheOrderOfTheCobra.UglyMonster) ~= 1 then
			local dmg = math.abs(primaryDamage) + math.abs(secondaryDamage)
			if math.random(1, 1000000) < dmg then
				CobraBastion.uglyTriggered[cid] = true
				local um = Game.createMonster("Ugly Monster", creature:getPosition())
				if um then
					local umId = um:getId()
					CobraBastion.uglyMonsterId = umId
					Game.setStorageValue(GlobalStorage.TheOrderOfTheCobra.UglyMonster, 1)
					CobraBastion.uglyRemoveEvent = addEvent(function()
						local m = Monster(umId)
						if m then m:remove() end
						Game.setStorageValue(GlobalStorage.TheOrderOfTheCobra.UglyMonster, 0)
					end, 60 * 1000)
				end
			end
		end
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	if cname == "scarlett etzel" then
		if primaryType == COMBAT_HEALING then
			return primaryDamage, primaryType, secondaryDamage, secondaryType
		end
		local st = CobraBastion.state
		if not st or st.bossId ~= creature:getId() then
			return primaryDamage, primaryType, secondaryDamage, secondaryType
		end
		if not st.vulnerableUntil or st.elapsed >= st.vulnerableUntil then
			creature:addHealth(5000)
			creature:getPosition():sendMagicEffect(CONST_ME_POFF)
			return 0, primaryType, 0, secondaryType
		end
		if CobraBastion.scarlettMirrors(creature) then
			st.vulnerableUntil = nil
			creature:setMoveLocked(false)
			local specs = Game.getSpectators(creature:getPosition(), false, true, 2, 2, 2, 2)
			for i = 1, #specs do
				doTargetCombatHealth(creature, specs[i], COMBAT_EARTHDAMAGE, -7500, -7500, CONST_ME_GROUNDSHAKER)
			end
			return 7500, primaryType, 0, secondaryType
		end
	end

	return primaryDamage, primaryType, secondaryDamage, secondaryType
end

function onPrepareDeath(creature, killer)
	if not creature or not creature:isMonster() then
		return true
	end
	local cname = creature:getName():lower()
	if cname == "lion commander" then
		local tot = Game.getStorageValue(GlobalStorage.TheOrderOfTheLion.TotalLionCommanders)
		if tot > 1 then
			Game.setStorageValue(GlobalStorage.TheOrderOfTheLion.TotalLionCommanders, tot - 1)
		else
			local specs = Game.getSpectators(LionBastion.CENTER_POS, false, false, LionBastion.RANGE_X, LionBastion.RANGE_X, LionBastion.RANGE_Y, LionBastion.RANGE_Y)
			for i = 1, #specs do
				local s = specs[i]
				if s:isMonster() then
					s:remove()
				elseif s:isPlayer() then
					s:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You lost the skirmish.")
					s:teleportTo(LionBastion.EXIT_POS)
				end
			end
			LionBastion.EXIT_POS:sendMagicEffect(CONST_ME_TELEPORT)
			LionBastion.clearRoom(false)
		end
	elseif cname == "usurper commander" then
		local tot = Game.getStorageValue(GlobalStorage.TheOrderOfTheLion.TotalUsurperCommanders)
		if tot > 0 then
			Game.setStorageValue(GlobalStorage.TheOrderOfTheLion.TotalUsurperCommanders, tot - 1)
			if tot == 1 then
				Game.createMonster("Kesar", Position(32444, 32515, 7), false, true)
				local drume = Game.createMonster("Drume", Position(32444, 32516, 7), false, true)
				if drume and drume.setReward and drume:getType():isRewardBoss() then
					drume:setReward(true)
				end
			end
		end
	end
	return true
end

function onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	if not creature or not creature:isMonster() then
		return true
	end
	local cname = creature:getName():lower()

	CobraBastion.uglyTriggered[creature:getId()] = nil
	if cname == "ugly monster" then
		if CobraBastion.uglyRemoveEvent then
			stopEvent(CobraBastion.uglyRemoveEvent)
			CobraBastion.uglyRemoveEvent = nil
		end
		Game.setStorageValue(GlobalStorage.TheOrderOfTheCobra.UglyMonster, 0)
		return true
	end

	local stor = killStorageMap[cname]
	if stor then
		local dmgMap = creature:getDamageMap()
		for pid, _ in pairs(dmgMap) do
			local p = Player(pid)
			if p then
				if p:getStorageValue(stor) < 1 then
					p:setStorageValue(stor, 1)
				end
				if p:getStorageValue(Storage.TheOrderOfTheCobra.Questline) < 2 and cname == "scarlett etzel" then
					p:setStorageValue(Storage.TheOrderOfTheCobra.Questline, 2)
				end
				if cname == "scarlett etzel" and getAchievementInfoByName and getAchievementInfoByName("A Study in Scarlett") then
					p:addAchievement("A Study in Scarlett")
				end
			end
		end
		if cname == "scarlett etzel" then
			CobraBastion.state = nil
			CobraBastion.createArmor()
		end
		return true
	end

	if cname == "drume" then
		local dmgMap = creature:getDamageMap()
		for pid, _ in pairs(dmgMap) do
			local p = Player(pid)
			if p and p:getStorageValue(Storage.TheOrderOfTheLion.DrumeKilled) < 1 then
				p:setStorageValue(Storage.TheOrderOfTheLion.DrumeKilled, 1)
				if p:getStorageValue(Storage.TheOrderOfTheLion.Questline) < 2 then
					p:setStorageValue(Storage.TheOrderOfTheLion.Questline, 2)
				end
			end
		end
		addEvent(function() LionBastion.clearRoom(true) end, 60 * 1000)
		return true
	end

	return true
end
