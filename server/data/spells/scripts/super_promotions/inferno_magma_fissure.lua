local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_FIREAREA)
combat:setArea(createCombatArea(AREA_BEAM7))

local burn = Condition(CONDITION_FIRE)
burn:setParameter(CONDITION_PARAM_DELAYED, true)
burn:addDamage(3, 1500, -110)
combat:setCondition(burn)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 8.6) + 95
	local max = (level / 5) + (maglevel * 13.0) + 150
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
