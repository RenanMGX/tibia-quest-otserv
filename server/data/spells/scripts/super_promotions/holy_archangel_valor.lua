local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYAREA)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 514)
attrs:setParameter(CONDITION_PARAM_TICKS, 10000)
attrs:setParameter(CONDITION_PARAM_SKILL_DISTANCEPERCENT, 120)
attrs:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_CHANCE, 12)
attrs:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_DAMAGE, 18)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650025, os.time() + 10)
	end
	return combat:execute(creature, var)
end
