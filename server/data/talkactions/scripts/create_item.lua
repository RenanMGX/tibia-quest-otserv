local invalidIds = {
	1, 2, 3, 4, 5, 6, 7, 10, 11, 13, 14, 15, 19, 21, 26, 27, 28, 35, 43, 1094
}

function onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end

	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return false
	end

	local split = param:split(",")

	local itemType = ItemType(split[1])
	if itemType:getId() == 0 then
		itemType = ItemType(tonumber(split[1]))
		if tonumber(split[1]) == nil or itemType:getId() == 0 then
			player:sendCancelMessage("There is no item with that id or name.")
			return false
		end
	end

	if table.contains(invalidIds, itemType:getId()) then
		return false
	end

	local rawCount = tonumber(split[2])
	local defaultCharges = itemType:getCharges()
	local isChargedItem = (not itemType:isStackable()) and (not itemType:isFluidContainer()) and defaultCharges and defaultCharges > 0
	local count = rawCount
	local result
	if isChargedItem then
		if rawCount then
			-- Se o GM informou exatamente as cargas padrao (ex.: /i 36066, 57600), cria 1 unidade com carga cheia
			count = (rawCount == defaultCharges) and 1 or math.min(100, math.max(1, rawCount))
		else
			count = 1
		end
		result = player:addItem(itemType:getId(), count, true, defaultCharges)
	else
		if count then
			if itemType:isStackable() then
				count = math.min(10000, math.max(1, count))
			elseif not itemType:isFluidContainer() then
				count = math.min(100, math.max(1, count))
			else
				count = math.max(0, count)
			end
		else
			if not itemType:isFluidContainer() then
				count = 1
			else
				count = 0
			end
		end
		result = player:addItem(itemType:getId(), count)
	end
	if result then
		if not itemType:isStackable() then
			if type(result) == "table" then
				for _, item in ipairs(result) do
					item:decay()
				end
			else
				result:decay()
			end
		end
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	end
	return false
end