local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_BLOCKHIT)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)

function onGetFormulaValues(player, skill, attack, factor)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local skillTotal = skill * attack
	local levelTotal = player:getLevel() / 4
	local min = (skillTotal * 0.125) + (shieldSkill * 2.2) + levelTotal + 35
	local max = (skillTotal * 0.165) + (shieldSkill * 3.0) + levelTotal + 60
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	if target:isMonster() and not target:getMaster() then
		doChallengeCreature(player, target)
	end
	local hMin = math.floor(140 + (player:getEffectiveSkillLevel(SKILL_SHIELD) * 1.4))
	local hMax = math.floor(210 + (player:getEffectiveSkillLevel(SKILL_SHIELD) * 1.9))
	doTargetCombatHealth(player:getId(), target, COMBAT_HOLYDAMAGE, -hMin, -hMax, CONST_ME_HOLYDAMAGE)
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
