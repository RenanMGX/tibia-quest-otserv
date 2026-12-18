function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.COMMUNITY_MANAGER) then
		return true
	end

	if param and param ~= "" then
		local p = param:split(",")
		if p[1] == "close" then
			if p[2] and tonumber(p[2]:trim()) then
				local repId = tonumber(p[2]:trim())
				db.asyncQuery("UPDATE `support` SET `status` = " .. db.escapeString("INVALIDO") .. " WHERE `id` = " .. repId)
				player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[REPORT] Report {" .. repId .. "} fechado.")
			end
		elseif p[1] == "pay" and p[2] and tonumber(p[2]:trim()) then
			local repId = tonumber(p[2]:trim())
			local resultId = db.storeQuery("SELECT * FROM `support` WHERE `id` = " .. repId)
			if resultId ~= false then
				local name = result.getDataString(resultId, "name")
				result.free(resultId)
				local playerTarget = Player(name)
				if not playerTarget then
					player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[REPORT] Erro: jogador não está online.")
					return false
				end

				db.asyncQuery("UPDATE `support` SET `status` = " .. db.escapeString("RESOLVIDO") .. " WHERE `id` = " .. repId)
				db.asyncQuery("UPDATE `accounts` SET `coins` = `coins` + 1 WHERE `id` = " .. playerTarget:getAccountId())
				player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[REPORT] Report {" .. repId .. " - " .. name .. "} recompensado.")
			end
		end
	end
	return false
end
