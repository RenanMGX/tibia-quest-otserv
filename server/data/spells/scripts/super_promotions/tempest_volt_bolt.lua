local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_VOLT_BOLT or CONST_ANI_ENERGY)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 4.9) + 50
	local max = (level / 5) + (maglevel * 7.1) + 82
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		if SuperPromotions and SuperPromotions.activeMarks then
			SuperPromotions.activeMarks[target:getId()] = {
				kind = "volt",
				pct = 8,
				untilTs = os.time() + 6
			}
		end
		if SuperPromotions and SuperPromotions.triggerVoltChain then
			local jumpDmg = math.floor((player:getMagicLevel() * 2.4) + 50)
			SuperPromotions.triggerVoltChain(player, target, jumpDmg)
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local ok = combat:execute(creature, var)
	local player = creature:getPlayer()
	if ok and player and SuperPromotions and SuperPromotions.addClassResource then
		SuperPromotions.addClassResource(player, "volt", 1, 5, 16000, "Carga Voltaica", "charge")
	end
	return ok
end
