local COOLDOWN_STORAGE = 61399
local COOLDOWN_MINUTES = tonumber(os.getenv("GAME_TEMPLE_COOLDOWN_MINUTES")) or 10
local COOLDOWN_SECONDS = math.max(0, COOLDOWN_MINUTES) * 60

local function formatRemainingTime(seconds)
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	local remainingSeconds = seconds % 60

	if hours > 0 then
		return string.format("%d hora(s), %d minuto(s)", hours, minutes)
	elseif minutes > 0 then
		return string.format("%d minuto(s), %d segundo(s)", minutes, remainingSeconds)
	end

	return string.format("%d segundo(s)", remainingSeconds)
end

function onSay(player, words, param)
	if player:isPzLocked() or getCreatureCondition(player, CONDITION_INFIGHT) or player:getCondition(CONDITION_INFIGHT, CONDITIONID_DEFAULT) then
		player:sendCancelMessage("Você não pode usar !temple enquanto estiver em combate.")
		return false
	end

	local skull = player:getSkull()
	if skull == SKULL_RED or skull == SKULL_BLACK then
		player:sendCancelMessage("Você não pode usar !temple com caveira vermelha ou preta.")
		return false
	end

	local remaining = player:getStorageValue(COOLDOWN_STORAGE) - os.time()
	if remaining > 0 then
		player:sendCancelMessage("Você poderá usar !temple novamente em " .. formatRemainingTime(remaining) .. ".")
		return false
	end

	local town = player:getTown()
	if not town then
		player:sendCancelMessage("Você não pertence a nenhuma cidade.")
		return false
	end

	local templePosition = town:getTemplePosition()
	if not templePosition then
		player:sendCancelMessage("A posição do templo da sua cidade está indisponível.")
		return false
	end

	player:getPosition():sendMagicEffect(CONST_ME_POFF)
	player:teleportTo(templePosition)
	templePosition:sendMagicEffect(CONST_ME_TELEPORT)
	player:setStorageValue(COOLDOWN_STORAGE, os.time() + COOLDOWN_SECONDS)
	player:sendTextMessage(MESSAGE_INFO_DESCR, "Você foi teleportado ao templo da sua cidade.")
	return false
end
