local config = {
	requiredLevel = 50,
	centerPos = Position(33459, 32844, 11),
	playerPositions = {
		Position(33418, 32850, 11), Position(33418, 32851, 11), Position(33418, 32852, 11), Position(33418, 32853, 11), Position(33418, 32854, 11)
	},
	newPositions = {
		Position(33460, 32850, 11), Position(33460, 32850, 11), Position(33460, 32850, 11), Position(33460, 32850, 11), Position(33460, 32850, 11)
	}
}
local bossSpawns = { Position(33459, 32845, 11) }

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return LeverConfirm.runFerumbrasLegacyBoss(player, item, fromPosition, config, "Tarbaz", bossSpawns, false)
end
