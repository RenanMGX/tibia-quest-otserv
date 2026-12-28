local config = {
	{position = Position(33270, 31835, 10), itemid = 8300, toPosition = Position(33270, 31835, 12), vocationId = 3},
	{position = Position(33268, 31838, 10), itemid = 8305, toPosition = Position(33267, 31838, 12), vocationId = 2},
	{position = Position(33266, 31835, 10), itemid = 8306, toPosition = Position(33265, 31835, 12), vocationId = 4},
	{position = Position(33268, 31833, 10), itemid = 8304, toPosition = Position(33268, 31833, 12), vocationId = 1}
}

local function tryElementalSpheres(player, item, fromPosition, bypassConfirm)
	if not player or not item then return true end
	if not bypassConfirm and player:getPosition() ~= Position(33270, 31835, 10) then
		player:sendCancelMessage("Fique no piso ao lado da alavanca para acioná-la.")
		return true
	end

	local spectators = Game.getSpectators(Position(33268, 31836, 12), false, true, 30, 30, 30, 30)
	if #spectators > 0 or Game.getStorageValue(GlobalStorage.ElementalSphere.BossRoom) > 0 then
		player:say("Wait for the current team to exit.", TALKTYPE_MONSTER_SAY, false, 0, Position(33268, 31835, 10))
		return true
	end

	local occupied = {}
	local fullClassicMatch = true
	for i = 1, #config do
		local tile = Tile(config[i].position)
		local creature = tile and tile:getTopCreature()
		if creature and creature:isPlayer() then
			local pGod = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(creature)
			if not pGod and creature:getStorageValue(Storage.ElementalSphere.QuestLine) < 1 then
				player:say(creature:getName() .. " needs to complete the Elemental Spheres questline first.", TALKTYPE_MONSTER_SAY, false, 0, Position(33268, 31835, 10))
				return true
			end
			local baseVoc = creature:getVocation():getBase():getId()
			if baseVoc ~= config[i].vocationId or creature:getItemCount(config[i].itemid) < 1 then
				fullClassicMatch = false
			end
			occupied[#occupied + 1] = { player = creature, cfg = config[i] }
		else
			fullClassicMatch = false
		end
	end

	if #occupied == 0 then
		player:sendCancelMessage("Fique sobre um dos pisos elementais antes de puxar a alavanca.")
		return true
	end

	if not (fullClassicMatch and #occupied == #config) and not bypassConfirm and LeverConfirm then
		local leverPos = fromPosition
		return LeverConfirm.requestOrProceed(player, {
			questName = "Elemental Spheres Boss Room",
			bossOrGoal = "Lord of the Elements",
			currentCount = #occupied,
			recommendedCount = #config,
			refPos = leverPos,
			maxDist = 8,
			onExecute = function(cp)
				local t = Tile(leverPos)
				local curItem = t and (t:getItemById(1945) or t:getItemById(1946))
				if not curItem then return true end
				return tryElementalSpheres(cp, curItem, leverPos, true)
			end
		})
	end

	for i = 1, #occupied do
		occupied[i].player:teleportTo(occupied[i].cfg.toPosition)
		occupied[i].cfg.position:sendMagicEffect(CONST_ME_TELEPORT)
		occupied[i].cfg.toPosition:sendMagicEffect(CONST_ME_TELEPORT)
	end

	item:transform(item.itemid == 1945 and 1946 or 1945)
	return true
end

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return tryElementalSpheres(player, item, fromPosition, false)
end
