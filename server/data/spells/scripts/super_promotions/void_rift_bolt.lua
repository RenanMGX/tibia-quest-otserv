local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MORTAREA)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_VOID_ORB)

local curse = Condition(CONDITION_CURSED)
curse:setParameter(CONDITION_PARAM_DELAYED, true)
curse:addDamage(4, 1500, -65)
combat:setCondition(curse)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 4.6) + 45
	local max = (level / 5) + (maglevel * 6.6) + 75
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		local tid = target:getId()
		local now = os.time()
		local hadEntropy = SuperPromotions and SuperPromotions.activeMarks and SuperPromotions.activeMarks[tid]
			and SuperPromotions.activeMarks[tid].kind == "entropy" and SuperPromotions.activeMarks[tid].untilTs >= now
		local manaGain = hadEntropy and 75 or 40
		if player:hasCondition(CONDITION_MANASHIELD) then
			manaGain = manaGain + 25
		end
		player:addMana(manaGain)
		if SuperPromotions and SuperPromotions.activeMarks then
			SuperPromotions.activeMarks[tid] = { kind = "entropy", pct = 8, untilTs = now + 6 }
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
