local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MORTAREA)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 511)
attrs:setParameter(CONDITION_PARAM_TICKS, 10000)
attrs:setParameter(CONDITION_PARAM_STAT_MAGICPOINTS, 12)
attrs:setParameter(CONDITION_PARAM_SKILL_MANA_LEECH_CHANCE, 100)
attrs:setParameter(CONDITION_PARAM_SKILL_MANA_LEECH_AMOUNT, 6)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650022, os.time() + 10)
		player:getPosition():sendMagicEffect(CONST_ME_PURPLEENERGY)
	end
	return combat:execute(creature, var)
end
