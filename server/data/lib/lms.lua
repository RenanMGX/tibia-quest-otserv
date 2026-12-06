LastManStanding = LastManStanding or {
	state = "closed", -- "closed", "joining", "fighting"
	players = {},
	count = 0,
	joinTimeSeconds = 5 * 60, -- 5 minutos para entrar
	maxFightSeconds = 30 * 60, -- 30 minutos limite da luta
	minPlayers = 2,
	maxPlayers = 100,
	minLevel = 150,
	antiMc = true,
	rewardPoints = 2,
	rewardTokenId = 21399, -- Golden Raid Token
	portalItemId = 11796,
	portalActionId = 25001,
	portalPos = Position(32476, 32471, 6),
	waitingPos = Position(32300, 32026, 12),
	arenaPos = Position(32323, 32022, 12),
	exitPos = Position(32369, 32241, 7),
	storageActive = 25001
}

function LastManStanding.hasSameIp(ip)
	if not ip or ip == 0 then
		return false
	end
	for playerId in pairs(LastManStanding.players) do
		local p = Player(playerId)
		if p and p:getIp() == ip then
			return true
		end
	end
	return false
end

function LastManStanding.removePortal()
	local tile = Tile(LastManStanding.portalPos)
	if not tile then
		return
	end
	local tp = tile:getItemById(LastManStanding.portalItemId)
	if tp then
		tp:remove()
		LastManStanding.portalPos:sendMagicEffect(CONST_ME_POFF)
	end
end

function LastManStanding.join(player)
	if LastManStanding.state ~= "joining" then
		player:sendCancelMessage("O evento Last Man Standing não está aberto para inscrições no momento.")
		return false
	end

	if player:getLevel() < LastManStanding.minLevel then
		player:sendCancelMessage(string.format("Você precisa ser nível %d+ para entrar no Last Man Standing.", LastManStanding.minLevel))
		return false
	end

	local playerId = player:getId()
	if LastManStanding.players[playerId] then
		return true
	end

	if LastManStanding.count >= LastManStanding.maxPlayers then
		player:sendCancelMessage(string.format("O evento atingiu o limite máximo de %d jogadores.", LastManStanding.maxPlayers))
		return false
	end

	if LastManStanding.antiMc and LastManStanding.hasSameIp(player:getIp()) then
		player:sendCancelMessage("Não é permitido entrar com mais de um personagem pelo mesmo IP (Anti-MC).")
		return false
	end

	LastManStanding.players[playerId] = true
	LastManStanding.count = LastManStanding.count + 1
	player:setStorageValue(LastManStanding.storageActive, 1)
	player:registerEvent("LMSPrepareDeath")
	player:registerEvent("LMSLogout")

	player:teleportTo(LastManStanding.waitingPos)
	LastManStanding.waitingPos:sendMagicEffect(CONST_ME_TELEPORT)
	Game.broadcastMessage(string.format("[Last Man Standing] %s entrou no evento! (%d/%d)", player:getName(), LastManStanding.count, LastManStanding.maxPlayers), MESSAGE_STATUS_WARNING)
	return true
end

function LastManStanding.leave(player, silent)
	local playerId = player:getId()
	player:unregisterEvent("LMSPrepareDeath")
	player:unregisterEvent("LMSLogout")
	player:setStorageValue(LastManStanding.storageActive, 0)

	if LastManStanding.players[playerId] then
		LastManStanding.players[playerId] = nil
		LastManStanding.count = math.max(0, LastManStanding.count - 1)
	end

	player:addHealth(player:getMaxHealth())
	player:addMana(player:getMaxMana())
	player:removeCondition(CONDITION_INFIGHT)
	player:teleportTo(LastManStanding.exitPos)
	LastManStanding.exitPos:sendMagicEffect(CONST_ME_TELEPORT)

	if not silent then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Last Man Standing] Você saiu do evento.")
	end

	if LastManStanding.state == "fighting" then
		LastManStanding.checkWinner()
	end
end

