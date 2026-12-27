-- Hunt Vaults & End-Game Access (Asura Mirror, The Dream Courts / Summer Court, Warzone 5, Zarganash & Rotten Blood)
-- Estritamente em Lua/XML clássico (TFS 1.2/1.3 / OTX 3.7), sem Revscripts.

HuntVaults = HuntVaults or {}

HuntVaults.MIN_LEVEL = 250
HuntVaults.MIRROR_ID = 12206
HuntVaults.PORTAL_ID = 1387
HuntVaults.FORCEFIELD_ID = 37050
HuntVaults.WARD_STONE_ID = 21713
HuntVaults.WARD_STONE_CHARGED_ID = 21567
HuntVaults.DREAM_TALISMAN_ID = 24665
HuntVaults.TIMIRA_LEVER_ID = 38360
HuntVaults.DREAM_KILL_GOAL = 50

-- NPCs The Dream Courts
HuntVaults.MYZZI_POS = Position(33273, 31722, 7)
HuntVaults.VANYS_POS = Position(24024, 2190, 7)

-- Entradas e retornos das 3 Hunt Vaults
HuntVaults.ASURA_MIRROR = Position(32953, 32672, 7)
HuntVaults.ASURA_MIRROR_RETURN = Position(32954, 32672, 7)

HuntVaults.MYZZI_TO_FEYRIST_PORTAL = Position(33272, 31720, 7)
HuntVaults.MYZZI_RETURN = Position(33272, 31721, 7)
HuntVaults.FEYRIST_TO_MYZZI_PORTAL = Position(33455, 32240, 7)

HuntVaults.SUMMER_PORTAL = Position(33449, 32241, 7)
HuntVaults.SUMMER_RETURN = Position(33453, 32241, 7)

HuntVaults.WZ5_PORTAL = Position(33010, 31891, 9)
HuntVaults.WZ5_RETURN = Position(33011, 31891, 9)

-- Destinos dentro das áreas separadas
HuntVaults.ASURA_DEST = Position(24025, 2021, 7)
HuntVaults.SUMMER_DEST = Position(24023, 2192, 7)
HuntVaults.WZ5_DEST = Position(24024, 2362, 14)

-- Acessos End-Game Lv 350+ (Soul War / Zarganash, Rotten Blood Vestibule, Timira Lever)
HuntVaults.ZARGANASH_TIQUANDA_PORTAL = Position(32885, 32520, 7)
HuntVaults.ZARGANASH_TIQUANDA_RETURN = Position(32885, 32521, 7)
HuntVaults.ZARGANASH_VENGOTH_PORTAL = Position(32963, 31496, 7)
HuntVaults.ZARGANASH_HUB_DEST = Position(33621, 31427, 10)
HuntVaults.ZARGANASH_HUB_EXIT_PORTAL = Position(33625, 31427, 10)

HuntVaults.ROTTEN_VENGOTH_PORTAL = Position(32955, 31497, 7)
HuntVaults.ROTTEN_VENGOTH_RETURN = Position(32955, 31498, 7)
HuntVaults.ROTTEN_VESTIBULE_DEST = Position(32955, 32398, 9)
HuntVaults.ROTTEN_VESTIBULE_EXIT_PORTAL = Position(32958, 32398, 9)

HuntVaults.TIMIRA_LEVER_POS = Position(33810, 32702, 8)

HuntVaults.AID = {
	ASURA_ENTRANCE = 45101,
	ASURA_EXIT = 45102,
	SUMMER_ENTRANCE = 45103,
	SUMMER_EXIT = 45104,
	WZ5_ENTRANCE = 45105,
	WZ5_EXIT = 45106,
	ASURA_CRACK_DOWN = 45107,
	ASURA_STAIR_UP = 45108,
	MYZZI_FEYRIST_IN = 45109,
	MYZZI_FEYRIST_OUT = 45116,
	SUMMER_WARD_STONE = 45111,
	ZARGANASH_IN = 45112,
	ZARGANASH_OUT = 45113,
	ROTTEN_VEST_IN = 45114,
	ROTTEN_VEST_OUT = 45115,
}

