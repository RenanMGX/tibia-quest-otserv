local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SERAPH_SMITE or CONST_ME_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SERAPH_BOLT)

function onGetFormulaValues(player, level, maglevel)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local weapAtk = (SuperPromotions and SuperPromotions.getEquippedWeaponAttack) and SuperPromotions.getEquippedWeaponAttack(player) or 45
	local min = (level / 5) + (distSkill * 3.1) + (weapAtk * 1.4) + (maglevel * 2.2) + 30
	local max = (level / 5) + (distSkill * 4.3) + (weapAtk * 1.9) + (maglevel * 3.2) + 48
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and SuperPromotions and SuperPromotions.addSeraphSeal then
		SuperPromotions.addSeraphSeal(player, target, 8)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
