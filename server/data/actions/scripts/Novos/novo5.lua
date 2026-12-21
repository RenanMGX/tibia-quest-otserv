local cfg = {
	key = "hod_world_devourer",
	bossName = "World Devourer",
	displayName = "World Devourer",
	bossPos = Position(32271, 31349, 14),
	roomCenter = Position(32271, 31347, 14),
	rangeX = 13,
	rangeY = 13,
	waitPositions = {
		Position(32207, 31284, 14),
		Position(32207, 31285, 14),
		Position(32207, 31286, 14),
		Position(32207, 31287, 14),
		Position(32207, 31288, 14)
	},
	enterPositions = {
		Position(32261, 31346, 14),
		Position(32261, 31347, 14),
		Position(32261, 31348, 14),
		Position(32261, 31349, 14),
		Position(32261, 31350, 14)
	},
	exitPos = Position(32207, 31286, 14),
	minPlayers = 1,
	minLevel = 1,
	cooldownStorage = Storage.HeartOfDestruction.WorldDevourerTimer,
	cooldownSeconds = 332 * 3600,
	timeoutSeconds = 20 * 60,
	rewardBoss = true
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return BossLevers.handleUse(player, item, fromPosition, cfg)
end
