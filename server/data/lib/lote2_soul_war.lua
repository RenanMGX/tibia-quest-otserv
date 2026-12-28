-- Lote 2: Soul War Quest Library (OTX 3.7)

SoulWar = SoulWar or {}

SoulWar.ID = {
	BAG_YOU_DESIRE = 37049,
	SHRINES = {
		[36734] = 1,
		[36735] = 2,
		[36736] = 4,
		[36737] = 8,
	},
	EBB_DOOR = 36878,
	MIRROR = 36881,
	BROKEN_MIRROR = 36882,
	VORTEX_INACTIVE = 36884,
	VORTEX_ACTIVE = 36885,
	CONDENSED_REMORSE = 36886,
	SORROW = 36887,
	BLOOD_CLOAK = { 36924, 37014, 37015 },
	WEEPING_SOUL_CORPSE = 36945,
	SEARING_FIRE = 36946,
	GREEDY_MAW = 36959,
	MORTAL_ESSENCE = 36960,
	DEAD_ASPECT = 36994,
	CLEANSED_SANITY = 36995,
	NECROMANTIC_REMAINS = 36999,
	PULSATING_ENERGY = 37013,
	SPECTRAL_HORSESHOE = 37026,
	SPECTRAL_SADDLE = 37027,
	SPECTRAL_HORSESHOES = 37028,
	SKULL_OF_A_BEAST = 37029,
}

SoulWar.PHANTASMAL_JADE_MOUNT = 138
SoulWar.REVENANT_OUTFITS = { [0] = 1155, [1] = 1154 }

SoulWar.FINAL_REWARDS = {
	{ id = 37031, name = "soulcutter" },
	{ id = 37032, name = "soulshredder" },
	{ id = 37033, name = "soulbiter" },
	{ id = 37034, name = "souleater" },
	{ id = 37035, name = "soulcrusher" },
	{ id = 37036, name = "soulmaimer" },
	{ id = 37037, name = "soulbleeder" },
	{ id = 37038, name = "soulpiercer" },
	{ id = 37039, name = "soultainter" },
	{ id = 37040, name = "soulhexer" },
	{ id = 37041, name = "soulshanks" },
	{ id = 37042, name = "soulstrider" },
	{ id = 37043, name = "soulshell" },
	{ id = 37044, name = "soulmantle" },
	{ id = 37045, name = "soulshroud" },
	{ id = 37046, name = "pair of soulwalkers" },
	{ id = 37047, name = "pair of soulstalkers" },
	{ id = 37048, name = "soulbastion" },
	{ id = 40354, name = "Soulkamas" },
	{ id = 40191, name = "Soulgarb" },
	{ id = 40219, name = "Soulsoles" },
}

SoulWar.MINI_BOSSES = {
	["Goshnar's Malice"] = { storage = Storage.SoulWar.MaliceKilled, label = "Goshnar's Malice" },
	["Goshnar's Hatred"] = { storage = Storage.SoulWar.HatredKilled, label = "Goshnar's Hatred" },
	["Goshnar's Spite"] = { storage = Storage.SoulWar.SpiteKilled, label = "Goshnar's Spite" },
	["Goshnar's Cruelty"] = { storage = Storage.SoulWar.CrueltyKilled, label = "Goshnar's Cruelty" },
	["Goshnar's Greed"] = { storage = Storage.SoulWar.GreedKilled, label = "Goshnar's Greed" },
}

SoulWar.TAINT_NAMES = {
	"Goshnar's Malice",
	"Phantasmal Curse",
	"Darkness",
	"Zarganash's Wrath",
	"Goshnar's Megalomania",
}

SoulWar.TAINT_DURATION = 14 * 24 * 60 * 60
SoulWar.EXIT_POS = Position(33621, 31427, 10)

SoulWar.HUNT_PORTALS = {
	{ from = Position(33615, 31422, 10), to = Position(34009, 31014, 9) },
	{ from = Position(33618, 31422, 10), to = Position(33972, 31041, 11) },
	{ from = Position(33621, 31422, 10), to = Position(33894, 31019, 8) },
	{ from = Position(33624, 31422, 10), to = Position(33858, 31831, 3) },
	{ from = Position(33627, 31422, 10), to = Position(33887, 31188, 10) },
}

