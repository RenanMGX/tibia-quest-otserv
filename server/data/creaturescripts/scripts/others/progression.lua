function onKill(player, target)
	if Progression and (not SystemToggles or SystemToggles.isEnabled("progression_contracts")) then
		Progression.handleKill(player, target)
	end
	return true
end

function onExtendedOpcode(player, opcode, buffer)
	if Progression and opcode == Progression.config.opcode then
		Progression.handleExtendedOpcode(player, opcode, buffer)
	end
	return true
end

function onModalWindow(player, modalWindowId, buttonId, choiceId)
	if Progression then
		Progression.handleModal(player, modalWindowId, buttonId, choiceId)
	end
	return true
end

function onLogout(player)
	if Progression then
		Progression.onLogout(player)
	end
	return true
end
