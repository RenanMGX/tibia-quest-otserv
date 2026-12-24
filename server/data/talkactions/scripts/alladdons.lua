local FALLBACK_LOOKTYPES = {
	128, 136, 129, 137, 130, 138, 131, 139, 132, 140, 133, 141, 134, 142,
	143, 147, 144, 148, 145, 149, 146, 150, 151, 155, 152, 156, 153, 157,
	154, 158, 251, 252, 268, 269, 273, 270, 278, 279, 289, 288, 325, 324,
	328, 329, 335, 336, 367, 366, 430, 431, 432, 433, 463, 464, 465, 466,
	472, 471, 512, 513, 516, 514, 541, 542, 574, 575, 577, 578, 610, 618,
	619, 620, 633, 632, 634, 635, 637, 636, 665, 664, 667, 666, 684, 683,
	695, 694, 697, 696, 699, 698, 725, 724, 733, 732, 746, 745, 750, 749,
	760, 759, 846, 845, 853, 852, 873, 874, 884, 885, 899, 900, 908, 909,
	931, 929, 955, 956, 957, 958, 962, 963, 964, 965, 966, 967, 968, 969,
	970, 971, 972, 973, 974, 975, 1021, 1020, 1023, 1024, 1042, 1043, 1051, 1050,
	1056, 1057, 1069, 1070, 1094, 1095, 1102, 1103, 1127, 1128, 1146, 1147, 1161, 1162,
	1173, 1174, 1154, 1155, 1198, 1199, 1219, 1220, 1228
}

local function loadAllOutfitLookTypes()
	local list = {}
	local seen = {}
	local f = io.open("data/XML/outfits.xml", "r")
	if f then
		for line in f:lines() do
			local enabled = line:match('enabled%s*=%s*"([^"]+)"')
			if enabled ~= "no" and enabled ~= "0" then
				local lt = tonumber(line:match('looktype%s*=%s*"(%d+)"'))
				if lt and lt > 0 and not seen[lt] then
					seen[lt] = true
					list[#list + 1] = lt
				end
			end
		end
		f:close()
	end
	if #list == 0 then
		return FALLBACK_LOOKTYPES
	end
	return list
end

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

	if logCommand then
		logCommand(player, words, param)
	end

	local looktypes = loadAllOutfitLookTypes()
	for i = 1, #looktypes do
		target:addOutfit(looktypes[i])
		target:addOutfitAddon(looktypes[i], 3)
	end

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Todos os %d outfits e addons foram liberados para %s.", #looktypes, target:getName()))
	if target ~= player then
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Staff] Todos os outfits e addons foram liberados no seu personagem.")
	end
	return false
end
