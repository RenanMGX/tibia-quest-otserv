function onSay(player, words, param)
	if not SeasonalEvents then
		player:sendCancelMessage("Sistema de eventos sazonais indisponível.")
		return false
	end

	local cmd = string.lower(words or "")
	local key = nil
	if cmd == "!natal" then
		key = "christmas"
	elseif cmd == "!anonovo" then
		key = "new_year"
	end

	if not key then
		return false
	end

	local ok, msg = SeasonalEvents.claimDailyGift(player, key)
	if not ok then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, msg)
	end
	return false
end
