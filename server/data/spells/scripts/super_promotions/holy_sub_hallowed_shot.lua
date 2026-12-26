local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SERAPH_SMITE or CONST_ME_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SERAPH_BOLT)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)

function onGetFormulaValues(player, skill, attack, factor)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local ml = player:getMagicLevel()
	local lvl = player:getLevel() / 5
	local weapAtk = (SuperPromotions and SuperPromotions.getEquippedWeaponAttack) and SuperPromotions.getEquippedWeaponAttack(player) or math.max(35, attack or 0)
	local min = lvl + (distSkill * 1.45) + (weapAtk * 0.85) + (ml * 1.2) + 18
	local max = lvl + (distSkill * 1.95) + (weapAtk * 1.15) + (ml * 1.8) + 30
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and SuperPromotions and SuperPromotions.safeSecondaryCombat then
		local hMin = math.floor(18 + (player:getMagicLevel() * 1.1))
		local hMax = math.floor(28 + (player:getMagicLevel() * 1.6))
		SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_HOLYDAMAGE, hMin, hMax, CONST_ME_HOLYDAMAGE, true)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
