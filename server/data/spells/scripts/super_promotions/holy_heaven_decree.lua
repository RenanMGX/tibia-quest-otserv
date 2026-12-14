dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYAREA)
combat:setArea(createCombatArea(AREA_CROSS5X5))

function onGetFormulaValues(player, level, maglevel)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local min = (level / 5) + (maglevel * 7.8) + (distSkill * 2.2) + 95
	local max = (level / 5) + (maglevel * 11.2) + (distSkill * 3.0) + 150
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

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
		local hMin = math.floor((player:getLevel() / 5) + (player:getMagicLevel() * 11.0) + 180)
		local hMax = math.floor((player:getLevel() / 5) + (player:getMagicLevel() * 15.0) + 260)
		for _, ally in ipairs(specs) do
			if ally and ally:isPlayer() then
				doTargetCombatHealth(0, ally, COMBAT_HEALING, hMin, hMax, CONST_ME_HOLYDAMAGE)
			end
		end
	end
	return true
end
