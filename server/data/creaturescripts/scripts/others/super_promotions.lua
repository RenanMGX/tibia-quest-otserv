function onKill(player, target)
	if SuperPromotions then
		SuperPromotions.onKill(player, target)
	end
	return true
end

function onModalWindow(player, modalWindowId, buttonId, choiceId)
	if SuperPromotions then
		return SuperPromotions.onModalWindow(player, modalWindowId, buttonId, choiceId)
	end
	return false
end

function onLogin(player)
	if SuperPromotions then
		SuperPromotions.onLogin(player)
	end
	return true
end

function onLogout(player)
	if SuperPromotions then
		SuperPromotions.onLogout(player)
	end
	return true
end

function onDeath(player, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	if SuperPromotions and SuperPromotions.onDeath then
		SuperPromotions.onDeath(player)
	end
	return true
end

function onExtendedOpcode(player, opcode, buffer)
	if SuperPromotions and SuperPromotions.onExtendedOpcode then
		return SuperPromotions.onExtendedOpcode(player, opcode, buffer)
	end
	return true
end