SoulWar.CRUELTY_PORTALS = {
	{ from = Position(33889, 31873, 3), to = Position(33830, 31881, 4), req = 1, needed = 40, name = "first floor" },
	{ from = Position(33829, 31880, 4), to = Position(33856, 31889, 5), req = 2, needed = 55, name = "second floor" },
	{ from = Position(33856, 31884, 5), to = Position(33857, 31865, 6), req = 3, needed = 70, name = "third floor" },
}

SoulWar.APPARITIONS = {
	{ name = "Druid's Apparition", storage = Storage.SoulWar.ApparitionDruid },
	{ name = "Knight's Apparition", storage = Storage.SoulWar.ApparitionKnight },
	{ name = "Paladin's Apparition", storage = Storage.SoulWar.ApparitionPaladin },
	{ name = "Sorcerer's Apparition", storage = Storage.SoulWar.ApparitionSorcerer },
}

SoulWar.ZONE_AMBUSH = {
	{ x1 = 33805, x2 = 33920, y1 = 31815, y2 = 31925, z1 = 2, z2 = 6, monsters = { "Cloak of Terror", "Vibrant Phantom", "Courage Leech" } },
	{ x1 = 33875, x2 = 33965, y1 = 30990, y2 = 31145, z1 = 8, z2 = 9, monsters = { "Bony Sea Devil", "Capricious Phantom", "Turbulent Elemental" } },
	{ x1 = 33970, x2 = 34055, y1 = 30985, y2 = 31115, z1 = 9, z2 = 11, monsters = { "Brachiodemon", "Infernal Demon", "Infernal Phantom" } },
	{ x1 = 33905, x2 = 33980, y1 = 30980, y2 = 31105, z1 = 11, z2 = 13, monsters = { "Branchy Crawler", "Mould Phantom", "Rotten Golem" } },
	{ x1 = 33880, x2 = 33990, y1 = 31160, y2 = 31245, z1 = 9, z2 = 13, monsters = { "Many Faces", "Distorted Phantom", "Mirror Image" } },
}

