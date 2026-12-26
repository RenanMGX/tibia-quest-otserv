local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_FIREATTACK)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SOLAR_LANCE)
combat:setArea(createCombatArea({
	{1},
	{1},
	{1},
	{3}
}))

local burn = Condition(CONDITION_FIRE)
burn:setParameter(CONDITION_PARAM_DELAYED, true)
burn:addDamage(4, 1500, -95)
combat:setCondition(burn)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 4.8) + 45
	local max = (level / 5) + (maglevel * 6.8) + 75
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
