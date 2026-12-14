local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_FIREAREA)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 510)
attrs:setParameter(CONDITION_PARAM_TICKS, 10000)
attrs:setParameter(CONDITION_PARAM_STAT_MAGICPOINTS, 10)
attrs:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_CHANCE, 8)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650021, os.time() + 10)
		local burstHeal = math.floor(220 + (player:getLevel() * 0.45))
		player:addHealth(burstHeal)
	end
	return combat:execute(creature, var)
end
