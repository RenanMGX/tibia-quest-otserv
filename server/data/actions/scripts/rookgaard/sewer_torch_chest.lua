local TORCH_ID = 2050
local TORCH_COUNT = 1
local STORAGE_KEY = Storage.RookgaardSewerTorchChest or 50726

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(STORAGE_KEY) == 1 then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "O baú está vazio.")
		return true
	end

	local totalWeight = ItemType(TORCH_ID):getWeight(TORCH_COUNT)
	if player:getFreeCapacity() < totalWeight then
		player:sendTextMessage(MESSAGE_INFO_DESCR,
			string.format("Você encontrou uma tocha, mas ela pesa %.2f oz e você não tem capacidade suficiente.", totalWeight / 100))
		return true
	end

	local torch = player:addItem(TORCH_ID, TORCH_COUNT, false)
	if not torch then
		player:sendTextMessage(MESSAGE_INFO_DESCR,
			"Você encontrou uma tocha, mas precisa de 1 espaço livre na mochila para pegá-la.")
		return true
	end

	player:setStorageValue(STORAGE_KEY, 1)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
		"Você encontrou 1 tocha! Ela serve para iluminar locais escuros como bueiros e cavernas. Clique com o botão direito na tocha para acendê-la e equipe-a no slot de luz/munição ou na mão.")
	return true
end
