-- Sistema de Confirmação de Risco para Alavancas/Gatilhos Multiplayer (Solo ou Grupo Incompleto)
-- Usa ExtendedOpcode 63 (UI bot-safe padrão AutoLoot) com fallback ModalWindow 7950.
-- Codificação obrigatória: ISO-8859-1

LeverConfirm = LeverConfirm or {
	opcode = 63,
	modalId = 7950,
	btnConfirm = 1,
	btnCancel = 2,
	pending = LeverConfirm and LeverConfirm.pending or {},
	clientUsers = LeverConfirm and LeverConfirm.clientUsers or {},
	nextToken = LeverConfirm and LeverConfirm.nextToken or 1,
	lastOpenMs = LeverConfirm and LeverConfirm.lastOpenMs or {}
}

LeverConfirm.opcode = 63
LeverConfirm.modalId = 7950
LeverConfirm.btnConfirm = 1
LeverConfirm.btnCancel = 2
LeverConfirm.pending = LeverConfirm.pending or {}
LeverConfirm.clientUsers = LeverConfirm.clientUsers or {}
LeverConfirm.nextToken = LeverConfirm.nextToken or 1
LeverConfirm.lastOpenMs = LeverConfirm.lastOpenMs or {}

function LeverConfirm.isClient(player)
	return player ~= nil and LeverConfirm.clientUsers[player:getId()] == true and OpcodeJson ~= nil
end

function LeverConfirm.isNearRefPos(player, refPos, maxDist)
	if not player or not refPos then
		return true
	end
	local pPos = player:getPosition()
	return pPos.z == refPos.z and pPos:getDistance(refPos) <= (maxDist or 7)
end

local function buildRiskMessage(opts)
	local currentCount = math.max(1, tonumber(opts.currentCount) or 1)
	local recommendedCount = math.max(2, tonumber(opts.recommendedCount) or 5)
	local bossOrGoal = tostring(opts.bossOrGoal or opts.questName or "este desafio")
	local intro = (currentCount == 1)
		and string.format("Você está tentando iniciar '%s' sozinho (1/%d jogadores).", opts.questName or bossOrGoal, recommendedCount)
		or string.format("Equipe incompleta para '%s' (%d/%d jogadores nos pisos).", opts.questName or bossOrGoal, currentCount, recommendedCount)
	local extra = opts.extraNote and ("\n" .. tostring(opts.extraNote)) or ""
	return intro .. string.format(
		"\n\nEsta mecânica/boss (%s) foi projetada originalmente para %d jogadores.\nEntrar com menos jogadores é por SUA CONTA E RISCO (o boss, monstros e penalidades não serão reduzidos).%s\n\nDeseja realmente continuar e entrar agora?",
		bossOrGoal, recommendedCount, extra
	)
end

function LeverConfirm.requestOrProceed(player, opts)
	if not player or not player:isPlayer() or type(opts) ~= "table" or type(opts.onExecute) ~= "function" then
		return true
	end

	local currentCount = tonumber(opts.currentCount) or 1
	local recommendedCount = tonumber(opts.recommendedCount) or 1
	if currentCount >= recommendedCount or opts.bypassConfirm == true then
		return opts.onExecute(player)
	end

	local guid = player:getGuid()
	local nowMs = os.mtime()
	if (LeverConfirm.lastOpenMs[guid] or 0) > nowMs then
		return true
	end
	LeverConfirm.lastOpenMs[guid] = nowMs + 400

	local token = LeverConfirm.nextToken
	LeverConfirm.nextToken = token + 1
	local msg = buildRiskMessage(opts)

	LeverConfirm.pending[guid] = {
		token = token,
		expiresAt = os.time() + 45,
		refPos = opts.refPos,
		maxDist = opts.maxDist or 7,
		questName = tostring(opts.questName or "Desafio Multiplayer"),
		bossOrGoal = tostring(opts.bossOrGoal or opts.questName or ""),
		currentCount = currentCount,
		recommendedCount = recommendedCount,
		onExecute = opts.onExecute
	}

	if LeverConfirm.isClient(player) then
		OpcodeJson.send(player, LeverConfirm.opcode, {
			action = "open",
			token = token,
			questName = tostring(opts.questName or "Desafio Multiplayer"),
			bossOrGoal = tostring(opts.bossOrGoal or ""),
			currentCount = currentCount,
			recommendedCount = recommendedCount,
			extraNote = tostring(opts.extraNote or ""),
			message = msg
		})
		return true
	end

	-- Fallback ModalWindow apenas para clientes legados sem o módulo Opcode 63
	player:registerEvent("LeverConfirmModal")
	local window = ModalWindow(LeverConfirm.modalId, "Aviso de Risco - Entrada Solo / Parcial", msg)
	window:addButton(LeverConfirm.btnConfirm, "Entrar (Por Minha Conta e Risco)")
	window:addButton(LeverConfirm.btnCancel, "Cancelar")
	window:setDefaultEnterButton(LeverConfirm.btnCancel)
	window:setDefaultEscapeButton(LeverConfirm.btnCancel)
	window:sendToPlayer(player)
	return true
end

