-- Lote 4: Rotten Blood (Sanguine / Grand Sanguine) & Primal Ordeal (Gnomprona)

Lote4 = Lote4 or {}

Lote4.BAG_YOU_COVET = 39170
Lote4.PRIMAL_BAG = 38768
Lote4.SACRIFICIAL_PLATE = 39169
Lote4.DARKLIGHT_HEART = 39143
Lote4.TAINTED_HEART = 39144

Lote4.PRIMAL_ITEMS = {
	{ id = 38601, name = "spiritthorn armor" },
	{ id = 38602, name = "spiritthorn helmet" },
	{ id = 38614, name = "charged spiritthorn ring" },
	{ id = 38603, name = "alicorn headguard" },
	{ id = 38604, name = "alicorn quiver" },
	{ id = 38617, name = "charged alicorn ring" },
	{ id = 38605, name = "arcanomancer regalia" },
	{ id = 38606, name = "arcanomancer folio" },
	{ id = 38620, name = "charged arcanomancer sigil" },
	{ id = 38607, name = "arboreal crown" },
	{ id = 38608, name = "arboreal tome" },
	{ id = 38623, name = "charged arboreal ring" },
	{ id = 40262, name = "Ethereal Coned Hat" },
}

Lote4.SANGUINE_ITEMS = {
	{ id = 39145, name = "sanguine blade" },
	{ id = 39147, name = "sanguine cudgel" },
	{ id = 39149, name = "sanguine hatchet" },
	{ id = 39151, name = "sanguine razor" },
	{ id = 39153, name = "sanguine bludgeon" },
	{ id = 39155, name = "sanguine battleaxe" },
	{ id = 39157, name = "sanguine legs" },
	{ id = 39158, name = "sanguine bow" },
	{ id = 39160, name = "sanguine crossbow" },
	{ id = 39162, name = "sanguine greaves" },
	{ id = 39163, name = "sanguine coil" },
	{ id = 39165, name = "sanguine boots" },
	{ id = 39166, name = "sanguine rod" },
	{ id = 39168, name = "sanguine galoshes" },
	{ id = 40247, name = "Sanguine Trousers" },
	{ id = 40351, name = "Sanguine Claws" },
}

Lote4.GRAND_SANGUINE_ITEMS = {
	{ id = 39146, name = "grand sanguine blade" },
	{ id = 39148, name = "grand sanguine cudgel" },
	{ id = 39150, name = "grand sanguine hatchet" },
	{ id = 39152, name = "grand sanguine razor" },
	{ id = 39154, name = "grand sanguine bludgeon" },
	{ id = 39156, name = "grand sanguine battleaxe" },
	{ id = 39159, name = "grand sanguine bow" },
	{ id = 39161, name = "grand sanguine crossbow" },
	{ id = 39164, name = "grand sanguine coil" },
	{ id = 39167, name = "grand sanguine rod" },
	{ id = 40337, name = "Grand Sanguine Claws" },
}

Lote4.RB_ENTRANCES = {
	{ pos = Position(34092, 31978, 14), dest = Position(33842, 31651, 13) },
	{ pos = Position(33842, 31650, 13), dest = Position(34092, 31979, 14) },
	{ pos = Position(33905, 31693, 15), dest = Position(32971, 32368, 15) },
	{ pos = Position(34093, 32009, 14), dest = Position(33809, 31815, 13) },
	{ pos = Position(33809, 31814, 13), dest = Position(34092, 32009, 14) },
	{ pos = Position(33902, 31881, 15), dest = Position(33071, 32370, 15) },
	{ pos = Position(34120, 31978, 14), dest = Position(34101, 31678, 13) },
	{ pos = Position(34101, 31677, 13), dest = Position(34119, 31979, 14) },
	{ pos = Position(34065, 31716, 15), dest = Position(32971, 32336, 15) },
	{ pos = Position(34117, 32010, 15), dest = Position(34119, 31876, 14) },
	{ pos = Position(34119, 31875, 14), dest = Position(34118, 32010, 15) },
	{ pos = Position(34002, 31820, 15), dest = Position(33071, 32336, 15) },
	{ pos = Position(33069, 32405, 15), dest = Position(34106, 32052, 13) },
}

Lote4.GNOMPRONA_TPS = {
	{ pos = Position(33660, 32895, 14), dest = Position(33669, 32933, 15) },
	{ pos = Position(33671, 32933, 15), dest = Position(33660, 32897, 14) },
	{ pos = Position(33658, 32919, 15), dest = Position(33669, 32933, 15) },
	{ pos = Position(33714, 32797, 14), dest = Position(33556, 32754, 14), storage = Storage.PrimalOrdeal.MagmaBubbleKilled },
	{ pos = Position(33558, 32754, 14), dest = Position(33714, 32799, 14) },
	{ pos = Position(33567, 32758, 15), dest = Position(33520, 32871, 15) },
}