SoulWar.BOAT_TELEPORTS = {
	{ {33919,31019,8},{33923,31019,8} }, { {33919,31020,8},{33923,31020,8} }, { {33919,31021,8},{33923,31021,8} }, { {33919,31022,8},{33923,31022,8} },
	{ {33922,31019,8},{33918,31019,8} }, { {33922,31020,8},{33918,31020,8} }, { {33922,31021,8},{33918,31021,8} }, { {33922,31022,8},{33918,31022,8} },
	{ {33926,31019,8},{33930,31019,8} }, { {33926,31020,8},{33930,31020,8} }, { {33926,31021,8},{33930,31021,8} }, { {33926,31022,8},{33930,31022,8} },
	{ {33929,31019,8},{33925,31019,8} }, { {33929,31020,8},{33925,31020,8} }, { {33929,31021,8},{33925,31021,8} }, { {33929,31022,8},{33925,31022,8} },
	{ {33929,31045,8},{33925,31045,8} }, { {33929,31046,8},{33925,31046,8} }, { {33929,31047,8},{33925,31047,8} }, { {33929,31048,8},{33925,31048,8} },
	{ {33926,31045,8},{33930,31045,8} }, { {33926,31046,8},{33930,31046,8} }, { {33926,31047,8},{33930,31047,8} }, { {33926,31048,8},{33930,31048,8} },
	{ {33922,31045,8},{33918,31045,8} }, { {33922,31046,8},{33918,31046,8} }, { {33922,31047,8},{33918,31047,8} }, { {33922,31048,8},{33918,31048,8} },
	{ {33919,31045,8},{33923,31045,8} }, { {33919,31046,8},{33923,31046,8} }, { {33919,31047,8},{33923,31047,8} }, { {33919,31048,8},{33923,31048,8} },
	{ {33896,31055,8},{33896,31059,8} }, { {33897,31055,8},{33897,31059,8} }, { {33898,31055,8},{33898,31059,8} }, { {33899,31055,8},{33899,31059,8} }, { {33900,31055,8},{33900,31059,8} }, { {33901,31055,8},{33901,31059,8} },
	{ {33896,31058,8},{33896,31054,8} }, { {33897,31058,8},{33897,31054,8} }, { {33898,31058,8},{33898,31054,8} }, { {33899,31058,8},{33899,31054,8} }, { {33900,31058,8},{33900,31054,8} }, { {33901,31058,8},{33901,31054,8} },
	{ {33896,31061,8},{33896,31065,8} }, { {33897,31061,8},{33897,31065,8} }, { {33898,31061,8},{33898,31065,8} }, { {33899,31061,8},{33899,31065,8} }, { {33900,31061,8},{33900,31065,8} }, { {33901,31061,8},{33901,31065,8} },
	{ {33896,31064,8},{33896,31060,8} }, { {33897,31064,8},{33897,31060,8} }, { {33898,31064,8},{33898,31060,8} }, { {33899,31064,8},{33899,31060,8} }, { {33900,31064,8},{33900,31060,8} }, { {33901,31064,8},{33901,31060,8} },
	{ {33899,31099,8},{33899,31103,8} }, { {33900,31099,8},{33900,31103,8} }, { {33901,31099,8},{33901,31103,8} }, { {33902,31099,8},{33902,31103,8} }, { {33903,31099,8},{33903,31103,8} }, { {33904,31099,8},{33904,31103,8} }, { {33905,31099,8},{33905,31103,8} },
	{ {33899,31102,8},{33899,31098,8} }, { {33900,31102,8},{33900,31098,8} }, { {33901,31102,8},{33901,31098,8} }, { {33902,31102,8},{33902,31098,8} }, { {33903,31102,8},{33903,31098,8} }, { {33904,31102,8},{33904,31098,8} }, { {33905,31102,8},{33905,31098,8} },
	{ {33899,31105,8},{33899,31109,8} }, { {33900,31105,8},{33900,31109,8} }, { {33901,31105,8},{33901,31109,8} }, { {33902,31105,8},{33902,31109,8} }, { {33903,31105,8},{33903,31109,8} }, { {33904,31105,8},{33904,31109,8} }, { {33905,31105,8},{33905,31109,8} },
	{ {33899,31108,8},{33899,31104,8} }, { {33900,31108,8},{33900,31104,8} }, { {33901,31108,8},{33901,31104,8} }, { {33902,31108,8},{33902,31104,8} }, { {33903,31108,8},{33903,31104,8} }, { {33904,31108,8},{33904,31104,8} }, { {33905,31108,8},{33905,31104,8} },
	{ {33913,31112,8},{33917,31112,8} }, { {33913,31113,8},{33917,31113,8} }, { {33913,31114,8},{33917,31114,8} }, { {33913,31115,8},{33917,31115,8} }, { {33913,31116,8},{33917,31116,8} },
	{ {33916,31112,8},{33912,31112,8} }, { {33916,31113,8},{33912,31113,8} }, { {33916,31114,8},{33912,31114,8} }, { {33916,31115,8},{33912,31115,8} }, { {33916,31116,8},{33912,31116,8} },
	{ {33918,31112,8},{33922,31112,8} }, { {33918,31113,8},{33922,31113,8} }, { {33918,31114,8},{33922,31114,8} }, { {33918,31115,8},{33922,31115,8} }, { {33918,31116,8},{33922,31116,8} },
	{ {33921,31112,8},{33917,31112,8} }, { {33921,31113,8},{33917,31113,8} }, { {33921,31114,8},{33917,31114,8} }, { {33921,31115,8},{33917,31115,8} }, { {33921,31116,8},{33917,31116,8} },
	{ {33936,31087,8},{33936,31091,8} }, { {33937,31087,8},{33937,31091,8} }, { {33938,31087,8},{33938,31091,8} }, { {33939,31087,8},{33939,31091,8} }, { {33940,31087,8},{33940,31091,8} }, { {33941,31087,8},{33941,31091,8} },
	{ {33936,31090,8},{33936,31086,8} }, { {33937,31090,8},{33937,31086,8} }, { {33938,31090,8},{33938,31086,8} }, { {33939,31090,8},{33939,31086,8} }, { {33940,31090,8},{33940,31086,8} }, { {33941,31090,8},{33941,31086,8} },
	{ {33936,31095,8},{33934,31099,8} }, { {33937,31095,8},{33935,31099,8} }, { {33938,31095,8},{33936,31099,8} }, { {33939,31095,8},{33937,31099,8} }, { {33940,31095,8},{33938,31099,8} }, { {33941,31095,8},{33939,31099,8} },
	{ {33934,31098,8},{33936,31094,8} }, { {33935,31098,8},{33937,31094,8} }, { {33936,31098,8},{33938,31094,8} }, { {33937,31098,8},{33939,31094,8} }, { {33938,31098,8},{33940,31094,8} }, { {33939,31098,8},{33941,31094,8} }, { {33940,31098,8},{33942,31094,8} },
	{ {33939,31064,8},{33939,31060,8} }, { {33940,31064,8},{33940,31060,8} }, { {33941,31064,8},{33941,31060,8} }, { {33942,31064,8},{33942,31060,8} }, { {33943,31064,8},{33943,31060,8} }, { {33944,31064,8},{33944,31060,8} },
	{ {33939,31061,8},{33939,31065,8} }, { {33940,31061,8},{33940,31065,8} }, { {33941,31061,8},{33941,31065,8} }, { {33942,31061,8},{33942,31065,8} }, { {33943,31061,8},{33943,31065,8} }, { {33944,31061,8},{33944,31065,8} },
	{ {33939,31058,8},{33939,31054,8} }, { {33940,31058,8},{33940,31054,8} }, { {33941,31058,8},{33941,31054,8} }, { {33942,31058,8},{33942,31054,8} }, { {33943,31058,8},{33943,31054,8} }, { {33944,31058,8},{33944,31054,8} },
	{ {33939,31055,8},{33939,31059,8} }, { {33940,31055,8},{33940,31059,8} }, { {33941,31055,8},{33941,31059,8} }, { {33942,31055,8},{33942,31059,8} }, { {33943,31055,8},{33943,31059,8} }, { {33944,31055,8},{33944,31059,8} },
	{ {33934,31108,8},{33938,31108,8} }, { {33934,31109,8},{33938,31109,8} }, { {33934,31110,8},{33938,31110,8} }, { {33934,31111,8},{33938,31111,8} }, { {33934,31112,8},{33938,31112,8} },
	{ {33937,31108,8},{33933,31108,8} }, { {33937,31109,8},{33933,31109,8} }, { {33937,31110,8},{33933,31110,8} }, { {33937,31111,8},{33933,31111,8} }, { {33937,31112,8},{33933,31112,8} },
	{ {33942,31108,8},{33946,31108,8} }, { {33942,31109,8},{33946,31109,8} }, { {33942,31110,8},{33946,31110,8} }, { {33942,31111,8},{33946,31111,8} }, { {33942,31112,8},{33946,31112,8} },
	{ {33945,31108,8},{33941,31108,8} }, { {33945,31109,8},{33941,31109,8} }, { {33945,31110,8},{33941,31110,8} }, { {33945,31111,8},{33941,31111,8} }, { {33945,31112,8},{33941,31112,8} },
}

