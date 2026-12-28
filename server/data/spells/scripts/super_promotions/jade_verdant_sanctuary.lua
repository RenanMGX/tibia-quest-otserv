local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_VERDANT_SANCTUARY or 242)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, 0)
combat:setParameter(COMBAT_PARAM_DISPEL, CONDITION_POISON)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaValues(player, level, maglevel)
	local mods = MonkSystem.getVirtueModifiers(player)
	local min = ((level / 3.4) + (maglevel * 6.8) + 185) * mods.healMult
	local max = ((level / 3.0) + (maglevel * 8.4) + 255) * mods.healMult
	return min, max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	local ok = combat:execute(creature, variant)
	if ok and player then
		for _, cond in ipairs({CONDITION_FIRE, CONDITION_ENERGY, CONDITION_BLEEDING, CONDITION_CURSED, CONDITION_PARALYZE}) do
			player:removeCondition(cond)
		end
	end
	return ok
end
