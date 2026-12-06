local function pushSeparated(buffer, sep, ...)
	local argv = {...}
	local argc = #argv
	for k, v in ipairs(argv) do
		table.insert(buffer, v)
		if k < argc and sep then
			table.insert(buffer, sep)
		end
	end
end

local function insertItems(buffer, info, parent, items)
	local start = info.running
	for index, item in ipairs(items) do
		if index ~= 1 or parent > 100 then
			table.insert(buffer, ",")
		end
		info.running = info.running + 1
		table.insert(buffer, "(")
		pushSeparated(buffer, ",", info.playerGuid, parent, info.running, item:getId(), item:getSubType(), db.escapeBlob(item:serializeAttributes()))
		table.insert(buffer, ")")

		if item:isContainer() then
			local size = item:getSize()
			if size > 0 then
				local subItems = {}
				for i = 1, size do
					local subItem = item:getItem(i - 1)
					if subItem then
						table.insert(subItems, subItem)
					end
				end

				insertItems(buffer, info, info.running, subItems)
			end
		end
	end
	return info.running - start
end

local function insertRewardItems(playerGuid, timestamp, itemList)
	db.asyncStoreQuery('SELECT `pid`, `sid` FROM `player_rewards` WHERE player_id = ' .. playerGuid .. ' ORDER BY `sid` ASC;',
		function(query)
			local lastReward = 0
			local lastStoreId
			if query then
				repeat
					local sid = result.getDataInt(query, 'sid')
					local pid = result.getDataInt(query, 'pid')

					if pid < 100 then
						lastReward = pid
					end
					lastStoreId = sid
				until not result.next(query)
				result.free(query)
			end

			local buffer = {'INSERT INTO `player_rewards` (`player_id`, `pid`, `sid`, `itemtype`, `count`, `attributes`) VALUES'}

			local info = {
				playerGuid = playerGuid,
				running = lastStoreId or 100
			}

			local bag = Game.createItem(ITEM_REWARD_CONTAINER)
			if not bag then
				return
			end

			bag:setAttribute(ITEM_ATTRIBUTE_DATE, timestamp)
			if itemList then
				for _, p in ipairs(itemList) do
					bag:addItem(p[1], p[2])
				end
			end

			local total = insertItems(buffer, info, lastReward + 1, {bag})
			table.insert(buffer, ";")

			if total ~= 0 then
				db.query(table.concat(buffer))
			end
		end
	)
end

local function getPlayerStats(bossId, playerGuid, autocreate)
	if not globalBosses[bossId] then
		if not autocreate then
			return nil
		end
		globalBosses[bossId] = {}
	end

	local ret = globalBosses[bossId][playerGuid]
	if not ret and autocreate then
		ret = {
			bossId = bossId,
			damageIn = 0, -- dano recebido do boss (tank)
			healing = 0,  -- cura realizada em aliados na luta
		}
		globalBosses[bossId][playerGuid] = ret
		return ret
	end
	return ret
end

function onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	local monsterType = creature:getType()
	if not monsterType or not monsterType:isRewardBoss() then
		return true
	end

	local bossId = creature:getId()
	local timestamp = corpse and corpse:getAttribute(ITEM_ATTRIBUTE_DATE) or 0
	if not timestamp or timestamp <= 0 then
		timestamp = os.time()
	end

	local info = globalBosses[bossId] or {}
	local damageMap = creature:getDamageMap()

	-- Garante que todos os jogadores que causaram dano entrem na contagem mesmo antes do onThink
	for attackerId, part in pairs(damageMap) do
		local attacker = Player(attackerId)
		if attacker then
			local guid = attacker:getGuid()
			local stats = info[guid]
			if not stats then
				stats = {
					bossId = bossId,
					playerId = attackerId,
					damageIn = 0,
					healing = 0
				}
				info[guid] = stats
			else
				stats.playerId = attackerId
			end
		end
	end

	local totalDamageOut, totalDamageIn, totalHealing = 0.1, 0.1, 0.1
	local scores = {}

	for guid, stats in pairs(info) do
		local player = stats.playerId and Player(stats.playerId) or nil
		local part = stats.playerId and damageMap[stats.playerId] or nil
		local damageOut = math.max(0, (stats.damageOut or 0) + (part and part.total or 0))
		local damageIn = math.max(0, stats.damageIn or 0)
		local healing = math.max(0, stats.healing or 0)

		totalDamageOut = totalDamageOut + damageOut
		totalDamageIn = totalDamageIn + damageIn
		totalHealing = totalHealing + healing

		table.insert(scores, {
			player = player,
			guid = guid,
			damageOut = damageOut,
			damageIn = damageIn,
			healing = healing,
		})
	end

	local participants = 0
	for _, con in ipairs(scores) do
		local score = (con.damageOut / totalDamageOut) + (con.damageIn / totalDamageIn) + (con.healing / totalHealing)
		con.score = score / 3
		if con.score > 0 then
			participants = participants + 1
		end
	end

	if participants == 0 then
		globalBosses[bossId] = nil
		return true
	end

	table.sort(scores, function(a, b) return a.score > b.score end)

	local expectedScore = 1 / participants
	local bossName = creature:getName()

	for rank, con in ipairs(scores) do
		local reward
		if con.player then
			reward = con.player:getReward(timestamp, true)
		end

		local playerLoot
		if con.score > 0 then
			local lootFactor = 1 / (participants ^ (1 / 3))
			lootFactor = lootFactor * ((1 + lootFactor) ^ (con.score / expectedScore))
			playerLoot = monsterType:getBossReward(lootFactor, rank == 1)

			if con.player and reward then
				for _, p in ipairs(playerLoot) do
					reward:addItem(p[1], p[2])
				end
			end
		end

		if con.player and reward then
			local lootMessage = {"[Reward Chest] Sua recompensa de " .. bossName .. " está disponível no corpo ou no Baú de Recompensas (Depot): "}
			reward:getContentDescription(lootMessage)
			table.insert(lootMessage, ".")
			con.player:sendTextMessage(MESSAGE_EVENT_ADVANCE, table.concat(lootMessage))
		elseif playerLoot and #playerLoot > 0 then
			insertRewardItems(con.guid, timestamp, playerLoot)
		end
	end

	globalBosses[bossId] = nil
	return true
end

function onThink(creature, interval)
	local bossId = creature:getId()
	local info = globalBosses[bossId]
	if not info then
		return true
	end

	for _, playerStats in pairs(info) do
		playerStats.active = false
	end

	local targets = creature:getTargetList()
	for _, target in ipairs(targets) do
		if target:isPlayer() then
			local stats = getPlayerStats(bossId, target:getGuid(), true)
			stats.playerId = target:getId()
			stats.active = true
		end
	end
	return true
end

function onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	if not next(globalBosses) then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	if not creature or not attacker then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	local stats = creature:inBossFight()
	if not stats then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	local creatureId, attackerId = creature:getId(), attacker:getId()
	stats.playerId = creatureId

	-- Conta cura realizada em aliados que estão lutando contra o boss
	if primaryType == COMBAT_HEALING and attacker:isPlayer() and attackerId ~= creatureId then
		local healerStats = getPlayerStats(stats.bossId, attacker:getGuid(), true)
		healerStats.active = true
		healerStats.playerId = attackerId
		healerStats.healing = healerStats.healing + math.abs(primaryDamage)
	elseif stats.bossId == attackerId then
		-- Conta dano recebido do boss (tank) sempre como valor positivo
		stats.damageIn = stats.damageIn + math.abs(primaryDamage) + math.abs(secondaryDamage)
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
