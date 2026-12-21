local cfg = {
	key = "hod_the_hunger",
	bossName = "The Hunger",
	displayName = "The Hunger",
	bossPos = Position(32245, 31372, 14),
	roomCenter = Position(32244, 31372, 14),
	rangeX = 12,
	rangeY = 13,
	waitPositions = {
		Position(32079, 31313, 13),
		Position(32079, 31314, 13),
		Position(32079, 31315, 13),
		Position(32079, 31316, 13),
		Position(32079, 31317, 13)
	},
	enterPositions = {
		Position(32234, 31369, 14),
		Position(32234, 31370, 14),
		Position(32234, 31371, 14),
		Position(32234, 31372, 14),
		Position(32234, 31374, 14)
	},
	exitPos = Position(32079, 31315, 13),
	minPlayers = 1,
	minLevel = 1,
	cooldownStorage = Storage.HeartOfDestruction.TheHungerTimer,
	cooldownSeconds = 20 * 3600,
	timeoutSeconds = 15 * 60,
	rewardBoss = false
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return BossLevers.handleUse(player, item, fromPosition, cfg)
end
