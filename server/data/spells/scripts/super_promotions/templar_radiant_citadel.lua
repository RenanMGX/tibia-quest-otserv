local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_IRON_AEGIS)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 501)
attrs:setParameter(CONDITION_PARAM_TICKS, 9000)
attrs:setParameter(CONDITION_PARAM_SKILL_SHIELDPERCENT, 130)
attrs:setParameter(CONDITION_PARAM_STAT_MAXHITPOINTS, 650)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650028, os.time() + 9)
		if SuperPromotions then
			if SuperPromotions.pulseTemplarAura then
				SuperPromotions.pulseTemplarAura(player, 3, 5, 175)
			end
			if SuperPromotions.addClassResource then
				SuperPromotions.addClassResource(player, "fervor", 1, 5, 16000, "Fervor Templário", "holy")
			end
			if SuperPromotions.sendClassBuffHud then
				SuperPromotions.sendClassBuffHud(player)
			end
		end
	end
	return true
end
