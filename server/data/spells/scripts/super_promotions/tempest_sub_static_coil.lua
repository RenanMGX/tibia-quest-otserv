dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_STORM_VORTEX or CONST_ME_BIGCLOUDS)
combat:setArea(createCombatArea(AREA_CROSS5X5))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.4) + 50
	local max = (level / 5) + (maglevel * 11.6) + 85
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	local ok = combat:execute(creature, var)
	local player = creature:getPlayer()
	if ok and player then
		if SuperPromotions and SuperPromotions.addClassResource then
			SuperPromotions.addClassResource(player, "volt", 1, 5, 16000, "Carga Voltaica", "charge")
		end
	end
	return ok
end
