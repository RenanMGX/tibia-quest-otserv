local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYAREA)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 518)
attrs:setParameter(CONDITION_PARAM_TICKS, 8000)
attrs:setParameter(CONDITION_PARAM_SKILL_SHIELDPERCENT, 130)
attrs:setParameter(CONDITION_PARAM_STAT_MAXHITPOINTS, 750)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650028, os.time() + 8)
	end
	return combat:execute(creature, var)
end
