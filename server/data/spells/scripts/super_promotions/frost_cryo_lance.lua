local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_ICEATTACK)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_ICE)

local chill = Condition(CONDITION_PARALYZE)
chill:setParameter(CONDITION_PARAM_TICKS, 3000)
chill:setFormula(-0.30, 0, -0.30, 0)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 5.6) + 55
	local max = (level / 5) + (maglevel * 7.8) + 85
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
