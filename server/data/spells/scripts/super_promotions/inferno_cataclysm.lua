local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_FIREAREA)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

local burn = Condition(CONDITION_FIRE)
burn:setParameter(CONDITION_PARAM_DELAYED, true)
burn:addDamage(4, 1500, -85)
combat:setCondition(burn)

function onGetFormulaValues(player, level, maglevel)
	local heat = (SuperPromotions and SuperPromotions.getClassResource)
		and SuperPromotions.getClassResource(player, "heat") or 0
	local mult = 1 + (math.min(5, heat) * 0.05)
	local min = ((level / 5) + (maglevel * 6.6) + 65) * mult
	local max = ((level / 5) + (maglevel * 9.6) + 105) * mult
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	local ok = combat:execute(creature, var)
	local player = creature:getPlayer()
	if ok and player and SuperPromotions and SuperPromotions.addClassResource then
		local gain = (player:getStorageValue(650021) >= os.time()) and 2 or 1
		SuperPromotions.addClassResource(player, "heat", gain, 5, 14000, "Calor Arcano", "charge")
	end
	return ok
end
