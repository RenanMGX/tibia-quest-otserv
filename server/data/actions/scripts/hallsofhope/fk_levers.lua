local levers = {
	-- Lady Tenebris
	[63150] = {
		key = "fk_lady_tenebris",
		bossName = "Lady Tenebris",
		displayName = "Lady Tenebris",
		bossPos = Position(32912, 31597, 14),
		roomCenter = Position(32912, 31599, 14),
		rangeX = 14,
		rangeY = 13,
		waitPositions = {
			Position(32902, 31623, 14),
			Position(32902, 31624, 14),
			Position(32902, 31625, 14),
			Position(32902, 31626, 14),
			Position(32902, 31627, 14)
		},
		enterPositions = {
			Position(32910, 31605, 14),
			Position(32911, 31605, 14),
			Position(32912, 31605, 14),
			Position(32913, 31605, 14),
			Position(32914, 31605, 14)
		},
		exitPos = Position(32915, 31638, 14),
		minPlayers = 1,
		minLevel = 1,
		cooldownStorage = Storage.ForgottenKnowledge.LadyTenebrisTimer,
		cooldownSeconds = 20 * 3600,
		timeoutSeconds = 15 * 60,
		rewardBoss = true
	},
	-- Lloyd
	[63151] = {
		key = "fk_lloyd",
		bossName = "Lloyd",
		displayName = "Lloyd",
		bossPos = Position(32793, 32830, 14),
		roomCenter = Position(32799, 32832, 14),
		rangeX = 15,
		rangeY = 9,
		waitPositions = {
			Position(32759, 32868, 14),
			Position(32759, 32869, 14),
			Position(32759, 32870, 14),
			Position(32759, 32871, 14),
			Position(32759, 32872, 14)
		},
		enterPositions = {
			Position(32802, 32835, 14),
			Position(32803, 32835, 14),
			Position(32804, 32835, 14),
			Position(32805, 32835, 14),
			Position(32806, 32835, 14)
		},
		exitPos = Position(32816, 32871, 13),
		minPlayers = 1,
		minLevel = 1,
		cooldownStorage = Storage.ForgottenKnowledge.LloydTimer,
		cooldownSeconds = 20 * 3600,
		timeoutSeconds = 15 * 60,
		rewardBoss = true
	},
	-- Mounted Thorn Knight -> Shielded -> Enraged (reward)
	[63152] = {
		key = "fk_thorn_knight",
		bossName = "Mounted Thorn Knight",
		bossAltName = "The Enraged Thorn Knight",
		displayName = "Mounted Thorn Knight",
		bossPos = Position(32624, 32880, 14),
		roomCenter = Position(32624, 32880, 14),
		rangeX = 14,
		rangeY = 14,
		waitPositions = {
			Position(32657, 32877, 14),
			Position(32657, 32878, 14),
			Position(32657, 32879, 14),
			Position(32657, 32880, 14),
			Position(32657, 32881, 14)
		},
		enterPositions = {
			Position(32622, 32887, 14),
			Position(32623, 32887, 14),
			Position(32624, 32887, 14),
			Position(32625, 32887, 14),
			Position(32626, 32887, 14)
		},
		exitPos = Position(32678, 32888, 14),
		minPlayers = 1,
		minLevel = 1,
		cooldownStorage = Storage.ForgottenKnowledge.ThornKnightTimer,
		cooldownSeconds = 20 * 3600,
		timeoutSeconds = 15 * 60,
		rewardBoss = false
	},
	-- Melting Frozen Horror
	[63153] = {
		key = "fk_melting_frozen_horror",
		bossName = "Melting Frozen Horror",
		displayName = "Melting Frozen Horror",
		bossPos = Position(32271, 31089, 14),
		roomCenter = Position(32271, 31092, 14),
		rangeX = 14,
		rangeY = 12,
		waitPositions = {
			Position(32302, 31088, 14),
			Position(32302, 31089, 14),
			Position(32302, 31090, 14),
			Position(32302, 31091, 14),
			Position(32302, 31092, 14)
		},
		enterPositions = {
			Position(32269, 31097, 14),
			Position(32270, 31097, 14),
			Position(32271, 31097, 14),
			Position(32272, 31097, 14),
			Position(32273, 31097, 14)
		},
		exitPos = Position(32318, 31093, 14),
		minPlayers = 1,
		minLevel = 1,
		cooldownStorage = Storage.ForgottenKnowledge.HorrorTimer,
		cooldownSeconds = 20 * 3600,
		timeoutSeconds = 15 * 60,
		rewardBoss = true
	},
	-- Dragonking Zyrtarch -> Soul of Dragonking Zyrtarch (reward)
	[23670] = {
		key = "fk_dragonking_zyrtarch",
		bossName = "Dragonking Zyrtarch",
		bossAltName = "Soul of Dragonking Zyrtarch",
		displayName = "Dragonking Zyrtarch",
		bossPos = Position(33359, 31180, 10),
		roomCenter = Position(33359, 31183, 10),
		rangeX = 14,
		rangeY = 12,
		waitPositions = {
			Position(33391, 31178, 10),
			Position(33391, 31179, 10),
			Position(33391, 31180, 10),
			Position(33391, 31181, 10),
			Position(33391, 31182, 10)
		},
		enterPositions = {
			Position(33357, 31188, 10),
			Position(33358, 31188, 10),
			Position(33359, 31188, 10),
			Position(33360, 31188, 10),
			Position(33361, 31188, 10)
		},
		exitPos = Position(33405, 31171, 10),
		minPlayers = 1,
		minLevel = 1,
		cooldownStorage = Storage.ForgottenKnowledge.DragonkingTimer,
		cooldownSeconds = 20 * 3600,
		timeoutSeconds = 15 * 60,
		rewardBoss = false
	},
	-- The Time Guardian -> Freezing -> Blazing (reward)
	[63154] = {
		key = "fk_time_guardian",
		bossName = "The Time Guardian",
		bossAltName = "The Blazing Time Guardian",
		displayName = "The Time Guardian",
		bossPos = Position(32977, 31663, 14),
		roomCenter = Position(32979, 31664, 14),
		rangeX = 14,
		rangeY = 12,
		waitPositions = {
			Position(33010, 31660, 14),
			Position(33010, 31661, 14),
			Position(33010, 31662, 14),
			Position(33010, 31663, 14),
			Position(33010, 31664, 14)
		},
		enterPositions = {
			Position(32977, 31670, 14),
			Position(32978, 31670, 14),
			Position(32979, 31670, 14),
			Position(32980, 31670, 14),
			Position(32981, 31670, 14)
		},
		exitPos = Position(33026, 31664, 14),
		minPlayers = 1,
		minLevel = 1,
		cooldownStorage = Storage.ForgottenKnowledge.TimeGuardianTimer,
		cooldownSeconds = 20 * 3600,
		timeoutSeconds = 15 * 60,
		rewardBoss = false
	}
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local cfg = levers[item:getActionId()]
	if not cfg then
		return false
	end
	return BossLevers.handleUse(player, item, fromPosition, cfg)
end
