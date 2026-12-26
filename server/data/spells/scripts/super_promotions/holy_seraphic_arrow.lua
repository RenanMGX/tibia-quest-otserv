local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SERAPH_BOLT)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)

function onGetFormulaValues(player, skill, attack, factor)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local maglevel = player:getMagicLevel()
	local lvl = player:getLevel() / 5
	local weapAtk = (SuperPromotions and SuperPromotions.getEquippedWeaponAttack) and SuperPromotions.getEquippedWeaponAttack(player) or math.max(35, attack or 0)
	local skillTotal = distSkill * weapAtk
	local min = lvl + (skillTotal * 0.115) + (maglevel * 6.5) + 85
	local max = lvl + (skillTotal * 0.145) + (maglevel * 9.0) + 125
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	local holyMin = math.floor((player:getLevel() / 6) + (player:getMagicLevel() * 2.8) + 40)
	local holyMax = math.floor((player:getLevel() / 6) + (player:getMagicLevel() * 4.0) + 70)
	if SuperPromotions and SuperPromotions.safeSecondaryCombat then
		SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_HOLYDAMAGE, holyMin, holyMax, CONST_ME_HOLYDAMAGE, true)
	end
	if SuperPromotions and SuperPromotions.addSeraphSeal then
		SuperPromotions.addSeraphSeal(player, target, 8)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
