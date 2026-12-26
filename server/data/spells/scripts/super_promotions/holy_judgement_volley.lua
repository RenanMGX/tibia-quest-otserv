local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SERAPH_DECREE)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaValues(player, level, maglevel)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local weapAtk = (SuperPromotions and SuperPromotions.getEquippedWeaponAttack) and SuperPromotions.getEquippedWeaponAttack(player) or 45
	local skillTotal = distSkill * weapAtk
	local min = (level / 5) + (skillTotal * 0.090) + (maglevel * 6.2) + 75
	local max = (level / 5) + (skillTotal * 0.116) + (maglevel * 8.4) + 115
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and SuperPromotions and SuperPromotions.consumeSeraphSeals then
		local stacks = SuperPromotions.consumeSeraphSeals(target)
		if stacks > 0 then
			local burst = math.floor(((player:getMagicLevel() * 2.4) + (player:getEffectiveSkillLevel(SKILL_DISTANCE) * 1.05)) * stacks)
			if SuperPromotions.safeSecondaryCombat then
				SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_HOLYDAMAGE, burst, math.floor(burst * 1.15), CONST_ME_HOLYDAMAGE, true)
			end
			player:addHealth(60 * stacks)
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
