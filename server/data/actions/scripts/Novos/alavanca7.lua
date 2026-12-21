local cfg = {
	key = "ferumbras_shulgrax",
	bossName = "Shulgrax",
	displayName = "Shulgrax",
	bossPos = Position(33485, 32786, 13),
	roomCenter = Position(33486, 32786, 13),
	rangeX = 14,
	rangeY = 12,
	waitPositions = {
		Position(33434, 32785, 13),
		Position(33434, 32786, 13),
		Position(33434, 32787, 13),
		Position(33434, 32788, 13),
		Position(33434, 32789, 13)
	},
	enterPositions = {
		Position(33482, 32794, 13),
		Position(33483, 32794, 13),
		Position(33485, 32794, 13),
		Position(33486, 32794, 13),
		Position(33489, 32794, 13)
	},
	exitPos = Position(33434, 32787, 13),
	minPlayers = 1,
	minLevel = 1,
	cooldownStorage = Storage.FerumbrasAscendant.ShulgraxTimer,
	cooldownSeconds = 44 * 3600,
	timeoutSeconds = 20 * 60,
	rewardBoss = true
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return BossLevers.handleUse(player, item, fromPosition, cfg)
end
