function onStepIn(creature, item, position, fromPosition)
	if not creature or not creature:isPlayer() then
		return false
	end

	if not Battlefield:onJoin(creature) then
		creature:teleportTo(fromPosition)
		creature:sendTextMessage(MESSAGE_INFO_DESCR, "Você precisa ser nível 150+ para entrar no BattleField Event.")
		return false
	end
	return true
end
