local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_EARTHDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GAIA_BLOOM)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 5.2) + 65
	local max = (level / 5) + (maglevel * 7.6) + 95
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
		local burst = math.floor((player:getMagicLevel() * 2.1) + 45)
		if SuperPromotions and SuperPromotions.safeSecondaryCombat then
			SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_EARTHDAMAGE, burst, math.floor(burst * 1.15), CONST_ME_VERDANT_BLOOM or CONST_ME_CARNIPHILA, true)
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local ok = combat:execute(creature, var)
	local player = creature:getPlayer()
	if ok and player then
		local heal = math.min(950, math.max(150, math.floor(player:getMaxHealth() * 0.08)))
		if SuperPromotions and SuperPromotions.getHealingBonusPct then
			local bonus = SuperPromotions.getHealingBonusPct(player)
			if bonus > 0 then
				heal = math.min(1150, math.floor(heal * (1 + bonus / 100)))
			end
		end
		doTargetCombatHealth(0, player, COMBAT_HEALING, heal, heal, CONST_ME_MAGIC_GREEN)
		local sapStor = (SuperPromotions and SuperPromotions.config and SuperPromotions.config.storages and SuperPromotions.config.storages.terraSapShield) or 650033
		player:setStorageValue(sapStor, os.time() + 5)
		if SuperPromotions and SuperPromotions.grantBarrier then
			SuperPromotions.grantBarrier(player, math.min(340, math.max(90, math.floor(85 + player:getMagicLevel() * 1.4))), 5000)
		end
	end
	return ok
end
