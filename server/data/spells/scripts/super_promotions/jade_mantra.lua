local tauntCombat = Combat()
tauntCombat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_IRON_BAMBOO_SHIELD or 244)
tauntCombat:setArea(createCombatArea(AREA_CIRCLE3X3))
function onTargetCreature(creature, target)
	return doChallengeCreature(creature, target)
end
tauntCombat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	tauntCombat:execute(player, Variant(player:getPosition()))
	local count = SuperPromotions and SuperPromotions.pulseTemplarAura and SuperPromotions.pulseTemplarAura(player, 3, 6, 180) or 0
	if SuperPromotions and SuperPromotions.grantBarrier then
		local selfAmt = math.min(SuperPromotions.CAPS.barrierHardCap, math.max(200, math.floor(player:getMaxHealth() * 0.08)))
		SuperPromotions.grantBarrier(player, selfAmt, 6000)
		SuperPromotions.sendClassBuffHud(player, { k = "cls:jade_mantra", name = "Mantra de Jade", info = count .. " Aliados", dur = 6000, cat = "def" })
	end
	return true
end
