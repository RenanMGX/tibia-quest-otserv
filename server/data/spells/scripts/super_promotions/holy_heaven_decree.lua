dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SERAPH_DECREE)
combat:setArea(createCombatArea(AREA_CROSS5X5))

function onGetFormulaValues(player, level, maglevel)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local min = (level / 5) + (maglevel * 6.8) + (distSkill * 2.0) + 80
	local max = (level / 5) + (maglevel * 9.8) + (distSkill * 2.6) + 130
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and SuperPromotions and SuperPromotions.consumeSeraphSeals then
		local stacks = SuperPromotions.consumeSeraphSeals(target)
		if stacks > 0 then
			local bonus = math.floor(((player:getMagicLevel() * 2.2) + (player:getEffectiveSkillLevel(SKILL_DISTANCE) * 0.7)) * stacks)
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
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		local specs = Game.getSpectators(player:getPosition(), false, true, 3, 3, 3, 3)
		local hMin = math.floor((player:getLevel() / 5) + (player:getMagicLevel() * 8.0) + 140)
		local hMax = math.floor((player:getLevel() / 5) + (player:getMagicLevel() * 11.0) + 210)
		local party = player:getParty()
		for _, ally in ipairs(specs) do
			if ally and ally:isPlayer() and (ally == player or (party and ally:getParty() == party)) then
				doTargetCombatHealth(0, ally, COMBAT_HEALING, hMin, hMax, CONST_ME_HOLYDAMAGE)
			end
		end
	end
	return true
end
