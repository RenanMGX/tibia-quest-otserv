local cfg = {
	key = "hod_rupture",
	bossName = "Rupture",
	displayName = "Rupture",
	bossPos = Position(32331, 31252, 14),
	roomCenter = Position(32336, 31251, 14),
	rangeX = 12,
	rangeY = 12,
	waitPositions = {
		Position(32309, 31248, 14),
		Position(32309, 31249, 14),
		Position(32309, 31250, 14),
		Position(32309, 31251, 14),
		Position(32309, 31252, 14)
	},
	enterPositions = {
		Position(32343, 31253, 14),
		Position(32343, 31252, 14),
		Position(32343, 31251, 14),
		Position(32343, 31249, 14),
		Position(32343, 31248, 14)
	},
	exitPos = Position(32309, 31250, 14),
	minPlayers = 1,
	minLevel = 1,
	cooldownStorage = Storage.HeartOfDestruction.RuptureTimer,
	cooldownSeconds = 20 * 3600,
	timeoutSeconds = 15 * 60,
	rewardBoss = true
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return BossLevers.handleUse(player, item, fromPosition, cfg)
end
