function onSay(player, words, param)
	if not HelpCommands then
		player:sendCancelMessage("Lista de comandos indisponível no momento.")
		return false
	end

	HelpCommands.openMenu(player)
	return false
end
