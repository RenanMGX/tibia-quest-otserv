-- Falcon Bastion Creature Events (Miniboss Progression + Grand Master Oberon Debate/Immunity/Death)
function onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	if not creature or not creature:isMonster() then
		return true
	end

	local name = creature:getName():lower()
	local damageMap = creature:getDamageMap()

	-- 5 Falcon Mini-Bosses Progression Unlocks for all attackers
	if name == "grand commander soeren"
		or name == "preceptor lazare"
		or name == "grand chaplain gaunder"
		or name == "grand canon dominus"
		or name == "dazed leaf golem" then
		for cid, _ in pairs(damageMap) do
			local attacker = Player(cid)
			if attacker then
				if name == "grand commander soeren" then
					attacker:setStorageValue(Storage.TheOrderOfTheFalcon.SoerenKilled, 1)
					if attacker:getStorageValue(Storage.TheOrderOfTheFalcon.LazareKilled) >= 1 then
						attacker:setStorageValue(Storage.TheOrderOfTheFalcon.LowerBastionAccess, 1)
						attacker:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Having defeated both Grand Commander Soeren and Preceptor Lazare, the lower bastion doors now yield to you.")
					else
						attacker:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have defeated Grand Commander Soeren. Defeat Preceptor Lazare as well to unlock the lower bastion doors.")
					end
				elseif name == "preceptor lazare" then
					attacker:setStorageValue(Storage.TheOrderOfTheFalcon.LazareKilled, 1)
					if attacker:getStorageValue(Storage.TheOrderOfTheFalcon.SoerenKilled) >= 1 then
						attacker:setStorageValue(Storage.TheOrderOfTheFalcon.LowerBastionAccess, 1)
						attacker:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Having defeated both Grand Commander Soeren and Preceptor Lazare, the lower bastion doors now yield to you.")
					else
						attacker:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have defeated Preceptor Lazare. Defeat Grand Commander Soeren as well to unlock the lower bastion doors.")
					end
				elseif name == "grand chaplain gaunder" then
					attacker:setStorageValue(Storage.TheOrderOfTheFalcon.GaunderKilled, 1)
					if attacker:getStorageValue(Storage.TheOrderOfTheFalcon.DominusKilled) >= 1 then
						attacker:setStorageValue(Storage.TheOrderOfTheFalcon.UndergroundBastionAccess, 1)
						attacker:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Having defeated both Grand Chaplain Gaunder and Grand Canon Dominus, the underground bastion doors now yield to you.")
					else
						attacker:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have defeated Grand Chaplain Gaunder. Defeat Grand Canon Dominus as well to unlock the underground bastion.")
					end
				elseif name == "grand canon dominus" then
					attacker:setStorageValue(Storage.TheOrderOfTheFalcon.DominusKilled, 1)
					attacker:setStorageValue(Storage.TheOrderOfTheFalcon.BoatShortcut, 1)
					if attacker:getStorageValue(Storage.TheOrderOfTheFalcon.GaunderKilled) >= 1 then
						attacker:setStorageValue(Storage.TheOrderOfTheFalcon.UndergroundBastionAccess, 1)
						attacker:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You defeated Grand Canon Dominus and unlocked both the Zao boat shortcut and the underground bastion doors.")
					else
						attacker:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have defeated Grand Canon Dominus and unlocked the boat shortcut to Zao Steppe.")
					end
				elseif name == "dazed leaf golem" then
					attacker:setStorageValue(Storage.TheOrderOfTheFalcon.DazedLeafGolemKilled, 1)
					attacker:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have defeated the Dazed Leaf Golem! The energy barrier beneath the bastion now yields to you.")
				end
			end
		end
		return true
	end

	-- Grand Master Oberon death: quest progress + secret achievements
	if name == "grand master oberon" then
		local rewarded = {}
		for cid, _ in pairs(damageMap) do
			local p = Player(cid)
			if p then
				rewarded[p:getGuid()] = p
			end
		end
		local specs = Game.getSpectators(FalconBastion.POS.OBERON_ROOM_CENTER, false, true, 10, 10, 8, 8)
		for i = 1, #specs do
			rewarded[specs[i]:getGuid()] = specs[i]
		end

		for _, p in pairs(rewarded) do
			if p:getStorageValue(Storage.TheOrderOfTheFalcon.BastionAccess) < 2 then
				p:setStorageValue(Storage.TheOrderOfTheFalcon.BastionAccess, 2)
			end
			p:setStorageValue(Storage.TheOrderOfTheFalcon.OberonKilled, 1)
			p:addAchievement("Millennial Falcon")
			if FalconBastion.countReadBooks(p) >= 9 then
				p:addAchievement("Master Debater")
			end
		end

		FalconBastion.oberonState = nil
		if FalconBastion.oberonTimeoutEvent then
			stopEvent(FalconBastion.oberonTimeoutEvent)
			FalconBastion.oberonTimeoutEvent = nil
		end
		-- Remove leftover summoned knights/paladins inside the sanctum
		local roomSpecs = Game.getSpectators(FalconBastion.POS.OBERON_ROOM_CENTER, false, false, 10, 10, 8, 8)
		for i = 1, #roomSpecs do
			local s = roomSpecs[i]
			if s:isMonster() and s:getId() ~= creature:getId() then
				s:remove()
			end
		end
		return true
	end

	return true
end

function onThink(creature, interval)
	if not creature or not creature:isMonster() then
		return true
	end
	local state = FalconBastion.oberonState
	if not state or state.bossId ~= creature:getId() then
		return true
	end
	if state.immune and state.activePromptIdx then
		local now = os.time()
		if now - (state.lastRemindAt or 0) >= 12 then
			state.lastRemindAt = now
			creature:say(FalconBastion.DEBATE_PAIRS[state.activePromptIdx].prompt, TALKTYPE_MONSTER_SAY)
		end
	end
	return true
end

function onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	if not creature or not creature:isMonster() then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local state = FalconBastion.oberonState
	if not state or state.bossId ~= creature:getId() then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	if primaryType == COMBAT_HEALING then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	if state.immune then
		creature:getPosition():sendMagicEffect(CONST_ME_POFF)
		return 0, primaryType, 0, secondaryType
	end

	local totalDmg = math.abs(primaryDamage) + math.abs(secondaryDamage)
	local curHp = creature:getHealth()
	local maxHp = creature:getMaxHealth()
	-- Trigger 3 full-heal debate phases as health falls below 45% (13500 HP)
	if state.healsLeft > 0 and (curHp - totalDmg) <= math.floor(maxHp * 0.45) then
		FalconBastion.triggerOberonPhase(creature)
		return 0, primaryType, 0, secondaryType
	end

	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
