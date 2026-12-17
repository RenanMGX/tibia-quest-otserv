local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_IRON_AEGIS)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 501)
attrs:setParameter(CONDITION_PARAM_TICKS, 8000)
attrs:setParameter(CONDITION_PARAM_SKILL_SHIELDPERCENT, 130)
attrs:setParameter(CONDITION_PARAM_STAT_MAXHITPOINTS, 650)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650028, os.time() + 8)
		if SuperPromotions and SuperPromotions.pulseTemplarAura then
			SuperPromotions.pulseTemplarAura(player, 3, 5, 160)
		end
	end
	return combat:execute(creature, var)
end
