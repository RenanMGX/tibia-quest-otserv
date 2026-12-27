local bambooBuff = Condition(CONDITION_ATTRIBUTES)
bambooBuff:setParameter(CONDITION_PARAM_SUBID, 599)
bambooBuff:setParameter(CONDITION_PARAM_TICKS, 10000)
bambooBuff:setParameter(CONDITION_PARAM_SKILL_SHIELDPERCENT, 118)
bambooBuff:setParameter(CONDITION_PARAM_SKILL_FISTPERCENT, 108)

local tauntCombat = Combat()
tauntCombat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_IRON_BAMBOO_SHIELD or 244)
tauntCombat:setArea(createCombatArea(AREA_SQUARE1X1))
function onTargetCreature(creature, target)
	return doChallengeCreature(creature, target)
end
tauntCombat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	player:addCondition(bambooBuff)
	if SuperPromotions and SuperPromotions.grantBarrier then
		local seals = SuperPromotions.consumeClassResource(player, "jade_seal")
		local pct = 0.12 + math.min(0.03, seals * 0.008)
		local amt = math.min(SuperPromotions.CAPS.barrierHardCap, math.max(240, math.floor(player:getMaxHealth() * pct)))
		SuperPromotions.grantBarrier(player, amt, 10000)
		player:setStorageValue(SuperPromotions.config.storages.jadeBambooUntil, os.time() + 10)
		SuperPromotions.sendClassBuffHud(player, { k = "cls:jade_bamboo", name = "Escudo de Bambu", info = amt .. " HP Barreira", dur = 10000, cat = "def" })
	end
	tauntCombat:execute(player, Variant(player:getPosition()))
	return true
end
