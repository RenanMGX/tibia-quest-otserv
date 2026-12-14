local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_ICEAREA)
combat:setArea(createCombatArea(AREA_WAVE4))

local chill = Condition(CONDITION_PARALYZE)
chill:setParameter(CONDITION_PARAM_TICKS, 3500)
chill:setFormula(-0.45, 0, -0.45, 0)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.2) + 75
	local max = (level / 5) + (maglevel * 10.6) + 120
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	if target and target:isMonster() and not target:getMaster() then
		target:addCondition(chill)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
