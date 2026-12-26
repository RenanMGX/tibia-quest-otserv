local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)

function onGetFormulaValues(player, skill, attack, factor)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local lvl = player:getLevel() / 4
	local weapAtk = (SuperPromotions and SuperPromotions.getEquippedWeaponAttack) and SuperPromotions.getEquippedWeaponAttack(player) or math.max(35, attack or 0)
	local skillTotal = skill * weapAtk
	local min = (skillTotal * 0.105) + (shieldSkill * 2.2) + lvl + 55
	local max = (skillTotal * 0.135) + (shieldSkill * 2.9) + lvl + 90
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
	local holyMin = math.floor((player:getLevel() / 6) + (player:getEffectiveSkillLevel(SKILL_SHIELD) * 1.6) + 30)
	local holyMax = math.floor((player:getLevel() / 6) + (player:getEffectiveSkillLevel(SKILL_SHIELD) * 2.2) + 55)
	if SuperPromotions and SuperPromotions.safeSecondaryCombat then
		SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_HOLYDAMAGE, holyMin, holyMax, CONST_ME_HOLYDAMAGE, true)
	end
	if SuperPromotions and SuperPromotions.addClassResource then
		SuperPromotions.addClassResource(player, "fervor", 1, 5, 16000, "Fervor Templário", "holy")
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
