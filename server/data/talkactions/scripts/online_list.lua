function onSay(player, words, param)
	local hasAccess = player:getGroup():getAccess()
	local names = {}

	for _, targetPlayer in ipairs(Game.getPlayers()) do
		if hasAccess or not targetPlayer:isInGhostMode() then
			names[#names + 1] = targetPlayer:getName()
		end
	end

	table.sort(names, function(a, b)
		return a:lower() < b:lower()
	end)

	local lines = {
		"Jogadores online (" .. #names .. ") - Selecione e copie o nome desejado:",
		""
	}

	if #names == 0 then
		lines[#lines + 1] = "Nenhum jogador online no momento."
	else
		for _, name in ipairs(names) do
			lines[#lines + 1] = name
		end
	end

	player:showTextDialog(1955, table.concat(lines, "\n"))
	return false
end
