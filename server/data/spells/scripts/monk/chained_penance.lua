local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_WHITE_ENERGY_SPARK or 230)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetFormulaValues(player, skill, attack, factor)
	return MonkSystem.calcFistFormula(player, skill, attack, 0.084, 0.108, 22, 36, { levelDiv = 4.8, mlCoeff = 1.8 })
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	local ok = combat:execute(creature, variant)
	if ok and player then
		MonkSystem.addHarmony(player, 1)
	end
	return ok
end
