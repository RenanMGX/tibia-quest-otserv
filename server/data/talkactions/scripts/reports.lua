local function tableExists(tableName)
	local res = db.storeQuery("SHOW TABLES LIKE " .. db.escapeString(tableName) .. ";")
	if res == false then
		return false
	end
	result.free(res)
	return true
end

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local lines = {}
	if tableExists("support") then
		local res = db.storeQuery("SELECT `id`, `name`, `description`, `posx`, `posy`, `posz` FROM `support` WHERE `status` = 'PENDENTE' ORDER BY `id` DESC LIMIT 15;")
		if res ~= false then
			lines[#lines + 1] = "=== Reports Pendentes (support) ==="
			repeat
				lines[#lines + 1] = string.format("#%d | %s (%d,%d,%d): %s",
					result.getDataInt(res, "id"),
					result.getDataString(res, "name"),
					result.getDataInt(res, "posx"),
					result.getDataInt(res, "posy"),
					result.getDataInt(res, "posz"),
					result.getDataString(res, "description")
				)
			until not result.next(res)
			result.free(res)
		end
	end

	if tableExists("player_reports") then
		local res2 = db.storeQuery("SELECT `id`, `name`, `posx`, `posy`, `posz`, `report_description`, `date` FROM `player_reports` ORDER BY `id` DESC LIMIT 15;")
		if res2 ~= false then
			lines[#lines + 1] = "=== Reports Recentes (player_reports) ==="
			repeat
				lines[#lines + 1] = string.format("#%d | %s (%d,%d,%d) [%s]: %s",
					result.getDataInt(res2, "id"),
					result.getDataString(res2, "name"),
					result.getDataInt(res2, "posx"),
					result.getDataInt(res2, "posy"),
					result.getDataInt(res2, "posz"),
					result.getDataString(res2, "date"),
					result.getDataString(res2, "report_description")
				)
			until not result.next(res2)
			result.free(res2)
		end
	end

	if #lines == 0 then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Reports] Nenhum report pendente encontrado.")
	else
		player:showTextDialog(1955, table.concat(lines, "\n"))
	end
	return false
end