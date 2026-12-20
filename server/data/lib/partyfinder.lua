PartyFinder = PartyFinder or {}

PartyFinder.listings = PartyFinder.listings or {}
PartyFinder.viewerFilters = PartyFinder.viewerFilters or {}
PartyFinder.viewerChoices = PartyFinder.viewerChoices or {}

PartyFinder.config = {
	mainModalId = 7830,
	createModalId = 7831,
	listingDurationSeconds = 30 * 60, -- 30 minutos
	requestCooldownSeconds = 15,
	maxNoteLength = 55,
	buttons = {
		join = 1,
		filter = 2,
		announce = 3,
		close = 4
	},
	createButtons = {
		confirm = 1,
		back = 2
	},
	presets = {
		{ activity = "Hunt",  wanted = "ALL",      shareXp = true,  note = "Hunt em grupo (qualquer vocação)" },
		{ activity = "Hunt",  wanted = "ED/RP",    shareXp = true,  note = "Hunt em grupo (procurando ED/RP)" },
		{ activity = "Hunt",  wanted = "EK/ED",    shareXp = true,  note = "Hunt em grupo (procurando EK/ED)" },
		{ activity = "Hunt",  wanted = "EK/ED/MS/RP", shareXp = true, note = "Hunt x4 (Team Hunt completa)" },
		{ activity = "Quest", wanted = "ALL",      shareXp = true,  note = "Quest em grupo" },
		{ activity = "Boss",  wanted = "ALL",      shareXp = false, note = "Grupo para Boss" }
	}
}

PartyFinder.requestCooldowns = PartyFinder.requestCooldowns or {}

local VOCATION_MAP = {
	[0] = { short = "Rook", group = "ROOK" },
	[1] = { short = "S",    group = "MS" },
	[2] = { short = "D",    group = "ED" },
	[3] = { short = "P",    group = "RP" },
	[4] = { short = "K",    group = "EK" },
	[5] = { short = "MS",   group = "MS" },
	[6] = { short = "ED",   group = "ED" },
	[7] = { short = "RP",   group = "RP" },
	[8] = { short = "EK",   group = "EK" },
	[11] = { short = "AA",  group = "MS" },
	[12] = { short = "VW",  group = "MS" },
	[13] = { short = "SH",  group = "ED" },
	[14] = { short = "GS",  group = "ED" },
	[15] = { short = "SM",  group = "RP" },
	[16] = { short = "VG",  group = "RP" },
	[17] = { short = "WB",  group = "EK" },
	[18] = { short = "BT",  group = "EK" }
}

function PartyFinder.getVocationInfo(player)
	local vocId = player:getVocation():getId()
	return VOCATION_MAP[vocId] or { short = "Adv", group = "ALL" }
end

function PartyFinder.getSharedRange(level)
	local minLv = math.max(8, math.floor(level * 2 / 3))
	local maxLv = math.ceil(level * 3 / 2)
	return minLv, maxLv
end

