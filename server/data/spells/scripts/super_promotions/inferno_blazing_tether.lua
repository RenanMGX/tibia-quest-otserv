local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, (CONST_ME_BLAZING_TETHER or 212))
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, (CONST_ANI_BLAZING_CHAIN or 63))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 5.6) + 55
	local max = (level / 5) + (maglevel * 8.0) + 90
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and SuperPromotions and SuperPromotions.activeMarks then
		SuperPromotions.activeMarks[target:getId()] = {
			kind = "scald",
			pct = 10,
			untilTs = os.time() + 6
		}
		local ml = player:getMagicLevel()
		local burnDmg = math.max(85, math.floor(65 + (ml * 0.45)))
		if target:isPlayer() then
			burnDmg = math.max(25, math.floor(burnDmg * 0.5))
		end
		local burn = Condition(CONDITION_FIRE)
		burn:setParameter(CONDITION_PARAM_DELAYED, true)
		burn:setParameter(CONDITION_PARAM_OWNER, player:getId())
		burn:addDamage(5, 1200, -burnDmg)
		target:addCondition(burn)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local ok = combat:execute(creature, var)
	local player = creature:getPlayer()
	if ok and player and SuperPromotions and SuperPromotions.addClassResource then
		local gain = (player:getStorageValue(650021) >= os.time()) and 2 or 1
		SuperPromotions.addClassResource(player, "heat", gain, 5, 14000, "Calor Arcano", "charge")
	end
	return ok
end
