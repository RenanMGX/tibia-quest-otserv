local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_FIREATTACK)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local condition = Condition(CONDITION_ATTRIBUTES)
condition:setParameter(CONDITION_PARAM_SUBID, 501)
condition:setParameter(CONDITION_PARAM_TICKS, 12000)
condition:setParameter(CONDITION_PARAM_STAT_MAGICPOINTS, 12)
condition:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_CHANCE, 10)
condition:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_DAMAGE, 15)
condition:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(condition)

function onCastSpell(creature, var)
	local pos = creature:getPosition()
	pos:sendMagicEffect(CONST_ME_HITBYFIRE)
	return combat:execute(creature, var)
end
