local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_BLUE)
combat:setParameter(COMBAT_PARAM_DISPEL, CONDITION_PARALYZE)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 15.5) + 115
	local max = (level / 5) + (maglevel * 20.5) + 165
	return min, max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:removeCondition(CONDITION_BLEEDING)
		player:addMana(100)
		player:setStorageValue(650012, os.time() + 4)
		player:getPosition():sendMagicEffect(CONST_ME_IRON_AEGIS)
		if SuperPromotions then
			if SuperPromotions.grantBarrier then
				SuperPromotions.grantBarrier(player, math.floor(player:getMaxHealth() * 0.06), 4500)
			end
			if SuperPromotions.addClassResource then
				SuperPromotions.addClassResource(player, "bastion", 1, 3, 14000, "Carga de Bastiao", "charge")
			end
		end
	end
	return combat:execute(creature, var)
end
