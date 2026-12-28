local bloomRegen = Condition(CONDITION_REGENERATION)
bloomRegen:setParameter(CONDITION_PARAM_SUBID, 600)
bloomRegen:setParameter(CONDITION_PARAM_TICKS, 10000)
bloomRegen:setParameter(CONDITION_PARAM_HEALTHGAIN, 95)
bloomRegen:setParameter(CONDITION_PARAM_HEALTHTICKS, 1000)
bloomRegen:setParameter(CONDITION_PARAM_MANAGAIN, 65)
bloomRegen:setParameter(CONDITION_PARAM_MANATICKS, 1000)

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	player:removeCondition(CONDITION_PARALYZE)
	player:addCondition(bloomRegen)
	MonkSystem.addHarmony(player, 5, true)
	MonkSystem.activateSerenity(player, 10)
	if SuperPromotions then
		player:setStorageValue(SuperPromotions.config.storages.jadeSerenityBloomUntil, os.time() + 10)
		SuperPromotions.addClassResource(player, "jade_seal", 4, 4, 15000, "Selo de Jade", "def")
		SuperPromotions.sendClassBuffHud(player, { k = "cls:jade_bloom", name = "Flor da Serenidade", info = "+Regen & 4 Selos", dur = 10000, cat = "def" })
	end
	player:getPosition():sendMagicEffect(CONST_ME_SERENITY_BLOOM or 245)
	return true
end
