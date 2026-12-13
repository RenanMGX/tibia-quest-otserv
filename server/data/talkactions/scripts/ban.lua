local banDays = 7

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	local name = param
	local reason = ""

	local separatorPos = param:find(",")
	if separatorPos ~= nil then
		name = string.trim(param:sub(1, separatorPos - 1))
		reason = string.trim(param:sub(separatorPos + 1))
	else
		name = string.trim(param)
	end

	local res = db.storeQuery("SELECT `account_id`, `group_id` FROM `players` WHERE `name` = " .. db.escapeString(name) .. " LIMIT 1;")
	if res == false then
		player:sendCancelMessage("Player not found.")
		return false
	end
	local accountId = result.getDataInt(res, "account_id")
	local targetGroupId = result.getDataInt(res, "group_id")
	result.free(res)

	if accountId == 0 then
		return false
	end

	if StaffRoles.isOwnerAccount(accountId) or targetGroupId >= StaffRoles.getRole(player) then
		player:sendCancelMessage("You cannot ban this account.")
		return false
	end

	local resultId = db.storeQuery("SELECT 1 FROM `account_bans` WHERE `account_id` = " .. accountId)
	if resultId ~= false then
		result.free(resultId)
		player:sendCancelMessage("This account is already banned.")
		return false
	end

	local now = os.time()
	db.query("INSERT INTO `account_bans` (`account_id`, `reason`, `banned_at`, `expires_at`, `banned_by`) VALUES (" ..
		accountId .. ", " .. db.escapeString(reason) .. ", " .. now .. ", " .. (now + (banDays * 86400)) .. ", " .. player:getGuid() .. ")")

	local target = Player(name)
	if target ~= nil then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, target:getName() .. " has been banned.")
		target:remove()
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, name .. " has been banned.")
	end
	return false
end
