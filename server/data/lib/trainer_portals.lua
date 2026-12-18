TrainerPortals = {
	PORTAL_ITEM_ID = 1387,
	SIGN_ITEM_ID = 1810,
	ENTER_ACTION_ID = 50450,
	EXIT_ACTION_ID = 50451,
	STORAGE_RETURN_CITY = 50450,
	TRAINER_DEST = Position(32360, 31879, 6),

	CITIES = {
		{ name = "Thais",       portalPos = Position(32373, 32239, 7),  returnPos = Position(32369, 32241, 7) },
		{ name = "Venore",      portalPos = Position(32955, 32076, 7),  returnPos = Position(32957, 32076, 7) },
		{ name = "Carlin",      portalPos = Position(32358, 31782, 7),  returnPos = Position(32360, 31782, 7) },
		{ name = "Ab'Dendriel", portalPos = Position(32732, 31638, 7),  returnPos = Position(32732, 31634, 7) },
		{ name = "Kazordoon",   portalPos = Position(32647, 31925, 11), returnPos = Position(32649, 31925, 11) },
		{ name = "Rookgaard",   portalPos = Position(32095, 32219, 7),  returnPos = Position(32097, 32219, 7) },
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

local function ensurePortalAt(pos, actionId)
	local tile = Tile(pos)
	if not tile then
		return
	end

	-- Remove any map-defined teleport (which may carry a hardcoded destination)
	-- so movement StepIn handles the destination dynamically.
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
end