function PartyFinder.normalizeWanted(raw)
	local text = string.trim(raw or ""):upper()
	if text == "" or text == "ALL" or text == "TODOS" or text == "QUALQUER" then
		return "ALL"
	end

	local found = {}
	local order = {"EK", "ED", "MS", "RP"}
	local aliases = {
		EK = {"EK", "KNIGHT", "KINA", "BLOCKER"},
		ED = {"ED", "DRUID", "HEALER", "SIO"},
		MS = {"MS", "SORCERER", "SORC", "MAGE"},
		RP = {"RP", "PALADIN", "PALLY", "PALA"}
	}

	for _, key in ipairs(order) do
		for _, alias in ipairs(aliases[key]) do
			if text:find(alias, 1, true) then
				found[#found + 1] = key
				break
			end
		end
	end

	if #found == 0 or #found == 4 then
		return #found == 4 and "EK/ED/MS/RP" or "ALL"
	end
	return table.concat(found, "/")
end

function PartyFinder.normalizeActivity(raw)
	local text = string.trim(raw or ""):lower()
	if text == "quest" or text == "quests" then
		return "Quest"
	elseif text == "boss" or text == "bosses" then
		return "Boss"
	elseif text == "hunt" or text == "hunts" or text == "xp" then
		return "Hunt"
	end
	return nil
end

function PartyFinder.pruneListings()
	local now = os.time()
	for guid, listing in pairs(PartyFinder.listings) do
		local owner = Player(listing.playerId)
		if not owner or listing.expiresAt <= now then
			PartyFinder.listings[guid] = nil
		else
			listing.level = owner:getLevel()
			listing.name = owner:getName()
		end
	end
end

function PartyFinder.isCompatible(player, listing)
	local level = player:getLevel()
	if level < listing.minLevel or level > listing.maxLevel then
		return false
	end

	if listing.wanted == "ALL" or listing.wanted == "EK/ED/MS/RP" then
		return true
	end

	local vocGroup = PartyFinder.getVocationInfo(player).group
	return listing.wanted:find(vocGroup, 1, true) ~= nil
end

function PartyFinder.createListing(player, activity, wanted, note, shareXp, minLevel, maxLevel)
	PartyFinder.pruneListings()

	local level = player:getLevel()
	local defaultMin, defaultMax = PartyFinder.getSharedRange(level)
	local vocInfo = PartyFinder.getVocationInfo(player)

	local cleanNote = string.trim(note or "")
	if #cleanNote > PartyFinder.config.maxNoteLength then
		cleanNote = cleanNote:sub(1, PartyFinder.config.maxNoteLength)
	end
	if cleanNote == "" then
		cleanNote = activity .. " em grupo"
	end

	local guid = player:getGuid()
	local now = os.time()
	local listing = {
		guid = guid,
		playerId = player:getId(),
		name = player:getName(),
		level = level,
		vocationShort = vocInfo.short,
		vocationGroup = vocInfo.group,
		activity = activity or "Hunt",
		wanted = PartyFinder.normalizeWanted(wanted),
		shareXp = (shareXp ~= false),
		minLevel = math.max(1, tonumber(minLevel) or defaultMin),
		maxLevel = math.max(tonumber(minLevel) or defaultMin, tonumber(maxLevel) or defaultMax),
		note = cleanNote,
		createdAt = now,
		expiresAt = now + PartyFinder.config.listingDurationSeconds
	}

	PartyFinder.listings[guid] = listing

	local shareLabel = listing.shareXp and "Share XP: ON" or "Share XP: OFF"
	player:sendTextMessage(
		MESSAGE_EVENT_ADVANCE,
		string.format("[Party Finder] Anúncio publicado! [%s] %s (%s %d) | Procura: %s | Lv %d-%d | %s | %s",
			listing.activity, listing.name, listing.vocationShort, listing.level,
			listing.wanted, listing.minLevel, listing.maxLevel, shareLabel, listing.note
		)
	)
	return listing
end

function PartyFinder.removeListing(player, silent)
	local guid = player:getGuid()
	if not PartyFinder.listings[guid] then
		if not silent then
			player:sendCancelMessage("Você não possui nenhum anúncio ativo no Party Finder.")
		end
		return false
	end

	PartyFinder.listings[guid] = nil
	if not silent then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Party Finder] Seu anúncio foi removido.")
	end
	return true
end

function PartyFinder.getSortedListings(viewer, filterMode)
	PartyFinder.pruneListings()

	local list = {}
	for _, listing in pairs(PartyFinder.listings) do
		local include = true
		if filterMode == "ME" then
			include = (listing.guid == viewer:getGuid()) or PartyFinder.isCompatible(viewer, listing)
		elseif filterMode and filterMode ~= "ALL" then
			include = (listing.wanted == "ALL" or listing.wanted:find(filterMode, 1, true) ~= nil or listing.vocationGroup == filterMode)
		end

		if include then
			list[#list + 1] = listing
		end
	end

	table.sort(list, function(a, b)
		local compA = PartyFinder.isCompatible(viewer, a) and 1 or 0
		local compB = PartyFinder.isCompatible(viewer, b) and 1 or 0
		if compA ~= compB then
			return compA > compB
		end
		return a.createdAt > b.createdAt
	end)

	return list
end

function PartyFinder.requestJoin(viewer, targetGuid)
	PartyFinder.pruneListings()

	local listing = PartyFinder.listings[targetGuid]
	if not listing then
		viewer:sendCancelMessage("Este anúncio não está mais disponível.")
		return false
	end

	if listing.guid == viewer:getGuid() then
		viewer:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Party Finder] Este é o seu próprio anúncio. Use o botão 'Remover' ou !lfg remove para encerrá-lo.")
		return false
	end

	local target = Player(listing.playerId)
	if not target then
		PartyFinder.listings[targetGuid] = nil
		viewer:sendCancelMessage("O jogador deste anúncio saiu do jogo.")
		return false
	end

	local viewerGuid = viewer:getGuid()
	local now = os.time()
	local cdKey = viewerGuid .. ":" .. targetGuid
	local lastReq = PartyFinder.requestCooldowns[cdKey] or 0
	if now - lastReq < PartyFinder.config.requestCooldownSeconds then
		viewer:sendCancelMessage("Aguarde alguns segundos antes de enviar outro pedido para " .. target:getName() .. ".")
		return false
	end
	PartyFinder.requestCooldowns[cdKey] = now

	local viewerVoc = PartyFinder.getVocationInfo(viewer).short
	local viewerParty = viewer:getParty()
	local targetParty = target:getParty()

	-- Se o viewer ja e lider de party e o anunciante nao esta em party, envia convite direto!
	if viewerParty and viewerParty:getLeader():getId() == viewer:getId() and not targetParty then
		viewerParty:addInvite(target)
		viewer:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("[Party Finder] Convite de party enviado para %s (%s %d)!", target:getName(), listing.vocationShort, listing.level))
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Party Finder] %s (%s %d) convidou você para a party dele!", viewer:getName(), viewerVoc, viewer:getLevel()))
		return true
	end

	-- Se o anunciante ja e lider de party e o viewer nao esta em party, avisa o lider
	if targetParty and targetParty:getLeader():getId() == target:getId() and not viewerParty then
		viewer:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("[Party Finder] Pedido enviado para %s (%s %d)!", target:getName(), listing.vocationShort, listing.level))
		target:sendTextMessage(
			MESSAGE_EVENT_ADVANCE,
			string.format("[Party Finder] %s (%s %d) quer entrar no seu grupo (%s)! Digite !lfg invite %s para convidar.",
				viewer:getName(), viewerVoc, viewer:getLevel(), listing.note, viewer:getName()
			)
		)
		return true
	end

	-- Caso nenhum dos dois esteja em party ainda
	viewer:sendTextMessage(
		MESSAGE_STATUS_CONSOLE_BLUE,
		string.format("[Party Finder] Interesse enviado para %s (%s %d)! Você também pode mandar mensagem privada ou convidá-lo para party.", target:getName(), listing.vocationShort, listing.level)
	)
	target:sendTextMessage(
		MESSAGE_EVENT_ADVANCE,
		string.format("[Party Finder] %s (%s %d) quer formar grupo com você (%s)! Mande PM ou convide-o para party.",
			viewer:getName(), viewerVoc, viewer:getLevel(), listing.note
		)
	)
	return true
