local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SERAPH_DECREE)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SERAPH_BOLT)

function onGetFormulaValues(player, level, maglevel)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local weapAtk = (SuperPromotions and SuperPromotions.getEquippedWeaponAttack) and SuperPromotions.getEquippedWeaponAttack(player) or 45
	local skillTotal = distSkill * weapAtk
	local min = (level / 4) + (skillTotal * 0.145) + (maglevel * 7.2) + 95
	local max = (level / 4) + (skillTotal * 0.185) + (maglevel * 9.8) + 145
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and SuperPromotions and SuperPromotions.consumeSeraphSeals then
		local stacks = SuperPromotions.consumeSeraphSeals(target)
		if stacks > 0 then
			local bonus = math.floor(((player:getMagicLevel() * 2.5) + (player:getEffectiveSkillLevel(SKILL_DISTANCE) * 1.1)) * stacks)
			if SuperPromotions.safeSecondaryCombat then
				SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_HOLYDAMAGE, bonus, math.floor(bonus * 1.15), CONST_ME_HOLYDAMAGE, true)
			end
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
