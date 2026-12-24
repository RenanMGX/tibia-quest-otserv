-- Recompensa de Outfit Exclusiva das 8 Vocações Ascendidas (ActionID 55000, Level 400+)
local ASCENSION_OUTFITS = {
	[11] = {
		name = "Inferno Sorcerer",
		outfitName = "Flamefury Mage",
		storage = 55001,
		male = 1228,
		female = 1228,
		colors = { lookHead = 94, lookBody = 77, lookLegs = 94, lookFeet = 79 },
	},
	[12] = {
		name = "Void Sorcerer",
		outfitName = "Battle Mage",
		storage = 55002,
		male = 1069,
		female = 1070,
		colors = { lookHead = 114, lookBody = 90, lookLegs = 114, lookFeet = 88 },
	},
	[13] = {
		name = "Terra Druid",
		outfitName = "Grove Keeper",
		storage = 55003,
		male = 908,
		female = 909,
		colors = { lookHead = 82, lookBody = 63, lookLegs = 82, lookFeet = 101 },
	},
	[14] = {
		name = "Frost Druid",
		outfitName = "Winter Warden",
		storage = 55004,
		male = 853,
		female = 852,
		colors = { lookHead = 85, lookBody = 86, lookLegs = 85, lookFeet = 19 },
	},
	[15] = {
		name = "Holy Paladin",
		outfitName = "Sun Priest",
		storage = 55005,
		male = 1023,
		female = 1024,
		colors = { lookHead = 79, lookBody = 0, lookLegs = 79, lookFeet = 78 },
	},
	[16] = {
		name = "Iron Paladin",
		outfitName = "Sinister Archer",
		storage = 55006,
		male = 1102,
		female = 1103,
		colors = { lookHead = 95, lookBody = 114, lookLegs = 95, lookFeet = 115 },
	},
	[17] = {
		name = "Blood Knight",
		outfitName = "Revenant",
		storage = 55007,
		male = 1154,
		female = 1155,
		colors = { lookHead = 94, lookBody = 114, lookLegs = 94, lookFeet = 114 },
	},
	[18] = {
		name = "Templar Knight",
		outfitName = "Decaying Defender",
		storage = 55008,
		male = 1219,
		female = 1220,
		colors = { lookHead = 0, lookBody = 79, lookLegs = 0, lookFeet = 79 },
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
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Apenas jogadores com uma das 8 vocações ascendidas podem resgatar esta recompensa.")
		fromPosition:sendMagicEffect(CONST_ME_POFF)
		return true
	end

	if player:getStorageValue(cfg.storage) >= 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você já resgatou a outfit exclusiva de " .. cfg.name .. ".")
		fromPosition:sendMagicEffect(CONST_ME_POFF)
		return true
	end

	player:addOutfit(cfg.male)
	player:addOutfitAddon(cfg.male, 3)
	player:addOutfit(cfg.female)
	player:addOutfitAddon(cfg.female, 3)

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
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Parabéns! Você desbloqueou a outfit exclusiva %s (Addons 1 e 2) de %s!", cfg.outfitName, cfg.name))
	return true
end
