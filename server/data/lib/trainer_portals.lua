-- Portais de Trainers e Sala Exclusiva Isolada de Rookgaard
-- Codificação obrigatória: ISO-8859-1

TrainerPortals = {
	PORTAL_ITEM_ID = 1387,
	SIGN_ITEM_ID = 1810,
	ENTER_ACTION_ID = 50450,
	EXIT_ACTION_ID = 50451,
	ROOK_ENTER_ACTION_ID = 50452,
	ROOK_EXIT_ACTION_ID = 50453,
	STORAGE_RETURN_CITY = 50450,
	TRAINER_DEST = Position(32360, 31879, 6),

	ROOK_VOCATIONS = {
		[0] = true,  -- None (Rookgaard)
		[9] = true,  -- Rook Guard
		[10] = true, -- Rook Recruiter
	},

	ROOK_PORTAL = {
		name = "Rookgaard",
		portalPos = Position(32095, 32219, 7),
		returnPos = Position(32097, 32219, 7),
	},

	ROOK_ROOM = {
		originX = 29500,
		originY = 29500,
		z = 7,
		halfW = 12,
		halfH = 7,
		destPos = Position(29500, 29500, 7),
		exitPos = Position(29500, 29503, 7),
		signPos = Position(29500, 29502, 7),
		npcPos = Position(29500, 29497, 7),
		boothCenters = { -10, -6, -2, 2, 6, 10 },
		groundId = 406,
		accentGroundId = 407,
		boothCarpetId = 27098,
		boothActionId = 25019,
		wallH = 1025,
		wallV = 1026,
		pillarId = 1515,
		brazierId = 1484,
	},

	CITIES = {
		{ name = "Thais",       portalPos = Position(32373, 32239, 7),  returnPos = Position(32369, 32241, 7) },
		{ name = "Venore",      portalPos = Position(32955, 32076, 7),  returnPos = Position(32957, 32076, 7) },
		{ name = "Carlin",      portalPos = Position(32358, 31782, 7),  returnPos = Position(32360, 31782, 7) },
		{ name = "Ab'Dendriel", portalPos = Position(32732, 31638, 7),  returnPos = Position(32732, 31634, 7) },
		{ name = "Kazordoon",   portalPos = Position(32647, 31925, 11), returnPos = Position(32649, 31925, 11) },
		{ name = "Liberty Bay", portalPos = Position(32315, 32826, 7),  returnPos = Position(32317, 32826, 7) },
		{ name = "Port Hope",   portalPos = Position(32592, 32745, 7),  returnPos = Position(32594, 32745, 7) },
		{ name = "Ankrahmun",   portalPos = Position(33192, 32853, 8),  returnPos = Position(33194, 32853, 8) },
		{ name = "Darashia",    portalPos = Position(33211, 32454, 1),  returnPos = Position(33213, 32454, 1) },
		{ name = "Edron",       portalPos = Position(33215, 31814, 8),  returnPos = Position(33217, 31814, 8) },
		{ name = "Svargrond",   portalPos = Position(32210, 31132, 7),  returnPos = Position(32212, 31132, 7) },
		{ name = "Yalahar",     portalPos = Position(32785, 31276, 7),  returnPos = Position(32787, 31276, 7) },
		{ name = "Farmine",     portalPos = Position(33021, 31522, 11), returnPos = Position(33023, 31521, 11) },
		{ name = "Gray Beach",  portalPos = Position(33444, 31323, 9),  returnPos = Position(33447, 31323, 9) },
		{ name = "Roshamuul",   portalPos = Position(33512, 32361, 6),  returnPos = Position(33513, 32363, 6) },
		{ name = "Rathleton",   portalPos = Position(33592, 31899, 6),  returnPos = Position(33594, 31899, 6) },
		{ name = "Krailos",     portalPos = Position(33655, 31665, 8),  returnPos = Position(33657, 31665, 8) },
		{ name = "Dawnport",    portalPos = Position(32070, 31895, 6),  returnPos = Position(32070, 31900, 6) },
		{ name = "Feyrist",     portalPos = Position(33478, 32227, 7),  returnPos = Position(33479, 32230, 7) },
	},

	RETURN_PORTALS = {
		Position(32358, 31890, 6),
		Position(32358, 31906, 6),
		Position(32362, 31877, 6),
		Position(32365, 31890, 7),
		Position(32365, 31906, 7),
		Position(32378, 31890, 6),
		Position(32378, 31890, 7),
		Position(32378, 31906, 6),
		Position(32381, 31872, 7),
		Position(32385, 31906, 7),
	},

	SIGNS = {
		Position(32362, 31876, 6),
		Position(32381, 31871, 7),
		Position(32358, 31889, 6),
		Position(32365, 31889, 7),
		Position(32378, 31889, 6),
		Position(32378, 31889, 7),
		Position(32358, 31905, 6),
		Position(32365, 31905, 7),
		Position(32378, 31905, 6),
		Position(32385, 31905, 7),
	},
}

