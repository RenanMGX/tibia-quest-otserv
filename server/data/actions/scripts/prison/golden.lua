local waitPositions = {
	Position(33607, 32362, 11),
	Position(33608, 32362, 11),
	Position(33609, 32362, 11),
	Position(33610, 32362, 11),
	Position(33611, 32362, 11)
}
local destPos = Position(33528, 32341, 12)
local roomCenter = Position(33528, 32336, 12)

local function tryPrisonGolden(player, targetPos, bypassConfirm)
	if not player then return true end
	if player:getItemCount(22607) < 1 then
		player:sendCancelMessage("Você precisa estar carregando a Golden Prison Key.")
		return true
	end
	local tileTarget = Tile(targetPos)
	if not tileTarget or not tileTarget:getItemById(22641) then
		return false
	end

	local occ = Game.getSpectators(roomCenter, false, true, 12, 60, 12, 110)
	if #occ > 0 then
		player:sendCancelMessage("Já existe um grupo enfrentando Prince Drazzak.")
		return true
	end

	local active = {}
	for i = 1, #waitPositions do
		local tile = Tile(waitPositions[i])
		local cr = tile and tile:getTopCreature()
		if cr and cr:isPlayer() then
			active[#active + 1] = cr
		end
	end
	if #active == 0 then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Fique sobre os pisos diante da fechadura dourada.")
		return true
	end

	if not bypassConfirm and LeverConfirm and #active < #waitPositions then
		local refPos = Position(targetPos.x, targetPos.y, targetPos.z)
		return LeverConfirm.requestOrProceed(player, {
			questName = "Roshamuul Prison - Prince Drazzak",
			bossOrGoal = "Prince Drazzak",
			currentCount = #active,
			recommendedCount = #waitPositions,
			extraNote = "A chave dourada só será consumida após sua confirmação.",
			refPos = refPos,
			maxDist = 8,
			onExecute = function(cp)
				return tryPrisonGolden(cp, refPos, true)
			end
		})
	end

	if not player:removeItem(22607, 1) then
		player:sendCancelMessage("Não foi possível usar a Golden Prison Key.")
		return true
	end
	local monster = Game.createMonster("Prince Drazzak", Position(33528, 32333, 12))
	if monster and monster.setReward then
		monster:setReward(true)
	end
	for i = 1, #active do
		active[i]:getPosition():sendMagicEffect(CONST_ME_POFF)
		active[i]:teleportTo(destPos)
		destPos:sendMagicEffect(CONST_ME_ENERGYAREA)
	end
	return true
end

function onUse(cid, item, fromPosition, itemEx)
	local player = Player(cid)
	if not player or not itemEx or item.itemid ~= 22607 or itemEx.itemid ~= 22641 then
		return false
	end
	return tryPrisonGolden(player, itemEx:getPosition(), false)
end
