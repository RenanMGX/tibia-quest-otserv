local cfg = {
	key = "ferumbras_ascending_final",
	bossName = "Ferumbras Mortal Shell",
	displayName = "Ferumbras",
	bossPos = Position(33392, 31473, 14),
	roomCenter = Position(33392, 31473, 14),
	rangeX = 22,
	rangeY = 22,
	waitPositions = {
		Position(33269, 31477, 14),
		Position(33269, 31478, 14),
		Position(33269, 31479, 14),
		Position(33269, 31480, 14),
		Position(33269, 31481, 14),
		Position(33270, 31477, 14),
		Position(33270, 31478, 14),
		Position(33270, 31479, 14),
		Position(33270, 31480, 14),
		Position(33270, 31481, 14),
		Position(33271, 31477, 14),
		Position(33271, 31478, 14),
		Position(33271, 31479, 14),
		Position(33271, 31480, 14),
		Position(33271, 31481, 14)
	},
	enterPositions = {
		Position(33391, 31482, 14)
	},
	exitPos = Position(33270, 31479, 14),
	minPlayers = 1,
	minLevel = 50,
	cooldownStorage = Storage.FerumbrasAscendant.FerumbrasFinalTimer,
	cooldownSeconds = 332 * 3600,
	timeoutSeconds = 25 * 60,
	rewardBoss = true,
	direction = DIRECTION_EAST
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return BossLevers.handleUse(player, item, fromPosition, cfg)
end
