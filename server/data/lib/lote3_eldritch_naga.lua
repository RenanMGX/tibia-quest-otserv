-- Lote 3: Eldritch (Too Hot to Handle / Brainstealer) & Naga (Marapur / Timira)

Lote3 = Lote3 or {}

Lote3.ELDRITCH_CASKET = 37481
Lote3.TIMIRA_PORTAL_ID = 37223

Lote3.ELDRITCH_ITEMS = {
	{ id = 37396, name = "eldritch shield" },
	{ id = 37397, name = "eldritch claymore" },
	{ id = 37398, name = "gilded eldritch claymore" },
	{ id = 37399, name = "eldritch warmace" },
	{ id = 37400, name = "gilded eldritch warmace" },
	{ id = 37401, name = "eldritch greataxe" },
	{ id = 37402, name = "gilded eldritch greataxe" },
	{ id = 37403, name = "eldritch cuirass" },
	{ id = 37404, name = "eldritch bow" },
	{ id = 37405, name = "gilded eldritch bow" },
	{ id = 37406, name = "eldritch quiver" },
	{ id = 37407, name = "eldritch breeches" },
	{ id = 37408, name = "eldritch wand" },
	{ id = 37409, name = "gilded eldritch wand" },
	{ id = 37410, name = "eldritch cowl" },
	{ id = 37411, name = "eldritch hood" },
	{ id = 37412, name = "eldritch folio" },
	{ id = 37413, name = "eldritch tome" },
	{ id = 37414, name = "eldritch rod" },
	{ id = 37415, name = "gilded eldritch rod" },
	{ id = 40333, name = "Eldritch Crescent Moon Spade" },
	{ id = 40336, name = "Gilded Eldritch Crescent Moon Spade" },
	{ id = 40209, name = "Eldritch Monk Boots" },
}

Lote3.NAGA_ITEMS = {
	{ id = 38312, name = "naga sword" },
	{ id = 38313, name = "naga axe" },
	{ id = 38314, name = "naga club" },
	{ id = 38315, name = "frostflower boots" },
	{ id = 38316, name = "naga crossbow" },
	{ id = 38317, name = "naga quiver" },
	{ id = 38318, name = "feverbloom boots" },
	{ id = 38319, name = "naga wand" },
	{ id = 38320, name = "naga rod" },
	{ id = 38321, name = "dawnfire sherwani" },
	{ id = 38322, name = "midnight tunic" },
	{ id = 38323, name = "dawnfire pantaloons" },
	{ id = 38324, name = "midnight sarong" },
	{ id = 38349, name = "enchanted turtle amulet" },
	{ id = 40343, name = "Naga Katar" },
	{ id = 40184, name = "Naga Tanko" },
}

Lote3.TIMIRA_PORTALS = {
	{ from = Position(33803, 32700, 7), to = Position(33806, 32700, 8) },
	{ from = Position(33802, 32700, 8), to = Position(33804, 32702, 7) },
	{ from = Position(33790, 32678, 10), to = Position(33810, 32699, 8) },
	{ from = Position(33787, 32699, 10), to = Position(33790, 32706, 9) },
	{ from = Position(33788, 32708, 9), to = Position(33810, 32699, 8) },
	{ from = Position(33804, 32704, 9), to = Position(33810, 32705, 9) },
	{ from = Position(33816, 32710, 9), to = Position(33804, 32702, 7) },
}

Lote3.WZ789_STEP = {
	{ from = Position(32600, 31866, 9), to = Position(32600, 31863, 9) },
	{ from = Position(32600, 31864, 9), to = Position(32600, 31867, 9) },
	{ from = Position(32601, 31866, 9), to = Position(32601, 31863, 9) },
	{ from = Position(32601, 31864, 9), to = Position(32601, 31867, 9) },
}

