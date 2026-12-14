local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_PURPLESMOKE)
combat:setArea(createCombatArea(AREA_BEAM7))

local curse = Condition(CONDITION_CURSED)
curse:setParameter(CONDITION_PARAM_DELAYED, true)
curse:addDamage(4, 1500, -85)
combat:setCondition(curse)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.4) + 75
	local max = (level / 5) + (maglevel * 10.8) + 120
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	if target and target ~= creature and SuperPromotions and SuperPromotions.activeMarks then
		SuperPromotions.activeMarks[target:getId()] = { kind = "death", untilTs = os.time() + 5 }
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
