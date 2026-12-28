local config = {
	requiredLevel = 100,
	daily = false,
	centerDemonRoomPosition = Position(33221, 31659, 13),
	playerPositions = {
		Position(33225, 31671, 13),
		Position(33224, 31671, 13),
		Position(33223, 31671, 13),
		Position(33222, 31671, 13)
	},
	newPositions = {
		Position(33222, 31659, 13),
		Position(33221, 31659, 13),
		Position(33220, 31659, 13),
		Position(33219, 31659, 13)
	},
	demonPositions = {
		Position(33219, 31657, 13),
		Position(33221, 31657, 13),
		Position(33223, 31659, 13),
		Position(33224, 31659, 13),
		Position(33220, 31661, 13),
		Position(33222, 31661, 13)
	}
}

local function tryAnnihilator(player, item, fromPosition, bypassConfirm)
	if not player or not item then return true end
	local storePlayers = {}
	for i = 1, #config.playerPositions do
		local tile = Tile(config.playerPositions[i])
		local cr = tile and tile:getTopCreature()
		if cr and cr:isPlayer() then
			local pGod = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(cr)
			if not pGod and cr:getLevel() < config.requiredLevel then
				player:sendTextMessage(MESSAGE_STATUS_SMALL, "Todos os jogadores precisam ser level " .. config.requiredLevel .. "+.")
				return true
			end
			storePlayers[#storePlayers + 1] = { player = cr, fromPos = config.playerPositions[i], destPos = config.newPositions[i] }
		end
	end
	if #storePlayers == 0 then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Fique sobre um dos pisos da Annihilator antes de puxar a alavanca.")
		return true
	end

	local specs = Game.getSpectators(config.centerDemonRoomPosition, false, false, 3, 3, 2, 2)
	for i = 1, #specs do
		if specs[i]:isPlayer() then
			player:sendTextMessage(MESSAGE_STATUS_SMALL, "Já existe uma equipe dentro da Annihilator.")
			return true
		end
	end

	if not bypassConfirm and LeverConfirm and #storePlayers < #config.playerPositions then
		local leverPos = fromPosition
		return LeverConfirm.requestOrProceed(player, {
			questName = "Annihilator Quest",
			bossOrGoal = "6x Angry Demon (Sala Clássica)",
			currentCount = #storePlayers,
			recommendedCount = #config.playerPositions,
			refPos = leverPos,
			maxDist = 8,
			onExecute = function(cp)
				local t = Tile(leverPos)
				local curItem = t and (t:getItemById(1945) or t:getItemById(1946))
				if not curItem then return true end
				return tryAnnihilator(cp, curItem, leverPos, true)
			end
		})
	end

	for i = 1, #specs do
		if not specs[i]:isPlayer() then
			specs[i]:remove()
		end
	end
	for i = 1, #config.demonPositions do
		Game.createMonster("Angry Demon", config.demonPositions[i])
	end
	for i = 1, #storePlayers do
		local ent = storePlayers[i]
		ent.fromPos:sendMagicEffect(CONST_ME_POFF)
		ent.player:teleportTo(ent.destPos)
		ent.destPos:sendMagicEffect(CONST_ME_ENERGYAREA)
		ent.player:setDirection(DIRECTION_EAST)
	end
	item:transform(item.itemid == 1946 and 1945 or 1946)
	return true
end

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return tryAnnihilator(player, item, fromPosition, false)
end