function LastManStanding.checkWinner()
	if LastManStanding.state ~= "fighting" then
		return
	end

	local alive = {}
	for playerId in pairs(LastManStanding.players) do
		local p = Player(playerId)
		if p then
			alive[#alive + 1] = p
		else
			LastManStanding.players[playerId] = nil
			LastManStanding.count = math.max(0, LastManStanding.count - 1)
		end
	end

	if #alive == 1 then
		local winner = alive[1]
		LastManStanding.state = "closed"

		local accId = winner:getAccountId()
		db.query(string.format("UPDATE `accounts` SET `premium_points` = `premium_points` + %d WHERE `id` = %d;", LastManStanding.rewardPoints, accId))
		winner:addItem(LastManStanding.rewardTokenId, 1)

		Game.broadcastMessage(
			string.format("[Last Man Standing] %s foi o último sobrevivente e venceu %d Premium Points + 1 Golden Raid Token!", winner:getName(), LastManStanding.rewardPoints),
			MESSAGE_STATUS_WARNING
		)
		LastManStanding.leave(winner, true)
	elseif #alive == 0 then
		LastManStanding.state = "closed"
		Game.broadcastMessage("[Last Man Standing] Evento encerrado sem sobreviventes.", MESSAGE_STATUS_WARNING)
	end
end

function LastManStanding.startFight()
	if LastManStanding.state ~= "joining" then
		return
	end

	LastManStanding.removePortal()

	local participants = {}
	for playerId in pairs(LastManStanding.players) do
		local p = Player(playerId)
		if p then
			participants[#participants + 1] = p
		else
			LastManStanding.players[playerId] = nil
		end
	end
	LastManStanding.count = #participants

	if LastManStanding.count < LastManStanding.minPlayers then
		LastManStanding.state = "closed"
		Game.broadcastMessage(
			string.format("[Last Man Standing] Evento cancelado por falta de jogadores (mínimo: %d).", LastManStanding.minPlayers),
			MESSAGE_STATUS_WARNING
		)
		for i = 1, #participants do
			LastManStanding.leave(participants[i], true)
		end
		return
	end

	LastManStanding.state = "fighting"
	Game.broadcastMessage(
		string.format("[Last Man Standing] O portal fechou! %d jogadores foram para a arena. Que vença o último sobrevivente!", LastManStanding.count),
		MESSAGE_STATUS_WARNING
	)

	for i = 1, #participants do
		participants[i]:teleportTo(LastManStanding.arenaPos)
	end
	LastManStanding.arenaPos:sendMagicEffect(CONST_ME_TELEPORT)

	addEvent(function()
		if LastManStanding.state == "fighting" then
			LastManStanding.state = "closed"
			Game.broadcastMessage("[Last Man Standing] Tempo máximo atingido! Evento encerrado.", MESSAGE_STATUS_WARNING)
			for playerId in pairs(LastManStanding.players) do
				local p = Player(playerId)
				if p then
					LastManStanding.leave(p, true)
				end
			end
		end
	end, LastManStanding.maxFightSeconds * 1000)
end

function LastManStanding.openEvent()
	if LastManStanding.state ~= "closed" then
		return false
	end

	LastManStanding.players = {}
	LastManStanding.count = 0
	LastManStanding.state = "joining"

	LastManStanding.removePortal()
	local portal = Game.createItem(LastManStanding.portalItemId, 1, LastManStanding.portalPos)
	if not portal then
		LastManStanding.state = "closed"
		return false
	end
	portal:setActionId(LastManStanding.portalActionId)
	LastManStanding.portalPos:sendMagicEffect(CONST_ME_TELEPORT)

	Game.broadcastMessage(
		"[Last Man Standing] O portal foi aberto na Event Room (Templo de Thais) por 5 minutos! Nível 150+. Prêmio: 2 Premium Points + 1 Golden Raid Token!",
		MESSAGE_STATUS_WARNING
	)

	addEvent(function()
		if LastManStanding.state == "joining" then
			Game.broadcastMessage("[Last Man Standing] Faltam 2 minutos para o fechamento do portal na Event Room!", MESSAGE_STATUS_WARNING)
		end
	end, 3 * 60 * 1000)

	addEvent(LastManStanding.startFight, LastManStanding.joinTimeSeconds * 1000)
	return true
end
