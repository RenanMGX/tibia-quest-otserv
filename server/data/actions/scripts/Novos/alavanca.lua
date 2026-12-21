local cfg = {
	key = "ferumbras_mazoran",
	bossName = "Mazoran",
	displayName = "Mazoran",
	bossPos = Position(33585, 32687, 14),
	roomCenter = Position(33586, 32689, 14),
	rangeX = 15,
	rangeY = 12,
	waitPositions = {
		Position(33593, 32644, 14),
		Position(33593, 32645, 14),
		Position(33593, 32646, 14),
		Position(33593, 32647, 14),
		Position(33593, 32648, 14)
	},
	enterPositions = {
		Position(33581, 32698, 14),
		Position(33582, 32698, 14),
		Position(33584, 32698, 14),
		Position(33586, 32698, 14),
		Position(33587, 32698, 14)
	},
	exitPos = Position(33593, 32645, 14),
	minPlayers = 1,
	minLevel = 1,
	cooldownStorage = Storage.FerumbrasAscendant.MazoranTimer,
	cooldownSeconds = 44 * 3600,
	timeoutSeconds = 20 * 60,
	rewardBoss = true
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return BossLevers.handleUse(player, item, fromPosition, cfg)
end
