-- Sistema compartilhado de Addon Doll (8982) e Mount Doll (9019)
-- Codificação obrigatória: ISO-8859-1

DollsRewards = DollsRewards or {}

DollsRewards.ADDON_DOLL_ID = 8982
DollsRewards.MOUNT_DOLL_ID = 9019
DollsRewards.AD_MODAL_ID = 1000
DollsRewards.MD_MODAL_ID = 1002

DollsRewards.OUTFITS = {
	[1]  = { name = "Citizen",         male = 128, female = 136 },
	[2]  = { name = "Hunter",          male = 129, female = 137 },
	[3]  = { name = "Mage",            male = 130, female = 138 },
	[4]  = { name = "Knight",          male = 131, female = 139 },
	[5]  = { name = "Noble",           male = 132, female = 140 },
	[6]  = { name = "Summoner",        male = 133, female = 141 },
	[7]  = { name = "Warrior",         male = 134, female = 142 },
	[8]  = { name = "Barbarian",       male = 143, female = 147 },
	[9]  = { name = "Druid",           male = 144, female = 148 },
	[10] = { name = "Wizard",          male = 145, female = 149 },
	[11] = { name = "Oriental",        male = 146, female = 150 },
	[12] = { name = "Pirate",          male = 151, female = 155 },
	[13] = { name = "Assassin",        male = 152, female = 156 },
	[14] = { name = "Beggar",          male = 153, female = 157 },
	[15] = { name = "Shaman",          male = 154, female = 158 },
	[16] = { name = "Norse",           male = 251, female = 252 },
	[17] = { name = "Nightmare",       male = 268, female = 269 },
	[18] = { name = "Jester",          male = 273, female = 270 },
	[19] = { name = "Brotherhood",     male = 278, female = 279 },
	[20] = { name = "Demonhunter",     male = 289, female = 288 },
	[21] = { name = "Yalaharian",      male = 325, female = 324 },
	[22] = { name = "Warmaster",       male = 335, female = 336 },
	[23] = { name = "Wayfarer",        male = 367, female = 366 },
	[24] = { name = "Afflicted",       male = 430, female = 431 },
	[25] = { name = "Elementalist",    male = 432, female = 433 },
	[26] = { name = "Deepling",        male = 463, female = 464 },
	[27] = { name = "Insectoid",       male = 465, female = 466 },
	[28] = { name = "Entrepreneur",    male = 472, female = 471 },
	[29] = { name = "Crystal Warlord", male = 512, female = 513 },
	[30] = { name = "Soil Guardian",   male = 516, female = 514 },
	[31] = { name = "Demon",           male = 541, female = 542 },
	[32] = { name = "Cave Explorer",   male = 574, female = 575 },
	[33] = { name = "Dream Warden",    male = 577, female = 578 },
	[34] = { name = "Champion",        male = 633, female = 632 },
	[35] = { name = "Conjurer",        male = 634, female = 635 },
	[36] = { name = "Beastmaster",     male = 637, female = 636 },
	[37] = { name = "Chaos Acolyte",   male = 665, female = 664 },
	[38] = { name = "Death Herald",    male = 667, female = 666 },
	[39] = { name = "Ranger",          male = 684, female = 683 },
	[40] = { name = "Ceremonial Garb", male = 695, female = 694 },
	[41] = { name = "Puppeteer",       male = 697, female = 696 },
	[42] = { name = "Spirit Caller",   male = 699, female = 698 },
	[43] = { name = "Evoker",          male = 725, female = 724 },
	[44] = { name = "Seaweaver",       male = 733, female = 732 },
	[45] = { name = "Recruiter",       male = 746, female = 745 },
	[46] = { name = "Sea Dog",         male = 750, female = 749 },
	[47] = { name = "Royal Pumpkin",   male = 760, female = 759 },
	[48] = { name = "Rift Warrior",    male = 846, female = 845 },
	[49] = { name = "Winter Warden",   male = 853, female = 852 }
}

