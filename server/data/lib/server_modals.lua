-- Camada unificada ExtendedOpcode (Opcode 60) para janelas legadas de talkactions
-- Elimina interferencia do bot e repagina !daily, !lfg, !eventshop, !comandos e !tutorial
ServerModals = ServerModals or {
	opcode = 60,
	clientUsers = {}
}
ServerModals.opcode = 60
ServerModals.clientUsers = ServerModals.clientUsers or {}

function ServerModals.isClient(player)
	return player ~= nil and ServerModals.clientUsers[player:getId()] == true and OpcodeJson ~= nil
end

local function buildDailyState(player)
	if not DailyReward then return {} end
	local status = DailyReward.getStatus(player)
	local xpRem, xpPct = DailyReward.getXpBoostRemaining(player)
	local skillRem, skillPct = DailyReward.getSkillBoostRemaining(player)
	local days = {}
	for d = 1, 7 do
		local info = DailyReward.config.days[d]
		local state = "upcoming"
		if status.canClaim and d == status.dayInCycle then
			state = "today"
		elseif (not status.canClaim and d <= status.dayInCycle) or (status.canClaim and d < status.dayInCycle) then
			state = "done"
		end
		days[#days + 1] = {
			day = d,
			title = info.title,
			desc = info.shortDesc,
			state = state
		}
	end
	return {
		canClaim = status.canClaim,
		currentStreak = status.currentStreak,
		bestStreak = status.bestStreak,
		totalClaims = status.totalClaims,
		nextResetText = DailyReward.formatDuration(DailyReward.getSecondsUntilReset()),
		xpBoostText = xpRem > 0 and string.format("+%d%% (%s)", xpPct, DailyReward.formatDuration(xpRem)) or "Inativo",
		skillBoostText = skillRem > 0 and string.format("+%d%% (%s)", skillPct, DailyReward.formatDuration(skillRem)) or "Inativo",
		days = days
	}
end

