dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_EARTHDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_BIGPLANTS)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

local poison = Condition(CONDITION_POISON)
poison:setParameter(CONDITION_PARAM_DELAYED, true)
poison:addDamage(5, 2000, -85)
combat:setCondition(poison)

local slow = Condition(CONDITION_PARALYZE)
slow:setParameter(CONDITION_PARAM_TICKS, 4000)
slow:setFormula(-0.5, 0, -0.5, 0)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 6.5) + 70
	local max = (level / 5) + (maglevel * 10.4) + 115
	return -min, -max
end

combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	if target and target:isMonster() and not target:getMaster() then
		target:addCondition(slow)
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
