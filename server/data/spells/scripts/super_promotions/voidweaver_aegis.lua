local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_PURPLESMOKE)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 502)
attrs:setParameter(CONDITION_PARAM_TICKS, 12000)
attrs:setParameter(CONDITION_PARAM_SKILL_MANA_LEECH_CHANCE, 100)
attrs:setParameter(CONDITION_PARAM_SKILL_MANA_LEECH_AMOUNT, 8)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

local haste = Condition(CONDITION_HASTE)
haste:setParameter(CONDITION_PARAM_SUBID, 502)
haste:setParameter(CONDITION_PARAM_TICKS, 12000)
haste:setParameter(CONDITION_PARAM_SPEED, 70)
combat:setCondition(haste)

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650011, os.time() + 12)
	end
	return combat:execute(creature, var)
end