SoulWar.RAIDS = {
	{
		global = GlobalStorage.SoulWar.Raid1Active,
		z = 9, yTrigger = 31049, xMin = 34012, xMax = 34015,
		areaFrom = Position(33985, 31053, 9), areaTo = Position(34045, 31077, 9),
		spawns = {
			Position(33991, 31064, 9), Position(34034, 31060, 9), Position(34028, 31067, 9),
			Position(34020, 31067, 9), Position(34008, 31067, 9), Position(34001, 31059, 9),
		},
	},
	{
		global = GlobalStorage.SoulWar.Raid2Active,
		z = 10, yTrigger = 31075, xMin = 34010, xMax = 34012,
		areaFrom = Position(33988, 31042, 10), areaTo = Position(34043, 31068, 10),
		spawns = {
			Position(33999, 31046, 10), Position(34011, 31047, 10), Position(34015, 31052, 10),
			Position(34021, 31044, 10), Position(34029, 31054, 10), Position(34012, 31061, 10),
		},
	},
	{
		global = GlobalStorage.SoulWar.Raid3Active,
		z = 11, yTrigger = 31036, xMin = 34009, xMax = 34014,
		areaFrom = Position(33987, 31043, 11), areaTo = Position(34044, 31076, 11),
		spawns = {
			Position(34005, 31049, 11), Position(33999, 31051, 11), Position(33995, 31055, 11),
			Position(34016, 31068, 11), Position(34030, 31070, 11), Position(34013, 31058, 11),
		},
	},
}

