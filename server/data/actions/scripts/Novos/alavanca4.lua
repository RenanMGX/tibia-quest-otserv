local cfg = {
	key = "ferumbras_ragiaz",
	bossName = "Ragiaz",
	displayName = "Ragiaz",
	bossPos = Position(33482, 32333, 13),
	roomCenter = Position(33482, 32334, 13),
	rangeX = 15,
	rangeY = 14,
	waitPositions = {
		Position(33456, 32356, 13),
		Position(33457, 32356, 13),
		Position(33458, 32356, 13),
		Position(33459, 32356, 13),
		Position(33460, 32356, 13)
	},
	enterPositions = {
		Position(33479, 32343, 13),
		Position(33480, 32343, 13),
		Position(33481, 32343, 13),
		Position(33483, 32343, 13),
		Position(33485, 32343, 13)
	},
	exitPos = Position(33458, 32356, 13),
	minPlayers = 1,
	minLevel = 1,
	cooldownStorage = Storage.FerumbrasAscendant.RagiazTimer,
	cooldownSeconds = 44 * 3600,
	timeoutSeconds = 20 * 60,
	rewardBoss = true
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return BossLevers.handleUse(player, item, fromPosition, cfg)
end
