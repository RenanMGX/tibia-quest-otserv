local roomCenter = Position(33487, 32112, 9)
local monsterPos = Position(33487, 32111, 9)
local playersPos = {
	Position(33583, 31844, 10),
	Position(33584, 31844, 10),
	Position(33585, 31844, 10),
	Position(33586, 31844, 10),
	Position(33587, 31844, 10)
}
local newPlayerPos = {
	Position(33486, 32120, 9),
	Position(33487, 32120, 9),
	Position(33488, 32120, 9),
	Position(33489, 32120, 9),
	Position(33490, 32120, 9)
}
local questLevel = 100

local function tryDarkTrail2(player, item, fromPosition, bypassConfirm)
	if not player or not item then return true end
	local active = {}
	for i = 1, #playersPos do
		local tile = Tile(playersPos[i])
		local cr = tile and tile:getTopCreature()
		if cr and cr:isPlayer() then
			local pGod = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(cr)
			if not pGod and cr:getLevel() < questLevel then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Todos os jogadores precisam ser level " .. questLevel .. "+.")
				return true
			end
			active[#active + 1] = { player = cr, fromPos = playersPos[i], dest = newPlayerPos[i] }
		end
	end
	if #active == 0 then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Fique sobre os pisos diante da alavanca.")
		return true
	end

	local specs = Game.getSpectators(roomCenter, false, false, 13, 13, 13, 13)
	for i = 1, #specs do
		if specs[i]:isPlayer() then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Já existe uma equipe dentro da sala de Death Priest Shargon.")
			return true
		end
	end

	if not bypassConfirm and LeverConfirm and #active < #playersPos then
		local leverPos = fromPosition
		return LeverConfirm.requestOrProceed(player, {
			questName = "Oramond Dark Trails - Shargon",
			bossOrGoal = "Death Priest Shargon",
			currentCount = #active,
			recommendedCount = #playersPos,
			refPos = leverPos,
			maxDist = 8,
			onExecute = function(cp)
				local t = Tile(leverPos)
				local curItem = t and (t:getItemById(1945) or t:getItemById(1946))
				if not curItem then return true end
				return tryDarkTrail2(cp, curItem, leverPos, true)
			end
		})
	end

	for i = 1, #specs do
		if not specs[i]:isPlayer() then
			specs[i]:remove()
		end
	end

	local doorTile = Tile(Position(33225, 31659, 13))
	local door = doorTile and doorTile:getItemById(5109)
	if door then
		door:transform(5108)
	end

	Game.createMonster("Death Priest Shargon", monsterPos)
	for i = 1, #active do
		active[i].fromPos:sendMagicEffect(CONST_ME_POFF)
		active[i].player:teleportTo(active[i].dest)
		active[i].dest:sendMagicEffect(CONST_ME_ENERGYAREA)
	end
	item:transform(item.itemid == 1945 and 1946 or 1945)
	return true
end

function onUse(cid, item, fromPosition, itemEx, toPosition)
	return tryDarkTrail2(Player(cid), item, fromPosition, false)
end
