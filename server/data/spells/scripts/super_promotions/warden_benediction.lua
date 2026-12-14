local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_BLUE)
combat:setParameter(COMBAT_PARAM_DISPEL, CONDITION_PARALYZE)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 16.5) + 120
	local max = (level / 5) + (maglevel * 22.0) + 170
	return min, max
end

combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:removeCondition(CONDITION_BLEEDING)
		player:addMana(120)
		player:setStorageValue(650012, os.time() + 5)
		player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
	end
	return combat:execute(creature, var)
end
