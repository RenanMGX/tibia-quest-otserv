-- <globalevent name="shop" interval="30000" script="others/shop.lua"/>

local function addShopItemToInbox(player, itemId, itemCount)
	local inbox = player:getInbox()
	local itemType = ItemType(itemId)
	local count = math.max(1, tonumber(itemCount) or 1)
	if itemType:isStackable() then
		while count > 0 do
			local stack = math.min(count, 100)
			inbox:addItem(itemId, stack, INDEX_WHEREEVER, FLAG_NOLIMIT)
			count = count - stack
		end
	else
		local subType = itemType:getCharges()
		if subType <= 0 then
			subType = 1
		end
		for i = 1, count do
			inbox:addItem(itemId, subType, INDEX_WHEREEVER, FLAG_NOLIMIT)
		end
	end
end

function onThink(interval, lastExecution)
	
	local queryShop = db.storeQuery('SELECT * FROM `z_ots_comunication`')
	if queryShop ~= false then
		repeat
			local id, player = result.getNumber(queryShop, 'id'), Player(result.getString(queryShop, 'name'))
			if player then
				local item_id, item_count = result.getNumber(queryShop, 'param1'), result.getNumber(queryShop, 'param2')
				local container_id, container_count = result.getNumber(queryShop, 'param3'), result.getNumber(queryShop, 'param4')
				local offer_type = result.getString(queryShop, 'param5')
				local item_name = result.getString(queryShop, 'param6')

				-- ITEM
				if offer_type == 'item' or offer_type == 'itemvip' or offer_type == 'novos' or offer_type == 'umbral' or offer_type == 'custom' then
					addShopItemToInbox(player, item_id, item_count)
					player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, 'Voce recebeu >> '.. item_name ..' << do WebShop em seu depot.')

				-- CONTAINER
				elseif offer_type == 'container' then
					local i, new_container = 0, player:getInbox():addItem(container_id, 1, INDEX_WHEREEVER, FLAG_NOLIMIT)
					while i ~= container_count do
						new_container:addItem(item_id, item_count, INDEX_WHEREEVER, FLAG_NOLIMIT)
						i = i + 1
					end
					player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, 'Voce recebeu >> '.. item_name ..' << do WebShop em seu depot.')

				-- ADDON / OUTFIT FULL
				elseif offer_type == 'addon' or offer_type == 'outfit' then
					if item_id > 0 then
						player:addOutfit(item_id)
						player:addOutfitAddon(item_id, 3)
					end
					if item_count > 0 then
						player:addOutfit(item_count)
						player:addOutfitAddon(item_count, 3)
					end
					player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
					player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, 'Voce recebeu o outfit completo >> '.. item_name ..' << (Addons 1 e 2) do WebShop!')

				-- MOUNT
				elseif offer_type == 'mount' then
					player:addMount(item_id)
					player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
					player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, 'Voce recebeu a montaria >> '.. item_name ..' << do WebShop!')

				-- ALL 5 BLESSINGS
				elseif offer_type == 'bless' then
					for b = 1, 5 do
						if not player:hasBlessing(b) then
							player:addBlessing(b)
						end
					end
					player:getPosition():sendMagicEffect(CONST_ME_HOLYAREA)
					player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, 'Voce recebeu >> '.. item_name ..' <<! Todas as 5 bencaos estao ativas.')

				-- PREMIUM ACCOUNT DAYS
				elseif offer_type == 'pacc' then
					local days = math.max(1, tonumber(item_count) or 30)
					player:addPremiumDays(days)
					player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
					player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, 'Voce recebeu '.. days ..' dias de Premium Account do WebShop!')
				end

				db.asyncQuery('DELETE FROM `z_ots_comunication` WHERE `id` = ' .. id)
				db.asyncQuery('UPDATE `z_shop_history_item` SET `trans_state` = \'realized\', `trans_real` = ' .. os.time() .. ' WHERE id = ' .. id)
			end
		
		until not result.next(queryShop)
		result.free(queryShop)
	end

	return true
end