-- Ward Stones dentro da Summer Court (bits 1, 2 e 4 -> total mask = 7)
HuntVaults.WARD_STONES = {
	["24034,2183,7"] = { pos = Position(24034, 2183, 7), bit = 1, label = "Ward Stone do Norte" },
	["24046,2192,7"] = { pos = Position(24046, 2192, 7), bit = 2, label = "Ward Stone do Leste" },
	["24034,2201,7"] = { pos = Position(24034, 2201, 7), bit = 4, label = "Ward Stone do Sul" },
}

HuntVaults.DREAM_CREATURES = {
	["crazed summer rearguard"] = true,
	["crazed summer vanguard"] = true,
	["insane siren"] = true,
	["arachnophobica"] = true,
	["thanatursus"] = true,
}

HuntVaults.DREAM_REWARDS = {
	{ id = 34061, name = "dream shroud" },
	{ id = 34062, name = "pair of dreamwalkers" },
	{ id = 29005, name = "dream blossom staff" },
	{ id = 40258, name = "Dark Vision Bandana" },
}

function HuntVaults.countChargedWards(mask)
	if not mask or mask < 0 then
		return 0
	end
	local count = 0
	for b = 0, 2 do
		if bit.band(mask, bit.lshift(1, b)) ~= 0 then
			count = count + 1
		end
	end
	return count
end

-- Portais (StepIn): actionid -> destino, requisito de level e storage
HuntVaults.GATES = {
	[45102] = { dest = HuntVaults.ASURA_MIRROR_RETURN, name = "Asura Mirror" },
	[45103] = {
		dest = HuntVaults.SUMMER_DEST,
		name = "Summer Court",
		minLevel = HuntVaults.MIN_LEVEL,
		reqStorage = Storage.TheDreamCourts.SummerCourtAccess,
		reqMsg = "Inicie a The Dream Courts Quest com a NPC Myzzi a nordeste de Edron (33273, 31722, 7) para atravessar o portal da Summer Court."
	},
	[45104] = { dest = HuntVaults.SUMMER_RETURN, name = "Summer Court" },
	[45105] = { dest = HuntVaults.WZ5_DEST, name = "Warzone 5", minLevel = HuntVaults.MIN_LEVEL },
	[45106] = { dest = HuntVaults.WZ5_RETURN, name = "Warzone 5" },
	[45109] = {
		dest = HuntVaults.SUMMER_RETURN,
		name = "Feyrist Meadows",
		reqStorage = Storage.TheDreamCourts.SummerCourtAccess,
		reqMsg = "Fale com a NPC Myzzi ao lado (hi -> help -> yes) para receber o encantamento de acesso a Feyrist e Summer Court."
	},
	[45116] = { dest = HuntVaults.MYZZI_RETURN, name = "Edron (Myzzi)" },
	[45112] = { dest = HuntVaults.ZARGANASH_HUB_DEST, name = "Zarganash (Soul War)", minLevel = HuntVaults.MIN_LEVEL },
	[45113] = { dest = HuntVaults.ZARGANASH_TIQUANDA_RETURN, name = "Tiquanda" },
	[45114] = { dest = HuntVaults.ROTTEN_VESTIBULE_DEST, name = "Rotten Blood Vestibule", minLevel = HuntVaults.MIN_LEVEL },
	[45115] = { dest = HuntVaults.ROTTEN_VENGOTH_RETURN, name = "Vengoth" },
}

-- Asura Mirror: rachaduras (45107, descem) e escadas de subida (45108)
HuntVaults.ASURA_STAIRS = {
	["24024,2021,8"] = Position(24061, 2021, 7),
	["24024,2021,9"] = Position(24061, 2021, 8),
	["24024,2021,10"] = Position(24061, 2021, 9),
	["24062,2021,7"] = Position(24025, 2021, 8),
	["24062,2021,8"] = Position(24025, 2021, 9),
	["24062,2021,9"] = Position(24025, 2021, 10),
}

local function tileHasActionId(tile, aid)
	local items = tile:getItems()
	if items then
		for i = 1, #items do
			if items[i]:getActionId() == aid then
				return true
			end
		end
	end
	return false
end

local function tileFindItem(tile, itemId)
	local items = tile:getItems()
	if items then
		for i = 1, #items do
			if items[i]:getId() == itemId then
				return items[i]
			end
		end
	end
	return nil
end