DollsRewards.MOUNTS = {
	[1]  = { name = "Widow Queen",        id = 1 },
	[2]  = { name = "Racing Bird",        id = 2 },
	[3]  = { name = "War Bear",           id = 3 },
	[4]  = { name = "Black Sheep",        id = 4 },
	[5]  = { name = "Midnight Panther",   id = 5 },
	[6]  = { name = "Draptor",            id = 6 },
	[7]  = { name = "Titanica",           id = 7 },
	[8]  = { name = "Tin Lizzard",        id = 8 },
	[9]  = { name = "Blazebringer",       id = 9 },
	[10] = { name = "Rapid Boar",         id = 10 },
	[11] = { name = "Stampor",            id = 11 },
	[12] = { name = "Undead Cavebear",    id = 12 },
	[13] = { name = "Donkey",             id = 13 },
	[14] = { name = "Tiger Slug",         id = 14 },
	[15] = { name = "Uniwheel",           id = 15 },
	[16] = { name = "Crystal Wolf",       id = 16 },
	[17] = { name = "War Horse",          id = 17 },
	[18] = { name = "Kingly Deer",        id = 18 },
	[19] = { name = "Tamed Panda",        id = 19 },
	[20] = { name = "Dromedary",          id = 20 },
	[21] = { name = "Scorpion King",      id = 21 },
	[22] = { name = "Rented Horse",       id = 22 },
	[23] = { name = "Armoured War Horse", id = 23 },
	[24] = { name = "Shadow Draptor",     id = 24 },
	[25] = { name = "Rented Horse",       id = 25 },
	[26] = { name = "Rented Horse",       id = 26 },
	[27] = { name = "Lady Bug",           id = 27 },
	[28] = { name = "Manta Ray",          id = 28 },
	[29] = { name = "Ironblight",         id = 29 },
	[30] = { name = "Magma Crawler",      id = 30 },
	[31] = { name = "Dragonling",         id = 31 },
	[32] = { name = "Gnarlhound",         id = 32 },
	[33] = { name = "Crimson Ray",        id = 33 },
	[34] = { name = "Steelbeak",          id = 34 },
	[35] = { name = "Water Buffalo",      id = 35 },
	[36] = { name = "Tombstinger",        id = 36 },
	[37] = { name = "Platesaurian",       id = 37 },
	[38] = { name = "Ursagrodon",         id = 38 },
	[39] = { name = "The Hellgrip",       id = 39 },
	[40] = { name = "Noble Lion",         id = 40 },
	[41] = { name = "Desert King",        id = 41 },
	[42] = { name = "Shock Head",         id = 42 },
	[43] = { name = "Walker",             id = 43 },
	[44] = { name = "Azudocus",           id = 44 },
	[45] = { name = "Carpacosaurus",      id = 45 },
	[46] = { name = "Death Crawler",      id = 46 },
	[47] = { name = "Flamesteed",         id = 47 },
	[48] = { name = "Jade Lion",          id = 48 },
	[49] = { name = "Jade Pincer",        id = 49 },
	[50] = { name = "Nethersteed",        id = 50 },
	[51] = { name = "Tempest",            id = 51 },
	[52] = { name = "Winter King",        id = 52 },
	[53] = { name = "Doombringer",        id = 53 },
	[54] = { name = "Woodland Prince",    id = 54 },
	[55] = { name = "Hailtorm Fury",      id = 55 },
	[56] = { name = "Siegebreaker",       id = 56 },
	[57] = { name = "Poisonbane",         id = 57 },
	[58] = { name = "Blackpelt",          id = 58 },
	[59] = { name = "Golden Dragonfly",   id = 59 },
	[60] = { name = "Steel Bee",          id = 60 },
	[61] = { name = "Copper Fly",         id = 61 },
	[62] = { name = "Tundra Rambler",     id = 62 },
	[63] = { name = "Highland Yak",       id = 63 },
	[64] = { name = "Glacier Vagabond",   id = 64 },
	[65] = { name = "Flying Divan",       id = 65 },
	[66] = { name = "Magic Carpet",       id = 66 },
	[67] = { name = "Floating Kashmir",   id = 67 },
	[68] = { name = "Ringtail Waccoon",   id = 68 },
	[69] = { name = "Night Waccoon",      id = 69 },
	[70] = { name = "Emerald Waccoon",    id = 70 },
	[71] = { name = "Glooth Glider",      id = 71 },
	[72] = { name = "Shadow Hart",        id = 72 },
	[73] = { name = "Black Stag",         id = 73 },
	[74] = { name = "Emperor Deer",       id = 74 },
	[75] = { name = "Flitterkatzen",      id = 75 },
	[76] = { name = "Venompaw",           id = 76 },
	[77] = { name = "Batcat",             id = 77 },
	[78] = { name = "Sea Devil",          id = 78 },
	[79] = { name = "Coralripper",        id = 79 },
	[80] = { name = "Plumfish",           id = 80 },
	[81] = { name = "Gorongra",           id = 81 },
	[82] = { name = "Noctungra",          id = 82 },
	[83] = { name = "Silverneck",         id = 83 },
	[84] = { name = "Slagsnare",          id = 84 },
	[85] = { name = "Nightstinger",       id = 85 },
	[86] = { name = "Razorcreep",         id = 86 },
	[87] = { name = "Rift Runner",        id = 87 },
	[88] = { name = "Nightdweller",       id = 88 },
	[89] = { name = "Frostflare",         id = 89 },
	[90] = { name = "Cinderhoof",         id = 90 }
}

