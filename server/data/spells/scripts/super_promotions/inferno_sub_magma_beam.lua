local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SOLAR_FLARE or CONST_ME_FIREAREA)
combat:setArea(createCombatArea(AREA_BEAM7, AREADIAGONAL_BEAM7))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 4.2) + 26
	local max = (level / 5) + (maglevel * 7.0) + 46
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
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
