-- Sistema de Confirmacao Anti-AFK / Anti-Bot para Premiacoes
-- Toda premiacao pendente exige confirmacao manual via janela dedicada (ExtendedOpcode 56)
-- ou fallback ModalWindow / !confirmar antes de ser entregue ao personagem.

RewardConfirm = RewardConfirm or {
	opcode = 56,
	modalId = 7900,
	buttonConfirm = 1,
	buttonClose = 2,
	nextId = 1,
	pending = {}, -- [playerGuid] = { entry, ... }
	activeEntryId = {}, -- [playerGuid] = entry.id
	clientUsers = {}, -- [playerId] = true
	timeoutEvents = {} -- [entryId] = eventId
}
RewardConfirm.opcode = 56
RewardConfirm.modalId = 7900
RewardConfirm.activeEntryId = RewardConfirm.activeEntryId or {}
RewardConfirm.clientUsers = RewardConfirm.clientUsers or {}
RewardConfirm.timeoutEvents = RewardConfirm.timeoutEvents or {}

local function jsonEscape(str)
	str = tostring(str or "")
	local out = {}
	local i = 1
	local len = #str
	while i <= len do
		local b = str:byte(i)
		if b == 92 then
			out[#out + 1] = "\\\\"
		elseif b == 34 then
			out[#out + 1] = '\\"'
		elseif b == 10 then
			out[#out + 1] = "\\n"
		elseif b == 13 then
			out[#out + 1] = "\\r"
		elseif b == 9 then
			out[#out + 1] = "\\t"
		elseif b < 32 then
			-- ignora caracteres de controle
		elseif b >= 194 and b <= 223 and i + 1 <= len then
			local b2 = str:byte(i + 1)
			if b2 >= 128 and b2 <= 191 then
				out[#out + 1] = str:sub(i, i + 1)
				i = i + 1
			else
				out[#out + 1] = string.format("\\u%04x", b)
			end
		elseif b >= 128 then
			out[#out + 1] = string.format("\\u%04x", b)
		else
			out[#out + 1] = string.char(b)
		end
		i = i + 1
	end
	return '"' .. table.concat(out) .. '"'
end

local function jsonEncode(val)
	local t = type(val)
	if t == "nil" then
		return "null"
	elseif t == "boolean" then
		return val and "true" or "false"
	elseif t == "number" then
		if val ~= val or val == math.huge or val == -math.huge then
			return "0"
		end
		return tostring(math.floor(val) == val and math.floor(val) or val)
	elseif t == "string" then
		return jsonEscape(val)
	elseif t == "table" then
		local isArray = true
		local maxIdx = 0
		for k, _ in pairs(val) do
			if type(k) ~= "number" or k < 1 or math.floor(k) ~= k then
				isArray = false
				break
			end
			if k > maxIdx then
				maxIdx = k
			end
		end
		local parts = {}
		if isArray and maxIdx > 0 then
			for i = 1, maxIdx do
				parts[i] = jsonEncode(val[i])
			end
			return "[" .. table.concat(parts, ",") .. "]"
		else
			for k, v in pairs(val) do
				if v ~= nil then
					parts[#parts + 1] = jsonEscape(tostring(k)) .. ":" .. jsonEncode(v)
				end
			end
			return "{" .. table.concat(parts, ",") .. "}"
		end
	end
	return "null"
end

local function jsonDecodeFlatObject(str)
	local obj = {}
	if type(str) ~= "string" then
		return obj
	end
	for k, v in str:gmatch('"([^"]+)"%s*:%s*"([^"]*)"') do
		obj[k] = v
	end
	for k, v in str:gmatch('"([^"]+)"%s*:%s*(-?%d+%.?%d*)') do
		if obj[k] == nil then
			obj[k] = tonumber(v)
		end
	end
	for k in str:gmatch('"([^"]+)"%s*:%s*true') do
		obj[k] = true
	end
	for k in str:gmatch('"([^"]+)"%s*:%s*false') do
		obj[k] = false
	end
	return obj
end

local function sendOpcodePayload(player, tbl)
	if not player or not player:isPlayer() or not player.sendExtendedOpcode then
		return false
	end
	return player:sendExtendedOpcode(RewardConfirm.opcode, jsonEncode(tbl))
end

local function buildShuffledOptions(validCode)
	local options = { tostring(validCode) }
	local used = { [tostring(validCode)] = true }
	while #options < 4 do
		local decoy = tostring(math.random(1000, 9999))
		if not used[decoy] then
			used[decoy] = true
			options[#options + 1] = decoy
		end
	end
	for i = #options, 2, -1 do
		local j = math.random(1, i)
		options[i], options[j] = options[j], options[i]
	end
	return options
end

local function cancelEntryTimeout(entryId)
	local ev = RewardConfirm.timeoutEvents[entryId]
	if ev then
		RewardConfirm.timeoutEvents[entryId] = nil
		stopEvent(ev)
	end
end

local function pruneExpired(guid)
	local list = RewardConfirm.pending[guid]
	if not list then
		return {}, {}
	end
	local now = os.time()
	local kept = {}
	local expired = {}
	for i = 1, #list do
		local entry = list[i]
		if entry.expiresAt == 0 or entry.expiresAt > now then
			kept[#kept + 1] = entry
		else
			cancelEntryTimeout(entry.id)
			expired[#expired + 1] = entry
		end
	end
	if #kept == 0 then
		RewardConfirm.pending[guid] = nil
	else
		RewardConfirm.pending[guid] = kept
	end
	return kept, expired
end

local function scheduleEntryTimeout(guid, entry)
	if not entry or not entry.expiresAt or entry.expiresAt <= 0 then
		return
	end
	cancelEntryTimeout(entry.id)
	local delayMs = math.max(1000, (entry.expiresAt - os.time()) * 1000 + 250)
	RewardConfirm.timeoutEvents[entry.id] = addEvent(RewardConfirm.onEntryTimeout, delayMs, guid, entry.id)
end

local function buildEntryPayload(entry)
	if not entry.options or #entry.options < 4 then
		entry.options = buildShuffledOptions(entry.code)
	end
	local remaining = 0
	if entry.expiresAt and entry.expiresAt > 0 then
		remaining = math.max(1, entry.expiresAt - os.time())
	end
	return {
		id = entry.id,
		title = entry.title,
		desc = entry.desc,
		code = entry.code,
		options = entry.options,
		ttlSeconds = entry.ttlSeconds or 0,
		remainingSeconds = remaining
	}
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
			local itemType = ItemType(itemId)
			local defaultCharges = itemType and itemType:getCharges() or 0
			if itemType and not itemType:isStackable() and not itemType:isFluidContainer() and defaultCharges > 0 then
				player:addItem(itemId, count, true, defaultCharges)
			else
				player:addItem(itemId, count)
			end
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

function RewardConfirm.onEntryTimeout(guid, entryId)
	RewardConfirm.timeoutEvents[entryId] = nil
	local kept, expired = pruneExpired(guid)
	local timedOutEntry = nil
	for i = 1, #expired do
		if expired[i].id == entryId then
			timedOutEntry = expired[i]
			break
		end
	end
	if not timedOutEntry then
		return
	end

	local player = Player(guid)
	if not player then
		return
	end

	player:sendCancelMessage(string.format("[ANTI-AFK] O tempo para confirmar '%s' expirou.", timedOutEntry.title))

	if RewardConfirm.clientUsers[player:getId()] then
		local wasActive = (RewardConfirm.activeEntryId[guid] == entryId)
		if wasActive then
			RewardConfirm.activeEntryId[guid] = nil
		end
		if wasActive and #kept > 0 then
			RewardConfirm.openUI(player, kept[1])
		else
			sendOpcodePayload(player, {
				action = "close",
				id = entryId,
				expired = true,
				pendingCount = #kept
			})
		end
	elseif RewardConfirm.activeEntryId[guid] == entryId then
		RewardConfirm.activeEntryId[guid] = nil
		if #kept > 0 then
			RewardConfirm.openModal(player, kept[1])
		end
	end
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
		"%s\n%s%s\n\nPara confirmar que voce NAO esta AFK ou de bot,\nselecione abaixo o codigo [%s] e clique em 'Confirmar'.",
		entry.title,
		entry.desc,
		expireInfo,
		entry.code
	)

	local window = ModalWindow(RewardConfirm.modalId, "Confirmar Recompensa", body)
	local options = buildShuffledOptions(entry.code)
	entry.options = options

	for i = 1, #options do
		window:addChoice(i, "Codigo de confirmacao: " .. options[i])
	end

	window:addButton(RewardConfirm.buttonConfirm, "Confirmar")
	window:setDefaultEnterButton(RewardConfirm.buttonConfirm)
	window:addButton(RewardConfirm.buttonClose, "Depois")
	window:setDefaultEscapeButton(RewardConfirm.buttonClose)
	window:sendToPlayer(player)
	return true
end

function RewardConfirm.openUI(player, entry)
	if not player or not entry then
		return false
	end

	player:registerEvent("RewardConfirmModal")
	player:registerEvent("RewardConfirmOpcode")
	player:registerEvent("RewardConfirmLogout")

	if RewardConfirm.clientUsers[player:getId()] and player.sendExtendedOpcode then
		local guid = player:getGuid()
		local list = pruneExpired(guid)
		RewardConfirm.activeEntryId[guid] = entry.id
		return sendOpcodePayload(player, {
			action = "open",
			entry = buildEntryPayload(entry),
			pendingCount = #list
		})
	end

	return RewardConfirm.openModal(player, entry)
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
				RewardConfirm.openUI(player, list[i])
				return list[i]
			end
		end
	end

	local code = tostring(math.random(1000, 9999))
	local ttl = math.max(0, tonumber(opts.ttlSeconds) or 0)
	local entry = {
		id = RewardConfirm.nextId,
		uniqueKey = opts.uniqueKey,
		source = opts.source or "system",
		title = opts.title or "Recompensa Disponivel",
		desc = opts.desc or "",
		code = code,
		options = buildShuffledOptions(code),
		ttlSeconds = ttl,
		expiresAt = ttl > 0 and (os.time() + ttl) or 0,
		gold = tonumber(opts.gold) or 0,
		items = opts.items,
		storageToMark = opts.storageToMark,
		onConfirm = opts.onConfirm
	}
	RewardConfirm.nextId = RewardConfirm.nextId + 1

	list[#list + 1] = entry
	RewardConfirm.pending[guid] = list
	scheduleEntryTimeout(guid, entry)

	player:sendTextMessage(
		MESSAGE_STATUS_WARNING,
		string.format(
			"[ANTI-AFK] %s! Confirme o codigo na janela exibida na tela para receber.",
			entry.title
		)
	)
	RewardConfirm.openUI(player, entry)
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
		RewardConfirm.openUI(player, list[1])
		player:sendTextMessage(
			MESSAGE_EVENT_ADVANCE,
			string.format("[Recompensa Pendente] Janela reaberta para '%s'.", list[1].title)
		)
		return true
	end

	for i = 1, #list do
		if list[i].code == code then
			local entry = table.remove(list, i)
			cancelEntryTimeout(entry.id)
			if #list == 0 then
				RewardConfirm.pending[guid] = nil
			else
				RewardConfirm.pending[guid] = list
			end
			if RewardConfirm.activeEntryId[guid] == entry.id then
				RewardConfirm.activeEntryId[guid] = nil
			end
			local ok, err = deliverEntry(player, entry)
			if not ok and err then
				player:sendCancelMessage(err)
			end
			if RewardConfirm.clientUsers[player:getId()] then
				if #list > 0 then
					RewardConfirm.openUI(player, list[1])
				else
					sendOpcodePayload(player, {
						action = "close",
						id = entry.id,
						confirmed = true,
						pendingCount = 0
					})
				end
			end
			return ok
		end
	end

	player:sendCancelMessage("Codigo de confirmacao incorreto ou expirado.")
	return false
end

function RewardConfirm.handleExtendedOpcode(player, opcode, buffer)
	if opcode ~= RewardConfirm.opcode then
		return false
	end

	RewardConfirm.clientUsers[player:getId()] = true
	local req = jsonDecodeFlatObject(buffer)
	local action = tostring(req.action or "")
	local guid = player:getGuid()
	local list = pruneExpired(guid)

	if action == "hello" then
		if #list > 0 then
			RewardConfirm.openUI(player, list[1])
		else
			sendOpcodePayload(player, { action = "sync", pendingCount = 0 })
		end
		return true
	end

	if action == "open" then
		if #list > 0 then
			RewardConfirm.openUI(player, list[1])
		else
			sendOpcodePayload(player, { action = "close", expired = true, pendingCount = 0 })
			player:sendCancelMessage("Voce nao possui recompensas pendentes para confirmar.")
		end
		return true
	end

	if action == "dismiss" then
		RewardConfirm.activeEntryId[guid] = nil
		sendOpcodePayload(player, { action = "sync", pendingCount = #list })
		return true
	end

	if action == "confirm" then
		local reqId = tonumber(req.id) or 0
		local submittedCode = string.trim(tostring(req.code or ""))

		if #list == 0 then
			sendOpcodePayload(player, { action = "close", id = reqId, expired = true, pendingCount = 0 })
			player:sendCancelMessage("Esta recompensa expirou ou ja foi resgatada.")
			return true
		end

		local targetIndex = nil
		if reqId > 0 then
			for i = 1, #list do
				if list[i].id == reqId then
					targetIndex = i
					break
				end
			end
		else
			targetIndex = 1
		end

		if not targetIndex then
			player:sendCancelMessage("Esta recompensa expirou ou ja foi resgatada.")
			RewardConfirm.openUI(player, list[1])
			return true
		end

		local entry = list[targetIndex]
		if submittedCode == "" or submittedCode ~= entry.code then
			entry.options = buildShuffledOptions(entry.code)
			sendOpcodePayload(player, {
				action = "retry",
				entry = buildEntryPayload(entry),
				error = "Codigo incorreto! Selecione o codigo [" .. entry.code .. "].",
				pendingCount = #list
			})
			player:sendCancelMessage("Codigo incorreto selecionado! Tente novamente.")
			return true
		end

		table.remove(list, targetIndex)
		cancelEntryTimeout(entry.id)
		if RewardConfirm.activeEntryId[guid] == entry.id then
			RewardConfirm.activeEntryId[guid] = nil
		end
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
			RewardConfirm.openUI(player, list[1])
		else
			sendOpcodePayload(player, {
				action = "close",
				id = entry.id,
				confirmed = true,
				pendingCount = 0
			})
		end
		return true
	end

	return true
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

	local targetEntry = list[targetIndex]
	local chosenCode = targetEntry.options and targetEntry.options[choiceId]
	local isValid = (chosenCode ~= nil and chosenCode == targetEntry.code)
	if not isValid then
		player:sendCancelMessage("Codigo incorreto selecionado! Tente novamente.")
		RewardConfirm.openModal(player, targetEntry)
		return true
	end

	local entry = table.remove(list, targetIndex)
	cancelEntryTimeout(entry.id)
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
		RewardConfirm.openUI(player, list[1])
	end
	return true
end

function RewardConfirm.onLogout(player)
	if not player then
		return true
	end
	RewardConfirm.clientUsers[player:getId()] = nil
	RewardConfirm.activeEntryId[player:getGuid()] = nil
	return true
end
