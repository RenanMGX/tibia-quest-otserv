local DISPEL_TYPES = {
	CONDITION_PARALYZE, CONDITION_BLEEDING, CONDITION_POISON
}

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_BLUE)
combat:setParameter(COMBAT_PARAM_DISPEL, CONDITION_PARALYZE)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 15.5) + 125
	local max = (level / 5) + (maglevel * 20.5) + 180
	return min, max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if not combat:execute(creature, var) then
		return false
	end
	if player then
		for i = 1, #DISPEL_TYPES do
			player:removeCondition(DISPEL_TYPES[i])
		end
		player:addMana(100)
		player:setStorageValue(650012, os.time() + 4)
		player:getPosition():sendMagicEffect(CONST_ME_IRON_AEGIS)
		if SuperPromotions then
			if SuperPromotions.grantBarrier then
				SuperPromotions.grantBarrier(player, math.floor(player:getMaxHealth() * 0.06), 4500)
			end
			if SuperPromotions.addClassResource then
				SuperPromotions.addClassResource(player, "bastion", 1, 4, 15000, "Carga de Bastião", "charge")
			end
		end
	end
	return true
end
