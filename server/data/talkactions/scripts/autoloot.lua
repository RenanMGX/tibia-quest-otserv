local function formatStatus(flag)
	return flag and "ATIVADO" or "DESATIVADO"
end

local function sendHelp(player)
	local items = AutoLoot.getList(player)
	local maxSlots = AutoLoot.getMaxSlots(player)

	local lines = {
		"=== Sistema de AutoLoot ===",
		string.format("Status: %s | Moedas: %s | Avisos: %s | Efeito: %s | Lista: %d/%d",
			formatStatus(AutoLoot.isEnabled(player)),
			formatStatus(AutoLoot.isGoldEnabled(player)),
			formatStatus(AutoLoot.isMessagesEnabled(player)),
			formatStatus(AutoLoot.isEffectEnabled(player)),
			#items,
			maxSlots
		),
		"Comandos disponíveis:",
		"  !autoloot (ou !autoloot menu) - Abre a janela gráfica",
		"  !autoloot on / off - Liga ou desliga o AutoLoot",
		"  !autoloot add <nome ou id> - Adiciona um item na lista",
		"  !autoloot remove <nome ou id> - Remove um item da lista",
		"  !autoloot list - Mostra sua lista e configurações",
		"  !autoloot limit <item>, <qtd> - Define limite máximo no inventário (0 = sem limite)",
		"  !autoloot clear - Limpa todos os itens da sua lista",
		"  !autoloot gold - Liga/desliga coleta automática de moedas",
		"  !autoloot msg - Liga/desliga mensagens de coleta no chat",
		"  !autoloot effect - Liga/desliga efeito visual no corpo",
		"  !autoloot help - Mostra esta lista de comandos no chat"
	}

	for i = 1, #lines do
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, lines[i])
	end
end