SoulWar.GREED_POSITIONS = {
	["Greedbeast"] = Position(33744, 31666, 14),
	["Soulsnatcher"] = Position(33747, 31668, 14),
	["Weak Soul"] = Position(33750, 31666, 14),
	["Strong Soul"] = Position(33744, 31666, 14),
	["Powerful Soul"] = Position(33744, 31666, 14),
}

SoulWar.SPITE_FIRE_POSITIONS = {
	Position(33743, 31628, 14),
	Position(33736, 31632, 14),
	Position(33750, 31632, 14),
	Position(33743, 31636, 14),
}

SoulWar.BOSS_LEVERS = {
	[59721] = {
		key = "malice",
		bossName = "Goshnar's Malice",
		bossPos = Position(33709, 31599, 14),
		timerStorage = Storage.SoulWar.TimerMalice,
		cooldown = 20 * 3600,
		players = {
			{ pos = Position(33679, 31599, 14), dest = Position(33710, 31605, 14) },
			{ pos = Position(33680, 31599, 14), dest = Position(33710, 31605, 14) },
			{ pos = Position(33681, 31599, 14), dest = Position(33710, 31605, 14) },
			{ pos = Position(33682, 31599, 14), dest = Position(33710, 31605, 14) },
			{ pos = Position(33683, 31599, 14), dest = Position(33710, 31605, 14) },
		},
		specFrom = Position(33699, 31590, 14),
		specTo = Position(33718, 31607, 14),
		onStart = function()
			addEvent(SoulWar.spawnSoulCage, 18000)
		end,
	},
	[59722] = {
		key = "hatred",
		bossName = "Goshnar's Hatred",
		bossPos = Position(33744, 31599, 14),
		timerStorage = Storage.SoulWar.TimerHatred,
		cooldown = 20 * 3600,
		extras = {
			{ name = "Ashes of Burning Hatred", pos = Position(33743, 31599, 14) },
		},
		players = {
			{ pos = Position(33773, 31601, 14), dest = Position(33743, 31604, 14) },
			{ pos = Position(33774, 31601, 14), dest = Position(33743, 31604, 14) },
			{ pos = Position(33775, 31601, 14), dest = Position(33743, 31604, 14) },
			{ pos = Position(33776, 31601, 14), dest = Position(33743, 31604, 14) },
			{ pos = Position(33777, 31601, 14), dest = Position(33743, 31604, 14) },
		},
		specFrom = Position(33735, 31592, 14),
		specTo = Position(33751, 31606, 14),
		onStart = function()
			Game.setStorageValue(GlobalStorage.SoulWar.BurningHatredTime, 180)
		end,
	},
	[59723] = {
		key = "spite",
		bossName = "Goshnar's Spite",
		bossPos = Position(33743, 31632, 14),
		timerStorage = Storage.SoulWar.TimerSpite,
		cooldown = 20 * 3600,
		players = {
			{ pos = Position(33774, 31634, 14), dest = Position(33742, 31639, 14) },
			{ pos = Position(33775, 31634, 14), dest = Position(33742, 31639, 14) },
			{ pos = Position(33776, 31634, 14), dest = Position(33742, 31639, 14) },
			{ pos = Position(33777, 31634, 14), dest = Position(33742, 31639, 14) },
			{ pos = Position(33778, 31634, 14), dest = Position(33742, 31639, 14) },
		},
		specFrom = Position(33734, 31624, 14),
		specTo = Position(33751, 31640, 14),
		onStart = function()
			addEvent(SoulWar.spawnSpiteFire, 12000)
		end,
	},
	[59724] = {
		key = "greed",
		bossName = "Goshnar's Greed",
		bossPos = Position(33746, 31666, 14),
		timerStorage = Storage.SoulWar.TimerGreed,
		cooldown = 20 * 3600,
		extras = {
			{ name = "Greedbeast", pos = Position(33744, 31666, 14) },
			{ name = "Soulsnatcher", pos = Position(33747, 31668, 14) },
			{ name = "Weak Soul", pos = Position(33750, 31666, 14) },
		},
		players = {
			{ pos = Position(33776, 31665, 14), dest = Position(33747, 31671, 14) },
			{ pos = Position(33777, 31665, 14), dest = Position(33747, 31671, 14) },
			{ pos = Position(33778, 31665, 14), dest = Position(33747, 31671, 14) },
			{ pos = Position(33779, 31665, 14), dest = Position(33747, 31671, 14) },
			{ pos = Position(33780, 31665, 14), dest = Position(33747, 31671, 14) },
		},
		specFrom = Position(33737, 31658, 14),
		specTo = Position(33755, 31673, 14),
	},
	[59725] = {
		key = "cruelty",
		bossName = "Goshnar's Cruelty",
		bossPos = Position(33856, 31866, 7),
		timerStorage = Storage.SoulWar.TimerCruelty,
		cooldown = 20 * 3600,
		extras = {
			{ name = "A Greedy Eye", pos = Position(33856, 31858, 7) },
		},
		players = {
			{ pos = Position(33854, 31854, 6), dest = Position(33856, 31872, 7) },
			{ pos = Position(33855, 31854, 6), dest = Position(33856, 31872, 7) },
			{ pos = Position(33856, 31854, 6), dest = Position(33856, 31872, 7) },
			{ pos = Position(33857, 31854, 6), dest = Position(33856, 31872, 7) },
			{ pos = Position(33858, 31854, 6), dest = Position(33856, 31872, 7) },
		},
		specFrom = Position(33847, 31858, 7),
		specTo = Position(33864, 31874, 7),
		onStart = function()
			Game.setStorageValue(GlobalStorage.SoulWar.CrueltyDefenseDrain, 0)
		end,
	},
	[59726] = {
		key = "megalomania",
		bossName = "Goshnar's Megalomania Purple",
		bossPos = Position(33710, 31634, 14),
		timerStorage = Storage.SoulWar.TimerMegalomania,
		cooldown = 20 * 3600,
		extras = {
			{ name = "Aspect of Power", pos = Position(33710, 31635, 14) },
			{ name = "Necromantic Focus", pos = Position(33704, 31634, 14) },
			{ name = "Necromantic Focus", pos = Position(33716, 31634, 14) },
		},
		players = {
			{ pos = Position(33676, 31634, 14), dest = Position(33710, 31639, 14) },
			{ pos = Position(33677, 31634, 14), dest = Position(33710, 31639, 14) },
			{ pos = Position(33678, 31634, 14), dest = Position(33710, 31639, 14) },
			{ pos = Position(33679, 31634, 14), dest = Position(33710, 31639, 14) },
			{ pos = Position(33680, 31634, 14), dest = Position(33710, 31639, 14) },
		},
		specFrom = Position(33701, 31626, 14),
		specTo = Position(33719, 31642, 14),
		onStart = function()
			Game.setStorageValue(GlobalStorage.SoulWar.MegalomaniaEmpowered, 0)
			SoulWar.resetMegalomaniaState()
		end,
	},
}

