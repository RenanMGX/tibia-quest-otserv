-- Recompensa de Outfit Exclusiva das 11 Vocações Ascendidas (ActionID 55000, Level 400+)
local ASCENSION_OUTFITS = {
	[11] = {
		name = "Inferno Sorcerer",
		outfitName = "Inferno Sorcerer",
		storage = 55001,
		male = 1229,
		female = 1230,
		colors = { lookHead = 114, lookBody = 94, lookLegs = 78, lookFeet = 77 },
	},
	[12] = {
		name = "Void Sorcerer",
		outfitName = "Void Sorcerer",
		storage = 55002,
		male = 1231,
		female = 1232,
		colors = { lookHead = 90, lookBody = 114, lookLegs = 89, lookFeet = 88 },
	},
	[13] = {
		name = "Terra Druid",
		outfitName = "Terra Druid",
		storage = 55003,
		male = 1233,
		female = 1234,
		colors = { lookHead = 19, lookBody = 63, lookLegs = 82, lookFeet = 101 },
	},
	[14] = {
		name = "Frost Druid",
		outfitName = "Frost Druid",
		storage = 55004,
		male = 1235,
		female = 1236,
		colors = { lookHead = 0, lookBody = 86, lookLegs = 85, lookFeet = 19 },
	},
	[15] = {
		name = "Holy Paladin",
		outfitName = "Holy Paladin",
		storage = 55005,
		male = 1237,
		female = 1238,
		colors = { lookHead = 79, lookBody = 0, lookLegs = 79, lookFeet = 78 },
	},
	[16] = {
		name = "Iron Paladin",
		outfitName = "Iron Paladin",
		storage = 55006,
		male = 1239,
		female = 1240,
		colors = { lookHead = 19, lookBody = 78, lookLegs = 0, lookFeet = 77 },
	},
	[17] = {
		name = "Blood Knight",
		outfitName = "Blood Knight",
		storage = 55007,
		male = 1241,
		female = 1242,
		colors = { lookHead = 132, lookBody = 113, lookLegs = 94, lookFeet = 114 },
	},
	[18] = {
		name = "Templar Knight",
		outfitName = "Templar Knight",
		storage = 55008,
		male = 1243,
		female = 1244,
		colors = { lookHead = 78, lookBody = 0, lookLegs = 76, lookFeet = 77 },
	},
	[19] = {
		name = "Tempest Sorcerer",
		outfitName = "Tempest Sorcerer",
		storage = 55009,
		male = 1245,
		female = 1246,
		colors = { lookHead = 85, lookBody = 88, lookLegs = 86, lookFeet = 79 },
	},
	[22] = {
		name = "Storm Monk",
		outfitName = "Storm Monk",
		storage = 55010,
		male = 1249,
		female = 1250,
		colors = { lookHead = 85, lookBody = 88, lookLegs = 86, lookFeet = 79 },
	},
	[23] = {
		name = "Jade Monk",
		outfitName = "Jade Monk",
		storage = 55011,
		male = 1251,
		female = 1252,
		colors = { lookHead = 19, lookBody = 63, lookLegs = 82, lookFeet = 101 },
	},
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getLevel() < 400 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você precisa ser Level 400+ para receber a outfit exclusiva da sua ascensão.")
		fromPosition:sendMagicEffect(CONST_ME_POFF)
		return true
	end

	local vocId = player:getVocation():getId()
	local cfg = ASCENSION_OUTFITS[vocId]
	if not cfg then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Apenas jogadores com uma das 11 vocações ascendidas podem resgatar esta recompensa.")
		fromPosition:sendMagicEffect(CONST_ME_POFF)
		return true
	end

	if player:getStorageValue(cfg.storage) >= 1 and player:hasOutfit(cfg.male, 3) and player:hasOutfit(cfg.female, 3) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você já resgatou a outfit exclusiva de " .. cfg.name .. ".")
		fromPosition:sendMagicEffect(CONST_ME_POFF)
		return true
	end

	player:addOutfit(cfg.male)
	player:addOutfitAddon(cfg.male, 3)
	if cfg.female ~= cfg.male then
		player:addOutfit(cfg.female)
		player:addOutfitAddon(cfg.female, 3)
	end

	local lookType = (player:getSex() == PLAYERSEX_FEMALE) and cfg.female or cfg.male
	local outfit = player:getOutfit()
	outfit.lookType = lookType
	outfit.lookTypeEx = 0
	outfit.lookAddons = 3
	outfit.lookHead = cfg.colors.lookHead
	outfit.lookBody = cfg.colors.lookBody
	outfit.lookLegs = cfg.colors.lookLegs
	outfit.lookFeet = cfg.colors.lookFeet
	player:setOutfit(outfit)

	player:setStorageValue(cfg.storage, 1)
	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Parabéns! Você desbloqueou a outfit exclusiva %s (Addons 1 e 2)!", cfg.outfitName))
	return true
end
