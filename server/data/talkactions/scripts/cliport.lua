local CLIPORT_OPCODE = 61
local CLIPORT_STORAGE = 79093

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	local enabled = (player:getStorageValue(CLIPORT_STORAGE) ~= 1)
	player:setStorageValue(CLIPORT_STORAGE, enabled and 1 or 0)
	player:sendExtendedOpcode(CLIPORT_OPCODE, enabled and "1" or "0")

	if logCommand then
		logCommand(player, words, param)
	end

	if enabled then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Cliport] ATIVADO! Use Shift+Click (nativo) ou Clique Esquerdo no mapa para teleportar.")
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Cliport] DESATIVADO.")
	end
	return false
end