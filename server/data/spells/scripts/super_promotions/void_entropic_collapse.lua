local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_PURPLEENERGY)
combat:setArea(createCombatArea(AREA_BEAM7))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 6.4) + 70
	local max = (level / 5) + (maglevel * 9.6) + 115
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and SuperPromotions and SuperPromotions.activeMarks then
		local tid = target:getId()
		local m = SuperPromotions.activeMarks[tid]
		if m and m.kind == "entropy" and m.untilTs >= os.time() then
			SuperPromotions.activeMarks[tid] = nil
			local burst = math.floor((player:getMagicLevel() * 2.4) + 45)
			if target:isPlayer() then
				burst = math.max(1, math.floor(burst * 0.5))
			end
			local prevGuard = SuperPromotions.procGuard
			SuperPromotions.procGuard = true
			doTargetCombatHealth(player:getId(), target, COMBAT_DEATHDAMAGE, -burst, -math.floor(burst * 1.15), CONST_ME_VOID_SINGULARITY)
			SuperPromotions.procGuard = prevGuard
			local mpGain = player:hasCondition(CONDITION_MANASHIELD) and 95 or 55
			player:addMana(mpGain)
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
