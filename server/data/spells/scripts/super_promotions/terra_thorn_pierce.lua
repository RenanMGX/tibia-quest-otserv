local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_EARTHDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_CARNIPHILA)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SMALLEARTH)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 4.8) + 50
	local max = (level / 5) + (maglevel * 6.9) + 80
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		local ml = player:getMagicLevel()
		local pDmg = math.max(55, math.floor(40 + (ml * 0.42)))
		if target:isPlayer() then
			pDmg = math.max(20, math.floor(pDmg * 0.5))
		end
		local poison = Condition(CONDITION_POISON)
		poison:setParameter(CONDITION_PARAM_DELAYED, true)
		poison:setParameter(CONDITION_PARAM_OWNER, player:getId())
		poison:addDamage(4, 1500, -pDmg)
		target:addCondition(poison)
		if SuperPromotions and SuperPromotions.activeMarks then
			SuperPromotions.activeMarks[target:getId()] = { kind = "spores", pct = 8, untilTs = os.time() + 6 }
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local ok = combat:execute(creature, var)
	local player = creature:getPlayer()
	if ok and player then
		local heal = math.min(220, math.floor(75 + (player:getMagicLevel() * 0.75)))
		doTargetCombatHealth(0, player, COMBAT_HEALING, heal, math.floor(heal * 1.15), CONST_ME_MAGIC_GREEN)
	end
	return ok
end