local function buildLfgState(player)
	if not PartyFinder then return {} end
	local guid = player:getGuid()
	local filterMode = PartyFinder.viewerFilters[guid] or "ALL"
	local raw = PartyFinder.getSortedListings(player, filterMode)
	local listings = {}
	for i = 1, math.min(#raw, 30) do
		local l = raw[i]
		listings[#listings + 1] = {
			guid = l.guid,
			name = l.name,
			level = l.level,
			vocation = l.vocationShort,
			activity = l.activity,
			wanted = l.wanted,
			minLevel = l.minLevel,
			maxLevel = l.maxLevel,
			shareXp = l.shareXp,
			note = l.note,
			compatible = PartyFinder.isCompatible(player, l),
			isMine = (l.guid == guid)
		}
	end
	local presets = {}
	for i = 1, #PartyFinder.config.presets do
		local p = PartyFinder.config.presets[i]
		presets[#presets + 1] = {
			index = i,
			activity = p.activity,
			wanted = p.wanted,
			shareXp = p.shareXp,
			note = p.note
		}
	end
	local minLv, maxLv = PartyFinder.getSharedRange(player:getLevel())
	return {
		filterMode = filterMode,
		hasOwn = PartyFinder.listings[guid] ~= nil,
		sharedRange = string.format("Lv %d-%d", minLv, maxLv),
		listings = listings,
		presets = presets
	}
end

local function buildEventShopState(player)
	if not EventShop then return {} end
	local tokens = player:getItemCount(EventShop.config.tokenId)
	local items = {}
	for i = 1, #EventShop.config.items do
		local it = EventShop.config.items[i]
		items[#items + 1] = {
			index = i,
			id = it.id,
			clientId = OpcodeJson.getClientId(it.id),
			count = it.count,
			cost = it.cost,
			name = it.name,
			desc = it.desc,
			canAfford = tokens >= it.cost
		}
	end
	return {
		tokens = tokens,
		items = items
	}
end

local function buildCommandsState(player)
	if not HelpCommands then return {} end
	local roleLevel = (StaffRoles and StaffRoles.getRole(player)) or (player:getGroup() and player:getGroup():getId() or 1)
	local roleLabel = (StaffRoles and StaffRoles.getRoleName(roleLevel)) or "Player"
	local raw = HelpCommands.loadCommandsForRole(roleLevel)
	local list = {}
	for i = 1, #raw do
		local c = raw[i]
		list[#list + 1] = {
			word = c.word,
			required = c.required,
			roleLabel = (StaffRoles and StaffRoles.getRoleName(c.required)) or "Player",
			desc = c.description
		}
	end
	return {
		roleLevel = roleLevel,
		roleLabel = roleLabel,
		commands = list
	}
end

local function buildTutorialState(player)
	if not RookgaardTutorial then return {} end
	local topics = {}
	for i = 1, #RookgaardTutorial.topics do
		local t = RookgaardTutorial.topics[i]
		topics[#topics + 1] = {
			index = i,
			title = t.title,
			body = t.body
		}
	end
	return {
		level = player:getLevel(),
		vocation = player:getVocation():getName(),
		topics = topics
	}
end

function ServerModals.sendTab(player, tab, isOpen, feedbackMsg, okFlag)
	if not ServerModals.isClient(player) then
		return false
	end
	tab = tostring(tab or "daily")
	local data = {
		action = isOpen and "open" or "state",
		tab = tab,
		ok = okFlag ~= false,
		feedback = feedbackMsg or ""
	}
	if tab == "daily" then
		data.daily = buildDailyState(player)
	elseif tab == "lfg" then
		data.lfg = buildLfgState(player)
	elseif tab == "eventshop" then
		data.eventshop = buildEventShopState(player)
	elseif tab == "commands" then
		data.commands = buildCommandsState(player)
	elseif tab == "tutorial" then
		data.tutorial = buildTutorialState(player)
	end
	return OpcodeJson.send(player, ServerModals.opcode, data)
end

function ServerModals.openTab(player, tab)
	return ServerModals.sendTab(player, tab, true, "", true)
end

function ServerModals.handleExtendedOpcode(player, opcode, buffer)
	if opcode ~= ServerModals.opcode then
		return false
	end
	ServerModals.clientUsers[player:getId()] = true
	local req = OpcodeJson and OpcodeJson.decodeFlat(buffer) or {}
	local action = tostring(req.action or "")
	local tab = tostring(req.tab or "daily")

	if action == "hello" then
		return true
	end

	if action == "open" or action == "refresh" then
		ServerModals.sendTab(player, tab, action == "open", "", true)
		return true
	end

	if tab == "daily" and action == "claim" and DailyReward then
		if SystemToggles and not SystemToggles.isEnabled("daily_reward") then
			ServerModals.sendTab(player, "daily", false, "Daily Reward desativado pela administração.", false)
			return true
		end
		local ok, msg = DailyReward.claim(player)
		ServerModals.sendTab(player, "daily", false, msg or "", ok)
		return true
	end

	if tab == "lfg" and PartyFinder then
		local guid = player:getGuid()
		if action == "filter" then
			local cur = PartyFinder.viewerFilters[guid] or "ALL"
			PartyFinder.viewerFilters[guid] = (cur == "ME") and "ALL" or "ME"
			ServerModals.sendTab(player, "lfg", false, "Filtro atualizado.", true)
		elseif action == "join" then
			local ok = PartyFinder.requestJoin(player, tonumber(req.targetGuid) or 0)
			ServerModals.sendTab(player, "lfg", false, ok and "Pedido de grupo enviado!" or "Não foi possível solicitar entrada.", ok)
		elseif action == "remove" then
			local ok = PartyFinder.removeListing(player, false)
			ServerModals.sendTab(player, "lfg", false, ok and "Anúncio removido." or "Você não possui anúncio ativo.", ok)
		elseif action == "createPreset" then
			local p = PartyFinder.config.presets[tonumber(req.presetIndex) or 0]
			if p then
				PartyFinder.createListing(player, p.activity, p.wanted, p.note, p.shareXp)
				ServerModals.sendTab(player, "lfg", false, "Anúncio publicado!", true)
			end
		elseif action == "createCustom" then
			local act = PartyFinder.normalizeActivity(req.activity) or "Hunt"
			local wanted = tostring(req.wanted or "ALL")
			local note = tostring(req.note or "")
			PartyFinder.createListing(player, act, wanted, note, req.shareXp ~= false)
			ServerModals.sendTab(player, "lfg", false, "Anúncio personalizado publicado!", true)
		end
		return true
	end

	if tab == "eventshop" and action == "buy" and EventShop then
		local ok, err = EventShop.buyItem(player, tonumber(req.index) or 0)
		ServerModals.sendTab(player, "eventshop", false, ok and "Troca realizada com sucesso!" or (err or "Falha na troca."), ok)
		return true
	end

	return true
end

function ServerModals.onLogout(player)
	if player then
		ServerModals.clientUsers[player:getId()] = nil
	end
	return true
end
