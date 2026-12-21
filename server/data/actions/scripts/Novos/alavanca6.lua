local cfg = {
	key = "ferumbras_tarbaz",
	bossName = "Tarbaz",
	displayName = "Tarbaz",
	bossPos = Position(33459, 32844, 11),
	roomCenter = Position(33461, 32845, 11),
	rangeX = 15,
	rangeY = 12,
	waitPositions = {
		Position(33418, 32850, 11),
		Position(33418, 32851, 11),
		Position(33418, 32852, 11),
		Position(33418, 32853, 11),
		Position(33418, 32854, 11)
	},
	enterPositions = {
		Position(33456, 32851, 11),
		Position(33457, 32851, 11),
		Position(33458, 32851, 11),
		Position(33459, 32851, 11),
		Position(33461, 32851, 11)
	},
	exitPos = Position(33418, 32852, 11),
	minPlayers = 1,
	minLevel = 1,
	cooldownStorage = Storage.FerumbrasAscendant.TarbazTimer,
	cooldownSeconds = 44 * 3600,
	timeoutSeconds = 20 * 60,
	rewardBoss = true
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return BossLevers.handleUse(player, item, fromPosition, cfg)
end