local function posKey(pos)
	return string.format("%d:%d:%d", pos.x, pos.y, pos.z)
end

TrainerPortals._posToCityId = {}
for i = 1, #TrainerPortals.CITIES do
	TrainerPortals._posToCityId[posKey(TrainerPortals.CITIES[i].portalPos)] = i
end

function TrainerPortals.getCityIdByPos(pos)
	return TrainerPortals._posToCityId[posKey(pos)]
end

function TrainerPortals.isStaff(player)
	if not player then
		return false
	end
	if StaffRoles and StaffRoles.hasRole then
		return StaffRoles.hasRole(player, StaffRoles.TUTOR)
	end
	local group = player:getGroup()
	if not group then
		return false
	end
	return group:getAccess() or group:getId() >= 2
end

function TrainerPortals.isRookVocation(player)
	if not player then
		return false
	end
	local voc = player:getVocation()
	if not voc then
		return false
	end
	return TrainerPortals.ROOK_VOCATIONS[voc:getId()] == true
end

function TrainerPortals.isRookTrainerPos(pos)
	if not pos then
		return false
	end
	local r = TrainerPortals.ROOK_ROOM
	return pos.z == r.z
		and pos.x >= (r.originX - r.halfW) and pos.x <= (r.originX + r.halfW)
		and pos.y >= (r.originY - r.halfH) and pos.y <= (r.originY + r.halfH)
end

function TrainerPortals.isMainTrainerPos(pos)
	if not pos then
		return false
	end
	if (pos.z == 6 or pos.z == 7) and pos.x >= 32345 and pos.x <= 32402 and pos.y >= 31870 and pos.y <= 31918 then
		return true
	end
	if pos.z >= 2 and pos.z <= 8 and pos.x >= 31155 and pos.x <= 31280 and pos.y >= 32770 and pos.y <= 32825 then
		return true
	end
	return false
end

function TrainerPortals.validatePlayerZone(player)
	if not player or TrainerPortals.isStaff(player) then
		return
	end
	local pos = player:getPosition()
	if TrainerPortals.isRookVocation(player) then
		if TrainerPortals.isMainTrainerPos(pos) then
			local dest = TrainerPortals.ROOK_PORTAL.returnPos
			player:teleportTo(dest)
			dest:sendMagicEffect(CONST_ME_TELEPORT)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
				"Você foi movido de volta para Rookgaard: personagens de Rookgaard possuem sala de treino própria.")
		end
	else
		if TrainerPortals.isRookTrainerPos(pos) then
			local dest = player:getTown():getTemplePosition()
			player:teleportTo(dest)
			dest:sendMagicEffect(CONST_ME_TELEPORT)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
				"Você foi movido para o templo da sua cidade: a sala de treino de Rookgaard é exclusiva da ilha.")
		end
	end
end

local function ensurePortalAt(pos, actionId)
	local tile = Tile(pos)
	if not tile then
		return
	end

	while true do
		local existing = tile:getItemById(TrainerPortals.PORTAL_ITEM_ID)
		if not existing then
			break
		end
		existing:remove()
	end

	local portal = Game.createItem(TrainerPortals.PORTAL_ITEM_ID, 1, pos)
	if portal then
		portal:setActionId(actionId)
	end
end

