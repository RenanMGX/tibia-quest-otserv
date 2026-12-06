local TORCH_ID = 2050
local TORCH_COUNT = 5
local STORAGE_KEY = Storage.RookgaardSewerTorchChest or 50726

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(STORAGE_KEY) == 1 then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "O baú está vazio.")
		return true
	end

	local totalWeight = ItemType(TORCH_ID):getWeight(TORCH_COUNT)
	if player:getFreeCapacity() < totalWeight then
		player:sendTextMessage(MESSAGE_INFO_DESCR,
			string.format("Você encontrou %d tochas, mas elas pesam %.2f oz e você não tem capacidade suficiente.", TORCH_COUNT, totalWeight / 100))
		return true
	end

	local added = {}
	for i = 1, TORCH_COUNT do
		local torch = player:addItem(TORCH_ID, 1, false)
		if not torch then
			for _, prev in ipairs(added) do
				prev:remove()
			end
			player:sendTextMessage(MESSAGE_INFO_DESCR,
				string.format("Você encontrou %d tochas, mas precisa de %d espaços livres na mochila para pegá-las.", TORCH_COUNT, TORCH_COUNT))
			return true
		end
		added[#added + 1] = torch
	end

	player:setStorageValue(STORAGE_KEY, 1)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
		"Você encontrou 5 tochas! Elas servem para iluminar locais escuros como bueiros e cavernas. Clique com o botão direito em uma tocha para acendê-la e equipe-a no slot de luz/munição ou na mão.")
	return true
end
