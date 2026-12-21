local cfg = {
	key = "hod_eradicator",
	bossName = "Eradicator",
	bossAltName = "Eradicatorr",
	displayName = "Eradicator",
	bossPos = Position(32311, 31284, 14),
	roomCenter = Position(32309, 31284, 14),
	rangeX = 12,
	rangeY = 12,
	waitPositions = {
		Position(32334, 31284, 14),
		Position(32334, 31285, 14),
		Position(32334, 31286, 14),
		Position(32334, 31287, 14),
		Position(32334, 31288, 14)
	},
	enterPositions = {
		Position(32301, 31287, 14),
		Position(32301, 31286, 14),
		Position(32301, 31285, 14),
		Position(32301, 31283, 14),
		Position(32301, 31281, 14)
	},
	exitPos = Position(32334, 31286, 14),
	minPlayers = 1,
	minLevel = 1,
	cooldownStorage = Storage.HeartOfDestruction.EradicatorTimer,
	cooldownSeconds = 20 * 3600,
	timeoutSeconds = 15 * 60,
	rewardBoss = false
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return BossLevers.handleUse(player, item, fromPosition, cfg)
end
