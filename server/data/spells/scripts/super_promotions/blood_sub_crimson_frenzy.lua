local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_CRIMSON_REND)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local skill = Condition(CONDITION_ATTRIBUTES)
skill:setParameter(CONDITION_PARAM_SUBID, 5)
skill:setParameter(CONDITION_PARAM_TICKS, 10000)
skill:setParameter(CONDITION_PARAM_SKILL_MELEEPERCENT, 120)
skill:setParameter(CONDITION_PARAM_SKILL_SHIELDPERCENT, 105)
skill:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_CHANCE, 6)
skill:setParameter(CONDITION_PARAM_SKILL_LIFE_LEECH_CHANCE, 100)
skill:setParameter(CONDITION_PARAM_SKILL_LIFE_LEECH_AMOUNT, 4)
skill:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(skill)

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player and SuperPromotions and SuperPromotions.grantBarrier then
		SuperPromotions.grantBarrier(player, 240, 4500)
	end
	return true
end
