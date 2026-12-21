local cfg = {
	key = "hod_the_rage",
	bossName = "The Rage",
	displayName = "The Rage",
	bossPos = Position(32296, 31368, 14),
	roomCenter = Position(32300, 31372, 14),
	rangeX = 13,
	rangeY = 13,
	waitPositions = {
		Position(32272, 31374, 14),
		Position(32272, 31375, 14),
		Position(32272, 31376, 14),
		Position(32272, 31377, 14),
		Position(32272, 31378, 14)
	},
	enterPositions = {
		Position(32309, 31369, 14),
		Position(32309, 31370, 14),
		Position(32309, 31372, 14),
		Position(32309, 31373, 14),
		Position(32309, 31374, 14)
	},
	exitPos = Position(32272, 31376, 14),
	minPlayers = 1,
	minLevel = 1,
	cooldownStorage = Storage.HeartOfDestruction.TheRageTimer,
	cooldownSeconds = 20 * 3600,
	timeoutSeconds = 15 * 60,
	rewardBoss = false
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return BossLevers.handleUse(player, item, fromPosition, cfg)
end
