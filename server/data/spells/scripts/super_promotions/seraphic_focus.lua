local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 505)
attrs:setParameter(CONDITION_PARAM_TICKS, 10000)
attrs:setParameter(CONDITION_PARAM_SKILL_DISTANCEPERCENT, 118)
attrs:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_CHANCE, 10)
attrs:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_DAMAGE, 15)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

local haste = Condition(CONDITION_HASTE)
haste:setParameter(CONDITION_PARAM_SUBID, 505)
haste:setParameter(CONDITION_PARAM_TICKS, 10000)
haste:setParameter(CONDITION_PARAM_SPEED, 60)
combat:setCondition(haste)

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