local function sendList(player)
	local items = AutoLoot.getList(player)
	local maxSlots = AutoLoot.getMaxSlots(player)

	player:sendTextMessage(
		MESSAGE_STATUS_CONSOLE_BLUE,
		string.format("[AutoLoot] Status: %s | Moedas: %s | Avisos: %s | Efeito: %s | Itens: %d/%d",
			formatStatus(AutoLoot.isEnabled(player)),
			formatStatus(AutoLoot.isGoldEnabled(player)),
			formatStatus(AutoLoot.isMessagesEnabled(player)),
			formatStatus(AutoLoot.isEffectEnabled(player)),
			#items,
			maxSlots
		)
	)

	if #items == 0 then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Sua lista está vazia. Use !autoloot para abrir o menu ou !autoloot add <nome ou id>.")
		return
	end

	local limitsMap = AutoLoot.getLimitsMap(player)
	local formatted = {}
	for i = 1, #items do
		local itemId = items[i]
		local itemType = ItemType(itemId)
		local name = (itemType and itemType:getName() ~= "") and itemType:getName() or ("ID " .. itemId)
		local lim = limitsMap[itemId]
		local limStr = lim and ("Máx: " .. lim) or "Sem limite"
		formatted[#formatted + 1] = string.format("%s (%d) [%s]", name, itemId, limStr)
	end

	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Itens: " .. table.concat(formatted, ", ") .. ".")
end

local function parseCommand(param)
	local cleaned = string.trim(param or "")
	if cleaned == "" then
		return "", ""
	end

	local commaPos = cleaned:find(",", 1, true)
	local spacePos = cleaned:find("%s+")

	local sepPos = nil
	if commaPos and (not spacePos or commaPos < spacePos) then
		sepPos = commaPos
	elseif spacePos then
		sepPos = spacePos
	end

	if not sepPos then
		return cleaned:lower(), ""
	end

	local action = string.trim(cleaned:sub(1, sepPos - 1)):lower()
	local arg = string.trim(cleaned:sub(sepPos + 1))
	if arg:sub(1, 1) == "," then
		arg = string.trim(arg:sub(2))
	end
	return action, arg
end

function onSay(player, words, param)
	if not AutoLoot or (SystemToggles and not SystemToggles.isEnabled("autoloot")) then
		player:sendCancelMessage("O sistema de AutoLoot está temporariamente desativado pela administração.")
		return false
	end

	local action, arg = parseCommand(param)

	if action == "" or action == "menu" or action == "gui" or action == "ui" or action == "janela" then
		AutoLoot.openUI(player)
		return false
	end

	if action == "modal" then
		AutoLoot.openMainWindow(player)
		return false
	end

	if action == "help" or action == "ajuda" then
		sendHelp(player)
		return false
	end

	if action == "on" or action == "ativar" or action == "ligar" then
		AutoLoot.setEnabled(player, true)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Sistema ATIVADO.")
		AutoLoot.syncClientIfActive(player, "AutoLoot ATIVADO.", true)
		return false
	end

	if action == "off" or action == "desativar" or action == "desligar" then
		AutoLoot.setEnabled(player, false)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Sistema DESATIVADO.")
		AutoLoot.syncClientIfActive(player, "AutoLoot DESATIVADO.", true)
		return false
	end

	if action == "add" or action == "adicionar" then
		if arg == "" then
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Uso: !autoloot add <nome do item ou ID>. Exemplo: !autoloot add dragon shield")
			return false
		end
		local ok, msg = AutoLoot.addItem(player, arg)
		if ok then
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] " .. msg)
		else
			player:sendCancelMessage(msg)
		end
		AutoLoot.syncClientIfActive(player, msg, ok)
		return false
	end

	if action == "remove" or action == "remover" or action == "del" or action == "rm" then
		if arg == "" then
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Uso: !autoloot remove <nome do item ou ID>. Exemplo: !autoloot remove dragon shield")
			return false
		end
		local ok, msg = AutoLoot.removeItem(player, arg)
		if ok then
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] " .. msg)
		else
			player:sendCancelMessage(msg)
		end
		AutoLoot.syncClientIfActive(player, msg, ok)
		return false
	end

	if action == "list" or action == "lista" or action == "show" then
		sendList(player)
		return false
	end

	if action == "limit" or action == "limite" or action == "max" then
		local parts = string.split(arg, ",")
		local itemQuery = parts[1] and string.trim(parts[1]) or ""
		local qtyRaw = parts[2] and string.trim(parts[2]):lower() or ""
		if itemQuery == "" or qtyRaw == "" then
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Uso: !autoloot limit <nome ou ID>, <quantidade> (use 0 para sem limite). Ex: !autoloot limit meat, 10")
			return false
		end
		local qty = (qtyRaw == "off" or qtyRaw == "none" or qtyRaw == "ilimitado") and 0 or tonumber(qtyRaw)
		if qty == nil then
			player:sendCancelMessage("Quantidade inválida. Informe um número (ou 0 para remover o limite).")
			return false
		end
		local ok, msg = AutoLoot.setItemLimit(player, itemQuery, qty)
		if ok then
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] " .. msg)
		else
			player:sendCancelMessage(msg)
		end
		AutoLoot.syncClientIfActive(player, msg, ok)
		return false
	end

	if action == "clear" or action == "limpar" then
		local removed = AutoLoot.clearList(player)
		local msg = string.format("Lista limpa (%d item(ns) removido(s)).", removed)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] " .. msg)
		AutoLoot.syncClientIfActive(player, msg, true)
		return false
	end

	if action == "gold" or action == "money" or action == "moedas" then
		local newState = not AutoLoot.isGoldEnabled(player)
		AutoLoot.setGoldEnabled(player, newState)
		if newState then
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Coleta automática de moedas (gold, platinum e crystal) ATIVADA.")
		else
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Coleta automática de moedas DESATIVADA.")
		end
		AutoLoot.syncClientIfActive(player, "Coleta de moedas " .. formatStatus(newState) .. ".", true)
		return false
	end

	if action == "msg" or action == "msgs" or action == "avisos" or action == "mensagens" then
		local newState = not AutoLoot.isMessagesEnabled(player)
		AutoLoot.setMessagesEnabled(player, newState)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Mensagens de coleta no chat: " .. formatStatus(newState) .. ".")
		AutoLoot.syncClientIfActive(player, "Avisos no chat " .. formatStatus(newState) .. ".", true)
		return false
	end

	if action == "effect" or action == "efeito" or action == "fx" then
		local newState = not AutoLoot.isEffectEnabled(player)
		AutoLoot.setEffectEnabled(player, newState)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Efeito visual no corpo: " .. formatStatus(newState) .. ".")
		AutoLoot.syncClientIfActive(player, "Efeito visual " .. formatStatus(newState) .. ".", true)
		return false
	end

	player:sendCancelMessage("Comando inválido. Digite !autoloot para abrir o menu ou !autoloot help para ver os comandos.")
	return false
end
