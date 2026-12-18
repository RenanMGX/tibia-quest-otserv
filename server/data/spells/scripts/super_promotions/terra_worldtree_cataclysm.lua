dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_EARTHDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GAIA_BLOOM)
combat:setArea(createCombatArea(AREA_CROSS5X5))

local poison = Condition(CONDITION_POISON)
poison:setParameter(CONDITION_PARAM_DELAYED, true)
poison:addDamage(4, 1500, -95)
combat:setCondition(poison)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.8) + 90
	local max = (level / 5) + (maglevel * 11.6) + 145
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
		local hMin = math.floor((player:getLevel() / 5) + (player:getMagicLevel() * 5.2) + 150)
		local hMax = math.floor((player:getLevel() / 5) + (player:getMagicLevel() * 7.2) + 220)
		local party = player:getParty()
		for _, ally in ipairs(specs) do
			if ally and ally:isPlayer() and (ally == player or (party and ally:getParty() == party)) then
				doTargetCombatHealth(0, ally, COMBAT_HEALING, hMin, hMax, CONST_ME_MAGIC_GREEN)
			end
		end
	end
	return true
end