SoulWar._timeouts = SoulWar._timeouts or {}
SoulWar._megaAspectKills = SoulWar._megaAspectKills or 0
SoulWar._megaLastWarn = SoulWar._megaLastWarn or 0

function SoulWar.resetMegalomaniaState()
	SoulWar._megaAspectKills = 0
	SoulWar._megaLastWarn = 0
	if SoulWar._megaBlueTimer then
		stopEvent(SoulWar._megaBlueTimer)
		SoulWar._megaBlueTimer = nil
	end
	if SoulWar._megaPurpleTimer then
		stopEvent(SoulWar._megaPurpleTimer)
		SoulWar._megaPurpleTimer = nil
	end
end

function SoulWar.getTaintCount(player)
	local c = player:getStorageValue(Storage.SoulWar.TaintCount)
	return (c > 0) and c or 0
end

function SoulWar.checkTaintReset(player, force)
	local firstTime = player:getStorageValue(Storage.SoulWar.FirstTaintTime)
	local tCount = SoulWar.getTaintCount(player)
	if tCount <= 0 then
		return
	end
	if force or (firstTime > 0 and os.time() >= firstTime + SoulWar.TAINT_DURATION) then
		player:setStorageValue(Storage.SoulWar.TaintCount, 0)
		player:setStorageValue(Storage.SoulWar.FirstTaintTime, -1)
		for _, info in pairs(SoulWar.MINI_BOSSES) do
			player:setStorageValue(info.storage, -1)
		end
		if force then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Your Goshnar's taints have been cleansed.")
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Your Goshnar's taints have been reset after 14 days.")
		end
	end
