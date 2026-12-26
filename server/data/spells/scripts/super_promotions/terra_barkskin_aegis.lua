local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GAIA_BLOOM)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 501)
attrs:setParameter(CONDITION_PARAM_TICKS, 12000)
attrs:setParameter(CONDITION_PARAM_STAT_MAGICPOINTS, 6)
attrs:setParameter(CONDITION_PARAM_STAT_MAXHITPOINTS, 420)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

local regen = Condition(CONDITION_REGENERATION)
regen:setParameter(CONDITION_PARAM_SUBID, 501)
regen:setParameter(CONDITION_PARAM_TICKS, 12000)
regen:setParameter(CONDITION_PARAM_HEALTHGAIN, 55)
regen:setParameter(CONDITION_PARAM_HEALTHTICKS, 1000)
regen:setParameter(CONDITION_PARAM_MANAGAIN, 30)
regen:setParameter(CONDITION_PARAM_MANATICKS, 1000)
regen:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(regen)

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650023, os.time() + 12)
		if SuperPromotions and SuperPromotions.grantBarrier then
			local barrierAmt = math.min(700, math.floor(player:getMaxHealth() * 0.09))
			SuperPromotions.grantBarrier(player, barrierAmt, 5000)
		end
		if SuperPromotions and SuperPromotions.sendClassBuffHud then
			SuperPromotions.sendClassBuffHud(player, {
				k = "cls:barkskin",
				name = "Égide de Casca",
				info = "+6 ML / +15% Cura",
				dur = 12000,
				cat = "stance"
			})
		end
	end
	return combat:execute(creature, var)
end
