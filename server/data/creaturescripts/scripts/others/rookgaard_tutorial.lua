function onModalWindow(player, modalWindowId, buttonId, choiceId)
	if not RookgaardTutorial then
		return true
	end

	RookgaardTutorial.handleModal(player, modalWindowId, buttonId, choiceId)
	return true
end