local function executePending(player, token)
	if not player or not player:isPlayer() then
		return false
	end
	local guid = player:getGuid()
	local pending = LeverConfirm.pending[guid]
	LeverConfirm.pending[guid] = nil
	if not pending then
		player:sendCancelMessage("Nenhuma confirmação pendente ou o tempo expirou. Puxe a alavanca novamente.")
		return false
	end
	if pending.expiresAt < os.time() then
		player:sendCancelMessage("O tempo de confirmação expirou. Acione a alavanca novamente.")
		return false
	end
	if token ~= nil and tonumber(token) ~= pending.token then
		player:sendCancelMessage("Confirmação desatualizada. Acione a alavanca novamente.")
		return false
	end
	if pending.refPos and not LeverConfirm.isNearRefPos(player, pending.refPos, pending.maxDist) then
		player:sendCancelMessage("Você se afastou demais da alavanca/pisos para confirmar a entrada.")
		return false
	end
	return pending.onExecute(player)
end

function LeverConfirm.handleExtendedOpcode(player, opcode, buffer)
	if opcode ~= LeverConfirm.opcode or not player then
		return false
	end
	LeverConfirm.clientUsers[player:getId()] = true
	local req = OpcodeJson and OpcodeJson.decodeFlat(buffer) or {}
	local action = tostring(req.action or "")
	if action == "hello" then
		return true
	elseif action == "confirm" then
		executePending(player, req.token)
		return true
	elseif action == "cancel" then
		LeverConfirm.pending[player:getGuid()] = nil
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Entrada cancelada pelo jogador.")
		return true
	end
	return true
end

function LeverConfirm.onModalWindow(player, modalWindowId, buttonId, choiceId)
	if modalWindowId ~= LeverConfirm.modalId then
		return false
	end
	player:unregisterEvent("LeverConfirmModal")
	if buttonId == LeverConfirm.btnConfirm then
		executePending(player, nil)
	else
		LeverConfirm.pending[player:getGuid()] = nil
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Entrada cancelada pelo jogador.")
	end
	return true
end

function LeverConfirm.onLogout(player)
	if player then
		LeverConfirm.clientUsers[player:getId()] = nil
		LeverConfirm.pending[player:getGuid()] = nil
		LeverConfirm.lastOpenMs[player:getGuid()] = nil
	end
	return true
end

-- Helper compartilhado para os scripts legados dos selos do Ferumbras' Ascendant
function LeverConfirm.runFerumbrasLegacyBoss(player, item, fromPosition, config, bossName, bossSpawns, bypassConfirm)
	if not player or not item then
		return true
	end
	if item.itemid ~= 9825 and item.itemid ~= 9826 then
		return false
	end

	local active = {}
	for i = 1, #config.playerPositions do
		local tile = Tile(config.playerPositions[i])
		local p = tile and tile:getTopCreature()
		if p and p:isPlayer() then
			active[#active + 1] = { player = p, pos = config.playerPositions[i], dest = config.newPositions[i] }
		end
	end

	if #active == 0 then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Fique sobre os pisos diante da alavanca para enfrentar " .. bossName .. ".")
		return true
	end

	for i = 1, #active do
		local p = active[i].player
		local pGod = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(p)
		if not pGod and p:getLevel() < (config.requiredLevel or 50) then
			player:sendTextMessage(MESSAGE_STATUS_SMALL, "Todos os jogadores precisam ser level " .. (config.requiredLevel or 50) .. "+.")
			return true
		end
	end

	local specs = Game.getSpectators(config.centerPos, false, false, 22, 22, 22, 22)
	for i = 1, #specs do
		if specs[i]:isPlayer() then
			player:sendTextMessage(MESSAGE_STATUS_SMALL, "Já existe uma equipe dentro da sala de " .. bossName .. ".")
			return true
		end
	end

	if not bypassConfirm and #active < #config.playerPositions then
		local leverPos = fromPosition
		local expectedItemId = item.itemid
		return LeverConfirm.requestOrProceed(player, {
			questName = "Ferumbras' Ascendant - " .. bossName,
			bossOrGoal = bossName,
			currentCount = #active,
			recommendedCount = #config.playerPositions,
			refPos = leverPos,
			maxDist = 8,
			onExecute = function(cp)
				local t = Tile(leverPos)
				local curItem = t and (t:getItemById(9825) or t:getItemById(9826) or t:getItemById(expectedItemId))
				if not curItem then return true end
				return LeverConfirm.runFerumbrasLegacyBoss(cp, curItem, leverPos, config, bossName, bossSpawns, true)
			end
		})
	end

	for i = 1, #specs do
		if not specs[i]:isPlayer() then
			specs[i]:remove()
		end
	end
	for i = 1, #bossSpawns do
		Game.createMonster(bossName, bossSpawns[i])
	end
	for i = 1, #active do
		local ent = active[i]
		ent.pos:sendMagicEffect(CONST_ME_POFF)
		ent.player:teleportTo(ent.dest)
		ent.dest:sendMagicEffect(CONST_ME_ENERGYAREA)
		ent.player:setDirection(DIRECTION_EAST)
	end
	item:transform(item.itemid == 9826 and 9825 or 9826)
	return true
end
