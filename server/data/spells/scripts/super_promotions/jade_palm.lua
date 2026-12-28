local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_EARTHDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_JADE_PALM or 241)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_JADE_CHI or 69)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)

function onGetFormulaValues(player, skill, attack, factor)
	return MonkSystem.calcFistFormula(player, skill, attack, 0.132, 0.168, 38, 60, { levelDiv = 4.0, mlCoeff = 2.3 })
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		MonkSystem.addHarmony(player, 1)
		if SuperPromotions then
			SuperPromotions.addClassResource(player, "jade_seal", 1, 4, 15000, "Selo de Jade", "def")
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, variant)
	return combat:execute(creature, variant)
end
