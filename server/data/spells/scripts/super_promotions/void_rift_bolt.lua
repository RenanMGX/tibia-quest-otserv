local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MORTAREA)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_VOID_ORB)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 4.8) + 50
	local max = (level / 5) + (maglevel * 6.9) + 80
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		if SuperPromotions and SuperPromotions.activeMarks then
			SuperPromotions.activeMarks[target:getId()] = {
				kind = "entropy",
				pct = 8,
				untilTs = os.time() + 6
			}
		end
		if SuperPromotions and SuperPromotions.safeSecondaryCombat then
			local eMin = math.floor((player:getMagicLevel() * 1.1) + 20)
			local eMax = math.floor((player:getMagicLevel() * 1.6) + 32)
			SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_ENERGYDAMAGE, eMin, eMax, CONST_ME_PURPLEENERGY, true)
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
