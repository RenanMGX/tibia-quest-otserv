local config = {
	requiredLevel = 50,
	centerPos = Position(33585, 32690, 14),
	playerPositions = {
		Position(33593, 32644, 14), Position(33593, 32645, 14), Position(33593, 32646, 14), Position(33593, 32647, 14), Position(33593, 32648, 14)
	},
	newPositions = {
		Position(33585, 32696, 14), Position(33585, 32696, 14), Position(33585, 32696, 14), Position(33585, 32696, 14), Position(33585, 32696, 14)
	}
}
local bossSpawns = { Position(33585, 32689, 14) }

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return LeverConfirm.runFerumbrasLegacyBoss(player, item, fromPosition, config, "Mazoran", bossSpawns, false)
end
