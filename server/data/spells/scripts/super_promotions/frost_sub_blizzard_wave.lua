dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_FROST_NOVA or CONST_ME_ICEAREA)
combat:setArea(createCombatArea(AREA_SQUAREWAVE5, AREADIAGONAL_SQUAREWAVE5))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 3.6) + 14
	local max = (level / 5) + (maglevel * 7.0) + 34
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		if SuperPromotions and SuperPromotions.addCrystalStack then
			SuperPromotions.addCrystalStack(player, target, 1, 6)
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	return combat:execute(creature, var)
end
