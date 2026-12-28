local config = {
	requiredLevel = 50,
	centerPos = Position(33423, 32466, 14),
	playerPositions = {
		Position(33386, 32455, 14), Position(33387, 32455, 14), Position(33388, 32455, 14), Position(33389, 32455, 14), Position(33390, 32455, 14)
	},
	newPositions = {
		Position(33417, 32467, 14), Position(33417, 32467, 14), Position(33417, 32467, 14), Position(33417, 32467, 14), Position(33417, 32467, 14)
	}
}
local bossSpawns = { Position(33425, 32466, 14) }

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return LeverConfirm.runFerumbrasLegacyBoss(player, item, fromPosition, config, "Razzagorn", bossSpawns, false)
end
