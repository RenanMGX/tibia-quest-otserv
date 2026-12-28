local buff = Condition(CONDITION_ATTRIBUTES)
buff:setParameter(CONDITION_PARAM_SUBID, 596)
buff:setParameter(CONDITION_PARAM_TICKS, 10000)
buff:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_CHANCE, 6)
buff:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_DAMAGE, 12)
buff:setParameter(CONDITION_PARAM_SKILL_FISTPERCENT, 110)

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	player:addCondition(buff)
	if SuperPromotions and SuperPromotions.grantBarrier then
		local amt = math.min(SuperPromotions.CAPS.barrierHardCap, math.max(180, math.floor(player:getMaxHealth() * 0.10)))
		SuperPromotions.grantBarrier(player, amt, 10000)
		player:setStorageValue(SuperPromotions.config.storages.stormMantraUntil, os.time() + 10)
		SuperPromotions.sendClassBuffHud(player, { k = "cls:storm_mantra", name = "Mantra Voltaico", info = "+Crit & Barreira", dur = 10000, cat = "off" })
	end
	player:getPosition():sendMagicEffect(CONST_ME_VOLTAIC_MANTRA or 238)
	return true
end
