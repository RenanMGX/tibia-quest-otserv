local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SERAPH_DECREE)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SERAPH_BOLT)

function onGetFormulaValues(player, level, maglevel)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local min = (level / 4) + (maglevel * 6.2) + (distSkill * 2.2) + 70
	local max = (level / 4) + (maglevel * 8.8) + (distSkill * 2.8) + 115
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and SuperPromotions and SuperPromotions.consumeSeraphSeals then
		local stacks = SuperPromotions.consumeSeraphSeals(target)
		if stacks > 0 then
			local bonus = math.floor(((player:getMagicLevel() * 2.2) + (player:getEffectiveSkillLevel(SKILL_DISTANCE) * 0.8)) * stacks)
			if target:isPlayer() then bonus = math.max(1, math.floor(bonus * 0.5)) end
			local prevGuard = SuperPromotions.procGuard
			SuperPromotions.procGuard = true
			doTargetCombatHealth(player:getId(), target, COMBAT_HOLYDAMAGE, -bonus, -math.floor(bonus * 1.15), CONST_ME_HOLYDAMAGE)
			SuperPromotions.procGuard = prevGuard
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
