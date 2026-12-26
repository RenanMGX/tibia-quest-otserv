dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_VOID_SLICE or CONST_ME_MORTAREA)
combat:setArea(createCombatArea(AREA_SQUAREWAVE5, AREADIAGONAL_SQUAREWAVE5))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 4.5) + 22
	local max = (level / 5) + (maglevel * 7.7) + 48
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
			SuperPromotions.addClassResource(player, "entropy", 1, 4, 15000, "Entropia Abissal", "charge")
		end
	end
	return ok
end
