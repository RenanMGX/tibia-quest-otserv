local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HITAREA)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_ROYALSPEAR)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)

function onGetFormulaValues(player, skill, attack, factor)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local levelTotal = player:getLevel() / 4
	local min = (distSkill * 1.45) + (attack * 0.75) + levelTotal + 35
	local max = (distSkill * 1.95) + (attack * 1.05) + levelTotal + 60
	return -min, -max
end

combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	local holyMin = math.floor((player:getLevel() / 6) + (player:getMagicLevel() * 3.2) + 35)
	local holyMax = math.floor((player:getLevel() / 6) + (player:getMagicLevel() * 4.5) + 60)
	doTargetCombatHealth(player:getId(), target, COMBAT_HOLYDAMAGE, -holyMin, -holyMax, CONST_ME_HOLYDAMAGE)

	local healAmount = math.floor(110 + (player:getLevel() * 0.35))
	player:addHealth(healAmount)
	return true
end

combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
