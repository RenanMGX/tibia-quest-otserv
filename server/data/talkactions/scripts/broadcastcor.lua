local colors = {
	["green"] = MESSAGE_INFO_DESCR,
	["blue"] = MESSAGE_STATUS_CONSOLE_BLUE,
	["orange"] = MESSAGE_STATUS_CONSOLE_ORANGE,
	["white"] = MESSAGE_EVENT_ADVANCE,
	["red"] = MESSAGE_STATUS_WARNING
}

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	local sep = param:find(",", 1, true)
	if not sep then
		player:sendCancelMessage("Uso: /bc <green|blue|orange|white|red>, <mensagem>")
		return false
	end

	local colorKey = string.trim(param:sub(1, sep - 1)):lower()
	local msg = string.trim(param:sub(sep + 1))
	local msgType = colors[colorKey]
	if not msgType or msg == "" then
		player:sendCancelMessage("Cor inválida ou mensagem vazia. Cores: green, blue, orange, white, red.")
		return false
	end

	logCommand(player, words, param)
	Game.broadcastMessage(player:getName() .. ": " .. msg, msgType)
	return false
end
