local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HITAREA)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_ENCHANTEDSPEAR)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)

local slow = Condition(CONDITION_PARALYZE)
slow:setParameter(CONDITION_PARAM_TICKS, 3000)
slow:setFormula(-0.35, 0, -0.35, 0)

function onGetFormulaValues(player, skill, attack, factor)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local min = (distSkill * 1.55) + (shieldSkill * 0.9) + (attack * 0.75) + (player:getLevel() / 4) + 35
	local max = (distSkill * 2.05) + (shieldSkill * 1.2) + (attack * 1.0) + (player:getLevel() / 4) + 60
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	if target:isMonster() and not target:getMaster() then
		target:addCondition(slow)
	end
	local heal = math.floor(130 + (player:getLevel() * 0.35))
	player:addHealth(heal)
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
