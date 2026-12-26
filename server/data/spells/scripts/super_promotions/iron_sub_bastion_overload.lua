local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_BASTION_WAVE or CONST_ME_IRON_AEGIS)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local skill = Condition(CONDITION_ATTRIBUTES)
skill:setParameter(CONDITION_PARAM_SUBID, 6)
skill:setParameter(CONDITION_PARAM_TICKS, 10000)
skill:setParameter(CONDITION_PARAM_SKILL_DISTANCEPERCENT, 125)
skill:setParameter(CONDITION_PARAM_SKILL_SHIELDPERCENT, 120)
skill:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(skill)

local speed = Condition(CONDITION_PARALYZE)
speed:setParameter(CONDITION_PARAM_SUBID, 6)
speed:setParameter(CONDITION_PARAM_TICKS, 10000)
speed:setFormula(-0.08, 0, -0.08, 0)
combat:setCondition(speed)

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player and SuperPromotions then
		if SuperPromotions.grantBarrier then
			SuperPromotions.grantBarrier(player, math.min(420, math.max(120, math.floor(player:getMaxHealth() * 0.05))), 4500)
		end
		if SuperPromotions.addClassResource then
			SuperPromotions.addClassResource(player, "bastion", 1, 4, 15000, "Carga de Bastião", "charge")
		end
	end
	return true
end
