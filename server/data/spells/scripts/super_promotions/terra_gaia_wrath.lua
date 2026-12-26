local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_EARTHDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GAIA_BLOOM)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.0) + 75
	local max = (level / 5) + (maglevel * 10.4) + 120
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	local tid = target:getId()
	local hasSpores = SuperPromotions and SuperPromotions.activeMarks and SuperPromotions.activeMarks[tid]
		and SuperPromotions.activeMarks[tid].kind == "spores" and (SuperPromotions.activeMarks[tid].untilTs or 0) >= os.time()
	if target:hasCondition(CONDITION_POISON) or hasSpores then
		target:removeCondition(CONDITION_POISON)
		if hasSpores then
			SuperPromotions.activeMarks[tid] = nil
		end
		local burst = math.floor((player:getMagicLevel() * 2.5) + 55)
		if SuperPromotions and SuperPromotions.safeSecondaryCombat then
			SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_EARTHDAMAGE, burst, math.floor(burst * 1.15), CONST_ME_CARNIPHILA, true)
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local ok = combat:execute(creature, var)
	local player = creature:getPlayer()
	if ok and player then
		local heal = math.min(900, math.max(120, math.floor(player:getMaxHealth() * 0.07)))
		doTargetCombatHealth(0, player, COMBAT_HEALING, heal, heal, CONST_ME_MAGIC_GREEN)
	end
	return ok
end
