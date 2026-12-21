local cfg = {
	key = "ferumbras_plagirath",
	bossName = "Plagirath",
	displayName = "Plagirath",
	bossPos = Position(33172, 31502, 13),
	roomCenter = Position(33171, 31502, 13),
	rangeX = 15,
	rangeY = 12,
	waitPositions = {
		Position(33229, 31500, 13),
		Position(33229, 31501, 13),
		Position(33229, 31502, 13),
		Position(33229, 31503, 13),
		Position(33229, 31504, 13)
	},
	enterPositions = {
		Position(33170, 31509, 13),
		Position(33171, 31509, 13),
		Position(33172, 31509, 13),
		Position(33173, 31509, 13),
		Position(33174, 31509, 13)
	},
	exitPos = Position(33229, 31501, 13),
	minPlayers = 1,
	minLevel = 1,
	cooldownStorage = Storage.FerumbrasAscendant.PlagirathTimer,
	cooldownSeconds = 44 * 3600,
	timeoutSeconds = 20 * 60,
	rewardBoss = true
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return BossLevers.handleUse(player, item, fromPosition, cfg)
end
