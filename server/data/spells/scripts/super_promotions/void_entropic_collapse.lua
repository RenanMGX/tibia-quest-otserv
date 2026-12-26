local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_VOID_SLICE or CONST_ME_MORTAREA)
combat:setArea(createCombatArea(AREA_BEAM7))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 6.4) + 70
	local max = (level / 5) + (maglevel * 9.6) + 115
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and SuperPromotions and SuperPromotions.activeMarks then
		local tid = target:getId()
		local m = SuperPromotions.activeMarks[tid]
		if m and m.kind == "entropy" and m.untilTs >= os.time() then
			SuperPromotions.activeMarks[tid] = nil
			local burst = math.floor((player:getMagicLevel() * 2.5) + 45)
			if SuperPromotions.safeSecondaryCombat then
				SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_DEATHDAMAGE, burst, math.floor(burst * 1.15), CONST_ME_VOID_SINGULARITY, true)
			end
			local mpGain = player:hasCondition(CONDITION_MANASHIELD) and 105 or 65
			player:addMana(mpGain)
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local ok = combat:execute(creature, var)
	local player = creature:getPlayer()
	if ok and player and SuperPromotions and SuperPromotions.addClassResource then
		SuperPromotions.addClassResource(player, "entropy", 1, 4, 15000, "Entropia Abissal", "charge")
	end
	return ok
end
