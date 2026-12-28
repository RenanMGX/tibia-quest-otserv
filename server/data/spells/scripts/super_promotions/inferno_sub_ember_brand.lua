local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SOLAR_FLARE or CONST_ME_HITBYFIRE)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SOLAR_LANCE)

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		local dmg = target:isPlayer() and -22 or -45
		local cond = Condition(CONDITION_FIRE)
		cond:setParameter(CONDITION_PARAM_DELAYED, true)
		cond:setParameter(CONDITION_PARAM_OWNER, player:getId())
		cond:addDamage(20, 2500, dmg)
		target:addCondition(cond)
		if SuperPromotions and SuperPromotions.activeMarks then
			SuperPromotions.activeMarks[target:getId()] = { kind = "scald", pct = 8, untilTs = os.time() + 5 }
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
