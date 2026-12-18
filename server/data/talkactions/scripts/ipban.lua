local ipBanDays = 7

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	local resultId = db.storeQuery("SELECT `account_id`, `group_id`, `lastip` FROM `players` WHERE `name` = " .. db.escapeString(string.trim(param)) .. " LIMIT 1;")
	if resultId == false then
		player:sendCancelMessage("Player not found.")
		return false
	end

	local accountId = result.getDataInt(resultId, "account_id")
	local targetGroupId = result.getDataInt(resultId, "group_id")
	local targetIp = result.getDataLong(resultId, "lastip")
	result.free(resultId)

	if StaffRoles.isOwnerAccount(accountId) or targetGroupId >= StaffRoles.getRole(player) then
		player:sendCancelMessage("You cannot IP-ban this player.")
		return false
	end

	local targetPlayer = Player(string.trim(param))
	if targetPlayer then
		targetIp = targetPlayer:getIp()
		targetPlayer:remove()
	end

	if targetIp == 0 then
		player:sendCancelMessage("Target player has no recorded IP.")
		return false
	end

	resultId = db.storeQuery("SELECT 1 FROM `ip_bans` WHERE `ip` = " .. targetIp)
	if resultId ~= false then
		result.free(resultId)
		return false
	end

	local timeNow = os.time()
	db.query("INSERT INTO `ip_bans` (`ip`, `reason`, `banned_at`, `expires_at`, `banned_by`) VALUES (" ..
		targetIp .. ", '', " .. timeNow .. ", " .. timeNow + (ipBanDays * 86400) .. ", " .. player:getGuid() .. ")")
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, param .. " IP has been banned.")
	return false
end
