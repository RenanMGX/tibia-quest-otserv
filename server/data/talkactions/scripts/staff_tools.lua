local invalidItemIds = {1, 2, 3, 4, 5, 6, 7, 10, 11, 13, 14, 15, 19, 21, 26, 27, 28, 35, 43, 1094}
local CHANNEL_HELP = 7
local MUTE_STORAGE = 456112

local function splitComma(str)
	local out = {}
	for part in tostring(str or ""):gmatch("([^,]+)") do
		out[#out + 1] = string.trim(part)
	end
	return out
end

local function formatGp(n)
	local val = math.floor(tonumber(n) or 0)
	local neg = val < 0
	if neg then val = -val end
	local s = tostring(val):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")
	return neg and ("-" .. s) or s
end

local function getMuteSummary(target)
	local helpCond = target:getCondition(CONDITION_CHANNELMUTEDTICKS, CONDITIONID_DEFAULT, CHANNEL_HELP)
	local globalCond = target:getCondition(CONDITION_MUTED)
	local parts = {}
	local nowMs = os.time() * 1000
	if helpCond then
		local rem = math.max(1, math.ceil((helpCond:getEndTime() - nowMs) / 60000))
		parts[#parts + 1] = "Help (" .. rem .. " min)"
	elseif target:getStorageValue(MUTE_STORAGE) == 1 then
		parts[#parts + 1] = "Help/Log"
	end
	if globalCond then
		local rem = math.max(1, math.ceil((globalCond:getEndTime() - nowMs) / 60000))
		parts[#parts + 1] = "Geral (" .. rem .. " min)"
	end
	return parts
end

function onSay(player, words, param)
	local cmd = words:lower()
	local cleanParam = string.trim(param or "")

	-- Tutor (2+)
	if cmd == "/mutelist" then
		if not StaffRoles.hasRole(player, StaffRoles.TUTOR) then
			return true
		end
		if cleanParam ~= "" then
			local target = Player(cleanParam)
			if not target then
				player:sendCancelMessage("Jogador '" .. cleanParam .. "' não encontrado ou offline.")
				return false
			end
			local mutes = getMuteSummary(target)
			if #mutes == 0 then
				player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, target:getName() .. " não possui silenciamento ativo.")
			else
				player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, target:getName() .. " está silenciado em: " .. table.concat(mutes, ", ") .. ".")
			end
			return false
		end

		local list = {}
		for _, p in ipairs(Game.getPlayers()) do
			local mutes = getMuteSummary(p)
			if #mutes > 0 then
				list[#list + 1] = string.format("- %s: %s", p:getName(), table.concat(mutes, ", "))
			end
		end
		local text = #list > 0 and table.concat(list, "\n") or "Nenhum jogador online está silenciado no momento."
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Mutes Ativos]\n" .. text)
		return false
	end

	if cmd == "/staff" then
		if not StaffRoles.hasRole(player, StaffRoles.TUTOR) then
			return true
		end
		local canSeeGhost = StaffRoles.hasRole(player, StaffRoles.GAMEMASTER)
		local lines = {}
		for _, p in ipairs(Game.getPlayers()) do
			local roleId = StaffRoles.getRole(p)
			if roleId >= StaffRoles.TUTOR then
				if canSeeGhost or not p:isInGhostMode() then
					local ghostTag = p:isInGhostMode() and " [Ghost]" or ""
					lines[#lines + 1] = string.format("- [%s] %s%s", StaffRoles.getRoleName(roleId), p:getName(), ghostTag)
				end
			end
		end
		table.sort(lines)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Equipe Online (" .. #lines .. ")]\n" .. (#lines > 0 and table.concat(lines, "\n") or "Nenhum."))
		return false
	end

	-- Game Master (4+)
	if cmd == "/check" then
		if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
			return true
		end
		local target = Player(cleanParam)
		if not target then
			player:sendCancelMessage("Uso: /check <jogador online>")
			return false
		end
		if not StaffRoles.canActOnTarget(player, target, true) then
			player:sendCancelMessage("Você não tem permissão para inspecionar este jogador.")
			return false
		end

		local pos = target:getPosition()
		local house = target:getHouse()
		local staminaMins = target:getStamina()
		local sameIp = {}
		local targetIp = target:getIp()
		for _, p in ipairs(Game.getPlayers()) do
			if p ~= target and p:getIp() == targetIp then
				sameIp[#sameIp + 1] = p:getName() .. " [" .. p:getLevel() .. "]"
			end
		end

		local lines = {
			"=== Inspeção de Jogador ===",
			string.format("Nome: %s | Cargo: %s | Account ID: %d", target:getName(), StaffRoles.getRoleName(target), target:getAccountId()),
			string.format("Level: %d | Vocação: %s | Guild: %s", target:getLevel(), target:getVocation():getName(), target:getGuild() and target:getGuild():getName() or "Nenhuma"),
			string.format("HP: %d/%d | Mana: %d/%d | ML: %d", target:getHealth(), target:getMaxHealth(), target:getMana(), target:getMaxMana(), target:getMagicLevel()),
			string.format("Banco: %s gp | Mochila: %s gp", formatGp(target:getBankBalance()), formatGp(target:getMoney())),
			string.format("Stamina: %02d:%02d | Blessings: %d/5 | PZ Lock: %s", math.floor(staminaMins / 60), staminaMins % 60, target:getBlessings(), target:isPzLocked() and "Sim" or "Não"),
			string.format("House: %s", house and house:getName() or "Nenhuma"),
			string.format("Posição: %d, %d, %d | IP: %s", pos.x, pos.y, pos.z, Game.convertIpToString(targetIp)),
			string.format("Outros no mesmo IP: %s", #sameIp > 0 and table.concat(sameIp, ", ") or "Nenhum")
		}
		logCommand(player, words, param)
		player:popupFYI(table.concat(lines, "\n"))
		return false
	end

	if cmd == "/baninfo" then
		if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
			return true
		end
		if cleanParam == "" then
			player:sendCancelMessage("Uso: /baninfo <nome do jogador>")
			return false
		end
		local res = db.storeQuery("SELECT `account_id`, `name` FROM `players` WHERE `name` = " .. db.escapeString(cleanParam) .. " LIMIT 1;")
		if res == false then
			player:sendCancelMessage("Jogador '" .. cleanParam .. "' não encontrado no banco.")
			return false
		end
		local accId = result.getDataInt(res, "account_id")
		local realName = result.getDataString(res, "name")
		result.free(res)

		local banRes = db.storeQuery("SELECT `reason`, `banned_at`, `expires_at` FROM `account_bans` WHERE `account_id` = " .. accId .. " LIMIT 1;")
		if banRes == false then
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[BanInfo] A conta de " .. realName .. " (Acc #" .. accId .. ") não está banida.")
			return false
		end
		local reason = result.getDataString(banRes, "reason")
		local bannedAt = result.getDataInt(banRes, "banned_at")
		local expiresAt = result.getDataInt(banRes, "expires_at")
		result.free(banRes)
		local expText = expiresAt > 0 and os.date("%d/%m/%Y %H:%M", expiresAt) or "Permanente"
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			string.format("[BanInfo] %s (Acc #%d) BANIDO | Desde: %s | Expira: %s | Motivo: %s",
				realName, accId, os.date("%d/%m/%Y %H:%M", bannedAt), expText, reason ~= "" and reason or "Sem motivo")
		)
		return false
	end

	if cmd == "/freeze" or cmd == "/unfreeze" then
		if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
			return true
		end
		local target = Player(cleanParam)
		if not target then
			player:sendCancelMessage("Uso: " .. cmd .. " <jogador online>")
			return false
		end
		if not StaffRoles.canActOnTarget(player, target, false) then
			player:sendCancelMessage("Você não pode congelar/descongelar este jogador.")
			return false
		end
		local freeze = (cmd == "/freeze")
		target:allowMovement(not freeze)
		target:getPosition():sendMagicEffect(freeze and CONST_ME_ICEATTACK or CONST_ME_MAGIC_BLUE)
		logCommand(player, words, param)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, target:getName() .. (freeze and " foi congelado." or " foi descongelado."))
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, freeze and "Você foi imobilizado temporariamente por um Game Master." or "Seu movimento foi liberado pela equipe.")
		return false
	end

	if cmd == "/heal" then
		if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
			return true
		end
		local target = cleanParam ~= "" and Player(cleanParam) or player
		if not target then
			player:sendCancelMessage("Jogador '" .. cleanParam .. "' não encontrado.")
			return false
		end
		if not StaffRoles.canActOnTarget(player, target, true) then
			player:sendCancelMessage("Você não tem permissão para curar este jogador.")
			return false
		end
		target:addHealth(target:getMaxHealth())
		target:addMana(target:getMaxMana())
		local badConds = {CONDITION_POISON, CONDITION_FIRE, CONDITION_ENERGY, CONDITION_BLEEDING, CONDITION_CURSED, CONDITION_DRUNK, CONDITION_PARALYZE}
		for i = 1, #badConds do
			target:removeCondition(badConds[i])
		end
		target:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
		logCommand(player, words, param)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "HP, Mana e condições negativas restaurados para " .. target:getName() .. ".")
		return false
	end

	if cmd == "/speed" then
		if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
			return true
		end
		local val = tonumber(cleanParam) or 600
		val = math.max(-200, math.min(3000, math.floor(val)))
		player:removeCondition(CONDITION_HASTE, CONDITIONID_DEFAULT, 79091)
		if val ~= 0 then
			local cond = Condition(CONDITION_HASTE, CONDITIONID_DEFAULT)
			cond:setParameter(CONDITION_PARAM_SUBID, 79091)
			cond:setParameter(CONDITION_PARAM_TICKS, 3600 * 1000)
			cond:setParameter(CONDITION_PARAM_SPEED, val)
			player:addCondition(cond)
		end
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("[Speed] Bônus de velocidade ajustado para %d.", val))
		return false
	end

	if cmd == "/spy" then
		if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
			return true
		end
		local target = Player(cleanParam)
		if not target then
			player:sendCancelMessage("Uso: /spy <jogador online>")
			return false
		end
		if not StaffRoles.canActOnTarget(player, target, true) then
			player:sendCancelMessage("Você não tem permissão para inspecionar este jogador.")
			return false
		end
		local slots = {
			{CONST_SLOT_HEAD, "Elmo"}, {CONST_SLOT_NECKLACE, "Amuleto"}, {CONST_SLOT_BACKPACK, "Mochila"},
			{CONST_SLOT_ARMOR, "Armadura"}, {CONST_SLOT_RIGHT, "Mão Direita"}, {CONST_SLOT_LEFT, "Mão Esquerda"},
			{CONST_SLOT_LEGS, "Calças"}, {CONST_SLOT_FEET, "Botas"}, {CONST_SLOT_RING, "Anel"}, {CONST_SLOT_AMMO, "Munição"}
		}
		local lines = {"=== Equipamentos de " .. target:getName() .. " ==="}
		for i = 1, #slots do
			local item = target:getSlotItem(slots[i][1])
			local desc = item and string.format("%dx %s (ID %d)", item:getCount(), item:getName(), item:getId()) or "(vazio)"
			lines[#lines + 1] = slots[i][2] .. ": " .. desc
		end
		local bp = target:getSlotItem(CONST_SLOT_BACKPACK)
		if bp and bp:isContainer() then
			lines[#lines + 1] = ""
			lines[#lines + 1] = "=== Conteúdo da Backpack Principal ==="
			local size = bp:getSize()
			if size == 0 then
				lines[#lines + 1] = "(vazia)"
			else
				for i = 0, math.min(size - 1, 35) do
					local it = bp:getItem(i)
					if it then
						lines[#lines + 1] = string.format("- %dx %s (ID %d)", it:getCount(), it:getName(), it:getId())
					end
				end
			end
		end
		logCommand(player, words, param)
		player:showTextDialog(1955, table.concat(lines, "\n"))
		return false
	end

	-- Community Manager (5+)
	if cmd == "/send" then
		if not StaffRoles.hasRole(player, StaffRoles.COMMUNITY_MANAGER) then
			return true
		end
		local parts = splitComma(cleanParam)
		if #parts < 2 then
			player:sendCancelMessage("Uso: /send <jogador>, <cidade>")
			return false
		end
		local target = Player(parts[1])
		if not target then
			player:sendCancelMessage("Jogador '" .. parts[1] .. "' não encontrado.")
			return false
		end
		if not StaffRoles.canActOnTarget(player, target, true) then
			player:sendCancelMessage("Você não tem permissão para mover este jogador.")
			return false
		end
		local town = Town(tonumber(parts[2]) or parts[2])
		if not town then
			player:sendCancelMessage("Cidade '" .. parts[2] .. "' não encontrada.")
			return false
		end
		logCommand(player, words, param)
		target:getPosition():sendMagicEffect(CONST_ME_POFF)
		target:teleportTo(town:getTemplePosition())
		town:getTemplePosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, target:getName() .. " enviado para o templo de " .. town:getName() .. ".")
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você foi enviado ao templo de " .. town:getName() .. " pela equipe.")
		return false
	end

	-- GOD (6+)
	if cmd == "/additem" then
		if not StaffRoles.hasRole(player, StaffRoles.GOD) then
			return true
		end
		local parts = splitComma(cleanParam)
		if #parts < 2 then
			player:sendCancelMessage("Uso: /additem <jogador>, <item ou ID> [, quantidade]")
			return false
		end
		local target = Player(parts[1])
		if not target then
			player:sendCancelMessage("Jogador '" .. parts[1] .. "' não encontrado.")
			return false
		end
		local itemType = ItemType(parts[2])
		if itemType:getId() == 0 then
			local numId = tonumber(parts[2])
			itemType = numId and ItemType(numId) or itemType
		end
		if itemType:getId() == 0 or table.contains(invalidItemIds, itemType:getId()) then
			player:sendCancelMessage("Item inválido: " .. parts[2])
			return false
		end
		local count = tonumber(parts[3]) or 1
		count = math.max(1, math.min(itemType:isStackable() and 1000 or 20, math.floor(count)))
		logCommand(player, words, param)
		local added = target:addItem(itemType:getId(), count)
		if not added then
			player:sendCancelMessage("Não foi possível entregar o item (inventário/cap cheio).")
			return false
		end
		target:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Entregue %dx %s para %s.", count, itemType:getName(), target:getName()))
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Staff] Você recebeu %dx %s.", count, itemType:getName()))
		return false
	end

	if cmd == "/addmoney" then
		if not StaffRoles.hasRole(player, StaffRoles.GOD) then
			return true
		end
		local parts = splitComma(cleanParam)
		local amount = tonumber(parts[2] or "")
		if #parts < 2 or not amount or math.floor(amount) == 0 then
			player:sendCancelMessage("Uso: /addmoney <jogador>, <valor>")
			return false
		end
		local target = Player(parts[1])
		if not target then
			player:sendCancelMessage("Jogador '" .. parts[1] .. "' não encontrado.")
			return false
		end
		amount = math.floor(amount)
		local newBal = math.max(0, target:getBankBalance() + amount)
		logCommand(player, words, param)
		target:setBankBalance(newBal)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Saldo de %s ajustado (%+d gp). Novo saldo: %s gp.", target:getName(), amount, formatGp(newBal)))
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Staff] Seu saldo bancário foi ajustado em %s gp.", formatGp(amount)))
		return false
	end

	if cmd == "/addpoints" then
		if not StaffRoles.hasRole(player, StaffRoles.GOD) then
			return true
		end
		local parts = splitComma(cleanParam)
		local amount = tonumber(parts[2] or "")
		if #parts < 2 or not amount or math.floor(amount) <= 0 then
			player:sendCancelMessage("Uso: /addpoints <jogador>, <quantidade>")
			return false
		end
		local target = Player(parts[1])
		if not target then
			player:sendCancelMessage("Jogador '" .. parts[1] .. "' não encontrado.")
			return false
		end
		amount = math.min(500, math.floor(amount))
		logCommand(player, words, param)
		target:addSkillPoints(amount)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Adicionado +%d Mastery Points para %s.", amount, target:getName()))
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Staff] Você recebeu +%d Mastery Points (!points).", amount))
		return false
	end

	return false
end
