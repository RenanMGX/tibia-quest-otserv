local config = {
	requiredLevel = 50,
	centerPos = Position(33644, 32756, 11),
	playerPositions = {
		Position(33680, 32741, 11), Position(33680, 32742, 11), Position(33680, 32743, 11), Position(33680, 32744, 11), Position(33680, 32745, 11)
	},
	newPositions = {
		Position(33644, 32761, 11), Position(33644, 32761, 11), Position(33644, 32761, 11), Position(33644, 32761, 11), Position(33644, 32761, 11)
	}
}
local bossSpawns = { Position(33644, 32757, 11) }

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return LeverConfirm.runFerumbrasLegacyBoss(player, item, fromPosition, config, "Zamulosh", bossSpawns, false)
end