Lote4.GNOMPRONA_CARTS = {
	{ pos = Position(33543, 32912, 15), dest = Position(33637, 32841, 15) },
	{ pos = Position(33637, 32840, 15), dest = Position(33543, 32913, 15) },
	{ pos = Position(33546, 32911, 15), dest = Position(33765, 32909, 15) },
	{ pos = Position(33765, 32908, 15), dest = Position(33546, 32912, 15) },
	{ pos = Position(33549, 32912, 15), dest = Position(33563, 32862, 15) },
	{ pos = Position(33562, 32862, 15), dest = Position(33549, 32913, 15) },
	{ pos = Position(33571, 32868, 15), dest = Position(33592, 32909, 15) },
	{ pos = Position(33591, 32909, 15), dest = Position(33571, 32869, 15) },
	{ pos = Position(33597, 32914, 15), dest = Position(33662, 32976, 15) },
	{ pos = Position(33661, 32976, 15), dest = Position(33597, 32913, 15) },
}

Lote4.BOSS_LEVERS = {
	[59911] = {
		key = "murcion",
		bossName = "Murcion",
		bossPos = Position(33009, 32362, 15),
		minLevel = 250,
		timerStorage = Storage.RottenBlood.MurcionTimer,
		cooldown = 20 * 3600,
		extras = {
			{ name = "Mushroom", pos = Position(33006, 32365, 15) },
		},
		players = {
			{ pos = Position(32978, 32365, 15), dest = Position(33009, 32371, 15) },
			{ pos = Position(32977, 32365, 15), dest = Position(33009, 32371, 15) },
			{ pos = Position(32976, 32365, 15), dest = Position(33009, 32371, 15) },
			{ pos = Position(32975, 32365, 15), dest = Position(33009, 32371, 15) },
			{ pos = Position(32974, 32365, 15), dest = Position(33009, 32371, 15) },
		},
		specFrom = Position(32999, 32359, 15),
		specTo = Position(33019, 32376, 15),
		exit = Position(34093, 31980, 14),
	},
	[59912] = {
		key = "chagorz",
		bossName = "Chagorz",
		bossPos = Position(33044, 32361, 15),
		minLevel = 250,
		timerStorage = Storage.RottenBlood.ChagorzTimer,
		cooldown = 20 * 3600,
		extras = {
			{ name = "Converter", pos = Position(33041, 32364, 15) },
		},
		players = {
			{ pos = Position(33078, 32367, 15), dest = Position(33044, 32373, 15) },
			{ pos = Position(33077, 32367, 15), dest = Position(33044, 32373, 15) },
			{ pos = Position(33076, 32367, 15), dest = Position(33044, 32373, 15) },
			{ pos = Position(33075, 32367, 15), dest = Position(33044, 32373, 15) },
			{ pos = Position(33074, 32367, 15), dest = Position(33044, 32373, 15) },
		},
		specFrom = Position(33034, 32357, 15),
		specTo = Position(33052, 32376, 15),
		exit = Position(34093, 32007, 14),
	},
	[59913] = {
		key = "ichgahal",
		bossName = "Ichgahal",
		bossPos = Position(33008, 32333, 15),
		minLevel = 250,
		timerStorage = Storage.RottenBlood.IchgahalTimer,
		cooldown = 20 * 3600,
		extras = {
			{ name = "Darklight Emitter", pos = Position(33005, 32336, 15) },
		},
		players = {
			{ pos = Position(32978, 32333, 15), dest = Position(33004, 32341, 15) },
			{ pos = Position(32977, 32333, 15), dest = Position(33004, 32341, 15) },
			{ pos = Position(32976, 32333, 15), dest = Position(33004, 32341, 15) },
			{ pos = Position(32975, 32333, 15), dest = Position(33004, 32341, 15) },
			{ pos = Position(32974, 32333, 15), dest = Position(33004, 32341, 15) },
		},
		specFrom = Position(32998, 32326, 15),
		specTo = Position(33018, 32343, 15),
		exit = Position(34120, 31980, 14),
	},
	[59914] = {
		key = "vemiath",
		bossName = "Vemiath",
		bossPos = Position(33044, 32332, 15),
		minLevel = 250,
		timerStorage = Storage.RottenBlood.VemiathTimer,
		cooldown = 20 * 3600,
		extras = {
			{ name = "Darklight Matter", pos = Position(33041, 32335, 15) },
		},
		players = {
			{ pos = Position(33078, 32333, 15), dest = Position(33043, 32341, 15) },
			{ pos = Position(33077, 32333, 15), dest = Position(33043, 32341, 15) },
			{ pos = Position(33076, 32333, 15), dest = Position(33043, 32341, 15) },
			{ pos = Position(33075, 32333, 15), dest = Position(33043, 32341, 15) },
			{ pos = Position(33074, 32333, 15), dest = Position(33043, 32341, 15) },
		},
		specFrom = Position(33035, 32327, 15),
		specTo = Position(33053, 32345, 15),
		exit = Position(34119, 32009, 15),
	},
	[59915] = {
		key = "bakragore",
		bossName = "Bakragore",
		bossPos = Position(33044, 32394, 15),
		minLevel = 250,
		timerStorage = Storage.RottenBlood.BakragoreTimer,
		cooldown = 48 * 3600,
		extras = {
			{ name = "Elder Bloodjaw", pos = Position(33040, 32397, 15) },
			{ name = "Elder Bloodjaw", pos = Position(33048, 32397, 15) },
		},
		players = {
			{ pos = Position(33078, 32398, 15), dest = Position(33044, 32407, 15) },
			{ pos = Position(33077, 32398, 15), dest = Position(33044, 32407, 15) },
			{ pos = Position(33076, 32398, 15), dest = Position(33044, 32407, 15) },
			{ pos = Position(33075, 32398, 15), dest = Position(33044, 32407, 15) },
			{ pos = Position(33074, 32398, 15), dest = Position(33044, 32407, 15) },
		},
		specFrom = Position(33034, 32389, 15),
		specTo = Position(33053, 32410, 15),
		exit = Position(34106, 32052, 13),
	},
	[59916] = {
		key = "magma_bubble",
		bossName = "Magma Bubble",
		bossPos = Position(33654, 32909, 15),
		minLevel = 400,
		timerStorage = Storage.PrimalOrdeal.MagmaBubbleTimer,
		cooldown = 20 * 3600,
		extras = {
			{ name = "The End of Days", pos = Position(33650, 32905, 15) },
			{ name = "The End of Days", pos = Position(33657, 32905, 15) },
			{ name = "Magma Crystal", pos = Position(33647, 32891, 15) },
			{ name = "Magma Crystal", pos = Position(33647, 32926, 15) },
			{ name = "Magma Crystal", pos = Position(33670, 32898, 15) },
		},
		players = {
			{ pos = Position(33669, 32926, 15), dest = Position(33655, 32917, 15) },
			{ pos = Position(33669, 32927, 15), dest = Position(33655, 32917, 15) },
			{ pos = Position(33669, 32928, 15), dest = Position(33655, 32917, 15) },
			{ pos = Position(33669, 32929, 15), dest = Position(33655, 32917, 15) },
			{ pos = Position(33669, 32930, 15), dest = Position(33655, 32917, 15) },
		},
		specFrom = Position(33630, 32887, 15),
		specTo = Position(33672, 32921, 15),
		exit = Position(33659, 32897, 14),
	},
	[59917] = {
		key = "primal_menace",
		bossName = "The Primal Menace",
		bossPos = Position(33558, 32759, 15),
		minLevel = 400,
		timerStorage = Storage.PrimalOrdeal.PrimalMenaceTimer,
		cooldown = 20 * 3600,
		extras = {
			{ name = "Plunder Patriarch", pos = Position(33553, 32755, 15) },
			{ name = "Plunder Patriarch", pos = Position(33563, 32755, 15) },
		},
		players = {
			{ pos = Position(33548, 32752, 14), dest = Position(33565, 32758, 15) },
			{ pos = Position(33549, 32752, 14), dest = Position(33565, 32758, 15) },
			{ pos = Position(33550, 32752, 14), dest = Position(33565, 32758, 15) },
			{ pos = Position(33551, 32752, 14), dest = Position(33565, 32758, 15) },
			{ pos = Position(33552, 32752, 14), dest = Position(33565, 32758, 15) },
		},
		specFrom = Position(33547, 32749, 15),
		specTo = Position(33570, 32769, 15),
		exit = Position(33520, 32871, 15),
	},
}

Lote4._timeouts = Lote4._timeouts or {}

function Lote4.useBossLever(player, aid, bypassConfirm)
	local cfg = Lote4.BOSS_LEVERS[aid]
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
	local minLvl = cfg.minLevel or 250
	for _, entry in ipairs(active) do
		local p = entry.player
		local pGod = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(p)
		if not pGod and p:getLevel() < minLvl then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, p:getName() .. " requires level " .. minLvl .. ".")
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
				return Lote4.useBossLever(cp, aid, true)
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

	if Lote4._timeouts[cfg.key] then
		stopEvent(Lote4._timeouts[cfg.key])
	end
	Lote4._timeouts[cfg.key] = addEvent(function()
		local stillIn = SoulWar.getSpectatorsInBox(cfg.specFrom, cfg.specTo, true)
		for _, p in ipairs(stillIn) do
			p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Time ran out! You were removed from the boss room.")
			p:teleportTo(cfg.exit)
			cfg.exit:sendMagicEffect(CONST_ME_TELEPORT)
		end
		SoulWar.clearArena(cfg)
		Lote4._timeouts[cfg.key] = nil
	end, 15 * 60 * 1000)

	return true
end
