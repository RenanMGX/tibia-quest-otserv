local cfg = {
	key = "ferumbras_final",
	bossName = "Destabilized Ferumbras",
	displayName = "Ferumbras",
	bossPos = Position(33409, 32286, 14),
	roomCenter = Position(33410, 32287, 14),
	rangeX = 17,
	rangeY = 14,
	waitPositions = {
		Position(33380, 32308, 14),
		Position(33381, 32308, 14),
		Position(33382, 32308, 14),
		Position(33383, 32308, 14),
		Position(33384, 32308, 14),
		Position(33385, 32308, 14),
		Position(33386, 32308, 14),
		Position(33387, 32308, 14),
		Position(33388, 32308, 14),
		Position(33389, 32308, 14)
	},
	enterPositions = {
		Position(33403, 32294, 14),
		Position(33404, 32294, 14),
		Position(33405, 32294, 14),
		Position(33406, 32294, 14),
		Position(33407, 32294, 14),
		Position(33408, 32294, 14),
		Position(33409, 32294, 14),
		Position(33410, 32294, 14),
		Position(33411, 32294, 14),
		Position(33412, 32294, 14)
	},
	exitPos = Position(33381, 32308, 14),
	minPlayers = 1,
	minLevel = 1,
	cooldownStorage = Storage.FerumbrasAscendant.FerumbrasFinalTimer,
	cooldownSeconds = 332 * 3600,
	timeoutSeconds = 20 * 60,
	rewardBoss = true
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return BossLevers.handleUse(player, item, fromPosition, cfg)
end
