local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SERAPH_DECREE)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaValues(player, level, maglevel)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local min = (level / 5) + (maglevel * 5.4) + (distSkill * 1.5) + 55
	local max = (level / 5) + (maglevel * 7.6) + (distSkill * 2.0) + 85
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and SuperPromotions and SuperPromotions.consumeSeraphSeals then
		local stacks = SuperPromotions.consumeSeraphSeals(target)
		if stacks > 0 then
			local burst = math.floor(((player:getMagicLevel() * 2.0) + (player:getEffectiveSkillLevel(SKILL_DISTANCE) * 0.7)) * stacks)
			if target:isPlayer() then burst = math.max(1, math.floor(burst * 0.5)) end
			local prevGuard = SuperPromotions.procGuard
			SuperPromotions.procGuard = true
			doTargetCombatHealth(player:getId(), target, COMBAT_HOLYDAMAGE, -burst, -math.floor(burst * 1.15), CONST_ME_HOLYDAMAGE)
			SuperPromotions.procGuard = prevGuard
			player:addHealth(55 * stacks)
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