end

function SoulWar.addNextTaint(player)
	SoulWar.checkTaintReset(player, false)
	local cur = SoulWar.getTaintCount(player)
	if cur >= 5 then
		return
	end
	if cur == 0 then
		player:setStorageValue(Storage.SoulWar.FirstTaintTime, os.time())
	end
	local nxt = cur + 1
	player:setStorageValue(Storage.SoulWar.TaintCount, nxt)
	local tName = SoulWar.TAINT_NAMES[nxt] or "Taint"
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You received Goshnar's taint #%d: %s.", nxt, tName))
end

function SoulWar.isInsideRect(pos, p1, p2)
	return pos.z >= math.min(p1.z, p2.z) and pos.z <= math.max(p1.z, p2.z)
		and pos.x >= math.min(p1.x, p2.x) and pos.x <= math.max(p1.x, p2.x)
		and pos.y >= math.min(p1.y, p2.y) and pos.y <= math.max(p1.y, p2.y)
end

function SoulWar.isInHuntZone(pos)
	for _, zdef in ipairs(SoulWar.ZONE_AMBUSH) do
		if pos.z >= zdef.z1 and pos.z <= zdef.z2 and pos.x >= zdef.x1 and pos.x <= zdef.x2 and pos.y >= zdef.y1 and pos.y <= zdef.y2 then
			return zdef
		end
	end
	return nil
end

