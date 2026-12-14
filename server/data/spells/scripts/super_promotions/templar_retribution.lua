local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYDAMAGE)
combat:setArea(createCombatArea(AREA_SQUARE1X1))

local slow = Condition(CONDITION_PARALYZE)
slow:setParameter(CONDITION_PARAM_TICKS, 3000)
slow:setFormula(-0.35, 0, -0.35, 0)

function onGetFormulaValues(player, skill, attack, factor)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local meleeSkill = math.max(
		player:getEffectiveSkillLevel(SKILL_SWORD),
		player:getEffectiveSkillLevel(SKILL_AXE),
		player:getEffectiveSkillLevel(SKILL_CLUB)
	)
	local hpFactor = player:getMaxHealth() * 0.025
	local min = (shieldSkill * 2.1) + (meleeSkill * 1.4) + hpFactor + 45
	local max = (shieldSkill * 2.8) + (meleeSkill * 1.9) + (hpFactor * 1.25) + 80
	return -min, -max
end

combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	if target and target:isMonster() and not target:getMaster() then
		target:addCondition(slow)
	end
	return true
end

combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
