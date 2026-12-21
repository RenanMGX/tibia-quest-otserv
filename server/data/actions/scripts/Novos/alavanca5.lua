local cfg = {
	key = "ferumbras_zamulosh",
	bossName = "Zamulosh",
	displayName = "Zamulosh",
	bossPos = Position(33643, 32756, 11),
	roomCenter = Position(33643, 32756, 11),
	rangeX = 15,
	rangeY = 12,
	waitPositions = {
		Position(33680, 32741, 11),
		Position(33680, 32742, 11),
		Position(33680, 32743, 11),
		Position(33680, 32744, 11),
		Position(33680, 32745, 11)
	},
	enterPositions = {
		Position(33639, 32763, 11),
		Position(33640, 32763, 11),
		Position(33642, 32763, 11),
		Position(33645, 32763, 11),
		Position(33647, 32763, 11)
	},
	exitPos = Position(33680, 32743, 11),
	minPlayers = 1,
	minLevel = 1,
	cooldownStorage = Storage.FerumbrasAscendant.ZamuloshTimer,
	cooldownSeconds = 44 * 3600,
	timeoutSeconds = 20 * 60,
	rewardBoss = true
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return BossLevers.handleUse(player, item, fromPosition, cfg)
end
