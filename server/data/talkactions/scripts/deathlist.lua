function onSay(player, words, param)
	local targetNameParam = string.trim(param or "")
	if targetNameParam == "" then
		targetNameParam = player:getName()
	end

	local res = db.storeQuery("SELECT `id`, `name` FROM `players` WHERE `name` = " .. db.escapeString(targetNameParam) .. " LIMIT 1;")
	if res == false then
		player:sendCancelMessage("Personagem '" .. targetNameParam .. "' não encontrado.")
		return false
	end

	local targetGUID = result.getDataInt(res, "id")
	local targetName = result.getDataString(res, "name")
	result.free(res)

	local lines = {}
	local dRes = db.storeQuery("SELECT `time`, `level`, `killed_by`, `is_player` FROM `player_deaths` WHERE `player_id` = " .. targetGUID .. " ORDER BY `time` DESC LIMIT 10;")
	if dRes ~= false then
		repeat
			local ts = result.getDataInt(dRes, "time")
			local lvl = result.getDataInt(dRes, "level")
			local killer = result.getDataString(dRes, "killed_by")
			local byPlayer = result.getDataInt(dRes, "is_player") == 1
			local tag = byPlayer and "[PvP] " or ""
			lines[#lines + 1] = string.format("%s - Nv %d por %s%s", os.date("%d/%m/%Y %H:%M", ts), lvl, tag, killer)
		until not result.next(dRes)
		result.free(dRes)
	end

	local body = #lines > 0 and table.concat(lines, "\n") or "Nenhuma morte registrada."
	player:popupFYI("Histórico de Mortes - " .. targetName .. " (últimas 10)\n\n" .. body)
	return false
end
