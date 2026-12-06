local CTF_JOIN = 15153
local CTF_LEAVE = 15154
local CTF_DROPFLAG = 15155

function onStepIn(creature, item, position, fromPosition)
	if not creature or not creature:isPlayer() then
		return false
	end

	local actionid = item:getActionId()
	if not captureTheFlag.open then
		if position ~= fromPosition then
			creature:teleportTo(fromPosition)
		end
		creature:sendCancelMessage('O evento Capture The Flag está fechado no momento.')
		return true
	end

	if actionid == CTF_JOIN then
		local returnPos = Position(32470, 32473, 6)
		if creature:getLevel() < 100 then
			creature:teleportTo(returnPos)
			creature:sendTextMessage(MESSAGE_INFO_DESCR, "Você precisa ser nível 100+ para entrar.")
			return false
		end

		if creature:getCondition(CONDITION_INVISIBLE) then
			creature:teleportTo(returnPos)
			creature:sendTextMessage(MESSAGE_INFO_DESCR, "Você não pode entrar com Utana Vid (invisível).")
			return false
		end

		if creature:getItemCount(2165) > 0 then
			creature:teleportTo(returnPos)
			creature:sendTextMessage(MESSAGE_INFO_DESCR, "Você não pode entrar carregando Stealth Ring.")
			return false
		end

		captureTheFlag.onJoin(creature)
		Game.broadcastMessage("[Capture The Flag] " .. creature:getName() .. " entrou no evento!", MESSAGE_STATUS_WARNING)
	elseif actionid == CTF_LEAVE then
		captureTheFlag.onLeave(creature)
		Game.broadcastMessage("[Capture The Flag] " .. creature:getName() .. " saiu do evento.", MESSAGE_STATUS_WARNING)
	elseif actionid == CTF_DROPFLAG then
		local info = captureTheFlag.players[creature:getName()]
		if not info then
			return true
		end
		local team = captureTheFlag.teams[info.team]
		local enemyTeam = captureTheFlag.teams[info.team == 1 and 2 or 1]
		if info.flag and position:getDistance(team.base) < position:getDistance(enemyTeam.base) then
			team.score = team.score + 1
			info.flag = nil
			captureTheFlag.round(info.team)
		end
	end
	return true
end