function SoulWar.getSpectatorsInBox(p1, p2, onlyPlayers)
	local cx = math.floor((p1.x + p2.x) / 2)
	local cy = math.floor((p1.y + p2.y) / 2)
	local rx = math.ceil(math.abs(p2.x - p1.x) / 2) + 1
	local ry = math.ceil(math.abs(p2.y - p1.y) / 2) + 1
	local specs = Game.getSpectators(Position(cx, cy, p1.z), false, onlyPlayers, rx, rx, ry, ry)
	local out = {}
	if specs then
		for _, c in ipairs(specs) do
			if SoulWar.isInsideRect(c:getPosition(), p1, p2) then
				out[#out + 1] = c
			end
		end
	end
	return out
end

function SoulWar.clearArena(cfg)
	if cfg and cfg.key == "megalomania" then
		SoulWar.resetMegalomaniaState()
	end
	local creatures = SoulWar.getSpectatorsInBox(cfg.specFrom, cfg.specTo, false)
	for _, c in ipairs(creatures) do
		if c:isMonster() then
			c:remove()
		end
	end
end

function SoulWar.spawnSoulCage()
	local malice = Creature("Goshnar's Malice")
	if not malice or malice:isRemoved() then
		return
	end
	if not Creature("Soul Cage") then
		Game.createMonster("Soul Cage", Position(33709, 31595, 14), true, true)
	end
end

function SoulWar.spawnSpiteFire()
	local spite = Creature("Goshnar's Spite")
	if not spite or spite:isRemoved() then
		return
	end
	local pos = SoulWar.SPITE_FIRE_POSITIONS[math.random(#SoulWar.SPITE_FIRE_POSITIONS)]
	local tile = Tile(pos)
	if tile and not tile:getItemById(SoulWar.ID.SEARING_FIRE) then
		local fire = Game.createItem(SoulWar.ID.SEARING_FIRE, 1, pos)
		if fire then
			addEvent(function(p)
				local t = Tile(p)
				if t then
					local it = t:getItemById(SoulWar.ID.SEARING_FIRE)
					if it then
						it:remove()
					end
				end
			end, 15000, pos)
		end
	end
	if Creature("Goshnar's Spite") then
		addEvent(SoulWar.spawnSpiteFire, 20000)
	end
end

function SoulWar.useBossLever(player, item, aid, bypassConfirm)
	local cfg = SoulWar.BOSS_LEVERS[aid]
	if not cfg then
		return false
	end

	-- Require pulling player to stand on first tile of party pads (or any pad)
	local activePlayers = {}
	for _, slot in ipairs(cfg.players) do
		local tile = Tile(slot.pos)
		if tile then
			local top = tile:getTopCreature()
			if top and top:isPlayer() then
				table.insert(activePlayers, { player = top, dest = slot.dest })
			end
		end
	end
	if #activePlayers == 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Stand on the sacrificial tiles in front of the lever to challenge " .. cfg.bossName .. ".")
		return true
	end

	local occupants = SoulWar.getSpectatorsInBox(cfg.specFrom, cfg.specTo, true)
	if #occupants > 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Someone is currently fighting in this chamber. Please wait.")
		return true
	end

	local now = os.time()
	for _, entry in ipairs(activePlayers) do
		local p = entry.player
		local pGod = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(p)
		if not pGod and p:getLevel() < 250 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, p:getName() .. " needs at least level 250.")
			return true
		end
		local nextAllowed = p:getStorageValue(cfg.timerStorage)
		if not pGod and nextAllowed > now then
			local rem = nextAllowed - now
			local h = math.floor(rem / 3600)
			local m = math.floor((rem % 3600) / 60)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("%s must wait %dh %dm before fighting %s again.", p:getName(), h, m, cfg.bossName))
			return true
		end
	end

	if not bypassConfirm and LeverConfirm and #activePlayers < #cfg.players then
		return LeverConfirm.requestOrProceed(player, {
			questName = "Soul War - " .. cfg.bossName,
			bossOrGoal = cfg.bossName,
			currentCount = #activePlayers,
			recommendedCount = #cfg.players,
			refPos = cfg.players[1].pos,
			maxDist = 8,
			onExecute = function(cp)
				return SoulWar.useBossLever(cp, item, aid, true)
			end
		})
	end

	SoulWar.clearArena(cfg)
	local boss = Game.createMonster(cfg.bossName, cfg.bossPos, true, true)
	if not boss then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Failed to summon boss. Try again shortly.")
		return true
	end
	if cfg.extras then
		for _, ex in ipairs(cfg.extras) do
			Game.createMonster(ex.name, ex.pos, true, true)
		end
	end
	if cfg.onStart then
		cfg.onStart()
	end

	for _, entry in ipairs(activePlayers) do
		local p = entry.player
		if not (StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(p)) then
			p:setStorageValue(cfg.timerStorage, now + cfg.cooldown)
		end
		p:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		p:teleportTo(entry.dest)
		entry.dest:sendMagicEffect(CONST_ME_TELEPORT)
	end

	if SoulWar._timeouts[cfg.key] then
		stopEvent(SoulWar._timeouts[cfg.key])
	end
	SoulWar._timeouts[cfg.key] = addEvent(function()
		local stillIn = SoulWar.getSpectatorsInBox(cfg.specFrom, cfg.specTo, true)
		for _, p in ipairs(stillIn) do
			p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Time ran out! You were removed from the boss chamber.")
			p:teleportTo(SoulWar.EXIT_POS)
			SoulWar.EXIT_POS:sendMagicEffect(CONST_ME_TELEPORT)
		end
		SoulWar.clearArena(cfg)
		SoulWar._timeouts[cfg.key] = nil
	end, 15 * 60 * 1000)

	return true
end

function SoulWar.awardBagChance(player, isMegalomania)
	local taints = SoulWar.getTaintCount(player)
	local chance = isMegalomania and (20 + taints * 10) or (5 + taints * 3) -- out of 1000 (2%..7% / 0.5%..2%)
	if math.random(1000) <= chance then
		player:addItem(SoulWar.ID.BAG_YOU_DESIRE, 1, true)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Lucky! A Bag You Desire materialized in your inventory!")
		player:getPosition():sendMagicEffect(CONST_ME_GIFT_WRAPS)
	end
end
