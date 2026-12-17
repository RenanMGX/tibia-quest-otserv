local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_IRON_AEGIS)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 501)
attrs:setParameter(CONDITION_PARAM_TICKS, 8000)
attrs:setParameter(CONDITION_PARAM_SKILL_DISTANCEPERCENT, 112)
attrs:setParameter(CONDITION_PARAM_SKILL_SHIELDPERCENT, 125)
attrs:setParameter(CONDITION_PARAM_STAT_MAXHITPOINTS, 500)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

local heavyStep = Condition(CONDITION_PARALYZE)
heavyStep:setParameter(CONDITION_PARAM_SUBID, 501)
heavyStep:setParameter(CONDITION_PARAM_TICKS, 8000)
heavyStep:setFormula(-0.12, 0, -0.12, 0)
combat:setCondition(heavyStep)

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650026, os.time() + 8)
		if SuperPromotions and SuperPromotions.grantBarrier then
			SuperPromotions.grantBarrier(player, math.floor(player:getMaxHealth() * 0.08), 5000)
		end
	end
	return combat:execute(creature, var)
end