Lote3.BOSS_LEVERS = {
	[59821] = {
		key = "brainstealer",
		bossName = "The Brainstealer",
		bossPos = Position(32499, 31124, 15),
		timerStorage = Storage.TooHotToHandle.BrainstealerTimer,
		cooldown = 20 * 3600,
		extras = {
			{ name = "Brain Parasite", pos = Position(32497, 31122, 15) },
			{ name = "Brain Parasite", pos = Position(32501, 31122, 15) },
		},
		players = {
			{ pos = Position(32530, 31122, 15), dest = Position(32495, 31129, 15) },
			{ pos = Position(32531, 31122, 15), dest = Position(32495, 31129, 15) },
			{ pos = Position(32532, 31122, 15), dest = Position(32495, 31129, 15) },
			{ pos = Position(32533, 31122, 15), dest = Position(32495, 31129, 15) },
			{ pos = Position(32534, 31122, 15), dest = Position(32495, 31129, 15) },
		},
		specFrom = Position(32490, 31117, 15),
		specTo = Position(32506, 31132, 15),
		exit = Position(32536, 31122, 15),
	},
	[59822] = {
		key = "timira",
		bossName = "Timira the Many-Headed",
		bossPos = Position(33815, 32703, 9),
		timerStorage = Storage.Marapur.TimiraTimer,
		cooldown = 20 * 3600,
		extras = {
			{ name = "Rogue Naga", pos = Position(33812, 32700, 9) },
			{ name = "Corrupt Naga", pos = Position(33818, 32700, 9) },
		},
		players = {
			{ pos = Position(33809, 32702, 8), dest = Position(33810, 32705, 9) },
			{ pos = Position(33808, 32702, 8), dest = Position(33810, 32705, 9) },
			{ pos = Position(33807, 32702, 8), dest = Position(33810, 32705, 9) },
			{ pos = Position(33806, 32702, 8), dest = Position(33810, 32705, 9) },
			{ pos = Position(33805, 32702, 8), dest = Position(33810, 32705, 9) },
		},
		specFrom = Position(33803, 32690, 9),
		specTo = Position(33828, 32715, 9),
		exit = Position(33804, 32702, 7),
	},
}

Lote3._timeouts = Lote3._timeouts or {}

function Lote3.useBossLever(player, aid, bypassConfirm)
	local cfg = Lote3.BOSS_LEVERS[aid]
	if not cfg then
		return false
	end
	local active = {}
	for _, slot in ipairs(cfg.players) do
		local tile = Tile(slot.pos)
		if tile then
			local top = tile:getTopCreature()
			if top and top:isPlayer() then
				table.insert(active, { player = top, dest = slot.dest })
			end
		end
	end
	if #active == 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Stand on the tiles in front of the lever to challenge " .. cfg.bossName .. ".")
		return true
	end

	local occupants = SoulWar.getSpectatorsInBox(cfg.specFrom, cfg.specTo, true)
	if #occupants > 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Someone is already inside the boss chamber.")
		return true
	end

	local now = os.time()
	for _, entry in ipairs(active) do
		local p = entry.player
		local pGod = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(p)
		if not pGod and p:getLevel() < 250 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, p:getName() .. " requires level 250.")
			return true
		end
		local nextAt = p:getStorageValue(cfg.timerStorage)
		if not pGod and nextAt > now then
			local rem = nextAt - now
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("%s must wait %dh %dm before fighting %s again.", p:getName(), math.floor(rem / 3600), math.floor((rem % 3600) / 60), cfg.bossName))
			return true
		end
	end

	if not bypassConfirm and LeverConfirm and #active < #cfg.players then
		return LeverConfirm.requestOrProceed(player, {
			questName = cfg.bossName,
			bossOrGoal = cfg.bossName,
			currentCount = #active,
			recommendedCount = #cfg.players,
			refPos = cfg.players[1].pos,
			maxDist = 8,
			onExecute = function(cp)
				return Lote3.useBossLever(cp, aid, true)
			end
		})
	end

	SoulWar.clearArena(cfg)
	local boss = Game.createMonster(cfg.bossName, cfg.bossPos, true, true)
	if not boss then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Failed to summon boss.")
		return true
	end
	if cfg.extras then
		for _, ex in ipairs(cfg.extras) do
			Game.createMonster(ex.name, ex.pos, true, true)
		end
	end

	for _, entry in ipairs(active) do
		local p = entry.player
		if not (StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(p)) then
			p:setStorageValue(cfg.timerStorage, now + cfg.cooldown)
		end
		p:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		p:teleportTo(entry.dest)
		entry.dest:sendMagicEffect(CONST_ME_TELEPORT)
	end

	if Lote3._timeouts[cfg.key] then
		stopEvent(Lote3._timeouts[cfg.key])
	end
	Lote3._timeouts[cfg.key] = addEvent(function()
		local stillIn = SoulWar.getSpectatorsInBox(cfg.specFrom, cfg.specTo, true)
		for _, p in ipairs(stillIn) do
			p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Time ran out! You were removed from the boss room.")
			p:teleportTo(cfg.exit)
			cfg.exit:sendMagicEffect(CONST_ME_TELEPORT)
		end
		SoulWar.clearArena(cfg)
		Lote3._timeouts[cfg.key] = nil
	end, 15 * 60 * 1000)

	return true
end
