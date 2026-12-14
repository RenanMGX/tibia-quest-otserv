dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GIANTICE)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

local frostSlow = Condition(CONDITION_PARALYZE)
frostSlow:setParameter(CONDITION_PARAM_TICKS, 3000)
frostSlow:setFormula(-0.4, 0, -0.4, 0)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.6) + 85
	local max = (level / 5) + (maglevel * 12.0) + 135
	return -min, -max
end

combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	if target and target:isMonster() and not target:getMaster() then
		target:addCondition(frostSlow)
	end
	return true
end

combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	return combat:execute(creature, var)
end
