local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, (CONST_ME_FROST_MIRROR or 214))
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)
combat:setParameter(COMBAT_PARAM_DISPEL, CONDITION_FIRE)

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if not player then
		return false
	end
	player:setStorageValue(650029, os.time() + 5)
	if SuperPromotions and SuperPromotions.sendClassBuffHud then
		SuperPromotions.sendClassBuffHud(player, {
			k = "cls:frost_mirror",
			name = "Espelho Permafrost",
			info = "-25% Próx. Golpe",
			dur = 5000,
			cat = "def"
		})
	end
	return combat:execute(creature, var)
end
