local bosses = {
	["jaul"] = {
		globalStorage = 80512,
		roomTime = 20 * 60,
		chestStorage = 933875,
		entryStorage = 25003,
		entryCooldown = 5 * 60,
		tpUid = 8002,
		fromPos = { x = 33526, y = 31259, z = 11 },
		toPos = { x = 33555, y = 31280, z = 11 },
		exitPos = { x = 33559, y = 31283, z = 11 }
	},
	["tanjis"] = {
		globalStorage = 80513,
		roomTime = 20 * 60,
		chestStorage = 933877,
		entryStorage = 25002,
		entryCooldown = 5 * 60,
		tpUid = 8003,
		fromPos = { x = 33632, y = 31230, z = 11 },
		toPos = { x = 33659, y = 31257, z = 11 },
		exitPos = { x = 33645, y = 31263, z = 11 }
	},
	["obujos"] = {
		globalStorage = 80510,
		roomTime = 20 * 60,
		chestStorage = 933876,
		entryStorage = 22001,
		entryCooldown = 5 * 60,
		tpUid = 8001,
		fromPos = { x = 33416, y = 31254, z = 11 },
		toPos = { x = 33446, y = 31275, z = 11 },
		exitPos = { x = 33438, y = 31249, z = 11 }
	}
}

local function resetBossRoom(cfg)
	setGlobalStorageValue(cfg.globalStorage + 1000, -1)
	local tpItem = Item(cfg.tpUid)
	if tpItem then
		tpItem:setActionId(8000)
	end
end

local function kickPlayersFromRoom(cfg)
	local center = Position(
		math.floor((cfg.fromPos.x + cfg.toPos.x) / 2),
		math.floor((cfg.fromPos.y + cfg.toPos.y) / 2),
		cfg.fromPos.z
	)
	local rangeX = math.ceil((cfg.toPos.x - cfg.fromPos.x) / 2) + 1
	local rangeY = math.ceil((cfg.toPos.y - cfg.fromPos.y) / 2) + 1
	local exitPos = Position(cfg.exitPos.x, cfg.exitPos.y, cfg.exitPos.z)
	local specs = Game.getSpectators(center, false, true, rangeX, rangeX, rangeY, rangeY)
	for i = 1, #specs do
		specs[i]:teleportTo(exitPos)
		exitPos:sendMagicEffect(CONST_ME_TELEPORT)
	end
	addEvent(resetBossRoom, 1000, cfg)
end

function onKill(creature, target)
	local targetMonster = target:getMonster()
	if not targetMonster then
		return true
	end

	local cfg = bosses[targetMonster:getName():lower()]
	if not cfg then
		return true
	end

	local now = os.time()
	for pid, _ in pairs(targetMonster:getDamageMap()) do
		local attacker = Player(pid)
		if attacker then
			attacker:setStorageValue(cfg.chestStorage, 1)
			attacker:setStorageValue(cfg.entryStorage, now + cfg.entryCooldown)
		end
	end

	local tpItem = Item(cfg.tpUid)
	if tpItem then
		tpItem:setActionId(cfg.tpUid)
	end

	if getGlobalStorageValue(cfg.globalStorage + 1000) < 1 then
		setGlobalStorageValue(cfg.globalStorage + 1000, 1)
		addEvent(kickPlayersFromRoom, cfg.roomTime * 1000, cfg)
	end
	return true
end
