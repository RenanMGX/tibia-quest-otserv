local waitXs = { 33201, 33200, 33199, 33198, 33197 }
local destPos = Position(33208, 31434, 12)
local roomCenter = Position(33213, 31444, 12)

local function tryVerminorFirst(player, item, fromPosition, bypassConfirm)
	if not player or not item then return true end
	local pz = player:getPosition().z
	local active = {}
	for i = 1, #waitXs do
		local pos = Position(waitXs[i], 31475, pz)
		local tile = Tile(pos)
		local cr = tile and tile:getTopCreature()
		if cr and cr:isPlayer() then
			active[#active + 1] = { player = cr, fromPos = pos }
		end
	end
	if #active == 0 then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Fique sobre os pisos diante da alavanca para prosseguir.")
		return true
	end
	local occ = Game.getSpectators(roomCenter, false, true, 16, 16, 16, 16)
	if #occ > 0 then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Já existe uma equipe dentro da câmara de The Lord of the Lice.")
		return true
	end
	if not bypassConfirm and LeverConfirm and #active < #waitXs then
		local leverPos = fromPosition
		return LeverConfirm.requestOrProceed(player, {
			questName = "Ferumbras' Ascendant - The Lord of the Lice",
			bossOrGoal = "The Lord of the Lice",
			currentCount = #active,
			recommendedCount = #waitXs,
			refPos = leverPos,
			maxDist = 8,
			onExecute = function(cp)
				local t = Tile(leverPos)
				local curItem = t and (t:getItemById(9825) or t:getItemById(9826))
				if not curItem then return true end
				return tryVerminorFirst(cp, curItem, leverPos, true)
			end
		})
	end
	Game.createMonster("the lord of the lice", Position(33217, 31454, 12))
	item:transform(item.itemid == 9825 and 9826 or 9825)
	for i = 1, #active do
		active[i].fromPos:sendMagicEffect(CONST_ME_POFF)
		active[i].player:teleportTo(destPos)
		destPos:sendMagicEffect(CONST_ME_ENERGYAREA)
	end
	return true
end

function onUse(cid, item, fromPosition, itemEx)
	return tryVerminorFirst(Player(cid), item, fromPosition, false)
end
