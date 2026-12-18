-- Sistema de Confirmacao Anti-AFK / Anti-Bot para Premiacoes
-- Toda premiacao pendente exige confirmacao manual (codigo de 4 digitos ou ModalWindow)
-- antes de ser entregue ao personagem.

RewardConfirm = RewardConfirm or {
	modalId = 7900,
	buttonConfirm = 1,
	buttonClose = 2,
	nextId = 1,
	pending = {}, -- [playerGuid] = { entry, ... }
	activeEntryId = {} -- [playerGuid] = entry.id
}
RewardConfirm.modalId = 7900
RewardConfirm.activeEntryId = RewardConfirm.activeEntryId or {}

local function pruneExpired(guid)
	local list = RewardConfirm.pending[guid]
	if not list then
		return {}
	end
	local now = os.time()
	local kept = {}
	for i = 1, #list do
		local entry = list[i]
		if entry.expiresAt == 0 or entry.expiresAt > now then
			kept[#kept + 1] = entry
		end
	end
	if #kept == 0 then
		RewardConfirm.pending[guid] = nil
	else
		RewardConfirm.pending[guid] = kept
	end
	return kept
end

local function deliverEntry(player, entry)
	if not player or not entry then
		return false
	end

	if entry.storageToMark and entry.storageToMark > 0 then
		if player:getStorageValue(entry.storageToMark) == 1 then
			return false, "Esta recompensa ja foi resgatada anteriormente."
		end
		player:setStorageValue(entry.storageToMark, 1)
	end

	local parts = {}
	if entry.gold and entry.gold > 0 then
		player:setBankBalance(player:getBankBalance() + entry.gold)
		parts[#parts + 1] = string.format("%d gold no banco", entry.gold)
	end

	if entry.items then
		for i = 1, #entry.items do
			local it = entry.items[i]
			local itemId, count = it[1], it[2] or 1
			player:addItem(itemId, count)
			local itemType = ItemType(itemId)
			local itemName = itemType and itemType:getName() or ("Item #" .. tostring(itemId))
			parts[#parts + 1] = string.format("%dx %s", count, itemName)
		end
	end

	if entry.onConfirm then
		local ok, extraMsg = entry.onConfirm(player, entry)
		if ok and extraMsg and extraMsg ~= "" then
			parts[#parts + 1] = extraMsg
		end
	end

	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	local summary = #parts > 0 and table.concat(parts, ", ") or entry.desc
	player:sendTextMessage(
		MESSAGE_EVENT_ADVANCE,
		string.format("[Recompensa Confirmada] %s: %s.", entry.title, summary)
	)
	return true
end

function RewardConfirm.openModal(player, entry)
	if not player or not entry then
		return false
	end

	player:registerEvent("RewardConfirmModal")
	RewardConfirm.activeEntryId[player:getGuid()] = entry.id

	local expireInfo = ""
	if entry.expiresAt and entry.expiresAt > 0 then
		local rem = math.max(1, entry.expiresAt - os.time())
		expireInfo = string.format("\nValidade: %d segundo(s).", rem)
	end

	local body = string.format(
		"%s\n%s%s\n\nPara confirmar que voce NAO esta AFK ou de bot,\nselecione abaixo o codigo [%s] e clique em 'Confirmar',\nou digite no chat: !confirmar %s",
		entry.title,
		entry.desc,
		expireInfo,
		entry.code,
		entry.code
	)

	local window = ModalWindow(RewardConfirm.modalId, "Confirmar Recompensa", body)

	-- Gera 4 opcoes embaralhadas (1 correta + 3 falsas)
	local options = { { code = entry.code, valid = true } }
	local used = { [entry.code] = true }
	while #options < 4 do
		local decoy = tostring(math.random(1000, 9999))
		if not used[decoy] then
			used[decoy] = true
			options[#options + 1] = { code = decoy, valid = false }
		end
	end
	for i = #options, 2, -1 do
		local j = math.random(1, i)
		options[i], options[j] = options[j], options[i]
	end

	for i = 1, #options do
		local opt = options[i]
		local choiceId = opt.valid and 1 or (10 + i)
		window:addChoice(choiceId, "Codigo de confirmacao: " .. opt.code)
	end

	window:addButton(RewardConfirm.buttonConfirm, "Confirmar")
	window:setDefaultEnterButton(RewardConfirm.buttonConfirm)
	window:addButton(RewardConfirm.buttonClose, "Depois")
	window:setDefaultEscapeButton(RewardConfirm.buttonClose)
	window:sendToPlayer(player)
	return true
end

function RewardConfirm.enqueue(player, opts)
	if not player or not opts then
		return nil
	end

	local guid = player:getGuid()
	local list = pruneExpired(guid)

	-- Evita duplicar a mesma pendencia (ex: mesmo marco de level)
	if opts.uniqueKey then
		for i = 1, #list do
			if list[i].uniqueKey == opts.uniqueKey then
				RewardConfirm.openModal(player, list[i])
				return list[i]
			end
		end
	end

	local code = tostring(math.random(1000, 9999))
	local ttl = tonumber(opts.ttlSeconds) or 0
	local entry = {
		id = RewardConfirm.nextId,
		uniqueKey = opts.uniqueKey,
		source = opts.source or "system",
		title = opts.title or "Recompensa Disponivel",
		desc = opts.desc or "",
		code = code,
		expiresAt = ttl > 0 and (os.time() + ttl) or 0,
		gold = tonumber(opts.gold) or 0,
		items = opts.items,
		storageToMark = opts.storageToMark,
		onConfirm = opts.onConfirm
	}
	RewardConfirm.nextId = RewardConfirm.nextId + 1

	list[#list + 1] = entry
	RewardConfirm.pending[guid] = list

	player:sendTextMessage(
		MESSAGE_STATUS_WARNING,
		string.format(
			"[ANTI-AFK] %s! Digite !confirmar %s (ou confirme na janela) para receber.",
			entry.title,
			code
		)
	)
	RewardConfirm.openModal(player, entry)
	return entry
end

function RewardConfirm.confirmByCode(player, rawCode)
	if not player then
		return false
	end

	local guid = player:getGuid()
	local list = pruneExpired(guid)
	if #list == 0 then
		player:sendCancelMessage("Voce nao possui recompensas pendentes para confirmar.")
		return false
	end

	local code = string.trim(tostring(rawCode or ""))
	if code == "" then
		-- Sem parametro: reabre a janela da primeira recompensa pendente
		RewardConfirm.openModal(player, list[1])
		player:sendTextMessage(
			MESSAGE_EVENT_ADVANCE,
			string.format("[Recompensa Pendente] Digite !confirmar %s para resgatar '%s'.", list[1].code, list[1].title)
		)
		return true
	end

	for i = 1, #list do
		if list[i].code == code then
			local entry = table.remove(list, i)
			if #list == 0 then
				RewardConfirm.pending[guid] = nil
			else
				RewardConfirm.pending[guid] = list
			end
			local ok, err = deliverEntry(player, entry)
			if not ok and err then
				player:sendCancelMessage(err)
			end
			return ok
		end
	end

	player:sendCancelMessage("Codigo de confirmacao incorreto ou expirado.")
	return false
end

function RewardConfirm.handleModal(player, modalWindowId, buttonId, choiceId)
	if modalWindowId ~= RewardConfirm.modalId then
		return false
	end

	local guid = player:getGuid()
	local activeId = RewardConfirm.activeEntryId[guid]
	RewardConfirm.activeEntryId[guid] = nil

	if buttonId ~= RewardConfirm.buttonConfirm then
		return true
	end

	local list = pruneExpired(guid)
	if #list == 0 then
		player:sendCancelMessage("Esta recompensa expirou ou ja foi resgatada.")
		return true
	end

	local targetIndex = 1
	if activeId then
		for i = 1, #list do
			if list[i].id == activeId then
				targetIndex = i
				break
			end
		end
	end

	if choiceId ~= 1 then
		player:sendCancelMessage("Codigo incorreto selecionado! Tente novamente ou use !confirmar " .. list[targetIndex].code .. ".")
		RewardConfirm.openModal(player, list[targetIndex])
		return true
	end

	local entry = table.remove(list, targetIndex)
	if #list == 0 then
		RewardConfirm.pending[guid] = nil
	else
		RewardConfirm.pending[guid] = list
	end

	local ok, err = deliverEntry(player, entry)
	if not ok and err then
		player:sendCancelMessage(err)
	end

	if #list > 0 then
		RewardConfirm.openModal(player, list[1])
	end
	return true
end
