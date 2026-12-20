HelpCommands = HelpCommands or {}

HelpCommands.config = {
	menuModalId = 7890,
	detailModalId = 7891,
	buttonView = 1,
	buttonBack = 2,
	buttonClose = 3,
	xmlPath = "data/talkactions/talkactions.xml"
}

HelpCommands.playerLists = HelpCommands.playerLists or {}

local ROLE_LABELS = {
	[1] = "Player",
	[2] = "Tutor",
	[3] = "Senior Tutor",
	[4] = "Game Master",
	[5] = "Community Manager",
	[6] = "GOD",
	[7] = "GOD Owner"
}

local LEVEL_MAP = {
	player = 1,
	tutor = 2,
	seniortutor = 3,
	senior_tutor = 3,
	gm = 4,
	gamemaster = 4,
	cm = 5,
	community_manager = 5,
	god = 6,
	owner = 7,
	god_owner = 7
}

local function getPlayerRoleLevel(player)
	if StaffRoles and StaffRoles.getRole then
		return StaffRoles.getRole(player)
	end
	local grp = player:getGroup()
	return grp and grp:getId() or 1
end

local function parseAttribute(tag, attrName)
	local val = tag:match(attrName .. '%s*=%s*"([^"]*)"')
	if val then
		return val
	end
	return tag:match(attrName .. "%s*=%s*'([^']*)'")
end

local function truncateText(text, maxLen)
	if #text <= maxLen then
		return text
	end
	return text:sub(1, maxLen - 3) .. "..."
end

function HelpCommands.loadCommandsForRole(roleLevel)
	local file = io.open(HelpCommands.config.xmlPath, "r")
	if not file then
		return {}
	end
	local content = file:read("*a")
	file:close()

	local templeCooldown = tonumber(os.getenv and os.getenv("GAME_TEMPLE_COOLDOWN_MINUTES") or nil) or 10
	local byKey = {}

	for tag in content:gmatch("<talkaction%s+([^>]-)/?>") do
		local words = parseAttribute(tag, "words")
		local script = parseAttribute(tag, "script")
		if words and words ~= "" and script and script ~= "" then
			local lvlStr = (parseAttribute(tag, "level") or ""):lower()
			local required = LEVEL_MAP[lvlStr] or 4
			local desc = parseAttribute(tag, "description") or ("Comando disponível no servidor (" .. script .. ").")
			desc = desc:gsub("{temple_cooldown}", tostring(templeCooldown))

			local key = words:lower()
			local existing = byKey[key]
			if existing then
				if required < existing.required then
					existing.required = required
				end
				if existing.description == "" and desc ~= "" then
					existing.description = desc
				end
			else
				byKey[key] = {
					word = words,
					required = required,
					description = desc
				}
			end
		end
	end

	local list = {}
	for _, cmd in pairs(byKey) do
		if cmd.required <= roleLevel then
			list[#list + 1] = cmd
		end
	end

	table.sort(list, function(a, b)
		if a.required ~= b.required then
			return a.required < b.required
		end
		return a.word:lower() < b.word:lower()
	end)

	return list
end

function HelpCommands.openMenu(player)
	if ServerModals and ServerModals.isClient(player) then return ServerModals.openTab(player, "commands") end
	if not player then
		return false
	end

	local roleLevel = getPlayerRoleLevel(player)
	local roleLabel = ROLE_LABELS[roleLevel] or "Player"
	local commands = HelpCommands.loadCommandsForRole(roleLevel)
	if #commands == 0 then
		player:sendCancelMessage("Nenhum comando disponível foi encontrado.")
		return false
	end

	HelpCommands.playerLists[player:getId()] = commands

	local msg = string.format(
		"Seu cargo: %s | Comandos disponíveis: %d\nSelecione um comando e clique em 'Ver' (ou Enter) para ler a descrição completa:",
		roleLabel,
		#commands
	)

	local window = ModalWindow(
		HelpCommands.config.menuModalId,
		"Comandos Disponíveis",
		msg
	)

	for i, cmd in ipairs(commands) do
		local label = string.format("[%s] %s - %s", ROLE_LABELS[cmd.required] or "Player", cmd.word, truncateText(cmd.description, 38))
		window:addChoice(i, label)
	end

	window:addButton(HelpCommands.config.buttonView, "Ver")
	window:setDefaultEnterButton(HelpCommands.config.buttonView)
	window:addButton(HelpCommands.config.buttonClose, "Fechar")
	window:setDefaultEscapeButton(HelpCommands.config.buttonClose)
	window:sendToPlayer(player)
	return true
end

function HelpCommands.openDetail(player, choiceId)
	if not player then
		return false
	end

	local list = HelpCommands.playerLists[player:getId()]
	local cmd = list and list[choiceId]
	if not cmd then
		return HelpCommands.openMenu(player)
	end

	local roleLabel = ROLE_LABELS[cmd.required] or "Player"
	local body = string.format(
		"Comando: %s\nCargo mínimo: %s\n\nO que faz:\n%s",
		cmd.word,
		roleLabel,
		cmd.description
	)

	local window = ModalWindow(
		HelpCommands.config.detailModalId,
		"Detalhes do Comando",
		body
	)

	window:addButton(HelpCommands.config.buttonBack, "Voltar")
	window:setDefaultEnterButton(HelpCommands.config.buttonBack)
	window:addButton(HelpCommands.config.buttonClose, "Fechar")
	window:setDefaultEscapeButton(HelpCommands.config.buttonClose)
	window:sendToPlayer(player)
	return true
end

function HelpCommands.handleModal(player, modalWindowId, buttonId, choiceId)
	if modalWindowId == HelpCommands.config.menuModalId then
		if buttonId == HelpCommands.config.buttonView then
			HelpCommands.openDetail(player, choiceId)
		else
			HelpCommands.playerLists[player:getId()] = nil
		end
		return true
	elseif modalWindowId == HelpCommands.config.detailModalId then
		if buttonId == HelpCommands.config.buttonBack then
			HelpCommands.openMenu(player)
		else
			HelpCommands.playerLists[player:getId()] = nil
		end
		return true
	end
	return false
end
