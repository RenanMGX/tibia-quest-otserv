-- Recompensa de Outfit Exclusiva das 8 Vocações Ascendidas (ActionID 55000, Level 400+)
local ASCENSION_OUTFITS = {
	[11] = {
		name = "Inferno Sorcerer",
		outfitName = "Solar Pyromancer",
		storage = 55001,
		male = 1229,
		female = 1230,
		colors = { lookHead = 79, lookBody = 94, lookLegs = 78, lookFeet = 94 },
	},
	[12] = {
		name = "Void Sorcerer",
		outfitName = "Abyssal Weaver",
		storage = 55002,
		male = 1231,
		female = 1232,
		colors = { lookHead = 90, lookBody = 114, lookLegs = 89, lookFeet = 88 },
	},
	[13] = {
		name = "Terra Druid",
		outfitName = "Symbiotic Archdruid",
		storage = 55003,
		male = 1233,
		female = 1234,
		colors = { lookHead = 19, lookBody = 63, lookLegs = 82, lookFeet = 101 },
	},
	[14] = {
		name = "Frost Druid",
		outfitName = "Cryogenic Sovereign",
		storage = 55004,
		male = 1235,
		female = 1236,
		colors = { lookHead = 0, lookBody = 86, lookLegs = 85, lookFeet = 19 },
	},
	[15] = {
		name = "Holy Paladin",
		outfitName = "Seraphic Inquisitor",
		storage = 55005,
		male = 1237,
		female = 1238,
		colors = { lookHead = 79, lookBody = 0, lookLegs = 79, lookFeet = 78 },
	},
	[16] = {
		name = "Iron Paladin",
		outfitName = "Bastion Sentinel",
		storage = 55006,
		male = 1239,
		female = 1240,
		colors = { lookHead = 57, lookBody = 77, lookLegs = 114, lookFeet = 76 },
	},
	[17] = {
		name = "Blood Knight",
		outfitName = "Crimson Executioner",
		storage = 55007,
		male = 1241,
		female = 1242,
		colors = { lookHead = 94, lookBody = 113, lookLegs = 114, lookFeet = 94 },
	},
	[18] = {
		name = "Templar Knight",
		outfitName = "Aegis Crusader",
		storage = 55008,
		male = 1243,
		female = 1244,
		colors = { lookHead = 79, lookBody = 0, lookLegs = 76, lookFeet = 78 },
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
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Parabéns! Você desbloqueou a outfit exclusiva %s (Addons 1 e 2) de %s!", cfg.outfitName, cfg.name))
	return true
end
