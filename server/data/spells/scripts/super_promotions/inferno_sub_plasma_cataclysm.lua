dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SOLAR_FLARE or CONST_ME_FIREAREA)
combat:setArea(createCombatArea(AREA_CROSS6X6))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 5.5) + 65
	local max = (level / 5) + (maglevel * 10.8) + 125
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
			local gain = (player:getStorageValue(650021) >= os.time()) and 2 or 1
			SuperPromotions.addClassResource(player, "heat", gain, 5, 14000, "Calor Arcano", "charge")
		end
	end
	return ok
end
