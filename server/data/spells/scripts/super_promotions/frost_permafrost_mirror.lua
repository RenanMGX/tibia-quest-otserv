local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, (CONST_ME_FROST_MIRROR or 214))
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)
combat:setParameter(COMBAT_PARAM_DISPEL, CONDITION_FIRE)

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if not player then
		return false
	end
	if not combat:execute(creature, var) then
		return false
	end
	local st = SuperPromotions and SuperPromotions.config and SuperPromotions.config.storages
	player:setStorageValue((st and st.frostMirrorUntil) or 650029, os.time() + 7)
	player:setStorageValue((st and st.frostMirrorCharges) or 650032, 2)
	if SuperPromotions and SuperPromotions.grantBarrier then
		SuperPromotions.grantBarrier(player, math.min(520, math.max(140, math.floor(player:getMaxHealth() * 0.08))), 5500)
	end
	if SuperPromotions and SuperPromotions.sendClassBuffHud then
		SuperPromotions.sendClassBuffHud(player, {
			k = "cls:frost_mirror",
			name = "Espelho Permafrost",
			info = "2/2 Cargas (-22%/-15%)",
			dur = 7000,
			stacks = 2,
			maxStacks = 2,
			cat = "def"
		})
	end
	return true
end
