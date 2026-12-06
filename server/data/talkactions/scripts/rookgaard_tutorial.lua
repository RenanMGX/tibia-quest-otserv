function onSay(player, words, param)
	if not RookgaardTutorial then
		player:sendCancelMessage("O guia de Rookgaard esta indisponivel no momento.")
		return false
	end

	RookgaardTutorial.openMenu(player)
	return false
end
