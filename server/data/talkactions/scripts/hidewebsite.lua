function onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end

	db.query([[
		CREATE TABLE IF NOT EXISTS z_staff_web_visibility (
			account_id INT PRIMARY KEY,
			hidden TINYINT(1) NOT NULL DEFAULT 0,
			updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
		)
	]])

	local accountId = player:getAccountId()
	local resultId = db.storeQuery("SELECT hidden FROM z_staff_web_visibility WHERE account_id=" .. accountId)
	local hidden = false
	if resultId ~= false then
		hidden = result.getNumber(resultId, "hidden") ~= 0
		result.free(resultId)
	end

	hidden = not hidden
	db.query("INSERT INTO z_staff_web_visibility (account_id, hidden) VALUES (" .. accountId .. ", " .. (hidden and 1 or 0) .. ") " ..
		"ON DUPLICATE KEY UPDATE hidden=VALUES(hidden)")

	local position = player:getPosition()
	if hidden then
		position:sendMagicEffect(CONST_ME_MAGIC_BLUE, player)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Site] Você está invisível na página pública da equipe.")
	else
		position:sendMagicEffect(CONST_ME_POFF, player)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Site] Sua conta voltou a aparecer na página pública da equipe.")
	end
	return false
end
