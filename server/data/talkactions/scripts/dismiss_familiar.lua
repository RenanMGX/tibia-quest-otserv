local FAMILIAR_NAMES = {
	['thundergiant'] = true,
	['grovebeast'] = true,
	['emberwing'] = true,
	['skullfrost'] = true,
	['omniphant'] = true,
	['moonhunter'] = true
}

local function isFamiliarSummon(creature)
	if not creature or not creature:isMonster() then
		return false
	end
	local mType = creature:getType()
	if mType and mType:isPet() then
		return true
	end
	return FAMILIAR_NAMES[creature:getName():lower()] == true
end

function onSay(player, words, param)
	local opt = (param or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
	local summons = player:getSummons() or {}
	local dismissedFamiliars = 0
	local dismissedOthers = 0

	for _, summon in ipairs(summons) do
		if isFamiliarSummon(summon) then
			summon:getPosition():sendMagicEffect(CONST_ME_POFF)
			summon:remove()
			dismissedFamiliars = dismissedFamiliars + 1
		elseif opt == "all" or opt == "todos" or opt == "summon" then
			summon:getPosition():sendMagicEffect(CONST_ME_POFF)
			summon:remove()
			dismissedOthers = dismissedOthers + 1
		end
	end

	if dismissedFamiliars > 0 then
		player:setStorageValue(Storage.PetSummon, 0)
		if player:getAttackedCreature() and isFamiliarSummon(player:getAttackedCreature()) then
			player:setAttackedCreature(nil)
		end
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Seu familiar foi dispensado com segurança.")
		return false
	end

	if dismissedOthers > 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("%d summon(s) dispensado(s) com segurança.", dismissedOthers))
		return false
	end

	if player:getStorageValue(Storage.PetSummon) and player:getStorageValue(Storage.PetSummon) > 0 then
		player:setStorageValue(Storage.PetSummon, 0)
	end

	if #summons > 0 then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Você não tem um familiar ativo. Use !dismiss all para dispensar outros summons.")
	else
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Você não possui nenhum familiar invocado no momento.")
	end
	return false
end
