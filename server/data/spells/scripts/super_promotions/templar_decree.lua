local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYAREA)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

local slow = Condition(CONDITION_PARALYZE)
slow:setParameter(CONDITION_PARAM_TICKS, 3000)
slow:setFormula(-0.30, 0, -0.30, 0)

function onGetFormulaValues(player, level, maglevel)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local hpScale = player:getMaxHealth() * 0.045
	local min = (level / 4) + (shieldSkill * 2.8) + hpScale + 50
	local max = (level / 4) + (shieldSkill * 3.8) + (hpScale * 1.35) + 85
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target:isMonster() and not target:getMaster() then
		doChallengeCreature(player, target)
		target:addCondition(slow)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
