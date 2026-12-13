local freeBlessMaxLevel = tonumber(os.getenv("GAME_FREE_BLESS_LEVEL")) or 150

local function grantFreeBlessings(player)
	local granted = false
	for i = 1, 8 do
		if not player:hasBlessing(i) then
			player:addBlessing(i, 1)
			granted = true
		end
	end
	return granted
end

function onLogin(cid)
	local player = Player(cid)
	if not player then
		return true
	end

	if player:getLevel() <= freeBlessMaxLevel then
		grantFreeBlessings(player)
		player:sendTextMessage(
			MESSAGE_EVENT_ADVANCE,
			string.format("Você está protegido pela bless gratuita automática até o nível %d.", freeBlessMaxLevel)
		)
		player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
	end
	return true
end

function onAdvance(player, skill, oldLevel, newLevel)
	if skill ~= SKILL_LEVEL or newLevel <= oldLevel then
		return true
	end

	if newLevel <= freeBlessMaxLevel then
		if grantFreeBlessings(player) then
			player:sendTextMessage(
				MESSAGE_EVENT_ADVANCE,
				string.format("Sua bless gratuita automática foi renovada (proteção até o nível %d).", freeBlessMaxLevel)
			)
			player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
		end
	elseif oldLevel <= freeBlessMaxLevel and newLevel > freeBlessMaxLevel then
		player:sendTextMessage(
			MESSAGE_EVENT_ADVANCE,
			string.format("Atenção: sua bless gratuita acabou ao ultrapassar o nível %d! A partir de agora, caso morra, será necessário comprar bless com !bless (e !pvpbless para PvP).", freeBlessMaxLevel)
		)
		player:sendTextMessage(
			MESSAGE_STATUS_WARNING,
			string.format("Sua bless gratuita acabou (nível %d+). Use !bless e !pvpbless para se proteger.", freeBlessMaxLevel)
		)
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
	end

	return true
end
