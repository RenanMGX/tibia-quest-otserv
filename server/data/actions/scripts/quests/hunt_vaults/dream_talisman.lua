-- The Dream Courts: Dream Talisman (34770) & Ward Stones (aid 45111) na Summer Court

local function posKey(pos)
	return pos.x .. "," .. pos.y .. "," .. pos.z
end

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not HuntVaults then
		return false
	end

	if player:getStorageValue(Storage.TheDreamCourts.SummerCourtAccess) < 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Fale primeiro com a NPC Myzzi a nordeste de Edron (33273, 31722, 7) para iniciar a The Dream Courts Quest.")
		return true
	end

	local stoneItem = nil
	local stonePos = nil

	if item:getActionId() == HuntVaults.AID.SUMMER_WARD_STONE then
		if player:getItemCount(HuntVaults.DREAM_TALISMAN_ID) < 1 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você precisa carregar o Dream Talisman entregue por Myzzi (ou pedir {talisman} a Vanys) para energizar esta Ward Stone.")
			return true
		end
		stoneItem = item
		stonePos = item:getPosition()
	elseif item:getId() == HuntVaults.DREAM_TALISMAN_ID then
		if not target or not target:isItem() or target:getActionId() ~= HuntVaults.AID.SUMMER_WARD_STONE then
			local mask = math.max(0, player:getStorageValue(Storage.TheDreamCourts.WardStonesMask))
			local kills = math.max(0, player:getStorageValue(Storage.TheDreamCourts.DreamKills))
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Dream Talisman ativo | Ward Stones energizadas: %d/3 | Invasores derrotados na Summer Court: %d/%d.", HuntVaults.countChargedWards(mask), math.min(kills, HuntVaults.DREAM_KILL_GOAL), HuntVaults.DREAM_KILL_GOAL))
			return true
		end
		stoneItem = target
		stonePos = toPosition
	else
		return false
	end

	local ws = stonePos and HuntVaults.WARD_STONES[posKey(stonePos)]
	if not ws then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Esta Ward Stone já está estável.")
		return true
	end

	local mask = math.max(0, player:getStorageValue(Storage.TheDreamCourts.WardStonesMask))
	if bit.band(mask, ws.bit) ~= 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("A %s já foi energizada (%d/3).", ws.label, HuntVaults.countChargedWards(mask)))
		stonePos:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		return true
	end

	mask = bit.bor(mask, ws.bit)
	player:setStorageValue(Storage.TheDreamCourts.WardStonesMask, mask)
	if player:getStorageValue(Storage.TheDreamCourts.Questline) < 2 then
		player:setStorageValue(Storage.TheDreamCourts.Questline, 2)
	end

	local done = HuntVaults.countChargedWards(mask)
	stonePos:sendMagicEffect(CONST_ME_HOLYAREA)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	if stoneItem:getId() == HuntVaults.WARD_STONE_ID then
		stoneItem:transform(HuntVaults.WARD_STONE_CHARGED_ID)
	end

	if done >= 3 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Todas as 3 Ward Stones da Summer Court foram energizadas! Derrote 50 invasores e fale com Vanys para receber sua recompensa.")
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Você energizou a %s (%d/3)!", ws.label, done))
	end
	return true
end
