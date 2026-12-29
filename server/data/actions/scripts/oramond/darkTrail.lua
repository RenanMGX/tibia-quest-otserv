local waitPositions = {
	Position(33417, 32102, 10),
	Position(33418, 32102, 10),
	Position(33419, 32102, 10),
	Position(33420, 32102, 10)
}
local destPositions = {
	Position(33486, 32088, 8),
	Position(33487, 32088, 8),
	Position(33488, 32088, 8),
	Position(33489, 32088, 8)
}

local function tryDarkTrail1(player, item, fromPosition, bypassConfirm)
	if not player or not item then return true end
	if item.itemid ~= 1945 and item.itemid ~= 1946 then
		return false
	end
	local roomSpecs = Game.getSpectators(Position(33487, 32080, 8), false, true, 12, 12, 12, 12)
	if #roomSpecs > 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Há jogadores dentro da câmara no momento.")
		return true
	end
	local pz = player:getPosition().z
	local active = {}
	for i = 1, #waitPositions do
		local pos = Position(waitPositions[i].x, waitPositions[i].y, pz)
		local tile = Tile(pos)
		local cr = tile and tile:getTopCreature()
		if cr and cr:isPlayer() then
			active[#active + 1] = { player = cr, dest = destPositions[i] }
		end
	end
	if #active == 0 then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Fique sobre um dos pisos diante da alavanca.")
		return true
	end
	if not bypassConfirm and LeverConfirm and #active < #waitPositions then
		local leverPos = fromPosition
		return LeverConfirm.requestOrProceed(player, {
			questName = "Oramond Dark Trails (Sala 1)",
			bossOrGoal = "Câmara Dark Trails",
			currentCount = #active,
			recommendedCount = #waitPositions,
			refPos = leverPos,
			maxDist = 8,
			onExecute = function(cp)
				local t = Tile(leverPos)
				local curItem = t and (t:getItemById(1945) or t:getItemById(1946))
				if not curItem then return true end
				return tryDarkTrail1(cp, curItem, leverPos, true)
			end
		})
	end
	for i = 1, #active do
		active[i].player:teleportTo(active[i].dest)
		active[i].dest:sendMagicEffect(CONST_ME_TELEPORT)
	end
	return true
end

function onUse(cid, item, fromPosition, itemEx)
	return tryDarkTrail1(Player(cid), item, fromPosition, false)
end
