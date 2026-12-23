function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.COMMUNITY_MANAGER) then
		return true
	end

	local cleanParam = string.trim(param or "")
	local maxLv = nil
	if cleanParam ~= "" then
		maxLv = tonumber(cleanParam)
		if not maxLv or maxLv < 1 then
			player:sendCancelMessage("Uso: /masskick [nivel_maximo]")
			return false
		end
		maxLv = math.floor(maxLv)
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local kicked = 0
	for _, target in ipairs(Game.getPlayers()) do
		if target ~= player and StaffRoles.getRole(target) < StaffRoles.TUTOR then
			if not maxLv or target:getLevel() <= maxLv then
				target:remove()
				kicked = kicked + 1
			end
		end
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[MassKick] %d jogador(es) comum(ns) desconectado(s).", kicked))
	return false
end