local function ownsFullOutfit(player, entry)
	return player:hasOutfit(entry.male, 3) and player:hasOutfit(entry.female, 3)
end

function DollsRewards.openAddonModal(player)
	if not player then return false end
	local window = ModalWindow(DollsRewards.AD_MODAL_ID, "Escolha seu Outfit!", "Você receberá o outfit selecionado com ambos os addons:")
	local count = 0
	for i = 1, #DollsRewards.OUTFITS do
		local entry = DollsRewards.OUTFITS[i]
		if not ownsFullOutfit(player, entry) then
			local label = entry.name
			if label == "Noble" or label == "Norse" then
				label = label .. (player:getSex() == 0 and "woman" or "man")
			end
			window:addChoice(i, label)
			count = count + 1
		end
	end
	if count == 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você já possui todos os outfits deste Addon Doll!")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return true
	end
	player:registerEvent("modalAD")
	window:addButton(100, "Confirmar")
	window:addButton(101, "Cancelar")
	window:setDefaultEnterButton(100)
	window:setDefaultEscapeButton(101)
	window:sendToPlayer(player)
	return true
end

function DollsRewards.openMountModal(player)
	if not player then return false end
	local window = ModalWindow(DollsRewards.MD_MODAL_ID, "Escolha sua Montaria!", "Você receberá a montaria selecionada:")
	local count = 0
	for i = 1, #DollsRewards.MOUNTS do
		local entry = DollsRewards.MOUNTS[i]
		if not player:hasMount(entry.id) then
			window:addChoice(i, entry.name)
			count = count + 1
		end
	end
	if count == 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você já possui todas as montarias deste Mount Doll!")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return true
	end
	player:registerEvent("modalMD")
	window:addButton(100, "Confirmar")
	window:addButton(101, "Cancelar")
	window:setDefaultEnterButton(100)
	window:setDefaultEscapeButton(101)
	window:sendToPlayer(player)
	return true
end

function DollsRewards.confirmAddon(player, buttonId, choiceId)
	player:unregisterEvent("modalAD")
	if buttonId ~= 100 or choiceId == 0 then
		return true
	end
	local entry = DollsRewards.OUTFITS[choiceId]
	if not entry then
		player:sendCancelMessage("Outfit inválido.")
		return true
	end
	if ownsFullOutfit(player, entry) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Você já possui o outfit completo %s. Seu Addon Doll não foi consumido.", entry.name))
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return true
	end
	if not player:removeItem(DollsRewards.ADDON_DOLL_ID, 1) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você precisa ter um Addon Doll na mochila!")
		return true
	end
	player:addOutfit(entry.male)
	player:addOutfitAddon(entry.male, 3)
	player:addOutfit(entry.female)
	player:addOutfitAddon(entry.female, 3)
	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Você desbloqueou o outfit completo '%s' (Addons 1 e 2)!", entry.name))
	return true
end

function DollsRewards.confirmMount(player, buttonId, choiceId)
	player:unregisterEvent("modalMD")
	if buttonId ~= 100 or choiceId == 0 then
		return true
	end
	local entry = DollsRewards.MOUNTS[choiceId]
	if not entry then
		player:sendCancelMessage("Montaria inválida.")
		return true
	end
	if player:hasMount(entry.id) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Você já possui a montaria %s. Seu Mount Doll não foi consumido.", entry.name))
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return true
	end
	if not player:removeItem(DollsRewards.MOUNT_DOLL_ID, 1) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você precisa ter um Mount Doll na mochila!")
		return true
	end
	player:addMount(entry.id)
	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Você desbloqueou a montaria '%s'!", entry.name))
	return true
end
