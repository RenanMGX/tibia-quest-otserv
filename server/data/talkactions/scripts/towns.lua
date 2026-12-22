function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.COMMUNITY_MANAGER) then
		return true
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local towns = Game.getTowns()
	table.sort(towns, function(a, b) return a:getId() < b:getId() end)
	local lines = {"=== Cidades Registradas ==="}
	for _, town in ipairs(towns) do
		local pos = town:getTemplePosition()
		lines[#lines + 1] = string.format("ID %d | %s | Templo: (%d, %d, %d)", town:getId(), town:getName(), pos.x, pos.y, pos.z)
	end
	player:showTextDialog(1955, table.concat(lines, "\n"))
	return false
end