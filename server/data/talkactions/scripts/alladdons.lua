local looktypes = {
	128, 136, 129, 137, 130, 138, 131, 139, 132, 140, 133, 141, 134, 142,
	143, 147, 144, 148, 145, 149, 146, 150, 151, 155, 152, 156, 153, 157,
	154, 158, 251, 252, 268, 269, 273, 270, 278, 279, 289, 288, 325, 324,
	335, 336, 366, 367, 328, 329, 430, 431, 432, 433, 463, 464, 465, 466,
	471, 472, 512, 513, 514, 516, 541, 542, 574, 575, 577, 578, 632, 633,
	634, 635, 636, 637, 664, 665, 666, 667, 683, 684, 694, 695, 696, 697,
	698, 699, 724, 725, 732, 733, 745, 746, 749, 750, 759, 760, 845, 846,
	852, 853
}

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return true
	end

	local targetName = string.trim(param or "")
	local target = targetName ~= "" and Player(targetName) or player
	if not target then
		player:sendCancelMessage("Jogador '" .. targetName .. "' não encontrado ou offline.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("Você não tem permissão para alterar este jogador.")
		return false
	end

	logCommand(player, words, param)
	for i = 1, #looktypes do
		target:addOutfitAddon(looktypes[i], 3)
	end

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Todos os addons foram liberados para " .. target:getName() .. ".")
	if target ~= player then
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Staff] Todos os addons foram liberados no seu personagem.")
	end
	return false
end
