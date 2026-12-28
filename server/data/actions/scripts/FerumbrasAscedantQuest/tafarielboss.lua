local config = {
	requiredLevel = 50,
	centerPos = Position(33485, 32787, 13),
	playerPositions = {
		Position(33434, 32785, 13), Position(33434, 32786, 13), Position(33434, 32787, 13), Position(33434, 32788, 13), Position(33434, 32789, 13)
	},
	newPositions = {
		Position(33486, 32793, 13), Position(33486, 32793, 13), Position(33486, 32793, 13), Position(33486, 32793, 13), Position(33486, 32793, 13)
	}
}
local bossSpawns = { Position(33485, 32787, 13) }

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return LeverConfirm.runFerumbrasLegacyBoss(player, item, fromPosition, config, "Shulgrax", bossSpawns, false)
end
