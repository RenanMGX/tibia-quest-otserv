local cfg = {
	key = "ferumbras_shatterer",
	bossName = "The Shatterer",
	displayName = "The Shatterer",
	bossPos = Position(33414, 32417, 14),
	roomCenter = Position(33414, 32418, 14),
	rangeX = 28,
	rangeY = 29,
	waitPositions = {
		Position(33405, 32467, 13),
		Position(33406, 32467, 13),
		Position(33407, 32467, 13),
		Position(33408, 32467, 13),
		Position(33409, 32467, 13)
	},
	enterPositions = {
		Position(33401, 32427, 14),
		Position(33406, 32430, 14),
		Position(33410, 32430, 14),
		Position(33414, 32428, 14),
		Position(33413, 32425, 14)
	},
	exitPos = Position(33407, 32467, 13),
	minPlayers = 1,
	minLevel = 1,
	cooldownStorage = nil,
	cooldownSeconds = 0,
	timeoutSeconds = 20 * 60,
	rewardBoss = true
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return BossLevers.handleUse(player, item, fromPosition, cfg)
end
