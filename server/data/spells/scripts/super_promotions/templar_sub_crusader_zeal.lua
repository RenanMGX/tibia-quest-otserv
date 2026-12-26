local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_AEGIS_RETRIBUTION or CONST_ME_IRON_AEGIS)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local cond = Condition(CONDITION_ATTRIBUTES)
cond:setParameter(CONDITION_PARAM_SUBID, 6)
cond:setParameter(CONDITION_PARAM_TICKS, 10000)
cond:setParameter(CONDITION_PARAM_SKILL_MELEEPERCENT, 122)
cond:setParameter(CONDITION_PARAM_SKILL_SHIELDPERCENT, 118)
cond:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(cond)

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player and SuperPromotions then
		if SuperPromotions.grantBarrier then
			SuperPromotions.grantBarrier(player, math.min(350, math.max(120, math.floor(player:getMaxHealth() * 0.05))), 4500)
		end
		if SuperPromotions.addClassResource then
			SuperPromotions.addClassResource(player, "fervor", 1, 5, 16000, "Fervor Templário", "holy")
		end
	end
	return true
end
