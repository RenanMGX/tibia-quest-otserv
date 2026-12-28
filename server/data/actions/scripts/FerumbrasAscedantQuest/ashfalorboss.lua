local config = {
	requiredLevel = 50,
	centerPos = Position(33483, 32335, 13),
	playerPositions = {
		Position(33456, 32356, 13), Position(33457, 32356, 13), Position(33458, 32356, 13), Position(33459, 32356, 13), Position(33460, 32356, 13)
	},
	newPositions = {
		Position(33482, 32341, 13), Position(33482, 32341, 13), Position(33482, 32341, 13), Position(33482, 32341, 13), Position(33482, 32341, 13)
	}
}
local bossSpawns = { Position(33483, 32336, 13) }

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return LeverConfirm.runFerumbrasLegacyBoss(player, item, fromPosition, config, "Ragiaz", bossSpawns, false)
end
