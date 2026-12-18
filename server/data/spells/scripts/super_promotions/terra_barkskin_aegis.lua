local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GAIA_BLOOM)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 501)
attrs:setParameter(CONDITION_PARAM_TICKS, 10000)
attrs:setParameter(CONDITION_PARAM_STAT_MAGICPOINTS, 7)
attrs:setParameter(CONDITION_PARAM_STAT_MAXHITPOINTS, 450)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

local regen = Condition(CONDITION_REGENERATION)
regen:setParameter(CONDITION_PARAM_SUBID, 501)
regen:setParameter(CONDITION_PARAM_TICKS, 10000)
regen:setParameter(CONDITION_PARAM_HEALTHGAIN, 55)
regen:setParameter(CONDITION_PARAM_HEALTHTICKS, 1000)
regen:setParameter(CONDITION_PARAM_MANAGAIN, 30)
regen:setParameter(CONDITION_PARAM_MANATICKS, 1000)
regen:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(regen)

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650023, os.time() + 10)
		if SuperPromotions and SuperPromotions.grantBarrier then
			SuperPromotions.grantBarrier(player, math.floor(player:getMaxHealth() * 0.08), 5000)
		end
	end
	return combat:execute(creature, var)
end
