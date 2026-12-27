local overcharge = Condition(CONDITION_ATTRIBUTES)
overcharge:setParameter(CONDITION_PARAM_SUBID, 597)
overcharge:setParameter(CONDITION_PARAM_TICKS, 10000)
overcharge:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_CHANCE, 8)
overcharge:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_DAMAGE, 14)

local surgeHaste = Condition(CONDITION_HASTE)
surgeHaste:setParameter(CONDITION_PARAM_SUBID, 598)
surgeHaste:setParameter(CONDITION_PARAM_TICKS, 10000)
surgeHaste:setParameter(CONDITION_PARAM_SPEED, 65)

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	player:addCondition(overcharge)
	player:addCondition(surgeHaste)
	MonkSystem.addHarmony(player, 5, true)
	MonkSystem.activateSerenity(player, 10)
	if SuperPromotions then
		player:setStorageValue(SuperPromotions.config.storages.stormOverchargeUntil, os.time() + 10)
		SuperPromotions.addClassResource(player, "storm_chi", 5, 5, 14000, "Carga da Tormenta", "charge")
		SuperPromotions.sendClassBuffHud(player, { k = "cls:storm_ascension", name = "Ascensão Voltaica", info = "5 Harmonia + Overcharge", dur = 10000, cat = "ult" })
	end
	player:getPosition():sendMagicEffect(CONST_ME_LIGHTNING_ASCENSION or 239)
	return true
end
