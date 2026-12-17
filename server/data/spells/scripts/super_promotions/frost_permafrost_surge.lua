local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_CRYSTAL_SHATTER)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)
combat:setParameter(COMBAT_PARAM_DISPEL, CONDITION_FIRE)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 501)
attrs:setParameter(CONDITION_PARAM_TICKS, 10000)
attrs:setParameter(CONDITION_PARAM_STAT_MAGICPOINTS, 8)
attrs:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_CHANCE, 6)
attrs:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_DAMAGE, 10)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

local haste = Condition(CONDITION_HASTE)
haste:setParameter(CONDITION_PARAM_SUBID, 501)
haste:setParameter(CONDITION_PARAM_TICKS, 10000)
haste:setParameter(CONDITION_PARAM_SPEED, 85)
combat:setCondition(haste)

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:removeCondition(CONDITION_PARALYZE)
		player:setStorageValue(650024, os.time() + 10)
	end
	return combat:execute(creature, var)
end
