function onSay(player, words, param)
	if not player:isPzLocked() then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "Você não está com PZ Lock no momento.")
		return false
	end

	local cond = player:getCondition(CONDITION_INFIGHT, CONDITIONID_DEFAULT)
	if not cond then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "Você está em PZ Lock.")
		return false
	end

	local rem = math.max(1, math.ceil((cond:getEndTime() / 1000) - os.time()))
	local m = math.floor(rem / 60)
	local s = rem % 60
	if m > 0 then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("Tempo restante de PZ Lock: %d min %02d s.", m, s))
	else
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("Tempo restante de PZ Lock: %d segundo(s).", s))
	end
	return false
end