local function buildRookTrainerRoom()
	local r = TrainerPortals.ROOK_ROOM
	if Tile(r.destPos) then
		return
	end

	local centerSet = {}
	for i = 1, #r.boothCenters do
		centerSet[r.boothCenters[i]] = true
	end

	-- Cria piso e paredes externas
	for dx = -r.halfW, r.halfW do
		for dy = -r.halfH, r.halfH do
			local pos = Position(r.originX + dx, r.originY + dy, r.z)
			local tile = Tile(pos) or Game.createTile(pos, true)
			if tile then
				local groundId = (math.abs(dx) <= 2 and math.abs(dy) <= 3) and r.accentGroundId or r.groundId
				tile:addItem(groundId, 1, FLAG_NOLIMIT)

				local isCorner = (dx == -r.halfW or dx == r.halfW) and (dy == -r.halfH or dy == r.halfH)
				if isCorner then
					tile:addItem(r.pillarId, 1, FLAG_NOLIMIT)
				elseif dy == -r.halfH or dy == r.halfH then
					tile:addItem(r.wallH, 1, FLAG_NOLIMIT)
				elseif dx == -r.halfW or dx == r.halfW then
					tile:addItem(r.wallV, 1, FLAG_NOLIMIT)
				end
			end
		end
	end

	-- Divisórias internas das 12 cabines (6 ao norte, 6 ao sul)
	for _, rowY in ipairs({ -6, 6 }) do
		local doorY = rowY > 0 and 5 or -5
		for dx = -(r.halfW - 1), (r.halfW - 1) do
			if not centerSet[dx] then
				local doorTile = Tile(Position(r.originX + dx, r.originY + doorY, r.z))
				if doorTile then
					doorTile:addItem(r.pillarId, 1, FLAG_NOLIMIT)
				end
			end
			-- Separadores entre cabines (em -8, -4, 0, 4, 8)
			if dx ~= -(r.halfW - 1) and dx ~= (r.halfW - 1) and (dx % 4 == 0) then
				local divTile = Tile(Position(r.originX + dx, r.originY + rowY, r.z))
				if divTile then
					divTile:addItem(r.pillarId, 1, FLAG_NOLIMIT)
				end
			end
		end
	end

	-- Braseiros de iluminação nos cantos do hall central
	for _, bOff in ipairs({ {-11, -3}, {11, -3}, {-11, 3}, {11, 3} }) do
		local bTile = Tile(Position(r.originX + bOff[1], r.originY + bOff[2], r.z))
		if bTile then
			bTile:addItem(r.brazierId, 1, FLAG_NOLIMIT)
		end
	end

	-- Placa e portal de retorno exclusivo para o templo de Rookgaard
	local signTile = Tile(r.signPos)
	if signTile then
		local sign = signTile:addItem(TrainerPortals.SIGN_ITEM_ID, 1, FLAG_NOLIMIT)
		if sign then
			sign:setAttribute(ITEM_ATTRIBUTE_TEXT, "Voltar ao Templo de Rookgaard")
		end
	end
	ensurePortalAt(r.exitPos, TrainerPortals.ROOK_EXIT_ACTION_ID)

	-- Cabines de treino (tile aid 25019 + 2 Training Monks por cabine)
	for _, rowY in ipairs({ -6, 6 }) do
		for _, cx in ipairs(r.boothCenters) do
			local playerPos = Position(r.originX + cx, r.originY + rowY, r.z)
			local pTile = Tile(playerPos)
			if pTile then
				local carpet = pTile:addItem(r.boothCarpetId, 1, FLAG_NOLIMIT)
				if carpet then
					carpet:setActionId(r.boothActionId)
				end
			end
			Game.createMonster("Training Monk", Position(r.originX + cx - 1, r.originY + rowY, r.z), false, true)
			Game.createMonster("Training Monk", Position(r.originX + cx + 1, r.originY + rowY, r.z), false, true)
		end
	end

	-- NPC vendedor de armas básicas de treinamento (gold) exclusivo de Rookgaard
	Game.createNpc("Rookgaard Trainer", r.npcPos, false, true)
end

function TrainerPortals.setup()
	for i = 1, #TrainerPortals.CITIES do
		ensurePortalAt(TrainerPortals.CITIES[i].portalPos, TrainerPortals.ENTER_ACTION_ID)
	end

	for i = 1, #TrainerPortals.RETURN_PORTALS do
		ensurePortalAt(TrainerPortals.RETURN_PORTALS[i], TrainerPortals.EXIT_ACTION_ID)
	end

	for i = 1, #TrainerPortals.SIGNS do
		local tile = Tile(TrainerPortals.SIGNS[i])
		if tile then
			local sign = tile:getItemById(TrainerPortals.SIGN_ITEM_ID)
			if sign then
				sign:setAttribute(ITEM_ATTRIBUTE_TEXT, "Back to Temple")
			end
		end
	end

	-- Portal isolado de Rookgaard + sala exclusiva
	ensurePortalAt(TrainerPortals.ROOK_PORTAL.portalPos, TrainerPortals.ROOK_ENTER_ACTION_ID)
	buildRookTrainerRoom()
end
