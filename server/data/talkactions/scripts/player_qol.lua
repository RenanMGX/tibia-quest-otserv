local QOL_COOLDOWN_STORAGE = 79090
local EMPTY_VIAL_IDS = {7634, 7635, 7636}

local function formatGp(n)
	local val = math.floor(tonumber(n) or 0)
	return tostring(val):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")
end

function onSay(player, words, param)
	local cmd = words:lower()

	if cmd == "!stamina" then
		local mins = player:getStamina()
		local h = math.floor(mins / 60)
		local m = mins % 60
		local stateText = "Normal (1.0x XP)"
		if mins > 2400 and player:isPremium() then
			stateText = "Hora Bônus (1.5x XP)"
		elseif mins <= 840 then
			stateText = "Exausto (0.5x XP)"
		end
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			string.format("[Stamina] Atual: %02d:%02d / 42:00 | Status: %s.", h, m, stateText)
		)
		return false
	end

	if cmd == "!share" then
		local level = player:getLevel()
		local minLv = math.max(1, math.floor(level * 2 / 3))
		local maxLv = math.ceil(level * 3 / 2)
		local party = player:getParty()
		local partyInfo = "Você não está em party no momento."
		if party then
			local active = party:isSharedExperienceActive()
			local enabled = party:isSharedExperienceEnabled()
			local vocs = {}
			local distinct = 0
			local leader = party:getLeader()
			if leader then
				local b = leader:getVocation():getBase():getId()
				if b ~= VOCATION_NONE and not vocs[b] then
					vocs[b] = true
					distinct = distinct + 1
				end
			end
			for _, member in ipairs(party:getMembers()) do
				local b = member:getVocation():getBase():getId()
				if b ~= VOCATION_NONE and not vocs[b] then
					vocs[b] = true
					distinct = distinct + 1
				end
			end
			local statusStr = enabled and (active and "ATIVA" or "Habilitada (aguardando faixa/atividade)") or "DESATIVADA"
			local bonusStr = (distinct >= 4) and " | Bônus x4 vocações: ATIVO (2.0x)" or string.format(" | Vocações distintas: %d/4", distinct)
			partyInfo = string.format("Party Shared XP: %s%s.", statusStr, bonusStr)
		end
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			string.format("[Shared XP] Para seu nível (%d), a faixa compatível é Lv %d até %d. %s", level, minLv, maxLv, partyInfo)
		)
		return false
	end

	if cmd == "!guild" or cmd == "!guildinfo" then
		local guild = player:getGuild()
		if not guild then
			player:sendCancelMessage("Você não pertence a nenhuma guilda.")
			return false
		end
		local members = guild:getMembersOnline()
		local names = {}
		for i = 1, math.min(#members, 15) do
			names[#names + 1] = string.format("%s [%d]", members[i]:getName(), members[i]:getLevel())
		end
		local extra = #members > 15 and string.format(" (+%d outros)", #members - 15) or ""
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			string.format(
				"[Guild: %s] Seu rank: %s | Banco da Guild: %s gp | Online (%d): %s%s",
				guild:getName(),
				player:getGuildNick() ~= "" and player:getGuildNick() or (player:getGuildRank() and player:getGuildRank():getName() or "Membro"),
				formatGp(guild:getBankBalance()),
				#members,
				#names > 0 and table.concat(names, ", ") or "Ninguém",
				extra
			)
		)
		return false
	end

	local now = os.time()
	local cd = player:getStorageValue(QOL_COOLDOWN_STORAGE) - now
	if cd > 0 then
		player:sendCancelMessage(string.format("Aguarde %d segundo(s) para usar este comando novamente.", cd))
		return false
	end

	if cmd == "!vials" or cmd == "!flask" then
		local totalSold = 0
		for i = 1, #EMPTY_VIAL_IDS do
			local vid = EMPTY_VIAL_IDS[i]
			local cnt = player:getItemCount(vid)
			if cnt > 0 and player:removeItem(vid, cnt) then
				totalSold = totalSold + cnt
			end
		end
		if totalSold == 0 then
			player:sendCancelMessage("Você não possui frascos de poção vazios na mochila.")
			return false
		end
		local goldEarned = totalSold * 5
		player:setBankBalance(player:getBankBalance() + goldEarned)
		player:setStorageValue(QOL_COOLDOWN_STORAGE, now + 10)
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
		player:sendTextMessage(
			MESSAGE_INFO_DESCR,
			string.format("[Vials] %d frasco(s) vazio(s) reciclado(s) por %s gp (enviado ao banco).", totalSold, formatGp(goldEarned))
		)
		return false
	end

	if cmd == "!bp" or cmd == "!backpack" then
		local price = 20
		if not player:removeMoneyNpc(price) then
			player:sendCancelMessage("Você precisa de 20 gp (mochila ou banco) para comprar uma backpack.")
			return false
		end
		local bp = player:addItem(1988, 1)
		if not bp then
			player:setBankBalance(player:getBankBalance() + price)
			player:sendCancelMessage("Sem espaço ou capacidade para receber a backpack.")
			return false
		end
		player:setStorageValue(QOL_COOLDOWN_STORAGE, now + 10)
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
		player:sendTextMessage(MESSAGE_INFO_DESCR, "Você comprou uma backpack por 20 gp.")
		return false
	end

	return false
end
