local startupGlobalStorages = {GlobalStorage.TheAncientTombs.AshmunrahSwitchesGlobalStorage, GlobalStorage.TheAncientTombs.DiprathSwitchesGlobalStorage, GlobalStorage.TheAncientTombs.ThalasSwitchesGlobalStorage}

function onStartup()
	-- Limpeza segura no startup de recompensas com mais de 7 dias de personagens inativos (sem lag no Server Save)
	db.query([[
		DELETE pr FROM `player_rewards` pr
		INNER JOIN `players` p ON p.`id` = pr.`player_id`
		WHERE p.`lastlogin` > 0 AND p.`lastlogin` < (UNIX_TIMESTAMP() - 691200)
		  AND p.`lastlogout` > 0 AND p.`lastlogout` < (UNIX_TIMESTAMP() - 691200);
	]])
	print(string.format('>> Loaded %d npcs and spawned %d monsters.\n>> Loaded %d towns with %d houses in total.', Game.getNpcCount(), Game.getMonsterCount(), #Game.getTowns(), #Game.getHouses()))
	for i = 1, #startupGlobalStorages do
		Game.setStorageValue(startupGlobalStorages[i], 0)
	end

	local time = os.time()
	db.asyncQuery('TRUNCATE TABLE `players_online`')

	-- zerar storages e permitir compra de boost na store
	db.query('UPDATE `player_storage` SET `value` = 0 WHERE `player_storage`.`key` = 51052')

	-- deletar as guilds canceladas e rejeitadas
	db.asyncQuery('DELETE FROM `guild_wars` WHERE `status` = 2')
	db.asyncQuery('DELETE FROM `guild_wars` WHERE `status` = 3')
	
	-- deletar as guilds que estão muito tempo pendentes 3 dias
	db.asyncQuery('DELETE FROM `guild_wars` WHERE `status` = 0 AND (`started` + 72 * 60 * 60) <= ' .. os.time()) 
	
	--db.asyncQuery("UPDATE `guild_wars` SET `status` = 4, `ended` = " .. os.time() .. " WHERE `status` = 1 AND (`started` + 3* 60 * 60) < " .. os.time())
	db.asyncQuery('DELETE FROM `players` WHERE `deletion` != 0 AND `deletion` < ' .. time)
	db.asyncQuery('DELETE FROM `ip_bans` WHERE `expires_at` != 0 AND `expires_at` <= ' .. time)
	db.asyncQuery('DELETE FROM `market_history` WHERE `inserted` <= ' .. (time - configManager.getNumber(configKeys.MARKET_OFFER_DURATION)))

	-- Move expired bans to ban history
	local resultId = db.storeQuery('SELECT * FROM `account_bans` WHERE `expires_at` != 0 AND `expires_at` <= ' .. time)
	if resultId ~= false then
		repeat
			local accountId = result.getNumber(resultId, 'account_id')
			db.asyncQuery('INSERT INTO `account_ban_history` (`account_id`, `reason`, `banned_at`, `expired_at`, `banned_by`) VALUES (' .. accountId .. ', ' .. db.escapeString(result.getString(resultId, 'reason')) .. ', ' .. result.getNumber(resultId, 'banned_at') .. ', ' .. result.getNumber(resultId, 'expires_at') .. ', ' .. result.getNumber(resultId, 'banned_by') .. ')')
			db.asyncQuery('DELETE FROM `account_bans` WHERE `account_id` = ' .. accountId)
		until not result.next(resultId)
		result.free(resultId)
	end
	
	
	-- Check house auctions
	local resultId = db.storeQuery('SELECT `id`, `highest_bidder`, `last_bid`, (SELECT `balance` FROM `players` WHERE `players`.`id` = `highest_bidder`) AS `balance` FROM `houses` WHERE `owner` = 0 AND `bid_end` != 0 AND `bid_end` < ' .. time)
	if resultId ~= false then
		repeat
			local house = House(result.getNumber(resultId, 'id'))
			if house then
				local highestBidder = result.getNumber(resultId, 'highest_bidder')
				local balance = result.getNumber(resultId, 'balance')
				local lastBid = result.getNumber(resultId, 'last_bid')
				if balance >= lastBid then
					db.query('UPDATE `players` SET `balance` = ' .. (balance - lastBid) .. ' WHERE `id` = ' .. highestBidder)
					house:setOwnerGuid(highestBidder)
				end
				db.asyncQuery('UPDATE `houses` SET `last_bid` = 0, `bid_end` = 0, `highest_bidder` = 0, `bid` = 0 WHERE `id` = ' .. house:getId())
			end
		until not result.next(resultId)
		result.free(resultId)
	end

	-- Bau de tochas no primeiro bueiro de Rookgaard (canto sudoeste, sem bloquear passagem)
	local sewerChestPos = Position(32096, 32206, 8)
	local sewerTile = Tile(sewerChestPos)
	if sewerTile and not sewerTile:getItemById(1740) then
		local chest = Game.createItem(1740, 1, sewerChestPos)
		if chest then
			chest:setActionId(50726)
		end
	end

	-- Portal de cidadania de Thais no templo (item 1387 em 32369, 32246, 6 sem UID/AID no mapa)
	local thaisCitizenTile = Tile(Position(32369, 32246, 6))
	if thaisCitizenTile then
		local portal = thaisCitizenTile:getItemById(1387)
		if portal then
			portal:setActionId(9057)
		end
	end

	local function ensureRewardChest(pos)
		local tile = Tile(pos)
		if not tile then
			return
		end
		local chest = tile:getItemById(ITEM_REWARD_CHEST)
		if not chest then
			chest = Game.createItem(ITEM_REWARD_CHEST, 1, pos)
		end
		if chest then
			chest:setActionId(21584)
			chest:setUniqueId(21584)
		end
	end

	-- Reward Chest virtual: item 21584 abre o bau individual do jogador.
	ensureRewardChest(Position(33393, 31473, 14))

	-- Copias fisicas do Reward Chest. Todas usam o mesmo item 21584 e o mesmo fluxo padrao.
	local rewardChestCopies = {
		Position(32345, 32223, 7),
		Position(32325, 31785, 7),
		Position(32913, 32076, 7)
	}
	for _, pos in ipairs(rewardChestCopies) do
		ensureRewardChest(pos)
	end

	-- Remove a copia antiga de Thais para evitar duplicidade no mapa.
	local oldThaisRewardChestPos = Position(32372, 32231, 7)
	local oldThaisRewardChestTile = Tile(oldThaisRewardChestPos)
	if oldThaisRewardChestTile then
		local oldChest = oldThaisRewardChestTile:getItemById(ITEM_REWARD_CHEST)
		if oldChest then
			oldChest:remove()
		end
	end
end
