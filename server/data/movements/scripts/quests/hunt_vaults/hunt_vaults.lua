-- Hunt Vaults & End-Game Access: portais StepIn (ActionIDs 45102..45110, 45112..45115)

local function posKey(position)
	return position.x .. "," .. position.y .. "," .. position.z
end

function onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player or not HuntVaults then
		return true
	end

	local aid = item:getActionId()

	-- Asura Mirror: rachaduras (desce) e escadas (sobe) entre os 4 andares
	if aid == HuntVaults.AID.ASURA_CRACK_DOWN or aid == HuntVaults.AID.ASURA_STAIR_UP then
		local dest = HuntVaults.ASURA_STAIRS[posKey(position)]
		if not dest or not Tile(dest) then
			player:sendTextMessage(MESSAGE_STATUS_SMALL, "Passagem indisponível. Avise a equipe.")
			return true
		end
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	local gate = HuntVaults.GATES[aid]
	if not gate then
		return true
	end

	if gate.reqStorage and player:getStorageValue(gate.reqStorage) < (gate.reqVal or 1) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, gate.reqMsg or "Você ainda não liberou este acesso.")
		player:teleportTo(fromPosition, true)
		position:sendMagicEffect(CONST_ME_POFF)
		return false
	end

	if gate.minLevel and player:getLevel() < gate.minLevel then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Você precisa ser level " .. gate.minLevel .. " ou superior para entrar em " .. gate.name .. ".")
		player:teleportTo(fromPosition, true)
		position:sendMagicEffect(CONST_ME_POFF)
		return false
	end

	if not Tile(gate.dest) then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Destino indisponível. Avise a equipe.")
		player:teleportTo(fromPosition, true)
		return false
	end

	player:teleportTo(gate.dest)
	gate.dest:sendMagicEffect(CONST_ME_TELEPORT)
	return true
end
