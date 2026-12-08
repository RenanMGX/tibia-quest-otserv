function onModalWindow(player, modalWindowId, buttonId, choiceId)
	if not HelpCommands then
		return true
	end

	HelpCommands.handleModal(player, modalWindowId, buttonId, choiceId)
	return true
end
