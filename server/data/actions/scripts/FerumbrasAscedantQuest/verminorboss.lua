local config = {
	requiredLevel = 50,
	centerPos = Position(33173, 31502, 13),
	playerPositions = {
		Position(33229, 31500, 13), Position(33229, 31501, 13), Position(33229, 31502, 13), Position(33229, 31503, 13), Position(33229, 31504, 13)
	},
	newPositions = {
		Position(33174, 31508, 13), Position(33174, 31508, 13), Position(33174, 31508, 13), Position(33174, 31508, 13), Position(33174, 31508, 13)
	}
}
local bossSpawns = { Position(33173, 31501, 13) }

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return LeverConfirm.runFerumbrasLegacyBoss(player, item, fromPosition, config, "Plagirath", bossSpawns, false)
end
