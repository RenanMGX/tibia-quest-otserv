function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local now = os.time()
	local res = db.storeQuery("SELECT b.`account_id`, a.`name` AS `acc_name`, b.`reason`, b.`expires_at` FROM `account_bans` b LEFT JOIN `accounts` a ON a.`id` = b.`account_id` WHERE b.`expires_at` = 0 OR b.`expires_at` > " .. now .. " ORDER BY b.`banned_at` DESC LIMIT 20;")
	if res == false then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[BanList] Nenhum banimento ativo encontrado.")
		return false
	end

	local lines = {"=== Banimentos Ativos (até 20) ==="}
	repeat
		local accId = result.getDataInt(res, "account_id")
		local accName = result.getDataString(res, "acc_name")
		local reason = result.getDataString(res, "reason")
		local expiresAt = result.getDataInt(res, "expires_at")
		local expStr = expiresAt > 0 and os.date("%d/%m/%Y %H:%M", expiresAt) or "Permanente"
		lines[#lines + 1] = string.format("Acc #%d (%s) | Expira: %s | Motivo: %s", accId, accName ~= "" and accName or "?", expStr, reason ~= "" and reason or "Sem motivo")
	until not result.next(res)
	result.free(res)

	player:showTextDialog(1955, table.concat(lines, "\n"))
	return false
end