local function ensureItemWithAid(pos, itemId, aid)
	local tile = Tile(pos)
	if not tile then
		return
	end
	if tileHasActionId(tile, aid) then
		return
	end
	local existing = tileFindItem(tile, itemId)
	if existing then
		if existing:getActionId() == 0 then
			existing:setActionId(aid)
		end
		return
	end
	local created = Game.createItem(itemId, 1, pos)
	if created then
		created:setActionId(aid)
	end
end

local function ensureNpcAt(npcName, pos, clearItemIds)
	local tile = Tile(pos)
	if not tile then
		return
	end
	if clearItemIds then
		for i = 1, #clearItemIds do
			local blocker = tileFindItem(tile, clearItemIds[i])
			if blocker then
				blocker:remove()
			end
		end
	end
	local specs = Game.getSpectators(pos, false, false, 6, 6, 6, 6)
	for i = 1, #specs do
		local cr = specs[i]
		if cr:isNpc() and cr:getName():lower() == npcName:lower() then
			return
		end
	end
	Game.createNpc(npcName, pos, false, true)
end

function HuntVaults.installAll()
	if not Tile(HuntVaults.MYZZI_POS) then
		return false
	end

	-- Entradas principais Hunt Vaults
	ensureItemWithAid(HuntVaults.ASURA_MIRROR, HuntVaults.MIRROR_ID, HuntVaults.AID.ASURA_ENTRANCE)
	ensureItemWithAid(HuntVaults.SUMMER_PORTAL, HuntVaults.PORTAL_ID, HuntVaults.AID.SUMMER_ENTRANCE)
	ensureItemWithAid(HuntVaults.WZ5_PORTAL, HuntVaults.PORTAL_ID, HuntVaults.AID.WZ5_ENTRANCE)

	-- The Dream Courts: Myzzi (33273, 31722, 7), portal Edron<->Feyrist, Vanys e 3 Ward Stones
	ensureNpcAt("Myzzi", HuntVaults.MYZZI_POS, { 2767 })
	ensureNpcAt("Vanys", HuntVaults.VANYS_POS, nil)
	ensureItemWithAid(HuntVaults.MYZZI_TO_FEYRIST_PORTAL, HuntVaults.PORTAL_ID, HuntVaults.AID.MYZZI_FEYRIST_IN)
	ensureItemWithAid(HuntVaults.FEYRIST_TO_MYZZI_PORTAL, HuntVaults.PORTAL_ID, HuntVaults.AID.MYZZI_FEYRIST_OUT)
	for _, ws in pairs(HuntVaults.WARD_STONES) do
		ensureItemWithAid(ws.pos, HuntVaults.WARD_STONE_ID, HuntVaults.AID.SUMMER_WARD_STONE)
	end

	-- Soul War (Zarganash): entradas Tiquanda e Vengoth + portal de retorno no Hub
	ensureItemWithAid(HuntVaults.ZARGANASH_TIQUANDA_PORTAL, HuntVaults.FORCEFIELD_ID, HuntVaults.AID.ZARGANASH_IN)
	ensureItemWithAid(HuntVaults.ZARGANASH_VENGOTH_PORTAL, HuntVaults.FORCEFIELD_ID, HuntVaults.AID.ZARGANASH_IN)
	ensureItemWithAid(HuntVaults.ZARGANASH_HUB_EXIT_PORTAL, HuntVaults.FORCEFIELD_ID, HuntVaults.AID.ZARGANASH_OUT)

	-- Rotten Blood: entrada Vengoth <-> Blood Vestibule (NPC Bloodshade Sacrifice)
	ensureItemWithAid(HuntVaults.ROTTEN_VENGOTH_PORTAL, HuntVaults.FORCEFIELD_ID, HuntVaults.AID.ROTTEN_VEST_IN)
	ensureItemWithAid(HuntVaults.ROTTEN_VESTIBULE_EXIT_PORTAL, HuntVaults.PORTAL_ID, HuntVaults.AID.ROTTEN_VEST_OUT)

	-- Within the Tides (Marapur): alavanca de Timira the Many-Headed (aid 59822)
	ensureItemWithAid(HuntVaults.TIMIRA_LEVER_POS, HuntVaults.TIMIRA_LEVER_ID, 59822)

	-- Limpa portais sem destino mapeado
	if MapTeleportFixes and MapTeleportFixes.apply then
		MapTeleportFixes.apply()
	end
	return true
end

-- Quando recarregado em runtime via /reload (mapa já em memória), aplica imediatamente!
HuntVaults.installAll()
