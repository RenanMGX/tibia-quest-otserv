local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_STORM_PALM or 235)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_STORM_CHI or 68)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)

function onGetFormulaValues(player, skill, attack, factor)
	return MonkSystem.calcFistFormula(player, skill, attack, 0.145, 0.185, 42, 68, { levelDiv = 3.8, mlCoeff = 2.4 })
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		MonkSystem.addHarmony(player, 1)
		local charges = SuperPromotions and SuperPromotions.addClassResource(player, "storm_chi", 1, 5, 14000, "Carga da Tormenta", "charge") or 0
		if (charges >= 3 or player:getStorageValue(SuperPromotions.config.storages.stormOverchargeUntil) > os.time()) and SuperPromotions and SuperPromotions.triggerVoltChain then
			local jumpDmg = math.floor((player:getEffectiveSkillLevel(SKILL_FIST) * 2.2) + (player:getMagicLevel() * 1.8) + 60)
			SuperPromotions.triggerVoltChain(player, target, jumpDmg)
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, variant)
	return combat:execute(creature, variant)
end
