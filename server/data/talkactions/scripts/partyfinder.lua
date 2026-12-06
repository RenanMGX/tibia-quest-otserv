local function sendHelp(player)
	local lines = {
		"=== Party Finder / LFG ===",
		"  !lfg (ou !party) - Abre o painel interativo de grupos",
		"  !lfg add <atividade>, <vocações>, <descrição> - Publica anúncio personalizado",
		"     Ex: !lfg add Hunt, ED/RP, Asura Palace",
		"     Ex: !lfg add Quest, ALL, Inquisition",
		"  !lfg remove - Remove seu anúncio ativo",
		"  !lfg range <min> <max> - Altera a faixa de nível do seu anúncio",
		"  !lfg share - Liga/desliga Shared XP no seu anúncio (e na party se for líder)",
		"  !lfg filter <ek|ed|ms|rp|me|all> - Filtra os anúncios e abre o painel",
		"  !lfg invite <jogador> - Convida o jogador para sua party (se você for líder)",
		"  !lfg list - Lista os grupos ativos no chat"
	}
	for i = 1, #lines do
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, lines[i])
	end
end

local function sendList(player)
	local listings = PartyFinder.getSortedListings(player, "ALL")
	if #listings == 0 then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Party Finder] Nenhum anúncio ativo no momento. Use !lfg para criar o seu!")
		return
	end

	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("=== Party Finder (%d grupo(s) ativo(s)) ===", #listings))
	for i = 1, #listings do
		local l = listings[i]
		local shareTag = l.shareXp and "Share ON" or "Share OFF"
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			string.format("  [%s] %s (%s %d) | Procura: %s | Lv %d-%d | %s | %s",
				l.activity, l.name, l.vocationShort, l.level, l.wanted, l.minLevel, l.maxLevel, shareTag, l.note
			)
		)
	end
end

function onSay(player, words, param)
	if not PartyFinder or (SystemToggles and not SystemToggles.isEnabled("party_finder")) then
		player:sendCancelMessage("O Party Finder está temporariamente desativado pela administração.")
		return false
	end

	local cleaned = string.trim(param or "")
	if cleaned == "" then
		PartyFinder.openMainWindow(player)
		return false
	end

	local spacePos = cleaned:find("%s+")
	local action = (spacePos and cleaned:sub(1, spacePos - 1) or cleaned):lower()
	local arg = spacePos and string.trim(cleaned:sub(spacePos + 1)) or ""

	if action == "help" or action == "ajuda" then
		sendHelp(player)
		return false
	end

	if action == "list" or action == "lista" then
		sendList(player)
		return false
	end

	if action == "remove" or action == "remover" or action == "off" or action == "cancel" or action == "cancelar" then
		PartyFinder.removeListing(player, false)
		return false
	end

	if action == "add" or action == "anunciar" or action == "create" or action == "criar" then
		if arg == "" then
			PartyFinder.openCreateWindow(player)
			return false
		end

		local parts = string.split(arg, ",")
		local activity = "Hunt"
		local wanted = "ALL"
		local note = arg

		if #parts >= 3 then
			activity = PartyFinder.normalizeActivity(parts[1]) or "Hunt"
			wanted = parts[2]
			note = table.concat(parts, ",", 3)
		elseif #parts == 2 then
			local maybeAct = PartyFinder.normalizeActivity(parts[1])
			if maybeAct then
				activity = maybeAct
				note = parts[2]
			else
				wanted = parts[1]
				note = parts[2]
			end
		end

		PartyFinder.createListing(player, activity, wanted, note, true)
		return false
	end

	if action == "range" or action == "level" or action == "nivel" then
		local listing = PartyFinder.listings[player:getGuid()]
		if not listing then
			player:sendCancelMessage("Crie um anúncio primeiro com !lfg antes de alterar a faixa de nível.")
			return false
		end
		local minStr, maxStr = arg:match("(%d+)%D+(%d+)")
		local minLv, maxLv = tonumber(minStr), tonumber(maxStr)
		if not minLv or not maxLv or minLv < 1 or maxLv < minLv then
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Party Finder] Uso: !lfg range <min> <max>. Exemplo: !lfg range 100 220")
			return false
		end
		listing.minLevel = minLv
		listing.maxLevel = maxLv
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("[Party Finder] Faixa de nível atualizada para Lv %d-%d.", minLv, maxLv))
		return false
	end

	if action == "share" or action == "shared" then
		local listing = PartyFinder.listings[player:getGuid()]
		local party = player:getParty()
		local changed = false

		if listing then
			listing.shareXp = not listing.shareXp
			changed = true
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Party Finder] Shared XP no anúncio: " .. (listing.shareXp and "ATIVADO" or "DESATIVADO") .. ".")
		end

		if party and party:getLeader():getId() == player:getId() then
			local newState = not party:isSharedExperienceEnabled()
			party:setSharedExperience(newState)
			changed = true
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Party Finder] Shared Experience da party: " .. (newState and "ATIVADO" or "DESATIVADO") .. ".")
		end

		if not changed then
			player:sendCancelMessage("Crie um anúncio com !lfg ou seja líder de uma party para alternar o Shared XP.")
		end
		return false
	end

	if action == "filter" or action == "filtro" then
		local f = arg:upper()
		if f == "" or f == "ME" or f == "EU" then
			PartyFinder.viewerFilters[player:getGuid()] = "ME"
		elseif f == "ALL" or f == "TODOS" then
			PartyFinder.viewerFilters[player:getGuid()] = "ALL"
		elseif f == "EK" or f == "ED" or f == "MS" or f == "RP" then
			PartyFinder.viewerFilters[player:getGuid()] = f
		else
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Party Finder] Filtros válidos: ek, ed, ms, rp, me ou all.")
			return false
		end
		PartyFinder.openMainWindow(player)
		return false
	end

	if action == "invite" or action == "convidar" then
		if arg == "" then
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Party Finder] Uso: !lfg invite <nome do jogador>.")
			return false
		end
		local target = Player(arg)
		if not target then
			player:sendCancelMessage("Jogador '" .. arg .. "' não está online.")
			return false
		end
		if target:getId() == player:getId() then
			player:sendCancelMessage("Você não pode convidar a si mesmo.")
			return false
		end
		local party = player:getParty()
		if not party then
			player:sendCancelMessage("Crie uma party primeiro (clique com botão direito em um jogador -> Invite to Party) ou peça para ele te convidar.")
			return false
		end
		if party:getLeader():getId() ~= player:getId() then
			player:sendCancelMessage("Apenas o líder da party pode enviar convites.")
			return false
		end
		if target:getParty() then
			player:sendCancelMessage(target:getName() .. " já está em uma party.")
			return false
		end
		party:addInvite(target)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Party Finder] Convite de party enviado para " .. target:getName() .. ".")
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Party Finder] " .. player:getName() .. " convidou você para a party!")
		return false
	end

	sendHelp(player)
	return false
end
