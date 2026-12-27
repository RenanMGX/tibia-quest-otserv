local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SPIRIT_MEND or 232)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, 0)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaValues(player, level, maglevel)
	local mods = MonkSystem.getVirtueModifiers(player)
	local min = ((level / 4.5) + (maglevel * 4.4) + 75) * mods.healMult
	local max = ((level / 4.0) + (maglevel * 5.6) + 115) * mods.healMult
	return min, max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, variant)
	return combat:execute(creature, variant)
end
