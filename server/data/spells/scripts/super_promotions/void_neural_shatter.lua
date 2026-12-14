local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_PURPLEENERGY)
combat:setArea(createCombatArea(AREA_SQUAREWAVE5))

local daze = Condition(CONDITION_PARALYZE)
daze:setParameter(CONDITION_PARAM_TICKS, 3000)
daze:setFormula(-0.35, 0, -0.35, 0)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.6) + 80
	local max = (level / 5) + (maglevel * 11.4) + 125
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	if target and target:isMonster() and not target:getMaster() then
		target:addCondition(daze)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
