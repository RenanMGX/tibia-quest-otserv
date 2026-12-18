local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_VOID_SINGULARITY)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 501)
attrs:setParameter(CONDITION_PARAM_TICKS, 10000)
attrs:setParameter(CONDITION_PARAM_SKILL_MANA_LEECH_CHANCE, 100)
attrs:setParameter(CONDITION_PARAM_SKILL_MANA_LEECH_AMOUNT, 7)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

local haste = Condition(CONDITION_HASTE)
haste:setParameter(CONDITION_PARAM_SUBID, 501)
haste:setParameter(CONDITION_PARAM_TICKS, 30000)
haste:setParameter(CONDITION_PARAM_SPEED, 70)
combat:setCondition(haste)

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650011, os.time() + 10)
		if SuperPromotions and SuperPromotions.grantBarrier then
			local barrierAmt = math.floor(player:getMaxMana() * 0.06)
			SuperPromotions.grantBarrier(player, barrierAmt, 5000)
		end
	end
	return combat:execute(creature, var)
end
