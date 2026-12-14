local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MORTAREA)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SUDDENDEATH)
combat:setArea(createCombatArea(AREA_CIRCLE2X2))

local curse = Condition(CONDITION_CURSED)
curse:setParameter(CONDITION_PARAM_DELAYED, true)
curse:addDamage(5, 2500, -75)
combat:setCondition(curse)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 6.8) + 75
	local max = (level / 5) + (maglevel * 10.6) + 125
	return -min, -max
end

combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local siphonTracker = {}

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target then
		return true
	end
	if target ~= player then
		local pid = player:getId()
		local count = siphonTracker[pid] or 0
		if count < 4 then
			siphonTracker[pid] = count + 1
			player:addMana(65)
		end
		local energyMin = math.floor((player:getLevel() / 10) + (player:getMagicLevel() * 1.8) + 25)
		local energyMax = math.floor((player:getLevel() / 10) + (player:getMagicLevel() * 2.8) + 45)
		doTargetCombatHealth(player:getId(), target, COMBAT_ENERGYDAMAGE, -energyMin, -energyMax, CONST_ME_PURPLEENERGY)
	end
	return true
end

combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local pid = creature:getId()
	siphonTracker[pid] = 0
	local ok = combat:execute(creature, var)
	siphonTracker[pid] = nil
	return ok
end
