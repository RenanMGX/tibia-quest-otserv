local function formatStatus(flag)
	return flag and "ATIVADO" or "DESATIVADO"
end

local function sendHelp(player)
	local items = AutoLoot.getList(player)
	local maxSlots = AutoLoot.getMaxSlots(player)

	local lines = {
		"=== Sistema de AutoLoot ===",
		string.format("Status: %s | Moedas: %s | Banco: %s | Avisos: %s | Lista: %d/%d",
			formatStatus(AutoLoot.isEnabled(player)),
			formatStatus(AutoLoot.isGoldEnabled(player)),
			formatStatus(AutoLoot.isBankEnabled(player)),
			formatStatus(AutoLoot.isMessagesEnabled(player)),
			#items,
			maxSlots
		),
		"Comandos disponíveis:",
		"  !autoloot on / off - Liga ou desliga o AutoLoot",
		"  !autoloot add <nome ou id> - Adiciona um item na lista",
		"  !autoloot remove <nome ou id> - Remove um item da lista",
		"  !autoloot list - Mostra sua lista e configurações",
		"  !autoloot clear - Limpa todos os itens da sua lista",
		"  !autoloot gold - Liga/desliga coleta automática de moedas",
		"  !autoloot bank - Envia moedas coletadas direto para o banco",
		"  !autoloot msg - Liga/desliga mensagens de coleta no chat"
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
		string.format("[AutoLoot] Status: %s | Moedas: %s | Banco: %s | Avisos: %s | Itens: %d/%d",
			formatStatus(AutoLoot.isEnabled(player)),
			formatStatus(AutoLoot.isGoldEnabled(player)),
			formatStatus(AutoLoot.isBankEnabled(player)),
			formatStatus(AutoLoot.isMessagesEnabled(player)),
			#items,
			maxSlots
		)
	)

	if #items == 0 then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Sua lista está vazia. Use !autoloot add <nome ou id> para adicionar itens.")
		return
	end

	local formatted = {}
	for i = 1, #items do
		local itemId = items[i]
		local itemType = ItemType(itemId)
		local name = (itemType and itemType:getName() ~= "") and itemType:getName() or ("ID " .. itemId)
		formatted[#formatted + 1] = string.format("%s (%d)", name, itemId)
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
	if not AutoLoot then
		player:sendCancelMessage("O sistema de AutoLoot não está carregado.")
		return false
	end

	local action, arg = parseCommand(param)

	if action == "" or action == "help" or action == "ajuda" then
		sendHelp(player)
		return false
	end

	if action == "on" or action == "ativar" or action == "ligar" then
		AutoLoot.setEnabled(player, true)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Sistema ATIVADO.")
		return false
	end

	if action == "off" or action == "desativar" or action == "desligar" then
		AutoLoot.setEnabled(player, false)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Sistema DESATIVADO.")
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
		return false
	end

	if action == "list" or action == "lista" or action == "show" then
		sendList(player)
		return false
	end

	if action == "clear" or action == "limpar" then
		local removed = AutoLoot.clearList(player)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("[AutoLoot] Lista limpa (%d item(ns) removido(s)).", removed))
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
		return false
	end

	if action == "bank" or action == "banco" then
		local newState = not AutoLoot.isBankEnabled(player)
		AutoLoot.setBankEnabled(player, newState)
		if newState then
			if not AutoLoot.isGoldEnabled(player) then
				AutoLoot.setGoldEnabled(player, true)
			end
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Depósito automático no banco ATIVADO (coleta de moedas também ativada).")
		else
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Depósito automático no banco DESATIVADO. As moedas irão para sua backpack.")
		end
		return false
	end

	if action == "msg" or action == "msgs" or action == "avisos" or action == "mensagens" then
		local newState = not AutoLoot.isMessagesEnabled(player)
		AutoLoot.setMessagesEnabled(player, newState)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[AutoLoot] Mensagens de coleta no chat: " .. formatStatus(newState) .. ".")
		return false
	end

	player:sendCancelMessage("Comando inválido. Digite !autoloot para ver os comandos disponíveis.")
	return false
end
