function onModalWindow(player, modalWindowId, buttonId, choiceId)
	player:skillWindowChoice(modalWindowId, buttonId, choiceId)
	return true
end

function onExtendedOpcode(player, opcode, buffer)
	if SkillMastery and opcode == SkillMastery.opcode then
		SkillMastery.handleExtendedOpcode(player, opcode, buffer)
	end
	return true
end

function onLogout(player)
	if SkillMastery then
		SkillMastery.onLogout(player)
	end
	return true
end

function onAdvance(player, skill, oldLevel, newLevel)
	if skill == SKILL_LEVEL then
		player:skillPointsAdvance(oldLevel, newLevel)
	end
	return true
end

function onLogin(player)
	player:registerEvent("skillPoints_advance")
	player:registerEvent("skillPoints_modal")
	player:registerEvent("skillPoints_opcode")
	player:registerEvent("skillPoints_logout")
	return true
end
