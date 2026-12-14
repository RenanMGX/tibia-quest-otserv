dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_FIREAREA)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

local burn = Condition(CONDITION_FIRE)
burn:setParameter(CONDITION_PARAM_DELAYED, true)
burn:addDamage(4, 2000, -95)
combat:setCondition(burn)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.8) + 80
	local max = (level / 5) + (maglevel * 12.2) + 140
	return -min, -max
end

combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	return combat:execute(creature, var)
end
