-- /set jogador, key, valor
function onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end

	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return false
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local split = param:split(",")
	local targetName = split[1] and split[1]:trim() or ""
	local key = split[2] and tonumber(split[2]:trim()) or nil
	local val = split[3] and tonumber(split[3]:trim()) or nil

	if targetName == "" or not key or not val then
		player:sendCancelMessage("Uso: /set jogador, storageKey, valor.")
		return false
	end

	local target = Player(targetName)
	if not target then
		player:sendCancelMessage("Jogador não encontrado ou offline.")
		return false
	end

	target:setStorageValue(key, val)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Storage %d de %s definida para %d.", key, target:getName(), val))
	return false
end
