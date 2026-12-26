local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_IRON_AEGIS)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 501)
attrs:setParameter(CONDITION_PARAM_TICKS, 9000)
attrs:setParameter(CONDITION_PARAM_SKILL_DISTANCEPERCENT, 112)
attrs:setParameter(CONDITION_PARAM_SKILL_SHIELDPERCENT, 128)
attrs:setParameter(CONDITION_PARAM_STAT_MAXHITPOINTS, 600)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

local heavyStep = Condition(CONDITION_PARALYZE)
heavyStep:setParameter(CONDITION_PARAM_SUBID, 501)
heavyStep:setParameter(CONDITION_PARAM_TICKS, 9000)
heavyStep:setFormula(-0.08, 0, -0.08, 0)
combat:setCondition(heavyStep)

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650026, os.time() + 9)
		if SuperPromotions then
			if SuperPromotions.grantBarrier then
				SuperPromotions.grantBarrier(player, math.floor(player:getMaxHealth() * 0.09), 5500)
			end
			if SuperPromotions.addClassResource then
				SuperPromotions.addClassResource(player, "bastion", 1, 4, 15000, "Carga de Bastião", "charge")
			end
			if SuperPromotions.sendClassBuffHud then
				SuperPromotions.sendClassBuffHud(player)
			end
		end
	end
	return true
end
