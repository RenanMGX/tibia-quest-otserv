local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYAREA)
combat:setArea(createCombatArea(AREA_BEAM5))

function onGetFormulaValues(player, level, maglevel)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local min = (level / 4) + (maglevel * 5.2) + (distSkill * 2.0) + (shieldSkill * 1.8) + 60
	local max = (level / 4) + (maglevel * 7.6) + (distSkill * 2.7) + (shieldSkill * 2.4) + 100
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
