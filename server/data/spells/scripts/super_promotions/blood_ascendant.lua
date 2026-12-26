local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_CRIMSON_REND)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 501)
attrs:setParameter(CONDITION_PARAM_TICKS, 9000)
attrs:setParameter(CONDITION_PARAM_SKILL_MELEEPERCENT, 126)
attrs:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_CHANCE, 8)
attrs:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_DAMAGE, 12)
attrs:setParameter(CONDITION_PARAM_SKILL_LIFE_LEECH_CHANCE, 100)
attrs:setParameter(CONDITION_PARAM_SKILL_LIFE_LEECH_AMOUNT, 5)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650027, os.time() + 9)
		if SuperPromotions and SuperPromotions.sendClassBuffHud then
			SuperPromotions.sendClassBuffHud(player)
		end
	end
	return true
end
