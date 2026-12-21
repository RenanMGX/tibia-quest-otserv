local cfg = {
	key = "ferumbras_razzagorn",
	bossName = "Razzagorn",
	displayName = "Razzagorn",
	bossPos = Position(33430, 32469, 14),
	roomCenter = Position(33427, 32468, 14),
	rangeX = 16,
	rangeY = 15,
	waitPositions = {
		Position(33388, 32457, 14),
		Position(33389, 32457, 14),
		Position(33390, 32457, 14),
		Position(33391, 32457, 14),
		Position(33392, 32457, 14)
	},
	enterPositions = {
		Position(33417, 32471, 14),
		Position(33417, 32470, 14),
		Position(33417, 32469, 14),
		Position(33417, 32468, 14),
		Position(33417, 32466, 14)
	},
	exitPos = Position(33389, 32457, 14),
	minPlayers = 1,
	minLevel = 1,
	cooldownStorage = Storage.FerumbrasAscendant.RazzagornTimer,
	cooldownSeconds = 44 * 3600,
	timeoutSeconds = 20 * 60,
	rewardBoss = true
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return BossLevers.handleUse(player, item, fromPosition, cfg)
end
