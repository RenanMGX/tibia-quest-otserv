local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_BLUE)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 515)
attrs:setParameter(CONDITION_PARAM_TICKS, 8000)
attrs:setParameter(CONDITION_PARAM_SKILL_DISTANCEPERCENT, 115)
attrs:setParameter(CONDITION_PARAM_SKILL_SHIELDPERCENT, 125)
attrs:setParameter(CONDITION_PARAM_STAT_MAXHITPOINTS, 600)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

local heavyStep = Condition(CONDITION_PARALYZE)
heavyStep:setParameter(CONDITION_PARAM_SUBID, 515)
heavyStep:setParameter(CONDITION_PARAM_TICKS, 8000)
heavyStep:setFormula(-0.10, 0, -0.10, 0)
combat:setCondition(heavyStep)

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650026, os.time() + 8)
	end
	return combat:execute(creature, var)
end
