local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GROUNDSHAKER)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetFormulaValues(player, skill, attack, factor)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local min = (distSkill * 1.65) + (shieldSkill * 1.2) + (player:getLevel() / 4) + 45
	local max = (distSkill * 2.2) + (shieldSkill * 1.6) + (player:getLevel() / 4) + 75
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target:isMonster() and not target:getMaster() then
		doChallengeCreature(player, target)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		player:addMana(180)
		player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
	end
	return true
end