end

function PartyFinder.openMainWindow(player)
	if ServerModals and ServerModals.isClient(player) then return ServerModals.openTab(player, "lfg") end
	local guid = player:getGuid()
	local filterMode = PartyFinder.viewerFilters[guid] or "ALL"
	local listings = PartyFinder.getSortedListings(player, filterMode)
	local hasOwn = PartyFinder.listings[guid] ~= nil

	local filterLabel = filterMode == "ME" and "Compatíveis comigo" or (filterMode == "ALL" and "Todos" or ("Vocação: " .. filterMode))
	local header = string.format(
		"Anúncios ativos: %d | Filtro: %s\nDica: use '!lfg add Hunt, ED/RP, Local' para anúncio personalizado.",
		#listings, filterLabel
	)

	local window = ModalWindow(PartyFinder.config.mainModalId, "Party Finder / LFG", header)

	local choiceMap = {}
	if #listings == 0 then
		window:addChoice(0, "Nenhum grupo encontrado neste filtro. Clique em Anunciar!")
	else
		for i = 1, math.min(#listings, 25) do
			local l = listings[i]
			choiceMap[i] = l.guid
			local tag = PartyFinder.isCompatible(player, l) and "[OK] " or ""
			local shareTag = l.shareXp and "XP" or "NoXP"
			local text = string.format(
				"%s[%s] %s (%s %d) | %s | Lv %d-%d (%s) | %s",
				tag, l.activity, l.name, l.vocationShort, l.level, l.wanted, l.minLevel, l.maxLevel, shareTag, l.note
			)
			window:addChoice(i, text)
		end
	end
	PartyFinder.viewerChoices[guid] = choiceMap

	if #listings > 0 then
		window:addButton(PartyFinder.config.buttons.join, "Pedir Grupo")
	end
	window:addButton(PartyFinder.config.buttons.filter, filterMode == "ME" and "Ver Todos" or "Filtrar p/ Mim")
	window:addButton(PartyFinder.config.buttons.announce, hasOwn and "Remover Meu" or "Anunciar")
	window:addButton(PartyFinder.config.buttons.close, "Fechar")

	window:setDefaultEnterButton(#listings > 0 and PartyFinder.config.buttons.join or PartyFinder.config.buttons.announce)
	window:setDefaultEscapeButton(PartyFinder.config.buttons.close)
	window:sendToPlayer(player)
end

function PartyFinder.openCreateWindow(player)
	local level = player:getLevel()
	local minLv, maxLv = PartyFinder.getSharedRange(level)
	local vocShort = PartyFinder.getVocationInfo(player).short

	local header = string.format(
		"Seu personagem: %s (Lv %d) | Faixa Shared XP: Lv %d-%d\nEscolha um modelo rápido (ou use '!lfg add Hunt, ED/RP, Local'):",
		vocShort, level, minLv, maxLv
	)

	local window = ModalWindow(PartyFinder.config.createModalId, "Criar Anúncio - Party Finder", header)
	for i = 1, #PartyFinder.config.presets do
		local p = PartyFinder.config.presets[i]
		local shareText = p.shareXp and "Shared XP" or "Sem Shared XP"
		window:addChoice(i, string.format("[%s] Procura: %s | %s - %s", p.activity, p.wanted, shareText, p.note))
	end

	window:addButton(PartyFinder.config.createButtons.confirm, "Publicar")
	window:addButton(PartyFinder.config.createButtons.back, "Voltar")
	window:setDefaultEnterButton(PartyFinder.config.createButtons.confirm)
	window:setDefaultEscapeButton(PartyFinder.config.createButtons.back)
	window:sendToPlayer(player)
end
