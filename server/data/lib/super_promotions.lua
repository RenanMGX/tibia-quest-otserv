-- Sistema Central de Super Promocoes, Jornada e Afinidade Oculta
-- Codificacao obrigatoria: ISO-8859-1

CONST_ME_SOLAR_SUPERNOVA = CONST_ME_SOLAR_SUPERNOVA or 196
CONST_ME_EMBER_VORTEX = CONST_ME_EMBER_VORTEX or 197
CONST_ME_VOID_SINGULARITY = CONST_ME_VOID_SINGULARITY or 198
CONST_ME_GAIA_BLOOM = CONST_ME_GAIA_BLOOM or 199
CONST_ME_CRYSTAL_SHATTER = CONST_ME_CRYSTAL_SHATTER or 200
CONST_ME_SERAPH_DECREE = CONST_ME_SERAPH_DECREE or 201
CONST_ME_IRON_AEGIS = CONST_ME_IRON_AEGIS or 202
CONST_ME_CRIMSON_REND = CONST_ME_CRIMSON_REND or 203

CONST_ANI_SOLAR_LANCE = CONST_ANI_SOLAR_LANCE or 60
CONST_ANI_VOID_ORB = CONST_ANI_VOID_ORB or 61
CONST_ANI_SERAPH_BOLT = CONST_ANI_SERAPH_BOLT or 62
CONST_ME_AURA_INFERNO = CONST_ME_AURA_INFERNO or 204
CONST_ME_AURA_VOID = CONST_ME_AURA_VOID or 205
CONST_ME_AURA_TERRA = CONST_ME_AURA_TERRA or 206
CONST_ME_AURA_FROST = CONST_ME_AURA_FROST or 207
CONST_ME_AURA_HOLY = CONST_ME_AURA_HOLY or 208
CONST_ME_AURA_IRON = CONST_ME_AURA_IRON or 209
CONST_ME_AURA_BLOOD = CONST_ME_AURA_BLOOD or 210
CONST_ME_AURA_TEMPLAR = CONST_ME_AURA_TEMPLAR or 211
CONST_ME_BLAZING_TETHER = CONST_ME_BLAZING_TETHER or 212
CONST_ME_VOID_RIFT = CONST_ME_VOID_RIFT or 213
CONST_ME_FROST_MIRROR = CONST_ME_FROST_MIRROR or 214
CONST_ME_CELESTIAL_QUIVER = CONST_ME_CELESTIAL_QUIVER or 215
CONST_ME_BLOOD_CHAINS = CONST_ME_BLOOD_CHAINS or 216
CONST_ANI_BLAZING_CHAIN = CONST_ANI_BLAZING_CHAIN or 63
CONST_ANI_FROST_LANCE = CONST_ANI_FROST_LANCE or 64
CONST_ME_AURA_TEMPEST = CONST_ME_AURA_TEMPEST or 217
CONST_ME_VOLT_CHAIN = CONST_ME_VOLT_CHAIN or 218
CONST_ME_STORM_VORTEX = CONST_ME_STORM_VORTEX or 219
CONST_ME_SOLAR_FLARE = CONST_ME_SOLAR_FLARE or 220
CONST_ME_VOID_SLICE = CONST_ME_VOID_SLICE or 221
CONST_ME_VERDANT_BLOOM = CONST_ME_VERDANT_BLOOM or 222
CONST_ME_FROST_NOVA = CONST_ME_FROST_NOVA or 223
CONST_ME_SERAPH_SMITE = CONST_ME_SERAPH_SMITE or 224
CONST_ME_BASTION_WAVE = CONST_ME_BASTION_WAVE or 225
CONST_ME_AEGIS_RETRIBUTION = CONST_ME_AEGIS_RETRIBUTION or 226
CONST_ANI_VOLT_BOLT = CONST_ANI_VOLT_BOLT or 65
CONST_ANI_VOID_DART = CONST_ANI_VOID_DART or 66
CONST_ANI_VERDANT_THORN = CONST_ANI_VERDANT_THORN or 67
CONST_ME_AURA_STORM_MONK = CONST_ME_AURA_STORM_MONK or 233
CONST_ME_AURA_JADE_MONK = CONST_ME_AURA_JADE_MONK or 234
CONST_ME_STORM_PALM = CONST_ME_STORM_PALM or 235
CONST_ME_TEMPEST_CYCLONE = CONST_ME_TEMPEST_CYCLONE or 236
CONST_ME_THUNDER_KICK = CONST_ME_THUNDER_KICK or 237
CONST_ME_VOLTAIC_MANTRA = CONST_ME_VOLTAIC_MANTRA or 238
CONST_ME_LIGHTNING_ASCENSION = CONST_ME_LIGHTNING_ASCENSION or 239
CONST_ME_CATACLYSM_TEMPEST = CONST_ME_CATACLYSM_TEMPEST or 240
CONST_ME_JADE_PALM = CONST_ME_JADE_PALM or 241
CONST_ME_VERDANT_SANCTUARY = CONST_ME_VERDANT_SANCTUARY or 242
CONST_ME_LOTUS_WAVE = CONST_ME_LOTUS_WAVE or 243
CONST_ME_IRON_BAMBOO_SHIELD = CONST_ME_IRON_BAMBOO_SHIELD or 244
CONST_ME_SERENITY_BLOOM = CONST_ME_SERENITY_BLOOM or 245
CONST_ME_EMERALD_CATACLYSM = CONST_ME_EMERALD_CATACLYSM or 246
CONST_ANI_STORM_CHI = CONST_ANI_STORM_CHI or 68
CONST_ANI_JADE_CHI = CONST_ANI_JADE_CHI or 69

SuperPromotions = SuperPromotions or {}

SuperPromotions.config = {
	requiredLevel = 400,
	requiredKills = 20,
	npcName = "Archon Aurelius",
	npcPos = Position(32342, 32269, 6),
	crystalItemId = 9942,
	crystalActionId = 65001,
	sealItemId = 9980,
	sealActionId = 65002,
	summonCooldownSec = 60,
	sentinelTimeoutMs = 5 * 60 * 1000,
	tier2RequiredLevel = 550,
	tier2RequiredKills = 30,
	tier2CatalystItemId = 9941,
	tier2CatalystActionId = 65003,
	tier2CoreItemId = 21401,
	tier2CoreActionId = 65004,
	tier2SummonCooldownSec = 60,
	tier2TrialTimeoutMs = 7 * 60 * 1000,
	tier3RequiredLevel = 700,
	tier3RequiredKills = 40,
	tier3CatalystItemId = 10158,
	tier3CatalystActionId = 65005,
	tier3CoreItemId = 10155,
	tier3CoreActionId = 65006,
	tier3SummonCooldownSec = 60,
	tier3TrialTimeoutMs = 8 * 60 * 1000,
	opcode = 54,
	affinityHudOpcode = 55,
	modalSelectId = 7950,
	modalConfirmId = 7951,
	buttons = {
		select = 1,
		cancel = 2,
		confirm = 1,
		back = 2
	},
	storages = {
		stage = 650000,          -- -1/0 = nao iniciado, 1 = prova ativa, 2 = selo obtido, 3 = ascendido
		kills = 650001,          -- 0..20 abates
		sentinelKilled = 650002, -- 1 = derrotou Ascension Sentinel
		chosenVoc = 650003,      -- 11..19
		summonCooldown = 650004, -- os.time()
		pendingChoice = 650005,  -- escolha temporaria entre modais
		inArena = 650014,        -- 1 enquanto o jogador esta na arena instanciada
		arenaSlot = 650015,      -- indice do slot ocupado
		trialFailed = 650016,    -- 1 quando morreu ou desconectou na arena
		returnX = 650017,
		returnY = 650018,
		returnZ = 650019,
		voidAegisUntil = 650011,
		wardenWardUntil = 650012,
		templarBastionUntil = 650013,
		sovereignPotionCd = 650020,
		infernoOverdriveUntil = 650021,
		voidPactUntil = 650022,
		terraSanctuaryUntil = 650023,
		frostSurgeUntil = 650024,
		holyFocusUntil = 650025,
		ironStanceUntil = 650026,
		bloodFrenzyUntil = 650027,
		templarCitadelUntil = 650028,
		frostMirrorUntil = 650029,
		holyQuiverUntil = 650030,
		tempestSurgeUntil = 650031,
		frostMirrorCharges = 650032,
		terraSapShield = 650033,
		stormOverchargeUntil = 650034,
		stormMantraUntil = 650035,
		jadeBambooUntil = 650036,
		jadeSerenityBloomUntil = 650037,
		stormChargeCount = 650038,
		jadeSealCount = 650039,
		tier2Unlocked = 650040,
		tier2Stage = 650041,
		tier2Kills = 650042,
		tier2BossKilled = 650043,
		tier2InArena = 650044,
		tier2ArenaSlot = 650045,
		tier2TrialFailed = 650046,
		tier2ReturnX = 650047,
		tier2ReturnY = 650048,
		tier2ReturnZ = 650049,
		tier2Cooldown = 650050,
		tier3Unlocked = 650051,
		tier3Stage = 650052,
		tier3Kills = 650053,
		tier3BossKilled = 650054,
		tier3InArena = 650055,
		tier3ArenaSlot = 650056,
		tier3TrialFailed = 650057,
		tier3ReturnX = 650058,
		tier3ReturnY = 650059,
		tier3ReturnZ = 650060,
		tier3Cooldown = 650061
	}
}

SuperPromotions.ARENA_CONFIG = {
	originX = 28100,
	originY = 28100,
	z = 7,
	spacing = 60,
	cols = 10,
	maxRadius = 10,
	durationSec = 300
}

SuperPromotions.CLASS_TRIALS = {
	[5] = {
		bossName = "Ascension Archon Pyrovox",
		arenaName = "Arena Arcana",
		radius = 8,
		ground = 407,        -- black marble floor
		accentGround = 406,  -- white marble floor
		wallH = 1025,
		wallV = 1026,
		pillarItem = 1515,   -- marble pillar
		pillars = { {-4, -4}, {4, -4}, {-4, 4}, {4, 4} }
	},
	[6] = {
		bossName = "Ascension Elder Sylvanor",
		arenaName = "Arena da Natureza",
		radius = 8,
		ground = 424,        -- stone tile
		accentGround = 106,  -- grass
		wallH = 1025,
		wallV = 1026,
		pillarItem = 2700,   -- fir tree
		pillars = { {-4, -4}, {4, -4}, {-4, 4}, {4, 4} }
	},
	[7] = {
		bossName = "Ascension Duelist Valkorath",
		arenaName = "Arena do Horizonte",
		radius = 9,
		ground = 414,        -- tiled floor
		accentGround = 406,  -- white marble floor
		wallH = 1025,
		wallV = 1026,
		pillarItem = 1515,
		pillars = { {-5, -5}, {5, -5}, {-5, 5}, {5, 5} }
	},
	[8] = {
		bossName = "Ascension Juggernaut Ferronox",
		arenaName = "Arena de Ferro",
		radius = 7,
		ground = 431,        -- stone floor
		accentGround = 424,  -- stone tile
		wallH = 1025,
		wallV = 1026,
		pillarItem = 1515,
		pillars = {}         -- duelo corpo a corpo aberto e justo para Knight
	},
	[21] = {
		bossName = "Ascension Grandmaster Kailor",
		arenaName = "Arena do Lótus Celestial",
		radius = 7,
		ground = 406,
		accentGround = 424,
		wallH = 1025,
		wallV = 1026,
		pillarItem = 1515,
		pillars = { {-4, -4}, {4, -4}, {-4, 4}, {4, 4} }
	}
}

SuperPromotions.TRIAL_BOSS_NAMES = {
	["ascension sentinel"] = true,
	["ascension archon pyrovox"] = true,
	["ascension elder sylvanor"] = true,
	["ascension duelist valkorath"] = true,
	["ascension juggernaut ferronox"] = true,
	["ascension grandmaster kailor"] = true
}

SuperPromotions.activeArenas = SuperPromotions.activeArenas or {}

SuperPromotions.CLASSES = {
	[11] = {
		id = 11,
		name = "Inferno Sorcerer",
		parentVocId = 5,
		parentName = "Master Sorcerer",
		baseVocId = 1,
		archetype = "Piromante da Forja Solar",
		shortDesc = "Fogo puro com Calor Arcano (0-5), Solo em Brasas (5 cargas) e Plasma Solar contra imunes.",
		spells = {
			"exevo ignis (Ignis Lance - Lvl 400)",
			"exori gran ignis (Blazing Tether - Lvl 420)",
			"exevo max flam (Infernal Cataclysm - Lvl 440)",
			"utamo gran flam (Solar Overdrive - Lvl 470)",
			"exevo meteor flam (Cinder Meteor - Lvl 515)",
			"exori detonate flam (Thermal Rupture - Lvl 560)",
			"exevo ultimas flam (Supernova Apocalypse - Lvl 610)"
		}
	},
	[12] = {
		id = 12,
		name = "Void Sorcerer",
		parentVocId = 5,
		parentName = "Master Sorcerer",
		baseVocId = 1,
		archetype = "Tecelão do Vazio",
		shortDesc = "Morte e Sombra puras: Entropia (0-4), Barreira de Mana Shield, Sifão e Salto Dimensional.",
		spells = {
			"exori umbra (Rift Bolt - Lvl 400)",
			"utani umbra (Void Step - Lvl 420)",
			"exevo max mort (Abyssal Singularity - Lvl 445)",
			"utamo gran vita (Aegis of the Void - Lvl 475)",
			"exevo umbra lux (Entropic Collapse - Lvl 515)",
			"exevo drain mort (Soul Devourer - Lvl 560)",
			"exevo ultimas mort (Cosmic Eclipse - Lvl 610)"
		}
	},
	[13] = {
		id = 13,
		name = "Terra Druid",
		parentVocId = 6,
		parentName = "Elder Druid",
		baseVocId = 2,
		archetype = "Guardião Simbiótico",
		shortDesc = "Esporos corrosivos que perfuram imunes a Terra, Broto de Gaia (8s) e cura de grupo suprema.",
		spells = {
			"exori silva (Thorn Pierce - Lvl 400)",
			"exura max sio (Sanctuary Bloom - Lvl 425)",
			"exevo silva hur (Bramble Wave - Lvl 460)",
			"utevo silva (Grove Totem - Lvl 495)",
			"utamo silva (Barkskin Aegis - Lvl 530)",
			"exevo gran silva (Gaia Wrath - Lvl 570)",
			"exevo ultimas tera (Worldtree Cataclysm - Lvl 610)"
		}
	},
	[14] = {
		id = 14,
		name = "Frost Druid",
		parentVocId = 6,
		parentName = "Elder Druid",
		baseVocId = 2,
		archetype = "Soberano Criogênico",
		shortDesc = "Cristalização (1-3) com Estilhaço Cinético (rompe imunes a Gelo) e Espelho Permafrost.",
		spells = {
			"exori glacies (Cryo Lance - Lvl 400)",
			"utamo glacies (Permafrost Mirror - Lvl 425)",
			"exevo glacies hur (Glacial Cone - Lvl 450)",
			"utani gran frigo (Permafrost Surge - Lvl 480)",
			"exevo max frigo (Glacial Shatter - Lvl 520)",
			"exevo gran glacies (Rime Cascade - Lvl 565)",
			"exevo ultimas frigo (Absolute Borealis - Lvl 610)"
		}
	},
	[15] = {
		id = 15,
		name = "Holy Paladin",
		parentVocId = 7,
		parentName = "Royal Paladin",
		baseVocId = 3,
		archetype = "Inquisidor Seráfico",
		shortDesc = "Escala híbrida real (Dist+ML), Selos Seráficos (1-3), Aljava Celestial e Luz Cauterizante.",
		spells = {
			"exori seraph con (Seraphic Arrow - Lvl 400)",
			"exevo max san (Judgement Volley - Lvl 430)",
			"exeta gran con (Celestial Quiver - Lvl 455)",
			"utito gran san (Radiant Focus - Lvl 480)",
			"exevo lux san (Luminous Cascade - Lvl 515)",
			"exori gran san (Divine Lance - Lvl 560)",
			"exevo ultimas san (Heaven Decree - Lvl 610)"
		}
	},
	[16] = {
		id = 16,
		name = "Iron Paladin",
		parentVocId = 7,
		parentName = "Royal Paladin",
		baseVocId = 3,
		archetype = "Baluarte de Cerco",
		shortDesc = "Arsenal adaptativo (Arco/Shield), Cargas de Bastião (0-4) e munição rúnica contra imunes.",
		spells = {
			"exura max san (Aegis Benediction - Lvl 400)",
			"exori max con (Sanctified Spearstorm - Lvl 435)",
			"exeta sentinel res (Sanctified Guard - Lvl 470)",
			"utamo sentinel (Ironwarden Stance - Lvl 510)",
			"exori bastion con (Bulwark Cannon - Lvl 555)",
			"exevo ultimas warden (Colossus Judgement - Lvl 605)"
		}
	},
	[17] = {
		id = 17,
		name = "Blood Knight",
		parentVocId = 8,
		parentName = "Elite Knight",
		baseVocId = 4,
		archetype = "Carrasco Carmesim",
		shortDesc = "Correntes de Sangue, sacrifício de HP com Hemorragia real e Lâmina Espectral vs imunes.",
		spells = {
			"exori sanguis (Hemorrhage Strike - Lvl 400)",
			"exori max (Cataclysmic Cleave - Lvl 440)",
			"exori sanguis res (Blood Chains - Lvl 465)",
			"utito sanguis (Bloodlust Ascendant - Lvl 495)",
			"exori rush (Savage Leap - Lvl 540)",
			"exori ultimas gore (Carnage Apocalypse - Lvl 600)"
		}
	},
	[18] = {
		id = 18,
		name = "Templar Knight",
		parentVocId = 8,
		parentName = "Elite Knight",
		baseVocId = 4,
		archetype = "Cruzado da Égide",
		shortDesc = "Fervor da Égide (0-5) ao defender/provocar, Contragolpe Sacro, barreira em grupo e cura segura.",
		spells = {
			"exori aegis (Aegis Bash - Lvl 400)",
			"exeta max res (Templar Decree - Lvl 435)",
			"utamo citadel (Radiant Citadel - Lvl 480)",
			"exura citadel ico (Consecrated Recovery - Lvl 525)",
			"exori justiciar (Justiciar Hammer - Lvl 565)",
			"exori ultimas aegis (Sovereign Crusade - Lvl 610)"
		}
	},
	[19] = {
		id = 19,
		name = "Tempest Sorcerer",
		parentVocId = 5,
		parentName = "Master Sorcerer",
		baseVocId = 1,
		archetype = "Arquimago da Espiral Voltaica",
		shortDesc = "Energia pura: Carga Voltaica (0-5), Arco em Cadeia controlado e sobrecarga crítica.",
		spells = {
			"exori fulgur (Volt Bolt - Lvl 400)",
			"utani fulgur (Gale Step - Lvl 420)",
			"exevo max vis (Thunderstorm Vortex - Lvl 445)",
			"utamo gran vis (Static Barrier - Lvl 475)",
			"exevo fulgur lux (Ion Railbeam - Lvl 515)",
			"exevo chain vis (Arc Overload - Lvl 560)",
			"exevo ultimas vis (Maelstrom Apocalypse - Lvl 610)"
		}
	},
	[22] = {
		id = 22,
		name = "Storm Monk",
		parentVocId = 21,
		parentName = "Exalted Monk",
		baseVocId = 20,
		archetype = "Punho da Tormenta Voltaica",
		shortDesc = "Energia + Físico em combos críticos velozes: Cargas da Tormenta (0-5), Arco Voltaico e Ruptura Cinética contra imunes.",
		spells = {
			"exori storm (Storm Palm - Lvl 400)",
			"utani storm (Storm Step - Lvl 420)",
			"exevo max storm (Tempest Cyclone - Lvl 445)",
			"utamo storm (Voltaic Mantra - Lvl 475)",
			"exevo storm lux (Gale Pierce - Lvl 515)",
			"exori gran storm (Thunder Kick - Lvl 550)",
			"utito gran storm (Lightning Ascension - Lvl 575)",
			"exevo ultimas storm (Cataclysm Tempest - Lvl 610)"
		}
	},
	[23] = {
		id = 23,
		name = "Jade Monk",
		parentVocId = 21,
		parentName = "Exalted Monk",
		baseVocId = 20,
		archetype = "Guardião do Santuário de Jade",
		shortDesc = "Terra + Físico com alta mitigação, Escudo de Bambu, Ondas de Lótus que curam aliados e contra-ataque espiritual.",
		spells = {
			"exori jade (Jade Palm - Lvl 400)",
			"exori gran jade (Tranquil Strike - Lvl 425)",
			"exevo jade hur (Lotus Wave - Lvl 455)",
			"utamo jade (Iron Bamboo Shield - Lvl 485)",
			"exeta jade res (Jade Mantra - Lvl 515)",
			"exura gran mas jade (Verdant Sanctuary - Lvl 545)",
			"utura gran jade (Serenity Bloom - Lvl 575)",
			"exevo ultimas jade (Emerald Cataclysm - Lvl 610)"
		}
	}
}

SuperPromotions.BRANCHES = {
	[5] = { 11, 12, 19 },
	[6] = { 13, 14 },
	[7] = { 15, 16 },
	[8] = { 17, 18 },
	[21] = { 22, 23 }
}

SuperPromotions.TRIAL_MONSTERS = {
	["demon"] = true,
	["hellhound"] = true,
	["juggernaut"] = true,
	["grim reaper"] = true,
	["fury"] = true,
	["vexclaw"] = true,
	["grimeleech"] = true,
	["hellflayer"] = true,
	["frazzlemaw"] = true,
	["guzzlemaw"] = true,
	["dawnfire asura"] = true,
	["midnight asura"] = true,
	["dark torturer"] = true,
	["blightwalker"] = true,
	["undead dragon"] = true,
	["draken elite"] = true,
	["draken abomination"] = true,
	["silencer"] = true,
	["retching horror"] = true,
	["choking fear"] = true
}

SuperPromotions.activeSentinels = SuperPromotions.activeSentinels or {}
SuperPromotions.AFFINITY_ITEMS = SuperPromotions.AFFINITY_ITEMS or {}

local THE_OTHERS_VOC_ID = 24
local THE_OTHERS_CLASS_INFO = {
	id = 24,
	parentVocId = 5,
	lineage = "The Others",
	name = "The Others",
	desc = "The Others"
}
local THE_OTHERS_ORDER = { 11, 12, 19, 13, 14, 15, 16, 17, 18, 22, 23 }

local function isStaffTheOthers(player)
	if not player or not player:isPlayer() then
		return false
	end
	if player:getVocation():getId() ~= THE_OTHERS_VOC_ID then
		return false
	end
	local grp = player:getGroup()
	return grp ~= nil and grp:getAccess() and grp:getId() >= 4
end

local function isActualSuperClass(player)
	if not player then
		return false
	end
	return SuperPromotions.CLASSES[player:getVocation():getId()] ~= nil
end

local function getEffectiveClassInfo(player, vocId)
	if vocId == THE_OTHERS_VOC_ID and isStaffTheOthers(player) then
		return THE_OTHERS_CLASS_INFO
	end
	return SuperPromotions.CLASSES[vocId]
end

local function getPlayerAffinitiesForVocTable(vocId, vocTbl, player, forceOthers)
	if type(vocTbl) ~= "table" then
		return {}
	end
	local useOthers = (forceOthers ~= nil) and forceOthers or (vocId == THE_OTHERS_VOC_ID and isStaffTheOthers(player))
	if useOthers and vocId == THE_OTHERS_VOC_ID then
		local out = {}
		for i = 1, #THE_OTHERS_ORDER do
			local subVoc = THE_OTHERS_ORDER[i]
			local aff = vocTbl[subVoc]
			if aff then
				out[#out + 1] = { vocId = subVoc, aff = aff }
			end
		end
		return out
	end
	local aff = vocTbl[vocId]
	if aff then
		return { { vocId = vocId, aff = aff } }
	end
	return {}
end

function SuperPromotions.isMultiTierEntry(entry)
	return type(entry) == "table" and type(entry.tiers) == "table"
end

function SuperPromotions.getEntryVocTableForTier(entry, tier)
	if type(entry) ~= "table" then
		return nil
	end
	if type(entry.tiers) == "table" then
		return entry.tiers[tier]
	end
	local singleTier = (entry.tier == 3 and 3) or (entry.tier == 2 and 2) or 1
	if tier == singleTier then
		return entry
	end
	return nil
end

function SuperPromotions.getItemTiers(canonicalId, entry)
	local e = entry or (canonicalId and SuperPromotions.AFFINITY_ITEMS[canonicalId]) or nil
	if type(e) ~= "table" then
		return { 1 }
	end
	if type(e.tiers) == "table" then
		local out = {}
		for t = 1, 3 do
			if type(e.tiers[t]) == "table" then
				out[#out + 1] = t
			end
		end
		if #out > 0 then
			return out
		end
	end
	if e.tier == 3 then
		return { 3 }
	elseif e.tier == 2 then
		return { 2 }
	end
	return { 1 }
end

local function getPlayerAffinitiesForItem(vocId, entry, player)
	if type(entry) ~= "table" then
		return {}
	end
	if type(entry.tiers) == "table" then
		local tiers = SuperPromotions.getItemTiers(nil, entry)
		for i = #tiers, 1, -1 do
			local list = getPlayerAffinitiesForVocTable(vocId, entry.tiers[tiers[i]], player)
			if #list > 0 then
				return list
			end
		end
		return {}
	end
	return getPlayerAffinitiesForVocTable(vocId, entry, player)
end

function SuperPromotions.isSuperPromoted(player)
	if not player then
		return false
	end
	local vocId = player:getVocation():getId()
	return SuperPromotions.CLASSES[vocId] ~= nil or isStaffTheOthers(player)
end

function SuperPromotions.getClassInfo(vocId)
	return SuperPromotions.CLASSES[vocId]
end

function SuperPromotions.getItemTier(canonicalId, entry)
	local tiers = SuperPromotions.getItemTiers(canonicalId, entry)
	return tiers[#tiers] or 1
end

-- Resolve maior Tier atualmente desbloqueado (substitui Tiers inferiores, sem acumular)
-- Retorna: activeTierOrNil, activeAffList, nextLockedTierOrNil, allTiers, lowestCompatTier, lowestCompatList
function SuperPromotions.getEffectiveTierForPlayer(canonicalId, player, vocId, entry, isOthers, t2Unlocked, t3Unlocked)
	local e = entry or (canonicalId and SuperPromotions.AFFINITY_ITEMS[canonicalId]) or nil
	if type(e) ~= "table" then
		return nil, {}, nil, {}, 1, {}
	end
	local tiers = SuperPromotions.getItemTiers(canonicalId, e)
	local t2Ok = (t2Unlocked ~= nil) and t2Unlocked or SuperPromotions.hasTier2Unlocked(player)
	local t3Ok = (t3Unlocked ~= nil) and t3Unlocked or (t2Ok and SuperPromotions.hasTier3Unlocked(player))

	local activeTier = nil
	local activeList = {}
	local nextLockedTier = nil
	local lowestTier = tiers[1] or 1
	local lowestList = {}

	for i = 1, #tiers do
		local t = tiers[i]
		local vocTbl = SuperPromotions.getEntryVocTableForTier(e, t)
		local list = getPlayerAffinitiesForVocTable(vocId, vocTbl, player, isOthers)
		if #list > 0 then
			if #lowestList == 0 then
				lowestTier = t
				lowestList = list
			end
			local unlocked = (t == 1) or (t == 2 and t2Ok) or (t == 3 and t3Ok)
			if unlocked then
				activeTier = t
				activeList = list
			elseif not nextLockedTier then
				nextLockedTier = t
			end
		end
	end

	return activeTier, activeList, nextLockedTier, tiers, lowestTier, lowestList
end

function SuperPromotions.hasTier2Unlocked(player)
	if not player or not player:isPlayer() then
		return false
	end
	if isStaffTheOthers(player) then
		return true
	end
	if not SuperPromotions.isSuperPromoted(player) then
		return false
	end
	if player:getLevel() < (SuperPromotions.config.tier2RequiredLevel or 550) then
		return false
	end
	return player:getStorageValue(SuperPromotions.config.storages.tier2Unlocked) == 1
end

function SuperPromotions.getTier2Status(player)
	local cfg = SuperPromotions.config
	local st = cfg.storages
	if not player or not player:isPlayer() then
		return { unlocked = false, stage = 0, kills = 0, reqKills = cfg.tier2RequiredKills or 30, reqLevel = cfg.tier2RequiredLevel or 550, bossKilled = false, levelOk = false }
	end
	local lvl = player:getLevel()
	local stage = math.max(0, player:getStorageValue(st.tier2Stage))
	local kills = math.max(0, player:getStorageValue(st.tier2Kills))
	local bossKilled = player:getStorageValue(st.tier2BossKilled) == 1
	local unlocked = SuperPromotions.hasTier2Unlocked(player)
	return {
		unlocked = unlocked,
		stage = stage,
		kills = kills,
		reqKills = cfg.tier2RequiredKills or 30,
		reqLevel = cfg.tier2RequiredLevel or 550,
		bossKilled = bossKilled,
		levelOk = lvl >= (cfg.tier2RequiredLevel or 550)
	}
end

function SuperPromotions.hasTier3Unlocked(player)
	if not player or not player:isPlayer() then
		return false
	end
	if isStaffTheOthers(player) then
		return true
	end
	if not SuperPromotions.hasTier2Unlocked(player) then
		return false
	end
	if player:getLevel() < (SuperPromotions.config.tier3RequiredLevel or 700) then
		return false
	end
	return player:getStorageValue(SuperPromotions.config.storages.tier3Unlocked) == 1
end

function SuperPromotions.getTier3Status(player)
	local cfg = SuperPromotions.config
	local st = cfg.storages
	if not player or not player:isPlayer() then
		return { unlocked = false, stage = 0, kills = 0, reqKills = cfg.tier3RequiredKills or 40, reqLevel = cfg.tier3RequiredLevel or 700, bossKilled = false, levelOk = false }
	end
	local lvl = player:getLevel()
	local stage = math.max(0, player:getStorageValue(st.tier3Stage))
	local kills = math.max(0, player:getStorageValue(st.tier3Kills))
	local bossKilled = player:getStorageValue(st.tier3BossKilled) == 1
	local unlocked = SuperPromotions.hasTier3Unlocked(player)
	return {
		unlocked = unlocked,
		stage = stage,
		kills = kills,
		reqKills = cfg.tier3RequiredKills or 40,
		reqLevel = cfg.tier3RequiredLevel or 700,
		bossKilled = bossKilled,
		levelOk = lvl >= (cfg.tier3RequiredLevel or 700)
	}
end

local FORBIDDEN_SOULBOUND_CONTAINERS = {
	[2589] = true,  -- Depot Locker
	[2590] = true,
	[2591] = true,
	[2592] = true,
	[2594] = true,  -- Depot Chest
	[2595] = true,  -- Parcel
	[2596] = true,  -- Stamped Parcel
	[2597] = true,  -- Letter
	[2598] = true,  -- Stamped Letter
	[2599] = true,  -- Label
	[14404] = true, -- Mail / Inbox box
	[14405] = true,
	[21518] = true, -- Reward Container
	[25452] = true, -- Depot Null
	[25968] = true, -- Reward Chest
	[26052] = true, -- Store Inbox
	[26377] = true  -- Gold Pouch
}
for depotId = 25453, 25470 do
	FORBIDDEN_SOULBOUND_CONTAINERS[depotId] = true
end

local function isForbiddenSoulboundContainerId(itemId)
	return FORBIDDEN_SOULBOUND_CONTAINERS[itemId] == true
end

local function isDirectSoulboundItem(item)
	if not item then
		return false
	end
	local aid = item:getActionId()
	return aid == SuperPromotions.config.crystalActionId
		or aid == SuperPromotions.config.sealActionId
		or aid == SuperPromotions.config.tier2CatalystActionId
		or aid == SuperPromotions.config.tier2CoreActionId
		or aid == SuperPromotions.config.tier3CatalystActionId
		or aid == SuperPromotions.config.tier3CoreActionId
end

local function collectSoulboundItems(item, outList)
	if not item then
		return
	end
	if isDirectSoulboundItem(item) then
		outList[#outList + 1] = item
	end
	if item:isContainer() and item.getSize then
		for i = 0, item:getSize() - 1 do
			local child = item:getItem(i)
			if child then
				collectSoulboundItems(child, outList)
			end
		end
	end
end

function SuperPromotions.isSoulboundQuestItem(item)
	if not item then
		return false
	end
	if isDirectSoulboundItem(item) then
		return true
	end
	if item:isContainer() and item.getSize then
		for i = 0, item:getSize() - 1 do
			local child = item:getItem(i)
			if child and SuperPromotions.isSoulboundQuestItem(child) then
				return true
			end
		end
	end
	return false
end

function SuperPromotions.getQuestItemOwner(item)
	if not item or not item.getAttribute then
		return nil
	end
	local raw = item:getAttribute(ITEM_ATTRIBUTE_SPECIAL)
	if type(raw) == "string" and #raw > 0 then
		local owner = tonumber(raw:match("^superPromoOwner:(%d+)$")) or tonumber(raw)
		if owner and owner > 0 then
			return owner
		end
	end
	return nil
end

local function canStampLegacyQuestItem(player, item)
	if not player or not item then
		return false
	end
	local st = SuperPromotions.config.storages
	local aid = item:getActionId()
	if aid == SuperPromotions.config.crystalActionId then
		return player:getStorageValue(st.stage) == 1 and player:getStorageValue(st.kills) >= SuperPromotions.config.requiredKills and not SuperPromotions.isSuperPromoted(player)
	elseif aid == SuperPromotions.config.sealActionId then
		return (player:getStorageValue(st.stage) == 2 or player:getStorageValue(st.sentinelKilled) == 1) and not SuperPromotions.isSuperPromoted(player)
	elseif aid == SuperPromotions.config.tier2CatalystActionId then
		return player:getStorageValue(st.tier2Stage) == 2 and player:getStorageValue(st.tier2BossKilled) ~= 1 and player:getStorageValue(st.tier2Unlocked) ~= 1 and SuperPromotions.isSuperPromoted(player)
	elseif aid == SuperPromotions.config.tier2CoreActionId then
		return (player:getStorageValue(st.tier2Stage) == 3 or player:getStorageValue(st.tier2BossKilled) == 1) and player:getStorageValue(st.tier2Unlocked) ~= 1 and SuperPromotions.isSuperPromoted(player)
	elseif aid == SuperPromotions.config.tier3CatalystActionId then
		return player:getStorageValue(st.tier3Stage) == 2 and player:getStorageValue(st.tier3BossKilled) ~= 1 and player:getStorageValue(st.tier3Unlocked) ~= 1 and SuperPromotions.hasTier2Unlocked(player)
	elseif aid == SuperPromotions.config.tier3CoreActionId then
		return (player:getStorageValue(st.tier3Stage) == 3 or player:getStorageValue(st.tier3BossKilled) == 1) and player:getStorageValue(st.tier3Unlocked) ~= 1 and SuperPromotions.hasTier2Unlocked(player)
	end
	return false
end

function SuperPromotions.stampQuestItemOwner(player, item)
	if not player or not item or not item.setAttribute then
		return
	end
	item:setAttribute(ITEM_ATTRIBUTE_SPECIAL, "superPromoOwner:" .. tostring(player:getGuid()))
	local desc = item:getAttribute(ITEM_ATTRIBUTE_DESCRIPTION) or ""
	if not desc:find("Vinculado exclusivamente ao personagem:", 1, true) then
		if #desc > 0 then
			desc = desc .. "\n"
		end
		item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, desc .. "[Vinculado exclusivamente ao personagem: " .. player:getName() .. " - Intransferível]")
	end
end

function SuperPromotions.isQuestItemOwnedBy(player, item)
	if not player or not item then
		return false
	end
	local list = {}
	collectSoulboundItems(item, list)
	if #list == 0 then
		return false
	end
	local guid = player:getGuid()
	for i = 1, #list do
		local qItem = list[i]
		local ownerGuid = SuperPromotions.getQuestItemOwner(qItem)
		if ownerGuid then
			if ownerGuid ~= guid then
				return false
			end
		elseif canStampLegacyQuestItem(player, qItem) then
			SuperPromotions.stampQuestItemOwner(player, qItem)
		else
			return false
		end
	end
	return true
end

local function collectPersonalInboxes(player)
	local boxes = {}
	if not player then
		return boxes
	end
	if CONST_SLOT_STORE_INBOX and player.getSlotItem then
		local storeInbox = player:getSlotItem(CONST_SLOT_STORE_INBOX)
		if type(storeInbox) == "userdata" and storeInbox.getSize then
			boxes[#boxes + 1] = storeInbox
		end
	end
	if player.getInbox then
		local mailInbox = player:getInbox()
		if type(mailInbox) == "userdata" and mailInbox.getSize then
			local duplicate = false
			for i = 1, #boxes do
				if boxes[i] == mailInbox then
					duplicate = true
					break
				end
			end
			if not duplicate then
				boxes[#boxes + 1] = mailInbox
			end
		end
	end
	return boxes
end

local function isQuestItemValidForState(player, item)
	if not player or not item then
		return false
	end
	local st = SuperPromotions.config.storages
	local stage = player:getStorageValue(st.stage)
	local kills = player:getStorageValue(st.kills)
	local sentinelKilled = player:getStorageValue(st.sentinelKilled)
	local aid = item:getActionId()
	if aid == SuperPromotions.config.crystalActionId then
		return stage == 1 and kills >= SuperPromotions.config.requiredKills and sentinelKilled ~= 1
	elseif aid == SuperPromotions.config.sealActionId then
		return stage == 2 or sentinelKilled == 1
	elseif aid == SuperPromotions.config.tier2CatalystActionId then
		return SuperPromotions.isSuperPromoted(player) and player:getStorageValue(st.tier2Unlocked) ~= 1 and player:getStorageValue(st.tier2BossKilled) ~= 1
	elseif aid == SuperPromotions.config.tier2CoreActionId then
		return SuperPromotions.isSuperPromoted(player) and player:getStorageValue(st.tier2Unlocked) ~= 1
	elseif aid == SuperPromotions.config.tier3CatalystActionId then
		return SuperPromotions.hasTier2Unlocked(player) and player:getStorageValue(st.tier3Unlocked) ~= 1 and player:getStorageValue(st.tier3BossKilled) ~= 1
	elseif aid == SuperPromotions.config.tier3CoreActionId then
		return SuperPromotions.hasTier2Unlocked(player) and player:getStorageValue(st.tier3Unlocked) ~= 1
	end
	return false
end

function SuperPromotions.sanitizePlayerQuestItems(player)
	if not player or not player:isPlayer() then
		return
	end
	local roots = {}
	for slot = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
		local slotItem = player:getSlotItem(slot)
		if slotItem then
			roots[#roots + 1] = slotItem
		end
	end
	local inboxes = collectPersonalInboxes(player)
	for i = 1, #inboxes do
		roots[#roots + 1] = inboxes[i]
	end
	if player.getDepotChest then
		for depotId = 1, 18 do
			local ok, depotChest = pcall(function() return player:getDepotChest(depotId, false) end)
			if ok and depotChest then
				roots[#roots + 1] = depotChest
			end
		end
	end
	local list = {}
	for i = 1, #roots do
		collectSoulboundItems(roots[i], list)
	end
	local guid = player:getGuid()
	local isAscended = SuperPromotions.isSuperPromoted(player) or player:getStorageValue(SuperPromotions.config.storages.stage) == 3
	for i = 1, #list do
		local qItem = list[i]
		local ownerGuid = SuperPromotions.getQuestItemOwner(qItem)
		local qAid = qItem:getActionId()
		local isTier1Q = (qAid == SuperPromotions.config.crystalActionId or qAid == SuperPromotions.config.sealActionId)
		if (isTier1Q and isAscended) or not isQuestItemValidForState(player, qItem) then
			qItem:remove(qItem:getCount())
		elseif ownerGuid then
			if ownerGuid ~= guid then
				qItem:remove(qItem:getCount())
			end
		elseif canStampLegacyQuestItem(player, qItem) then
			SuperPromotions.stampQuestItemOwner(player, qItem)
		else
			qItem:remove(qItem:getCount())
		end
	end
end

function SuperPromotions.canMoveQuestItem(player, item, fromPosition, toPosition)
	if not player or not item then
		return false
	end
	if not SuperPromotions.isQuestItemOwnedBy(player, item) then
		player:sendCancelMessage("Este item sagrado está vinculado a outro personagem e não pode ser transferido.")
		return false
	end
	if toPosition.x ~= CONTAINER_POSITION then
		player:sendCancelMessage("Este item sagrado é vinculado ao seu personagem e não pode ser jogado no chão, correio ou terceiros.")
		return false
	end
	if bit.band(toPosition.y, 0x40) == 0 then
		if toPosition.y < CONST_SLOT_HEAD or toPosition.y > CONST_SLOT_AMMO then
			player:sendCancelMessage("Este item sagrado não pode ser movido para esse slot.")
			return false
		end
		local slotItem = player:getSlotItem(toPosition.y)
		if slotItem and isForbiddenSoulboundContainerId(slotItem:getId()) then
			player:sendCancelMessage("Este item sagrado só pode permanecer em suas mochilas pessoais.")
			return false
		end
		return true
	end
	local destContainer = player:getContainerById(toPosition.y - 64)
	if not destContainer or destContainer:getTopParent() ~= player then
		player:sendCancelMessage("Este item sagrado não pode ser guardado em depot, baú ou recipiente externo.")
		return false
	end
	if destContainer.getItem then
		local subItem = destContainer:getItem(toPosition.z)
		if subItem and subItem:isContainer() and isForbiddenSoulboundContainerId(subItem:getId()) then
			player:sendCancelMessage("Este item sagrado não pode ser colocado em parcel, carta ou compartimento bloqueado.")
			return false
		end
	end
	local cur = destContainer
	while cur and cur ~= player do
		if cur.getId and isForbiddenSoulboundContainerId(cur:getId()) then
			player:sendCancelMessage("Este item sagrado não pode ser colocado em parcel, carta, depot ou store inbox.")
			return false
		end
		cur = cur.getParent and cur:getParent() or nil
	end
	return true
end

local function findQuestItemInContainer(container, player, itemId, actionId)
	if not container or not container.getSize then
		return nil
	end
	for i = 0, container:getSize() - 1 do
		local child = container:getItem(i)
		if child then
			if child:getId() == itemId and child:getActionId() == actionId and SuperPromotions.isQuestItemOwnedBy(player, child) then
				return child
			end
			if child:isContainer() then
				local nested = findQuestItemInContainer(child, player, itemId, actionId)
				if nested then
					return nested
				end
			end
		end
	end
	return nil
end

function SuperPromotions.findQuestItem(player, itemId, actionId)
	if not player then
		return nil
	end
	for slot = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
		local slotItem = player:getSlotItem(slot)
		if slotItem then
			if slotItem:getId() == itemId and slotItem:getActionId() == actionId and SuperPromotions.isQuestItemOwnedBy(player, slotItem) then
				return slotItem
			end
			if slotItem:isContainer() then
				local found = findQuestItemInContainer(slotItem, player, itemId, actionId)
				if found then
					return found
				end
			end
		end
	end
	local inboxes = collectPersonalInboxes(player)
	for i = 1, #inboxes do
		local found = findQuestItemInContainer(inboxes[i], player, itemId, actionId)
		if found then
			return found
		end
	end
	return nil
end

local function deliverQuestItem(player, itemId, actionId, customName, customDesc)
	local item = Game.createItem(itemId, 1)
	if not item then
		return false
	end
	item:setActionId(actionId)
	item:setAttribute(ITEM_ATTRIBUTE_NAME, customName)
	item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, customDesc .. "\n[Vinculado exclusivamente ao personagem: " .. player:getName() .. " - Intransferível]")
	item:setAttribute(ITEM_ATTRIBUTE_SPECIAL, "superPromoOwner:" .. tostring(player:getGuid()))

	if player:addItemEx(item, false) == RETURNVALUE_NOERROR then
		return true
	end
	local inboxes = collectPersonalInboxes(player)
	for i = 1, #inboxes do
		local inbox = inboxes[i]
		if inbox and inbox.addItemEx and inbox:addItemEx(item, FLAG_NOLIMIT) == RETURNVALUE_NOERROR then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Super Promoção] Sua mochila estava cheia; o item '" .. customName .. "' foi enviado para sua Inbox.")
			return true
		end
	end
	item:remove()
	return false
end
SuperPromotions.deliverQuestItem = deliverQuestItem

function SuperPromotions.giveTrialCrystal(player)
	if SuperPromotions.findQuestItem(player, SuperPromotions.config.crystalItemId, SuperPromotions.config.crystalActionId) then
		return true
	end
	return deliverQuestItem(
		player,
		SuperPromotions.config.crystalItemId,
		SuperPromotions.config.crystalActionId,
		"Cristal da Provação",
		"Um cristal vibrante ligado ao Juramento da Ascensão. Use-o para ser teleportado à Arena Instanciada da sua classe e enfrentar seu Guardião."
	)
end

function SuperPromotions.giveAscensionSeal(player)
	if SuperPromotions.findQuestItem(player, SuperPromotions.config.sealItemId, SuperPromotions.config.sealActionId) then
		return true
	end
	return deliverQuestItem(
		player,
		SuperPromotions.config.sealItemId,
		SuperPromotions.config.sealActionId,
		"Selo da Ascensão",
		"Um selo imaculado conquistado na Arena da Ascensão. Entregue-o a Archon Aurelius na sacada PZ de Thais (32342, 32269, 6) para escolher sua Super Promoção."
	)
end

local function getArenaSlotOrigin(slotIdx)
	local cfg = SuperPromotions.ARENA_CONFIG
	local idx0 = slotIdx - 1
	local col = idx0 % cfg.cols
	local row = math.floor(idx0 / cfg.cols)
	return Position(cfg.originX + col * cfg.spacing, cfg.originY + row * cfg.spacing, cfg.z)
end

local function getArenaSlotFromPos(pos)
	if not pos then
		return nil
	end
	local cfg = SuperPromotions.ARENA_CONFIG
	if pos.z ~= cfg.z then
		return nil
	end
	local relX = pos.x - cfg.originX
	local relY = pos.y - cfg.originY
	if relX < -cfg.maxRadius or relY < -cfg.maxRadius then
		return nil
	end
	local col = math.floor((relX + math.floor(cfg.spacing / 2)) / cfg.spacing)
	local row = math.floor((relY + math.floor(cfg.spacing / 2)) / cfg.spacing)
	if col < 0 or col >= cfg.cols or row < 0 or row > 20 then
		return nil
	end
	local cx = cfg.originX + col * cfg.spacing
	local cy = cfg.originY + row * cfg.spacing
	if math.abs(pos.x - cx) <= cfg.maxRadius and math.abs(pos.y - cy) <= cfg.maxRadius then
		return row * cfg.cols + col + 1
	end
	return nil
end

local function isPositionInArenaRegion(pos)
	return getArenaSlotFromPos(pos) ~= nil
end

function SuperPromotions.isArenaStaff(player)
	if not player or not player:isPlayer() then
		return false
	end
	local group = player:getGroup()
	if group and (group:getAccess() or group:getId() >= 4) then
		return true
	end
	if StaffRoles and StaffRoles.hasRole and StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end
	return false
end

local function getSafeTemplePos(player)
	local town = player and player.getTown and player:getTown()
	local tPos = town and town.getTemplePosition and town:getTemplePosition()
	if tPos and tPos.x and tPos.x > 0 then
		return tPos
	end
	return SuperPromotions.config.npcPos
end
SuperPromotions.getSafeTemplePos = getSafeTemplePos

local function getSavedReturnPos(player)
	local st = SuperPromotions.config.storages
	local rx = player:getStorageValue(st.returnX)
	local ry = player:getStorageValue(st.returnY)
	local rz = player:getStorageValue(st.returnZ)
	if rx > 0 and ry > 0 and rz >= 0 then
		local p = Position(rx, ry, rz)
		if not isPositionInArenaRegion(p) and Tile(p) then
			return p
		end
	end
	return SuperPromotions.config.npcPos
end

local function clearSavedReturnPos(player)
	local st = SuperPromotions.config.storages
	player:setStorageValue(st.returnX, -1)
	player:setStorageValue(st.returnY, -1)
	player:setStorageValue(st.returnZ, -1)
end

local function cleanArenaSlotContents(slotIdx)
	local origin = getArenaSlotOrigin(slotIdx)
	local maxR = SuperPromotions.ARENA_CONFIG.maxRadius
	for dx = -maxR, maxR do
		for dy = -maxR, maxR do
			local pos = Position(origin.x + dx, origin.y + dy, origin.z)
			local tile = Tile(pos)
			if tile then
				local creatures = tile:getCreatures()
				if creatures then
					for i = 1, #creatures do
						local c = creatures[i]
						if c and c:isMonster() then
							SuperPromotions.activeSentinels[c:getId()] = nil
							c:remove()
						end
					end
				end
				local items = tile:getItems()
				if items then
					for i = 1, #items do
						local it = items[i]
						if it then
							it:remove()
						end
					end
				end
			end
		end
	end
end

local function buildArenaSlot(slotIdx, vocId)
	local trial = SuperPromotions.CLASS_TRIALS[vocId]
	if not trial then
		return nil
	end
	local origin = getArenaSlotOrigin(slotIdx)
	local maxR = SuperPromotions.ARENA_CONFIG.maxRadius
	local r = trial.radius

	cleanArenaSlotContents(slotIdx)

	-- Garante o chao limpo em toda a zona da arena e cria os limites justos desta classe
	for dx = -maxR, maxR do
		for dy = -maxR, maxR do
			local pos = Position(origin.x + dx, origin.y + dy, origin.z)
			local tile = Tile(pos) or Game.createTile(pos, true)
			if tile then
				local desiredGround = trial.ground
				if math.abs(dx) <= 2 and math.abs(dy) <= 2 then
					desiredGround = trial.accentGround
				end
				local g = tile:getGround()
				if g and g:getId() ~= desiredGround then
					g:remove()
					g = nil
				end
				if not g and math.abs(dx) <= r and math.abs(dy) <= r then
					tile:addItem(desiredGround, 1, FLAG_NOLIMIT)
				end

				if math.abs(dx) <= r and math.abs(dy) <= r then
					if dx == -r or dx == r then
						tile:addItem(trial.wallV, 1, FLAG_NOLIMIT)
					elseif dy == -r or dy == r then
						tile:addItem(trial.wallH, 1, FLAG_NOLIMIT)
					end
				end
			end
		end
	end

	-- Braseiros iluminados nos 4 cantos internos
	local cornerOff = r - 1
	for _, cOff in ipairs({ {-cornerOff, -cornerOff}, {cornerOff, -cornerOff}, {-cornerOff, cornerOff}, {cornerOff, cornerOff} }) do
		local cPos = Position(origin.x + cOff[1], origin.y + cOff[2], origin.z)
		local cTile = Tile(cPos)
		if cTile then
			cTile:addItem(1484, 1, FLAG_NOLIMIT)
		end
	end

	-- Pilares taticos especificos da vocacao (sem obstruir melee de Knight)
	for _, pOff in ipairs(trial.pillars) do
		local pPos = Position(origin.x + pOff[1], origin.y + pOff[2], origin.z)
		local pTile = Tile(pPos)
		if pTile then
			pTile:addItem(trial.pillarItem, 1, FLAG_NOLIMIT)
		end
	end

	return origin, trial
end

local function releaseArenaSlot(slotIdx)
	local info = SuperPromotions.activeArenas[slotIdx]
	if info then
		if info.bossId then
			local b = Monster(info.bossId)
			if b then
				b:getPosition():sendMagicEffect(CONST_ME_POFF)
				b:remove()
			end
			SuperPromotions.activeSentinels[info.bossId] = nil
		end
		SuperPromotions.activeArenas[slotIdx] = nil
	end
	cleanArenaSlotContents(slotIdx)
end

local function releaseArenasOwnedBy(guid)
	for slotIdx, info in pairs(SuperPromotions.activeArenas) do
		if info.ownerGuid == guid then
			releaseArenaSlot(slotIdx)
		end
	end
	for mid, info in pairs(SuperPromotions.activeSentinels) do
		if info.ownerGuid == guid then
			local m = Monster(mid)
			if m then
				m:remove()
			end
			SuperPromotions.activeSentinels[mid] = nil
		end
	end
end

local function isArenaSlotBusy(slotIdx)
	local info = SuperPromotions.activeArenas[slotIdx]
	if not info then
		return false
	end
	local now = os.time()
	if info.deadline and now > info.deadline then
		releaseArenaSlot(slotIdx)
		return false
	end
	local owner = nil
	for _, online in ipairs(Game.getPlayers()) do
		if online:getGuid() == info.ownerGuid then
			owner = online
			break
		end
	end
	if not owner then
		releaseArenaSlot(slotIdx)
		return false
	end
	local pSlot = getArenaSlotFromPos(owner:getPosition())
	if pSlot ~= slotIdx then
		releaseArenaSlot(slotIdx)
		return false
	end
	return true
end

local function allocateArenaSlot()
	for slotIdx = 1, 100 do
		if not isArenaSlotBusy(slotIdx) then
			return slotIdx
		end
	end
	return nil
end

local function teleportPlayerAfterVictory(playerId, slotIdx)
	local player = Player(playerId)
	if player then
		local dest = getSavedReturnPos(player)
		clearSavedReturnPos(player)
		player:setStorageValue(SuperPromotions.config.storages.arenaSlot, -1)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_HOLYAREA)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Super Promoção] Você retornou vitorioso da arena com o Selo da Ascensão! Fale com Archon Aurelius ({seal} ou {choose}).")
	end
	if slotIdx then
		releaseArenaSlot(slotIdx)
	end
end

local function handleArenaTimeout(slotIdx)
	local info = SuperPromotions.activeArenas[slotIdx]
	if not info then
		return
	end
	local owner = nil
	for _, online in ipairs(Game.getPlayers()) do
		if online:getGuid() == info.ownerGuid then
			owner = online
			break
		end
	end
	releaseArenaSlot(slotIdx)
	if owner then
		local st = SuperPromotions.config.storages
		owner:setStorageValue(st.inArena, -1)
		owner:setStorageValue(st.arenaSlot, -1)
		owner:setStorageValue(st.trialFailed, -1)
		clearSavedReturnPos(owner)
		if SuperPromotions.isArenaStaff(owner) then
			owner:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Prova da Ascensão - Staff] O tempo desta instância expirou; como Staff, você não foi kickado nem teleportado.")
			return
		end
		local tPos = getSafeTemplePos(owner)
		owner:teleportTo(tPos)
		tPos:sendMagicEffect(CONST_ME_POFF)
		owner:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Prova da Ascensão] Tempo esgotado na arena (derrota)! Você foi enviado ao templo e precisará pedir um novo Cristal da Provação a Archon Aurelius.")
	end
end

function SuperPromotions.onUseCrystal(player, item)
	if not player or not item or item:getActionId() ~= SuperPromotions.config.crystalActionId then
		return false
	end
	if not SuperPromotions.isQuestItemOwnedBy(player, item) then
		player:sendCancelMessage("Este Cristal da Provação está vinculado a outro personagem.")
		return true
	end
	local st = SuperPromotions.config.storages
	if SuperPromotions.isSuperPromoted(player) or player:getStorageValue(st.stage) == 3 then
		player:sendCancelMessage("Você já concluiu sua Ascensão definitiva.")
		return true
	end
	if player:getLevel() < SuperPromotions.config.requiredLevel then
		player:sendCancelMessage("Você precisa de Nível " .. SuperPromotions.config.requiredLevel .. "+ para despertar este cristal.")
		return true
	end
	if player:getStorageValue(st.sentinelKilled) == 1 then
		player:sendCancelMessage("Você já venceu o desafio da arena. Fale com Archon Aurelius no terraço sul de Thais (32342, 32269, 6)!")
		return true
	end
	if player:getStorageValue(st.kills) < SuperPromotions.config.requiredKills then
		player:sendCancelMessage("Complete primeiro os " .. SuperPromotions.config.requiredKills .. " abates da Prova dos Ecos.")
		return true
	end
	if player:getStorageValue(st.inArena) == 1 or isPositionInArenaRegion(player:getPosition()) then
		player:sendCancelMessage("Você já está dentro da Arena da Ascensão!")
		return true
	end
	if player:isPzLocked() then
		player:sendCancelMessage("Aguarde seu PZ Lock encerrar antes de entrar na Arena da Ascensão.")
		return true
	end

	local vocId = player:getVocation():getId()
	if vocId == THE_OTHERS_VOC_ID then
		player:sendCancelMessage("Sua classe secreta não participa da Prova da Ascensão.")
		return true
	end
	local trial = SuperPromotions.CLASS_TRIALS[vocId]
	if not trial then
		player:sendCancelMessage("É necessário possuir uma promoção tradicional (Master Sorcerer, Elder Druid, Royal Paladin ou Elite Knight).")
		return true
	end

	local guid = player:getGuid()
	releaseArenasOwnedBy(guid)

	local slotIdx = allocateArenaSlot()
	if not slotIdx then
		player:sendCancelMessage("Todas as instâncias da arena estão ocupadas no momento. Tente novamente em instantes.")
		return true
	end

	local origin = buildArenaSlot(slotIdx, vocId)
	if not origin then
		releaseArenaSlot(slotIdx)
		player:sendCancelMessage("Não foi possível preparar sua arena instanciada.")
		return true
	end

	local playerSpawn = Position(origin.x, origin.y + math.max(3, trial.radius - 2), origin.z)
	local bossSpawn = Position(origin.x, origin.y - math.max(3, trial.radius - 3), origin.z)
	local boss = Game.createMonster(trial.bossName, bossSpawn, true, false)
	if not boss then
		releaseArenaSlot(slotIdx)
		player:sendCancelMessage("Falha ao invocar o guardião da arena (" .. trial.bossName .. ").")
		return true
	end

	-- Salva posicao de retorno e consome o Cristal da Provacao ao entrar
	local retPos = player:getPosition()
	player:setStorageValue(st.returnX, retPos.x)
	player:setStorageValue(st.returnY, retPos.y)
	player:setStorageValue(st.returnZ, retPos.z)
	player:setStorageValue(st.inArena, 1)
	player:setStorageValue(st.arenaSlot, slotIdx)
	player:setStorageValue(st.trialFailed, -1)

	item:remove(1)

	local now = os.time()
	local deadline = now + SuperPromotions.ARENA_CONFIG.durationSec
	local bid = boss:getId()
	SuperPromotions.activeSentinels[bid] = { ownerGuid = guid, slotIdx = slotIdx, expiresAt = deadline }
	SuperPromotions.activeArenas[slotIdx] = {
		ownerGuid = guid,
		ownerId = player:getId(),
		bossId = bid,
		vocId = vocId,
		deadline = deadline
	}

	retPos:sendMagicEffect(CONST_ME_TELEPORT)
	player:teleportTo(playerSpawn)
	playerSpawn:sendMagicEffect(CONST_ME_HOLYAREA)
	bossSpawn:sendMagicEffect(CONST_ME_TELEPORT)
	boss:say("Bem-vindo à " .. trial.arenaName .. ", " .. player:getName() .. "! Prove o valor da sua classe!", TALKTYPE_MONSTER_YELL)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format(
		"[%s - Instância #%d] Enfrente %s (5 min)! Vitória = Selo da Ascensão e retorno automático. Morte ou desconexão = derrota (será necessário pedir outro cristal ao NPC).",
		trial.arenaName, slotIdx, trial.bossName
	))
	return true
end

function SuperPromotions.onKill(player, target)
	if not player or not target or not target:isMonster() then
		return
	end
	local st = SuperPromotions.config.storages
	local tName = target:getName():lower()

	-- 1) Abate do boss da Arena da Ascensao
	if SuperPromotions.TRIAL_BOSS_NAMES[tName] then
		local tid = target:getId()
		local ownerInfo = SuperPromotions.activeSentinels[tid]
		SuperPromotions.activeSentinels[tid] = nil

		local slotIdx = ownerInfo and ownerInfo.slotIdx or getArenaSlotFromPos(target:getPosition())
		local recipient = player
		if ownerInfo and ownerInfo.ownerGuid then
			recipient = nil
			for _, online in ipairs(Game.getPlayers()) do
				if online:getGuid() == ownerInfo.ownerGuid then
					recipient = online
					break
				end
			end
		end

		if slotIdx and SuperPromotions.activeArenas[slotIdx] then
			SuperPromotions.activeArenas[slotIdx].bossId = nil
		end

		if recipient and recipient:getStorageValue(st.stage) >= 1 and recipient:getStorageValue(st.sentinelKilled) ~= 1 then
			recipient:setStorageValue(st.sentinelKilled, 1)
			recipient:setStorageValue(st.stage, 2)
			recipient:setStorageValue(st.inArena, -1)
			recipient:setStorageValue(st.trialFailed, -1)
			local crystal = SuperPromotions.findQuestItem(recipient, SuperPromotions.config.crystalItemId, SuperPromotions.config.crystalActionId)
			if crystal then
				crystal:remove(1)
			end
			if recipient:getStorageValue(st.kills) < SuperPromotions.config.requiredKills then
				recipient:setStorageValue(st.kills, SuperPromotions.config.requiredKills)
			end
			SuperPromotions.giveAscensionSeal(recipient)
			if recipient.addAchievement then
				recipient:addAchievement("Ascension Challenger")
			end
			recipient:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
			recipient:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Super Promoção] Vitória! Você conquistou o Selo da Ascensão e será teleportado de volta em 2 segundos!")
			addEvent(teleportPlayerAfterVictory, 2500, recipient:getId(), slotIdx)
		elseif slotIdx then
			releaseArenaSlot(slotIdx)
		end
		return
	end

	-- 2) Contagem da Prova dos Ecos (20 criaturas)
	if player:getStorageValue(st.stage) == 1 and SuperPromotions.TRIAL_MONSTERS[tName] then
		local kills = math.max(0, player:getStorageValue(st.kills))
		if kills < SuperPromotions.config.requiredKills then
			kills = kills + 1
			player:setStorageValue(st.kills, kills)
			if kills >= SuperPromotions.config.requiredKills then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Prova dos Ecos] 20/20 concluído! Volte a Archon Aurelius no terraço sul de Thais (32342, 32269, 6) para receber o Cristal da Provação (ou use-o se já o possuir).")
				player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
			else
				player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, string.format("[Prova dos Ecos] Progresso: %d/%d criaturas primordiais abatidas.", kills, SuperPromotions.config.requiredKills))
			end
		end
	end
	if SuperPromotions.onTier2Kill and SuperPromotions.onTier2Kill(player, target) then
		return
	end
	if SuperPromotions.onTier3Kill and SuperPromotions.onTier3Kill(player, target) then
		return
	end
	if SuperPromotions.handleAffinityKill then
		SuperPromotions.handleAffinityKill(player, target)
	end
end

SuperPromotions.clientHasUi = SuperPromotions.clientHasUi or {}

function SuperPromotions.sendSelectionUiPacket(player)
	if not player or not player:isPlayer() or not player.sendExtendedOpcode then
		return false
	end
	local vocId = player:getVocation():getId()
	local branches = SuperPromotions.BRANCHES[vocId]
	if not branches then
		return false
	end
	local bStr = {}
	for i = 1, #branches do
		bStr[#bStr + 1] = tostring(branches[i])
	end
	local payload = string.format(
		'{"action":"open_selection","vocId":%d,"branches":[%s]}',
		vocId, table.concat(bStr, ",")
	)
	return player:sendExtendedOpcode(SuperPromotions.config.opcode, payload)
end

function SuperPromotions.onUseSeal(player, item)
	if not player or not item or item:getActionId() ~= SuperPromotions.config.sealActionId then
		return false
	end
	if not SuperPromotions.isQuestItemOwnedBy(player, item) then
		player:sendCancelMessage("Este Selo da Ascensão está vinculado a outro personagem.")
		return true
	end
	local st = SuperPromotions.config.storages
	if SuperPromotions.isSuperPromoted(player) or player:getStorageValue(st.stage) == 3 then
		player:sendCancelMessage("Você já concluiu sua Ascensão definitiva.")
		return true
	end
	local pos = player:getPosition()
	local npcPos = SuperPromotions.config.npcPos
	if not pos or pos.z ~= npcPos.z or pos:getDistance(npcPos) > 6 then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, "Leve o Selo da Ascensão até Archon Aurelius no terraço sul de Thais (32342, 32269, 6) e fale {choose} (ou use o selo perto dele) para escolher sua Super Classe.")
		return true
	end
	SuperPromotions.openSelectionModal(player)
	return true
end

function SuperPromotions.openSelectionModal(player)
	if not player then
		return false
	end
	local vocId = player:getVocation():getId()
	local branches = SuperPromotions.BRANCHES[vocId]
	if not branches then
		player:sendCancelMessage("Sua vocação atual não possui ramificações de Super Promoção.")
		return false
	end

	if player:isUsingOtClient() and SuperPromotions.clientHasUi[player:getId()] then
		if SuperPromotions.sendSelectionUiPacket(player) then
			return true
		end
	end

	local title = "Super Promoção - Escolha seu Caminho"
	local body = table.concat({
		"Você provou seu valor no Limiar da Ascensão!",
		string.format("Selecione uma das %d evoluções exclusivas da sua linhagem:", #branches),
		"",
		"ATENÇÃO: A decisão é PERMANENTE e IRREVERSÍVEL!"
	}, "\n")

	local window = ModalWindow(SuperPromotions.config.modalSelectId, title, body)
	for i = 1, #branches do
		local c = SuperPromotions.CLASSES[branches[i]]
		window:addChoice(c.id, string.format("%s [%s] - %s", c.name, c.archetype, c.shortDesc))
	end
	window:addButton(SuperPromotions.config.buttons.select, "Avançar")
	window:setDefaultEnterButton(SuperPromotions.config.buttons.select)
	window:addButton(SuperPromotions.config.buttons.cancel, "Cancelar")
	window:setDefaultEscapeButton(SuperPromotions.config.buttons.cancel)
	window:sendToPlayer(player)
	return true
end

function SuperPromotions.openConfirmModal(player, chosenVocId)
	local c = SuperPromotions.CLASSES[chosenVocId]
	if not c then
		return false
	end
	player:setStorageValue(SuperPromotions.config.storages.pendingChoice, chosenVocId)

	local body = table.concat({
		"Você está prestes a jurar fidelidade eterna ao caminho:",
		"",
		">> " .. c.name .. " (" .. c.archetype .. ")",
		c.shortDesc,
		"",
		"Novas Spells Exclusivas:",
		"- " .. c.spells[1],
		"- " .. c.spells[2],
		"",
		"Maestria de Ascensão: extrai Poderes Ocultos adormecidos em relíquias compatíveis.",
		"",
		"AVISO: Esta escolha é DEFINITIVA e não pode ser desfeita.",
		"Deseja selar sua Super Promoção agora?"
	}, "\n")

	local window = ModalWindow(SuperPromotions.config.modalConfirmId, "Confirmação Irreversível", body)
	window:addButton(SuperPromotions.config.buttons.confirm, "Confirmar")
	window:setDefaultEnterButton(SuperPromotions.config.buttons.confirm)
	window:addButton(SuperPromotions.config.buttons.back, "Voltar")
	window:setDefaultEscapeButton(SuperPromotions.config.buttons.back)
	window:sendToPlayer(player)
	return true
end

SuperPromotions.discoveryCache = SuperPromotions.discoveryCache or {}
SuperPromotions.discoveryCacheState = SuperPromotions.discoveryCacheState or {}

function SuperPromotions.ensureAccountDiscoveriesLoaded(accountId)
	accountId = tonumber(accountId) or 0
	if accountId <= 0 then
		return nil
	end
	local cache = SuperPromotions.discoveryCache[accountId]
	if not cache then
		cache = {}
		SuperPromotions.discoveryCache[accountId] = cache
	end
	local state = SuperPromotions.discoveryCacheState[accountId]
	if state == "loading" or state == "ready" then
		return cache
	end
	SuperPromotions.discoveryCacheState[accountId] = "loading"
	if db and db.asyncStoreQuery then
		local q = string.format(
			"SELECT `item_id`, `vocation_id`, `tier` FROM `super_promo_discoveries` WHERE `account_id` = %d;",
			accountId
		)
		db.asyncStoreQuery(q, function(resId)
			if SuperPromotions.discoveryCacheState[accountId] == nil then
				if resId and resId ~= false then
					result.free(resId)
				end
				return
			end
			local targetCache = SuperPromotions.discoveryCache[accountId]
			if not targetCache then
				targetCache = {}
				SuperPromotions.discoveryCache[accountId] = targetCache
			end
			if resId and resId ~= false then
				repeat
					local iid = result.getNumber(resId, "item_id")
					local vid = result.getNumber(resId, "vocation_id")
					local dtier = result.getNumber(resId, "tier")
					if not dtier or dtier <= 0 then
						dtier = 1
					end
					if iid and vid and iid > 0 and vid > 0 then
						targetCache[iid .. ":" .. vid .. ":" .. dtier] = true
					end
				until not result.next(resId)
				result.free(resId)
			end
			SuperPromotions.discoveryCacheState[accountId] = "ready"
		end)
	else
		SuperPromotions.discoveryCacheState[accountId] = "ready"
	end
	return cache
end

function SuperPromotions.recordAffinityDiscovery(player, canonicalItemId, vocId, tier, powerName)
	if not player or not player:isPlayer() then
		return false
	end
	if type(tier) == "string" then
		powerName = tier
		tier = SuperPromotions.getItemTier(canonicalItemId)
	end
	local accId = player.getAccountId and player:getAccountId() or 0
	if not accId or accId <= 0 then
		return false
	end
	canonicalItemId = tonumber(canonicalItemId) or 0
	vocId = tonumber(vocId) or 0
	tier = tonumber(tier) or 1
	if tier < 1 or tier > 3 then
		tier = 1
	end
	if canonicalItemId <= 0 or vocId <= 0 then
		return false
	end
	local wasReady = (SuperPromotions.discoveryCacheState[accId] == "ready")
	local cache = SuperPromotions.ensureAccountDiscoveriesLoaded(accId)
	if not cache then
		return false
	end
	local key = canonicalItemId .. ":" .. vocId .. ":" .. tier
	if cache[key] then
		return false
	end
	cache[key] = true
	if db and db.asyncQuery then
		db.asyncQuery(string.format(
			"INSERT IGNORE INTO `super_promo_discoveries` (`account_id`, `item_id`, `vocation_id`, `tier`, `discovered_at`) VALUES (%d, %d, %d, %d, %d);",
			accId, canonicalItemId, vocId, tier, os.time()
		))
	end
	if wasReady then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, string.format(
			"[Codex da Ascensão] Poder oculto '%s' (Tier %d) extraído e registrado no Codex da sua conta!",
			tostring(powerName or "Desconhecido"), tier
		))
	end
	return true
end


SuperPromotions.OUTFIT_REWARDS = {
	[11] = { outfitName = "Inferno Sorcerer",    storage = 55001, male = 1229, female = 1230, colors = { lookHead = 114, lookBody = 94,  lookLegs = 78,  lookFeet = 77  } },
	[12] = { outfitName = "Void Sorcerer",       storage = 55002, male = 1231, female = 1232, colors = { lookHead = 90,  lookBody = 114, lookLegs = 89,  lookFeet = 88  } },
	[13] = { outfitName = "Terra Druid",         storage = 55003, male = 1233, female = 1234, colors = { lookHead = 19,  lookBody = 63,  lookLegs = 82,  lookFeet = 101 } },
	[14] = { outfitName = "Frost Druid",         storage = 55004, male = 1235, female = 1236, colors = { lookHead = 0,   lookBody = 86,  lookLegs = 85,  lookFeet = 19  } },
	[15] = { outfitName = "Holy Paladin",        storage = 55005, male = 1237, female = 1238, colors = { lookHead = 79,  lookBody = 0,   lookLegs = 79,  lookFeet = 78  } },
	[16] = { outfitName = "Iron Paladin",        storage = 55006, male = 1239, female = 1240, colors = { lookHead = 19,  lookBody = 78,  lookLegs = 0,   lookFeet = 77  } },
	[17] = { outfitName = "Blood Knight",        storage = 55007, male = 1241, female = 1242, colors = { lookHead = 132, lookBody = 113, lookLegs = 94,  lookFeet = 114 } },
	[18] = { outfitName = "Templar Knight",      storage = 55008, male = 1243, female = 1244, colors = { lookHead = 78,  lookBody = 0,   lookLegs = 76,  lookFeet = 77  } },
	[19] = { outfitName = "Tempest Sorcerer",    storage = 55009, male = 1245, female = 1246, colors = { lookHead = 85,  lookBody = 88,  lookLegs = 86,  lookFeet = 79  } },
	[22] = { outfitName = "Storm Monk",          storage = 55010, male = 1249, female = 1250, colors = { lookHead = 85,  lookBody = 88,  lookLegs = 86,  lookFeet = 79  } },
	[23] = { outfitName = "Jade Monk",           storage = 55011, male = 1251, female = 1252, colors = { lookHead = 19,  lookBody = 63,  lookLegs = 82,  lookFeet = 101 } },
}

function SuperPromotions.grantSuperOutfit(player, vocId, equipNow)
	if not player or not player:isPlayer() then
		return false
	end
	local cfg = SuperPromotions.OUTFIT_REWARDS[vocId]
	if not cfg then
		return false
	end
	local already = player:hasOutfit(cfg.male, 3) and player:hasOutfit(cfg.female, 3)
	if not already then
		player:addOutfit(cfg.male)
		player:addOutfitAddon(cfg.male, 3)
		if cfg.female ~= cfg.male then
			player:addOutfit(cfg.female)
			player:addOutfitAddon(cfg.female, 3)
		end
		player:setStorageValue(cfg.storage, 1)
		if equipNow then
			local lt = (player:getSex() == PLAYERSEX_FEMALE) and cfg.female or cfg.male
			local outfit = player:getOutfit()
			outfit.lookType = lt
			outfit.lookTypeEx = 0
			outfit.lookAddons = 3
			outfit.lookHead = cfg.colors.lookHead
			outfit.lookBody = cfg.colors.lookBody
			outfit.lookLegs = cfg.colors.lookLegs
			outfit.lookFeet = cfg.colors.lookFeet
			player:setOutfit(outfit)
		end
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Ascensão] Você desbloqueou a outfit exclusiva %s (Completa com Addons 1 e 2)!", cfg.outfitName))
	end
	return true
end

function SuperPromotions.completeAscension(player, chosenVocId)
	if not player then
		return false
	end
	local st = SuperPromotions.config.storages
	local currentVocId = player:getVocation():getId()
	local branches = SuperPromotions.BRANCHES[currentVocId]
	if not branches or not isInArray(branches, chosenVocId) then
		player:sendCancelMessage("Escolha inválida para sua vocação atual.")
		return false
	end
	if player:getLevel() < SuperPromotions.config.requiredLevel then
		player:sendCancelMessage("É necessário Nível " .. SuperPromotions.config.requiredLevel .. "+.")
		return false
	end

	local seal = SuperPromotions.findQuestItem(player, SuperPromotions.config.sealItemId, SuperPromotions.config.sealActionId)
	if not seal then
		player:sendCancelMessage("Você precisa estar portando o Selo da Ascensão na mochila.")
		return false
	end

	local newVoc = Vocation(chosenVocId)
	if not newVoc then
		return false
	end

	seal:remove(1)
	local strayCrystal = SuperPromotions.findQuestItem(player, SuperPromotions.config.crystalItemId, SuperPromotions.config.crystalActionId)
	if strayCrystal then
		strayCrystal:remove(strayCrystal:getCount())
	end
	player:setVocation(newVoc)
	player:setStorageValue(st.stage, 3)
	player:setStorageValue(st.chosenVoc, chosenVocId)
	player:setStorageValue(st.pendingChoice, -1)

	local pos = player:getPosition()
	pos:sendMagicEffect(CONST_ME_HOLYAREA)
	pos:sendMagicEffect(CONST_ME_FIREWORK_YELLOW)

	local classInfo = SuperPromotions.CLASSES[chosenVocId]
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
		string.format("ASCENSÃO CONCLUÍDA! Você agora é um %s (%s)! Suas magias exclusivas e sua maestria para extrair Poderes Ocultos adormecidos em relíquias compatíveis foram despertadas.",
			classInfo.name, classInfo.archetype))
	Game.broadcastMessage(string.format("[Super Promoção] %s alcançou o ápice de sua linhagem e ascendeu para %s!", player:getName(), classInfo.name), MESSAGE_EVENT_ADVANCE)

	if player.addAchievement then
		player:addAchievement("Ascension Challenger")
		player:addAchievement("Ascended Sovereign")
	end
	SuperPromotions.ensureAccountDiscoveriesLoaded(player:getAccountId())
	SuperPromotions.grantSuperOutfit(player, chosenVocId, true)
	if SuperPromotions.syncAffinity then
		SuperPromotions.syncAffinity(player)
	end
	if SuperPromotions.syncClientVocation then
		SuperPromotions.syncClientVocation(player)
	end
	player:save()
	return true
end

function SuperPromotions.onModalWindow(player, modalWindowId, buttonId, choiceId)
	if modalWindowId == SuperPromotions.config.modalSelectId then
		if buttonId == SuperPromotions.config.buttons.select and choiceId and SuperPromotions.CLASSES[choiceId] then
			SuperPromotions.openConfirmModal(player, choiceId)
		end
		return true
	elseif modalWindowId == SuperPromotions.config.modalConfirmId then
		if buttonId == SuperPromotions.config.buttons.confirm then
			local chosenVocId = player:getStorageValue(SuperPromotions.config.storages.pendingChoice)
			SuperPromotions.completeAscension(player, chosenVocId)
		elseif buttonId == SuperPromotions.config.buttons.back then
			SuperPromotions.openSelectionModal(player)
		end
		return true
	end
	return false
end

local function jsonEscape(str)
	return tostring(str or ""):gsub("\\", "\\\\"):gsub('"', '\\"')
end

function SuperPromotions.syncClientVocation(player)
	if not player or not player:isPlayer() or not player.sendExtendedOpcode then
		return false
	end
	if not player:isUsingOtClient() then
		return false
	end
	local voc = player:getVocation()
	local vocId = voc and voc:getId() or 0
	local classInfo = getEffectiveClassInfo(player, vocId)
	local payload = string.format(
		'{"action":"sync","vocationId":%d,"superId":%d,"name":"%s"}',
		vocId,
		classInfo and vocId or 0,
		jsonEscape(classInfo and classInfo.name or (voc and voc:getName() or ""))
	)
	return player:sendExtendedOpcode(SuperPromotions.config.opcode, payload)
end

local function delayedClientSync(playerId)
	local player = Player(playerId)
	if player then
		SuperPromotions.syncClientVocation(player)
	end
end

SuperPromotions.hudChunkSeq = SuperPromotions.hudChunkSeq or 0
local HUD_CHUNK_SIZE = 3800

local function hudJsonEscape(str)
	str = tostring(str or "")
	local out = {}
	for i = 1, #str do
		local b = str:byte(i)
		if b == 92 then
			out[#out + 1] = "\\\\"
		elseif b == 34 then
			out[#out + 1] = '\\"'
		elseif b == 10 then
			out[#out + 1] = "\\n"
		elseif b == 13 then
			out[#out + 1] = "\\r"
		elseif b == 9 then
			out[#out + 1] = "\\t"
		elseif b < 32 then
			-- ignorar caracteres de controle
		elseif b >= 128 then
			out[#out + 1] = string.format("\\u%04x", b)
		else
			out[#out + 1] = string.char(b)
		end
	end
	return '"' .. table.concat(out) .. '"'
end

local function hudJsonEncode(val)
	local t = type(val)
	if t == "nil" then
		return "null"
	elseif t == "boolean" then
		return val and "true" or "false"
	elseif t == "number" then
		if val ~= val or val == math.huge or val == -math.huge then
			return "0"
		end
		return tostring(math.floor(val) == val and math.floor(val) or val)
	elseif t == "string" then
		return hudJsonEscape(val)
	elseif t == "table" then
		local isArray = true
		local maxIdx = 0
		for k, _ in pairs(val) do
			if type(k) ~= "number" or k < 1 or math.floor(k) ~= k then
				isArray = false
				break
			end
			if k > maxIdx then
				maxIdx = k
			end
		end
		if isArray and maxIdx > 0 then
			local parts = {}
			for i = 1, maxIdx do
				parts[i] = hudJsonEncode(val[i])
			end
			return "[" .. table.concat(parts, ",") .. "]"
		else
			local parts = {}
			for k, v in pairs(val) do
				if v ~= nil then
					parts[#parts + 1] = hudJsonEscape(tostring(k)) .. ":" .. hudJsonEncode(v)
				end
			end
			return "{" .. table.concat(parts, ",") .. "}"
		end
	end
	return "null"
end

local function sendHudOpcode(player, tbl)
	if not player or not player:isPlayer() or not player.sendExtendedOpcode then
		return false
	end
	if not player:isUsingOtClient() then
		return false
	end
	local payload = hudJsonEncode(tbl)
	local opcode = SuperPromotions.config.affinityHudOpcode
	if #payload <= HUD_CHUNK_SIZE then
		return player:sendExtendedOpcode(opcode, payload)
	end
	SuperPromotions.hudChunkSeq = (SuperPromotions.hudChunkSeq % 1000000) + 1
	local seq = SuperPromotions.hudChunkSeq
	local total = math.ceil(#payload / HUD_CHUNK_SIZE)
	for idx = 1, total do
		local s = (idx - 1) * HUD_CHUNK_SIZE + 1
		local e = math.min(idx * HUD_CHUNK_SIZE, #payload)
		local frame = string.format("C|%d|%d|%d|%s", seq, idx, total, payload:sub(s, e))
		if not player:sendExtendedOpcode(opcode, frame) then
			return false
		end
	end
	return true
end

function SuperPromotions.sendAffinityHudReset(player)
	if not player or not player:isPlayer() then
		return false
	end
	local pid = player:getId()
	SuperPromotions.hudSentCatalogVoc[pid] = nil
	clearPendingHudQueue(SuperPromotions.combatState[pid])
	if not player:isUsingOtClient() then
		return false
	end
	return sendHudOpcode(player, { t = "s", super = false })
end

function SuperPromotions.sendAffinityHudClear(player)
	if not player or not SuperPromotions.isSuperPromoted(player) then
		return false
	end
	clearPendingHudQueue(SuperPromotions.combatState[player:getId()])
	return sendHudOpcode(player, { t = "clear" })
end

local HUD_FLUSH_INTERVAL_MS = 160

local function clearPendingHudQueue(st)
	if not st then
		return
	end
	st.hudPending = {}
	st.hudPendingOrder = {}
	st.hudFlushScheduled = false
	st.hudFlushToken = (st.hudFlushToken or 0) + 1
	st.lastHudEmit = {}
end

local function flushAffinityHudPending(playerId, expectedToken)
	local player = Player(playerId)
	local st = SuperPromotions.combatState[playerId]
	if not player or player:isRemoved() or not st or st.hudFlushToken ~= expectedToken then
		return
	end
	st.hudFlushScheduled = false
	if not SuperPromotions.isSuperPromoted(player) or not player:isUsingOtClient() then
		st.hudPending = {}
		st.hudPendingOrder = {}
		return
	end
	local order = st.hudPendingOrder
	local pending = st.hudPending
	st.hudPending = {}
	st.hudPendingOrder = {}
	if not order or #order == 0 then
		return
	end
	local evts = {}
	for i = 1, #order do
		local evt = pending[order[i]]
		if evt then
			evts[#evts + 1] = evt
		end
	end
	if #evts == 0 then
		return
	end
	if #evts == 1 then
		sendHudOpcode(player, evts[1])
		return
	end
	if st.hudBatchCapable then
		sendHudOpcode(player, { t = "batch", evts = evts })
		return
	end
	for i = 1, #evts do
		sendHudOpcode(player, evts[i])
	end
end

local function queueAffinityHudEvent(player, payload)
	if not player or not SuperPromotions.isSuperPromoted(player) or not player:isUsingOtClient() then
		return false
	end
	local key = payload.k and tostring(payload.k) or ""
	if key == "" then
		return sendHudOpcode(player, payload)
	end
	local pid = player:getId()
	local st = SuperPromotions.combatState[pid]
	if not st then
		return sendHudOpcode(player, payload)
	end
	local nowMs = os.mtime()
	local sig
	if payload.t == "u" then
		sig = "u|" .. tostring(payload.val or "") .. "|" .. tostring(payload.info or "") .. "|" .. tostring(math.floor((tonumber(payload.rem) or 0) / 500))
	else
		local isClear = (tonumber(payload.dur) or 0) <= 0 and (payload.rem == nil or (tonumber(payload.rem) or 0) <= 0)
		sig = isClear and "clear" or ("b|" .. tostring(payload.info or "") .. "|" .. tostring(payload.stacks or 0) .. "|" .. tostring(payload.val or "") .. "|" .. tostring(payload.dur or 0))
	end
	local prevEmit = st.lastHudEmit and st.lastHudEmit[key]
	if prevEmit and prevEmit.sig == sig and sig ~= "clear" and (nowMs - prevEmit.atMs) < 250 then
		return true
	end
	st.lastHudEmit = st.lastHudEmit or {}
	st.lastHudEmit[key] = { sig = sig, atMs = nowMs }

	st.hudPending = st.hudPending or {}
	st.hudPendingOrder = st.hudPendingOrder or {}
	local existing = st.hudPending[key]
	if not existing then
		st.hudPendingOrder[#st.hudPendingOrder + 1] = key
		st.hudPending[key] = payload
	elseif existing.t == "b" and payload.t == "u" then
		if payload.val ~= nil then existing.val = payload.val end
		if payload.info ~= nil then existing.info = payload.info end
		if payload.rem ~= nil then existing.rem = payload.rem end
	else
		st.hudPending[key] = payload
	end

	if not st.hudFlushScheduled then
		st.hudFlushScheduled = true
		st.hudFlushToken = (st.hudFlushToken or 0) + 1
		addEvent(flushAffinityHudPending, HUD_FLUSH_INTERVAL_MS, pid, st.hudFlushToken)
	end
	return true
end

local function sendAffinityHudBuff(player, evt)
	if not player or not SuperPromotions.isSuperPromoted(player) or type(evt) ~= "table" then
		return false
	end
	local payload = {
		t = "b",
		k = evt.k,
		name = evt.name,
		info = evt.info or "",
		dur = math.max(0, math.floor(tonumber(evt.dur) or 0)),
		cat = evt.cat or "proc",
		tier = tonumber(evt.tier) or 1
	}
	if evt.rem ~= nil then payload.rem = math.max(0, math.floor(tonumber(evt.rem) or 0)) end
	if evt.stacks and evt.stacks > 0 then payload.stacks = evt.stacks end
	if evt.maxStacks and evt.maxStacks > 0 then payload.maxStacks = evt.maxStacks end
	if evt.val ~= nil then payload.val = math.max(0, math.floor(tonumber(evt.val) or 0)) end
	return queueAffinityHudEvent(player, payload)
end

local function sendAffinityHudUpdate(player, evt)
	if not player or not SuperPromotions.isSuperPromoted(player) or type(evt) ~= "table" then
		return false
	end
	local payload = {
		t = "u",
		k = evt.k,
		val = evt.val,
		info = evt.info,
		rem = evt.rem
	}
	return queueAffinityHudEvent(player, payload)
end

local function parseOpcodeBuffer(buffer)
	local out = {}
	if type(buffer) ~= "string" or #buffer == 0 then
		return out
	end
	if json and type(json.decode) == "function" then
		local ok, decoded = pcall(json.decode, buffer)
		if ok and type(decoded) == "table" then
			return decoded
		end
	end
	for k, v in buffer:gmatch('"([%w_]+)"%s*:%s*"([^"]*)"') do
		out[k] = v
	end
	for k, v in buffer:gmatch('"([%w_]+)"%s*:%s*(%-?%d+)') do
		out[k] = tonumber(v)
	end
	for k, v in buffer:gmatch('"([%w_]+)"%s*:%s*(true|false)') do
		out[k] = (v == "true")
	end
	-- Fallback match for Lua gmatch without alternation
	if buffer:find('"hasUi"%s*:%s*true') then
		out.hasUi = true
	end
	return out
end

function SuperPromotions.onExtendedOpcode(player, opcode, buffer)
	if not player or opcode ~= SuperPromotions.config.opcode then
		return true
	end
	local req = parseOpcodeBuffer(buffer)
	if req.hasUi == true then
		SuperPromotions.clientHasUi[player:getId()] = true
	end

	if req.action == "fallback_modal" then
		SuperPromotions.clientHasUi[player:getId()] = nil
		if player:getStorageValue(SuperPromotions.config.storages.sentinelKilled) == 1 or player:getStorageValue(SuperPromotions.config.storages.stage) == 2 then
			SuperPromotions.openSelectionModal(player)
		end
		return true
	elseif req.action == "choose" then
		local chosenVocId = tonumber(req.vocId)
		local pos = player:getPosition()
		local npcPos = SuperPromotions.config.npcPos
		if not pos or pos.z ~= npcPos.z or pos:getDistance(npcPos) > 6 then
			player:sendCancelMessage("Aproxime-se de Archon Aurelius em Thais para concluir sua Ascensão.")
			return true
		end
		if chosenVocId then
			SuperPromotions.completeAscension(player, chosenVocId)
		end
		return true
	end

	SuperPromotions.syncClientVocation(player)
	return true
end

function SuperPromotions.onLogin(player)
	if not player or not player:isPlayer() then
		return
	end
	local st = SuperPromotions.config.storages
	local inArena = player:getStorageValue(st.inArena) == 1
	local insideRegion = isPositionInArenaRegion(player:getPosition())
	local killed = player:getStorageValue(st.sentinelKilled) == 1
	local isStaff = SuperPromotions.isArenaStaff(player)

	if inArena or (insideRegion and not killed) then
		-- Desconexao/reconexao durante o duelo conta como derrota (Staff nunca e kickada)
		releaseArenasOwnedBy(player:getGuid())
		player:setStorageValue(st.inArena, -1)
		player:setStorageValue(st.arenaSlot, -1)
		player:setStorageValue(st.trialFailed, -1)
		clearSavedReturnPos(player)
		if not isStaff then
			local tPos = getSafeTemplePos(player)
			player:teleportTo(tPos)
			tPos:sendMagicEffect(CONST_ME_POFF)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Prova da Ascensão] Você desconectou durante a luta na arena (considerado derrota). Retorne a Archon Aurelius em Thais (32342, 32269, 6) e peça um novo {crystal} para tentar novamente.")
		end
	elseif insideRegion and killed then
		-- Saiu antes do teleporte automatico de vitoria
		releaseArenasOwnedBy(player:getGuid())
		local dest = getSavedReturnPos(player)
		clearSavedReturnPos(player)
		player:setStorageValue(st.inArena, -1)
		player:setStorageValue(st.arenaSlot, -1)
		if not isStaff then
			player:teleportTo(dest)
			dest:sendMagicEffect(CONST_ME_TELEPORT)
		end
	elseif player:getStorageValue(st.trialFailed) == 1 then
		player:setStorageValue(st.trialFailed, -1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Prova da Ascensão] Você foi derrotado na arena e retornou ao templo. Fale com Archon Aurelius em Thais (32342, 32269, 6) e peça um novo {crystal} para tentar novamente.")
	end

	-- Sincronizacao do Quest Log & Achievements (inclui progresso retroativo; exceto The Others)
	local curStage = player:getStorageValue(st.stage)
	if isActualSuperClass(player) then
		if curStage < 3 then
			player:setStorageValue(st.stage, 3)
			curStage = 3
		end
		if player:getStorageValue(st.kills) < SuperPromotions.config.requiredKills then
			player:setStorageValue(st.kills, SuperPromotions.config.requiredKills)
		end
		if player:getStorageValue(st.sentinelKilled) ~= 1 then
			player:setStorageValue(st.sentinelKilled, 1)
			killed = true
		end
		if player:getStorageValue(st.chosenVoc) < 11 then
			player:setStorageValue(st.chosenVoc, player:getVocation():getId())
		end
	elseif curStage >= 1 and player:getStorageValue(st.sentinelKilled) < 0 then
		player:setStorageValue(st.sentinelKilled, (curStage >= 2) and 1 or 0)
	end

	if player.addAchievement then
		if killed or curStage >= 2 or isActualSuperClass(player) then
			player:addAchievement("Ascension Challenger")
		end
		if isActualSuperClass(player) or curStage >= 3 then
			player:addAchievement("Ascended Sovereign")
		end
	end

	if isActualSuperClass(player) then
		SuperPromotions.ensureAccountDiscoveriesLoaded(player:getAccountId())
		SuperPromotions.grantSuperOutfit(player, player:getVocation():getId(), false)
	end
	if SuperPromotions.onTier2Login then
		SuperPromotions.onTier2Login(player)
	end
	if SuperPromotions.onTier3Login then
		SuperPromotions.onTier3Login(player)
	end
	if SuperPromotions.sanitizePlayerQuestItems then
		SuperPromotions.sanitizePlayerQuestItems(player)
	end
	if SuperPromotions.syncAffinity then
		SuperPromotions.syncAffinity(player, false, true)
	end
	if player and player:isUsingOtClient() then
		SuperPromotions.syncClientVocation(player)
		addEvent(delayedClientSync, 400, player:getId())
		if SuperPromotions.isSuperPromoted(player) then
			addEvent(function(pid)
				local p = Player(pid)
				if p and SuperPromotions.isSuperPromoted(p) then
					SuperPromotions.syncAffinity(p, true)
				end
			end, 450, player:getId())
		end
	end
end

function SuperPromotions.ensureDiscoveryTable()
	if not db or not db.query then
		return
	end
	db.query([[
		CREATE TABLE IF NOT EXISTS `super_promo_discoveries` (
			`account_id` INT(11) NOT NULL,
			`item_id` INT(11) UNSIGNED NOT NULL,
			`vocation_id` TINYINT(3) UNSIGNED NOT NULL,
			`tier` TINYINT(3) UNSIGNED NOT NULL DEFAULT 1,
			`discovered_at` INT(11) UNSIGNED NOT NULL,
			PRIMARY KEY (`account_id`, `item_id`, `vocation_id`, `tier`),
			KEY `idx_spd_acc_voc` (`account_id`, `vocation_id`, `tier`),
			CONSTRAINT `fk_spd_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
	]])
	if db.storeQuery then
		local colRes = db.storeQuery("SHOW COLUMNS FROM `super_promo_discoveries` LIKE 'tier';")
		if not colRes then
			db.query("ALTER TABLE `super_promo_discoveries` ADD COLUMN `tier` TINYINT(3) UNSIGNED NOT NULL DEFAULT 1 AFTER `vocation_id`;")
			pcall(function()
				db.query("ALTER TABLE `super_promo_discoveries` DROP PRIMARY KEY, ADD PRIMARY KEY (`account_id`, `item_id`, `vocation_id`, `tier`);")
			end)
			local t2Ids, t3Ids = {}, {}
			local seenBase = {}
			for sid, entry in pairs(SuperPromotions.AFFINITY_ITEMS) do
				local canonical = SuperPromotions.resolveAffinityId(sid)
				if not seenBase[canonical] and type(entry) == "table" then
					seenBase[canonical] = true
					local tiers = SuperPromotions.getItemTiers(canonical, entry)
					local minTier = tiers[1] or 1
					if minTier == 2 then
						t2Ids[#t2Ids + 1] = tostring(canonical)
					elseif minTier == 3 then
						t3Ids[#t3Ids + 1] = tostring(canonical)
					end
				end
			end
			if #t2Ids > 0 then
				db.query("UPDATE `super_promo_discoveries` SET `tier` = 2 WHERE `tier` = 1 AND `item_id` IN (" .. table.concat(t2Ids, ",") .. ");")
			end
			if #t3Ids > 0 then
				db.query("UPDATE `super_promo_discoveries` SET `tier` = 3 WHERE `tier` = 1 AND `item_id` IN (" .. table.concat(t3Ids, ",") .. ");")
			end
		else
			result.free(colRes)
		end
	end
end

local TOWER_NPCS = {
	{ xmlName = "Guardiao de Marmore", displayName = "Guardião de Mármore", pos = Position(32341, 32267, 7) },
	{ xmlName = "Cronista Lyra", displayName = "Cronista Lyra", pos = Position(32346, 32265, 3) },
	{ xmlName = "Centelha Astral", displayName = "Centelha Astral", pos = Position(32346, 32265, 0) },
}

local function ensureTowerNpc(xmlName, displayName, pos)
	local existing = false
	local specs = Game.getSpectators(pos, false, false, 3, 3, 3, 3)
	if specs then
		for i = 1, #specs do
			local c = specs[i]
			if c:isNpc() and (c:getName() == displayName or c:getName() == xmlName) then
				existing = true
				break
			end
		end
	end
	if not existing then
		local npc = Game.createNpc(xmlName, pos, false, true)
		if npc then
			npc:setMasterPos(pos)
			print("[SuperPromotions] NPC " .. displayName .. " posicionado em Thais (" .. pos.x .. ", " .. pos.y .. ", " .. pos.z .. ").")
		else
			print("[SuperPromotions] AVISO: Falha ao criar NPC " .. displayName .. ".")
		end
	end
end

function SuperPromotions.onStartup()
	SuperPromotions.ensureDiscoveryTable()
	ensureTowerNpc(SuperPromotions.config.npcName, SuperPromotions.config.npcName, SuperPromotions.config.npcPos)
	for i = 1, #TOWER_NPCS do
		local entry = TOWER_NPCS[i]
		ensureTowerNpc(entry.xmlName, entry.displayName, entry.pos)
	end
end

function SuperPromotions.onGlobalTick()
	local now = os.time()
	for slotIdx, info in pairs(SuperPromotions.activeArenas) do
		if info.deadline and now >= info.deadline then
			handleArenaTimeout(slotIdx)
		else
			local origin = getArenaSlotOrigin(slotIdx)
			local maxR = SuperPromotions.ARENA_CONFIG.maxRadius
			local specs = Game.getSpectators(origin, false, true, maxR, maxR, maxR, maxR)
			if specs then
				for i = 1, #specs do
					local sp = specs[i]
					if sp and sp:isPlayer() and sp:getGuid() ~= info.ownerGuid and not SuperPromotions.isArenaStaff(sp) then
						local tPos = getSafeTemplePos(sp)
						sp:teleportTo(tPos)
						sp:sendCancelMessage("Esta instância da Arena da Ascensão pertence a outro jogador.")
					end
				end
			end
		end
	end
	if SuperPromotions.syncAllOnline then
		SuperPromotions.syncAllOnline()
	end
	if SuperPromotions.onTier2Tick then
		SuperPromotions.onTier2Tick()
	end
	if SuperPromotions.onTier3Tick then
		SuperPromotions.onTier3Tick()
	end
	if SuperPromotions.onAffinityTick then
		SuperPromotions.onAffinityTick()
	end
end
-- ============================================================================
-- FASE 3: PASSIVAS DE CLASSE & SISTEMA SECRETO DE AFINIDADE OCULTA DE ITENS
-- ============================================================================

SuperPromotions.AFFINITY_COND_ATTR = 900000
SuperPromotions.AFFINITY_COND_HASTE = 900001
SuperPromotions.AFFINITY_COND_REGEN = 900002
SuperPromotions.AFFINITY_COND_TEMP_HASTE = 900010
SuperPromotions.AFFINITY_COND_TEMP_ATTR = 900011

SuperPromotions.CAPS = {
	mlMax = 14,
	skillMax = 18,
	maxHpMax = 1500,
	maxManaMax = 1500,
	hpRegenMax = 120,
	manaRegenMax = 150,
	soulRegenMax = 3,
	reductionEquipMax = 24,
	reductionBuffMax = 18,
	reductionTotalMax = 40,
	lowHpDefMax = 14,
	boxDefMax = 10,
	manaShieldEffMax = 25,
	elemResMax = 12,
	dodgeMax = 12,
	reflectMax = 14,
	reflectTotalMax = 18,
	armorPenMax = 35,
	bagWeightMax = 40,
	potionAmpMax = 35,
	critChanceMax = 15,
	critDamageMax = 30,
	lifeLeechMax = 8,
	manaLeechMax = 8,
	siphonManaMax = 6,
	executeMax = 18,
	elementalMax = 22,
	healAmpMax = 22,
	holyProcMax = 10,
	speedMax = 60,
	dotAmpMax = 16,
	ccAmpMax = 15,
	highManaDmgMax = 14,
	lowHpOffMax = 16,
	sniperMax = 14,
	closeRangeMax = 12,
	berserkTakenMax = 12,
	barrierMaxPct = 15,
	barrierHardCap = 750
}

SuperPromotions.activeSignatures = SuperPromotions.activeSignatures or {}
SuperPromotions.pendingSync = SuperPromotions.pendingSync or {}
SuperPromotions.hudSentCatalogVoc = SuperPromotions.hudSentCatalogVoc or {}
local vocTierClientMapCache = {}
SuperPromotions.playerStats = SuperPromotions.playerStats or {}
SuperPromotions.combatState = SuperPromotions.combatState or {}
SuperPromotions.lastStandCds = SuperPromotions.lastStandCds or {}
SuperPromotions.reflectGuard = false
SuperPromotions.reflectDepth = 0
SuperPromotions.procGuard = false
SuperPromotions.procCooldowns = SuperPromotions.procCooldowns or {}
SuperPromotions.dodgeCooldowns = SuperPromotions.dodgeCooldowns or {}
SuperPromotions.activeMarks = SuperPromotions.activeMarks or {}

-- Passivas inatas permanentes de cada Super Classe
SuperPromotions.CLASS_PASSIVES = {
	[11] = { firePct = 9, critChance = 4, dotAmpPct = 10 },                         -- Inferno Sorcerer
	[12] = { deathPct = 9, siphonManaPct = 4, manaShieldEffPct = 12, lifeLeech = 2 },-- Void Sorcerer
	[13] = { healAmpPct = 14, earthPct = 6, dotAmpPct = 14 },                      -- Terra Druid
	[14] = { icePct = 9, speed = 10, ccAmpPct = 8, critChance = 3 },               -- Frost Druid
	[15] = { holyProcPct = 8, holyPct = 6, armorPenPct = 6 },                      -- Holy Paladin
	[16] = { reductionPct = 6, healAmpPct = 10, armorPenPct = 5 },                 -- Iron Paladin
	[17] = { executePct = 10, lifeLeech = 5, critDamage = 6 },                     -- Blood Knight
	[18] = { reductionPct = 10, reflectPct = 7 },                                   -- Templar Knight
	[19] = { energyPct = 8, critChance = 4, manaRegen = 25, highManaDmgPct = 5 },  -- Tempest Sorcerer
	[22] = { energyPct = 8, critChance = 4, critDamage = 6, speed = 15, fist = 2 },     -- Storm Monk
	[23] = { reductionPct = 7, earthPct = 8, healAmpPct = 12, reflectPct = 5, fist = 2 } -- Jade Monk
}

-- Tabela modular de Afinidade Oculta (itens equipaveis <= Lv300, 100% obtiveis in-game).
-- Cada poder respeita o tema da classe (elemento, estilo e papel); descricoes geradas a partir de stats/mechanics.
SuperPromotions.AFFINITY_ITEMS = {
	-- === WANDS & RODS ===
	[30692] = { -- Wand of Destruction (Multi-Tier: T1 + T2)
		tiers = {
		[1] = {
			[11] = {
				power = "Forja da Supernova",
				desc = "[Passivo] +2 ML, +5% Dano Fogo | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Fogo 3x3 (137 + 1.6x ML no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 4.5s)",
				stats = { ml = 2, firePct = 5 },
				mechanics = {
					{ kind = "charge", id = "i30692_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 137, scaleStat = "ml", scaleMult = 1.6, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
				}
			},
			[12] = {
				power = "Singularidade Destruidora",
				desc = "[Passivo] +2 ML, +5% Dano Death | [Ao acertar: 22% chance] Eco após 160ms de 44% do golpe em Death (máx. 504; 50% PvP; Recarga: 2.4s)",
				stats = { ml = 2, deathPct = 5 },
				mechanics = {
					{ kind = "echo_strike", id = "i30692_v12_echo", chance = 22, pctOfHit = 0.44, maxDmg = 504, delayMs = 160, icdMs = 2400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA, distEffect = CONST_ANI_DEATH }
				}
			},
			[19] = {
				power = "Cetro da Tormenta",
				desc = "[Passivo] +2 ML, +5% Dano Energia | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Energia 3x3 (140 + 1.6x ML no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 4.5s)",
				stats = { ml = 2, energyPct = 5 },
				mechanics = {
					{ kind = "charge", id = "i30692_v19_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 140, scaleStat = "ml", scaleMult = 1.6, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_VORTEX or CONST_ME_ENERGYAREA }
				}
			}
		},
		[2] = {
			[11] = {
				power = "Forja da Supernova Primordial",
				desc = "[Passivo] +3 ML, +6% Dano Fogo | [Ao acertar] +1 carga (4ª explode Fogo 3x3: 150 + 1.65x ML; Recarga: 4.3s)",
				stats = { ml = 3, firePct = 6 },
				mechanics = {
					{ kind = "charge", id = "i30692_t2_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4300, climaxType = "area_burst", baseDmg = 150, scaleStat = "ml", scaleMult = 1.65, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
				}
			},
			[12] = {
				power = "Singularidade Destruidora Primordial",
				desc = "[Passivo] +3 ML, +6% Dano Death | [Ao acertar: 22% chance] Eco após 150ms de 46% do golpe em Death (máx. 520; 50% PvP; Recarga: 2.3s)",
				stats = { ml = 3, deathPct = 6 },
				mechanics = {
					{ kind = "echo_strike", id = "i30692_t2_v12_echo", chance = 22, pctOfHit = 0.46, maxDmg = 520, delayMs = 150, icdMs = 2300, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA, distEffect = CONST_ANI_DEATH }
				}
			},
			[19] = {
				power = "Cetro da Tormenta Primordial",
				desc = "[Passivo] +3 ML, +6% Dano Energia | [Ao acertar] +1 carga (4ª explode Energia 3x3: 150 + 1.65x ML; Recarga: 4.3s)",
				stats = { ml = 3, energyPct = 6 },
				mechanics = {
					{ kind = "charge", id = "i30692_t2_v19_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4300, climaxType = "area_burst", baseDmg = 150, scaleStat = "ml", scaleMult = 1.65, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_VORTEX or CONST_ME_ENERGYAREA }
				}
			}
		}
		}
	},
	[18409] = { -- Wand of Everblazing
		[11] = {
			power = "Labareda Perpétua",
			desc = "[Passivo] +1 ML | [Ao acertar Fogo/Físico: 18% chance] Queimadura de 80/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Queimadura] Dano extra Fogo (27% do golpe + 58, máx. 452; 50% PvP; Recarga: 1.8s)",
			stats = { ml = 1, burnChance = 18, burnDmg = 80 },
			mechanics = {
				{ kind = "cond_exploit", id = "i18409_v11_exp", requires = "fire", pctOfHit = 0.27, baseBonus = 58, maxDmg = 452, icdMs = 1800, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_HITBYFIRE }
			}
		}
	},
	[18390] = { -- Wand of Defiance
		[11] = {
			power = "Chama Rebelde",
			desc = "[Passivo] +1 ML, +5% Dano Fogo | [Mana >=70%] +6% Dano | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 85/tick (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, firePct = 5, highManaDmgPct = 6, burnChance = 14, burnDmg = 85 }
		},
		[12] = {
			power = "Sombra Subversiva",
			desc = "[Passivo] +1 ML, +5% Dano Death | [Ao acertar Death/Físico: 10% chance] Maldição de 90/tick (50% PvP; Recarga: 1.6s) | [Ao atacar com Mana <=55%] Restaura +61 Mana (Recarga: 2.2s)",
			stats = { ml = 1, deathPct = 5, curseChance = 10, curseDmg = 90 },
			mechanics = {
				{ kind = "mana_refund", id = "i18390_v12_mrf", trigger = "attack", maxManaBelowPct = 55, refundMana = 61, icdMs = 2200, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Centelha Rebelde",
			desc = "[Passivo] +2 ML, +5% Dano Energia | [Ao acertar Energia/Físico: 15% chance] Arco em até 2 monstros (2 SQMs) por 90 Energia (Recarga: 1.6s)",
			stats = { ml = 2, energyPct = 5, chainShockChance = 15, chainShockDmg = 90 }
		}
	},
	[8910] = { -- Underworld Rod
		[13] = {
			power = "Raízes Necróticas",
			desc = "[Passivo] +1 ML, +6% Dano Terra | [Ao acertar Terra/Físico: 12% chance] Veneno de 75/s por 3s (50% PvP; Recarga: 1.6s) | [Ao abater monstro] +165 HP, +129 Mana (Recarga: 1.5s)",
			stats = { ml = 1, earthPct = 6, poisonChance = 12, poisonDmg = 75, killHealHp = 165, killHealMana = 129 }
		}
	},
	[30693] = { -- Rod of Destruction (Multi-Tier: T1 + T2)
		tiers = {
		[1] = {
			[13] = {
				power = "Erupção Telúrica",
				desc = "[Passivo] +2 ML, +3% Dano Terra | [Ao acertar Terra/Físico: 12% chance] Veneno de 75/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Veneno] Dano extra Terra (23% do golpe + 53, máx. 436; 65% em até 3 monstros 3x3; 50% PvP; Recarga: 1.8s)",
				stats = { ml = 2, earthPct = 3, poisonChance = 12, poisonDmg = 75 },
				mechanics = {
					{ kind = "cond_exploit", id = "i30693_v13_exp", requires = "poison", pctOfHit = 0.23, baseBonus = 53, splashRadius = 1, maxDmg = 436, icdMs = 1800, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_GREEN_RINGS }
				}
			},
			[14] = {
				power = "Zero Absoluto",
				desc = "[Passivo] +2 ML, +4% Dano Gelo | [Ao acertar Gelo/Físico: 18% chance] Slow de -32% por 2.6s (Recarga: 1.8s) | [Ao acertar alvo sob Slow] Dano extra Gelo (26% do golpe + 56, máx. 408; 50% PvP; Recarga: 1.8s)",
				stats = { ml = 2, icePct = 4, frostSlowChance = 18, frostSlowPct = 32 },
				mechanics = {
					{ kind = "cond_exploit", id = "i30693_v14_exp", requires = "slow", pctOfHit = 0.26, baseBonus = 56, maxDmg = 408, icdMs = 1800, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK }
				}
			}
		},
		[2] = {
			[13] = {
				power = "Erupção Telúrica Primordial",
				desc = "[Passivo] +3 ML, +4% Dano Terra | [14% chance] Veneno 90/s | [Alvo sob Veneno] Dano extra Terra (25% + 65, máx. 460; Recarga: 1.8s)",
				stats = { ml = 3, earthPct = 4, poisonChance = 14, poisonDmg = 90 },
				mechanics = {
					{ kind = "cond_exploit", id = "i30693_t2_v13_exp", requires = "poison", pctOfHit = 0.25, baseBonus = 65, splashRadius = 1, maxDmg = 460, icdMs = 1800, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_GREEN_RINGS }
				}
			},
			[14] = {
				power = "Zero Absoluto Primordial",
				desc = "[Passivo] +3 ML, +5% Dano Gelo | [20% chance] Slow -32% | [Alvo sob Slow] Dano extra Gelo (28% + 65, máx. 440; Recarga: 1.8s)",
				stats = { ml = 3, icePct = 5, frostSlowChance = 20, frostSlowPct = 32 },
				mechanics = {
					{ kind = "cond_exploit", id = "i30693_t2_v14_exp", requires = "slow", pctOfHit = 0.28, baseBonus = 65, maxDmg = 440, icdMs = 1800, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK }
				}
			}
		}
		}
	},
	[18411] = { -- Muck Rod
		[13] = {
			power = "Lodo Restaurador",
			desc = "[Passivo] +1 ML | [Ao acertar Terra/Físico: 16% chance] Veneno de 120/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Veneno] Dano extra Terra (25% do golpe + 89, máx. 420; cura 35% do bônus em HP; 50% PvP; Recarga: 1.8s)",
			stats = { ml = 1, poisonChance = 16, poisonDmg = 120 },
			mechanics = {
				{ kind = "cond_exploit", id = "i18411_v13_exp", requires = "poison", pctOfHit = 0.25, baseBonus = 89, healPct = 0.35, maxDmg = 420, icdMs = 1800, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_GREEN_RINGS }
			}
		}
	},
	[18412] = { -- Glacial Rod
		[14] = {
			power = "Estalactite Perfurante",
			desc = "[Passivo] +1 ML, +7% Dano Gelo | [Ao acertar] +1 carga (máx. 3, dura 6s, mín. 0.9s/carga); na 3ª causa 202 + 1.7x ML Gelo no alvo (50% PvP) (Recarga: 4s)",
			stats = { ml = 1, icePct = 7 },
			mechanics = {
				{ kind = "charge", id = "i18412_v14_chg", trigger = "hit", maxStacks = 3, stackIcdMs = 900, durationMs = 6000, climaxIcdMs = 4000, climaxType = "burst", baseDmg = 202, scaleStat = "ml", scaleMult = 1.7, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICETORNADO, distEffect = CONST_ANI_ICE }
			}
		}
	},
	[2189] = { -- Wand of Cosmic Energy
		[11] = {
			power = "Centelha Cósmica",
			desc = "[Passivo] +2 ML, +2% Chance Crítica | [Ao acertar] Marca Solar (+8% dano Fogo no alvo, dura 4s; Recarga: 3.5s) | [Ao acertar: 20% chance] Eco após 160ms de 26% do golpe em Fogo (máx. 291; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, critChance = 2 },
			mechanics = {
				{ kind = "elemental_mark", id = "i2189_v11_mrk", markKind = "fire", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HITBYFIRE },
				{ kind = "echo_strike", id = "i2189_v11_echo", chance = 20, pctOfHit = 0.26, maxDmg = 291, delayMs = 160, icdMs = 2400, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREATTACK, distEffect = CONST_ANI_FIRE }
			}
		},
		[12] = {
			power = "Colapso Cósmico",
			desc = "[Passivo] +2 ML, 3% do dano Death/Energia em Mana (50% PvP) | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª gera Barreira de 9% Max HP (máx. 750, dura 4.5s) (Recarga: 6s)",
			stats = { ml = 2, siphonManaPct = 3 },
			mechanics = {
				{ kind = "charge", id = "i2189_v12_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 6000, climaxType = "barrier", barrierPct = 9, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Arco Cósmico",
			desc = "[Passivo] +2 ML, +2% Chance Crítica | [Ao acertar] Marca Voltaica (+8% dano Energia no alvo, dura 4s; Recarga: 3.5s) | [Ao acertar: 20% chance] Eco após 160ms de 28% do golpe em Energia (máx. 310; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, critChance = 2 },
			mechanics = {
				{ kind = "elemental_mark", id = "i2189_v19_mrk", markKind = "volt", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT },
				{ kind = "echo_strike", id = "i2189_v19_echo", chance = 20, pctOfHit = 0.28, maxDmg = 310, delayMs = 160, icdMs = 2400, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT, distEffect = CONST_ANI_VOLT_BOLT or CONST_ANI_ENERGY }
			}
		}
	},
	[2182] = { -- Snakebite Rod
		[13] = {
			power = "Presa Ofídica",
			desc = "[Passivo] +2 ML, +1% Eficácia de Curas | [Ao curar] Pulso Vital em aliado ferido a 4 SQMs: cura 180 + 1.6x ML (50% solo; Recarga: 4s)",
			stats = { ml = 2, healAmpPct = 1 },
			mechanics = {
				{ kind = "ally_pulse", id = "i2182_v13_pls", trigger = "heal", healBase = 180, scaleStat = "ml", scaleMult = 1.6, soloFactor = 0.5, radius = 4, icdMs = 4000, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[29005] = { -- Dream Blossom Staff
		[13] = {
			power = "Pólen Onírico",
			desc = "[Passivo] +1 ML, +1% Eficácia de Curas | [Ao curar] +1 carga (máx. 3, dura 7s, mín. 0.9s/carga); na 3ª cura aliado ferido em 4 SQMs (230 + 1.6x ML + 80 Mana; 70% solo) (Recarga: 5s)",
			stats = { ml = 1, healAmpPct = 1 },
			mechanics = {
				{ kind = "charge", id = "i29005_v13_chg", trigger = "heal", maxStacks = 3, stackIcdMs = 900, durationMs = 7000, climaxIcdMs = 5000, climaxType = "heal_pulse", baseDmg = 230, scaleStat = "ml", scaleMult = 1.6, manaAmt = 80, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[19] = {
			power = "Cajado Flor de Tempestade",
			desc = "[Passivo] +2 ML, +5% Dano Energia | [Ao acertar] Pulso aliado restaura HP e +35 Mana ao aliado mais ferido (ou 50% solo; Recarga: 4.5s)",
			stats = { ml = 2, energyPct = 5 },
			mechanics = {
				{ kind = "ally_pulse", id = "i29005_v19_pls", trigger = "hit", radius = 4, healBase = 95, scaleStat = "ml", scaleMult = 1.2, manaAmount = 35, soloFactor = 0.55, icdMs = 4500, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[2185] = { -- Necrotic Rod
		[12] = {
			power = "Sifão Necrótico",
			desc = "[Passivo] +2 ML, +3% Dano Death, 1% do dano Death/Energia em Mana (50% PvP) | [Mana >=70%] +6% Dano | [Ao acertar Death/Energia/Físico: 12% chance] Maldição de 40/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, siphonManaPct = 1, deathPct = 3, highManaDmgPct = 6, curseChance = 12, curseDmg = 40 }
		}
	},
	[7424] = { -- Lunar Staff
		[11] = {
			power = "Cajado do Eclipse",
			desc = "[Passivo] +3 ML, +10% Dano Crítico | [Mana >=70%] +9% Dano | [Trade-off] +3% Dano Recebido",
			stats = { ml = 3, critDamage = 10, highManaDmgPct = 9, berserkTakenPct = 3 }
		},
		[12] = {
			power = "Domínio Lunar",
			desc = "[Passivo] +3 ML, +4% Dano Death | [Ao acertar] +1 carga (máx. 3, dura 6.5s, mín. 0.9s/carga); na 3ª restaura 4% Max Mana (mín. 40) (Recarga: 5s)",
			stats = { ml = 3, deathPct = 4 },
			mechanics = {
				{ kind = "charge", id = "i7424_v12_chg", trigger = "hit", maxStacks = 3, stackIcdMs = 900, durationMs = 6500, climaxIcdMs = 5000, climaxType = "mana_surge", manaPct = 4, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[19] = {
			power = "Cajado Trovejante",
			desc = "[Passivo] +2 ML, +5% Dano Energia | [Ao acertar: 22% chance] Ricochete de 40% do golpe em até 2 monstros (2 SQMs, máx. 320; Recarga: 1.7s)",
			stats = { ml = 2, energyPct = 5 },
			mechanics = {
				{ kind = "ricochet", id = "i7424_v19_ric", chance = 22, pctOfHit = 0.40, maxDmg = 320, radius = 2, maxTargets = 2, icdMs = 1700, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT, distEffect = CONST_ANI_VOLT_BOLT or CONST_ANI_ENERGY }
			}
		}
	},
	[2186] = { -- Moonlight Rod
		[13] = {
			power = "Seiva do Luar",
			desc = "[Passivo] +1 ML, +7% Dano Terra | [Ao acertar Terra/Físico: 14% chance] Veneno de 80/s por 3s (50% PvP; Recarga: 1.6s) | [Ao atacar] Restaura +48 Mana (Recarga: 2.4s)",
			stats = { ml = 1, earthPct = 7, poisonChance = 14, poisonDmg = 80 },
			mechanics = {
				{ kind = "mana_refund", id = "i2186_v13_mrf", trigger = "attack", refundMana = 48, icdMs = 2400, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[14] = {
			power = "Orvalho Lunar",
			desc = "[Passivo] +1 ML, +8% Dano Gelo | [Ao acertar Gelo/Físico: 15% chance] Slow de -26% por 2.6s (Recarga: 1.8s) | [Ao atacar] Restaura +78 Mana (Recarga: 2.2s)",
			stats = { ml = 1, icePct = 8, frostSlowChance = 15, frostSlowPct = 26 },
			mechanics = {
				{ kind = "mana_refund", id = "i2186_v14_mrf", trigger = "attack", refundMana = 78, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[8920] = { -- Wand of Starstorm
		[11] = {
			power = "Brasa Estelar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo | [Mana >=70%] +5% Dano | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 60/tick (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, firePct = 4, highManaDmgPct = 5, burnChance = 12, burnDmg = 60 }
		},
		[12] = {
			power = "Vórtice Umbral",
			desc = "[Passivo] +2 ML, +5% Dano Death, 3% do dano Death em Mana (50% PvP) | [Ao atacar com Mana <=60%] Restaura +42 Mana (Recarga: 2.4s)",
			stats = { ml = 2, siphonManaPct = 3, deathPct = 5 },
			mechanics = {
				{ kind = "mana_refund", id = "i8920_v12_mrf", trigger = "attack", maxManaBelowPct = 60, refundMana = 42, icdMs = 2400, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Fúria Estelar",
			desc = "[Passivo] +2 ML, +5% Dano Energia | [Ao acertar Energia/Físico: 14% chance] Arco em até 2 monstros (2 SQMs) por 70 Energia (Recarga: 1.6s) | [Mana >=70%] +5% Dano",
			stats = { ml = 2, energyPct = 5, highManaDmgPct = 5, chainShockChance = 14, chainShockDmg = 70 }
		}
	},
	[29060] = { -- Wand of Darkness
		[12] = {
			power = "Eclipse da Destruição",
			desc = "[Passivo] +2 ML, +5% Dano Death, +4% Dano em alvo <=40% HP | [Ao acertar Death/Energia/Físico: 12% chance] Maldição de 50/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, deathPct = 5, executePct = 4, curseChance = 12, curseDmg = 50 }
		}
	},
	[24839] = { -- Ogre Scepta
		[13] = {
			power = "Cetro Xamânico",
			desc = "[Passivo] +2 ML, +1% Eficácia de Curas | [Ao curar] Barreira de 12% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { ml = 2, healAmpPct = 1 },
			mechanics = {
				{ kind = "barrier", id = "i24839_v13_bar", trigger = "on_heal", durationMs = 4500, pctMaxHp = 12, icdMs = 8000, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[2188] = { -- Wand of Decay
		[12] = {
			power = "Decomposição Arcana",
			desc = "[Passivo] +2 ML, +4% Dano Death | [Ao acertar Death/Energia/Físico: 14% chance] Maldição de 50/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Maldição] Dano extra Death (20% do golpe + 38, máx. 320; 50% PvP; Recarga: 1.8s)",
			stats = { ml = 2, deathPct = 4, curseChance = 14, curseDmg = 50 },
			mechanics = {
				{ kind = "cond_exploit", id = "i2188_v12_exp", requires = "curse", pctOfHit = 0.2, baseBonus = 38, maxDmg = 320, icdMs = 1800, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[2191] = { -- Wand of Dragonbreath
		[11] = {
			power = "Sopro do Dragão",
			desc = "[Passivo] +1 ML, +6% Dano Fogo, +7% Res. Fogo | [Ao acertar] Marca Solar (+7% dano Fogo no alvo, dura 4s; Recarga: 3.6s)",
			stats = { ml = 1, firePct = 6, fireResPct = 7 },
			mechanics = {
				{ kind = "elemental_mark", id = "i2191_v11_mrk", markKind = "fire", bonusPct = 7, durationSec = 4, icdMs = 3600, effect = CONST_ME_HITBYFIRE }
			}
		}
	},
	[8921] = { -- Wand of Draconia
		[12] = {
			power = "Cinza Dracônica",
			desc = "[Passivo] +1 ML, +4% Dano Death, +5% Dano em alvo <=40% HP | [Ao acertar: 25% chance] Restaura +2% Max Mana (Recarga: 2.2s)",
			stats = { ml = 1, deathPct = 4, executePct = 5 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "i8921_v12_vit", trigger = "hit", chance = 25, hpBelowPct = 100, manaPctMaxMana = 2, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[8922] = { -- Wand of Voodoo
		[12] = {
			power = "Fenda do Vodu",
			desc = "[Passivo] +2 ML | [Sob Utamo Vita] -8% Dano Recebido | [Ao acertar: 20% chance] Eco após 160ms de 40% do golpe em Death (máx. 451; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, manaShieldEffPct = 8 },
			mechanics = {
				{ kind = "echo_strike", id = "i8922_v12_echo", chance = 20, pctOfHit = 0.4, maxDmg = 451, delayMs = 160, icdMs = 2400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA, distEffect = CONST_ANI_DEATH }
			}
		}
	},
	[2190] = { -- Wand of Vortex
		[11] = {
			power = "Vórtice Incandescente",
			desc = "[Passivo] +1 ML, +3% Chance Crítica, +4% Dano Fogo | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª restaura 4% Max HP e 3% Max Mana (Recarga: 5s)",
			stats = { ml = 1, critChance = 3, firePct = 4 },
			mechanics = {
				{ kind = "charge", id = "i2190_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "vital_surge", healPct = 4, manaPct = 3, effect = CONST_ME_FIREATTACK }
			}
		},
		[19] = {
			power = "Fagulha do Vórtice",
			desc = "[Passivo] +1 ML, +4% Dano Energia, +12 Mana/s | [Ao acertar] +1 carga (máx. 4); na 4ª restaura +5% Mana Máx. (Recarga: 4.5s)",
			stats = { ml = 1, energyPct = 4, manaRegen = 12 },
			mechanics = {
				{ kind = "charge", id = "i2190_v19_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "mana_surge", manaPct = 5, effect = CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT }
			}
		}
	},
	[2187] = { -- Wand of Inferno
		[11] = {
			power = "Inferno Desencadeado",
			desc = "[Passivo] +2 ML, +4% Chance Crítica, +10% Dano Crítico | [Ao acertar: 20% chance] Eco após 150ms de 42% do golpe em Fogo (máx. 484; 50% PvP; Recarga: 2.3s) | [Trade-off] +3% Dano Recebido",
			stats = { ml = 2, critChance = 4, critDamage = 10, berserkTakenPct = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i2187_v11_echo", chance = 20, pctOfHit = 0.42, maxDmg = 484, delayMs = 150, icdMs = 2300, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		}
	},
	[2181] = { -- Terra Rod
		[13] = {
			power = "Broto Sismoterrestre",
			desc = "[Passivo] +1 ML, +6% Dano Terra | [Ao acertar Terra/Físico: 14% chance] Veneno de 80/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar] Marca Telúrica (+8% dano Terra no alvo, dura 4s; Recarga: 3.5s)",
			stats = { ml = 1, earthPct = 6, poisonChance = 14, poisonDmg = 80 },
			mechanics = {
				{ kind = "elemental_mark", id = "i2181_v13_mrk", markKind = "earth", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_GREEN_RINGS }
			}
		}
	},
	[8912] = { -- Springsprout Rod
		[13] = {
			power = "Germinação Vital",
			desc = "[Passivo] +1 ML, +105 Mana/s, +1% Eficácia de Curas | [Ao curar] Restaura +308 Mana (Recarga: 2.5s)",
			stats = { ml = 1, manaRegen = 105, healAmpPct = 1 },
			mechanics = {
				{ kind = "mana_refund", id = "i8912_v13_mrf", trigger = "heal", refundMana = 308, icdMs = 2500, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[8911] = { -- Northwind Rod
		[14] = {
			power = "Sopro do Norte",
			desc = "[Passivo] +1 ML, +5% Dano Gelo, +3% Esquiva (Recarga global 1.2s) | [Ao esquivar] contra-ataque Gelo (84 + 1.4x ML <=6 SQMs; 50% PvP) (Recarga: 2.1s)",
			stats = { ml = 1, icePct = 5, dodgePct = 3 },
			mechanics = {
				{ kind = "dodge_react", id = "i8911_v14_ddg", counterDmg = 84, scaleStat = "ml", scaleMult = 1.4, icdMs = 2100, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK, distEffect = CONST_ANI_SMALLICE }
			}
		}
	},
	[2183] = { -- Hailstorm Rod
		[14] = {
			power = "Tormenta de Granizo",
			desc = "[Passivo] +2 ML, +4% Chance Crítica, +10% Dano Crítico | [Ao acertar: 20% chance] Eco após 150ms de 42% do golpe em Gelo (máx. 485; 50% PvP; Recarga: 2.3s) | [Trade-off] +3% Dano Recebido",
			stats = { ml = 2, critChance = 4, critDamage = 10, berserkTakenPct = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i2183_v14_echo", chance = 20, pctOfHit = 0.42, maxDmg = 485, delayMs = 150, icdMs = 2300, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICETORNADO }
			}
		}
	},
	[15400] = { -- Deepling Staff
		[14] = {
			power = "Fluxo das Profundezas",
			desc = "[Passivo] +2 ML, +2% Life Leech, +2% Mana Leech | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª restaura 2% Max HP e 2% Max Mana (Recarga: 5s)",
			stats = { ml = 2, lifeLeech = 2, manaLeech = 2 },
			mechanics = {
				{ kind = "charge", id = "i15400_v14_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "vital_surge", healPct = 2, manaPct = 2, effect = CONST_ME_ICETORNADO }
			}
		}
	},
	[7410] = { -- Queen's Sceptre
		[14] = {
			power = "Cetro da Rainha Gélida",
			desc = "[Passivo] +2 ML, +3% Dano Gelo, +5% Dano em alvo com Slow | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Gelo 3x3 (86 + 1.5x ML; 75% em até 3 monstros; 50% PvP) + -30% Slow (2.6s) (Recarga: 5s)",
			stats = { ml = 2, icePct = 3, ccAmpPct = 5 },
			mechanics = {
				{ kind = "charge", id = "i7410_v14_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_slow", baseDmg = 86, scaleStat = "ml", scaleMult = 1.5, slowPct = 30, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICETORNADO }
			}
		}
	},
	[36363] = { -- Lion Wand
		[19] = {
			power = "Cetro do Leão Voltaico",
			desc = "[Passivo] +3 ML, +6% Dano Energia, +4% Chance Crítica | [Ao acertar Energia/Físico: 15% chance] Arco em até 2 monstros por 95 Energia (Recarga: 1.6s)",
			stats = { ml = 3, energyPct = 6, critChance = 4, chainShockChance = 15, chainShockDmg = 95 }
		}
	},
	[2453] = { -- Arcane Staff
		[19] = {
			power = "Cajado Arcano da Tormenta",
			desc = "[Passivo] +2 ML, +5% Dano Energia, +10 Velocidade | [Ao acertar: 22% chance] Ricochete de 38% do golpe em até 2 monstros (máx. 310; Recarga: 1.7s)",
			stats = { ml = 2, energyPct = 5, speed = 10 },
			mechanics = {
				{ kind = "ricochet", id = "i2453_v19_ric", chance = 22, pctOfHit = 0.38, maxDmg = 310, radius = 2, maxTargets = 2, icdMs = 1700, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT, distEffect = CONST_ANI_VOLT_BOLT or CONST_ANI_ENERGY }
			}
		}
	},
	[2184] = { -- Crystal Wand
		[19] = {
			power = "Varinha de Cristal Voltaica",
			desc = "[Passivo] +2 ML, +5% Dano Energia, +120 Mana Máx. | [Mana >=70%] +6% Dano",
			stats = { ml = 2, energyPct = 5, maxMana = 120, highManaDmgPct = 6 }
		}
	},
	-- === ARMAS MELEE ===
	[22403] = { -- Umbral Master Slayer
		[17] = {
			power = "Lâmina da Hemorragia",
			desc = "[Passivo] +3 Sword | [Ao acertar Físico: 16% chance] Sangramento de 70/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Sangramento] Dano extra Físico (21% do golpe + 41, máx. 340; 50% PvP; Recarga: 1.8s)",
			stats = { sword = 3, bleedChance = 16, bleedDmg = 70 },
			mechanics = {
				{ kind = "cond_exploit", id = "i22403_v17_exp", requires = "bleed", pctOfHit = 0.21, baseBonus = 41, maxDmg = 340, icdMs = 1800, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		}
	},
	[30684] = { -- Blade of Destruction
		[17] = {
			power = "Gume da Carnificina",
			desc = "[Passivo] +2 Sword, +4% Chance Crítica | [Ao acertar: 22% chance] Eco após 160ms de 34% do golpe em Físico (máx. 395; 50% PvP; Recarga: 2.4s)",
			stats = { sword = 2, critChance = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "i30684_v17_echo", chance = 22, pctOfHit = 0.34, maxDmg = 395, delayMs = 160, icdMs = 2400, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
			}
		}
	},
	[30685] = { -- Slayer of Destruction
		[17] = {
			power = "Sentença do Carrasco",
			desc = "[Passivo] +3 Sword, +1% Dano em alvo <=40% HP | [HP <=50%] +16% Dano | [Trade-off] +12% Dano Recebido",
			stats = { sword = 3, executePct = 1, lowHpOffPct = 16, berserkTakenPct = 12 }
		}
	},
	[22400] = { -- Umbral Masterblade
		[18] = {
			power = "Lâmina do Juramento",
			desc = "[Passivo] +2 Sword, +2 Shielding | [Ao acertar] Marca Sagrada (+8% dano Holy/Físico no alvo, dura 4s; Recarga: 3.5s)",
			stats = { sword = 2, shielding = 2 },
			mechanics = {
				{ kind = "elemental_mark", id = "i22400_v18_mrk", markKind = "holy", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[7418] = { -- Nightmare Blade
		[17] = {
			power = "Talho do Pesadelo",
			desc = "[Passivo] +3 Sword | [Ao acertar Físico: 16% chance] Sangramento de 65/s por 3s (50% PvP; Recarga: 1.6s) | [Ao abater monstro] +174 HP, +14 Velocidade (9s) (Recarga: 1.5s)",
			stats = { sword = 3, bleedChance = 16, bleedDmg = 65, killHealHp = 174, killHasteSpeed = 14 }
		},
		[18] = {
			power = "Lâmina do Bastião",
			desc = "[Passivo] +2 Sword, +2 Shielding | [Melee <=1 SQM] -2% Dano Recebido | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª cura aliado ferido em 4 SQMs (33 + 1.5x Shielding; 70% solo) (Recarga: 5s)",
			stats = { sword = 2, shielding = 2, boxDefPct = 2 },
			mechanics = {
				{ kind = "charge", id = "i7418_v18_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "heal_pulse", baseDmg = 33, scaleStat = "shielding", scaleMult = 1.5, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[12649] = { -- Blade of Corruption
		[17] = {
			power = "Gume da Corrupção",
			desc = "[Passivo] +2 Sword, +3% Chance Crítica | [Ao acertar: 22% chance] Eco após 160ms de 38% do golpe em Energia (máx. 440; 50% PvP; Recarga: 2.3s)",
			stats = { sword = 2, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i12649_v17_echo", chance = 22, pctOfHit = 0.38, maxDmg = 440, delayMs = 160, icdMs = 2300, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[25416] = { -- Impaler of the Igniter
		[17] = {
			power = "Estocada Cauterizante",
			desc = "[Passivo] +3 Sword | [Ao acertar Fogo/Físico: 16% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Queimadura] Dano extra Fogo (23% do golpe + 47, máx. 360; 65% em até 3 monstros 3x3; 50% PvP; Recarga: 1.8s)",
			stats = { sword = 3, burnChance = 16, burnDmg = 65 },
			mechanics = {
				{ kind = "cond_exploit", id = "i25416_v17_exp", requires = "fire", pctOfHit = 0.23, baseBonus = 47, splashRadius = 1, maxDmg = 360, icdMs = 1800, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		}
	},
	[2400] = { -- Magic Sword (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[17] = {
				power = "Lâmina da Bravura",
				desc = "[Passivo] +3 Sword, +4% Dano Físico, +1% Dano em alvo <=40% HP | [Ao acertar Físico: 14% chance] Sangramento de 55/s por 3s (50% PvP; Recarga: 1.6s)",
				stats = { sword = 3, physicalPct = 4, executePct = 1, bleedChance = 14, bleedDmg = 55 }
			},
			[18] = {
				power = "Fio do Valor",
				desc = "[Passivo] +2 Sword, +2 Shielding, -2% Dano Recebido | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª gera Barreira de 4% Max HP (máx. 750, dura 4.5s) (Recarga: 5.5s)",
				stats = { sword = 2, shielding = 2, reductionPct = 2 },
				mechanics = {
					{ kind = "charge", id = "i2400_v18_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 4, effect = CONST_ME_HOLYDAMAGE }
				}
			}
		},
		[2] = {
			[17] = {
				power = "Lâmina da Bravura Primordial",
				desc = "[Passivo] +4 Sword, +5% Dano Físico, +2% Execução (<=40% HP) | [16% chance] Sangramento de 75/s por 3s (Recarga: 1.6s)",
				stats = { sword = 4, physicalPct = 5, executePct = 2, bleedChance = 16, bleedDmg = 75 }
			},
			[18] = {
				power = "Fio do Valor Primordial",
				desc = "[Passivo] +3 Sword, +3 Shielding, -3% Dano Recebido | [Ao acertar] +1 carga (máx. 4); na 4ª gera Barreira de 5% Max HP (Recarga: 5.5s)",
				stats = { sword = 3, shielding = 3, reductionPct = 3 },
				mechanics = {
					{ kind = "charge", id = "i2400_t2_v18_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 5, effect = CONST_ME_HOLYDAMAGE }
				}
			}
		},
		[3] = {
			[17] = {
				power = "Lâmina da Bravura Astral",
				desc = "[Passivo] +5 Sword, +6% Dano Físico, +3% Execução (<=40% HP), +2% Chance Crítica | [18% chance] Sangramento 90/s | [Ao acertar: 18% chance] Eco Físico de 34% (máx. 440; Recarga: 2.6s)",
				stats = { sword = 5, physicalPct = 6, executePct = 3, critChance = 2, bleedChance = 18, bleedDmg = 90 },
				mechanics = {
					{ kind = "echo_strike", id = "i2400_t3_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 440, delayMs = 150, icdMs = 2600, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
				}
			},
			[18] = {
				power = "Fio do Valor Astral",
				desc = "[Passivo] +4 Sword, +3 Shielding, -4% Dano Recebido, +160 Max HP | [Ao acertar] +1 carga (máx. 4); na 4ª gera Barreira de 7% Max HP (Recarga: 5s)",
				stats = { sword = 4, shielding = 3, reductionPct = 4, maxHp = 160 },
				mechanics = {
					{ kind = "charge", id = "i2400_t3_v18_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "barrier", barrierPct = 7, effect = CONST_ME_HOLYDAMAGE }
				}
			}
		}
		}
	},
	[7417] = { -- Runed Sword
		[18] = {
			power = "Soberania Rúnica",
			desc = "[Passivo] +2 Sword, +149 Max HP, +6% Dano Holy | [Ao acertar Físico sem dano secundário] +11% do golpe em dano extra Holy (máx. 193; 50% PvP)",
			stats = { sword = 2, maxHp = 149, holyPct = 6 },
			mechanics = {
				{ kind = "hybrid_split", id = "i7417_v18_hyb", pct = 0.11, maxDmg = 193, fromType = COMBAT_PHYSICALDAMAGE, toType = COMBAT_HOLYDAMAGE }
			}
		}
	},
	[12613] = { -- Twiceslicer
		[17] = {
			power = "Corte Duplo Implacável",
			desc = "[Passivo] +3 Sword, +8% Dano Crítico, +10% Pen. Armadura",
			stats = { sword = 3, critDamage = 8, armorPenPct = 10 }
		}
	},
	[6528] = { -- The Avenger
		[18] = {
			power = "Vingadora Sagrada",
			desc = "[Passivo] +2 Sword, +2 Shielding, +4% Dano extra Holy em golpe Físico puro (50% PvP), 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP)",
			stats = { sword = 2, shielding = 2, holyProcPct = 4, reflectPct = 4 }
		}
	},
	[8930] = { -- Emerald Sword
		[18] = {
			power = "Gume de Esmeralda",
			desc = "[Passivo] +2 Sword, +5% Eficácia de Curas | [Melee <=1 SQM] -5% Dano Recebido | [Ao acertar com HP <=60%: 25% chance] Restaura +2% Max HP (Recarga: 2.2s)",
			stats = { sword = 2, healAmpPct = 5, boxDefPct = 5 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "i8930_v18_vit", trigger = "hit", chance = 25, hpBelowPct = 60, healPctMaxHp = 2, icdMs = 2200, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[7391] = { -- Thaian Sword
		[18] = {
			power = "Juramento de Thais",
			desc = "[Passivo] +2 Sword, +6% Dano Holy | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Holy 3x3 (93 + 1.8x Shielding no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 4.8s)",
			stats = { sword = 2, holyPct = 6 },
			mechanics = {
				{ kind = "charge", id = "i7391_v18_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4800, climaxType = "area_burst", baseDmg = 93, scaleStat = "shielding", scaleMult = 1.8, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[18450] = { -- Crystalline Sword
		[18] = {
			power = "Cristal Templário",
			desc = "[Passivo] +2 Sword, +2 Shielding, -3% Dano Recebido, +85 Max HP",
			stats = { sword = 2, shielding = 2, reductionPct = 3, maxHp = 85 }
		}
	},
	[7390] = { -- The Justice Seeker
		[18] = {
			power = "Buscadora da Justiça",
			desc = "[Passivo] +2 Sword, +4% Dano Holy, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 70 + 1.4x Shielding (50% solo; Recarga: 4.5s)",
			stats = { sword = 2, holyPct = 4, reflectPct = 4 },
			mechanics = {
				{ kind = "ally_pulse", id = "i7390_v18_pls", trigger = "hit", healBase = 70, scaleStat = "shielding", scaleMult = 1.4, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[7384] = { -- Mystic Blade
		[18] = {
			power = "Lâmina Mística",
			desc = "[Passivo] +2 Sword, +3% Mana Leech, +6% Cura/Mana de Poções | [Ao atacar com Mana <=65%] Restaura +53 Mana (Recarga: 2.2s)",
			stats = { sword = 2, manaLeech = 3, potionAmpPct = 6 },
			mechanics = {
				{ kind = "mana_refund", id = "i7384_v18_mrf", trigger = "attack", maxManaBelowPct = 65, refundMana = 53, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[7405] = { -- Havoc Blade
		[17] = {
			power = "Devastação de Duas Mãos",
			desc = "[Passivo] +3 Sword, +10% Pen. Armadura | [Ao acertar: 22% chance] Clivagem Físico 3x3 em até 3 monstros por 31% do golpe (máx. 335; Recarga: 1.8s)",
			stats = { sword = 3, armorPenPct = 10 },
			mechanics = {
				{ kind = "cleave_splash", id = "i7405_v17_clv", chance = 22, pctOfHit = 0.31, radius = 1, maxTargets = 3, maxDmg = 335, icdMs = 1800, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[22409] = { -- Umbral Master Chopper
		[17] = {
			power = "Quebra-Placas",
			desc = "[Passivo] +3 Axe, +12% Pen. Armadura | [Ao acertar: 24% chance] Clivagem Físico 3x3 em até 3 monstros por 31% do golpe (máx. 343; Recarga: 1.8s)",
			stats = { axe = 3, armorPenPct = 12 },
			mechanics = {
				{ kind = "cleave_splash", id = "i22409_v17_clv", chance = 24, pctOfHit = 0.31, radius = 1, maxTargets = 3, maxDmg = 343, icdMs = 1800, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[30686] = { -- Axe of Destruction
		[17] = {
			power = "Fúria Retalhadora",
			desc = "[Passivo] +2 Axe, +8% Dano Crítico | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Físico 3x3 (108 + 1.5x Melee no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 5s) | [Ao acertar: 25% chance] Restaura +2% Max HP (Recarga: 2s)",
			stats = { axe = 2, critDamage = 8 },
			mechanics = {
				{ kind = "charge", id = "i30686_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_burst", baseDmg = 108, scaleStat = "melee", scaleMult = 1.5, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_DRAWBLOOD },
				{ kind = "vital_leech_proc", id = "i30686_v17_vit", trigger = "hit", chance = 25, hpBelowPct = 100, healPctMaxHp = 2, icdMs = 2000, effect = CONST_ME_MAGIC_RED }
			}
		}
	},
	[30687] = { -- Chopper of Destruction
		[17] = {
			power = "Fenda Abissal",
			desc = "[Passivo] +3 Axe, +8% Pen. Armadura | [Alvo <=1 SQM] +5% Dano | [Ao acertar Físico: 14% chance] Sangramento de 50/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { axe = 3, armorPenPct = 8, closeRangePct = 5, bleedChance = 14, bleedDmg = 50 }
		}
	},
	[22406] = { -- Umbral Master Axe
		[18] = {
			power = "Machado do Vigia",
			desc = "[Passivo] +2 Axe, +2 Shielding | [Ao atacar] Barreira de 11% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { axe = 2, shielding = 2 },
			mechanics = {
				{ kind = "barrier", id = "i22406_v18_bar", trigger = "on_attack", durationMs = 4500, pctMaxHp = 11, icdMs = 8000, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[8926] = { -- Demonwing Axe
		[17] = {
			power = "Asas Demoníacas",
			desc = "[Passivo] +2 Axe, +4% Dano Energia | [Ao acertar Energia/Físico: 14% chance] Raio em até 2 monstros (2 SQMs) por 40 Energia (Recarga: 1.6s) | [Ao acertar: 20% chance] Eco após 160ms de 20% do golpe em Energia (máx. 219; 50% PvP; Recarga: 2.4s)",
			stats = { axe = 2, energyPct = 4, chainShockChance = 14, chainShockDmg = 40 },
			mechanics = {
				{ kind = "echo_strike", id = "i8926_v17_echo", chance = 20, pctOfHit = 0.2, maxDmg = 219, delayMs = 160, icdMs = 2400, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[25383] = { -- Rift Lance
		[17] = {
			power = "Lança da Ruptura",
			desc = "[Passivo] +3 Axe | [Ao acertar Físico: 16% chance] Sangramento de 65/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Sangramento] Dano extra Físico (23% do golpe + 41, máx. 332; 50% PvP; Recarga: 2s)",
			stats = { axe = 3, bleedChance = 16, bleedDmg = 65 },
			mechanics = {
				{ kind = "cond_exploit", id = "i25383_v17_exp", requires = "bleed", pctOfHit = 0.23, baseBonus = 41, maxDmg = 332, icdMs = 2000, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		}
	},
	[8924] = { -- Hellforged Axe
		[17] = {
			power = "Forja do Abismo",
			desc = "[Passivo] +2 Axe, +4% Dano Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 40/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Queimadura] Dano extra Fogo (15% do golpe + 29, máx. 243; 50% PvP; Recarga: 2s)",
			stats = { axe = 2, firePct = 4, burnChance = 14, burnDmg = 40 },
			mechanics = {
				{ kind = "cond_exploit", id = "i8924_v17_exp", requires = "fire", pctOfHit = 0.15, baseBonus = 29, maxDmg = 243, icdMs = 2000, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		}
	},
	[15404] = { -- Deepling Axe
		[18] = {
			power = "Maré Consagrada",
			desc = "[Passivo] +2 Axe, +5% Eficácia de Curas | [Ao acertar Físico sem dano secundário] +16% do golpe em dano extra Holy (máx. 280; 50% PvP)",
			stats = { axe = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "hybrid_split", id = "i15404_v18_hyb", pct = 0.16, maxDmg = 280, fromType = COMBAT_PHYSICALDAMAGE, toType = COMBAT_HOLYDAMAGE }
			}
		}
	},
	[2415] = { -- Great Axe (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[17] = {
				power = "Grande Machado de Guerra",
				desc = "[Passivo] +3 Axe, +8% Dano Crítico, +11% Pen. Armadura",
				stats = { axe = 3, critDamage = 8, armorPenPct = 11 }
			}
		},
		[2] = {
			[17] = {
				power = "Grande Machado de Guerra Primordial",
				desc = "[Passivo] +4 Axe, +9% Dano Crítico, +12% Pen. Armadura | [Ao acertar: 18% chance] Corte Amplo 3x3 (30% do golpe, máx. 380; Recarga: 2.8s)",
				stats = { axe = 4, critDamage = 9, armorPenPct = 12 },
				mechanics = {
					{ kind = "cleave_splash", id = "i2415_t2_v17_clv", chance = 18, pctOfHit = 0.3, maxDmg = 380, radius = 1, maxTargets = 3, icdMs = 2800, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
				}
			}
		},
		[3] = {
			[17] = {
				power = "Grande Machado de Guerra Astral",
				desc = "[Passivo] +5 Axe, +10% Dano Crítico, +14% Pen. Armadura | [Ao acertar: 18% chance] Eco Físico de 35% (máx. 450; 50% PvP; Recarga: 2.6s)",
				stats = { axe = 5, critDamage = 10, armorPenPct = 14 },
				mechanics = {
					{ kind = "echo_strike", id = "i2415_t3_v17_echo", chance = 18, pctOfHit = 0.35, maxDmg = 450, delayMs = 150, icdMs = 2600, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
				}
			}
		}
		}
	},
	[2414] = { -- Dragon Lance
		[18] = {
			power = "Lança do Dragão",
			desc = "[Passivo] +2 Axe, 5% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP), +13% Res. Fogo",
			stats = { axe = 2, reflectPct = 5, fireResPct = 13 }
		}
	},
	[7411] = { -- Ornamented Axe
		[18] = {
			power = "Machado Ornamentado",
			desc = "[Passivo] +2 Axe, +2 Shielding, +8% Cura/Mana de Poções",
			stats = { axe = 2, shielding = 2, potionAmpPct = 8 }
		}
	},
	[7436] = { -- Angelic Axe
		[18] = {
			power = "Machado Angelical",
			desc = "[Passivo] +2 Axe, +5% Eficácia de Curas, +5% Dano Holy | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 73 + 1.4x Shielding (50% solo; Recarga: 4.5s)",
			stats = { axe = 2, healAmpPct = 5, holyPct = 5 },
			mechanics = {
				{ kind = "ally_pulse", id = "i7436_v18_pls", trigger = "hit", healBase = 73, scaleStat = "shielding", scaleMult = 1.4, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[7420] = { -- Reaper's Axe
		[18] = {
			power = "Machado do Ceifador",
			desc = "[Passivo] +2 Axe, +2 Shielding | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª gera Barreira de 9% Max HP (máx. 750, dura 4.5s) (Recarga: 5.5s)",
			stats = { axe = 2, shielding = 2 },
			mechanics = {
				{ kind = "charge", id = "i7420_v18_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 9, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[22415] = { -- Umbral Master Hammer
		[17] = {
			power = "Esmaga-Crânios",
			desc = "[Passivo] +2 Club, +9% Pen. Armadura, +7% Dano em alvo com Slow | [Ao acertar Gelo/Físico: 18% chance] Slow de -30% por 2.6s (Recarga: 1.8s)",
			stats = { club = 2, armorPenPct = 9, ccAmpPct = 7, frostSlowChance = 18, frostSlowPct = 30 }
		}
	},
	[30688] = { -- Mace of Destruction (Multi-Tier: T1 + T2)
		tiers = {
		[1] = {
			[17] = {
				power = "Martelo Sanguíneo",
				desc = "[Passivo] +2 Club, +3% Life Leech | [Ao acertar: 28% chance] Restaura +3% Max HP (Recarga: 2s)",
				stats = { club = 2, lifeLeech = 3 },
				mechanics = {
					{ kind = "vital_leech_proc", id = "i30688_v17_vit", trigger = "hit", chance = 28, hpBelowPct = 100, healPctMaxHp = 3, icdMs = 2000, effect = CONST_ME_MAGIC_RED }
				}
			}
		},
		[2] = {
			[17] = {
				power = "Martelo Sanguíneo Primordial",
				desc = "[Passivo] +3 Club, +4% Life Leech, +2% Chance Crítica | [Ao acertar: 30% chance] Restaura +4% Max HP (Recarga: 2s)",
				stats = { club = 3, lifeLeech = 4, critChance = 2 },
				mechanics = {
					{ kind = "vital_leech_proc", id = "i30688_t2_v17_vit", trigger = "hit", chance = 30, hpBelowPct = 100, healPctMaxHp = 4, icdMs = 2000, effect = CONST_ME_MAGIC_RED }
				}
			}
		}
		}
	},
	[30689] = { -- Hammer of Destruction
		[17] = {
			power = "Abalo Sísmico",
			desc = "[Passivo] +2 Club, +9% Pen. Armadura | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s) | [Ao acertar: 22% chance] Clivagem Físico 3x3 em até 3 monstros por 22% do golpe (máx. 248; Recarga: 1.8s)",
			stats = { club = 2, armorPenPct = 9, frostSlowChance = 14, frostSlowPct = 28 },
			mechanics = {
				{ kind = "cleave_splash", id = "i30689_v17_clv", chance = 22, pctOfHit = 0.22, radius = 1, maxTargets = 3, maxDmg = 248, icdMs = 1800, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[22412] = { -- Umbral Master Mace
		[18] = {
			power = "Veredito Sagrado",
			desc = "[Passivo] +2 Club, +8% Dano Holy | [Ao acertar Físico sem dano secundário] +17% do golpe em dano extra Holy (máx. 310; 50% PvP)",
			stats = { club = 2, holyPct = 8 },
			mechanics = {
				{ kind = "hybrid_split", id = "i22412_v18_hyb", pct = 0.17, maxDmg = 310, fromType = COMBAT_PHYSICALDAMAGE, toType = COMBAT_HOLYDAMAGE }
			}
		}
	},
	[8928] = { -- Obsidian Truncheon
		[17] = {
			power = "Impacto de Obsidiana",
			desc = "[Passivo] +2 Club, +8% Pen. Armadura | [Ao acertar alvo sob Slow] Dano extra Energia (25% do golpe + 55, máx. 420; 50% PvP; Recarga: 1.8s)",
			stats = { club = 2, armorPenPct = 8 },
			mechanics = {
				{ kind = "cond_exploit", id = "i8928_v17_exp", requires = "slow", pctOfHit = 0.25, baseBonus = 55, maxDmg = 420, icdMs = 1800, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		},
		[18] = {
			power = "Maça da Inquisição",
			desc = "[Passivo] +2 Club, -3% Dano Recebido | [Ao acertar] +1 carga (máx. 3, dura 7s, mín. 0.9s/carga); na 3ª gera Barreira de 5% Max HP (máx. 750, dura 4.5s) (Recarga: 5.5s)",
			stats = { club = 2, reductionPct = 3 },
			mechanics = {
				{ kind = "charge", id = "i8928_v18_chg", trigger = "hit", maxStacks = 3, stackIcdMs = 900, durationMs = 7000, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 5, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[7431] = { -- Demonbone
		[17] = {
			power = "Porrete Demoníaco",
			desc = "[Passivo] +3 Club, +3% Life Leech | [HP <=50%] +6% Dano",
			stats = { club = 3, lifeLeech = 3, lowHpOffPct = 6 }
		}
	},
	[15414] = { -- Ornate Mace
		[18] = {
			power = "Maça Consagrada",
			desc = "[Passivo] +2 Club, +12% Cura/Mana de Poções | [Melee <=1 SQM] -8% Dano Recebido | [Ao usar poção] +172 HP (Recarga: 8s)",
			stats = { club = 2, potionAmpPct = 12, boxDefPct = 8, potionExtraHp = 172 }
		}
	},
	[7423] = { -- Skullcrusher
		[17] = {
			power = "Esmaga-Crânios",
			desc = "[Passivo] +3 Club, +11% Pen. Armadura | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Físico 3x3 (108 + 1.5x Melee; 75% em até 3 monstros; 50% PvP) + -30% Slow (2.6s) (Recarga: 5s)",
			stats = { club = 3, armorPenPct = 11 },
			mechanics = {
				{ kind = "charge", id = "i7423_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_slow", baseDmg = 108, scaleStat = "melee", scaleMult = 1.5, slowPct = 30, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[2424] = { -- Silver Mace (Multi-Tier: T1 + T3)
		tiers = {
		[1] = {
			[18] = {
				power = "Maça de Prata Sagrada",
				desc = "[Passivo] +2 Club, +8% Dano Holy | [Ao acertar] Marca Sagrada (+8% dano Holy/Físico no alvo, dura 4s; Recarga: 3.5s)",
				stats = { club = 2, holyPct = 8 },
				mechanics = {
					{ kind = "elemental_mark", id = "i2424_v18_mrk", markKind = "holy", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HOLYDAMAGE }
				}
			}
		},
		[3] = {
			[18] = {
				power = "Maça de Prata Sagrada Astral",
				desc = "[Passivo] +4 Club, +2 Shielding, +10% Dano Holy, -2% Dano Recebido | [Ao acertar] Marca Sagrada (+10% dano Holy/Físico, 4s; Recarga: 3.2s)",
				stats = { club = 4, shielding = 2, holyPct = 10, reductionPct = 2 },
				mechanics = {
					{ kind = "elemental_mark", id = "i2424_t3_v18_mrk", markKind = "holy", bonusPct = 10, durationSec = 4, icdMs = 3200, effect = CONST_ME_HOLYDAMAGE }
				}
			}
		}
		}
	},
	[7429] = { -- Blessed Sceptre
		[18] = {
			power = "Cetro Abençoado",
			desc = "[Passivo] +2 Club, +5% Eficácia de Curas | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 289 + 1.5x Shielding (50% solo; Recarga: 4.5s)",
			stats = { club = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "ally_pulse", id = "i7429_v18_pls", trigger = "hit", healBase = 289, scaleStat = "shielding", scaleMult = 1.5, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[7422] = { -- Jade Hammer
		[18] = {
			power = "Martelo de Jade",
			desc = "[Passivo] +2 Club, +395 Max HP | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª restaura 10% Max HP e 7% Max Mana (Recarga: 5s)",
			stats = { club = 2, maxHp = 395 },
			mechanics = {
				{ kind = "charge", id = "i7422_v18_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "vital_surge", healPct = 10, manaPct = 7, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	-- === ARCOS & MUNICOES ===
	[22418] = { -- Umbral Master Bow
		[15] = {
			power = "Saraivada Solar",
			desc = "[Passivo] +3 Distance, +3% Dano extra Holy em golpe Físico puro (50% PvP) | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Holy 3x3 (106 + 1.5x Distance no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 5s)",
			stats = { distance = 3, holyProcPct = 3 },
			mechanics = {
				{ kind = "charge", id = "i22418_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_burst", baseDmg = 106, scaleStat = "distance", scaleMult = 1.5, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[22421] = { -- Umbral Master Crossbow
		[15] = {
			power = "Balestra do Julgamento",
			desc = "[Passivo] +3 Distance, +5% Dano Crítico, +6% Pen. Armadura | [Alvo >=4 SQMs] +5% Dano",
			stats = { distance = 3, critDamage = 5, armorPenPct = 6, sniperPct = 5 }
		}
	},
	[8854] = { -- Warsinger Bow (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[15] = {
				power = "Cântico da Precisão",
				desc = "[Passivo] +3 Distance, +4% Dano Holy | [Ao acertar: 22% chance] Eco após 150ms de 42% do golpe em Holy (máx. 446; 50% PvP; Recarga: 2.3s)",
				stats = { distance = 3, holyPct = 4 },
				mechanics = {
					{ kind = "echo_strike", id = "i8854_v15_echo", chance = 22, pctOfHit = 0.42, maxDmg = 446, delayMs = 150, icdMs = 2300, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_HOLY }
				}
			}
		},
		[2] = {
			[15] = {
				power = "Cântico da Precisão Primordial",
				desc = "[Passivo] +4 Distance, +5% Dano Holy | [Ao acertar: 22% chance] Eco após 150ms de 44% do golpe em Holy (máx. 460; 50% PvP; Recarga: 2.3s)",
				stats = { distance = 4, holyPct = 5 },
				mechanics = {
					{ kind = "echo_strike", id = "i8854_t2_v15_echo", chance = 22, pctOfHit = 0.44, maxDmg = 460, delayMs = 150, icdMs = 2300, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_HOLY }
				}
			}
		},
		[3] = {
			[15] = {
				power = "Cântico da Precisão Astral",
				desc = "[Passivo] +5 Distance, +6% Dano Holy, +2% Chance Crítica | [Ao acertar: 22% chance] Eco após 150ms de 46% do golpe em Holy (máx. 485; 50% PvP; Recarga: 2.2s)",
				stats = { distance = 5, holyPct = 6, critChance = 2 },
				mechanics = {
					{ kind = "echo_strike", id = "i8854_t3_v15_echo", chance = 22, pctOfHit = 0.46, maxDmg = 485, delayMs = 150, icdMs = 2200, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_HOLY }
				}
			}
		}
		}
	},
	[30690] = { -- Bow of Destruction
		[16] = {
			power = "Arco do Bastião",
			desc = "[Passivo] +2 Distance | [Melee <=1 SQM] -5% Dano Recebido | [Ao acertar] +1 carga (máx. 3, dura 6.5s, mín. 0.9s/carga); na 3ª gera Barreira de 9% Max HP (máx. 750, dura 4.5s) (Recarga: 5.5s)",
			stats = { distance = 2, boxDefPct = 5 },
			mechanics = {
				{ kind = "charge", id = "i30690_v16_chg", trigger = "hit", maxStacks = 3, stackIcdMs = 900, durationMs = 6500, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 9, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[25522] = { -- Rift Bow
		[15] = {
			power = "Olho da Fenda",
			desc = "[Passivo] +3 Distance, +8% Pen. Armadura | [Ao acertar: 22% chance] Ricochete Holy em até 2 monstro(s) a 2 SQMs por 39% do golpe (máx. 344; Recarga: 1.7s)",
			stats = { distance = 3, armorPenPct = 8 },
			mechanics = {
				{ kind = "ricochet", id = "i25522_v15_ric", chance = 22, pctOfHit = 0.39, radius = 2, maxTargets = 2, maxDmg = 344, icdMs = 1700, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_HOLY }
			}
		},
		[16] = {
			power = "Arco da Fenda",
			desc = "[Passivo] +3 Distance, -1% Dano Recebido | [Ao acertar] Marca Sagrada (+8% dano Holy/Físico no alvo, dura 4s; Recarga: 3.5s) | [Ao acertar: 25% chance] Restaura +1% Max HP (Recarga: 2.2s)",
			stats = { distance = 3, reductionPct = 1 },
			mechanics = {
				{ kind = "elemental_mark", id = "i25522_v16_mrk", markKind = "holy", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HOLYDAMAGE },
				{ kind = "vital_leech_proc", id = "i25522_v16_vit", trigger = "hit", chance = 25, hpBelowPct = 100, healPctMaxHp = 1, icdMs = 2200, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[25523] = { -- Rift Crossbow
		[16] = {
			power = "Balestra Dimensional",
			desc = "[Passivo] +3 Distance, +5% Pen. Armadura, -2% Dano Recebido | [Ao acertar Gelo/Físico: 14% chance] Slow de -26% por 2.6s (Recarga: 1.8s)",
			stats = { distance = 3, armorPenPct = 5, reductionPct = 2, frostSlowChance = 14, frostSlowPct = 26 }
		}
	},
	[29058] = { -- Spectral Bolt
		[15] = {
			power = "Virote Espectral",
			desc = "[Passivo] +6% Dano Crítico, +10% Pen. Armadura | [Alvo >=4 SQMs] +11% Dano",
			stats = { critDamage = 6, armorPenPct = 10, sniperPct = 11 }
		}
	},
	[18304] = { -- Crystalline Arrow
		[15] = {
			power = "Estilhaço Prismático",
			desc = "[Passivo] +8% Pen. Armadura | [Ao acertar: 22% chance] Ricochete Físico em até 1 monstro(s) a 2 SQMs por 40% do golpe (máx. 380; Recarga: 1.6s)",
			stats = { armorPenPct = 8 },
			mechanics = {
				{ kind = "ricochet", id = "i18304_v15_ric", chance = 22, pctOfHit = 0.40, radius = 2, maxTargets = 1, maxDmg = 380, icdMs = 1600, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA, distEffect = CONST_ANI_CRYSTALLINEARROW }
			}
		}
	},
	[29057] = { -- Diamond Arrow
		[15] = {
			power = "Tempestade Diamante",
			desc = "[Passivo] +15% Dano em alvo com DoT, +9% Dano extra Holy em golpe Físico puro (50% PvP)",
			stats = { dotAmpPct = 15, holyProcPct = 9 }
		}
	},
	[8851] = { -- Royal Crossbow
		[16] = {
			power = "Virote Real",
			desc = "[Passivo] +2 Distance, +9% Pen. Armadura, +3% Dano Físico | [HP <=45%] -5% Dano Recebido",
			stats = { distance = 2, armorPenPct = 9, physicalPct = 3, lowHpDefPct = 5 }
		}
	},
	[8852] = { -- The Devileye
		[15] = {
			power = "Olho Purificado",
			desc = "[Passivo] +3% Chance Crítica, +14% Dano Crítico | [Alvo >=4 SQMs] +14% Dano | [Trade-off] +12% Dano Recebido",
			stats = { critChance = 3, critDamage = 14, sniperPct = 14, berserkTakenPct = 12 }
		},
		[16] = {
			power = "Mira Implacável",
			desc = "[Passivo] +3 Distance, +8% Pen. Armadura | [Ao acertar: 20% chance] Eco após 160ms de 24% do golpe em Físico (máx. 281; 50% PvP; Recarga: 2.4s)",
			stats = { distance = 3, armorPenPct = 8 },
			mechanics = {
				{ kind = "echo_strike", id = "i8852_v16_echo", chance = 20, pctOfHit = 0.24, maxDmg = 281, delayMs = 160, icdMs = 2400, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
			}
		}
	},
	[15643] = { -- Hive Bow
		[15] = {
			power = "Enxame Áureo",
			desc = "[Passivo] +2 Distance, +2% Dano Holy | [Ao acertar: 18% chance] Ricochete Holy em até 2 monstro(s) a 2 SQMs por 9% do golpe (máx. 90; Recarga: 1.8s) | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª cura aliado ferido em 4 SQMs (30 + 1.3x Distance; 70% solo) (Recarga: 5s)",
			stats = { distance = 2, holyPct = 2 },
			mechanics = {
				{ kind = "ricochet", id = "i15643_v15_ric", chance = 18, pctOfHit = 0.09, radius = 2, maxTargets = 2, maxDmg = 90, icdMs = 1800, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE },
				{ kind = "charge", id = "i15643_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "heal_pulse", baseDmg = 30, scaleStat = "distance", scaleMult = 1.3, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[22417] = { -- Umbral Bow
		[16] = {
			power = "Arco da Vigília",
			desc = "[Passivo] +2 Distance, -3% Dano Recebido, +7% Res. Death",
			stats = { distance = 2, reductionPct = 3, deathResPct = 7 }
		}
	},
	[16111] = { -- Thorn Spitter
		[15] = {
			power = "Espinho Vital",
			desc = "[Passivo] +2 Distance, +2% Life Leech, +2% Mana Leech | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 37 + 1.3x Distance (50% solo; Recarga: 4.5s)",
			stats = { distance = 2, lifeLeech = 2, manaLeech = 2 },
			mechanics = {
				{ kind = "ally_pulse", id = "i16111_v15_pls", trigger = "hit", healBase = 37, scaleStat = "distance", scaleMult = 1.3, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[30691] = { -- Crossbow of Destruction
		[16] = {
			power = "Besta da Destruição",
			desc = "[Passivo] +2 Distance, +2% Life Leech, +3% Eficácia de Curas | [Ao acertar com HP <=65%: 26% chance] Restaura +1% Max HP e +1% Max Mana (Recarga: 2.2s)",
			stats = { distance = 2, lifeLeech = 2, healAmpPct = 3 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "i30691_v16_vit", trigger = "hit", chance = 26, hpBelowPct = 65, healPctMaxHp = 1, manaPctMaxMana = 1, icdMs = 2200, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[22420] = { -- Umbral Crossbow
		[16] = {
			power = "Besta Umbral",
			desc = "[Passivo] +2 Distance, +2 Shielding | [Alvo <=1 SQM] +6% Dano",
			stats = { distance = 2, shielding = 2, closeRangePct = 6 }
		}
	},
	[18454] = { -- Mycological Bow
		[15] = {
			power = "Flecha Esporífera",
			desc = "[Passivo] +2 Distance, +6% Dano em alvo com DoT | [Ao acertar Terra/Físico: 15% chance] Veneno de 80/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { distance = 2, dotAmpPct = 6, poisonChance = 15, poisonDmg = 80 }
		}
	},
	[18453] = { -- Crystal Crossbow
		[15] = {
			power = "Disparo Cristalino",
			desc = "[Passivo] +2 Distance, +3% Chance Crítica, +2% Esquiva (Recarga global 1.2s)",
			stats = { distance = 2, critChance = 3, dodgePct = 2 }
		},
		[16] = {
			power = "Balestra de Cristal",
			desc = "[Passivo] +2 Distance, +2 Shielding, +5% Res. Gelo | [Ao atacar com HP <=75%] Barreira de 4% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { distance = 2, shielding = 2, iceResPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "i18453_v16_bar", trigger = "on_attack", durationMs = 4500, hpBelowPct = 75, pctMaxHp = 4, icdMs = 8000, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[21690] = { -- Triple Bolt Crossbow
		[15] = {
			power = "Saraivada Tripla",
			desc = "[Passivo] +2 Distance | [Ao acertar] +1 carga (máx. 3, dura 6.5s, mín. 0.8s/carga); na 3ª causa 195 + 1.5x Distance Físico no alvo (50% PvP) (Recarga: 4.2s)",
			stats = { distance = 2 },
			mechanics = {
				{ kind = "charge", id = "i21690_v15_chg", trigger = "hit", maxStacks = 3, stackIcdMs = 850, durationMs = 6500, climaxIcdMs = 4200, climaxType = "burst", baseDmg = 195, scaleStat = "distance", scaleMult = 1.5, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
			}
		},
		[16] = {
			power = "Disparo em Trinca",
			desc = "[Passivo] +2 Distance | [Alvo <=1 SQM] +7% Dano | [Ao acertar] +1 carga (máx. 3, dura 6.5s, mín. 0.8s/carga); na 3ª gera Barreira de 7% Max HP (máx. 750, dura 4.5s) (Recarga: 5.5s)",
			stats = { distance = 2, closeRangePct = 7 },
			mechanics = {
				{ kind = "charge", id = "i21690_v16_chg", trigger = "hit", maxStacks = 3, stackIcdMs = 850, durationMs = 6500, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 7, effect = CONST_ME_BLOCKHIT }
			}
		}
	},
	[8855] = { -- Composite Hornbow
		[15] = {
			power = "Arco Composto",
			desc = "[Passivo] +2 Distance, +8 Velocidade | [Alvo >=4 SQMs] +10% Dano",
			stats = { distance = 2, speed = 8, sniperPct = 10 }
		}
	},
	[6529] = { -- Infernal Bolt
		[15] = {
			power = "Virote Infernal",
			desc = "[Passivo] +2 Distance, +3% Chance Crítica | [Alvo >=4 SQMs] +8% Dano",
			stats = { distance = 2, critChance = 3, sniperPct = 8 }
		}
	},
	[8857] = { -- Silkweaver Bow
		[15] = {
			power = "Teia Veloz",
			desc = "[Passivo] +2 Distance, +13 Velocidade, +2% Esquiva (Recarga global 1.2s)",
			stats = { distance = 2, speed = 13, dodgePct = 2 }
		},
		[16] = {
			power = "Arco de Seda",
			desc = "[Passivo] +2 Distance, +2% Esquiva (Recarga global 1.2s) | [Ao esquivar] +22 Velocidade (7.5s), +2% Max Mana (Recarga: 2s)",
			stats = { distance = 2, dodgePct = 2 },
			mechanics = {
				{ kind = "dodge_react", id = "i8857_v16_ddg", manaGainPct = 2, hasteSpeed = 22, hasteMs = 7500, icdMs = 2000 }
			}
		}
	},
	[18435] = { -- Prismatic Bolt
		[15] = {
			power = "Virote Prismático",
			desc = "[Passivo] +2 Distance, +5% Dano Energia | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 85 Energia (Recarga: 1.6s)",
			stats = { distance = 2, energyPct = 5, chainShockChance = 12, chainShockDmg = 85 }
		}
	},
	[7368] = { -- Assassin Star
		[15] = {
			power = "Estrela Sagrada",
			desc = "[Passivo] +2 Distance, +5% Dano extra Holy em golpe Físico puro (50% PvP), +2% Esquiva (Recarga global 1.2s)",
			stats = { distance = 2, holyProcPct = 5, dodgePct = 2 }
		},
		[16] = {
			power = "Reflexo de Lâmina",
			desc = "[Passivo] +2 Distance, +2% Esquiva (Recarga global 1.2s) | [Ao esquivar] contra-ataque Holy (156 + 1.2x Distance <=6 SQMs; 50% PvP) (Recarga: 2s)",
			stats = { distance = 2, dodgePct = 2 },
			mechanics = {
				{ kind = "dodge_react", id = "i7368_v16_ddg", counterDmg = 156, scaleStat = "distance", scaleMult = 1.2, icdMs = 2000, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_HOLY }
			}
		}
	},
	[15644] = { -- Ornate Crossbow
		[15] = {
			power = "Besta Ornamentada",
			desc = "[Passivo] +2 Distance, +9% Pen. Armadura, +4% Dano Holy",
			stats = { distance = 2, armorPenPct = 9, holyPct = 4 }
		}
	},
	[8853] = { -- The Ironworker
		[15] = {
			power = "Ferro Pesado",
			desc = "[Passivo] +2 Distance, +11% Pen. Armadura, +4% Dano em alvo <=40% HP",
			stats = { distance = 2, armorPenPct = 11, executePct = 4 }
		}
	},
	[8850] = { -- Chain Bolter
		[15] = {
			power = "Disparo em Cadeia",
			desc = "[Passivo] +2 Distance | [Alvo <=1 SQM] +6% Dano | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 95 Energia (Recarga: 1.6s)",
			stats = { distance = 2, closeRangePct = 6, chainShockChance = 12, chainShockDmg = 95 }
		}
	},
	[5803] = { -- Arbalest
		[15] = {
			power = "Arbaleste Real",
			desc = "[Passivo] +2 Distance, +7% Dano Crítico | [Alvo >=4 SQMs] +8% Dano",
			stats = { distance = 2, critDamage = 7, sniperPct = 8 }
		},
		[16] = {
			power = "Arbaleste Tática",
			desc = "[Passivo] +2 Distance, +9% Pen. Armadura, -3% Dano Recebido",
			stats = { distance = 2, armorPenPct = 9, reductionPct = 3 }
		}
	},
	[29036] = { -- Leaf Star
		[16] = {
			power = "Estrela Silvestre",
			desc = "[Passivo] +2 Shielding, +6% Eficácia de Curas, +11% Res. Terra",
			stats = { shielding = 2, healAmpPct = 6, earthResPct = 11 }
		}
	},
	[23529] = { -- Glooth Spear
		[16] = {
			power = "Lança de Glooth",
			desc = "[Passivo] +2 Shielding | [Alvo <=1 SQM] +12% Dano | [Ao usar poção] +365 HP (Recarga: 8s)",
			stats = { shielding = 2, closeRangePct = 12, potionExtraHp = 365 }
		}
	},
	[7367] = { -- Enchanted Spear
		[15] = {
			power = "Lança Consagrada",
			desc = "[Passivo] +24 Mana/s, +8% Dano Holy, +6% Dano extra Holy em golpe Físico puro (50% PvP)",
			stats = { manaRegen = 24, holyPct = 8, holyProcPct = 6 }
		},
		[16] = {
			power = "Lança Sentinelar",
			desc = "[Passivo] +2 Shielding, -3% Dano Recebido | [HP <=45%] -6% Dano Recebido",
			stats = { shielding = 2, reductionPct = 3, lowHpDefPct = 6 }
		}
	},
	[7365] = { -- Onyx Arrow
		[15] = {
			power = "Flecha de Ônix",
			desc = "[Passivo] +3% Chance Crítica, +5% Dano Death | [Alvo >=4 SQMs] +7% Dano",
			stats = { critChance = 3, deathPct = 5, sniperPct = 7 }
		}
	},
	[15648] = { -- Tarsal Arrow
		[15] = {
			power = "Flecha Tarsal",
			desc = "[Passivo] +3% Chance Crítica, +9% Pen. Armadura | [Alvo >=4 SQMs] +8% Dano",
			stats = { critChance = 3, armorPenPct = 9, sniperPct = 8 }
		}
	},
	[7438] = { -- Elvish Bow
		[15] = {
			power = "Arco Élfico",
			desc = "[Passivo] +2 Distance, +2% Esquiva (Recarga global 1.2s) | [Alvo >=4 SQMs] +8% Dano",
			stats = { distance = 2, dodgePct = 2, sniperPct = 8 }
		}
	},
	[21696] = { -- Icicle Bow
		[15] = {
			power = "Arco de Gelo",
			desc = "[Passivo] +2 Distance, +7% Dano Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { distance = 2, icePct = 7, frostSlowChance = 14, frostSlowPct = 28 }
		}
	},
	-- === ESCUDOS & SPELLBOOKS ===
	[22424] = { -- Umbral Master Spellbook (Multi-Tier: T1 + T2)
		tiers = {
		[1] = {
			[12] = {
				power = "Códice Umbral",
				desc = "[Passivo] +2 ML, +5% Dano Death | [Sob Utamo Vita] -8% Dano Recebido",
				stats = { ml = 2, deathPct = 5, manaShieldEffPct = 8 }
			},
			[14] = {
				power = "Códice do Inverno",
				desc = "[Passivo] +2 ML, +105 Max HP, +5% Dano Gelo | [Ao acertar: 18% chance] Eco após 160ms de 36% do golpe em Gelo (máx. 420; 50% PvP; Recarga: 2.4s)",
				stats = { ml = 2, maxHp = 105, icePct = 5, frostSlowChance = 14, frostSlowPct = 28 },
				mechanics = {
					{ kind = "echo_strike", id = "i22424_v14_echo", chance = 18, pctOfHit = 0.36, maxDmg = 420, delayMs = 160, icdMs = 2400, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK, distEffect = CONST_ANI_ICE }
				}
			},
			[19] = {
				power = "Grimório Umbral Tempestuoso",
				desc = "[Passivo] +3 ML, +5% Dano Energia, +120 Mana Máx. | [Ao atacar com Mana <=80%] Restaura +72 Mana (Recarga: 2.4s)",
				stats = { ml = 3, energyPct = 5, maxMana = 120 },
				mechanics = {
					{ kind = "mana_refund", id = "i22424_v19_mrf", trigger = "attack", maxManaBelowPct = 80, refundMana = 72, icdMs = 2400, effect = CONST_ME_ENERGYHIT }
				}
			}
		},
		[2] = {
			[12] = {
				power = "Códice Umbral Primordial",
				desc = "[Passivo] +3 ML, +6% Dano Death | [Sob Utamo Vita] -10% Dano Recebido e restaura +100 Mana ao sofrer golpe (Recarga: 2.5s)",
				stats = { ml = 3, deathPct = 6, manaShieldEffPct = 10 },
				mechanics = {
					{ kind = "mana_shield_absorb", id = "i22424_t2_v12_msa", manaRestore = 100, icdMs = 2500, effect = CONST_ME_MAGIC_BLUE }
				}
			},
			[14] = {
				power = "Códice do Inverno Primordial",
				desc = "[Passivo] +3 ML, +150 Max HP, +6% Dano Gelo | [16% chance] Slow -28% | [Ao acertar: 18% chance] Eco Gelo de 38% (máx. 440; Recarga: 2.4s)",
				stats = { ml = 3, maxHp = 150, icePct = 6, frostSlowChance = 16, frostSlowPct = 28 },
				mechanics = {
					{ kind = "echo_strike", id = "i22424_t2_v14_echo", chance = 18, pctOfHit = 0.38, maxDmg = 440, delayMs = 150, icdMs = 2400, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK, distEffect = CONST_ANI_ICE }
				}
			},
			[19] = {
				power = "Grimório Umbral Tempestuoso Primordial",
				desc = "[Passivo] +4 ML, +6% Dano Energia, +180 Max Mana | [Ao atacar com Mana <=85%] Restaura +100 Mana (Recarga: 2.2s)",
				stats = { ml = 4, energyPct = 6, maxMana = 180 },
				mechanics = {
					{ kind = "mana_refund", id = "i22424_t2_v19_mrf", trigger = "attack", maxManaBelowPct = 85, refundMana = 100, icdMs = 2200, effect = CONST_ME_ENERGYHIT }
				}
			}
		}
		}
	},
	[8918] = { -- Spellbook of Dark Mysteries
		[12] = {
			power = "Páginas Proibidas",
			desc = "[Passivo] +2 ML | [Sob Utamo Vita] -10% Dano Recebido | [Ao sofrer golpe sob Utamo Vita] +47 Mana (Recarga: 2.5s)",
			stats = { ml = 2, manaShieldEffPct = 10 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "i8918_v12_msa", manaRestore = 47, icdMs = 2500, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Compêndio dos Mistérios",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +4% Mana Leech | [Mana >=70%] +5% Dano",
			stats = { ml = 2, energyPct = 4, manaLeech = 4, highManaDmgPct = 5 }
		}
	},
	[12647] = { -- Snake God's Wristguard
		[13] = {
			power = "Bracelete Ofídico",
			desc = "[Passivo] +1 ML, +13% Dano em alvo com DoT | [Ao acertar Terra/Físico: 16% chance] Veneno de 95/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, dotAmpPct = 13, poisonChance = 16, poisonDmg = 95 }
		}
	},
	[16112] = { -- Spellbook of Ancient Arcana (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[11] = {
				power = "Tomo Primordial",
				desc = "[Passivo] +2 ML, +6% Dano Fogo | [Mana >=70%] +8% Dano",
				stats = { ml = 2, firePct = 6, highManaDmgPct = 8 }
			},
			[12] = {
				power = "Cifra do Abismo",
				desc = "[Passivo] +2 ML | [Sob Utamo Vita] -10% Dano Recebido | [Ao sofrer golpe sob Utamo Vita] +4% Max HP (Recarga: 2.8s)",
				stats = { ml = 2, manaShieldEffPct = 10 },
				mechanics = {
					{ kind = "mana_shield_absorb", id = "i16112_v12_msa", healHpPct = 4, icdMs = 2800, effect = CONST_ME_MAGIC_BLUE }
				}
			},
			[13] = {
				power = "Grimório da Floresta",
				desc = "[Passivo] +2 ML, +1% Eficácia de Curas, +19% Res. Terra",
				stats = { ml = 2, healAmpPct = 1, earthResPct = 19 }
			},
			[19] = {
				power = "Tomo Arcano da Tormenta",
				desc = "[Passivo] +2 ML, +6% Dano Energia | [Mana >=70%] +6% Dano | [Sob Utamo Vita] -6% Dano Recebido",
				stats = { ml = 2, energyPct = 6, highManaDmgPct = 6, manaShieldEffPct = 6 }
			}
		},
		[2] = {
			[11] = {
				power = "Tomo Primordial Aprimorado",
				desc = "[Passivo] +2 ML, +6% Dano Fogo | [Mana >=70%] +9% Dano | [Ao acertar: 18% chance] Eco Fogo de 30% (máx. 370; 50% PvP; Recarga: 2.6s)",
				stats = { ml = 2, firePct = 6, highManaDmgPct = 9 },
				mechanics = {
					{ kind = "echo_strike", id = "i16112_t2_v11_echo", chance = 18, pctOfHit = 0.3, maxDmg = 370, delayMs = 150, icdMs = 2600, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
				}
			},
			[12] = {
				power = "Cifra do Abismo Primordial",
				desc = "[Passivo] +2 ML | [Sob Utamo Vita] -12% Dano Recebido e restaura +4% Max HP + 90 Mana ao sofrer golpe (Recarga: 2.6s)",
				stats = { ml = 2, manaShieldEffPct = 12 },
				mechanics = {
					{ kind = "mana_shield_absorb", id = "i16112_t2_v12_msa", healHpPct = 4, manaRestore = 90, icdMs = 2600, effect = CONST_ME_MAGIC_BLUE }
				}
			},
			[13] = {
				power = "Grimório da Floresta Primordial",
				desc = "[Passivo] +2 ML, +4% Eficácia de Curas, +19% Res. Terra | [Ao atacar: 18% chance] Barreira de 250 HP (Recarga: 5s)",
				stats = { ml = 2, healAmpPct = 4, earthResPct = 19 },
				mechanics = {
					{ kind = "barrier", id = "i16112_t2_v13_bar", trigger = "on_attack", chance = 18, flatAmount = 250, durationMs = 4000, icdMs = 5000, effect = CONST_ME_MAGIC_GREEN }
				}
			},
			[19] = {
				power = "Tomo Arcano da Tormenta Primordial",
				desc = "[Passivo] +2 ML, +6% Dano Energia | [Mana >=70%] +7% Dano | [Sob Utamo Vita] -7% Dano Recebido",
				stats = { ml = 2, energyPct = 6, highManaDmgPct = 7, manaShieldEffPct = 7 }
			}
		},
		[3] = {
			[11] = {
				power = "Tomo Primordial Astral",
				desc = "[Passivo] +3 ML, +7% Dano Fogo | [Mana >=70%] +10% Dano | [Ao acertar: 18% chance] Eco Fogo de 35% (máx. 440; 50% PvP; Recarga: 2.5s)",
				stats = { ml = 3, firePct = 7, highManaDmgPct = 10 },
				mechanics = {
					{ kind = "echo_strike", id = "i16112_t3_v11_echo", chance = 18, pctOfHit = 0.35, maxDmg = 440, delayMs = 150, icdMs = 2500, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
				}
			},
			[12] = {
				power = "Cifra do Abismo Astral",
				desc = "[Passivo] +3 ML, +4% Dano Death | [Sob Utamo Vita] -14% Dano Recebido e restaura +5% Max HP + 120 Mana ao sofrer golpe (Recarga: 2.4s)",
				stats = { ml = 3, deathPct = 4, manaShieldEffPct = 14 },
				mechanics = {
					{ kind = "mana_shield_absorb", id = "i16112_t3_v12_msa", healHpPct = 5, manaRestore = 120, icdMs = 2400, effect = CONST_ME_MORTAREA }
				}
			},
			[13] = {
				power = "Grimório da Floresta Astral",
				desc = "[Passivo] +3 ML, +6% Eficácia de Curas, +4% Dano Terra, +19% Res. Terra | [Ao atacar: 18% chance] Barreira de 310 HP (Recarga: 4.8s)",
				stats = { ml = 3, healAmpPct = 6, earthPct = 4, earthResPct = 19 },
				mechanics = {
					{ kind = "barrier", id = "i16112_t3_v13_bar", trigger = "on_attack", chance = 18, flatAmount = 310, durationMs = 4500, icdMs = 4800, effect = CONST_ME_MAGIC_GREEN }
				}
			},
			[19] = {
				power = "Tomo Arcano da Tormenta Astral",
				desc = "[Passivo] +3 ML, +7% Dano Energia | [Mana >=70%] +8% Dano | [Sob Utamo Vita] -8% Dano Recebido | [Ao acertar] +1 carga (4ª explode Energia 3x3: 135 + 1.35x ML; Recarga: 4.5s)",
				stats = { ml = 3, energyPct = 7, highManaDmgPct = 8, manaShieldEffPct = 8 },
				mechanics = {
					{ kind = "charge", id = "i16112_t3_v19_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 135, scaleStat = "ml", scaleMult = 1.35, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA }
				}
			}
		}
		}
	},
	[18401] = { -- Spellbook of Vigilance
		[13] = {
			power = "Vigília da Clareira",
			desc = "[Passivo] +1 ML, -4% Dano Recebido | [Ao curar] +1 carga (máx. 3, dura 7s, mín. 0.9s/carga); na 3ª gera Barreira de 12% Max HP (máx. 750, dura 4.5s) (Recarga: 6s)",
			stats = { ml = 1, reductionPct = 4 },
			mechanics = {
				{ kind = "charge", id = "i18401_v13_chg", trigger = "heal", maxStacks = 3, stackIcdMs = 900, durationMs = 7000, climaxIcdMs = 6000, climaxType = "barrier", barrierPct = 12, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Vigília Glacial",
			desc = "[Passivo] +1 ML | [HP <=45%] -10% Dano Recebido | [Ao sofrer golpe >=4% Max HP] Barreira de 12% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { ml = 1, lowHpDefPct = 10 },
			mechanics = {
				{ kind = "barrier", id = "i18401_v14_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 12, icdMs = 8000, effect = CONST_ME_ICETORNADO }
			}
		}
	},
	[15413] = { -- Ornate Shield
		[17] = {
			power = "Muralha Carmesim",
			desc = "[Passivo] +3 Shielding, -2% Dano Recebido | [HP <=50%] +3% Dano | [Ao sofrer golpe >=4% Max HP] Barreira de 4% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { shielding = 3, reductionPct = 2, lowHpOffPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i15413_v17_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 4, icdMs = 8000, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Égide da Vanguarda",
			desc = "[Passivo] +2 Shielding | [Melee <=1 SQM] -8% Dano Recebido | [Ao sofrer golpe] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª gera Barreira de 11% Max HP (máx. 750, dura 4.5s) (Recarga: 6s)",
			stats = { shielding = 2, boxDefPct = 8 },
			mechanics = {
				{ kind = "charge", id = "i15413_v18_chg", trigger = "hurt", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 6000, climaxType = "barrier", barrierPct = 11, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[12644] = { -- Shield of Corruption (Multi-Tier: T1 + T2)
		tiers = {
		[1] = {
			[17] = {
				power = "Baluarte Sanguinário",
				desc = "[Passivo] +2 Sword, +2 Shielding, +5% Dano em alvo com DoT | [Ao acertar Físico: 14% chance] Sangramento de 50/s por 3s (50% PvP; Recarga: 1.6s)",
				stats = { sword = 2, shielding = 2, dotAmpPct = 5, bleedChance = 14, bleedDmg = 50 }
			}
		},
		[2] = {
			[17] = {
				power = "Baluarte Sanguinário Primordial",
				desc = "[Passivo] +3 Sword, +2 Shielding, +7% Dano vs DoT | [16% chance] Sangramento 85/s | [Ao acertar: 18% chance] Eco Físico de 32% (máx. 390; Recarga: 2.6s)",
				stats = { sword = 3, shielding = 2, dotAmpPct = 7, bleedChance = 16, bleedDmg = 85 },
				mechanics = {
					{ kind = "echo_strike", id = "i12644_t2_v17_echo", chance = 18, pctOfHit = 0.32, maxDmg = 390, delayMs = 150, icdMs = 2600, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
				}
			}
		}
		}
	},
	[2514] = { -- Mastermind Shield (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[18] = {
				power = "Bastião Estrategista",
				desc = "[Passivo] +2 Shielding, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Holy (34 + 2.2x Shielding; 50% PvP; Recarga: 2s)",
				stats = { shielding = 2, reflectPct = 4 },
				mechanics = {
					{ kind = "shield_counter", id = "i2514_v18_cnt", baseDmg = 34, scaleStat = "shielding", scaleMult = 2.2, icdMs = 2000, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
				}
			}
		},
		[2] = {
			[18] = {
				power = "Bastião Estrategista Primordial",
				desc = "[Passivo] +3 Shielding, 5% Reflexão Holy <=2 SQMs, -2% Dano Recebido | [Contragolpe Físico <=2 SQMs] Holy (80 + 2.2x Shielding) + 90 HP (50% PvP; Recarga: 2s)",
				stats = { shielding = 3, reflectPct = 5, reductionPct = 2 },
				mechanics = {
					{ kind = "shield_counter", id = "i2514_t2_v18_cnt", baseDmg = 80, scaleStat = "shielding", scaleMult = 2.2, healSelf = 90, icdMs = 2000, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
				}
			}
		},
		[3] = {
			[18] = {
				power = "Bastião Estrategista Astral",
				desc = "[Passivo] +3 Shielding, 6% Reflexão Holy <=2 SQMs, -3% Dano Recebido, +160 Max HP | [Contragolpe Físico <=2 SQMs] Holy (115 + 2.3x Shielding) + 120 HP (50% PvP; Recarga: 2s)",
				stats = { shielding = 3, reflectPct = 6, reductionPct = 3, maxHp = 160 },
				mechanics = {
					{ kind = "shield_counter", id = "i2514_t3_v18_cnt", baseDmg = 115, scaleStat = "shielding", scaleMult = 2.3, healSelf = 120, icdMs = 2000, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
				}
			}
		}
		}
	},
	[25414] = { -- Death Gaze
		[16] = {
			power = "Olhar Sentinela",
			desc = "[Passivo] +3 Shielding, +4% Dano Holy | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Holy (65 + 1.6x Shielding; cura +95 HP; 50% PvP; Recarga: 2.2s)",
			stats = { shielding = 3, holyPct = 4 },
			mechanics = {
				{ kind = "shield_counter", id = "i25414_v16_cnt", baseDmg = 65, scaleStat = "shielding", scaleMult = 1.6, healSelf = 95, icdMs = 2200, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[18] = {
			power = "Égide Sombria",
			desc = "[Passivo] +2 Shielding | [HP <=45%] -8% Dano Recebido | [Ao sofrer golpe] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Holy 3x3 (133 + 2.2x Shielding no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 5.5s)",
			stats = { shielding = 2, lowHpDefPct = 8 },
			mechanics = {
				{ kind = "charge", id = "i25414_v18_chg", trigger = "hurt", maxStacks = 4, stackIcdMs = 750, durationMs = 6500, climaxIcdMs = 5500, climaxType = "area_burst", baseDmg = 133, scaleStat = "shielding", scaleMult = 2.2, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[15491] = { -- Carapace Shield
		[18] = {
			power = "Carapaça Soberana",
			desc = "[Passivo] +2 Shielding, -2% Dano Recebido, 2% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Holy (11 + 2.2x Shielding; aplica -25% Slow (2.2s); 50% PvP; Recarga: 2.4s)",
			stats = { shielding = 2, reductionPct = 2, reflectPct = 2 },
			mechanics = {
				{ kind = "shield_counter", id = "i15491_v18_cnt", baseDmg = 11, scaleStat = "shielding", scaleMult = 2.2, applySlow = true, icdMs = 2400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[2542] = { -- Tempest Shield (Multi-Tier: T1 + T3)
		tiers = {
		[1] = {
			[16] = {
				power = "Escudo da Tempestade",
				desc = "[Passivo] +3 Shielding, +2% Esquiva (Recarga global 1.2s) | [Ao esquivar] contra-ataque Energia (137 + 2x Shielding <=6 SQMs; 50% PvP) (Recarga: 2s)",
				stats = { shielding = 3, dodgePct = 2 },
				mechanics = {
					{ kind = "dodge_react", id = "i2542_v16_ddg", counterDmg = 137, scaleStat = "shielding", scaleMult = 2, icdMs = 2000, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT, distEffect = CONST_ANI_ENERGY }
				}
			},
			[18] = {
				power = "Baluarte Tempestuoso",
				desc = "[Passivo] +2 Shielding | [Melee <=1 SQM] -6% Dano Recebido | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Energia (61 + 2.1x Shielding; 50% PvP; Recarga: 2s)",
				stats = { shielding = 2, boxDefPct = 6 },
				mechanics = {
					{ kind = "shield_counter", id = "i2542_v18_cnt", baseDmg = 61, scaleStat = "shielding", scaleMult = 2.1, icdMs = 2000, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
				}
			},
			[19] = {
				power = "Égide Tempestuosa",
				desc = "[Passivo] +2 ML, +5% Dano Energia, -3% Dano Recebido | [Sob Utamo Vita] Ao sofrer golpe restaura +48 Mana (Recarga: 2.5s)",
				stats = { ml = 2, energyPct = 5, reductionPct = 3 },
				mechanics = {
					{ kind = "mana_shield_absorb", id = "i2542_v19_msa", manaRestore = 48, icdMs = 2500, effect = CONST_ME_ENERGYHIT }
				}
			}
		},
		[3] = {
			[16] = {
				power = "Escudo da Tempestade Astral",
				desc = "[Passivo] +4 Shielding, +3% Esquiva, +3% Dano Crítico | [Ao esquivar] Contra-ataque Energia (160 + 2.1x Shielding <=6 SQMs; 50% PvP; Recarga: 2s)",
				stats = { shielding = 4, dodgePct = 3, critDamage = 3 },
				mechanics = {
					{ kind = "dodge_react", id = "i2542_t3_v16_ddg", counterDmg = 160, scaleStat = "shielding", scaleMult = 2.1, icdMs = 2000, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT, distEffect = CONST_ANI_ENERGY }
				}
			},
			[18] = {
				power = "Baluarte Tempestuoso Astral",
				desc = "[Passivo] +3 Shielding, -3% Dano Recebido | [Melee <=1 SQM] -7% Dano Recebido | [Contragolpe <=2 SQMs] Energia (120 + 2.2x Shielding) + 110 HP (Recarga: 2.2s)",
				stats = { shielding = 3, reductionPct = 3, boxDefPct = 7 },
				mechanics = {
					{ kind = "shield_counter", id = "i2542_t3_v18_cnt", baseDmg = 120, scaleStat = "shielding", scaleMult = 2.2, healSelf = 110, icdMs = 2200, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
				}
			},
			[19] = {
				power = "Égide Tempestuosa Astral",
				desc = "[Passivo] +3 ML, +6% Dano Energia, -4% Dano Recebido | [Sob Utamo Vita] Ao sofrer golpe restaura +110 Mana (Recarga: 2.2s)",
				stats = { ml = 3, energyPct = 6, reductionPct = 4 },
				mechanics = {
					{ kind = "mana_shield_absorb", id = "i2542_t3_v19_msa", manaRestore = 110, icdMs = 2200, effect = CONST_ME_ENERGYHIT }
				}
			}
		}
		}
	},
	[25382] = { -- Rift Shield
		[17] = {
			power = "Aparo da Fenda",
			desc = "[Passivo] +3 Shielding, +4% Chance Crítica | [HP <=50%] +15% Dano | [Trade-off] +12% Dano Recebido",
			stats = { shielding = 3, critChance = 4, lowHpOffPct = 15, berserkTakenPct = 12 }
		},
		[18] = {
			power = "Égide Planar",
			desc = "[Passivo] +3 Shielding, +7% Res. Death | [Ao sofrer golpe >=4% Max HP] Barreira de 6% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { shielding = 3, deathResPct = 7 },
			mechanics = {
				{ kind = "barrier", id = "i25382_v18_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 6, icdMs = 8000, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[2522] = { -- Great Shield (Multi-Tier: T1 + T3)
		tiers = {
		[1] = {
			[18] = {
				power = "Colosso Ancestral",
				desc = "[Passivo] +2 Shielding, +158 Max HP, +5% Dano Holy, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP)",
				stats = { shielding = 2, maxHp = 158, holyPct = 5, reflectPct = 4 }
			}
		},
		[3] = {
			[18] = {
				power = "Colosso Ancestral Astral",
				desc = "[Passivo] +3 Shielding, +240 Max HP, -3% Dano Recebido, +6% Dano Holy, +5% Reflexão Holy | [Contragolpe Físico <=2 SQMs] Holy (125 + 1.3x Shielding) + 110 HP (50% PvP; Recarga: 3s)",
				stats = { shielding = 3, maxHp = 240, reductionPct = 3, holyPct = 6, reflectPct = 5 },
				mechanics = {
					{ kind = "shield_counter", id = "i2522_t3_v18_cnt", baseDmg = 125, scaleStat = "shielding", scaleMult = 1.3, healSelf = 110, icdMs = 3000, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
				}
			}
		}
		}
	},
	[23546] = { -- Mino Shield
		[18] = {
			power = "Baluarte do Touro",
			desc = "[Passivo] +3 Shielding, +2% Eficácia de Curas | [Ao sofrer golpe >=12% Max HP deixando HP <=28%] -35% Dano do golpe, limpa Sangramento/Slow e Barreira de 3% Max HP (máx. 750, dura 4.5s; Recarga: 50s)",
			stats = { shielding = 3, healAmpPct = 2 },
			mechanics = {
				{ kind = "last_stand", id = "i23546_v18_ls", thresholdPct = 28, hitMitigatePct = 35, cleanse = true, barrierPct = 3, icdMs = 50000, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[2520] = { -- Demon Shield
		[11] = {
			power = "Égide Infernal",
			desc = "[Passivo] +2 ML, -2% Dano Recebido, +6% Res. Fogo | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Fogo (47 + 1.6x ML; 50% PvP; Recarga: 2.2s)",
			stats = { ml = 2, reductionPct = 2, fireResPct = 6 },
			mechanics = {
				{ kind = "shield_counter", id = "i2520_v11_cnt", baseDmg = 47, scaleStat = "ml", scaleMult = 1.6, icdMs = 2200, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_HITBYFIRE }
			}
		},
		[18] = {
			power = "Bastião Demoníaco",
			desc = "[Passivo] +2 Shielding, -3% Dano Recebido, +4% Res. Fogo | [Melee <=1 SQM] -4% Dano Recebido",
			stats = { shielding = 2, reductionPct = 3, boxDefPct = 4, fireResPct = 4 }
		}
	},
	[8902] = { -- Spellbook of Mind Control
		[12] = {
			power = "Domínio Psíquico",
			desc = "[Passivo] +2 ML, 2% do dano Death/Energia em Mana (50% PvP) | [Sob Utamo Vita] -5% Dano Recebido | [Ao atacar com Mana <=60%] Restaura +42 Mana (Recarga: 2.4s)",
			stats = { ml = 2, siphonManaPct = 2, manaShieldEffPct = 5 },
			mechanics = {
				{ kind = "mana_refund", id = "i8902_v12_mrf", trigger = "attack", maxManaBelowPct = 60, refundMana = 42, icdMs = 2400, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[13] = {
			power = "Tomo da Simbiose",
			desc = "[Passivo] +2 ML, +1% Eficácia de Curas, +11% Dano em alvo com DoT, +7% Dano em alvo com Slow",
			stats = { ml = 2, healAmpPct = 1, dotAmpPct = 11, ccAmpPct = 7 }
		},
		[19] = {
			power = "Códice da Ressonância",
			desc = "[Passivo] +1 ML, +4% Dano Energia | [Ao acertar] Marca Voltaica (+7% dano Energia, 4s; Recarga: 3.5s)",
			stats = { ml = 1, energyPct = 4 },
			mechanics = {
				{ kind = "elemental_mark", id = "i8902_v19_mrk", markKind = "volt", bonusPct = 7, durationSec = 4, icdMs = 3500, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[18410] = { -- Prismatic Shield
		[17] = {
			power = "Refração Cortante",
			desc = "[Passivo] +2 Shielding, +2% Chance Crítica, +2% Esquiva (Recarga global 1.2s) | [Ao esquivar] Barreira de 5% Max HP (teto 15% HP/750, dura 4s; Recarga: 7s)",
			stats = { shielding = 2, critChance = 2, dodgePct = 2 },
			mechanics = {
				{ kind = "barrier", id = "i18410_v17_bar", trigger = "on_dodge", durationMs = 4000, pctMaxHp = 5, icdMs = 7000, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[18] = {
			power = "Prisma Sagrado",
			desc = "[Passivo] +2 Shielding, -2% Dano Recebido, 2% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Ao sofrer golpe] +1 carga (máx. 3, dura 6.5s, mín. 0.8s/carga); na 3ª gera Barreira de 3% Max HP (máx. 750, dura 4.5s) (Recarga: 5.5s)",
			stats = { shielding = 2, reductionPct = 2, reflectPct = 2 },
			mechanics = {
				{ kind = "charge", id = "i18410_v18_chg", trigger = "hurt", maxStacks = 3, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 3, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[2175] = { -- Spellbook
		[11] = {
			power = "Caderno de Cinzas",
			desc = "[Passivo] +1 ML, +26 Mana/s, +6% Dano Fogo | [Mana >=70%] +7% Dano",
			stats = { ml = 1, manaRegen = 26, firePct = 6, highManaDmgPct = 7 }
		},
		[14] = {
			power = "Caderno de Geada",
			desc = "[Passivo] +1 ML, +26 Mana/s, +4% Dano Gelo, +7% Dano em alvo com Slow",
			stats = { ml = 1, manaRegen = 26, icePct = 4, ccAmpPct = 7 }
		},
		[19] = {
			power = "Tomo Inicial das Nuvens",
			desc = "[Passivo] +1 ML, +3% Dano Energia, +80 Mana Máx., +10 Mana/s",
			stats = { ml = 1, energyPct = 3, maxMana = 80, manaRegen = 10 }
		}
	},
	[15411] = { -- Depth Scutum
		[14] = {
			power = "Escudo das Profundezas",
			desc = "[Passivo] +2 ML, +5% Dano Gelo, +8% Res. Gelo | [Sob Utamo Vita] -6% Dano Recebido",
			stats = { ml = 2, icePct = 5, manaShieldEffPct = 6, iceResPct = 8 }
		}
	},
	[25411] = { -- Book of Lies
		[12] = {
			power = "Tomo da Ilusão",
			desc = "[Passivo] +2 ML, +3% Esquiva (Recarga global 1.2s) | [Sob Utamo Vita] -5% Dano Recebido | [Ao esquivar] +24 Velocidade (7.5s), +2% Max Mana (Recarga: 2s)",
			stats = { ml = 2, manaShieldEffPct = 5, dodgePct = 3 },
			mechanics = {
				{ kind = "dodge_react", id = "i25411_v12_ddg", manaGainPct = 2, hasteSpeed = 24, hasteMs = 7500, icdMs = 2000 }
			}
		},
		[14] = {
			power = "Espelho de Mentiras",
			desc = "[Passivo] +2 ML, +3% Dano Gelo, +3% Esquiva (Recarga global 1.2s) | [Ao esquivar] Barreira de 5% Max HP (teto 15% HP/750, dura 4s; Recarga: 7s)",
			stats = { ml = 2, icePct = 3, dodgePct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i25411_v14_bar", trigger = "on_dodge", durationMs = 4000, pctMaxHp = 5, icdMs = 7000, effect = CONST_ME_ICETORNADO }
			}
		},
		[19] = {
			power = "Livro do Relâmpago Oculto",
			desc = "[Passivo] +2 ML, +3% Chance Crítica, +5% Dano Energia | [Ao acertar Energia/Físico: 12% chance] Arco em até 2 monstros por 75 Energia (Recarga: 1.6s)",
			stats = { ml = 2, critChance = 3, energyPct = 5, chainShockChance = 12, chainShockDmg = 75 }
		}
	},
	[2539] = { -- Phoenix Shield
		[11] = {
			power = "Plumagem da Fênix",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +7% Res. Fogo | [Ao sofrer golpe >=12% Max HP deixando HP <=26%] -30% Dano do golpe, limpa Sangramento/Slow e Barreira de 8% Max HP (máx. 750, dura 4.5s; Recarga: 50s)",
			stats = { ml = 2, firePct = 4, fireResPct = 7 },
			mechanics = {
				{ kind = "last_stand", id = "i2539_v11_ls", thresholdPct = 26, hitMitigatePct = 30, cleanse = true, barrierPct = 8, icdMs = 50000, effect = CONST_ME_HITBYFIRE }
			}
		},
		[15] = {
			power = "Asa de Fênix",
			desc = "[Passivo] +2 Distance, +1% Esquiva (Recarga global 1.2s), +6% Res. Fogo | [Ao sofrer golpe >=12% Max HP deixando HP <=26%] -30% Dano do golpe, limpa Sangramento/Slow e Barreira de 8% Max HP (máx. 750, dura 4.5s; Recarga: 50s)",
			stats = { distance = 2, dodgePct = 1, fireResPct = 6 },
			mechanics = {
				{ kind = "last_stand", id = "i2539_v15_ls", thresholdPct = 26, hitMitigatePct = 30, cleanse = true, barrierPct = 8, icdMs = 50000, effect = CONST_ME_HITBYFIRE }
			}
		}
	},
	[6391] = { -- Nightmare Shield (Multi-Tier: T1 + T3)
		tiers = {
		[1] = {
			[17] = {
				power = "Pavês do Pesadelo",
				desc = "[Passivo] +3 Shielding, +1% Dano em alvo <=40% HP | [HP <=50%] +14% Dano | [Trade-off] +10% Dano Recebido",
				stats = { shielding = 3, executePct = 1, lowHpOffPct = 14, berserkTakenPct = 10 }
			}
		},
		[3] = {
			[17] = {
				power = "Pavês do Pesadelo Astral",
				desc = "[Passivo] +3 Shielding, +2 Melee, +3% Execução | [HP <=50%] +15% Dano | [Trade-off] +10% Dano Recebido | [Ao acertar: 18% chance] Eco Death de 34% (máx. 440; Recarga: 2.6s)",
				stats = { shielding = 3, melee = 2, executePct = 3, lowHpOffPct = 15, berserkTakenPct = 10 },
				mechanics = {
					{ kind = "echo_strike", id = "i6391_t3_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 440, delayMs = 150, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
				}
			}
		}
		}
	},
	[6433] = { -- Necromancer Shield (Multi-Tier: T1 + T3)
		tiers = {
		[1] = {
			[12] = {
				power = "Égide Necromântica",
				desc = "[Passivo] +2 ML, 2% do dano Death/Energia em Mana (50% PvP), +8% Res. Death | [Ao sofrer golpe com HP <=65%: 25% chance] Restaura +3% Max Mana (Recarga: 2.4s)",
				stats = { ml = 2, siphonManaPct = 2, deathResPct = 8 },
				mechanics = {
					{ kind = "vital_leech_proc", id = "i6433_v12_vit", trigger = "hurt", chance = 25, hpBelowPct = 65, manaPctMaxMana = 3, icdMs = 2400, effect = CONST_ME_MORTAREA }
				}
			}
		},
		[3] = {
			[12] = {
				power = "Égide Necromântica Astral",
				desc = "[Passivo] +3 ML, +3% Sifão Death/Energia em Mana, +10% Res. Death, +5% Dano Death | [Ao sofrer golpe HP <=70%: 28% chance] +4% Max Mana (Recarga: 2.2s)",
				stats = { ml = 3, siphonManaPct = 3, deathResPct = 10, deathPct = 5 },
				mechanics = {
					{ kind = "vital_leech_proc", id = "i6433_t3_v12_vit", trigger = "hurt", chance = 28, hpBelowPct = 70, manaPctMaxMana = 4, icdMs = 2200, effect = CONST_ME_MORTAREA }
				}
			}
		}
		}
	},
	[2534] = { -- Vampire Shield
		[12] = {
			power = "Barreira Vampírica",
			desc = "[Passivo] +1 ML, +3% Life Leech, +6% Res. Death | [Ao acertar: 25% chance] Restaura +2% Max HP (Recarga: 2.4s)",
			stats = { ml = 1, lifeLeech = 3, deathResPct = 6 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "i2534_v12_vit", trigger = "hit", chance = 25, hpBelowPct = 100, healPctMaxHp = 2, icdMs = 2400, effect = CONST_ME_MAGIC_RED }
			}
		}
	},
	[2536] = { -- Medusa Shield
		[13] = {
			power = "Olhar Petrificante",
			desc = "[Passivo] +1 ML, +6% Dano Terra, +8% Dano em alvo com Slow | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Terra (70 + 1.6x ML; aplica -25% Slow (2.2s); 50% PvP; Recarga: 2.3s)",
			stats = { ml = 1, earthPct = 6, ccAmpPct = 8 },
			mechanics = {
				{ kind = "shield_counter", id = "i2536_v13_cnt", baseDmg = 70, scaleStat = "ml", scaleMult = 1.6, applySlow = true, icdMs = 2300, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_GREEN_RINGS }
			}
		}
	},
	[2537] = { -- Amazon Shield (Multi-Tier: T1 + T3)
		tiers = {
		[1] = {
			[15] = {
				power = "Broquel das Amazonas",
				desc = "[Passivo] +2 Distance, +8 Velocidade, +2% Esquiva (Recarga global 1.2s) | [Ao esquivar] +22 Velocidade (7.5s) (Recarga: 2s)",
				stats = { distance = 2, speed = 8, dodgePct = 2 },
				mechanics = {
					{ kind = "dodge_react", id = "i2537_v15_ddg", hasteSpeed = 22, hasteMs = 7500, icdMs = 2000 }
				}
			}
		},
		[3] = {
			[15] = {
				power = "Broquel das Amazonas Astral",
				desc = "[Passivo] +3 Distance, +12 Velocidade, +3% Esquiva, +4% Dano Crítico | [Ao acertar: 22% chance] Ricochete Holy em até 2 monstros (40% do golpe, máx. 410; Recarga: 2.2s)",
				stats = { distance = 3, speed = 12, dodgePct = 3, critDamage = 4 },
				mechanics = {
					{ kind = "ricochet", id = "i2537_t3_v15_ric", chance = 22, pctOfHit = 0.4, maxDmg = 410, radius = 2, maxTargets = 2, icdMs = 2200, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_HOLY }
				}
			}
		}
		}
	},
	[2516] = { -- Dragon Shield
		[15] = {
			power = "Escudo Dracônico",
			desc = "[Passivo] +2 Distance, +6% Dano Holy, +7% Res. Holy",
			stats = { distance = 2, holyPct = 6, holyResPct = 7 }
		}
	},
	[2519] = { -- Crown Shield
		[16] = {
			power = "Escudo Real",
			desc = "[Passivo] +3 Shielding, -3% Dano Recebido | [Ao usar poção] Barreira de 4% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { shielding = 3, reductionPct = 3, potionBarrierPct = 4 }
		}
	},
	[2528] = { -- Tower Shield
		[16] = {
			power = "Torre de Cerco",
			desc = "[Passivo] +3 Shielding | [HP <=45%] -7% Dano Recebido | [Melee <=1 SQM] -6% Dano Recebido",
			stats = { shielding = 3, lowHpDefPct = 7, boxDefPct = 6 }
		}
	},
	[2515] = { -- Guardian Shield
		[16] = {
			power = "Guarda Silenciosa",
			desc = "[Passivo] +2 Shielding, -2% Dano Recebido, +6% Res. Holy",
			stats = { shielding = 2, reductionPct = 2, holyResPct = 6 }
		}
	},
	[8905] = { -- Rainbow Shield
		[17] = {
			power = "Prisma Espectral",
			desc = "[Passivo] +3 Shielding, +7% Dano Crítico | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Energia 3x3 (99 + 1.5x Melee no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 4.8s)",
			stats = { shielding = 3, critDamage = 7 },
			mechanics = {
				{ kind = "charge", id = "i8905_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4800, climaxType = "area_burst", baseDmg = 99, scaleStat = "melee", scaleMult = 1.5, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[21697] = { -- Runic Ice Shield
		[14] = {
			power = "Runa Permafrost",
			desc = "[Passivo] +1 ML, +6% Dano Gelo, +11% Res. Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, icePct = 6, iceResPct = 11, frostSlowChance = 14, frostSlowPct = 28 }
		}
	},
	[20090] = { -- Spike Shield
		[18] = {
			power = "Contra-Espinho",
			desc = "[Passivo] +3 Shielding, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Físico (38 + 2x Shielding; 50% PvP; Recarga: 2.1s)",
			stats = { shielding = 3, reflectPct = 4 },
			mechanics = {
				{ kind = "shield_counter", id = "i20090_v18_cnt", baseDmg = 38, scaleStat = "shielding", scaleMult = 2, icdMs = 2100, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		}
	},
	[2533] = { -- Griffin Shield
		[11] = {
			power = "Escudo do Grifo Solar",
			desc = "[Passivo] +1 ML, +12 Velocidade, +4% Dano Fogo, +3% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, speed = 12, firePct = 4, dodgePct = 3 }
		}
	},
	[29004] = { -- Wooden Spellbook
		[11] = {
			power = "Grimório Silvestre",
			desc = "[Passivo] +1 ML, +218 Max HP, +10% Cura/Mana de Poções, +6% Dano Fogo",
			stats = { ml = 1, maxHp = 218, potionAmpPct = 10, firePct = 6 }
		},
		[19] = {
			power = "Tomo de Carvalho Carregado",
			desc = "[Passivo] +1 ML, +4% Dano Energia, +12 Velocidade | [HP <=40% do alvo] +6% Dano de Execução",
			stats = { ml = 1, energyPct = 4, speed = 12, executePct = 6 }
		}
	},
	[2532] = { -- Ancient Shield
		[12] = {
			power = "Escudo Ancestral",
			desc = "[Passivo] +1 ML, +12% Res. Death | [Sob Utamo Vita] -10% Dano Recebido",
			stats = { ml = 1, manaShieldEffPct = 10, deathResPct = 12 }
		},
		[14] = {
			power = "Relíquia Gélida",
			desc = "[Passivo] +1 ML, +42 Mana/s, +4% Dano Gelo",
			stats = { ml = 1, manaRegen = 42, icePct = 4 }
		}
	},
	[2541] = { -- Bone Shield
		[12] = {
			power = "Escudo de Ossos",
			desc = "[Passivo] +1 ML, +9% Dano Death | [Ao abater monstro] +371 HP (Recarga: 1.5s)",
			stats = { ml = 1, deathPct = 9, killHealHp = 371 }
		}
	},
	[7460] = { -- Norse Shield
		[14] = {
			power = "Escudo Nórdico",
			desc = "[Passivo] +1 ML, +5% Dano Gelo, +8% Res. Gelo | [HP <=45%] -7% Dano Recebido",
			stats = { ml = 1, icePct = 5, lowHpDefPct = 7, iceResPct = 8 }
		}
	},
	[36364] = { -- Lion Spellbook
		[19] = {
			power = "Grimório do Leão Carregado",
			desc = "[Passivo] +3 ML, +5% Dano Energia, -3% Dano Recebido | [Ao atacar com Mana <=75%] Restaura +68 Mana (Recarga: 2.3s)",
			stats = { ml = 3, energyPct = 5, reductionPct = 3 },
			mechanics = {
				{ kind = "mana_refund", id = "i36364_v19_mrf", trigger = "attack", maxManaBelowPct = 75, refundMana = 68, icdMs = 2300, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[8900] = { -- Spellbook of Enlightenment
		[19] = {
			power = "Tomo do Clarão Arcano",
			desc = "[Passivo] +1 ML, +4% Dano Energia, +15 Mana/s | [Ao atacar com Mana <=60%] Restaura +44 Mana (Recarga: 2.4s)",
			stats = { ml = 1, energyPct = 4, manaRegen = 15 },
			mechanics = {
				{ kind = "mana_refund", id = "i8900_v19_mrf", trigger = "attack", maxManaBelowPct = 60, refundMana = 44, icdMs = 2400, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[8901] = { -- Spellbook of Warding
		[19] = {
			power = "Tomo da Salvaguarda Estática",
			desc = "[Passivo] +2 ML, +4% Dano Energia, -3% Dano Recebido | [Sob Utamo Vita] -8% Dano Recebido",
			stats = { ml = 2, energyPct = 4, reductionPct = 3, manaShieldEffPct = 8 }
		}
	},
	[8903] = { -- Spellbook of Lost Souls
		[19] = {
			power = "Tomo das Almas Tempestuosas",
			desc = "[Passivo] +2 ML, +5% Dano Energia, +110 Mana Máx. | [Ao acertar: 20% chance] Eco após 160ms de 25% do golpe em Energia (máx. 280; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, energyPct = 5, maxMana = 110 },
			mechanics = {
				{ kind = "echo_strike", id = "i8903_v19_echo", chance = 20, pctOfHit = 0.25, maxDmg = 280, delayMs = 160, icdMs = 2400, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	-- === ELMOS ===
	[9778] = { -- Yalahari Mask
		[11] = {
			power = "Mente Incandescente",
			desc = "[Passivo] +1 ML, +10% Dano Fogo | [Ao atacar] Restaura +86 Mana (Recarga: 2.2s)",
			stats = { ml = 1, firePct = 10 },
			mechanics = {
				{ kind = "mana_refund", id = "i9778_v11_mrf", trigger = "attack", refundMana = 86, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[12] = {
			power = "Mente Abissal",
			desc = "[Passivo] +1 ML | [Mana >=70%] +10% Dano | [Sob Utamo Vita] -9% Dano Recebido",
			stats = { ml = 1, manaShieldEffPct = 9, highManaDmgPct = 10 }
		},
		[19] = {
			power = "Máscara Yalahari Voltaica",
			desc = "[Passivo] +2 ML, +5% Dano Energia, -3% Dano Recebido | [Mana >=70%] +5% Dano",
			stats = { ml = 2, energyPct = 5, reductionPct = 3, highManaDmgPct = 5 }
		}
	},
	[12645] = { -- Elite Draken Helmet
		[15] = {
			power = "Olho do Dragão",
			desc = "[Passivo] +2 Distance, +3% Chance Crítica | [Alvo >=4 SQMs] +6% Dano",
			stats = { distance = 2, critChance = 3, sniperPct = 6 }
		},
		[16] = {
			power = "Elmo Dracônico",
			desc = "[Passivo] +2 Distance, +8% Res. Fogo | [Melee <=1 SQM] -6% Dano Recebido",
			stats = { distance = 2, boxDefPct = 6, fireResPct = 8 }
		}
	},
	[18403] = { -- Prismatic Helmet
		[17] = {
			power = "Viseira Prismática",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +3% Chance Crítica, +8% Pen. Armadura",
			stats = { melee = 2, critChance = 3, armorPenPct = 8 }
		},
		[18] = {
			power = "Elmo da Guarda",
			desc = "[Passivo] +2 Shielding, -2% Dano Recebido | [HP <=45%] -5% Dano Recebido | [Melee <=1 SQM] -4% Dano Recebido",
			stats = { shielding = 2, reductionPct = 2, lowHpDefPct = 5, boxDefPct = 4 }
		}
	},
	[2493] = { -- Demon Helmet (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[17] = {
				power = "Fúria Demoníaca",
				desc = "[Passivo] +2 Melee (Sword/Axe/Club), +1% Dano em alvo <=40% HP | [HP <=50%] +15% Dano | [Trade-off] +12% Dano Recebido",
				stats = { melee = 2, executePct = 1, lowHpOffPct = 15, berserkTakenPct = 12 }
			},
			[18] = {
				power = "Chifres da Fortaleza",
				desc = "[Passivo] +2 Shielding, +276 Max HP, +11% Res. Fogo",
				stats = { shielding = 2, maxHp = 276, fireResPct = 11 }
			}
		},
		[2] = {
			[17] = {
				power = "Fúria Demoníaca Primordial",
				desc = "[Passivo] +2 Melee, +2% Execução (<=40% HP) | [HP <=50%] +15% Dano | [Trade-off] +11% Dano Recebido | [Ao acertar: 18% chance] Corte Amplo 3x3 (30% do golpe, máx. 360; Recarga: 2.8s)",
				stats = { melee = 2, executePct = 2, lowHpOffPct = 15, berserkTakenPct = 11 },
				mechanics = {
					{ kind = "cleave_splash", id = "i2493_t2_v17_clv", chance = 18, pctOfHit = 0.3, maxDmg = 360, radius = 1, maxTargets = 3, icdMs = 2800, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
				}
			},
			[18] = {
				power = "Chifres da Fortaleza Primordial",
				desc = "[Passivo] +2 Shielding, +310 Max HP, +11% Res. Fogo, -2% Dano Recebido",
				stats = { shielding = 2, maxHp = 310, fireResPct = 11, reductionPct = 2 }
			}
		},
		[3] = {
			[17] = {
				power = "Fúria Demoníaca Astral",
				desc = "[Passivo] +3 Melee, +3% Execução (<=40% HP) | [HP <=50%] +16% Dano | [Trade-off] +10% Dano Recebido | [Ao acertar: 18% chance] Eco Físico de 34% (máx. 440; Recarga: 2.6s)",
				stats = { melee = 3, executePct = 3, lowHpOffPct = 16, berserkTakenPct = 10 },
				mechanics = {
					{ kind = "echo_strike", id = "i2493_t3_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 440, delayMs = 150, icdMs = 2600, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
				}
			},
			[18] = {
				power = "Chifres da Fortaleza Astral",
				desc = "[Passivo] +3 Shielding, +350 Max HP, +12% Res. Fogo, -3% Dano Recebido | [Contragolpe Físico <=2 SQMs] Fogo (125 + 1.25x Shielding) + 100 HP (Recarga: 3.4s)",
				stats = { shielding = 3, maxHp = 350, fireResPct = 12, reductionPct = 3 },
				mechanics = {
					{ kind = "shield_counter", id = "i2493_t3_v18_cnt", baseDmg = 125, scaleStat = "shielding", scaleMult = 1.25, healSelf = 100, icdMs = 3400, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_HITBYFIRE }
				}
			}
		}
		}
	},
	[11302] = { -- Zaoan Helmet
		[18] = {
			power = "Capacete Imperial",
			desc = "[Passivo] +2 Shielding, -3% Dano Recebido | [Ao sofrer golpe: 30% chance] Restaura +2% Max HP e +2% Max Mana (Recarga: 2.5s)",
			stats = { shielding = 2, reductionPct = 3 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "i11302_v18_vit", trigger = "hurt", chance = 30, hpBelowPct = 100, healPctMaxHp = 2, manaPctMaxMana = 2, icdMs = 2500, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[18398] = { -- Gill Gugel
		[11] = {
			power = "Capuz Brilhante",
			desc = "[Passivo] +2 ML, +5% Dano Fogo | [Ao acertar] Marca Solar (+8% dano Fogo no alvo, dura 4s; Recarga: 3.5s)",
			stats = { ml = 2, firePct = 5 },
			mechanics = {
				{ kind = "elemental_mark", id = "i18398_v11_mrk", markKind = "fire", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HITBYFIRE }
			}
		},
		[12] = {
			power = "Capuz do Abismo",
			desc = "[Passivo] +2 ML, +5% Dano Death | [Ao sofrer golpe sob Utamo Vita] Barreira de 6% Max HP (máx. 750, dura 4s) (Recarga: 3s)",
			stats = { ml = 2, deathPct = 5 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "i18398_v12_msa", convertBarrierPct = 6, icdMs = 3000, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Capuz da Tempestade",
			desc = "[Passivo] +2 ML, +5% Dano Energia | [Ao acertar] Marca Voltaica (+8% dano Energia no alvo, dura 4s; Recarga: 3.5s)",
			stats = { ml = 2, energyPct = 5 },
			mechanics = {
				{ kind = "elemental_mark", id = "i18398_v19_mrk", markKind = "volt", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[24261] = { -- Crest of the Deep Seas
		[15] = {
			power = "Crista Abissal",
			desc = "[Passivo] +2 Distance, +4% Chance Crítica | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 120 + 1.3x Distance (50% solo; Recarga: 4.5s)",
			stats = { distance = 2, critChance = 4 },
			mechanics = {
				{ kind = "ally_pulse", id = "i24261_v15_pls", trigger = "hit", healBase = 120, scaleStat = "distance", scaleMult = 1.3, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Elmo das Marés",
			desc = "[Passivo] +2 Distance, +2 Shielding, -2% Dano Recebido | [Melee <=1 SQM] -3% Dano Recebido",
			stats = { distance = 2, shielding = 2, reductionPct = 2, boxDefPct = 3 }
		}
	},
	[23536] = { -- Rubber Cap
		[11] = {
			power = "Capuz Ígneo",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +7% Res. Fogo | [Mana >=70%] +6% Dano",
			stats = { ml = 2, firePct = 4, highManaDmgPct = 6, fireResPct = 7 }
		},
		[12] = {
			power = "Capuz Entrópico",
			desc = "[Passivo] +2 ML, +4% Dano Death, +5% Res. Energia | [Ao acertar Death/Físico: 10% chance] Maldição de 60/tick (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, deathPct = 4, energyResPct = 5, curseChance = 10, curseDmg = 60 }
		},
		[13] = {
			power = "Capuz Telúrico",
			desc = "[Passivo] +2 ML, +4% Dano Terra, +10% Dano em alvo com DoT",
			stats = { ml = 2, earthPct = 4, dotAmpPct = 10 }
		},
		[14] = {
			power = "Capuz Criogênico",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +6% Dano em alvo com Slow, +7% Res. Gelo",
			stats = { ml = 2, icePct = 4, ccAmpPct = 6, iceResPct = 7 }
		},
		[19] = {
			power = "Capuz Isolante Voltaico",
			desc = "[Passivo] +2 ML, +5% Dano Energia, +8% Res. Energia | [Mana >=70%] +6% Dano",
			stats = { ml = 2, energyPct = 5, highManaDmgPct = 6, energyResPct = 8 }
		}
	},
	[5903] = { -- Ferumbras' Hat (Multi-Tier: T1 + T3)
		tiers = {
		[1] = {
			[11] = {
				power = "Coroa do Arquimago",
				desc = "[Passivo] +3 ML, +10% Dano Crítico | [Mana >=70%] +11% Dano | [Trade-off] +4% Dano Recebido",
				stats = { ml = 3, critDamage = 10, highManaDmgPct = 11, berserkTakenPct = 4 }
			},
			[12] = {
				power = "Soberania do Vazio",
				desc = "[Passivo] +3 ML | [Sob Utamo Vita] -9% Dano Recebido | [Ao atacar] Restaura +55 Mana (Recarga: 2s)",
				stats = { ml = 3, manaShieldEffPct = 9 },
				mechanics = {
					{ kind = "mana_refund", id = "i5903_v12_mrf", trigger = "attack", refundMana = 55, icdMs = 2000, effect = CONST_ME_MAGIC_BLUE }
				}
			},
			[19] = {
				power = "Chapéu do Arquimago Tempestuoso",
				desc = "[Passivo] +3 ML, +6% Dano Energia, +3% Chance Crítica | [Ao acertar] Marca Voltaica (+8% dano Energia, 4s; Recarga: 3.5s)",
				stats = { ml = 3, energyPct = 6, critChance = 3 },
				mechanics = {
					{ kind = "elemental_mark", id = "i5903_v19_mrk", markKind = "volt", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_STORM_VORTEX or CONST_ME_ENERGYHIT }
				}
			}
		},
		[3] = {
			[11] = {
				power = "Coroa do Arquimago Astral",
				desc = "[Passivo] +4 ML, +11% Dano Crítico, +5% Dano Fogo | [Mana >=70%] +12% Dano | [Trade-off] +4% Dano Recebido | [Ao acertar: 18% chance] Eco Fogo de 36% (máx. 460; Recarga: 2.5s)",
				stats = { ml = 4, critDamage = 11, firePct = 5, highManaDmgPct = 12, berserkTakenPct = 4 },
				mechanics = {
					{ kind = "echo_strike", id = "i5903_t3_v11_echo", chance = 18, pctOfHit = 0.36, maxDmg = 460, delayMs = 150, icdMs = 2500, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
				}
			},
			[12] = {
				power = "Soberania do Vazio Astral",
				desc = "[Passivo] +4 ML, +5% Dano Death | [Sob Utamo Vita] -13% Dano Recebido | [Ao atacar] Restaura +110 Mana (Recarga: 2s)",
				stats = { ml = 4, deathPct = 5, manaShieldEffPct = 13 },
				mechanics = {
					{ kind = "mana_refund", id = "i5903_t3_v12_mrf", trigger = "attack", refundMana = 110, icdMs = 2000, effect = CONST_ME_MAGIC_BLUE }
				}
			},
			[19] = {
				power = "Chapéu do Arquimago Tempestuoso Astral",
				desc = "[Passivo] +4 ML, +7% Dano Energia, +4% Chance Crítica, +5% Dano Crítico | [Ao acertar] Marca Voltaica (+10% dano Energia, 4s; Recarga: 3.5s)",
				stats = { ml = 4, energyPct = 7, critChance = 4, critDamage = 5 },
				mechanics = {
					{ kind = "elemental_mark", id = "i5903_t3_v19_mrk", markKind = "volt", bonusPct = 10, durationSec = 4, icdMs = 3500, effect = CONST_ME_STORM_VORTEX or CONST_ME_ENERGYHIT }
				}
			}
		}
		}
	},
	[3971] = { -- Charmer's Tiara
		[13] = {
			power = "Tiara da Encantadora",
			desc = "[Passivo] +2 ML, +1% Eficácia de Curas | [Ao curar] Pulso Vital em aliado ferido a 4 SQMs: cura 175 + 1.5x ML (50% solo; Recarga: 4s)",
			stats = { ml = 2, healAmpPct = 1 },
			mechanics = {
				{ kind = "ally_pulse", id = "i3971_v13_pls", trigger = "heal", healBase = 175, scaleStat = "ml", scaleMult = 1.5, soloFactor = 0.5, radius = 4, icdMs = 4000, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Tiara Gélida",
			desc = "[Passivo] +2 ML, +5% Dano Gelo, +8% Dano em alvo com Slow",
			stats = { ml = 2, icePct = 5, ccAmpPct = 8 }
		}
	},
	[2497] = { -- Crusader Helmet
		[17] = {
			power = "Elmo do Cruzado",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +8% Dano Crítico | [Ao abater monstro] +215 HP, +86 Mana (Recarga: 1.5s)",
			stats = { melee = 2, critDamage = 8, killHealHp = 215, killHealMana = 86 }
		},
		[18] = {
			power = "Vigília do Cruzado",
			desc = "[Passivo] +3 Shielding | [HP <=45%] -6% Dano Recebido | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Físico (33 + 2x Shielding; 50% PvP; Recarga: 2.2s)",
			stats = { shielding = 3, lowHpDefPct = 6 },
			mechanics = {
				{ kind = "shield_counter", id = "i2497_v18_cnt", baseDmg = 33, scaleStat = "shielding", scaleMult = 2, icdMs = 2200, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
			}
		}
	},
	[2498] = { -- Royal Helmet
		[15] = {
			power = "Elmo da Coroa",
			desc = "[Passivo] +2 Distance, +5% Dano Holy | [Mana >=70%] +6% Dano",
			stats = { distance = 2, holyPct = 5, highManaDmgPct = 6 }
		},
		[18] = {
			power = "Comandante Real",
			desc = "[Passivo] +107 Max HP, +4% Eficácia de Curas, -3% Dano Recebido | [Melee <=1 SQM] -6% Dano Recebido",
			stats = { maxHp = 107, healAmpPct = 4, reductionPct = 3, boxDefPct = 6 }
		}
	},
	[15408] = { -- Depth Galea
		[14] = {
			power = "Elmo Abissal",
			desc = "[Passivo] +1 ML, +95 Max HP, +4% Dano Gelo, +6% Dano em alvo com Slow | [Ao acertar alvo com Slow] Dano extra Gelo (20% do golpe + 40, máx. 360; 50% PvP; Recarga: 1.8s)",
			stats = { ml = 1, maxHp = 95, manaRegen = 22, icePct = 4, ccAmpPct = 6 },
			mechanics = {
				{ kind = "cond_exploit", id = "i15408_v14_exp", requires = "slow", pctOfHit = 0.20, baseBonus = 40, maxDmg = 360, icdMs = 1800, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK }
			}
		},
		[16] = {
			power = "Escafandro Blindado",
			desc = "[Passivo] +131 Max HP, -3% Dano Recebido, +6% Res. Gelo | [HP <=45%] -5% Dano Recebido",
			stats = { maxHp = 131, reductionPct = 3, lowHpDefPct = 5, iceResPct = 6 }
		}
	},
	[2664] = { -- Wood Cape
		[15] = {
			power = "Capuz da Floresta",
			desc = "[Passivo] +2 Distance, +7% Dano Crítico, +5% Dano extra Holy em golpe Físico puro (50% PvP)",
			stats = { distance = 2, critDamage = 7, holyProcPct = 5 }
		}
	},
	[2475] = { -- Warrior Helmet
		[17] = {
			power = "Elmo do Guerreiro",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +8% Pen. Armadura | [Alvo <=1 SQM] +6% Dano",
			stats = { melee = 2, armorPenPct = 8, closeRangePct = 6 }
		}
	},
	[2342] = { -- Helmet of the Ancients
		[16] = {
			power = "Coroa dos Antigos",
			desc = "[Passivo] +2 Distance, -3% Dano Recebido, +6% Res. Death",
			stats = { distance = 2, reductionPct = 3, deathResPct = 6 }
		}
	},
	[10570] = { -- Witch Hat
		[11] = {
			power = "Chapéu da Bruxa Ígnea",
			desc = "[Passivo] +2 ML, +5% Dano Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, firePct = 5, burnChance = 12, burnDmg = 65 }
		},
		[12] = {
			power = "Chapéu da Feiticeira",
			desc = "[Passivo] +2 ML, +5% Dano Death, 2% do dano Death/Energia em Mana (50% PvP)",
			stats = { ml = 2, siphonManaPct = 2, deathPct = 5 }
		},
		[19] = {
			power = "Chapéu da Bruxa Voltaica",
			desc = "[Passivo] +1 ML, +4% Dano Energia, +15 Mana/s | [Ao acertar Energia/Físico: 10% chance] Arco em até 2 monstros por 55 Energia (Recarga: 1.6s)",
			stats = { ml = 1, energyPct = 4, manaRegen = 15, chainShockChance = 10, chainShockDmg = 55 }
		}
	},
	[2662] = { -- Magician Hat
		[13] = {
			power = "Chapéu do Mágico",
			desc = "[Passivo] +2 ML, +92 Mana/s, +1% Eficácia de Curas",
			stats = { ml = 2, manaRegen = 92, healAmpPct = 1 }
		}
	},
	[2663] = { -- Mystic Turban
		[12] = {
			power = "Turbante Etéreo",
			desc = "[Passivo] +1 ML, +29 Mana/s | [Sob Utamo Vita] -13% Dano Recebido",
			stats = { ml = 1, manaRegen = 29, manaShieldEffPct = 13 }
		}
	},
	[2499] = { -- Amazon Helmet (Multi-Tier: T1 + T3)
		tiers = {
		[1] = {
			[16] = {
				power = "Diadema Amazônico",
				desc = "[Passivo] +2 Distance, +2% Esquiva (Recarga global 1.2s) | [Ao esquivar] +22 Velocidade (7.5s) (Recarga: 2s)",
				stats = { distance = 2, dodgePct = 2 },
				mechanics = {
					{ kind = "dodge_react", id = "i2499_v16_ddg", hasteSpeed = 22, hasteMs = 7500, icdMs = 2000 }
				}
			}
		},
		[3] = {
			[16] = {
				power = "Diadema Amazônico Astral",
				desc = "[Passivo] +3 Distance, +1 Shielding, -2% Dano Recebido, +3% Esquiva, +150 Max HP | [Ao esquivar] +28 Velocidade (7.5s) (Recarga: 2s)",
				stats = { distance = 3, shielding = 1, reductionPct = 2, dodgePct = 3, maxHp = 150 },
				mechanics = {
					{ kind = "dodge_react", id = "i2499_t3_v16_ddg", hasteSpeed = 28, hasteMs = 7500, icdMs = 2000 }
				}
			}
		}
		}
	},
	[3967] = { -- Tribal Mask
		[12] = {
			power = "Máscara Ritual",
			desc = "[Passivo] +2 ML, +5% Dano Death | [Ao acertar Death/Energia/Físico: 12% chance] Maldição de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, deathPct = 5, curseChance = 12, curseDmg = 65 }
		},
		[13] = {
			power = "Máscara Xamânica",
			desc = "[Passivo] +2 ML, +1 Soul/12s fora de PZ, +1% Eficácia de Curas",
			stats = { ml = 2, soulRegen = 1, healAmpPct = 1 }
		}
	},
	[5741] = { -- Skull Helmet
		[12] = {
			power = "Crânio Arcano",
			desc = "[Passivo] +1 ML, +8% Dano Death | [Ao abater monstro] +213 Mana (Recarga: 1.5s)",
			stats = { ml = 1, deathPct = 8, killHealMana = 213 }
		}
	},
	[12630] = { -- Cobra Crown
		[11] = {
			power = "Coroa da Serpente",
			desc = "[Passivo] +2 ML, +8% Dano em alvo com DoT | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, dotAmpPct = 8, burnChance = 12, burnDmg = 65 }
		},
		[13] = {
			power = "Coroa Venenosa",
			desc = "[Passivo] +2 ML, +5% Dano Terra | [Ao acertar Terra/Físico: 15% chance] Veneno de 80/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, earthPct = 5, poisonChance = 15, poisonDmg = 80 }
		},
		[19] = {
			power = "Coroa da Tormenta",
			desc = "[Passivo] +2 ML, +3% Chance Crítica, +5% Dano Energia | [Ao acertar] +1 carga (máx. 4); na 4ª restaura +5% Mana Máx. (Recarga: 4.5s)",
			stats = { ml = 2, critChance = 3, energyPct = 5 },
			mechanics = {
				{ kind = "charge", id = "i12630_v19_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "mana_surge", manaPct = 5, effect = CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT }
			}
		}
	},
	[7900] = { -- Magma Monocle
		[11] = {
			power = "Monóculo Magmático",
			desc = "[Passivo] +1 ML, +5% Dano Fogo, +7% Res. Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, firePct = 5, fireResPct = 7, burnChance = 12, burnDmg = 65 }
		}
	},
	[7902] = { -- Glacier Mask
		[14] = {
			power = "Máscara Glacial",
			desc = "[Passivo] +1 ML, +4% Dano Gelo, +7% Res. Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, icePct = 4, iceResPct = 7, frostSlowChance = 14, frostSlowPct = 28 }
		}
	},
	[7903] = { -- Terra Hood
		[13] = {
			power = "Capuz Telúrico",
			desc = "[Passivo] +1 ML, +6% Dano Terra, +7% Res. Terra | [Ao acertar Terra/Físico: 14% chance] Veneno de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, earthPct = 6, earthResPct = 7, poisonChance = 14, poisonDmg = 65 }
		}
	},
	[13756] = { -- Mage's Cap
		[11] = {
			power = "Quepe do Feiticeiro",
			desc = "[Passivo] +2 ML, +26 Mana/s, +6% Dano Fogo",
			stats = { ml = 2, manaRegen = 26, firePct = 6 }
		},
		[14] = {
			power = "Quepe Criogênico",
			desc = "[Passivo] +2 ML, +26 Mana/s, +4% Dano Gelo",
			stats = { ml = 2, manaRegen = 26, icePct = 4 }
		},
		[19] = {
			power = "Quepe Tempestuoso",
			desc = "[Passivo] +2 ML, +26 Mana/s, +5% Dano Energia",
			stats = { ml = 2, manaRegen = 26, energyPct = 5 }
		}
	},
	[11368] = { -- Jade Hat
		[13] = {
			power = "Chapéu de Jade",
			desc = "[Passivo] +2 ML, +10% Cura/Mana de Poções, +1% Eficácia de Curas",
			stats = { ml = 2, potionAmpPct = 10, healAmpPct = 1 }
		},
		[14] = {
			power = "Chapéu Esmeralda",
			desc = "[Passivo] +1 ML, +15 Velocidade, +4% Dano Gelo | [Mana >=70%] +6% Dano",
			stats = { ml = 1, speed = 15, icePct = 4, highManaDmgPct = 6 }
		}
	},
	[10016] = { -- Batwing Hat
		[12] = {
			power = "Asa Noturna",
			desc = "[Passivo] +1 ML, +12 Velocidade, +4% Dano Death, +3% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, speed = 12, deathPct = 4, dodgePct = 3 }
		}
	},
	[2502] = { -- Dwarven Helmet
		[16] = {
			power = "Elmo Anão",
			desc = "[Passivo] -3% Dano Recebido, +7% Res. Física | [HP <=45%] -7% Dano Recebido",
			stats = { reductionPct = 3, lowHpDefPct = 7, physResPct = 7 }
		},
		[22] = { power = "Elmo Voltaico dos Anões", desc = "[Passivo] +1 Fist, +3% Dano Energia, +2% Chance Crítica", stats = { fist = 1, energyPct = 3, critChance = 2 } },
		[23] = { power = "Elmo de Pedra Serena", desc = "[Passivo] +1 Fist, -2% Dano Recebido, +2% Res. Terra", stats = { fist = 1, reductionPct = 2, earthResPct = 2 } },
	},
	[2462] = { -- Devil Helmet
		[11] = {
			power = "Elmo Diabólico",
			desc = "[Passivo] +1 ML, +7% Dano Fogo, +11% Res. Fogo",
			stats = { ml = 1, firePct = 7, fireResPct = 11 }
		}
	},
	[7458] = { -- Fur Cap
		[14] = {
			power = "Gorro Ártico",
			desc = "[Passivo] +1 ML, +6% Dano Gelo, +11% Res. Gelo",
			stats = { ml = 1, icePct = 6, iceResPct = 11 }
		}
	},
	[7901] = { -- Lightning Headband
		[19] = {
			power = "Diadema do Relâmpago",
			desc = "[Passivo] +1 ML, +5% Dano Energia, +9% Res. Energia | [Ao acertar] Marca Voltaica (+7% dano Energia, 4s; Recarga: 3.5s)",
			stats = { ml = 1, energyPct = 5, energyResPct = 9 },
			mechanics = {
				{ kind = "elemental_mark", id = "i7901_v19_mrk", markKind = "volt", bonusPct = 7, durationSec = 4, icdMs = 3500, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	-- === ARMADURAS ===
	[12643] = { -- Royal Scale Robe (Multi-Tier: T1 + T2)
		tiers = {
		[1] = {
			[11] = {
				power = "Manto das Brasas",
				desc = "[Passivo] +2 ML, +5% Dano Fogo, +5% Res. Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 70/s por 3s (50% PvP; Recarga: 1.6s)",
				stats = { ml = 2, firePct = 5, fireResPct = 5, burnChance = 12, burnDmg = 70 }
			},
			[14] = {
				power = "Escamas Gélidas",
				desc = "[Passivo] +2 ML, +5% Dano Gelo | [Ao acertar: 22% chance] Eco após 160ms de 37% do golpe em Gelo (máx. 443; 50% PvP; Recarga: 2.4s)",
				stats = { ml = 2, icePct = 5 },
				mechanics = {
					{ kind = "echo_strike", id = "i12643_v14_echo", chance = 22, pctOfHit = 0.37, maxDmg = 443, delayMs = 160, icdMs = 2400, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK, distEffect = CONST_ANI_SMALLICE }
				}
			},
			[19] = {
				power = "Túnica Escamada Tempestuosa",
				desc = "[Passivo] +2 ML, +5% Dano Energia, +90 HP Máx. | [Sob Utamo Vita] -8% Dano Recebido",
				stats = { ml = 2, energyPct = 5, maxHp = 90, manaShieldEffPct = 8 }
			}
		},
		[2] = {
			[11] = {
				power = "Manto das Brasas Primordial",
				desc = "[Passivo] +3 ML, +6% Dano Fogo, +7% Res. Fogo | [14% chance] Queimadura 85/s | [Ao acertar: 18% chance] Eco Fogo de 32% (máx. 380; Recarga: 2.6s)",
				stats = { ml = 3, firePct = 6, fireResPct = 7, burnChance = 14, burnDmg = 85 },
				mechanics = {
					{ kind = "echo_strike", id = "i12643_t2_v11_echo", chance = 18, pctOfHit = 0.32, maxDmg = 380, delayMs = 150, icdMs = 2600, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
				}
			},
			[14] = {
				power = "Escamas Gélidas Primordiais",
				desc = "[Passivo] +3 ML, +6% Dano Gelo | [Ao acertar: 22% chance] Eco após 160ms de 40% do golpe em Gelo (máx. 465; 50% PvP; Recarga: 2.3s)",
				stats = { ml = 3, icePct = 6 },
				mechanics = {
					{ kind = "echo_strike", id = "i12643_t2_v14_echo", chance = 22, pctOfHit = 0.4, maxDmg = 465, delayMs = 160, icdMs = 2300, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK, distEffect = CONST_ANI_SMALLICE }
				}
			},
			[19] = {
				power = "Túnica Escamada Tempestuosa Primordial",
				desc = "[Passivo] +3 ML, +6% Dano Energia, +140 Max HP | [Sob Utamo Vita] -9% Dano Recebido",
				stats = { ml = 3, energyPct = 6, maxHp = 140, manaShieldEffPct = 9 }
			}
		}
		}
	},
	[9776] = { -- Yalahari Armor
		[17] = {
			power = "Couraça Sanguinária",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +1% Dano em alvo <=40% HP, +16% Res. Death",
			stats = { melee = 2, executePct = 1, deathResPct = 16 }
		},
		[18] = {
			power = "Couraça de Yalahar",
			desc = "[Passivo] +2 Shielding, +184 Max HP, +6% Res. Death | [Ao sofrer golpe >=4% Max HP] Barreira de 6% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { shielding = 2, maxHp = 184, deathResPct = 6 },
			mechanics = {
				{ kind = "barrier", id = "i9776_v18_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 6, icdMs = 8000, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[18399] = { -- Gill Coat
		[13] = {
			power = "Manto das Brânquias",
			desc = "[Passivo] +2 ML, +1% Eficácia de Curas, +4% Dano Terra, +10% Dano em alvo com DoT",
			stats = { ml = 2, healAmpPct = 1, earthPct = 4, dotAmpPct = 10 }
		}
	},
	[8888] = { -- Master Archer's Armor
		[15] = {
			power = "Couraça da Luz",
			desc = "[Passivo] +2 Distance, +5% Dano extra Holy em golpe Físico puro (50% PvP) | [Alvo >=4 SQMs] +7% Dano",
			stats = { distance = 2, holyProcPct = 5, sniperPct = 7 }
		},
		[16] = {
			power = "Couraça do Arqueiro Real",
			desc = "[Passivo] +2 Distance, +133 Max HP, +2% Esquiva (Recarga global 1.2s) | [Ao esquivar] contra-ataque Holy (71 + 1x Distance <=6 SQMs; 50% PvP) (Recarga: 2s)",
			stats = { distance = 2, maxHp = 133, dodgePct = 2 },
			mechanics = {
				{ kind = "dodge_react", id = "i8888_v16_ddg", counterDmg = 71, scaleStat = "distance", scaleMult = 1, icdMs = 2000, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_HOLY }
			}
		}
	},
	[15407] = { -- Depth Lorica
		[16] = {
			power = "Escama Abissal",
			desc = "[Passivo] +2 Distance, +158 Max HP, -3% Dano Recebido, +6% Res. Death",
			stats = { distance = 2, maxHp = 158, reductionPct = 3, deathResPct = 6 }
		}
	},
	[12642] = { -- Royal Draken Mail (Multi-Tier: T1 + T2)
		tiers = {
		[1] = {
			[17] = {
				power = "Escama do Dragão",
				desc = "[Passivo] +2 Melee (Sword/Axe/Club), +157 Max HP, +2% Life Leech | [Alvo <=1 SQM] +4% Dano",
				stats = { melee = 2, maxHp = 157, lifeLeech = 2, closeRangePct = 4 }
			}
		},
		[2] = {
			[17] = {
				power = "Escama do Dragão Primordial",
				desc = "[Passivo] +3 Melee, +210 Max HP, +3% Life Leech | [Alvo <=1 SQM] +6% Dano | [Ao acertar: 18% chance] Corte Amplo 3x3 (30% do golpe, máx. 360; Recarga: 2.8s)",
				stats = { melee = 3, maxHp = 210, lifeLeech = 3, closeRangePct = 6 },
				mechanics = {
					{ kind = "cleave_splash", id = "i12642_t2_v17_clv", chance = 18, pctOfHit = 0.3, maxDmg = 360, radius = 1, maxTargets = 3, icdMs = 2800, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
				}
			}
		}
		}
	},
	[15406] = { -- Ornate Chestplate (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[18] = {
				power = "Peitoral Inabalável",
				desc = "[Passivo] +190 Max HP, -4% Dano Recebido | [Ao sofrer golpe >=12% Max HP deixando HP <=26%] -35% Dano do golpe, limpa Sangramento/Slow e Barreira de 8% Max HP (máx. 750, dura 4.5s; Recarga: 50s)",
				stats = { maxHp = 190, reductionPct = 4 },
				mechanics = {
					{ kind = "last_stand", id = "i15406_v18_ls", thresholdPct = 26, hitMitigatePct = 35, cleanse = true, barrierPct = 8, icdMs = 50000, effect = CONST_ME_HOLYAREA }
				}
			}
		},
		[2] = {
			[18] = {
				power = "Peitoral Inabalável Primordial",
				desc = "[Passivo] +1 Shielding, +230 Max HP, -4% Dano Recebido | [Ao sofrer golpe >=12% HP deixando <=28%] -38% Dano, limpa Sangramento/Slow e Barreira 9% Max HP (Recarga: 45s)",
				stats = { shielding = 1, maxHp = 230, reductionPct = 4 },
				mechanics = {
					{ kind = "last_stand", id = "i15406_t2_v18_ls", thresholdPct = 28, hitMitigatePct = 38, cleanse = true, barrierPct = 9, icdMs = 45000, effect = CONST_ME_HOLYAREA }
				}
			}
		},
		[3] = {
			[18] = {
				power = "Peitoral Inabalável Astral",
				desc = "[Passivo] +2 Shielding, +280 Max HP, -5% Dano Recebido, +3% Defesa Melee | [Ao sofrer golpe >=12% HP deixando <=30%] -40% Dano, limpa Sangramento/Slow e Barreira 10% Max HP (Recarga: 40s)",
				stats = { shielding = 2, maxHp = 280, reductionPct = 5, boxDefPct = 3 },
				mechanics = {
					{ kind = "last_stand", id = "i15406_t3_v18_ls", thresholdPct = 30, hitMitigatePct = 40, cleanse = true, barrierPct = 10, icdMs = 40000, effect = CONST_ME_HOLYAREA }
				}
			}
		}
		}
	},
	[8884] = { -- Oceanborn Leviathan Armor
		[17] = {
			power = "Couraça do Leviatã",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +314 Max HP | [Ao sofrer golpe >=4% Max HP] Barreira de 8% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { melee = 2, maxHp = 314 },
			mechanics = {
				{ kind = "barrier", id = "i8884_v17_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 8, icdMs = 8000, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Armadura dos Mares",
			desc = "[Passivo] +151 Max HP, -4% Dano Recebido, 3% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Melee <=1 SQM] -4% Dano Recebido",
			stats = { maxHp = 151, reductionPct = 4, boxDefPct = 4, reflectPct = 3 }
		}
	},
	[12607] = { -- Elite Draken Mail
		[15] = {
			power = "Malha Draken Veloz",
			desc = "[Passivo] +2 Distance, +2% Esquiva (Recarga global 1.2s) | [Ao esquivar] +28 Velocidade (7.5s), +7% Max Mana (Recarga: 2s)",
			stats = { distance = 2, dodgePct = 2 },
			mechanics = {
				{ kind = "dodge_react", id = "i12607_v15_ddg", manaGainPct = 7, hasteSpeed = 28, hasteMs = 7500, icdMs = 2000 }
			}
		},
		[16] = {
			power = "Couraça Draken",
			desc = "[Passivo] +240 Max HP, -4% Dano Recebido | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Energia (60 + 2x Shielding; 50% PvP; Recarga: 2.2s)",
			stats = { maxHp = 240, reductionPct = 4 },
			mechanics = {
				{ kind = "shield_counter", id = "i12607_v16_cnt", baseDmg = 60, scaleStat = "shielding", scaleMult = 2, icdMs = 2200, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[25190] = { -- Firemind Raiment
		[11] = {
			power = "Núcleo Magmático",
			desc = "[Passivo] +2 ML, +125 Max HP, +6% Dano Fogo | [Ao acertar alvo sob Queimadura] Dano extra Fogo (25% do golpe + 53, máx. 421; 50% PvP; Recarga: 1.8s)",
			stats = { ml = 2, maxHp = 125, firePct = 6 },
			mechanics = {
				{ kind = "cond_exploit", id = "i25190_v11_exp", requires = "fire", pctOfHit = 0.25, baseBonus = 53, maxDmg = 421, icdMs = 1800, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_HITBYFIRE }
			}
		}
	},
	[25191] = { -- Earthmind Raiment
		[13] = {
			power = "Manto Terramântico",
			desc = "[Passivo] +2 ML, +7% Dano Terra | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª cura aliado ferido em 4 SQMs (143 + 1.5x ML; 70% solo) (Recarga: 5s)",
			stats = { ml = 2, earthPct = 7 },
			mechanics = {
				{ kind = "charge", id = "i25191_v13_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "heal_pulse", baseDmg = 143, scaleStat = "ml", scaleMult = 1.5, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[25192] = { -- Thundermind Raiment
		[12] = {
			power = "Manto do Eclipse",
			desc = "[Passivo] +2 ML, +4% Dano Death | [Ao acertar Death/Físico: 10% chance] Maldição de 45/tick (50% PvP; Recarga: 1.6s) | [Ao acertar: 20% chance] Eco após 160ms de 27% do golpe em Death (máx. 314; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, deathPct = 4, curseChance = 10, curseDmg = 45 },
			mechanics = {
				{ kind = "echo_strike", id = "i25192_v12_echo", chance = 20, pctOfHit = 0.27, maxDmg = 314, delayMs = 160, icdMs = 2400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Manto da Tormenta",
			desc = "[Passivo] +2 ML, +5% Dano Energia | [Ao acertar Energia/Físico: 12% chance] Arco em até 2 monstros por 65 Energia (Recarga: 1.6s) | [Ao acertar: 20% chance] Eco após 160ms de 28% do golpe em Energia (máx. 320; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, energyPct = 5, chainShockChance = 12, chainShockDmg = 65 },
			mechanics = {
				{ kind = "echo_strike", id = "i25192_v19_echo", chance = 20, pctOfHit = 0.28, maxDmg = 320, delayMs = 160, icdMs = 2400, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT }
			}
		}
	},
	[25193] = { -- Frostmind Raiment
		[14] = {
			power = "Manto Permafrost",
			desc = "[Passivo] +2 ML, +120 Max HP, +5% Dano Gelo, +8% Dano em alvo com Slow | [Ao sofrer golpe >=4% Max HP] Barreira de 6% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { ml = 2, maxHp = 120, icePct = 5, ccAmpPct = 8, frostSlowChance = 14, frostSlowPct = 30 },
			mechanics = {
				{ kind = "barrier", id = "i25193_v14_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 6, icdMs = 8000, effect = CONST_ME_ICEATTACK }
			}
		}
	},
	[25187] = { -- Earthsoul Tabard
		[16] = {
			power = "Tabardo do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +5% Res. Terra | [HP <=45%] -6% Dano Recebido",
			stats = { distance = 2, reductionPct = 2, lowHpDefPct = 6, earthResPct = 5 }
		}
	},
	[25174] = { -- Fireheart Cuirass
		[17] = {
			power = "Couraça Fornalha",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +4% Dano Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 45/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar Físico sem dano secundário] +9% do golpe em dano extra Fogo (máx. 183; 50% PvP)",
			stats = { melee = 2, firePct = 4, burnChance = 14, burnDmg = 45 },
			mechanics = {
				{ kind = "hybrid_split", id = "i25174_v17_hyb", pct = 0.09, maxDmg = 183, fromType = COMBAT_PHYSICALDAMAGE, toType = COMBAT_FIREDAMAGE }
			}
		}
	},
	[25180] = { -- Thunderheart Cuirass
		[17] = {
			power = "Couraça Voltaica",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +2% Chance Crítica, +5% Res. Energia | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 50 Energia (Recarga: 1.6s)",
			stats = { melee = 2, critChance = 2, energyResPct = 5, chainShockChance = 12, chainShockDmg = 50 }
		}
	},
	[18404] = { -- Prismatic Armor
		[16] = {
			power = "Malha Prismática",
			desc = "[Passivo] +141 Max HP, -3% Dano Recebido, +2% Esquiva (Recarga global 1.2s) | [Ao esquivar] Barreira de 4% Max HP (teto 15% HP/750, dura 4s; Recarga: 7s)",
			stats = { maxHp = 141, reductionPct = 3, dodgePct = 2 },
			mechanics = {
				{ kind = "barrier", id = "i18404_v16_bar", trigger = "on_dodge", durationMs = 4000, pctMaxHp = 4, icdMs = 7000, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[2472] = { -- Magic Plate Armor (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[17] = {
				power = "Placa Sanguínea",
				desc = "[Passivo] +2 Melee (Sword/Axe/Club), +189 Max HP, +3% Life Leech | [Ao abater monstro] +86 HP (Recarga: 1.5s)",
				stats = { melee = 2, maxHp = 189, lifeLeech = 3, killHealHp = 86 }
			},
			[18] = {
				power = "Armadura Rúnica",
				desc = "[Passivo] +159 Max HP, -4% Dano Recebido, +5% Res. Física",
				stats = { maxHp = 159, reductionPct = 4, physResPct = 5 }
			}
		},
		[2] = {
			[17] = {
				power = "Placa Sanguínea Primordial",
				desc = "[Passivo] +2 Melee (Sword/Axe/Club), +230 Max HP, +3% Life Leech | [Ao abater monstro] +100 HP (Recarga: 1.5s) | [Ao acertar: 18% chance] Corte Amplo 3x3 (30% do golpe, máx. 360; Recarga: 2.8s)",
				stats = { melee = 2, maxHp = 230, lifeLeech = 3, killHealHp = 100 },
				mechanics = {
					{ kind = "cleave_splash", id = "i2472_t2_v17_clv", chance = 18, pctOfHit = 0.3, maxDmg = 360, radius = 1, maxTargets = 3, icdMs = 2800, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
				}
			},
			[18] = {
				power = "Armadura Rúnica Primordial",
				desc = "[Passivo] +1 Melee, +210 Max HP, -4% Dano Recebido, +7% Res. Física | [Ao sofrer golpe >=4% Max HP] Barreira de 250 HP (4.5s; Recarga: 8s)",
				stats = { melee = 1, maxHp = 210, reductionPct = 4, physResPct = 7 },
				mechanics = {
					{ kind = "barrier", id = "i2472_t2_v18_bar", trigger = "on_hurt", minHitPct = 4, flatAmount = 250, durationMs = 4500, icdMs = 8000, effect = CONST_ME_HOLYDAMAGE }
				}
			}
		},
		[3] = {
			[17] = {
				power = "Placa Sanguínea Astral",
				desc = "[Passivo] +3 Melee (Sword/Axe/Club), +270 Max HP, +4% Life Leech, +2% Chance Crítica | [Ao abater monstro] +115 HP | [Ao acertar: 18% chance] Eco Físico de 34% (máx. 440; Recarga: 2.6s)",
				stats = { melee = 3, maxHp = 270, lifeLeech = 4, critChance = 2, killHealHp = 115 },
				mechanics = {
					{ kind = "echo_strike", id = "i2472_t3_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 440, delayMs = 150, icdMs = 2600, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
				}
			},
			[18] = {
				power = "Armadura Rúnica Astral",
				desc = "[Passivo] +2 Melee, +270 Max HP, -5% Dano Recebido, +8% Res. Física | [Contragolpe Físico <=2 SQMs] Holy (125 + 1.25x Shielding) + 110 HP (50% PvP; Recarga: 3.4s)",
				stats = { melee = 2, maxHp = 270, reductionPct = 5, physResPct = 8 },
				mechanics = {
					{ kind = "shield_counter", id = "i2472_t3_v18_cnt", baseDmg = 125, scaleStat = "shielding", scaleMult = 1.25, healSelf = 110, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
				}
			}
		}
		}
	},
	[2503] = { -- Dwarven Armor (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[16] = {
				power = "Cota Anã",
				desc = "[Passivo] +120 Max HP, -2% Dano Recebido, +7% Res. Física | [HP <=45%] -6% Dano Recebido",
				stats = { maxHp = 120, reductionPct = 2, lowHpDefPct = 6, physResPct = 7 }
			},
			[17] = {
				power = "Aço da Montanha",
				desc = "[Passivo] +159 Max HP, -3% Dano Recebido, +6% Res. Física | [Alvo <=1 SQM] +6% Dano",
				stats = { maxHp = 159, reductionPct = 3, closeRangePct = 6, physResPct = 6 }
			},
			[22] = { power = "Armadura da Tempestade", desc = "[Passivo] +1 Fist, +4% Dano Energia, +4 Vel.", stats = { fist = 1, energyPct = 4, speed = 4 } },
			[23] = { power = "Armadura Rúnica de Jade", desc = "[Passivo] +1 Fist, -3% Dano Recebido, +4% Eficácia Cura", stats = { fist = 1, reductionPct = 3, healAmpPct = 4 } }
		},
		[2] = {
			[16] = {
				power = "Cota Anã Primordial",
				desc = "[Passivo] +1 Distance, +170 Max HP, -3% Dano Recebido, +8% Res. Física | [HP <=45%] -7% Dano Recebido",
				stats = { distance = 1, maxHp = 170, reductionPct = 3, lowHpDefPct = 7, physResPct = 8 }
			},
			[17] = {
				power = "Aço da Montanha Primordial",
				desc = "[Passivo] +1 Melee, +200 Max HP, -3% Dano Recebido, +7% Res. Física | [Alvo <=1 SQM] +8% Dano",
				stats = { melee = 1, maxHp = 200, reductionPct = 3, closeRangePct = 8, physResPct = 7 }
			},
			[22] = {
				power = "Armadura da Tempestade Primordial",
				desc = "[Passivo] +2 Fist, +5% Dano Energia, +8 Velocidade",
				stats = { fist = 2, energyPct = 5, speed = 8 }
			},
			[23] = {
				power = "Armadura Rúnica de Jade Primordial",
				desc = "[Passivo] +2 Fist, -4% Dano Recebido, +5% Eficácia Cura, +120 Max HP",
				stats = { fist = 2, reductionPct = 4, healAmpPct = 5, maxHp = 120 }
			}
		},
		[3] = {
			[16] = {
				power = "Cota Anã Astral",
				desc = "[Passivo] +2 Distance, +220 Max HP, -3% Dano Recebido, +9% Res. Física | [HP <=45%] -8% Dano | [Ao sofrer golpe >=4% HP] Barreira de 290 HP (Recarga: 7.5s)",
				stats = { distance = 2, maxHp = 220, reductionPct = 3, lowHpDefPct = 8, physResPct = 9 },
				mechanics = {
					{ kind = "barrier", id = "i2503_t3_v16_bar", trigger = "on_hurt", minHitPct = 4, flatAmount = 290, durationMs = 4500, icdMs = 7500, effect = CONST_ME_MAGIC_BLUE }
				}
			},
			[17] = {
				power = "Aço da Montanha Astral",
				desc = "[Passivo] +2 Melee, +250 Max HP, -4% Dano Recebido, +8% Res. Física | [Alvo <=1 SQM] +9% Dano | [Contragolpe <=2 SQMs] Físico (125 + 1.25x Melee) + 100 HP (Recarga: 3.4s)",
				stats = { melee = 2, maxHp = 250, reductionPct = 4, closeRangePct = 9, physResPct = 8 },
				mechanics = {
					{ kind = "shield_counter", id = "i2503_t3_v17_cnt", baseDmg = 125, scaleStat = "melee", scaleMult = 1.25, healSelf = 100, icdMs = 3400, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
				}
			},
			[22] = {
				power = "Armadura da Tempestade Astral",
				desc = "[Passivo] +3 Fist, +6% Dano Energia, +12 Velocidade, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 440; Recarga: 2.6s)",
				stats = { fist = 3, energyPct = 6, speed = 12, critChance = 3 },
				mechanics = {
					{ kind = "echo_strike", id = "i2503_t3_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 440, delayMs = 150, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Armadura Rúnica de Jade Astral",
				desc = "[Passivo] +3 Fist, -4% Dano Recebido, +7% Eficácia Cura, +180 Max HP | [Ao atacar: 18% chance] Barreira de 310 HP por 4s (Recarga: 4.8s)",
				stats = { fist = 3, reductionPct = 4, healAmpPct = 7, maxHp = 180 },
				mechanics = {
					{ kind = "barrier", id = "i2503_t3_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 310, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		}
		}
	},
	[15489] = { -- Calopteryx Cape
		[12] = {
			power = "Asas do Vazio",
			desc = "[Passivo] +1 ML, +15 Velocidade, +3% Esquiva (Recarga global 1.2s) | [Sob Utamo Vita] -6% Dano Recebido",
			stats = { ml = 1, speed = 15, manaShieldEffPct = 6, dodgePct = 3 }
		},
		[13] = {
			power = "Casulo Quitinado",
			desc = "[Passivo] +1 ML, +95 Max HP, +1% Eficácia de Curas, +5% Dano Terra, +11% Res. Gelo | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 110 + 1.2x ML (50% solo; Recarga: 4.5s)",
			stats = { ml = 1, maxHp = 95, healAmpPct = 1, earthPct = 5, iceResPct = 11 },
			mechanics = {
				{ kind = "ally_pulse", id = "i15489_v13_pls", trigger = "hit", healBase = 110, scaleStat = "ml", scaleMult = 1.2, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Manto Quitinado",
			desc = "[Passivo] +1 ML, +15 Velocidade, +5% Dano Gelo | [Ao acertar Gelo/Físico: 18% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, speed = 15, icePct = 5, frostSlowChance = 18, frostSlowPct = 28 }
		},
		[19] = {
			power = "Capa Calopteryx Tempestuosa",
			desc = "[Passivo] +2 ML, +14 Velocidade, +5% Dano Energia | [Ao acertar] +1 carga (máx. 4); na 4ª explode Energia 3x3 (115 + 1.4x ML; Recarga: 4.5s)",
			stats = { ml = 2, speed = 14, energyPct = 5 },
			mechanics = {
				{ kind = "charge", id = "i15489_v19_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 115, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA }
			}
		}
	},
	[2466] = { -- Golden Armor
		[15] = {
			power = "Armadura Solar",
			desc = "[Passivo] +2 Distance, +5% Dano Holy, +4% Dano extra Holy em golpe Físico puro (50% PvP)",
			stats = { distance = 2, holyPct = 5, holyProcPct = 4 }
		},
		[18] = {
			power = "Couraça Dourada",
			desc = "[Passivo] +2 Shielding, +369 Max HP, +11% Res. Holy",
			stats = { shielding = 2, maxHp = 369, holyResPct = 11 }
		}
	},
	[24741] = { -- Fur Armor
		[13] = {
			power = "Pele Protetora",
			desc = "[Passivo] +1 ML, +1% Eficácia de Curas, +3% Esquiva (Recarga global 1.2s), +14% Res. Terra",
			stats = { ml = 1, healAmpPct = 1, dodgePct = 3, earthResPct = 14 }
		},
		[14] = {
			power = "Manto de Peles",
			desc = "[Passivo] +1 ML, +14 Velocidade, +3% Esquiva (Recarga global 1.2s), +6% Res. Gelo",
			stats = { ml = 1, speed = 14, dodgePct = 3, iceResPct = 6 }
		}
	},
	[8819] = { -- Magician's Robe
		[11] = {
			power = "Túnica do Mago",
			desc = "[Passivo] +2 ML, +30 Mana/s, +7% Dano Fogo",
			stats = { ml = 2, manaRegen = 30, firePct = 7 }
		},
		[19] = {
			power = "Toga do Conjurador Elétrico",
			desc = "[Passivo] +1 ML, +4% Dano Energia, +14 Mana/s | [Mana >=70%] +5% Dano",
			stats = { ml = 1, energyPct = 4, manaRegen = 14, highManaDmgPct = 5 }
		}
	},
	[8871] = { -- Focus Cape
		[12] = {
			power = "Capa do Foco Sombrio",
			desc = "[Passivo] +2 ML, +6% Dano Death, +7% Res. Death",
			stats = { ml = 2, deathPct = 6, deathResPct = 7 }
		},
		[13] = {
			power = "Capa Purificadora",
			desc = "[Passivo] +2 ML, +1% Eficácia de Curas, +19% Res. Death",
			stats = { ml = 2, healAmpPct = 1, deathResPct = 19 }
		},
		[19] = {
			power = "Capa do Foco Voltaico",
			desc = "[Passivo] +2 ML, +5% Dano Energia | [Ao atacar com Mana <=65%] Restaura +45 Mana (Recarga: 2.4s)",
			stats = { ml = 2, energyPct = 5 },
			mechanics = {
				{ kind = "mana_refund", id = "i8871_v19_mrf", trigger = "attack", maxManaBelowPct = 65, refundMana = 45, icdMs = 2400, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[2655] = { -- Red Robe
		[11] = {
			power = "Manto Rubro",
			desc = "[Passivo] +1 ML, +7% Dano Crítico, +9% Dano Fogo",
			stats = { ml = 1, critDamage = 7, firePct = 9 }
		},
		[12] = {
			power = "Veste Escarlate",
			desc = "[Passivo] +1 ML, +3% Life Leech, +5% Dano Death",
			stats = { ml = 1, lifeLeech = 3, deathPct = 5 }
		}
	},
	[2500] = { -- Amazon Armor
		[15] = {
			power = "Couraça Amazônica",
			desc = "[Passivo] +2 Distance, +11 Velocidade, +3% Chance Crítica",
			stats = { distance = 2, speed = 11, critChance = 3 }
		},
		[16] = {
			power = "Placa das Amazonas",
			desc = "[Passivo] +2 Distance, +2% Esquiva (Recarga global 1.2s) | [HP <=45%] -8% Dano Recebido",
			stats = { distance = 2, lowHpDefPct = 8, dodgePct = 2 }
		}
	},
	[8891] = { -- Paladin Armor
		[16] = {
			power = "Malha do Paladino",
			desc = "[Passivo] +2 Distance, +170 Max HP, -3% Dano Recebido",
			stats = { distance = 2, maxHp = 170, reductionPct = 3 }
		}
	},
	[8865] = { -- Dark Lord's Cape
		[12] = {
			power = "Capa do Lorde Sombrio",
			desc = "[Passivo] +2 ML, +6% Dano Death | [Ao acertar Death/Energia/Físico: 14% chance] Maldição de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, deathPct = 6, curseChance = 14, curseDmg = 70 }
		},
		[19] = {
			power = "Capa do Lorde da Tempestade",
			desc = "[Passivo] +2 ML, +6% Dano Energia | [Ao acertar Energia/Físico: 14% chance] Arco em até 2 monstros por 75 Energia (Recarga: 1.6s)",
			stats = { ml = 2, energyPct = 6, chainShockChance = 14, chainShockDmg = 75 }
		}
	},
	[8878] = { -- Crystalline Armor
		[14] = {
			power = "Armadura Cristalina",
			desc = "[Passivo] +2 ML, +6% Dano Gelo, +7% Res. Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 2, icePct = 6, iceResPct = 7, frostSlowChance = 14, frostSlowPct = 28 }
		}
	},
	[8867] = { -- Dragon Robe
		[11] = {
			power = "Veste do Dragão",
			desc = "[Passivo] +2 ML, +6% Dano Fogo, +8% Res. Fogo",
			stats = { ml = 2, firePct = 6, fireResPct = 8 }
		}
	},
	[8869] = { -- Greenwood Coat
		[13] = {
			power = "Casaco da Floresta",
			desc = "[Passivo] +2 ML, +1% Eficácia de Curas, +7% Dano Terra, +8% Res. Terra",
			stats = { ml = 2, healAmpPct = 1, earthPct = 7, earthResPct = 8 }
		}
	},
	[8870] = { -- Spirit Cloak
		[13] = {
			power = "Capa do Espírito",
			desc = "[Passivo] +1 ML, +131 Mana/s, +1% Eficácia de Curas",
			stats = { ml = 1, manaRegen = 131, healAmpPct = 1 }
		}
	},
	[8892] = { -- Ethno Coat
		[14] = {
			power = "Túnica Tribal",
			desc = "[Passivo] +1 ML, +15 Velocidade, +4% Dano Gelo, +3% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, speed = 15, icePct = 4, dodgePct = 3 }
		}
	},
	[2656] = { -- Blue Robe (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[11] = {
				power = "Manto Azul Clássico",
				desc = "[Passivo] +1 ML, +602 Max Mana, +46 Mana/s",
				stats = { ml = 1, maxMana = 602, manaRegen = 46 }
			},
			[12] = {
				power = "Túnica Celeste",
				desc = "[Passivo] +1 ML | [Sob Utamo Vita] -15% Dano Recebido | [Ao atacar] Restaura +77 Mana (Recarga: 2.3s)",
				stats = { ml = 1, manaShieldEffPct = 15 },
				mechanics = {
					{ kind = "mana_refund", id = "i2656_v12_mrf", trigger = "attack", refundMana = 77, icdMs = 2300, effect = CONST_ME_MAGIC_BLUE }
				}
			},
			[19] = {
				power = "Manto Celeste do Raio",
				desc = "[Passivo] +1 ML, +4% Dano Energia, +12 Velocidade, +200 Redução Peso na Cap.",
				stats = { ml = 1, energyPct = 4, speed = 12, bagWeightReductionPct = 15 }
			}
		},
		[2] = {
			[11] = {
				power = "Manto Azul Primordial",
				desc = "[Passivo] +2 ML, +4% Dano Fogo, +620 Max Mana, +55 Mana/s",
				stats = { ml = 2, firePct = 4, maxMana = 620, manaRegen = 55 }
			},
			[12] = {
				power = "Túnica Celeste Primordial",
				desc = "[Passivo] +2 ML, +4% Dano Death | [Sob Utamo Vita] -16% Dano Recebido | [Ao atacar] Restaura +100 Mana (Recarga: 2.2s)",
				stats = { ml = 2, deathPct = 4, manaShieldEffPct = 16 },
				mechanics = {
					{ kind = "mana_refund", id = "i2656_t2_v12_mrf", trigger = "attack", refundMana = 100, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
				}
			},
			[19] = {
				power = "Manto Celeste Primordial",
				desc = "[Passivo] +2 ML, +5% Dano Energia, +15 Velocidade, -18% Peso na Backpack",
				stats = { ml = 2, energyPct = 5, speed = 15, bagWeightReductionPct = 18 }
			}
		},
		[3] = {
			[11] = {
				power = "Manto Azul Astral",
				desc = "[Passivo] +3 ML, +5% Dano Fogo, +650 Max Mana, +65 Mana/s | [Ao acertar: 18% chance] Eco Fogo de 34% (máx. 430; 50% PvP; Recarga: 2.6s)",
				stats = { ml = 3, firePct = 5, maxMana = 650, manaRegen = 65 },
				mechanics = {
					{ kind = "echo_strike", id = "i2656_t3_v11_echo", chance = 18, pctOfHit = 0.34, maxDmg = 430, delayMs = 150, icdMs = 2600, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
				}
			},
			[12] = {
				power = "Túnica Celeste Astral",
				desc = "[Passivo] +3 ML, +5% Dano Death | [Sob Utamo Vita] -18% Dano Recebido | [Ao atacar] Restaura +125 Mana (Recarga: 2.2s)",
				stats = { ml = 3, deathPct = 5, manaShieldEffPct = 18 },
				mechanics = {
					{ kind = "mana_refund", id = "i2656_t3_v12_mrf", trigger = "attack", refundMana = 125, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
				}
			},
			[19] = {
				power = "Manto Celeste Astral",
				desc = "[Passivo] +3 ML, +6% Dano Energia, +18 Velocidade, -20% Peso na Backpack | [Ao acertar] +1 carga (4ª explode Energia 3x3: 135 + 1.35x ML; Recarga: 4.5s)",
				stats = { ml = 3, energyPct = 6, speed = 18, bagWeightReductionPct = 20 },
				mechanics = {
					{ kind = "charge", id = "i2656_t3_v19_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 135, scaleStat = "ml", scaleMult = 1.35, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA }
				}
			}
		}
		}
	},
	[7884] = { -- Terra Mantle
		[13] = {
			power = "Manto de Terra",
			desc = "[Passivo] +1 ML, +6% Dano Terra, +7% Res. Terra | [Ao acertar Terra/Físico: 12% chance] Veneno de 75/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, earthPct = 6, earthResPct = 7, poisonChance = 12, poisonDmg = 75 }
		}
	},
	[7897] = { -- Glacier Robe
		[14] = {
			power = "Veste Glacial",
			desc = "[Passivo] +1 ML, +4% Dano Gelo, +8% Res. Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, icePct = 4, iceResPct = 8, frostSlowChance = 14, frostSlowPct = 28 }
		}
	},
	[7898] = { -- Lightning Robe
		[11] = {
			power = "Veste Termoígnea",
			desc = "[Passivo] +1 ML, +5% Dano Fogo, +7% Res. Energia | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 70/tick (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, firePct = 5, energyResPct = 7, burnChance = 12, burnDmg = 70 }
		},
		[19] = {
			power = "Manto Elétrico Puro",
			desc = "[Passivo] +2 ML, +6% Dano Energia, +8% Res. Energia | [Ao acertar Energia/Físico: 14% chance] Arco em até 2 monstros por 75 Energia (Recarga: 1.6s)",
			stats = { ml = 2, energyPct = 6, energyResPct = 8, chainShockChance = 14, chainShockDmg = 75 }
		}
	},
	[7899] = { -- Magma Coat
		[11] = {
			power = "Casaco de Magma",
			desc = "[Passivo] +1 ML, +5% Dano Fogo, +7% Res. Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, firePct = 5, fireResPct = 7, burnChance = 14, burnDmg = 70 }
		}
	},
	[11356] = { -- Zaoan Robe
		[11] = {
			power = "Manto de Zao",
			desc = "[Passivo] +2 ML, +14 Velocidade, +5% Dano Fogo",
			stats = { ml = 2, speed = 14, firePct = 5 }
		},
		[19] = {
			power = "Veste Trovejante de Zao",
			desc = "[Passivo] +2 ML, +14 Velocidade, +5% Dano Energia",
			stats = { ml = 2, speed = 14, energyPct = 5 }
		}
	},
	[21725] = { -- Furious Frock
		[14] = {
			power = "Manto Frenético",
			desc = "[Passivo] +2 ML, +3% Chance Crítica, +5% Dano Gelo",
			stats = { ml = 2, critChance = 3, icePct = 5 }
		}
	},
	[8885] = { -- Divine Plate
		[16] = {
			power = "Couraça Consagrada",
			desc = "[Passivo] +140 Max HP, -2% Dano Recebido, +7% Res. Holy",
			stats = { maxHp = 140, reductionPct = 2, holyResPct = 7 }
		}
	},
	[8882] = { -- Earthborn Titan Armor
		[17] = {
			power = "Titã da Terra",
			desc = "[Passivo] +3 Axe, +8% Pen. Armadura, +6% Res. Terra",
			stats = { axe = 3, armorPenPct = 8, earthResPct = 6 }
		}
	},
	[8889] = { -- Skullcracker Armor
		[17] = {
			power = "Armadura Quebra-Crânios",
			desc = "[Passivo] +2 Club, +1% Dano em alvo <=40% HP, +16% Res. Death",
			stats = { club = 2, executePct = 1, deathResPct = 16 }
		}
	},
	-- === CALCAS ===
	[9777] = { -- Yalahari Leg Piece
		[15] = {
			power = "Passo Preciso de Yalahar",
			desc = "[Passivo] +2 Distance, +11 Velocidade | [Alvo >=4 SQMs] +7% Dano",
			stats = { distance = 2, speed = 11, sniperPct = 7 }
		},
		[16] = {
			power = "Grevas Blindadas de Yalahar",
			desc = "[Passivo] +2 Distance, +7% Res. Death | [HP <=45%] -7% Dano Recebido",
			stats = { distance = 2, lowHpDefPct = 7, deathResPct = 7 }
		}
	},
	[18405] = { -- Prismatic Legs
		[15] = {
			power = "Passo Preciso",
			desc = "[Passivo] +2 Distance, +2% Esquiva (Recarga global 1.2s) | [Ao esquivar] +20 Velocidade (7.5s), +2% Max HP (Recarga: 2s)",
			stats = { distance = 2, dodgePct = 2 },
			mechanics = {
				{ kind = "dodge_react", id = "i18405_v15_ddg", healGainPct = 2, hasteSpeed = 20, hasteMs = 7500, icdMs = 2000 }
			}
		},
		[16] = {
			power = "Grevas da Muralha",
			desc = "[Passivo] -3% Dano Recebido, +2% Esquiva (Recarga global 1.2s), +6% Res. Física",
			stats = { reductionPct = 3, dodgePct = 2, physResPct = 6 }
		}
	},
	[15412] = { -- Ornate Legs (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[17] = {
				power = "Postura de Carnificina",
				desc = "[Passivo] +2 Melee (Sword/Axe/Club), +1% Dano em alvo <=40% HP | [Alvo <=1 SQM] +10% Dano",
				stats = { melee = 2, executePct = 1, closeRangePct = 10 }
			},
			[18] = {
				power = "Base de Ferro",
				desc = "[Passivo] +2 Shielding, -3% Dano Recebido | [Melee <=1 SQM] -4% Dano Recebido",
				stats = { shielding = 2, reductionPct = 3, boxDefPct = 4 }
			}
		},
		[2] = {
			[17] = {
				power = "Postura de Carnificina Primordial",
				desc = "[Passivo] +2 Melee, +2% Execução (<=40% HP) | [Alvo <=1 SQM] +10% Dano | [Ao acertar: 18% chance] Corte Amplo 3x3 (30% do golpe, máx. 360; Recarga: 2.8s)",
				stats = { melee = 2, executePct = 2, closeRangePct = 10 },
				mechanics = {
					{ kind = "cleave_splash", id = "i15412_t2_v17_clv", chance = 18, pctOfHit = 0.3, maxDmg = 360, radius = 1, maxTargets = 3, icdMs = 2800, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
				}
			},
			[18] = {
				power = "Base de Ferro Primordial",
				desc = "[Passivo] +2 Shielding, -3% Dano Recebido, +120 Max HP | [Melee <=1 SQM] -6% Dano Recebido",
				stats = { shielding = 2, reductionPct = 3, boxDefPct = 6, maxHp = 120 }
			}
		},
		[3] = {
			[17] = {
				power = "Postura de Carnificina Astral",
				desc = "[Passivo] +3 Melee, +3% Execução (<=40% HP) | [Alvo <=1 SQM] +11% Dano | [Ao acertar: 20% chance] Corte Amplo 3x3 (35% do golpe, máx. 440; Recarga: 2.8s)",
				stats = { melee = 3, executePct = 3, closeRangePct = 11 },
				mechanics = {
					{ kind = "cleave_splash", id = "i15412_t3_v17_clv", chance = 20, pctOfHit = 0.35, maxDmg = 440, radius = 1, maxTargets = 3, icdMs = 2800, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
				}
			},
			[18] = {
				power = "Base de Ferro Astral",
				desc = "[Passivo] +3 Shielding, -4% Dano Recebido, +180 Max HP | [Melee <=1 SQM] -7% Dano Recebido | [Ao sofrer golpe >=4% HP] Barreira de 290 HP (Recarga: 7.5s)",
				stats = { shielding = 3, reductionPct = 4, boxDefPct = 7, maxHp = 180 },
				mechanics = {
					{ kind = "barrier", id = "i15412_t3_v18_bar", trigger = "on_hurt", minHitPct = 4, flatAmount = 290, durationMs = 4500, icdMs = 7500, effect = CONST_ME_HOLYDAMAGE }
				}
			}
		}
		}
	},
	[2470] = { -- Golden Legs (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[17] = {
				power = "Passo Dourado",
				desc = "[Passivo] +2 Melee (Sword/Axe/Club), +1% Dano em alvo <=40% HP, +3% Esquiva (Recarga global 1.2s) | [Ao abater monstro] +11 Velocidade (9s) (Recarga: 1.5s)",
				stats = { melee = 2, executePct = 1, dodgePct = 3, killHasteSpeed = 11 }
			}
		},
		[2] = {
			[17] = {
				power = "Passo Dourado Primordial",
				desc = "[Passivo] +2 Melee, +2% Execução, +3% Esquiva, +8 Velocidade | [Ao abater monstro] +15 Velocidade (Recarga: 1.5s)",
				stats = { melee = 2, executePct = 2, dodgePct = 3, speed = 8, killHasteSpeed = 15 }
			}
		},
		[3] = {
			[17] = {
				power = "Passo Dourado Astral",
				desc = "[Passivo] +3 Melee, +4% Execução, +4% Esquiva, +12 Velocidade | [Ao abater monstro] +18 Velocidade | [Ao acertar: 18% chance] Eco Físico de 34% (máx. 440; Recarga: 2.6s)",
				stats = { melee = 3, executePct = 4, dodgePct = 4, speed = 12, killHasteSpeed = 18 },
				mechanics = {
					{ kind = "echo_strike", id = "i2470_t3_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 440, delayMs = 150, icdMs = 2600, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
				}
			}
		}
		}
	},
	[18400] = { -- Gill Legs
		[12] = {
			power = "Grevas do Abismo",
			desc = "[Passivo] +1 ML, +5% Dano Death | [Sob Utamo Vita] -9% Dano Recebido",
			stats = { ml = 1, deathPct = 5, manaShieldEffPct = 9 }
		},
		[14] = {
			power = "Grevas Marinhas",
			desc = "[Passivo] +1 ML, +4% Dano Gelo, +3% Esquiva (Recarga global 1.2s) | [Ao esquivar] contra-ataque Gelo (67 + 1x ML <=6 SQMs; 50% PvP) (Recarga: 2s)",
			stats = { ml = 1, icePct = 4, dodgePct = 3 },
			mechanics = {
				{ kind = "dodge_react", id = "i18400_v14_ddg", counterDmg = 67, scaleStat = "ml", scaleMult = 1, icdMs = 2000, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK, distEffect = CONST_ANI_SMALLICE }
			}
		},
		[19] = {
			power = "Grevas Voltaicas",
			desc = "[Passivo] +1 ML, +5% Dano Energia | [Sob Utamo Vita] -9% Dano Recebido",
			stats = { ml = 1, energyPct = 5, manaShieldEffPct = 9 }
		}
	},
	[2504] = { -- Dwarven Legs (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[16] = {
				power = "Passo de Granito",
				desc = "[Passivo] +95 Max HP, -2% Dano Recebido, +6% Res. Física",
				stats = { maxHp = 95, reductionPct = 2, physResPct = 6 }
			},
			[18] = {
				power = "Base Inabalável",
				desc = "[Passivo] +2 Shielding, -3% Dano Recebido | [Melee <=1 SQM] -5% Dano Recebido",
				stats = { shielding = 2, reductionPct = 3, boxDefPct = 5 }
			},
			[22] = { power = "Grevas do Trovão Firme", desc = "[Passivo] +1 Fist, +3% Dano Crítico, +2% Res. Física", stats = { fist = 1, critDamage = 3, physResPct = 2 } },
			[23] = { power = "Grevas Inabaláveis", desc = "[Passivo] +1 Fist, -2% Dano Recebido, +3% Res. Física", stats = { fist = 1, reductionPct = 2, physResPct = 3 } }
		},
		[2] = {
			[16] = {
				power = "Passo de Granito Primordial",
				desc = "[Passivo] +1 Distance, +140 Max HP, -3% Dano Recebido, +7% Res. Física",
				stats = { distance = 1, maxHp = 140, reductionPct = 3, physResPct = 7 }
			},
			[18] = {
				power = "Base Inabalável Primordial",
				desc = "[Passivo] +2 Shielding, +140 Max HP, -3% Dano Recebido | [Melee <=1 SQM] -6% Dano Recebido",
				stats = { shielding = 2, maxHp = 140, reductionPct = 3, boxDefPct = 6 }
			},
			[22] = {
				power = "Grevas do Trovão Firme Primordial",
				desc = "[Passivo] +2 Fist, +4% Dano Crítico, +3% Dano Energia, +3% Res. Física",
				stats = { fist = 2, critDamage = 4, energyPct = 3, physResPct = 3 }
			},
			[23] = {
				power = "Grevas Inabaláveis Primordiais",
				desc = "[Passivo] +2 Fist, -3% Dano Recebido, +4% Eficácia Cura, +4% Res. Física",
				stats = { fist = 2, reductionPct = 3, healAmpPct = 4, physResPct = 4 }
			}
		},
		[3] = {
			[16] = {
				power = "Passo de Granito Astral",
				desc = "[Passivo] +2 Distance, +190 Max HP, -3% Dano Recebido, +9% Res. Física | [Ao sofrer golpe >=4% HP] Barreira de 280 HP (Recarga: 7.5s)",
				stats = { distance = 2, maxHp = 190, reductionPct = 3, physResPct = 9 },
				mechanics = {
					{ kind = "barrier", id = "i2504_t3_v16_bar", trigger = "on_hurt", minHitPct = 4, flatAmount = 280, durationMs = 4500, icdMs = 7500, effect = CONST_ME_MAGIC_BLUE }
				}
			},
			[18] = {
				power = "Base Inabalável Astral",
				desc = "[Passivo] +3 Shielding, +200 Max HP, -4% Dano Recebido | [Melee <=1 SQM] -7% Dano Recebido | [Contragolpe <=2 SQMs] Terra (125 + 1.25x Shielding) + 100 HP (Recarga: 3.4s)",
				stats = { shielding = 3, maxHp = 200, reductionPct = 4, boxDefPct = 7 },
				mechanics = {
					{ kind = "shield_counter", id = "i2504_t3_v18_cnt", baseDmg = 125, scaleStat = "shielding", scaleMult = 1.25, healSelf = 100, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_SMALLPLANTS }
				}
			},
			[22] = {
				power = "Grevas do Trovão Firme Astral",
				desc = "[Passivo] +3 Fist, +5% Dano Crítico, +5% Dano Energia, +4% Res. Física | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 430; Recarga: 2.6s)",
				stats = { fist = 3, critDamage = 5, energyPct = 5, physResPct = 4 },
				mechanics = {
					{ kind = "echo_strike", id = "i2504_t3_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 430, delayMs = 150, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Grevas Inabaláveis Astrais",
				desc = "[Passivo] +3 Fist, -4% Dano Recebido, +6% Eficácia Cura, +6% Res. Física | [Ao atacar: 18% chance] Barreira de 300 HP por 4s (Recarga: 4.8s)",
				stats = { fist = 3, reductionPct = 4, healAmpPct = 6, physResPct = 6 },
				mechanics = {
					{ kind = "barrier", id = "i2504_t3_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 300, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		}
		}
	},
	[11304] = { -- Zaoan Legs
		[17] = {
			power = "Grevas do Guerreiro",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +1% Dano em alvo <=40% HP, +12% Res. Física",
			stats = { melee = 2, executePct = 1, physResPct = 12 }
		},
		[22] = { power = "Passada Zaoana Veloz", desc = "[Passivo] +1 Fist, +3% Dano Energia, +4 Vel.", stats = { fist = 1, energyPct = 3, speed = 4 } },
		[23] = { power = "Guarda Zaoana de Lótus", desc = "[Passivo] +1 Fist, -2% Dano Recebido, +3% Res. Física", stats = { fist = 1, reductionPct = 2, physResPct = 3 } },
	},
	[15409] = { -- Depth Ocrea
		[11] = {
			power = "Grevas Ígneas",
			desc = "[Passivo] +1 ML, +21 Mana/s, +5% Dano Fogo | [Mana >=70%] +6% Dano",
			stats = { ml = 1, manaRegen = 21, firePct = 5, highManaDmgPct = 6 }
		},
		[12] = {
			power = "Fluxo Submarino",
			desc = "[Passivo] +1 ML, +26 Mana/s | [Sob Utamo Vita] -8% Dano Recebido | [Ao sofrer golpe sob Utamo Vita] +57 Mana (Recarga: 2.6s)",
			stats = { ml = 1, manaRegen = 26, manaShieldEffPct = 8 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "i15409_v12_msa", manaRestore = 57, icdMs = 2600, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[13] = {
			power = "Ocrea Telúrica",
			desc = "[Passivo] +1 ML, +7% Dano Terra, +11% Res. Terra",
			stats = { ml = 1, earthPct = 7, earthResPct = 11 }
		},
		[19] = {
			power = "Ócrea das Profundezas Voltaica",
			desc = "[Passivo] +2 ML, +5% Dano Energia, -4% Dano Recebido",
			stats = { ml = 2, energyPct = 5, reductionPct = 4 }
		}
	},
	[15490] = { -- Grasshopper Legs
		[11] = {
			power = "Salto Flamejante",
			desc = "[Passivo] +15 Velocidade, +4% Dano Fogo, +3% Esquiva (Recarga global 1.2s)",
			stats = { speed = 15, firePct = 4, dodgePct = 3 }
		},
		[12] = {
			power = "Saltos do Vácuo",
			desc = "[Passivo] +25 Mana/s, +16 Velocidade, +3% Esquiva (Recarga global 1.2s)",
			stats = { manaRegen = 25, speed = 16, dodgePct = 3 }
		},
		[15] = {
			power = "Pernas Ágeis",
			desc = "[Passivo] +14 Velocidade, +2% Esquiva (Recarga global 1.2s) | [Ao esquivar] +22 Velocidade (7.5s), +7% Max Mana (Recarga: 2.2s)",
			stats = { speed = 14, dodgePct = 2 },
			mechanics = {
				{ kind = "dodge_react", id = "i15490_v15_ddg", manaGainPct = 7, hasteSpeed = 22, hasteMs = 7500, icdMs = 2200 }
			}
		},
		[19] = {
			power = "Passada Relâmpago",
			desc = "[Passivo] +16 Velocidade, +5% Dano Energia, +3% Esquiva (Recarga global 1.2s) | [Ao esquivar] +22 Velocidade (7.5s) (Recarga: 2.2s)",
			stats = { speed = 16, energyPct = 5, dodgePct = 3 },
			mechanics = {
				{ kind = "dodge_react", id = "i15490_v19_ddg", hasteSpeed = 22, hasteMs = 7500, icdMs = 2200 }
			}
		}
	},
	[2495] = { -- Demon Legs (Multi-Tier: T1 + T3)
		tiers = {
		[1] = {
			[13] = {
				power = "Passo Sombrio Silvestre",
				desc = "[Passivo] +1 ML, +178 Max HP, +6% Dano Terra, +8% Res. Fogo",
				stats = { ml = 1, maxHp = 178, earthPct = 6, fireResPct = 8 }
			}
		},
		[3] = {
			[13] = {
				power = "Passo Sombrio Silvestre Astral",
				desc = "[Passivo] +3 ML, +250 Max HP, +7% Dano Terra, +11% Res. Fogo, +5% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 290 HP por 4s (Recarga: 4.8s)",
				stats = { ml = 3, maxHp = 250, earthPct = 7, fireResPct = 11, healAmpPct = 5 },
				mechanics = {
					{ kind = "barrier", id = "i2495_t3_v13_bar", trigger = "on_attack", chance = 18, flatAmount = 290, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_GREEN }
				}
			}
		}
		}
	},
	[2488] = { -- Crown Legs
		[16] = {
			power = "Grevas da Coroa",
			desc = "[Passivo] +2 Shielding, +10% Cura/Mana de Poções, -3% Dano Recebido",
			stats = { shielding = 2, potionAmpPct = 10, reductionPct = 3 }
		}
	},
	[7730] = { -- Blue Legs
		[11] = {
			power = "Calças Celestes",
			desc = "[Passivo] +1 ML, +33 Mana/s | [Mana >=70%] +12% Dano",
			stats = { ml = 1, manaRegen = 33, highManaDmgPct = 12 }
		},
		[19] = {
			power = "Calças Safira da Tormenta",
			desc = "[Passivo] +1 ML, +4% Dano Energia, +10 Velocidade, +2% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, energyPct = 4, speed = 10, dodgePct = 2 }
		}
	},
	[7894] = { -- Magma Legs
		[11] = {
			power = "Grevas Magmáticas",
			desc = "[Passivo] +1 ML, +5% Dano Fogo, +7% Res. Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, firePct = 5, fireResPct = 7, burnChance = 12, burnDmg = 65 }
		}
	},
	[7896] = { -- Glacier Kilt
		[14] = {
			power = "Kilt do Inverno",
			desc = "[Passivo] +1 ML, +5% Dano Gelo, +7% Res. Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -26% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, icePct = 5, iceResPct = 7, frostSlowChance = 14, frostSlowPct = 26 }
		}
	},
	[7895] = { -- Lightning Legs
		[14] = {
			power = "Grevas da Tempestade",
			desc = "[Passivo] +1 ML, +5% Dano Gelo, +7% Dano em alvo com Slow, +6% Res. Gelo",
			stats = { ml = 1, icePct = 5, ccAmpPct = 7, iceResPct = 6 }
		},
		[19] = {
			power = "Perneiras do Relâmpago",
			desc = "[Passivo] +1 ML, +6% Dano Energia, +9% Res. Energia | [Ao acertar Energia/Físico: 12% chance] Arco em até 2 monstros por 65 Energia (Recarga: 1.6s)",
			stats = { ml = 1, energyPct = 6, energyResPct = 9, chainShockChance = 12, chainShockDmg = 65 }
		}
	},
	[24743] = { -- Wereboar Loincloth
		[13] = {
			power = "Calça Selvagem",
			desc = "[Passivo] +1 ML, +1% Eficácia de Curas, +4% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, healAmpPct = 1, dodgePct = 4 }
		},
		[14] = {
			power = "Passo Lupino",
			desc = "[Passivo] +1 ML, +15 Velocidade, +3% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, speed = 15, dodgePct = 3 }
		}
	},
	-- === BOTAS ===
	[9932] = { -- Firewalker Boots
		[11] = {
			power = "Passos de Magma",
			desc = "[Passivo] +15 Velocidade, +3% Esquiva (Recarga global 1.2s), +7% Res. Fogo | [Ao esquivar] +25 Velocidade (7.5s) (Recarga: 2s)",
			stats = { speed = 15, dodgePct = 3, fireResPct = 7 },
			mechanics = {
				{ kind = "dodge_react", id = "i9932_v11_ddg", hasteSpeed = 25, hasteMs = 7500, icdMs = 2000 }
			}
		},
		[22] = { power = "Passos Ígneos da Tormenta", desc = "[Passivo] +4% Res. Fogo, +3% Dano Energia, +6 Vel.", stats = { fireResPct = 4, energyPct = 3, speed = 6 } },
		[23] = { power = "Caminhar Imune de Jade", desc = "[Passivo] +5% Res. Fogo, +15 Regen. Vida, -2% Dano Recebido", stats = { fireResPct = 5, hpRegen = 15, reductionPct = 2 } },
	},
	[6132] = { -- Pair of Soft Boots (Multi-Tier: T1 + T3)
		tiers = {
		[1] = {
			[12] = {
				power = "Fluxo Etéreo",
				desc = "[Passivo] +45 Mana/s, +1 Soul/12s fora de PZ | [Sob Utamo Vita] -13% Dano Recebido",
				stats = { manaRegen = 45, soulRegen = 1, manaShieldEffPct = 13 }
			},
			[13] = {
				power = "Fonte Contínua",
				desc = "[Passivo] +150 Mana/s, +1 Soul/12s fora de PZ, +1% Eficácia de Curas",
				stats = { manaRegen = 150, soulRegen = 1, healAmpPct = 1 }
			},
			[19] = {
				power = "Botas Macias do Fluxo",
				desc = "[Passivo] +1 ML, +22 Mana/s, +4% Dano Energia | [Ao atacar com Mana <=70%] Restaura +50 Mana (Recarga: 2.4s)",
				stats = { ml = 1, manaRegen = 22, energyPct = 4 },
				mechanics = {
					{ kind = "mana_refund", id = "i6132_v19_mrf", trigger = "attack", maxManaBelowPct = 70, refundMana = 50, icdMs = 2400, effect = CONST_ME_ENERGYHIT }
				}
			},
			[22] = { power = "Trilha Etérea de Chi", desc = "[Passivo] +30 Regen. Mana, +15 Regen. Vida, +2% Dano Energia", stats = { manaRegen = 30, hpRegen = 15, energyPct = 2 } },
			[23] = { power = "Botas da Serenidade Plena", desc = "[Passivo] +25 Regen. Mana, +25 Regen. Vida, +5% Eficácia Cura", stats = { manaRegen = 25, hpRegen = 25, healAmpPct = 5 } }
		},
		[3] = {
			[12] = {
				power = "Fluxo Etéreo Astral",
				desc = "[Passivo] +2 ML, +90 Mana/s, +1 Soul/12s, +16% Eficácia Utamo Vita, +4% Dano Death | [Desgaste Anulado]",
				stats = { ml = 2, manaRegen = 90, soulRegen = 1, manaShieldEffPct = 16, deathPct = 4 }
			},
			[13] = {
				power = "Fonte Contínua Astral",
				desc = "[Passivo] +2 ML, +150 Mana/s, +2 Soul/12s, +6% Eficácia Cura, +4% Dano Terra | [Desgaste Anulado]",
				stats = { ml = 2, manaRegen = 150, soulRegen = 2, healAmpPct = 6, earthPct = 4 }
			},
			[19] = {
				power = "Botas Macias do Fluxo Astral",
				desc = "[Passivo] +2 ML, +60 Mana/s, +1 Soul/12s, +5% Dano Energia | [Ao atacar com Mana <=75%] Restaura +100 Mana (Recarga: 2.2s)",
				stats = { ml = 2, manaRegen = 60, soulRegen = 1, energyPct = 5 },
				mechanics = {
					{ kind = "mana_refund", id = "i6132_t3_v19_mrf", trigger = "attack", maxManaBelowPct = 75, refundMana = 100, icdMs = 2200, effect = CONST_ME_ENERGYHIT }
				}
			},
			[22] = {
				power = "Trilha Etérea de Chi Astral",
				desc = "[Passivo] +2 Fist, +55 Regen. Mana, +25 Regen. Vida, +5% Dano Energia | [Ao acertar: 18% chance] Eco Energia de 32% (máx. 410; Recarga: 2.6s)",
				stats = { fist = 2, manaRegen = 55, hpRegen = 25, energyPct = 5 },
				mechanics = {
					{ kind = "echo_strike", id = "i6132_t3_v22_echo", chance = 18, pctOfHit = 0.32, maxDmg = 410, delayMs = 150, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Botas da Serenidade Plena Astral",
				desc = "[Passivo] +2 Fist, +50 Regen. Mana, +40 Regen. Vida, +7% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 290 HP por 4s (Recarga: 4.8s)",
				stats = { fist = 2, manaRegen = 50, hpRegen = 40, healAmpPct = 7 },
				mechanics = {
					{ kind = "barrier", id = "i6132_t3_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 290, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		}
		}
	},
	[2195] = { -- Boots of Haste (Multi-Tier: T1 + T3)
		tiers = {
		[1] = {
			[15] = {
				power = "Passada do Vento",
				desc = "[Passivo] +14 Velocidade, +2% Esquiva (Recarga global 1.2s) | [Ao esquivar] +28 Velocidade (7.5s), +6% Max Mana (Recarga: 2s)",
				stats = { speed = 14, dodgePct = 2 },
				mechanics = {
					{ kind = "dodge_react", id = "i2195_v15_ddg", manaGainPct = 6, hasteSpeed = 28, hasteMs = 7500, icdMs = 2000 }
				}
			},
			[19] = {
				power = "Botas do Vendaval Elétrico",
				desc = "[Passivo] +1 ML, +18 Velocidade, +3% Esquiva (Recarga global 1.2s) | [Ao esquivar] +12 Velocidade por 7.5s",
				stats = { ml = 1, speed = 18, dodgePct = 3 },
				mechanics = {
					{ kind = "dodge_react", id = "i2195_v19_dr", hasteSpeed = 12, hasteMs = 7500, icdMs = 2500 }
				}
			},
			[22] = { power = "Passos do Vendaval", desc = "[Passivo] +10 Vel., +2% Esquiva, +3% Dano Crítico", stats = { speed = 10, dodgePct = 2, critDamage = 3 } },
			[23] = { power = "Passos da Brisa Serena", desc = "[Passivo] +8 Vel., +4% Eficácia Cura, +2% Res. Energia", stats = { speed = 8, healAmpPct = 4, energyResPct = 2 } }
		},
		[3] = {
			[15] = {
				power = "Passada do Vento Astral",
				desc = "[Passivo] +2 Distance, +18 Velocidade, +3% Esquiva | [Ao esquivar] +30 Velocidade (7.5s) e +7% Max Mana (Recarga: 2s)",
				stats = { distance = 2, speed = 18, dodgePct = 3 },
				mechanics = {
					{ kind = "dodge_react", id = "i2195_t3_v15_ddg", manaGainPct = 7, hasteSpeed = 30, hasteMs = 7500, icdMs = 2000 }
				}
			},
			[19] = {
				power = "Botas do Vendaval Elétrico Astral",
				desc = "[Passivo] +2 ML, +22 Velocidade, +4% Esquiva, +4% Dano Energia | [Ao esquivar] +20 Velocidade (7.5s; Recarga: 2s)",
				stats = { ml = 2, speed = 22, dodgePct = 4, energyPct = 4 },
				mechanics = {
					{ kind = "dodge_react", id = "i2195_t3_v19_dr", hasteSpeed = 20, hasteMs = 7500, icdMs = 2000 }
				}
			},
			[22] = {
				power = "Passos do Vendaval Astral",
				desc = "[Passivo] +2 Fist, +18 Velocidade, +3% Esquiva, +5% Dano Crítico | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 420; Recarga: 2.6s)",
				stats = { fist = 2, speed = 18, dodgePct = 3, critDamage = 5 },
				mechanics = {
					{ kind = "echo_strike", id = "i2195_t3_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 420, delayMs = 150, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Passos da Brisa Serena Astral",
				desc = "[Passivo] +2 Fist, +16 Velocidade, +6% Eficácia Cura, +4% Res. Energia | [Ao atacar: 18% chance] Barreira de 290 HP por 4s (Recarga: 4.8s)",
				stats = { fist = 2, speed = 16, healAmpPct = 6, energyResPct = 4 },
				mechanics = {
					{ kind = "barrier", id = "i2195_t3_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 290, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		}
		}
	},
	[18406] = { -- Prismatic Boots (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[15] = {
				power = "Passada Prismática",
				desc = "[Passivo] +12 Velocidade, +2% Esquiva (Recarga global 1.2s), +13% Res. Death",
				stats = { speed = 12, dodgePct = 2, deathResPct = 13 }
			},
			[16] = {
				power = "Botas Refratárias",
				desc = "[Passivo] +16 Velocidade, +2% Esquiva (Recarga global 1.2s) | [Ao esquivar] Barreira de 12% Max HP (teto 15% HP/750, dura 4s; Recarga: 7s)",
				stats = { speed = 16, dodgePct = 2 },
				mechanics = {
					{ kind = "barrier", id = "i18406_v16_bar", trigger = "on_dodge", durationMs = 4000, pctMaxHp = 12, icdMs = 7000, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		},
		[2] = {
			[15] = {
				power = "Passada Prismática Primordial",
				desc = "[Passivo] +1 Distance, +15 Velocidade, +2% Esquiva (Recarga global 1.2s), +13% Res. Death",
				stats = { distance = 1, speed = 15, dodgePct = 2, deathResPct = 13 }
			},
			[16] = {
				power = "Botas Refratárias Primordiais",
				desc = "[Passivo] +18 Velocidade, +2% Esquiva (Recarga global 1.2s), -2% Dano Recebido | [Ao esquivar] Barreira de 13% Max HP (teto 15% HP/750; Recarga: 6.5s)",
				stats = { speed = 18, dodgePct = 2, reductionPct = 2 },
				mechanics = {
					{ kind = "barrier", id = "i18406_t2_v16_bar", trigger = "on_dodge", durationMs = 4000, pctMaxHp = 13, icdMs = 6500, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		},
		[3] = {
			[15] = {
				power = "Passada Prismática Astral",
				desc = "[Passivo] +2 Distance, +18 Velocidade, +3% Esquiva, +13% Res. Death | [Ao acertar: 18% chance] Eco Holy de 34% (máx. 430; Recarga: 2.6s)",
				stats = { distance = 2, speed = 18, dodgePct = 3, deathResPct = 13 },
				mechanics = {
					{ kind = "echo_strike", id = "i18406_t3_v15_echo", chance = 18, pctOfHit = 0.34, maxDmg = 430, delayMs = 150, icdMs = 2600, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
				}
			},
			[16] = {
				power = "Botas Refratárias Astrais",
				desc = "[Passivo] +1 Distance, +20 Velocidade, +3% Esquiva, -3% Dano Recebido | [Ao esquivar] Barreira de 14% Max HP (teto 15% HP/750; Recarga: 6s)",
				stats = { distance = 1, speed = 20, dodgePct = 3, reductionPct = 3 },
				mechanics = {
					{ kind = "barrier", id = "i18406_t3_v16_bar", trigger = "on_dodge", durationMs = 4500, pctMaxHp = 14, icdMs = 6000, effect = CONST_ME_HOLYDAMAGE }
				}
			}
		}
		}
	},
	[15410] = { -- Depth Calcei (Multi-Tier: T1 + T2)
		tiers = {
		[1] = {
			[17] = {
				power = "Passos das Profundezas",
				desc = "[Passivo] +10 Velocidade, -3% Dano Recebido, +4% Res. Física | [Alvo <=1 SQM] +4% Dano",
				stats = { speed = 10, reductionPct = 3, closeRangePct = 4, physResPct = 4 }
			},
			[18] = {
				power = "Botas da Trincheira",
				desc = "[Passivo] +2 Shielding, +80 Max HP, -3% Dano Recebido | [Melee <=1 SQM] -4% Dano Recebido",
				stats = { shielding = 2, maxHp = 80, reductionPct = 3, boxDefPct = 4 }
			}
		},
		[2] = {
			[17] = {
				power = "Passos das Profundezas Primordiais",
				desc = "[Passivo] +15 Velocidade, -4% Dano Recebido, +6% Res. Física, +100 Max HP | [Alvo <=1 SQM] +5% Dano",
				stats = { speed = 15, reductionPct = 4, closeRangePct = 5, physResPct = 6, maxHp = 100 }
			},
			[18] = {
				power = "Botas da Trincheira Primordiais",
				desc = "[Passivo] +3 Shielding, +140 Max HP, -4% Dano Recebido | [Melee <=1 SQM] -6% Dano Recebido",
				stats = { shielding = 3, maxHp = 140, reductionPct = 4, boxDefPct = 6 }
			}
		}
		}
	},
	[11240] = { -- Guardian Boots
		[16] = {
			power = "Passos do Guardião",
			desc = "[Passivo] +13 Velocidade, -2% Dano Recebido | [HP <=45%] -6% Dano Recebido",
			stats = { speed = 13, reductionPct = 2, lowHpDefPct = 6 }
		},
		[17] = {
			power = "Passos Sangrentos",
			desc = "[Passivo] +24 HP/s, +13 Velocidade | [Ao abater monstro] +260 HP, +30 Velocidade (9s) (Recarga: 1.5s)",
			stats = { hpRegen = 24, speed = 13, killHealHp = 260, killHasteSpeed = 30 }
		}
	},
	[2646] = { -- Golden Boots (Multi-Tier: T1 + T3)
		tiers = {
		[1] = {
			[16] = {
				power = "Passos Áureos",
				desc = "[Passivo] +150 Max HP, -2% Dano Recebido, +2% Esquiva (Recarga global 1.2s), +6% Res. Holy | [Ao Esquivar] +20 Velocidade por 2.5s e +55 Mana (Recarga: 4s)",
				stats = { maxHp = 150, reductionPct = 2, dodgePct = 2, holyResPct = 6 },
				mechanics = {
					{ kind = "dodge_react", id = "i2646_v16_dr", hasteSpeed = 20, durationMs = 2500, manaRestore = 55, icdMs = 4000, effect = CONST_ME_HOLYDAMAGE }
				}
			},
			[18] = {
				power = "Grevas Douradas",
				desc = "[Passivo] +2 Shielding, +159 Max HP, +5% Dano Holy, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP)",
				stats = { shielding = 2, maxHp = 159, holyPct = 5, reflectPct = 4 }
			},
			[22] = { power = "Passos Dourados do Relâmpago", desc = "[Passivo] +1 Fist, +4% Dano Energia, +6 Vel.", stats = { fist = 1, energyPct = 4, speed = 6 } },
			[23] = { power = "Botas Imperiais de Bambu", desc = "[Passivo] +1 Fist, -2% Dano Recebido, +4% Eficácia Cura", stats = { fist = 1, reductionPct = 2, healAmpPct = 4 } }
		},
		[3] = {
			[16] = {
				power = "Passos Áureos Astrais",
				desc = "[Passivo] +2 Distance, +200 Max HP, -3% Dano Recebido, +3% Esquiva, +8% Res. Holy | [Ao Esquivar] +25 Velocidade (3s) e +80 Mana (Recarga: 3.5s)",
				stats = { distance = 2, maxHp = 200, reductionPct = 3, dodgePct = 3, holyResPct = 8 },
				mechanics = {
					{ kind = "dodge_react", id = "i2646_t3_v16_dr", hasteSpeed = 25, durationMs = 3000, manaRestore = 80, icdMs = 3500, effect = CONST_ME_HOLYDAMAGE }
				}
			},
			[18] = {
				power = "Grevas Douradas Astrais",
				desc = "[Passivo] +3 Shielding, +220 Max HP, -3% Dano Recebido, +6% Dano Holy, 5% Reflexão Holy <=2 SQMs (Recarga Contragolpe: 3.4s)",
				stats = { shielding = 3, maxHp = 220, reductionPct = 3, holyPct = 6, reflectPct = 5 }
			},
			[22] = {
				power = "Passos Dourados do Relâmpago Astral",
				desc = "[Passivo] +3 Fist, +5% Dano Energia, +12 Velocidade, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 440; Recarga: 2.6s)",
				stats = { fist = 3, energyPct = 5, speed = 12, critChance = 3 },
				mechanics = {
					{ kind = "echo_strike", id = "i2646_t3_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 440, delayMs = 150, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Botas Imperiais de Bambu Astral",
				desc = "[Passivo] +3 Fist, -3% Dano Recebido, +6% Eficácia Cura, +12 Velocidade | [Ao atacar: 18% chance] Barreira de 300 HP por 4s (Recarga: 4.8s)",
				stats = { fist = 3, reductionPct = 3, healAmpPct = 6, speed = 12 },
				mechanics = {
					{ kind = "barrier", id = "i2646_t3_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 300, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		}
		}
	},
	[12646] = { -- Draken Boots
		[15] = {
			power = "Botas do Falcoeiro",
			desc = "[Passivo] +13 Velocidade, +2% Esquiva (Recarga global 1.2s) | [Alvo >=4 SQMs] +10% Dano",
			stats = { speed = 13, dodgePct = 2, sniperPct = 10 }
		},
		[17] = {
			power = "Botas Carmesins",
			desc = "[Passivo] +14 Velocidade, +3% Esquiva (Recarga global 1.2s) | [Ao acertar: 20% chance] Eco após 160ms de 25% do golpe em Físico (máx. 293; 50% PvP; Recarga: 2.3s)",
			stats = { speed = 14, dodgePct = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i12646_v17_echo", chance = 20, pctOfHit = 0.25, maxDmg = 293, delayMs = 160, icdMs = 2300, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
			}
		}
	},
	[7891] = { -- Magma Boots
		[11] = {
			power = "Passo Vulcânico",
			desc = "[Passivo] +12 Velocidade, +5% Dano Fogo, +5% Dano em alvo com DoT | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { speed = 12, firePct = 5, dotAmpPct = 5, burnChance = 14, burnDmg = 65 }
		}
	},
	[7886] = { -- Terra Boots
		[13] = {
			power = "Botas Telúricas",
			desc = "[Passivo] +10 Velocidade, +7% Dano Terra, +13% Res. Terra",
			stats = { speed = 10, earthPct = 7, earthResPct = 13 }
		}
	},
	[7892] = { -- Glacier Shoes
		[14] = {
			power = "Passos da Geada",
			desc = "[Passivo] +15 Velocidade, +5% Dano Gelo, +7% Res. Gelo | [Ao acertar Gelo/Físico: 12% chance] Slow de -26% por 2.6s (Recarga: 1.8s)",
			stats = { speed = 15, icePct = 5, iceResPct = 7, frostSlowChance = 12, frostSlowPct = 26 }
		}
	},
	[24637] = { -- Oriental Shoes
		[11] = {
			power = "Sandálias do Deserto",
			desc = "[Passivo] +18 Velocidade, +5% Dano Fogo | [Mana >=70%] +7% Dano",
			stats = { speed = 18, firePct = 5, highManaDmgPct = 7 }
		},
		[19] = {
			power = "Sapatos Orientais Voltaicos",
			desc = "[Passivo] +1 ML, +12 Velocidade, +5% Dano Energia | [Cap livre >=150 oz] +10 Velocidade e +2% Esquiva",
			stats = { ml = 1, speed = 12, energyPct = 5, capSpeedThreshold = 150, capSpeedBonus = 10, capDodgeBonus = 2 }
		}
	},
	[7457] = { -- Fur Boots
		[14] = {
			power = "Botas Nórdicas",
			desc = "[Passivo] +3% Dano Gelo, +8% Dano em alvo com Slow, +11% Res. Gelo",
			stats = { icePct = 3, ccAmpPct = 8, iceResPct = 11 }
		}
	},
	[24742] = { -- Badger Boots
		[12] = {
			power = "Botas do Texugo",
			desc = "[Passivo] +18 Velocidade, +3% Esquiva (Recarga global 1.2s) | [Sob Utamo Vita] -6% Dano Recebido",
			stats = { speed = 18, manaShieldEffPct = 6, dodgePct = 3 }
		},
		[13] = {
			power = "Passos Ágeis",
			desc = "[Passivo] +18 Velocidade, +1% Eficácia de Curas, +19% Res. Gelo",
			stats = { speed = 18, healAmpPct = 1, iceResPct = 19 }
		},
		[19] = {
			power = "Botas do Passo Estático",
			desc = "[Passivo] +1 ML, +14 Velocidade, +4% Dano Energia, +12 Mana/s",
			stats = { ml = 1, speed = 14, energyPct = 4, manaRegen = 12 }
		}
	},
	[7893] = { -- Lightning Boots
		[19] = {
			power = "Botas do Relâmpago",
			desc = "[Passivo] +1 ML, +15 Velocidade, +5% Dano Energia, +8% Res. Energia",
			stats = { ml = 1, speed = 15, energyPct = 5, energyResPct = 8 }
		}
	},
	-- === ANEIS ===
	[2123] = { -- Ring of the Sky
		[11] = {
			power = "Anel do Sol Nascente",
			desc = "[Passivo] +2 ML, +4% Dano Fogo | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª causa 105 + 1.5x ML Fogo no alvo (50% PvP) (Recarga: 4.5s)",
			stats = { ml = 2, firePct = 4 },
			mechanics = {
				{ kind = "charge", id = "i2123_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "burst", baseDmg = 105, scaleStat = "ml", scaleMult = 1.5, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[13] = {
			power = "Aliança Celeste",
			desc = "[Passivo] +2 ML, +1% Eficácia de Curas | [Ao curar] Restaura +217 Mana (Recarga: 2.5s)",
			stats = { ml = 2, healAmpPct = 1 },
			mechanics = {
				{ kind = "mana_refund", id = "i2123_v13_mrf", trigger = "heal", refundMana = 217, icdMs = 2500, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[19] = {
			power = "Anel do Céu Tempestuoso",
			desc = "[Passivo] +1 ML, +4% Dano Energia, +100 Mana Máx., +3% Chance Crítica",
			stats = { ml = 1, energyPct = 4, maxMana = 100, critChance = 3 }
		}
	},
	[29003] = { -- Butterfly Ring
		[13] = {
			power = "Asas da Primavera",
			desc = "[Passivo] +1 ML, +1% Eficácia de Curas | [Ao abater monstro] +255 Mana, +41 Velocidade (9s) (Recarga: 1.5s)",
			stats = { ml = 1, healAmpPct = 1, killHealMana = 255, killHasteSpeed = 41 }
		},
		[14] = {
			power = "Vórtice Borboleta",
			desc = "[Passivo] +1 ML, +3% Dano Gelo, +3% Esquiva (Recarga global 1.2s) | [Ao esquivar] +26 Velocidade (7.5s) (Recarga: 2s)",
			stats = { ml = 1, icePct = 3, dodgePct = 3 },
			mechanics = {
				{ kind = "dodge_react", id = "i29003_v14_ddg", hasteSpeed = 26, hasteMs = 7500, icdMs = 2000 }
			}
		}
	},
	[2169] = { -- Time Ring
		[14] = {
			power = "Distorção Temporal",
			desc = "[Passivo] +14 Velocidade, +3% Esquiva (Recarga global 1.2s) | [Ao acertar: 20% chance] Eco após 160ms de 31% do golpe em Gelo (máx. 351; 50% PvP; Recarga: 2.3s)",
			stats = { speed = 14, dodgePct = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i2169_v14_echo", chance = 20, pctOfHit = 0.31, maxDmg = 351, delayMs = 160, icdMs = 2300, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICETORNADO }
			}
		},
		[15] = {
			power = "Pulso Temporal",
			desc = "[Passivo] +12 Velocidade, +3% Chance Crítica | [Ao acertar: 20% chance] Eco após 160ms de 34% do golpe em Físico (máx. 409; 50% PvP; Recarga: 2.3s)",
			stats = { speed = 12, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i2169_v15_echo", chance = 20, pctOfHit = 0.34, maxDmg = 409, delayMs = 160, icdMs = 2300, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
			}
		},
		[19] = {
			power = "Anel do Clarão Temporal",
			desc = "[Passivo] +16 Velocidade, +5% Dano Energia, +3% Esquiva (Recarga global 1.2s) | [Ao acertar: 20% chance] Eco após 160ms de 31% do golpe em Energia (máx. 350; 50% PvP; Recarga: 2.3s)",
			stats = { speed = 16, energyPct = 5, dodgePct = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i2169_v19_echo", chance = 20, pctOfHit = 0.31, maxDmg = 350, delayMs = 160, icdMs = 2300, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT }
			}
		},
		[22] = { power = "Cadência Elétrica", desc = "[Passivo] +8 Vel., +2% Chance Crítica", stats = { speed = 8, critChance = 2 } },
		[23] = { power = "Fluxo Sereno", desc = "[Passivo] +6 Vel., +3% Eficácia Cura", stats = { speed = 6, healAmpPct = 3 } },
	},
	[18408] = { -- Prismatic Ring (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[16] = {
				power = "Selo Inquebrável",
				desc = "[Passivo] -3% Dano Recebido, +2% Esquiva (Recarga global 1.2s), +6% Res. Energia",
				stats = { reductionPct = 3, dodgePct = 2, energyResPct = 6 }
			},
			[18] = {
				power = "Círculo Guardião",
				desc = "[Passivo] -3% Dano Recebido, +4% Res. Física | [HP <=45%] -5% Dano Recebido",
				stats = { reductionPct = 3, lowHpDefPct = 5, physResPct = 4 }
			},
			[22] = { power = "Anel Prismático Voltaico", desc = "[Passivo] +1 Fist, +2% Esquiva, +3% Chance Crítica", stats = { fist = 1, dodgePct = 2, critChance = 3 } },
			[23] = { power = "Anel Prismático do Bastião", desc = "[Passivo] +1 Fist, -3% Dano Recebido, +3% Res. Física", stats = { fist = 1, reductionPct = 3, physResPct = 3 } }
		},
		[2] = {
			[16] = {
				power = "Selo Inquebrável Primordial",
				desc = "[Passivo] -4% Dano Recebido, +2% Esquiva (Recarga global 1.2s), +8% Res. Energia, +90 Max HP",
				stats = { reductionPct = 4, dodgePct = 2, energyResPct = 8, maxHp = 90 }
			},
			[18] = {
				power = "Círculo Guardião Primordial",
				desc = "[Passivo] -4% Dano Recebido, +6% Res. Física, +110 Max HP | [HP <=45%] -6% Dano Recebido",
				stats = { reductionPct = 4, lowHpDefPct = 6, physResPct = 6, maxHp = 110 }
			},
			[22] = {
				power = "Anel Prismático Voltaico Primordial",
				desc = "[Passivo] +2 Fist, +2% Esquiva, +3% Chance Crítica, +3% Dano Energia",
				stats = { fist = 2, dodgePct = 2, critChance = 3, energyPct = 3 }
			},
			[23] = {
				power = "Anel Prismático do Bastião Primordial",
				desc = "[Passivo] +2 Fist, -4% Dano Recebido, +4% Res. Física, +3% Eficácia Cura",
				stats = { fist = 2, reductionPct = 4, physResPct = 4, healAmpPct = 3 }
			}
		},
		[3] = {
			[16] = {
				power = "Selo Inquebrável Astral",
				desc = "[Passivo] -4% Dano Recebido, +3% Esquiva (Recarga global 1.2s), +9% Res. Energia, +160 Max HP",
				stats = { reductionPct = 4, dodgePct = 3, energyResPct = 9, maxHp = 160 }
			},
			[18] = {
				power = "Círculo Guardião Astral",
				desc = "[Passivo] -4% Dano Recebido, +7% Res. Física, +180 Max HP | [HP <=45%] -8% Dano Recebido",
				stats = { reductionPct = 4, lowHpDefPct = 8, physResPct = 7, maxHp = 180 }
			},
			[22] = {
				power = "Anel Prismático Voltaico Astral",
				desc = "[Passivo] +3 Fist, +3% Esquiva, +4% Chance Crítica, +5% Dano Energia",
				stats = { fist = 3, dodgePct = 3, critChance = 4, energyPct = 5 }
			},
			[23] = {
				power = "Anel Prismático do Bastião Astral",
				desc = "[Passivo] +3 Fist, -4% Dano Recebido, +6% Res. Física, +5% Eficácia Cura, +140 Max HP",
				stats = { fist = 3, reductionPct = 4, physResPct = 6, healAmpPct = 5, maxHp = 140 }
			}
		}
		}
	},
	[26185] = { -- Ring of Blue Plasma
		[15] = {
			power = "Sinete de Plasma Azul",
			desc = "[Passivo] +2 Distance, +3% Chance Crítica | [Mana >=70%] +6% Dano",
			stats = { distance = 2, critChance = 3, highManaDmgPct = 6 }
		},
		[16] = {
			power = "Sinete do Baluarte Azul",
			desc = "[Passivo] +2 Distance, +16 Mana/s, -3% Dano Recebido",
			stats = { distance = 2, manaRegen = 16, reductionPct = 3 }
		}
	},
	[26187] = { -- Ring of Green Plasma
		[13] = {
			power = "Sinete Vital",
			desc = "[Passivo] +1 ML, +63 Mana/s, +1% Eficácia de Curas | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 180 + 1.3x ML (50% solo; Recarga: 4.5s)",
			stats = { ml = 1, manaRegen = 63, healAmpPct = 1 },
			mechanics = {
				{ kind = "ally_pulse", id = "i26187_v13_pls", trigger = "hit", healBase = 180, scaleStat = "ml", scaleMult = 1.3, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[19] = {
			power = "Anel de Plasma Esmeralda Voltaico",
			desc = "[Passivo] +2 ML, +3% Chance Crítica, +5% Dano Energia | [Mana >=70%] +6% Dano",
			stats = { ml = 2, critChance = 3, energyPct = 5, highManaDmgPct = 6 }
		}
	},
	[26189] = { -- Ring of Red Plasma
		[17] = {
			power = "Sinete da Carnificina",
			desc = "[Passivo] +3 Melee (Sword/Axe/Club), +5% Dano Crítico, +3% Dano em alvo com DoT | [Ao acertar Físico: 12% chance] Sangramento de 35/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { melee = 3, critDamage = 5, dotAmpPct = 3, bleedChance = 12, bleedDmg = 35 }
		},
		[18] = {
			power = "Sinete do Bastião Rubro",
			desc = "[Passivo] +2 Shielding, -3% Dano Recebido | [Melee <=1 SQM] -3% Dano Recebido",
			stats = { shielding = 2, reductionPct = 3, boxDefPct = 3 }
		}
	},
	[22516] = { -- Ring of Ending
		[12] = {
			power = "Elo da Entropia",
			desc = "[Passivo] +2 ML | [Ao acertar Death/Energia/Físico: 14% chance] Maldição de 65/s por 3s (50% PvP; Recarga: 1.6s) | [Ao abater monstro] +143 Mana (Recarga: 1.5s) | [Ao abater monstro: 35% chance] +1 Soul (Recarga: 12s)",
			stats = { ml = 2, curseChance = 14, curseDmg = 65, killHealMana = 143, killSoulChance = 35 }
		},
		[17] = {
			power = "Banda da Finalidade",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +7% Pen. Armadura | [HP <=50%] +15% Dano | [Trade-off] +12% Dano Recebido",
			stats = { melee = 2, armorPenPct = 7, lowHpOffPct = 15, berserkTakenPct = 12 }
		},
		[22] = { power = "Circuito Final do Trovão", desc = "[Passivo] +1 Fist, +1 ML, +4% Dano Crítico", stats = { fist = 1, ml = 1, critDamage = 4 } },
		[23] = { power = "Selo Final da Harmonia", desc = "[Passivo] +1 Fist, +1 ML, +5% Eficácia Poções", stats = { fist = 1, ml = 1, potionAmpPct = 5 } },
	},
	[2164] = { -- Might Ring
		[16] = {
			power = "Anel da Resistência",
			desc = "[Passivo] -2% Dano Recebido, +6% Res. Física | [HP <=45%] -7% Dano Recebido",
			stats = { reductionPct = 2, lowHpDefPct = 7, physResPct = 6 }
		},
		[18] = {
			power = "Dedo da Égide",
			desc = "[Passivo] -3% Dano Recebido | [Ao sofrer golpe >=12% Max HP deixando HP <=28%] -35% Dano do golpe, limpa Sangramento/Slow e Barreira de 11% Max HP (máx. 750, dura 4.5s; Recarga: 50s)",
			stats = { reductionPct = 3 },
			mechanics = {
				{ kind = "last_stand", id = "i2164_v18_ls", thresholdPct = 28, hitMitigatePct = 35, cleanse = true, barrierPct = 11, icdMs = 50000, effect = CONST_ME_HOLYAREA }
			}
		},
		[22] = { power = "Barreira Relâmpago", desc = "[Passivo] -2% Dano Recebido, +2% Res. Energia", stats = { reductionPct = 2, energyResPct = 2 } },
		[23] = { power = "Postura Impenetrável", desc = "[Passivo] -3% Dano Recebido, +2% Reflexão", stats = { reductionPct = 3, reflectPct = 2 } },
	},
	[6300] = { -- Death Ring
		[12] = {
			power = "Anel do Ocaso",
			desc = "[Passivo] +5% Dano Death, +5% Dano em alvo <=40% HP, +6% Dano em alvo com DoT | [Ao abater monstro] +63 Mana (Recarga: 1.5s)",
			stats = { deathPct = 5, executePct = 5, dotAmpPct = 6, killHealMana = 63 }
		},
		[17] = {
			power = "Selo da Ceifa",
			desc = "[Passivo] +3% Chance Crítica, +1% Dano em alvo <=40% HP | [Ao abater monstro] +101 HP (Recarga: 1.5s) | [Ao usar poção] +12% Dano fora de PZ (4s) (Recarga: 8s)",
			stats = { critChance = 3, executePct = 1, killHealHp = 101, potionFuryPct = 12 }
		}
	},
	[2167] = { -- Energy Ring
		[11] = {
			power = "Anel da Combustão",
			desc = "[Passivo] +1 ML, +6% Dano Fogo | [Sob Utamo Vita] -9% Dano Recebido",
			stats = { ml = 1, firePct = 6, manaShieldEffPct = 9 }
		},
		[12] = {
			power = "Circuito Utamo",
			desc = "[Passivo] +1 ML | [Sob Utamo Vita] -13% Dano Recebido | [Ao sofrer golpe sob Utamo Vita] +55 Mana (Recarga: 2.6s)",
			stats = { ml = 1, manaShieldEffPct = 13 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "i2167_v12_msa", manaRestore = 55, icdMs = 2600, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Circuito Utamo Voltaico",
			desc = "[Passivo] +1 ML, +5% Dano Energia | [Sob Utamo Vita] -12% Dano Recebido | [Ao sofrer golpe sob Utamo Vita] +55 Mana (Recarga: 2.5s)",
			stats = { ml = 1, energyPct = 5, manaShieldEffPct = 12 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "i2167_v19_msa", manaRestore = 55, icdMs = 2500, effect = CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT }
			}
		}
	},
	[2165] = { -- Stealth Ring
		[15] = {
			power = "Anel da Emboscada",
			desc = "[Passivo] +2 Distance, +2% Esquiva (Recarga global 1.2s) | [Alvo >=4 SQMs] +5% Dano",
			stats = { distance = 2, dodgePct = 2, sniperPct = 5 }
		}
	},
	[2209] = { -- Club Ring
		[14] = {
			power = "Anel de Impacto Arcano",
			desc = "[Passivo] +1 ML, +5% Dano Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -26% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, icePct = 5, frostSlowChance = 14, frostSlowPct = 26 }
		}
	},
	[2179] = { -- Gold Ring
		[11] = {
			power = "Aro Dourado",
			desc = "[Passivo] +1 ML, +3% Chance Crítica | [Mana >=70%] +7% Dano",
			stats = { ml = 1, critChance = 3, highManaDmgPct = 7 }
		}
	},
	[2124] = { -- Crystal Ring
		[14] = {
			power = "Selo Cristalino",
			desc = "[Passivo] +1 ML, +6% Dano Gelo, +8% Dano em alvo com Slow",
			stats = { ml = 1, icePct = 6, ccAmpPct = 8 }
		}
	},
	[10310] = { -- Claw of 'The Noxious Spawn'
		[13] = {
			power = "Garra Peçonhenta",
			desc = "[Passivo] +1 ML, +2% Dano Terra, +7% Dano em alvo com DoT | [Ao acertar Terra/Físico: 15% chance] Veneno de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, earthPct = 2, dotAmpPct = 7, poisonChance = 15, poisonDmg = 70 }
		}
	},
	[2168] = { -- Life Ring
		[13] = {
			power = "Anel da Vida Eterna",
			desc = "[Passivo] +1 ML, +1% Eficácia de Curas | [Ao curar] Pulso Vital em aliado ferido a 4 SQMs: cura 150 + 1.4x ML (50% solo; Recarga: 4.5s)",
			stats = { ml = 1, healAmpPct = 1 },
			mechanics = {
				{ kind = "ally_pulse", id = "i2168_v13_pls", trigger = "heal", healBase = 150, scaleStat = "ml", scaleMult = 1.4, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[22] = { power = "Pulso Vital Voltaico", desc = "[Passivo] +20 Regen. Mana, +15 Regen. Vida", stats = { manaRegen = 20, hpRegen = 15 } },
		[23] = { power = "Alento de Lótus", desc = "[Passivo] +25 Regen. Vida, +20 Regen. Mana", stats = { hpRegen = 25, manaRegen = 20 } },
	},
	-- === AMULETOS ===
	[8266] = { -- Koshei's Ancient Amulet
		[12] = {
			power = "Pacto da Filactéria",
			desc = "[Passivo] +6% Dano Death, 3% do dano Death/Energia em Mana (50% PvP) | [Ao sofrer golpe >=12% Max HP deixando HP <=28%] -35% Dano do golpe, limpa Sangramento/Slow e Barreira de 10% Max HP (máx. 750, dura 4.5s; Recarga: 50s)",
			stats = { siphonManaPct = 3, deathPct = 6 },
			mechanics = {
				{ kind = "last_stand", id = "i8266_v12_ls", thresholdPct = 28, hitMitigatePct = 35, cleanse = true, barrierPct = 10, icdMs = 50000, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[26182] = { -- Collar of Blue Plasma
		[15] = {
			power = "Amuleto Astral",
			desc = "[Passivo] +2 Distance, +10% Cura/Mana de Poções, +4% Dano extra Holy em golpe Físico puro (50% PvP) | [Ao usar poção] +137 Mana (Recarga: 8s)",
			stats = { distance = 2, potionAmpPct = 10, holyProcPct = 4, potionExtraMana = 137 }
		},
		[16] = {
			power = "Colar do Bastião",
			desc = "[Passivo] +2 Distance, +200 Max HP, +10% Cura/Mana de Poções | [Ao usar poção] Barreira de 6% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { distance = 2, maxHp = 200, potionAmpPct = 10, potionBarrierPct = 6 }
		}
	},
	[26199] = { -- Collar of Green Plasma
		[13] = {
			power = "Infusão Esmeralda",
			desc = "[Passivo] +1 ML, +12% Cura/Mana de Poções, +1% Eficácia de Curas | [Ao usar poção] limpa 1 debuff (DoT/Slow) (Recarga: 8s)",
			stats = { ml = 1, potionAmpPct = 12, healAmpPct = 1, potionCleanse = true }
		},
		[14] = {
			power = "Colar Boreal",
			desc = "[Passivo] +2 ML, +10% Cura/Mana de Poções, +5% Dano Gelo | [Ao usar poção] +137 Mana (Recarga: 8s)",
			stats = { ml = 2, potionAmpPct = 10, icePct = 5, potionExtraMana = 137 }
		},
		[19] = {
			power = "Colar de Plasma Voltaico",
			desc = "[Passivo] +2 ML, +6% Dano Crítico, +5% Dano Energia, +10% Cura/Mana de Poções | [Ao usar poção] +135 Mana (Recarga: 8s)",
			stats = { ml = 2, critDamage = 6, energyPct = 5, potionAmpPct = 10, potionExtraMana = 135 }
		}
	},
	[10221] = { -- Shockwave Amulet
		[16] = {
			power = "Guarda de Choque",
			desc = "[Passivo] +6% Cura/Mana de Poções, -3% Dano Recebido, +1% Esquiva (Recarga global 1.2s) | [Ao usar poção] +19 Velocidade (10.5s) (Recarga: 8s)",
			stats = { potionAmpPct = 6, reductionPct = 3, dodgePct = 1, potionSpeed = 19 }
		},
		[18] = {
			power = "Bastião Voltaico",
			desc = "[Passivo] +2 Shielding, -3% Dano Recebido, 3% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP), +5% Res. Física",
			stats = { shielding = 2, reductionPct = 3, reflectPct = 3, physResPct = 5 }
		},
		[19] = {
			power = "Amuleto da Onda de Choque",
			desc = "[Passivo] +2 ML, +6% Dano Energia, +10% Res. Energia | [Ao acertar Energia/Físico: 14% chance] Arco em até 2 monstros por 80 Energia (Recarga: 1.6s)",
			stats = { ml = 2, energyPct = 6, energyResPct = 10, chainShockChance = 14, chainShockDmg = 80 }
		}
	},
	[26184] = { -- Collar of Red Plasma
		[17] = {
			power = "Coração Rubro",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +2% Life Leech, +7% Cura/Mana de Poções | [Ao usar poção] +5% Dano fora de PZ (4s) (Recarga: 8s)",
			stats = { melee = 2, lifeLeech = 2, potionAmpPct = 7, potionFuryPct = 5 }
		},
		[18] = {
			power = "Colar Rubro Blindado",
			desc = "[Passivo] +2 Shielding, +161 Max HP, +8% Cura/Mana de Poções | [Ao usar poção] Barreira de 6% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { shielding = 2, maxHp = 161, potionAmpPct = 8, potionBarrierPct = 6 }
		}
	},
	[25423] = { -- Ferumbras' Amulet (Multi-Tier: T1 + T2)
		tiers = {
		[1] = {
			[11] = {
				power = "Relíquia Pírica",
				desc = "[Passivo] +2 ML, +2% Mana Leech, +4% Dano Fogo | [Ao atacar] Restaura +41 Mana (Recarga: 2.2s)",
				stats = { ml = 2, manaLeech = 2, firePct = 4 },
				mechanics = {
					{ kind = "mana_refund", id = "i25423_v11_mrf", trigger = "attack", refundMana = 41, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
				}
			},
			[12] = {
				power = "Relíquia Sombria",
				desc = "[Passivo] +2 ML, +2% Mana Leech, +5% Res. Death | [Sob Utamo Vita] -7% Dano Recebido",
				stats = { ml = 2, manaLeech = 2, manaShieldEffPct = 7, deathResPct = 5 }
			},
			[19] = {
				power = "Amuleto de Ferumbras Voltaico",
				desc = "[Passivo] +2 ML, +5% Dano Energia, +150 Mana Máx. | [Mana >=70%] +6% Dano",
				stats = { ml = 2, energyPct = 5, maxMana = 150, highManaDmgPct = 6 }
			},
			[22] = { power = "Talismã Voltaico de Ferumbras", desc = "[Passivo] +2 Fist, +4% Dano Energia, +4% Dano Crítico", stats = { fist = 2, energyPct = 4, critDamage = 4 } },
			[23] = { power = "Talismã Vital de Ferumbras", desc = "[Passivo] +2 Fist, +6% Eficácia Cura, -2% Dano Recebido", stats = { fist = 2, healAmpPct = 6, reductionPct = 2 } }
		},
		[2] = {
			[11] = {
				power = "Relíquia Pírica Primordial",
				desc = "[Passivo] +3 ML, +2% Mana Leech, +5% Dano Fogo | [Ao atacar] Restaura +75 Mana (Recarga: 2.1s)",
				stats = { ml = 3, manaLeech = 2, firePct = 5 },
				mechanics = {
					{ kind = "mana_refund", id = "i25423_t2_v11_mrf", trigger = "attack", refundMana = 75, icdMs = 2100, effect = CONST_ME_MAGIC_BLUE }
				}
			},
			[12] = {
				power = "Relíquia Sombria Primordial",
				desc = "[Passivo] +3 ML, +2% Mana Leech, +7% Res. Death | [Sob Utamo Vita] -9% Dano Recebido e restaura +95 Mana (Recarga: 2.4s)",
				stats = { ml = 3, manaLeech = 2, manaShieldEffPct = 9, deathResPct = 7 },
				mechanics = {
					{ kind = "mana_shield_absorb", id = "i25423_t2_v12_msa", manaRestore = 95, icdMs = 2400, effect = CONST_ME_MORTAREA }
				}
			},
			[19] = {
				power = "Amuleto de Ferumbras Voltaico Primordial",
				desc = "[Passivo] +3 ML, +6% Dano Energia, +200 Max Mana | [Mana >=70%] +8% Dano",
				stats = { ml = 3, energyPct = 6, maxMana = 200, highManaDmgPct = 8 }
			},
			[22] = {
				power = "Talismã Voltaico de Ferumbras Primordial",
				desc = "[Passivo] +2 Fist, +5% Dano Energia, +5% Dano Crítico, +2% Chance Crítica",
				stats = { fist = 2, energyPct = 5, critDamage = 5, critChance = 2 }
			},
			[23] = {
				power = "Talismã Vital de Ferumbras Primordial",
				desc = "[Passivo] +2 Fist, +7% Eficácia Cura, -3% Dano Recebido, +100 Max HP",
				stats = { fist = 2, healAmpPct = 7, reductionPct = 3, maxHp = 100 }
			}
		}
		}
	},
	[23554] = { -- Glooth Amulet
		[13] = {
			power = "Catalisador Alquímico",
			desc = "[Passivo] +14% Cura/Mana de Poções, +1% Eficácia de Curas | [Ao usar poção] +320 HP (Recarga: 8s)",
			stats = { potionAmpPct = 14, healAmpPct = 1, potionExtraHp = 320 }
		},
		[14] = {
			power = "Frasco Criogênico",
			desc = "[Passivo] +14% Cura/Mana de Poções, +4% Dano Gelo | [Ao usar poção] +279 Mana (Recarga: 8s)",
			stats = { potionAmpPct = 14, icePct = 4, potionExtraMana = 279 }
		}
	},
	[15403] = { -- Necklace of the Deep
		[14] = {
			power = "Pérola Abissal",
			desc = "[Passivo] +4% Dano Gelo, +8% Res. Gelo | [Sob Utamo Vita] -11% Dano Recebido",
			stats = { icePct = 4, manaShieldEffPct = 11, iceResPct = 8 }
		},
		[18] = {
			power = "Baluarte Abissal",
			desc = "[Passivo] +105 Max HP, -3% Dano Recebido, +5% Res. Death | [HP <=45%] -5% Dano Recebido",
			stats = { maxHp = 105, reductionPct = 3, lowHpDefPct = 5, deathResPct = 5 }
		}
	},
	[18407] = { -- Prismatic Necklace (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[15] = {
				power = "Talismã Prismático",
				desc = "[Passivo] +2 Distance, +6 Velocidade, +1% Esquiva (Recarga global 1.2s) | [Ao esquivar] Barreira de 3% Max HP (teto 15% HP/750, dura 4s; Recarga: 7s)",
				stats = { distance = 2, speed = 6, dodgePct = 1 },
				mechanics = {
					{ kind = "barrier", id = "i18407_v15_bar", trigger = "on_dodge", durationMs = 4000, pctMaxHp = 3, icdMs = 7000, effect = CONST_ME_MAGIC_BLUE }
				}
			},
			[16] = {
				power = "Talismã Sentinela",
				desc = "[Passivo] +7% Cura/Mana de Poções, -3% Dano Recebido | [HP <=45%] -6% Dano Recebido | [Ao usar poção] Barreira de 4% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
				stats = { potionAmpPct = 7, reductionPct = 3, lowHpDefPct = 6, potionBarrierPct = 4 }
			},
			[19] = {
				power = "Talismã Prismático Voltaico",
				desc = "[Passivo] +1 ML, +10 Velocidade, -3% Dano Recebido, +8% Res. Energia | [Ao esquivar] Barreira de 5% Max HP (teto 15% HP/750, dura 4s; Recarga: 7s)",
				stats = { ml = 1, speed = 10, reductionPct = 3, energyResPct = 8 },
				mechanics = {
					{ kind = "barrier", id = "i18407_v19_bar", trigger = "on_dodge", durationMs = 4000, pctMaxHp = 5, icdMs = 7000, effect = CONST_ME_ENERGYHIT }
				}
			},
			[22] = { power = "Colar Prismático da Centelha", desc = "[Passivo] +3% Dano Energia, +4% Dano Crítico, +2% Res. Energia", stats = { energyPct = 3, critDamage = 4, energyResPct = 2 } },
			[23] = { power = "Colar Prismático do Santuário", desc = "[Passivo] -3% Dano Recebido, +5% Eficácia Cura, +2% Res. Física", stats = { reductionPct = 3, healAmpPct = 5, physResPct = 2 } }
		},
		[2] = {
			[15] = {
				power = "Talismã Prismático Primordial",
				desc = "[Passivo] +2 Distance, +9 Velocidade, +2% Esquiva (Recarga global 1.2s) | [Ao esquivar] Barreira de 4% Max HP (teto 15% HP/750; Recarga: 6.5s)",
				stats = { distance = 2, speed = 9, dodgePct = 2 },
				mechanics = {
					{ kind = "barrier", id = "i18407_t2_v15_bar", trigger = "on_dodge", durationMs = 4000, pctMaxHp = 4, icdMs = 6500, effect = CONST_ME_MAGIC_BLUE }
				}
			},
			[16] = {
				power = "Talismã Sentinela Primordial",
				desc = "[Passivo] +9% Cura/Mana Poções, -4% Dano Recebido | [HP <=45%] -7% Dano Recebido | [Ao usar poção] Barreira 5% Max HP (Recarga: 7.5s)",
				stats = { potionAmpPct = 9, reductionPct = 4, lowHpDefPct = 7, potionBarrierPct = 5 }
			},
			[19] = {
				power = "Talismã Prismático Voltaico Primordial",
				desc = "[Passivo] +2 ML, +12 Velocidade, -3% Dano Recebido, +9% Res. Energia | [Ao esquivar] Barreira de 6% Max HP (teto 15% HP/750; Recarga: 6.5s)",
				stats = { ml = 2, speed = 12, reductionPct = 3, energyResPct = 9 },
				mechanics = {
					{ kind = "barrier", id = "i18407_t2_v19_bar", trigger = "on_dodge", durationMs = 4000, pctMaxHp = 6, icdMs = 6500, effect = CONST_ME_ENERGYHIT }
				}
			},
			[22] = {
				power = "Colar Prismático da Centelha Primordial",
				desc = "[Passivo] +1 Fist, +4% Dano Energia, +5% Dano Crítico, +4% Res. Energia",
				stats = { fist = 1, energyPct = 4, critDamage = 5, energyResPct = 4 }
			},
			[23] = {
				power = "Colar Prismático do Santuário Primordial",
				desc = "[Passivo] +1 Fist, -4% Dano Recebido, +6% Eficácia Cura, +4% Res. Física",
				stats = { fist = 1, reductionPct = 4, healAmpPct = 6, physResPct = 4 }
			}
		},
		[3] = {
			[15] = {
				power = "Talismã Prismático Astral",
				desc = "[Passivo] +3 Distance, +12 Velocidade, +3% Esquiva (Recarga global 1.2s) | [Ao esquivar] Barreira de 6% Max HP (teto 15% HP/750; Recarga: 6s)",
				stats = { distance = 3, speed = 12, dodgePct = 3 },
				mechanics = {
					{ kind = "barrier", id = "i18407_t3_v15_bar", trigger = "on_dodge", durationMs = 4500, pctMaxHp = 6, icdMs = 6000, effect = CONST_ME_HOLYDAMAGE }
				}
			},
			[16] = {
				power = "Talismã Sentinela Astral",
				desc = "[Passivo] +11% Cura/Mana Poções, -4% Dano Recebido, +140 Max HP | [HP <=45%] -8% Dano | [Ao usar poção] Barreira 7% Max HP (Recarga: 7s)",
				stats = { potionAmpPct = 11, reductionPct = 4, lowHpDefPct = 8, maxHp = 140, potionBarrierPct = 7 }
			},
			[19] = {
				power = "Talismã Prismático Voltaico Astral",
				desc = "[Passivo] +3 ML, +14 Velocidade, -4% Dano Recebido, +11% Res. Energia | [Ao esquivar] Barreira de 8% Max HP (teto 15% HP/750; Recarga: 6s)",
				stats = { ml = 3, speed = 14, reductionPct = 4, energyResPct = 11 },
				mechanics = {
					{ kind = "barrier", id = "i18407_t3_v19_bar", trigger = "on_dodge", durationMs = 4500, pctMaxHp = 8, icdMs = 6000, effect = CONST_ME_ENERGYAREA }
				}
			},
			[22] = {
				power = "Colar Prismático da Centelha Astral",
				desc = "[Passivo] +2 Fist, +5% Dano Energia, +6% Dano Crítico, +6% Res. Energia | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 430; Recarga: 2.6s)",
				stats = { fist = 2, energyPct = 5, critDamage = 6, energyResPct = 6 },
				mechanics = {
					{ kind = "echo_strike", id = "i18407_t3_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 430, delayMs = 150, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Colar Prismático do Santuário Astral",
				desc = "[Passivo] +2 Fist, -4% Dano Recebido, +7% Eficácia Cura, +6% Res. Física | [Ao atacar: 18% chance] Barreira de 300 HP por 4s (Recarga: 4.8s)",
				stats = { fist = 2, reductionPct = 4, healAmpPct = 7, physResPct = 6 },
				mechanics = {
					{ kind = "barrier", id = "i18407_t3_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 300, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		}
		}
	},
	[10219] = { -- Sacred Tree Amulet
		[13] = {
			power = "Bênção da Árvore Sagrada",
			desc = "[Passivo] +1% Eficácia de Curas, +11% Dano Terra | [Ao sofrer golpe >=12% Max HP deixando HP <=30%] -30% Dano do golpe, limpa Sangramento/Slow e Barreira de 12% Max HP (máx. 750, dura 4.5s; Recarga: 50s)",
			stats = { healAmpPct = 1, earthPct = 11 },
			mechanics = {
				{ kind = "last_stand", id = "i10219_v13_ls", thresholdPct = 30, hitMitigatePct = 30, cleanse = true, barrierPct = 12, icdMs = 50000, effect = CONST_ME_PLANTATTACK }
			}
		},
		[16] = {
			power = "Escudo de Seiva",
			desc = "[Passivo] -4% Dano Recebido, +7% Res. Terra | [Ao sofrer golpe >=4% Max HP] Barreira de 6% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 9s)",
			stats = { reductionPct = 4, earthResPct = 7 },
			mechanics = {
				{ kind = "barrier", id = "i10219_v16_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 6, icdMs = 9000, effect = CONST_ME_GREEN_RINGS }
			}
		}
	},
	[2171] = { -- Platinum Amulet
		[15] = {
			power = "Medalhão de Platina",
			desc = "[Passivo] +2 Distance, +8% Pen. Armadura, +7% Res. Física",
			stats = { distance = 2, armorPenPct = 8, physResPct = 7 }
		}
	},
	[2198] = { -- Elven Amulet
		[13] = {
			power = "Amuleto dos Elfos",
			desc = "[Passivo] +1 ML, +1% Eficácia de Curas, +3% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, healAmpPct = 1, dodgePct = 3 }
		}
	},
	[7887] = { -- Terra Amulet
		[13] = {
			power = "Talismã Telúrico",
			desc = "[Passivo] +1 ML, +7% Dano Terra, +13% Res. Terra",
			stats = { ml = 1, earthPct = 7, earthResPct = 13 }
		}
	},
	[7888] = { -- Glacier Amulet
		[14] = {
			power = "Pingente Glacial",
			desc = "[Passivo] +1 ML, +5% Dano Gelo, +6% Dano em alvo com Slow, +8% Res. Gelo",
			stats = { ml = 1, icePct = 5, ccAmpPct = 6, iceResPct = 8 }
		}
	},
	[7890] = { -- Magma Amulet
		[11] = {
			power = "Amuleto Magmático",
			desc = "[Passivo] +1 ML, +5% Dano Fogo, +8% Res. Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, firePct = 5, fireResPct = 8, burnChance = 12, burnDmg = 65 }
		}
	},
	[2201] = { -- Dragon Necklace
		[11] = {
			power = "Colar do Dragão Ígneo",
			desc = "[Passivo] +1 ML, +5% Dano Fogo, +6% Dano em alvo com DoT, +8% Res. Fogo",
			stats = { ml = 1, firePct = 5, dotAmpPct = 6, fireResPct = 8 }
		}
	},
	[10220] = { -- Leviathan's Amulet
		[14] = {
			power = "Amuleto do Leviatã",
			desc = "[Passivo] +1 ML, +5% Dano Gelo, +8% Res. Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, icePct = 5, iceResPct = 8, frostSlowChance = 14, frostSlowPct = 28 }
		},
		[16] = {
			power = "Escama do Leviatã",
			desc = "[Passivo] +140 Max HP, -2% Dano Recebido, +9% Res. Gelo",
			stats = { maxHp = 140, reductionPct = 2, iceResPct = 9 }
		}
	},
	[2136] = { -- Demonbone Amulet
		[12] = {
			power = "Osso Demoníaco",
			desc = "[Passivo] +2 ML, +2% Life Leech, +4% Dano Death",
			stats = { ml = 2, lifeLeech = 2, deathPct = 4 }
		},
		[17] = {
			power = "Colar de Osso",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +3% Life Leech, +1% Dano em alvo <=40% HP",
			stats = { melee = 2, lifeLeech = 3, executePct = 1 }
		}
	},
	[24717] = { -- Enchanted Werewolf Amulet
		[17] = {
			power = "Frenesi do Lobisomem",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +13 Velocidade | [Ao acertar Físico: 12% chance] Sangramento de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { melee = 2, speed = 13, bleedChance = 12, bleedDmg = 60 }
		},
		[22] = { power = "Amuleto Lupino da Tormenta", desc = "[Passivo] +1 Fist, +3% Chance Crítica, +1% Life Leech", stats = { fist = 1, critChance = 3, lifeLeech = 1 } },
		[23] = { power = "Amuleto Lupino Guardião", desc = "[Passivo] +1 Fist, -2% Dano Recebido, +4% Eficácia Cura", stats = { fist = 1, reductionPct = 2, healAmpPct = 4 } },
	},
	[21691] = { -- Shrunken Head Necklace
		[12] = {
			power = "Colar Ritualístico",
			desc = "[Passivo] +1 ML, +15 Velocidade | [Ao acertar Death/Energia/Físico: 14% chance] Maldição de 80/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, speed = 15, curseChance = 14, curseDmg = 80 }
		}
	},
	[11329] = { -- Wailing Widow's Necklace
		[12] = {
			power = "Colar da Viúva",
			desc = "[Passivo] +1 ML, +5% Dano Death, 2% do dano Death/Energia em Mana (50% PvP) | [Ao abater monstro] +115 Mana (Recarga: 1.5s)",
			stats = { ml = 1, siphonManaPct = 2, deathPct = 5, killHealMana = 115 }
		},
		[14] = {
			power = "Lamento Sombrio",
			desc = "[Passivo] +1 ML, +19% Res. Death | [Ao acertar Gelo/Físico: 12% chance] Slow de -26% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, deathResPct = 19, frostSlowChance = 12, frostSlowPct = 26 }
		}
	},
	[2133] = { -- Ruby Necklace
		[11] = {
			power = "Colar de Rubi",
			desc = "[Passivo] +2 ML, +7% Dano Crítico, +5% Dano Fogo",
			stats = { ml = 2, critDamage = 7, firePct = 5 }
		}
	},
	[12424] = { -- Ornamented Brooch
		[14] = {
			power = "Broche Glacial",
			desc = "[Passivo] +2 ML, +5% Dano Gelo | [Mana >=70%] +6% Dano",
			stats = { ml = 2, icePct = 5, highManaDmgPct = 6 }
		}
	},
	[2131] = { -- Star Amulet
		[11] = {
			power = "Amuleto Solar",
			desc = "[Passivo] +1 ML, +3% Chance Crítica, +5% Dano Fogo",
			stats = { ml = 1, critChance = 3, firePct = 5 }
		},
		[15] = {
			power = "Estrela Guia",
			desc = "[Passivo] +2 Distance, +5% Dano Holy | [Alvo >=4 SQMs] +6% Dano",
			stats = { distance = 2, holyPct = 5, sniperPct = 6 }
		},
		[19] = {
			power = "Amuleto da Centelha Estelar",
			desc = "[Passivo] +1 ML, +3% Chance Crítica, +5% Dano Energia",
			stats = { ml = 1, critChance = 3, energyPct = 5 }
		}
	},
	[2130] = { -- Golden Amulet
		[13] = {
			power = "Amuleto Dourado",
			desc = "[Passivo] +1 ML, +10% Cura/Mana de Poções, +1% Eficácia de Curas",
			stats = { ml = 1, potionAmpPct = 10, healAmpPct = 1 }
		},
		[14] = {
			power = "Medalhão Áureo",
			desc = "[Passivo] +1 ML, +3% Chance Crítica | [Mana >=70%] +8% Dano",
			stats = { ml = 1, critChance = 3, highManaDmgPct = 8 }
		}
	},
	[2170] = { -- Silver Amulet
		[12] = {
			power = "Amuleto de Prata",
			desc = "[Passivo] +1 ML, +9% Res. Death | [Sob Utamo Vita] -11% Dano Recebido",
			stats = { ml = 1, manaShieldEffPct = 11, deathResPct = 9 }
		},
		[13] = {
			power = "Talismã Argênteo",
			desc = "[Passivo] +1 ML, +1% Eficácia de Curas, +26% Res. Terra",
			stats = { ml = 1, healAmpPct = 1, earthResPct = 26 }
		}
	},
	[2135] = { -- Scarab Amulet
		[12] = {
			power = "Amuleto do Escaravelho",
			desc = "[Passivo] +1 ML, +6% Dano Death | [Ao acertar Death/Energia/Físico: 12% chance] Maldição de 80/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, deathPct = 6, curseChance = 12, curseDmg = 80 }
		},
		[13] = {
			power = "Escaravelho das Areias",
			desc = "[Passivo] +1 ML, +7% Dano Terra | [Ao acertar Terra/Físico: 12% chance] Veneno de 95/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, earthPct = 7, poisonChance = 12, poisonDmg = 95 }
		}
	},
	[2161] = { -- Strange Talisman
		[11] = {
			power = "Talismã Estranho",
			desc = "[Passivo] +1 ML, +6% Dano Fogo, +11% Res. Energia",
			stats = { ml = 1, firePct = 6, energyResPct = 11 }
		}
	},
	[7889] = { -- Lightning Pendant
		[19] = {
			power = "Pingente do Relâmpago",
			desc = "[Passivo] +1 ML, +6% Dano Energia, +11% Res. Energia | [Ao acertar Energia/Físico: 12% chance] Arco em até 2 monstros por 70 Energia (Recarga: 1.6s)",
			stats = { ml = 1, energyPct = 6, energyResPct = 11, chainShockChance = 12, chainShockDmg = 70 }
		}
	},
	-- === MOCHILAS ===
	[10521] = { -- Moon Backpack
		[12] = {
			power = "Alforje Lunar",
			desc = "[Passivo] +21 Mana/s, -28% Peso na Backpack | [Ao abater monstro] +155 Mana (Recarga: 1.5s) | [Ao abater monstro: 30% chance] +1 Soul (Recarga: 12s)",
			stats = { manaRegen = 21, bagWeightReductionPct = 28, killHealMana = 155, killSoulChance = 30 }
		},
		[13] = {
			power = "Mochila da Maré Viva",
			desc = "[Passivo] +47 Mana/s, -40% Peso na Backpack, +1% Eficácia de Curas",
			stats = { manaRegen = 47, bagWeightReductionPct = 40, healAmpPct = 1 }
		},
		[14] = {
			power = "Bolsa do Plenilúnio",
			desc = "[Passivo] +20 Mana/s, -31% Peso na Backpack | [Cap livre >=500 oz] +18 Velocidade",
			stats = { manaRegen = 20, bagWeightReductionPct = 31, capSpeedThreshold = 500, capSpeedBonus = 18 }
		},
		[19] = {
			power = "Mochila do Relâmpago Lunar",
			desc = "[Passivo] +24 Mana/s, -30% Peso na Backpack | [Ao abater monstro] +160 Mana (Recarga: 1.5s) | [Ao abater monstro: 30% chance] +1 Soul (Recarga: 12s)",
			stats = { manaRegen = 24, bagWeightReductionPct = 30, killHealMana = 160, killSoulChance = 30 }
		}
	},
	[2365] = { -- Backpack of Holding
		[13] = {
			power = "Espaço Dimensional",
			desc = "[Passivo] +232 Max Mana, -38% Peso na Backpack, +9% Cura/Mana de Poções",
			stats = { maxMana = 232, bagWeightReductionPct = 38, potionAmpPct = 9 }
		},
		[16] = {
			power = "Bolsa de Provisões",
			desc = "[Passivo] -26% Peso na Backpack, +10% Cura/Mana de Poções | [Ao usar poção] +190 HP, limpa 1 debuff (DoT/Slow) (Recarga: 8s)",
			stats = { bagWeightReductionPct = 26, potionAmpPct = 10, potionExtraHp = 190, potionCleanse = true }
		},
		[19] = {
			power = "Mochila Dimensional Voltaica",
			desc = "[Passivo] +200 Max Mana, -38% Peso na Backpack, +10% Cura/Mana de Poções | [Ao usar poção] +18 Velocidade (10.5s) (Recarga: 8s)",
			stats = { maxMana = 200, bagWeightReductionPct = 38, potionAmpPct = 10, potionSpeed = 18 }
		}
	},
	[10518] = { -- Demon Backpack
		[17] = {
			power = "Mochila de Campanha",
			desc = "[Passivo] -18% Peso na Backpack, +6% Cura/Mana de Poções | [Ao abater monstro] +157 HP, +15 Velocidade (9s) (Recarga: 1.5s)",
			stats = { bagWeightReductionPct = 18, potionAmpPct = 6, killHealHp = 157, killHasteSpeed = 15 }
		},
		[18] = {
			power = "Mochila de Suprimentos",
			desc = "[Passivo] +27 HP/s, -28% Peso na Backpack | [Ao usar poção] Barreira de 6% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { hpRegen = 27, bagWeightReductionPct = 28, potionBarrierPct = 6 }
		}
	},
	[26181] = { -- Energetic Backpack
		[12] = {
			power = "Condutor Portátil",
			desc = "[Passivo] +25 Mana/s, -33% Peso na Backpack | [Ao usar poção] +28 Velocidade (10.5s) (Recarga: 8s)",
			stats = { manaRegen = 25, bagWeightReductionPct = 33, potionSpeed = 28 }
		},
		[15] = {
			power = "Alforje Cinético",
			desc = "[Passivo] +6 Velocidade, -23% Peso na Backpack | [Cap livre >=700 oz] +11 Velocidade e +2% Esquiva",
			stats = { speed = 6, bagWeightReductionPct = 23, capSpeedThreshold = 700, capSpeedBonus = 11, capDodgeBonus = 2 }
		}
	},
	[18393] = { -- Mushroom Backpack
		[11] = {
			power = "Mochila Fúngica",
			desc = "[Passivo] +1 ML, +16 Mana/s, +1 Soul/12s fora de PZ, -26% Peso na Backpack",
			stats = { ml = 1, manaRegen = 16, soulRegen = 1, bagWeightReductionPct = 26 }
		}
	},
	[15646] = { -- Buggy Backpack
		[13] = {
			power = "Mochila Quitina",
			desc = "[Passivo] +34 Mana/s, -38% Peso na Backpack, +1% Eficácia de Curas | [Ao usar poção] +347 HP (Recarga: 8s)",
			stats = { manaRegen = 34, bagWeightReductionPct = 38, healAmpPct = 1, potionExtraHp = 347 }
		}
	},
	[5926] = { -- Pirate Backpack
		[15] = {
			power = "Mochila do Corsário",
			desc = "[Passivo] -22% Peso na Backpack, +9% Cura/Mana de Poções | [Ao abater monstro] +82 Mana, +19 Velocidade (9s) (Recarga: 1.5s)",
			stats = { bagWeightReductionPct = 22, potionAmpPct = 9, killHealMana = 82, killHasteSpeed = 19 }
		}
	},
	[10522] = { -- Crown Backpack
		[15] = {
			power = "Mochila da Coroa",
			desc = "[Passivo] -27% Peso na Backpack, +15% Cura/Mana de Poções | [Ao usar poção] limpa 1 debuff (DoT/Slow) (Recarga: 8s)",
			stats = { bagWeightReductionPct = 27, potionAmpPct = 15, potionCleanse = true }
		},
		[18] = {
			power = "Provisão Real",
			desc = "[Passivo] -15% Peso na Backpack, +8% Cura/Mana de Poções | [Ao usar poção] +80 HP, Barreira de 6% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { bagWeightReductionPct = 15, potionAmpPct = 8, potionExtraHp = 80, potionBarrierPct = 6 }
		}
	},
	[5801] = { -- Jewelled Backpack
		[11] = {
			power = "Mochila Cravejada",
			desc = "[Passivo] +1 ML, -38% Peso na Backpack | [Ao usar poção] +216 Mana (Recarga: 8s)",
			stats = { ml = 1, bagWeightReductionPct = 38, potionExtraMana = 216 }
		},
		[12] = {
			power = "Cofre de Gemas",
			desc = "[Passivo] +210 Max Mana, -27% Peso na Backpack, +12% Cura/Mana de Poções",
			stats = { maxMana = 210, bagWeightReductionPct = 27, potionAmpPct = 12 }
		},
		[19] = {
			power = "Mochila Cravejada da Tormenta",
			desc = "[Passivo] +1 ML, +4% Dano Energia, -35% Peso na Backpack | [Ao usar poção] +180 Mana (Recarga: 8s)",
			stats = { ml = 1, energyPct = 4, bagWeightReductionPct = 35, potionExtraMana = 180 }
		}
	},
	[11243] = { -- Dragon Backpack
		[11] = {
			power = "Alforje Dracônico",
			desc = "[Passivo] -25% Peso na Backpack, +4% Dano Fogo, +6% Res. Fogo",
			stats = { bagWeightReductionPct = 25, firePct = 4, fireResPct = 6 }
		},
		[17] = {
			power = "Mochila do Dragão",
			desc = "[Passivo] +179 Max HP, -27% Peso na Backpack | [Ao usar poção] +9% Dano fora de PZ (4s) (Recarga: 8s)",
			stats = { maxHp = 179, bagWeightReductionPct = 27, potionFuryPct = 9 }
		}
	},
	[9774] = { -- Brocade Backpack
		[13] = {
			power = "Mochila Bordada",
			desc = "[Passivo] -40% Peso na Backpack, +1% Eficácia de Curas | [Ao usar poção] +515 HP (Recarga: 8s)",
			stats = { bagWeightReductionPct = 40, healAmpPct = 1, potionExtraHp = 515 }
		}
	},
	[15645] = { -- Deepling Backpack
		[14] = {
			power = "Mochila Abissal",
			desc = "[Passivo] -23% Peso na Backpack, +11% Cura/Mana de Poções, +4% Dano Gelo",
			stats = { bagWeightReductionPct = 23, potionAmpPct = 11, icePct = 4 }
		},
		[16] = {
			power = "Alforje Marinho",
			desc = "[Passivo] +201 Max HP, -31% Peso na Backpack | [Ao usar poção] Barreira de 6% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { maxHp = 201, bagWeightReductionPct = 31, potionBarrierPct = 6 }
		}
	},
	[11119] = { -- Heart Backpack
		[13] = {
			power = "Coração Silvestre",
			desc = "[Passivo] +54 HP/s, -40% Peso na Backpack, +1% Eficácia de Curas",
			stats = { hpRegen = 54, bagWeightReductionPct = 40, healAmpPct = 1 }
		}
	},
	-- === EXTRAS ===
	[29213] = { -- Shining Sun Catcher
		[11] = {
			power = "Prisma Solar",
			desc = "[Passivo] +5% Dano Fogo, +5% Res. Fogo | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Fogo 3x3 (121 + 1.5x ML no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 4.8s)",
			stats = { firePct = 5, fireResPct = 5 },
			mechanics = {
				{ kind = "charge", id = "i29213_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4800, climaxType = "area_burst", baseDmg = 121, scaleStat = "ml", scaleMult = 1.5, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[15] = {
			power = "Prisma Radiante",
			desc = "[Passivo] +4% Dano extra Holy em golpe Físico puro (50% PvP), +2% Esquiva (Recarga global 1.2s) | [Ao acertar] Marca Sagrada (+8% dano Holy/Físico no alvo, dura 4s; Recarga: 3.5s)",
			stats = { holyProcPct = 4, dodgePct = 2 },
			mechanics = {
				{ kind = "elemental_mark", id = "i29213_v15_mrk", markKind = "holy", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[12635] = { -- Souleater Trophy
		[12] = {
			power = "Troféu Devorador",
			desc = "[Passivo] +3% Dano Death | [Sob Utamo Vita] -7% Dano Recebido | [Ao sofrer golpe] +1 carga (máx. 3, dura 6.5s, mín. 0.8s/carga); na 3ª restaura 4% Max Mana (mín. 40) (Recarga: 5.5s)",
			stats = { deathPct = 3, manaShieldEffPct = 7 },
			mechanics = {
				{ kind = "charge", id = "i12635_v12_chg", trigger = "hurt", maxStacks = 3, stackIcdMs = 850, durationMs = 6500, climaxIcdMs = 5500, climaxType = "mana_surge", manaPct = 4, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[14] = {
			power = "Relíquia Espectral",
			desc = "[Passivo] +27 Mana/s, +7% Dano Gelo | [Ao atacar] Restaura +75 Mana (Recarga: 2.2s)",
			stats = { manaRegen = 27, icePct = 7 },
			mechanics = {
				{ kind = "mana_refund", id = "i12635_v14_mrf", trigger = "attack", refundMana = 75, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[5813] = { -- Skull Candle
		[16] = {
			power = "Vela Macabra",
			desc = "[Passivo] +1% Esquiva (Recarga global 1.2s) | [HP <=45%] -8% Dano Recebido | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Holy (54 + 1.8x Shielding; 50% PvP; Recarga: 2.2s)",
			stats = { lowHpDefPct = 8, dodgePct = 1 },
			mechanics = {
				{ kind = "shield_counter", id = "i5813_v16_cnt", baseDmg = 54, scaleStat = "shielding", scaleMult = 1.8, icdMs = 2200, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		},
		[18] = {
			power = "Crânio Vigilante",
			desc = "[Passivo] -2% Dano Recebido, 3% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Ao sofrer golpe] +1 carga (máx. 3, dura 6.5s, mín. 0.8s/carga); na 3ª gera Barreira de 5% Max HP (máx. 750, dura 4.5s) (Recarga: 5.5s)",
			stats = { reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "charge", id = "i5813_v18_chg", trigger = "hurt", maxStacks = 3, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 5, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[2361] = { -- Frozen Starlight
		[12] = {
			power = "Estrela do Éter",
			desc = "[Passivo] +1 ML, +21 Mana/s, +5% Dano Death | [Ao atacar com Mana <=65%] Restaura +42 Mana (Recarga: 2.4s)",
			stats = { ml = 1, manaRegen = 21, deathPct = 5 },
			mechanics = {
				{ kind = "mana_refund", id = "i2361_v12_mrf", trigger = "attack", maxManaBelowPct = 65, refundMana = 42, icdMs = 2400, effect = CONST_ME_MORTAREA }
			}
		},
		[14] = {
			power = "Luz Estelar Glacial",
			desc = "[Passivo] +1 ML, +17 Mana/s, +5% Dano Gelo | [Mana >=70%] +6% Dano",
			stats = { ml = 1, manaRegen = 17, icePct = 5, highManaDmgPct = 6 }
		},
		[19] = {
			power = "Estrela do Éter Voltaico",
			desc = "[Passivo] +1 ML, +20 Mana/s, +5% Dano Energia | [Ao atacar com Mana <=65%] Restaura +45 Mana (Recarga: 2.4s)",
			stats = { ml = 1, manaRegen = 20, energyPct = 5 },
			mechanics = {
				{ kind = "mana_refund", id = "i2361_v19_mrf", trigger = "attack", maxManaBelowPct = 65, refundMana = 45, icdMs = 2400, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[21695] = { -- Sun Mirror
		[11] = {
			power = "Espelho Solar",
			desc = "[Passivo] +1 ML, +5% Dano Fogo, +5% Res. Fogo | [Ao acertar] Marca Solar (+7% dano Fogo no alvo, dura 4s; Recarga: 3.8s)",
			stats = { ml = 1, firePct = 5, fireResPct = 5 },
			mechanics = {
				{ kind = "elemental_mark", id = "i21695_v11_mrk", markKind = "fire", bonusPct = 7, durationSec = 4, icdMs = 3800, effect = CONST_ME_HITBYFIRE }
			}
		},
		[15] = {
			power = "Reflexo Dourado",
			desc = "[Passivo] +5% Dano extra Holy em golpe Físico puro (50% PvP), +6% Res. Holy | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 114 + 1.1x Distance (50% solo; Recarga: 4.5s)",
			stats = { holyProcPct = 5, holyResPct = 6 },
			mechanics = {
				{ kind = "ally_pulse", id = "i21695_v15_pls", trigger = "hit", healBase = 114, scaleStat = "distance", scaleMult = 1.1, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Escudo de Espelho Solar",
			desc = "[Passivo] +228 Max HP, 5% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP), +11% Res. Fogo",
			stats = { maxHp = 228, reflectPct = 5, fireResPct = 11 }
		}
	},
	[21703] = { -- Eye of the Storm
		[14] = {
			power = "Centro do Ciclone",
			desc = "[Passivo] +1 ML, +11 Velocidade, +3% Dano Gelo, +2% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, speed = 11, icePct = 3, dodgePct = 2 }
		},
		[19] = {
			power = "Olho do Furacão",
			desc = "[Passivo] +2 ML, +14 Velocidade, +5% Dano Energia, +2% Esquiva (Recarga global 1.2s)",
			stats = { ml = 2, speed = 14, energyPct = 5, dodgePct = 2 }
		}
	},
	[22645] = { -- Snow Globe
		[14] = {
			power = "Globo de Neve",
			desc = "[Passivo] +1 ML, +4% Dano Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, icePct = 4, frostSlowChance = 14, frostSlowPct = 28 }
		}
	},
	[18391] = { -- Glowing Mushroom
		[13] = {
			power = "Cogumelo Brilhante",
			desc = "[Passivo] +1 ML, +5% Dano Terra | [Ao acertar Terra/Físico: 14% chance] Veneno de 80/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, earthPct = 5, poisonChance = 14, poisonDmg = 80 }
		}
	},
	[12651] = { -- Black Jade Cobra
		[14] = {
			power = "Jade Congelante",
			desc = "[Passivo] +4% Dano Gelo, +7% Dano em alvo com DoT, +7% Dano em alvo com Slow",
			stats = { icePct = 4, dotAmpPct = 7, ccAmpPct = 7 }
		}
	},
	[9969] = { -- Black Skull
		[12] = {
			power = "Crânio Negro",
			desc = "[Passivo] +5% Dano Death, +5% Dano em alvo <=40% HP | [Ao acertar Death/Energia/Físico: 12% chance] Maldição de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { deathPct = 5, executePct = 5, curseChance = 12, curseDmg = 70 }
		},
		[17] = {
			power = "Crânio Sangrento",
			desc = "[Passivo] +1% Dano em alvo <=40% HP | [Ao acertar Físico: 12% chance] Sangramento de 120/s por 3s (50% PvP; Recarga: 1.6s) | [Ao abater monstro] +275 HP (Recarga: 1.5s)",
			stats = { executePct = 1, bleedChance = 12, bleedDmg = 120, killHealHp = 275 }
		}
	},
	[2047] = { -- Candlestick
		[12] = {
			power = "Castiçal Arcano",
			desc = "[Passivo] +3% Esquiva (Recarga global 1.2s) | [Sob Utamo Vita] -9% Dano Recebido",
			stats = { manaShieldEffPct = 9, dodgePct = 3 }
		},
		[16] = {
			power = "Castiçal Protetor",
			desc = "[Passivo] +2% Esquiva (Recarga global 1.2s), +6% Res. Death | [HP <=45%] -8% Dano Recebido",
			stats = { lowHpDefPct = 8, dodgePct = 2, deathResPct = 6 }
		}
	},
	[2162] = { -- Magic Light Wand
		[11] = {
			power = "Varinha de Luz",
			desc = "[Passivo] +1 ML, +24 Mana/s | [Mana >=70%] +10% Dano",
			stats = { ml = 1, manaRegen = 24, highManaDmgPct = 10 }
		},
		[13] = {
			power = "Facho Arcano",
			desc = "[Passivo] +1 ML, +96 Mana/s, +1% Eficácia de Curas",
			stats = { ml = 1, manaRegen = 96, healAmpPct = 1 }
		},
		[19] = {
			power = "Varinha de Luz Estática",
			desc = "[Passivo] +1 ML, +3% Dano Energia, +12 Mana/s | [Ao abater monstro] +60 Mana e +15 Vel. (Recarga: 1.5s)",
			stats = { ml = 1, energyPct = 3, manaRegen = 12, killHealMana = 60, killHasteSpeed = 15 }
		}
	},
	[2044] = { -- Lamp
		[11] = {
			power = "Lâmpada das Chamas",
			desc = "[Passivo] +6% Dano Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 90/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { firePct = 6, burnChance = 14, burnDmg = 90 }
		}
	},
	[18388] = { -- Crystal Lamp
		[14] = {
			power = "Luz Cristalina",
			desc = "[Passivo] +1 ML, +23 Mana/s, +4% Dano Gelo",
			stats = { ml = 1, manaRegen = 23, icePct = 4 }
		}
	},
	[23588] = { -- Green Light
		[13] = {
			power = "Luz Esmeralda",
			desc = "[Passivo] +1 ML, +1% Eficácia de Curas, +11% Dano Terra",
			stats = { ml = 1, healAmpPct = 1, earthPct = 11 }
		}
	},
	[37408] = { -- Eldritch Wand
		[11] = {
			power = "Varinha Eldritch Rubro",
			desc = "[Passivo] +2 ML, +5% Dano Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, firePct = 5, burnChance = 12, burnDmg = 70 }
		},
		[12] = {
			power = "Varinha Eldritch Sombrio",
			desc = "[Passivo] +2 ML, +5% Dano Death | [Ao acertar Death/Físico: 12% chance] Maldição de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, deathPct = 5, curseChance = 12, curseDmg = 70 }
		},
		[19] = {
			power = "Varinha Eldritch Voltaica",
			desc = "[Passivo] +3 ML, +3% Chance Crítica, +5% Dano Energia | [Ao atacar com Mana <=75%] Restaura +65 Mana (Recarga: 2.3s)",
			stats = { ml = 3, critChance = 3, energyPct = 5 },
			mechanics = {
				{ kind = "mana_refund", id = "i37408_v19_mrf", trigger = "attack", maxManaBelowPct = 75, refundMana = 65, icdMs = 2300, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[37414] = { -- Eldritch Rod
		[13] = {
			power = "Cajado Eldritch Verdejante",
			desc = "[Passivo] +2 ML, +5% Dano Terra | [Ao acertar Terra/Físico: 12% chance] Veneno de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, earthPct = 5, poisonChance = 12, poisonDmg = 70 }
		},
		[14] = {
			power = "Cajado Eldritch Glacial",
			desc = "[Passivo] +2 ML, +5% Dano Gelo | [Ao acertar: 22% chance] Eco após 160ms de 40% do golpe em Gelo (máx. 460; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, icePct = 5, frostSlowChance = 12, frostSlowPct = 28 },
			mechanics = {
				{ kind = "echo_strike", id = "i37414_v14_echo", chance = 22, pctOfHit = 0.40, maxDmg = 460, delayMs = 160, icdMs = 2400, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK, distEffect = CONST_ANI_ICE }
			}
		}
	},
	[37410] = { -- Eldritch Cowl
		[11] = {
			power = "Capuz Eldritch Rubro",
			desc = "[Passivo] +1 ML, +4% Dano Fogo, +20 Mana/s",
			stats = { ml = 1, firePct = 4, manaRegen = 20 }
		},
		[12] = {
			power = "Capuz Eldritch Sombrio",
			desc = "[Passivo] +1 ML, +4% Dano Death, +20 Mana/s",
			stats = { ml = 1, deathPct = 4, manaRegen = 20 }
		},
		[19] = {
			power = "Capuz Eldritch Tempestuoso",
			desc = "[Passivo] +3 ML, +6% Dano Crítico, +4% Dano Energia | [Ao atacar com Mana <=70%] Restaura +62 Mana (Recarga: 2.4s)",
			stats = { ml = 3, critDamage = 6, energyPct = 4 },
			mechanics = {
				{ kind = "mana_refund", id = "i37410_v19_mrf", trigger = "attack", maxManaBelowPct = 70, refundMana = 62, icdMs = 2400, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[37411] = { -- Eldritch Hood
		[13] = {
			power = "Capelo Eldritch Verdejante",
			desc = "[Passivo] +1 ML, +4% Dano Terra, +20 Mana/s",
			stats = { ml = 1, earthPct = 4, manaRegen = 20 }
		},
		[14] = {
			power = "Capelo Eldritch Glacial",
			desc = "[Passivo] +1 ML, +4% Dano Gelo, +20 Mana/s",
			stats = { ml = 1, icePct = 4, manaRegen = 20 }
		}
	},
	[37407] = { -- Eldritch Breeches
		[11] = {
			power = "Calções Eldritch Rubro",
			desc = "[Passivo] +1 ML, +3% Dano Fogo, +150 Mana Máx.",
			stats = { ml = 1, firePct = 3, maxMana = 150 }
		},
		[12] = {
			power = "Calções Eldritch Sombrio",
			desc = "[Passivo] +1 ML, +3% Dano Death, +150 Mana Máx.",
			stats = { ml = 1, deathPct = 3, maxMana = 150 }
		},
		[13] = {
			power = "Calções Eldritch Verdejante",
			desc = "[Passivo] +1 ML, +3% Dano Terra, +150 Mana Máx.",
			stats = { ml = 1, earthPct = 3, maxMana = 150 }
		},
		[14] = {
			power = "Calções Eldritch Glacial",
			desc = "[Passivo] +1 ML, +3% Dano Gelo, +150 Mana Máx.",
			stats = { ml = 1, icePct = 3, maxMana = 150 }
		}
	},
	[37403] = { -- Eldritch Cuirass (Multi-Tier: T1 + T2)
		tiers = {
		[1] = {
			[16] = {
				power = "Couraça Eldritch de Ferro",
				desc = "[Passivo] +2 Shielding, -2% Dano Recebido, +130 HP Máx. | [Ao acertar] +1 carga (máx. 4); na 4ª explode Holy 3x3 (115 + 1.4x Distance no alvo; Recarga: 4.8s)",
				stats = { shielding = 2, reductionPct = 2, maxHp = 130 },
				mechanics = {
					{ kind = "charge", id = "i37403_v16_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4800, climaxType = "area_burst", baseDmg = 115, scaleStat = "distance", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
				}
			},
			[17] = {
				power = "Couraça Eldritch Sanguinária",
				desc = "[Passivo] +1% Chance Crítica, +1% Life Leech, +200 HP Máx.",
				stats = { critChance = 1, lifeLeech = 1, maxHp = 200 }
			},
			[18] = {
				power = "Couraça Eldritch Templária",
				desc = "[Passivo] -3% Dano Recebido, +220 HP Máx., +4% Res. Físico",
				stats = { reductionPct = 3, maxHp = 220, physResPct = 4 }
			}
		},
		[2] = {
			[16] = {
				power = "Couraça Eldritch de Ferro Primordial",
				desc = "[Passivo] +3 Shielding, -3% Dano Recebido, +180 Max HP | [Ao acertar] +1 carga (4ª explode Holy 3x3: 130 + 1.4x Distance; Recarga: 4.6s)",
				stats = { shielding = 3, reductionPct = 3, maxHp = 180 },
				mechanics = {
					{ kind = "charge", id = "i37403_t2_v16_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4600, climaxType = "area_burst", baseDmg = 130, scaleStat = "distance", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
				}
			},
			[17] = {
				power = "Couraça Eldritch Sanguinária Primordial",
				desc = "[Passivo] +2% Chance Crítica, +1% Life Leech, +240 Max HP",
				stats = { critChance = 2, lifeLeech = 1, maxHp = 240 }
			},
			[18] = {
				power = "Couraça Eldritch Templária Primordial",
				desc = "[Passivo] +1 Shielding, -4% Dano Recebido, +260 Max HP, +5% Res. Física",
				stats = { shielding = 1, reductionPct = 4, maxHp = 260, physResPct = 5 }
			}
		}
		}
	},
	[37404] = { -- Eldritch Bow
		[15] = {
			power = "Arco Eldritch",
			desc = "[Passivo] +3 Distance, +6% Dano a Longa Distância, +2% Chance Crítica",
			stats = { distance = 3, sniperPct = 6, critChance = 2 }
		}
	},
	[37406] = { -- Eldritch Quiver
		[15] = {
			power = "Aljava Eldritch Santa",
			desc = "[Passivo] +2 Distance, +2% Esquiva, +1% Chance Crítica",
			stats = { distance = 2, dodgePct = 2, critChance = 1 }
		},
		[16] = {
			power = "Aljava Eldritch de Ferro",
			desc = "[Passivo] +1 Distance, +2 Shielding, -2% Dano Recebido",
			stats = { distance = 1, shielding = 2, reductionPct = 2 }
		}
	},
	[37396] = { -- Eldritch Shield
		[16] = {
			power = "Escudo Eldritch de Ferro",
			desc = "[Passivo] +3 Shielding, -2% Dano Recebido, +4% Defesa Extra",
			stats = { shielding = 3, reductionPct = 2, boxDefPct = 4 }
		},
		[18] = {
			power = "Escudo Eldritch Templário",
			desc = "[Passivo] +3 Shielding, -3% Dano Recebido, +4% Res. Físico",
			stats = { shielding = 3, reductionPct = 3, physResPct = 4 }
		}
	},
	[37397] = { -- Eldritch Claymore
		[17] = {
			power = "Montante Eldritch Sanguinário",
			desc = "[Passivo] +3 Sword, +2% Chance Crítica, +6% Dano Crítico",
			stats = { sword = 3, critChance = 2, critDamage = 6 }
		},
		[18] = {
			power = "Montante Eldritch Templário",
			desc = "[Passivo] +2 Sword, +2 Shielding, -2% Dano Recebido",
			stats = { sword = 2, shielding = 2, reductionPct = 2 }
		}
	},
	[37399] = { -- Eldritch Warmace
		[17] = {
			power = "Maça de Guerra Eldritch Sanguinária",
			desc = "[Passivo] +3 Club, +2% Life Leech",
			stats = { club = 3, lifeLeech = 2 }
		},
		[18] = {
			power = "Maça de Guerra Eldritch Templária",
			desc = "[Passivo] +2 Club, +2 Shielding, +4% Defesa Extra",
			stats = { club = 2, shielding = 2, boxDefPct = 4 }
		}
	},
	[37401] = { -- Eldritch Greataxe
		[17] = {
			power = "Machado Eldritch Sanguinário",
			desc = "[Passivo] +3 Axe, +3% Dano em Alvo com HP baixo | [Ao acertar: 10% chance] Sangramento de 80/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { axe = 3, executePct = 3, bleedChance = 10, bleedDmg = 80 }
		},
		[18] = {
			power = "Machado Eldritch Templário",
			desc = "[Passivo] +2 Axe, +2 Shielding, -2% Dano Recebido",
			stats = { axe = 2, shielding = 2, reductionPct = 2 }
		}
	},
	[36366] = { -- Lion Longsword
		[16] = {
			power = "Espada do Leão de Ferro",
			desc = "[Passivo] +2 Sword, +2 Shielding",
			stats = { sword = 2, shielding = 2 }
		},
		[17] = {
			power = "Espada do Leão Sanguinário",
			desc = "[Passivo] +3 Sword, +2% Chance Crítica",
			stats = { sword = 3, critChance = 2 }
		},
		[18] = {
			power = "Espada do Leão Templário",
			desc = "[Passivo] +2 Sword, +2 Shielding, -2% Dano Recebido",
			stats = { sword = 2, shielding = 2, reductionPct = 2 }
		}
	},
	[36390] = { -- Lion Axe
		[17] = {
			power = "Machado do Leão Sanguinário",
			desc = "[Passivo] +3 Axe, +1% Life Leech",
			stats = { axe = 3, lifeLeech = 1 }
		},
		[18] = {
			power = "Machado do Leão Templário",
			desc = "[Passivo] +2 Axe, +2 Shielding",
			stats = { axe = 2, shielding = 2 }
		}
	},
	[36391] = { -- Lion Hammer
		[17] = {
			power = "Martelo do Leão Sanguinário",
			desc = "[Passivo] +3 Club, +2% Chance Crítica",
			stats = { club = 3, critChance = 2 }
		},
		[18] = {
			power = "Martelo do Leão Templário",
			desc = "[Passivo] +2 Club, +2 Shielding, +3% Defesa Extra",
			stats = { club = 2, shielding = 2, boxDefPct = 3 }
		}
	},
	[36368] = { -- Lion Plate (Multi-Tier: T1 + T2)
		tiers = {
		[1] = {
			[16] = {
				power = "Couraça do Leão de Ferro",
				desc = "[Passivo] +2 Shielding, -2% Dano Recebido, +125 HP Máx., +4% Pen. Armadura | [Ao sofrer golpe >=4% Max HP] Barreira de 7% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
				stats = { shielding = 2, reductionPct = 2, maxHp = 125, armorPenPct = 4 },
				mechanics = {
					{ kind = "barrier", id = "i36368_v16_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 7, icdMs = 8000, effect = CONST_ME_HOLYDAMAGE }
				}
			},
			[17] = {
				power = "Couraça do Leão Sanguinária",
				desc = "[Passivo] +1% Life Leech, +190 HP Máx.",
				stats = { lifeLeech = 1, maxHp = 190 }
			},
			[18] = {
				power = "Couraça do Leão Templária",
				desc = "[Passivo] -3% Dano Recebido, +210 HP Máx.",
				stats = { reductionPct = 3, maxHp = 210 }
			}
		},
		[2] = {
			[16] = {
				power = "Couraça do Leão de Ferro Primordial",
				desc = "[Passivo] +3 Shielding, -3% Dano Recebido, +175 Max HP, +5% Pen. Armadura | [Ao sofrer golpe >=4% HP] Barreira de 8% Max HP (Recarga: 7.5s)",
				stats = { shielding = 3, reductionPct = 3, maxHp = 175, armorPenPct = 5 },
				mechanics = {
					{ kind = "barrier", id = "i36368_t2_v16_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 8, icdMs = 7500, effect = CONST_ME_HOLYDAMAGE }
				}
			},
			[17] = {
				power = "Couraça do Leão Sanguinária Primordial",
				desc = "[Passivo] +1 Melee, +2% Life Leech, +235 Max HP",
				stats = { melee = 1, lifeLeech = 2, maxHp = 235 }
			},
			[18] = {
				power = "Couraça do Leão Templária Primordial",
				desc = "[Passivo] +1 Shielding, -4% Dano Recebido, +255 Max HP",
				stats = { shielding = 1, reductionPct = 4, maxHp = 255 }
			}
		}
		}
	},
	[36365] = { -- Lion Shield (Multi-Tier: T1 + T2)
		tiers = {
		[1] = {
			[16] = {
				power = "Escudo do Leão de Ferro",
				desc = "[Passivo] +3 Shielding, +4% Defesa Extra",
				stats = { shielding = 3, boxDefPct = 4 }
			},
			[18] = {
				power = "Escudo do Leão Templário",
				desc = "[Passivo] +2 Shielding, -3% Dano Recebido",
				stats = { shielding = 2, reductionPct = 3 }
			}
		},
		[2] = {
			[16] = {
				power = "Escudo do Leão de Ferro Primordial",
				desc = "[Passivo] +4 Shielding, +5% Defesa Extra, -2% Dano Recebido",
				stats = { shielding = 4, boxDefPct = 5, reductionPct = 2 }
			},
			[18] = {
				power = "Escudo do Leão Templário Primordial",
				desc = "[Passivo] +3 Shielding, -4% Dano Recebido, +140 Max HP",
				stats = { shielding = 3, reductionPct = 4, maxHp = 140 }
			}
		}
		}
	},
	[36361] = { -- Lion Longbow
		[15] = {
			power = "Arco do Leão",
			desc = "[Passivo] +3 Distance, +95 Max HP, +6% Dano a Longa Distância, +2% Chance Crítica | [Ao acertar alvo com Selo Seráfico] Dano extra Holy (25% do golpe + 55, máx. 440; 50% PvP; Recarga: 1.8s)",
			stats = { distance = 3, maxHp = 95, sniperPct = 6, critChance = 2 },
			mechanics = {
				{ kind = "cond_exploit", id = "i36361_v15_exp", requires = "seraph", pctOfHit = 0.25, baseBonus = 55, maxDmg = 440, icdMs = 1800, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[36362] = { -- Lion Rod
		[13] = {
			power = "Cajado do Leão Verdejante",
			desc = "[Passivo] +2 ML, +5% Dano Terra | [Ao acertar Terra/Físico: 12% chance] Veneno de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, earthPct = 5, poisonChance = 12, poisonDmg = 70 }
		},
		[14] = {
			power = "Cajado do Leão Glacial",
			desc = "[Passivo] +2 ML, +5% Dano Gelo | [Ao acertar] +1 carga (máx. 4, dura 6.5s); na 4ª explode Gelo 3x3 (125 + 1.5x ML no alvo; 75% em até 3 monstros; Recarga: 4.5s)",
			stats = { ml = 2, icePct = 5, frostSlowChance = 12, frostSlowPct = 28 },
			mechanics = {
				{ kind = "charge", id = "i36362_v14_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 125, scaleStat = "ml", scaleMult = 1.5, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_CRYSTAL_SHATTER }
			}
		}
	},
	[36456] = { -- Cobra Wand
		[11] = {
			power = "Varinha da Naja Rubro",
			desc = "[Passivo] +2 ML, +5% Dano Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, firePct = 5, burnChance = 12, burnDmg = 70 }
		},
		[12] = {
			power = "Varinha da Naja Sombrio",
			desc = "[Passivo] +2 ML, +5% Dano Death | [Ao acertar Death/Físico: 12% chance] Maldição de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, deathPct = 5, curseChance = 12, curseDmg = 70 }
		},
		[19] = {
			power = "Bastão da Tempestade Cobra",
			desc = "[Passivo] +3 ML, +6% Dano Crítico, +4% Dano Energia | [Ao acertar: 20% chance] Eco após 160ms de 34% do golpe em Energia (máx. 390; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 3, critDamage = 6, energyPct = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "i36456_v19_echo", chance = 20, pctOfHit = 0.34, maxDmg = 390, delayMs = 160, icdMs = 2400, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT, distEffect = CONST_ANI_VOLT_BOLT or CONST_ANI_ENERGY }
			}
		}
	},
	[36454] = { -- Cobra Hood
		[11] = {
			power = "Capuz da Naja Rubro",
			desc = "[Passivo] +1 ML, +4% Dano Fogo, +20 Mana/s",
			stats = { ml = 1, firePct = 4, manaRegen = 20 }
		},
		[12] = {
			power = "Capuz da Naja Sombrio",
			desc = "[Passivo] +1 ML, +4% Dano Death, +20 Mana/s",
			stats = { ml = 1, deathPct = 4, manaRegen = 20 }
		},
		[13] = {
			power = "Capuz da Naja Verdejante",
			desc = "[Passivo] +1 ML, +4% Dano Terra, +20 Mana/s",
			stats = { ml = 1, earthPct = 4, manaRegen = 20 }
		},
		[14] = {
			power = "Capuz da Naja Glacial",
			desc = "[Passivo] +1 ML, +4% Dano Gelo, +20 Mana/s",
			stats = { ml = 1, icePct = 4, manaRegen = 20 }
		}
	},
	[36136] = { -- Cobra Amulet
		[11] = {
			power = "Amuleto da Naja Rubro",
			desc = "[Passivo] +1 ML, +4% Dano Fogo, +150 Mana Máx.",
			stats = { ml = 1, firePct = 4, maxMana = 150 }
		},
		[12] = {
			power = "Amuleto da Naja Sombrio",
			desc = "[Passivo] +1 ML, +4% Dano Death, +150 Mana Máx.",
			stats = { ml = 1, deathPct = 4, maxMana = 150 }
		},
		[13] = {
			power = "Amuleto da Naja Verdejante",
			desc = "[Passivo] +1 ML, +4% Dano Terra, +150 Mana Máx.",
			stats = { ml = 1, earthPct = 4, maxMana = 150 }
		},
		[14] = {
			power = "Amuleto da Naja Glacial",
			desc = "[Passivo] +1 ML, +4% Dano Gelo, +150 Mana Máx.",
			stats = { ml = 1, icePct = 4, maxMana = 150 }
		},
		[19] = {
			power = "Amuleto Cobra Tempestuoso",
			desc = "[Passivo] +2 ML, +5% Dano Crítico, +5% Dano Energia, +90 HP Máx.",
			stats = { ml = 2, critDamage = 5, energyPct = 5, maxHp = 90 }
		},
		[22] = { power = "Presa da Cobra Relâmpago", desc = "[Passivo] +2 Fist, +4% Chance Crítica, +2% Pen. Armadura", stats = { fist = 2, critChance = 4, armorPenPct = 2 } },
		[23] = { power = "Escama da Cobra Serena", desc = "[Passivo] +2 Fist, +4% Dano Terra, +3% Reflexão", stats = { fist = 2, earthPct = 4, reflectPct = 3 } },
	},
	[38319] = { -- Naga Wand
		[11] = {
			power = "Varinha Naga Rubro",
			desc = "[Passivo] +1 ML, +4% Dano Fogo | [Ao acertar Fogo/Físico: 10% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, firePct = 4, burnChance = 10, burnDmg = 65 }
		},
		[12] = {
			power = "Varinha Naga Sombrio",
			desc = "[Passivo] +1 ML, +4% Dano Death | [Ao acertar Death/Físico: 10% chance] Maldição de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, deathPct = 4, curseChance = 10, curseDmg = 65 }
		},
		[19] = {
			power = "Naga Trovejante",
			desc = "[Passivo] +3 ML, +5% Dano Energia, +15 Velocidade | [Alvos lentos] +7% Dano | [Ao acertar Energia/Físico: 15% chance] Arco em até 2 monstros por 100 Energia (Recarga: 1.6s)",
			stats = { ml = 3, energyPct = 5, speed = 15, ccAmpPct = 7, chainShockChance = 15, chainShockDmg = 100 }
		}
	},
	[38320] = { -- Naga Rod
		[13] = {
			power = "Cajado Naga Verdejante",
			desc = "[Passivo] +1 ML, +4% Dano Terra | [Ao acertar Terra/Físico: 10% chance] Veneno de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, earthPct = 4, poisonChance = 10, poisonDmg = 65 }
		},
		[14] = {
			power = "Cajado Naga Glacial",
			desc = "[Passivo] +1 ML, +4% Dano Gelo | [Ao acertar Gelo/Físico: 10% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, icePct = 4, frostSlowChance = 10, frostSlowPct = 28 }
		}
	},
	[38317] = { -- Naga Quiver
		[15] = {
			power = "Aljava Naga",
			desc = "[Passivo] +2 Distance, +5% Dano a Longa Distância, +2% Esquiva",
			stats = { distance = 2, sniperPct = 5, dodgePct = 2 }
		}
	},
	[38324] = { -- Midnight Sarong
		[11] = {
			power = "Sarong da Meia-Noite Rubro",
			desc = "[Passivo] +1 ML, +3% Dano Fogo, +20 Mana/s",
			stats = { ml = 1, firePct = 3, manaRegen = 20 }
		},
		[12] = {
			power = "Sarong da Meia-Noite Sombrio",
			desc = "[Passivo] +1 ML, +3% Dano Death, +20 Mana/s",
			stats = { ml = 1, deathPct = 3, manaRegen = 20 }
		},
		[13] = {
			power = "Sarong da Meia-Noite Verdejante",
			desc = "[Passivo] +1 ML, +3% Dano Terra, +20 Mana/s",
			stats = { ml = 1, earthPct = 3, manaRegen = 20 }
		},
		[14] = {
			power = "Sarong da Meia-Noite Glacial",
			desc = "[Passivo] +1 ML, +3% Dano Gelo, +20 Mana/s",
			stats = { ml = 1, icePct = 3, manaRegen = 20 }
		}
	},
	[38315] = { -- Frostflower Boots
		[14] = {
			power = "Botas Flor-de-Gelo",
			desc = "[Passivo] +1 ML, +4% Dano Gelo, +10 Velocidade",
			stats = { ml = 1, icePct = 4, speed = 10 }
		}
	},
	[38318] = { -- Feverbloom Boots
		[11] = {
			power = "Botas Flor-de-Febre",
			desc = "[Passivo] +1 ML, +4% Dano Fogo, +10 Velocidade",
			stats = { ml = 1, firePct = 4, speed = 10 }
		}
	},
	[38321] = { -- Dawnfire Sherwani
		[13] = {
			power = "Sherwani da Aurora",
			desc = "[Passivo] +1 ML, +4% Dano Terra, +4% Cura Recebida/Lançada, +150 Mana Máx.",
			stats = { ml = 1, earthPct = 4, healAmpPct = 4, maxMana = 150 }
		},
		[11] = {
			power = "Sherwani do Fogo da Aurora",
			desc = "[Passivo] +1 ML, +4% Dano Fogo, +150 Mana Máx.",
			stats = { ml = 1, firePct = 4, maxMana = 150 }
		},
		[19] = {
			power = "Manto da Aurora Voltaica",
			desc = "[Passivo] +3 ML, +6% Dano Energia, +150 Mana Máx. | [Alvos sob Marca Voltaica] +22% do golpe + 45 em Energia (50% PvP; Recarga: 1.8s)",
			stats = { ml = 3, energyPct = 6, maxMana = 150 },
			mechanics = {
				{ kind = "cond_exploit", id = "i38321_v19_exp", requires = "volt", pctOfHit = 0.22, baseBonus = 45, maxDmg = 390, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT, icdMs = 1800 }
			}
		}
	},
	[21699] = { -- Trapped Lightning
		[19] = {
			power = "Relâmpago Aprisionado",
			desc = "[Passivo] +2 ML, +6% Dano Energia, +12 Velocidade | [Ao acertar] +1 carga (máx. 4); na 4ª explode Energia 3x3 (120 + 1.4x ML; Recarga: 4.5s)",
			stats = { ml = 2, energyPct = 6, speed = 12 },
			mechanics = {
				{ kind = "charge", id = "i21699_v19_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_VORTEX or CONST_ME_ENERGYAREA }
			}
		}
	},
	-- ============================================================================
	-- TIER 2 (LV 300-400 | QUEST LV 550+) & TIER 3 (LV 401+ | QUEST LV 700+)
	-- ============================================================================

	-- === TIER 2: LEVEL 300 (FALCON, ELDRITCH & NAGA) ===
	[32414] = { -- Falcon Circlet (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[11] = {
				power = "Diadema do Falcão Rubro",
				desc = "[Passivo] +1 ML, +4% Dano Fogo, +20 Mana/s",
				stats = { ml = 1, firePct = 4, manaRegen = 20 }
			},
			[12] = {
				power = "Diadema do Falcão Sombrio",
				desc = "[Passivo] +1 ML, +4% Dano Death, +150 Mana Máx.",
				stats = { ml = 1, deathPct = 4, maxMana = 150 }
			},
			[13] = {
				power = "Diadema do Falcão Verdejante",
				desc = "[Passivo] +1 ML, +4% Dano Terra, +4% Cura Recebida/Lançada",
				stats = { ml = 1, earthPct = 4, healAmpPct = 4 }
			},
			[14] = {
				power = "Diadema do Falcão Glacial",
				desc = "[Passivo] +1 ML, +4% Dano Gelo, +20 Mana/s",
				stats = { ml = 1, icePct = 4, manaRegen = 20 }
			},
			[19] = {
				power = "Diadema Falcon Voltaica",
				desc = "[Passivo] +2 ML, +4% Dano Energia, +100 HP Máx. | [Distância >=4] +6% Dano",
				stats = { ml = 2, energyPct = 4, maxHp = 100, sniperPct = 6 }
			}
		},
		[3] = {
			[11] = {
				power = "Diadema do Falcão Rubro Astral",
				desc = "[Passivo] +2 ML, +5% Dano Fogo, +28 Mana/s, +3% Dano Crítico",
				stats = { ml = 2, firePct = 5, manaRegen = 28, critDamage = 3 }
			},
			[12] = {
				power = "Diadema do Falcão Sombrio Astral",
				desc = "[Passivo] +2 ML, +5% Dano Death, +210 Max Mana, -5% Dano em Utamo Vita",
				stats = { ml = 2, deathPct = 5, maxMana = 210, manaShieldEffPct = 5 }
			},
			[13] = {
				power = "Diadema do Falcão Verdejante Astral",
				desc = "[Passivo] +2 ML, +5% Dano Terra, +6% Cura Recebida/Lançada, +120 Max HP",
				stats = { ml = 2, earthPct = 5, healAmpPct = 6, maxHp = 120 }
			},
			[14] = {
				power = "Diadema do Falcão Glacial Astral",
				desc = "[Passivo] +2 ML, +5% Dano Gelo, +28 Mana/s, +4% Dano Crítico",
				stats = { ml = 2, icePct = 5, manaRegen = 28, critDamage = 4 }
			},
			[19] = {
				power = "Diadema Falcon Voltaica Astral",
				desc = "[Passivo] +3 ML, +5% Dano Energia, +150 Max HP | [Distância >=4] +8% Dano",
				stats = { ml = 3, energyPct = 5, maxHp = 150, sniperPct = 8 }
			}
		}
		}
	},
	[32415] = { -- Falcon Coif (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[15] = {
				power = "Capuz do Falcão Caçador",
				desc = "[Passivo] +2 Distance, +2% Esquiva, +6 Velocidade",
				stats = { distance = 2, dodgePct = 2, speed = 6 }
			},
			[16] = {
				power = "Capuz do Falcão Vigilante",
				desc = "[Passivo] +1 Distance, +2 Shielding, -2% Dano Recebido",
				stats = { distance = 1, shielding = 2, reductionPct = 2 }
			},
			[17] = {
				power = "Elmo do Falcão Carmesim",
				desc = "[Passivo] +2 Melee, +1% Chance Crítica, +120 HP Máx.",
				stats = { melee = 2, critChance = 1, maxHp = 120 }
			},
			[18] = {
				power = "Elmo do Falcão Templário",
				desc = "[Passivo] +2 Shielding, -2% Dano Recebido, +140 HP Máx.",
				stats = { shielding = 2, reductionPct = 2, maxHp = 140 }
			}
		},
		[3] = {
			[15] = {
				power = "Capuz do Falcão Caçador Astral",
				desc = "[Passivo] +3 Distance, +3% Esquiva, +8 Velocidade, +3% Dano Holy",
				stats = { distance = 3, dodgePct = 3, speed = 8, holyPct = 3 }
			},
			[16] = {
				power = "Capuz do Falcão Vigilante Astral",
				desc = "[Passivo] +2 Distance, +3 Shielding, -3% Dano Recebido, +140 Max HP",
				stats = { distance = 2, shielding = 3, reductionPct = 3, maxHp = 140 }
			},
			[17] = {
				power = "Elmo do Falcão Carmesim Astral",
				desc = "[Passivo] +3 Melee, +2% Chance Crítica, +3% Dano Crítico, +160 Max HP",
				stats = { melee = 3, critChance = 2, critDamage = 3, maxHp = 160 }
			},
			[18] = {
				power = "Elmo do Falcão Templário Astral",
				desc = "[Passivo] +3 Shielding, -3% Dano Recebido, +190 Max HP, +4% Res. Fogo",
				stats = { shielding = 3, reductionPct = 3, maxHp = 190, fireResPct = 4 }
			}
		}
		}
	},
	[32416] = { -- Falcon Rod
		tier = 2,
		[13] = {
			power = "Cajado do Falcão Verdejante",
			desc = "[Passivo] +2 ML, +5% Dano Terra | [Ao acertar Terra/Físico: 12% chance] Veneno de 75/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, earthPct = 5, poisonChance = 12, poisonDmg = 75 }
		},
		[14] = {
			power = "Cajado do Falcão Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo | [Ao acertar Gelo/Físico: 14% chance] Lentidão de -28% por 2.6s | [Ao acertar alvo Cristalizado] Dano extra Gelo (22% do golpe + 50, máx. 390; 50% PvP; Recarga: 1.8s)",
			stats = { ml = 2, icePct = 4, frostSlowChance = 14, frostSlowPct = 28 },
			mechanics = {
				{ kind = "cond_exploit", id = "i32416_v14_exp", requires = "crystal", pctOfHit = 0.22, baseBonus = 50, maxDmg = 390, icdMs = 1800, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK }
			}
		}
	},
	[32417] = { -- Falcon Wand
		tier = 2,
		[11] = {
			power = "Varinha do Falcão Rubro",
			desc = "[Passivo] +2 ML, +5% Dano Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 75/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar: 16% chance] +45 Mana fora de PZ (Recarga: 2.5s)",
			stats = { ml = 2, firePct = 5, burnChance = 14, burnDmg = 75 },
			mechanics = {
				{ kind = "mana_refund", id = "i32417_v11_mp", trigger = "attack", maxManaBelowPct = 90, refundMana = 45, chance = 16, icdMs = 2500, effect = CONST_ME_HITBYFIRE }
			}
		},
		[12] = {
			power = "Varinha do Falcão Sombrio",
			desc = "[Passivo] +2 ML, +5% Dano Death | [Ao acertar: 18% chance] Eco após 160ms de 35% do golpe em Death (máx. 390; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, deathPct = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "i32417_v12_echo", chance = 18, pctOfHit = 0.35, maxDmg = 390, delayMs = 160, icdMs = 2400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA, distEffect = CONST_ANI_DEATH }
			}
		},
		[19] = {
			power = "Cetro Relâmpago Falcon",
			desc = "[Passivo] +2 ML, +5% Dano Energia | [Ao acertar: 18% chance] Eco após 160ms de 35% do golpe em Energia (máx. 390; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, energyPct = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "i32417_v19_echo", chance = 18, pctOfHit = 0.35, maxDmg = 390, delayMs = 160, icdMs = 2400, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT, distEffect = CONST_ANI_ENERGY }
			}
		}
	},
	[32418] = { -- Falcon Bow
		tier = 2,
		[15] = {
			power = "Arco do Falcão Dourado",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +3% Proc Sagrado | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Holy 3x3 (110 + 1.4x Distance; 75% em até 3 monstros adjacentes; 50% PvP; Recarga: 5s)",
			stats = { distance = 2, holyPct = 4, holyProcPct = 3 },
			mechanics = {
				{ kind = "charge", id = "i32418_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_burst", baseDmg = 110, scaleStat = "distance", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Arco do Falcão de Cerco",
			desc = "[Passivo] +2 Distance, +2 Shielding, +4% Pen. Armadura | [Ao atacar: 18% chance] Barreira de 260 HP por 4s (Recarga: 5s)",
			stats = { distance = 2, shielding = 2, armorPenPct = 4 },
			mechanics = {
				{ kind = "barrier", id = "i32418_v16_bar", trigger = "on_attack", chance = 18, flatAmount = 260, durationMs = 4000, icdMs = 5000, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[32419] = { -- Falcon Plate (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[17] = {
				power = "Couraça do Falcão Sanguinário",
				desc = "[Passivo] +1% Chance Crítica, +1% Life Leech, +220 HP Máx.",
				stats = { critChance = 1, lifeLeech = 1, maxHp = 220 }
			},
			[18] = {
				power = "Couraça do Falcão Templário",
				desc = "[Passivo] -3% Dano Recebido, +260 HP Máx., +5% Res. Física",
				stats = { reductionPct = 3, maxHp = 260, physResPct = 5 }
			}
		},
		[3] = {
			[17] = {
				power = "Couraça do Falcão Sanguinário Astral",
				desc = "[Passivo] +1 Melee, +2% Chance Crítica, +2% Life Leech, +260 Max HP",
				stats = { melee = 1, critChance = 2, lifeLeech = 2, maxHp = 260 }
			},
			[18] = {
				power = "Couraça do Falcão Templário Astral",
				desc = "[Passivo] +1 Shielding, -4% Dano Recebido, +310 Max HP, +6% Res. Física",
				stats = { shielding = 1, reductionPct = 4, maxHp = 310, physResPct = 6 }
			}
		}
		}
	},
	[32420] = { -- Falcon Greaves (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[15] = {
				power = "Grevas do Falcão Veloz",
				desc = "[Passivo] +10 Velocidade, +2% Esquiva",
				stats = { speed = 10, dodgePct = 2 }
			},
			[16] = {
				power = "Grevas do Falcão Blindado",
				desc = "[Passivo] +6 Velocidade, +2 Shielding, -2% Dano Recebido",
				stats = { speed = 6, shielding = 2, reductionPct = 2 }
			},
			[17] = {
				power = "Grevas do Falcão Feroz",
				desc = "[Passivo] +8 Velocidade, +2% Chance Crítica",
				stats = { speed = 8, critChance = 2 }
			},
			[18] = {
				power = "Grevas do Falcão Guardião",
				desc = "[Passivo] +6 Velocidade, +1 Shielding, -2% Dano Recebido",
				stats = { speed = 6, shielding = 1, reductionPct = 2 }
			}
		},
		[3] = {
			[15] = {
				power = "Grevas do Falcão Veloz Astral",
				desc = "[Passivo] +1 Distance, +12 Velocidade, +3% Esquiva, +3% Dano Holy",
				stats = { distance = 1, speed = 12, dodgePct = 3, holyPct = 3 }
			},
			[16] = {
				power = "Grevas do Falcão Blindado Astral",
				desc = "[Passivo] +8 Velocidade, +3 Shielding, -3% Dano Recebido, +120 Max HP",
				stats = { speed = 8, shielding = 3, reductionPct = 3, maxHp = 120 }
			},
			[17] = {
				power = "Grevas do Falcão Feroz Astral",
				desc = "[Passivo] +1 Melee, +10 Velocidade, +3% Chance Crítica, +3% Dano Crítico",
				stats = { melee = 1, speed = 10, critChance = 3, critDamage = 3 }
			},
			[18] = {
				power = "Grevas do Falcão Guardião Astral",
				desc = "[Passivo] +8 Velocidade, +2 Shielding, -3% Dano Recebido, +160 Max HP",
				stats = { speed = 8, shielding = 2, reductionPct = 3, maxHp = 160 }
			}
		}
		}
	},
	[32421] = { -- Falcon Shield
		tier = 2,
		[15] = {
			power = "Escudo do Falcão Alado",
			desc = "[Passivo] +2 Distance, +2% Esquiva, +4% Res. Fogo",
			stats = { distance = 2, dodgePct = 2, fireResPct = 4 }
		},
		[16] = {
			power = "Escudo do Falcão de Ferro",
			desc = "[Passivo] +3 Shielding, -3% Dano Recebido, +5% Defesa Melee",
			stats = { shielding = 3, reductionPct = 3, boxDefPct = 5 }
		},
		[18] = {
			power = "Escudo do Falcão Templário",
			desc = "[Passivo] +3 Shielding, -3% Dano Recebido, +6% Res. Física",
			stats = { shielding = 3, reductionPct = 3, physResPct = 6 }
		}
	},
	[32422] = { -- Falcon Escutcheon
		tier = 2,
		[15] = {
			power = "Brasão do Falcão Santo",
			desc = "[Passivo] +2 Distance, +3% Esquiva",
			stats = { distance = 2, dodgePct = 3 }
		},
		[16] = {
			power = "Brasão do Falcão Guardião",
			desc = "[Passivo] +2 Shielding, +2% Esquiva, -2% Dano Recebido",
			stats = { shielding = 2, dodgePct = 2, reductionPct = 2 }
		},
		[18] = {
			power = "Brasão do Falcão Inabalável",
			desc = "[Passivo] +2 Shielding, -2% Dano Recebido, +5% Res. Fogo",
			stats = { shielding = 2, reductionPct = 2, fireResPct = 5 }
		}
	},
	[32423] = { -- Falcon Longsword
		tier = 2,
		[17] = {
			power = "Espada do Falcão Sanguinário",
			desc = "[Passivo] +3 Sword, +3% Chance Crítica | [Ao acertar: 12% chance] Sangramento de 90/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { sword = 3, critChance = 3, bleedChance = 12, bleedDmg = 90 }
		},
		[18] = {
			power = "Espada do Falcão Templário",
			desc = "[Passivo] +2 Sword, +3 Shielding, -2% Dano Recebido",
			stats = { sword = 2, shielding = 3, reductionPct = 2 }
		}
	},
	[32424] = { -- Falcon Battleaxe
		tier = 2,
		[17] = {
			power = "Machado do Falcão Sanguinário",
			desc = "[Passivo] +3 Axe, +4% Execução (<=40% HP) | [Ao acertar: 12% chance] Sangramento de 90/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { axe = 3, executePct = 4, bleedChance = 12, bleedDmg = 90 }
		},
		[18] = {
			power = "Machado do Falcão Templário",
			desc = "[Passivo] +2 Axe, +2 Shielding, +4% Defesa Melee",
			stats = { axe = 2, shielding = 2, boxDefPct = 4 }
		}
	},
	[32425] = { -- Falcon Mace
		tier = 2,
		[17] = {
			power = "Maça do Falcão Sanguinário",
			desc = "[Passivo] +3 Club, +2% Life Leech, +2% Chance Crítica",
			stats = { club = 3, lifeLeech = 2, critChance = 2 }
		},
		[18] = {
			power = "Maça do Falcão Templário",
			desc = "[Passivo] +3 Club, +2 Shielding, -2% Dano Recebido",
			stats = { club = 3, shielding = 2, reductionPct = 2 }
		}
	},
	[37412] = { -- Eldritch Folio
		tier = 2,
		[11] = {
			power = "Fólio Eldritch Rubro",
			desc = "[Passivo] +2 ML, +110 HP Máx., +5% Dano Fogo | [Ao atacar com Mana <=85%] Restaura +75 Mana fora de PZ (Recarga: 2.4s)",
			stats = { ml = 2, maxHp = 110, firePct = 5 },
			mechanics = {
				{ kind = "mana_refund", id = "i37412_v11_mp", trigger = "attack", maxManaBelowPct = 85, refundMana = 75, icdMs = 2400, effect = CONST_ME_HITBYFIRE }
			}
		},
		[12] = {
			power = "Fólio Eldritch Sombrio",
			desc = "[Passivo] +2 ML, +5% Dano Death, -6% Dano Recebido sob Utamo Vita",
			stats = { ml = 2, deathPct = 5, manaShieldEffPct = 6 }
		},
		[19] = {
			power = "Fólio Eldritch Voltaico",
			desc = "[Passivo] +2 ML, +110 HP Máx., +5% Dano Energia | [Ao atacar com Mana <=85%] Restaura +75 Mana fora de PZ (Recarga: 2.4s)",
			stats = { ml = 2, maxHp = 110, energyPct = 5 },
			mechanics = {
				{ kind = "mana_refund", id = "i37412_v19_mrf", trigger = "attack", maxManaBelowPct = 85, refundMana = 75, icdMs = 2400, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[37413] = { -- Eldritch Tome
		tier = 2,
		[13] = {
			power = "Tomo Eldritch Verdejante",
			desc = "[Passivo] +2 ML, +5% Dano Terra, +4% Cura Recebida/Lançada",
			stats = { ml = 2, earthPct = 5, healAmpPct = 4 }
		},
		[14] = {
			power = "Tomo Eldritch Glacial",
			desc = "[Passivo] +2 ML, +110 HP Máx., +4% Dano Gelo | [Ao acertar Gelo/Físico: 14% chance] Lentidão de -28% por 2.6s | [Ao atacar com Mana <=85%] Restaura +75 Mana fora de PZ (Recarga: 2.4s)",
			stats = { ml = 2, maxHp = 110, icePct = 4, frostSlowChance = 14, frostSlowPct = 28 },
			mechanics = {
				{ kind = "mana_refund", id = "i37413_v14_mp", trigger = "attack", maxManaBelowPct = 85, refundMana = 75, icdMs = 2400, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[38322] = { -- Midnight Tunic
		tier = 2,
		[13] = {
			power = "Túnica da Meia-Noite Verdejante",
			desc = "[Passivo] +1 ML, +4% Dano Terra, +150 Mana Máx., +4% Cura Recebida/Lançada",
			stats = { ml = 1, earthPct = 4, maxMana = 150, healAmpPct = 4 }
		},
		[14] = {
			power = "Túnica do Gelo da Meia-Noite",
			desc = "[Passivo] +1 ML, +4% Dano Gelo, +25 Mana/s",
			stats = { ml = 1, icePct = 4, manaRegen = 25 }
		}
	},
	[38323] = { -- Dawnfire Pantaloons
		tier = 2,
		[11] = {
			power = "Calças do Fogo da Aurora",
			desc = "[Passivo] +1 ML, +4% Dano Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, firePct = 4, burnChance = 12, burnDmg = 70 }
		},
		[12] = {
			power = "Calças da Aurora Sombria",
			desc = "[Passivo] +1 ML, +4% Dano Death, -5% Dano Recebido sob Utamo Vita",
			stats = { ml = 1, deathPct = 4, manaShieldEffPct = 5 }
		},
		[19] = {
			power = "Calças da Aurora Voltaica",
			desc = "[Passivo] +2 ML, +5% Dano Energia | [Ao acertar: 18% chance] Eco após 160ms de 34% do golpe em Energia (máx. 390; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, energyPct = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "i38323_v19_echo", chance = 18, pctOfHit = 0.34, maxDmg = 390, delayMs = 160, icdMs = 2400, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT }
			}
		}
	},
	[38312] = { -- Naga Sword
		tier = 2,
		[17] = {
			power = "Lâmina Naga da Maré Carmesim",
			desc = "[Passivo] +2 Sword, +3% Execução (<=40% HP), +3% Dano vs Slow | [Ao acertar: 18% chance] Desfere +25% do golpe em Gelo (máx. 380; 50% PvP; Recarga: 2.4s)",
			stats = { sword = 2, executePct = 3, ccAmpPct = 3, frostSlowChance = 15, frostSlowPct = 25 },
			mechanics = {
				{ kind = "hybrid_split", id = "i38312_v17_hyb", chance = 18, pct = 0.25, maxDmg = 380, icdMs = 2400, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK }
			}
		},
		[18] = {
			power = "Lâmina Naga da Égide Marinha",
			desc = "[Passivo] +2 Sword, +2 Shielding, +5% Res. Gelo | [Ao sofrer ataque <=2 SQMs: 16% chance] Contragolpe Holy (85 + 1.2x Shielding) + Lentidão (Recarga: 3.5s)",
			stats = { sword = 2, shielding = 2, iceResPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i38312_v18_cnt", chance = 16, baseDmg = 85, scaleStat = "shielding", scaleMult = 1.2, applySlow = true, icdMs = 3500, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[38313] = { -- Naga Axe
		tier = 2,
		[17] = {
			power = "Machado Naga da Correnteza",
			desc = "[Passivo] +2 Axe, +2% Life Leech, +4% Dano Crítico | [Ao acertar: 18% chance] Respingo Energy em até 2 monstros adjacentes (30% do golpe, máx. 370; Recarga: 2.6s)",
			stats = { axe = 2, lifeLeech = 2, critDamage = 4 },
			mechanics = {
				{ kind = "cleave_splash", id = "i38313_v17_clv", chance = 18, pct = 0.30, maxDmg = 370, maxTargets = 2, radius = 2, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		},
		[18] = {
			power = "Machado Naga do Bastião",
			desc = "[Passivo] +2 Axe, +2 Shielding, -2% Dano Recebido | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª restaura aliado próximo em 3x3 (140 + 1.4x Shielding; 70% solo; Recarga: 5s)",
			stats = { axe = 2, shielding = 2, reductionPct = 2 },
			mechanics = {
				{ kind = "charge", id = "i38313_v18_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "heal_pulse", baseDmg = 140, scaleStat = "shielding", scaleMult = 1.4, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[38314] = { -- Naga Club
		tier = 2,
		[17] = {
			power = "Clava Naga Esmagadora",
			desc = "[Passivo] +2 Club, +4% Dano Físico, +3% Pen. Armadura | [Ao acertar: 16% chance] Impacto Físico em até 2 monstros adjacentes (30% do golpe, máx. 370; Recarga: 2.5s)",
			stats = { club = 2, physicalPct = 4, armorPenPct = 3 },
			mechanics = {
				{ kind = "cleave_splash", id = "i38314_v17_clv", chance = 16, pct = 0.30, maxDmg = 370, maxTargets = 2, radius = 2, icdMs = 2500, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		},
		[18] = {
			power = "Clava Naga Protetora",
			desc = "[Passivo] +2 Club, +2 Shielding, +5% Defesa Melee | [Ao atacar: 18% chance] Barreira de 260 HP por 4s (Recarga: 5s)",
			stats = { club = 2, shielding = 2, boxDefPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "i38314_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 260, durationMs = 4000, icdMs = 5000, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[38316] = { -- Naga Crossbow
		tier = 2,
		[15] = {
			power = "Besta Naga da Maré Dourada",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +4% Dano Sniper (>=4 SQMs) | [Ao acertar: 16% chance] Ricochete Holy em até 2 monstros (45% do golpe, máx. 380; Recarga: 2.6s)",
			stats = { distance = 2, holyPct = 4, sniperPct = 4 },
			mechanics = {
				{ kind = "ricochet", id = "i38316_v15_ric", chance = 16, pctOfHit = 0.45, maxDmg = 380, maxTargets = 2, range = 3, icdMs = 2600, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_SMALLHOLY }
			}
		},
		[16] = {
			power = "Besta Naga Blindada",
			desc = "[Passivo] +2 Distance, +2 Shielding, +5% Pen. Armadura | [Ao atacar: 18% chance] Barreira de 280 HP por 4s (Recarga: 5s)",
			stats = { distance = 2, shielding = 2, armorPenPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "i38316_v16_bar", trigger = "on_attack", chance = 18, flatAmount = 280, durationMs = 4000, icdMs = 5000, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},

	-- === TIER 2: LEVEL 400 (SOUL WAR & PRIMAL) ===
	[37031] = { -- Soulcutter
		tier = 2,
		[17] = {
			power = "Lâmina da Alma Dilacerante",
			desc = "[Passivo] +2 Sword, +4% Execução (<=40% HP), +4% Dano Death | [Alvo sob Sangramento] +20% do golpe + 60 em Death (máx. 420; 50% PvP; Recarga: 2.2s)",
			stats = { sword = 2, executePct = 4, deathPct = 4 },
			mechanics = {
				{ kind = "cond_exploit", id = "i37031_v17_exp", requires = "bleed", pctOfHit = 0.20, baseBonus = 60, maxDmg = 420, icdMs = 2200, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[18] = {
			power = "Lâmina da Alma Consagrada",
			desc = "[Passivo] +2 Sword, +2 Shielding, +5% Res. Death | [Ao acertar: 18% chance] Pulso aliado 3x3 (120 + 1.2x Shielding; 50% solo; Recarga: 4s)",
			stats = { sword = 2, shielding = 2, deathResPct = 5 },
			mechanics = {
				{ kind = "ally_pulse", id = "i37031_v18_pls", trigger = "hit", chance = 18, radius = 3, healBase = 120, scaleStat = "shielding", scaleMult = 1.2, soloFactor = 0.5, icdMs = 4000, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[37032] = { -- Soulshredder
		tier = 2,
		[17] = {
			power = "Montante das Almas Gélidas",
			desc = "[Passivo] +2 Sword, +5% Dano vs Slow, +4% Dano Crítico | [Ao acertar: 20% chance] Respingo Ice em até 2 monstros adjacentes (28% do golpe, máx. 390; Recarga: 2.5s)",
			stats = { sword = 2, ccAmpPct = 5, critDamage = 4 },
			mechanics = {
				{ kind = "cleave_splash", id = "i37032_v17_clv", chance = 20, pct = 0.28, maxDmg = 390, maxTargets = 2, radius = 2, icdMs = 2500, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK }
			}
		},
		[18] = {
			power = "Montante da Égide Gélida",
			desc = "[Passivo] +2 Sword, +3 Shielding, -2% Dano Recebido | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (95 + 1.4x Shielding) + Lentidão (Recarga: 3.2s)",
			stats = { sword = 2, shielding = 3, reductionPct = 2 },
			mechanics = {
				{ kind = "shield_counter", id = "i37032_v18_cnt", chance = 18, baseDmg = 95, scaleStat = "shielding", scaleMult = 1.4, applySlow = true, icdMs = 3200, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[37033] = { -- Soulbiter
		tier = 2,
		[17] = {
			power = "Machado Morde-Almas",
			desc = "[Passivo] +2 Axe, +5% Dano vs DoT | [Ao acertar: 15% chance] Sangramento de 100/s por 3s (50% PvP) | [Ao acertar com HP <=65%: 20% chance] Dreno de 3% HP Máx. (Recarga: 3s)",
			stats = { axe = 2, dotAmpPct = 5, bleedChance = 15, bleedDmg = 100 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "i37033_v17_vit", trigger = "hit", chance = 20, hpBelowPct = 65, healPctMaxHp = 3, icdMs = 3000 }
			}
		},
		[18] = {
			power = "Machado da Sentinela Espectral",
			desc = "[Passivo] +2 Axe, +2 Shielding, -2% Dano Recebido | [Ao atacar: 18% chance] Barreira de 300 HP por 4s (Recarga: 4.5s)",
			stats = { axe = 2, shielding = 2, reductionPct = 2 },
			mechanics = {
				{ kind = "barrier", id = "i37033_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 300, durationMs = 4000, icdMs = 4500, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[37034] = { -- Souleater
		tier = 2,
		[17] = {
			power = "Devorador de Almas",
			desc = "[Passivo] +2 Axe, +4% Execução (<=40% HP), +5% Dano Crítico | [Ao acertar: 18% chance] Eco após 160ms de 34% do golpe em Físico (máx. 430; 50% PvP; Recarga: 2.6s)",
			stats = { axe = 2, executePct = 4, critDamage = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "i37034_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 430, delayMs = 160, icdMs = 2600, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Devorador da Fortaleza",
			desc = "[Passivo] +2 Axe, +3 Shielding, +5% Defesa Melee | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Holy 3x3 (115 + 1.4x Shielding; 75% em 3 adj.; 50% PvP; Recarga: 5s)",
			stats = { axe = 2, shielding = 3, boxDefPct = 5 },
			mechanics = {
				{ kind = "charge", id = "i37034_v18_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_burst", baseDmg = 115, scaleStat = "shielding", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[37035] = { -- Soulcrusher
		tier = 2,
		[17] = {
			power = "Esmagador de Almas",
			desc = "[Passivo] +2 Club, +4% Pen. Armadura, +4% Dano Físico | [Ao acertar: 18% chance] Impacto Físico em até 2 monstros adjacentes (30% do golpe, máx. 390; Recarga: 2.5s)",
			stats = { club = 2, armorPenPct = 4, physicalPct = 4 },
			mechanics = {
				{ kind = "cleave_splash", id = "i37035_v17_clv", chance = 18, pct = 0.30, maxDmg = 390, maxTargets = 2, radius = 2, icdMs = 2500, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		},
		[18] = {
			power = "Martelo da Vigília Eterna",
			desc = "[Passivo] +2 Club, +2 Shielding, +5% Res. Gelo | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (95 + 1.4x Shielding; Recarga: 3.2s)",
			stats = { club = 2, shielding = 2, iceResPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i37035_v18_cnt", chance = 18, baseDmg = 95, scaleStat = "shielding", scaleMult = 1.4, icdMs = 3200, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[37036] = { -- Soulmaimer
		tier = 2,
		[17] = {
			power = "Mutilador das Almas",
			desc = "[Passivo] +2 Club, +5% Dano Físico, +4% Dano HP <=50% | [Ao acertar: 18% chance] Descarga Energy em até 2 monstros adjacentes (30% do golpe, máx. 390; Recarga: 2.5s)",
			stats = { club = 2, physicalPct = 5, lowHpOffPct = 4 },
			mechanics = {
				{ kind = "cleave_splash", id = "i37036_v17_clv", chance = 18, pct = 0.30, maxDmg = 390, maxTargets = 2, radius = 2, icdMs = 2500, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		},
		[18] = {
			power = "Clava do Trovão Consagrado",
			desc = "[Passivo] +2 Club, +3 Shielding, -2% Dano Recebido | [Ao atacar: 18% chance] Barreira de 300 HP por 4s (Recarga: 4.5s)",
			stats = { club = 2, shielding = 3, reductionPct = 2 },
			mechanics = {
				{ kind = "barrier", id = "i37036_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 300, durationMs = 4000, icdMs = 4500, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[37037] = { -- Soulbleeder
		tier = 2,
		[15] = {
			power = "Arco Sangra-Almas Seráfico",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +4% Dano Sniper (>=4 SQMs) | [Alvo com Selo Seráfico] +22% do golpe + 60 em Holy (máx. 430; 50% PvP; Recarga: 2.2s)",
			stats = { distance = 2, holyPct = 4, sniperPct = 4 },
			mechanics = {
				{ kind = "cond_exploit", id = "i37037_v15_exp", requires = "seraph", pctOfHit = 0.22, baseBonus = 60, maxDmg = 430, icdMs = 2200, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Arco Sangra-Almas de Cerco",
			desc = "[Passivo] +2 Distance, +2 Shielding, +4% Pen. Armadura | [Ao acertar: 18% chance] Ricochete Holy em até 2 monstros (45% do golpe, máx. 400; Recarga: 2.6s)",
			stats = { distance = 2, shielding = 2, armorPenPct = 4 },
			mechanics = {
				{ kind = "ricochet", id = "i37037_v16_ric", chance = 18, pctOfHit = 0.45, maxDmg = 400, maxTargets = 2, range = 3, icdMs = 2600, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_SMALLHOLY }
			}
		}
	},
	[37038] = { -- Soulpiercer
		tier = 2,
		[15] = {
			power = "Besta Perfura-Almas",
			desc = "[Passivo] +2 Distance, +5% Pen. Armadura, +4% Dano Crítico | [Ao acertar: 18% chance] Eco após 160ms de 35% do golpe em Holy (máx. 430; 50% PvP; Recarga: 2.5s)",
			stats = { distance = 2, armorPenPct = 5, critDamage = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "i37038_v15_echo", chance = 18, pctOfHit = 0.35, maxDmg = 430, delayMs = 160, icdMs = 2500, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_SMALLHOLY }
			}
		},
		[16] = {
			power = "Besta do Bastião Espectral",
			desc = "[Passivo] +2 Distance, +2 Shielding, +4% Dano Físico | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Holy 3x3 (115 + 1.4x Shielding; 75% em 3 adj.; 50% PvP; Recarga: 5s)",
			stats = { distance = 2, shielding = 2, physicalPct = 4 },
			mechanics = {
				{ kind = "charge", id = "i37038_v16_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_burst", baseDmg = 115, scaleStat = "shielding", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[37039] = { -- Soultainter
		tier = 2,
		[11] = {
			power = "Corruptor da Forja Sombria",
			desc = "[Passivo] +2 ML, +5% Dano Fogo | [Alvo com Escaldar] +20% do golpe + 60 em Fogo (máx. 420; 50% PvP; Recarga: 2.2s)",
			stats = { ml = 2, firePct = 5 },
			mechanics = {
				{ kind = "cond_exploit", id = "i37039_v11_exp", requires = "scald", pctOfHit = 0.20, baseBonus = 60, maxDmg = 420, icdMs = 2200, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Corruptor do Abismo",
			desc = "[Passivo] +2 ML, +5% Dano Death, +2% Sifão de Mana | [Alvo com Entropia] +22% do golpe + 60 em Death (máx. 430; 50% PvP; Recarga: 2.2s)",
			stats = { ml = 2, deathPct = 5, siphonManaPct = 2 },
			mechanics = {
				{ kind = "cond_exploit", id = "i37039_v12_exp", requires = "entropy", pctOfHit = 0.22, baseBonus = 60, maxDmg = 430, icdMs = 2200, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Corruptor da Tormenta",
			desc = "[Passivo] +2 ML, +5% Dano Energia, +4% Dano Mana >=70% | [Ao acertar: 20% chance] Descarga Energy em até 2 monstros (32% do golpe, máx. 400; Recarga: 2.5s)",
			stats = { ml = 2, energyPct = 5, highManaDmgPct = 4 },
			mechanics = {
				{ kind = "cleave_splash", id = "i37039_v19_clv", chance = 20, pct = 0.32, maxDmg = 400, maxTargets = 2, radius = 2, icdMs = 2500, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT }
			}
		}
	},
	[37040] = { -- Soulhexer
		tier = 2,
		[13] = {
			power = "Feiticeiro das Raízes",
			desc = "[Passivo] +2 ML, +5% Dano Terra, +5% Cura Recebida/Lançada | [Alvo com Esporos] +20% do golpe + 60 em Terra (máx. 420; 50% PvP; Recarga: 2.2s)",
			stats = { ml = 2, earthPct = 5, healAmpPct = 5 },
			mechanics = {
				{ kind = "cond_exploit", id = "i37040_v13_exp", requires = "spores", pctOfHit = 0.20, baseBonus = 60, maxDmg = 420, icdMs = 2200, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_GREEN_RINGS }
			}
		},
		[14] = {
			power = "Feiticeiro Criogênico",
			desc = "[Passivo] +2 ML, +5% Dano Gelo, +5% Dano vs Slow | [Alvo Cristalizado] +22% do golpe + 60 em Gelo (máx. 430; 50% PvP; Recarga: 2.2s)",
			stats = { ml = 2, icePct = 5, ccAmpPct = 5 },
			mechanics = {
				{ kind = "cond_exploit", id = "i37040_v14_exp", requires = "crystal", pctOfHit = 0.22, baseBonus = 60, maxDmg = 430, icdMs = 2200, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK }
			}
		}
	},
	[37041] = { -- Soulshanks
		tier = 2,
		[11] = {
			power = "Calças das Brasas Eternas",
			desc = "[Passivo] +1 ML, +4% Dano Fogo, +12 Velocidade | [Ao atacar com Mana <=85%] Restaura +80 Mana fora de PZ (Recarga: 2.6s)",
			stats = { ml = 1, firePct = 4, speed = 12 },
			mechanics = {
				{ kind = "mana_refund", id = "i37041_v11_mp", trigger = "attack", maxManaBelowPct = 85, refundMana = 80, icdMs = 2600, effect = CONST_ME_HITBYFIRE }
			}
		},
		[12] = {
			power = "Calças do Horizonte Sombrio",
			desc = "[Passivo] +1 ML, +4% Dano Death, -6% Dano Recebido sob Utamo Vita, +10 Velocidade",
			stats = { ml = 1, deathPct = 4, manaShieldEffPct = 6, speed = 10 }
		},
		[19] = {
			power = "Calças da Corrente Voltaica",
			desc = "[Passivo] +1 ML, +4% Dano Energia, +15 Velocidade, +25 Mana/s",
			stats = { ml = 1, energyPct = 4, speed = 15, manaRegen = 25 }
		}
	},
	[37042] = { -- Soulstrider
		tier = 2,
		[13] = {
			power = "Calças do Passo Silvestre",
			desc = "[Passivo] +1 ML, +4% Dano Terra, +4% Cura Recebida/Lançada, +12 Velocidade",
			stats = { ml = 1, earthPct = 4, healAmpPct = 4, speed = 12 }
		},
		[14] = {
			power = "Calças da Passada Glacial",
			desc = "[Passivo] +1 ML, +4% Dano Gelo, +15 Velocidade, +2% Esquiva",
			stats = { ml = 1, icePct = 4, speed = 15, dodgePct = 2 }
		}
	},
	[37043] = { -- Soulshell (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[15] = {
				power = "Armadura Casca-de-Alma",
				desc = "[Passivo] +2 Distance, +3% Esquiva, +180 HP Máx.",
				stats = { distance = 2, dodgePct = 3, maxHp = 180 }
			},
			[16] = {
				power = "Couraça Casca-de-Ferro",
				desc = "[Passivo] +2 Shielding, -3% Dano Recebido, +220 HP Máx., +4% Defesa Melee",
				stats = { shielding = 2, reductionPct = 3, maxHp = 220, boxDefPct = 4 }
			}
		},
		[3] = {
			[15] = {
				power = "Armadura Casca-de-Alma Astral",
				desc = "[Passivo] +3 Distance, +4% Esquiva, +220 Max HP, +3% Dano Holy",
				stats = { distance = 3, dodgePct = 4, maxHp = 220, holyPct = 3 }
			},
			[16] = {
				power = "Couraça Casca-de-Ferro Astral",
				desc = "[Passivo] +3 Shielding, -4% Dano Recebido, +270 Max HP, +5% Defesa Melee",
				stats = { shielding = 3, reductionPct = 4, maxHp = 270, boxDefPct = 5 }
			}
		}
		}
	},
	[37044] = { -- Soulmantle (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[11] = {
				power = "Manto Solar das Almas",
				desc = "[Passivo] +2 ML, +4% Dano Fogo, +140 HP Máx.",
				stats = { ml = 2, firePct = 4, maxHp = 140 }
			},
			[12] = {
				power = "Manto da Entropia",
				desc = "[Passivo] +2 ML, +4% Dano Death, +180 Mana Máx., -5% Dano Recebido sob Utamo Vita",
				stats = { ml = 2, deathPct = 4, maxMana = 180, manaShieldEffPct = 5 }
			},
			[19] = {
				power = "Manto da Tempestade Etérea",
				desc = "[Passivo] +2 ML, +4% Dano Energia, +25 Mana/s, +120 HP Máx.",
				stats = { ml = 2, energyPct = 4, manaRegen = 25, maxHp = 120 }
			}
		},
		[3] = {
			[11] = {
				power = "Manto Solar das Almas Astral",
				desc = "[Passivo] +3 ML, +5% Dano Fogo, +190 Max HP, +2% Chance Crítica",
				stats = { ml = 3, firePct = 5, maxHp = 190, critChance = 2 }
			},
			[12] = {
				power = "Manto da Entropia Astral",
				desc = "[Passivo] +3 ML, +5% Dano Death, +220 Max Mana, -7% Dano Recebido sob Utamo Vita",
				stats = { ml = 3, deathPct = 5, maxMana = 220, manaShieldEffPct = 7 }
			},
			[19] = {
				power = "Manto da Tempestade Etérea Astral",
				desc = "[Passivo] +3 ML, +5% Dano Energia, +32 Mana/s, +170 Max HP",
				stats = { ml = 3, energyPct = 5, manaRegen = 32, maxHp = 170 }
			}
		}
		}
	},
	[37045] = { -- Soulshroud (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[13] = {
				power = "Mortalha da Árvore-Mundo",
				desc = "[Passivo] +2 ML, +5% Cura Recebida/Lançada, +160 HP Máx. | [Ao curar] Restaura +55 Mana fora de PZ (Recarga: 2.8s)",
				stats = { ml = 2, healAmpPct = 5, maxHp = 160 },
				mechanics = {
					{ kind = "mana_refund", id = "i37045_v13_mp", trigger = "heal", refundMana = 55, icdMs = 2800 }
				}
			},
			[14] = {
				power = "Mortalha do Frio Eterno",
				desc = "[Passivo] +2 ML, +4% Dano Gelo, +140 HP Máx., +5% Res. Gelo",
				stats = { ml = 2, icePct = 4, maxHp = 140, iceResPct = 5 }
			}
		},
		[3] = {
			[13] = {
				power = "Mortalha da Árvore-Mundo Astral",
				desc = "[Passivo] +3 ML, +7% Cura Recebida/Lançada, +200 Max HP | [Ao curar] Restaura +85 Mana fora de PZ (Recarga: 2.6s)",
				stats = { ml = 3, healAmpPct = 7, maxHp = 200 },
				mechanics = {
					{ kind = "mana_refund", id = "i37045_t3_v13_mp", trigger = "heal", refundMana = 85, icdMs = 2600 }
				}
			},
			[14] = {
				power = "Mortalha do Frio Eterno Astral",
				desc = "[Passivo] +3 ML, +5% Dano Gelo, +190 Max HP, +7% Res. Gelo",
				stats = { ml = 3, icePct = 5, maxHp = 190, iceResPct = 7 }
			}
		}
		}
	},
	[37046] = { -- Pair of Soulwalkers
		tier = 2,
		[17] = {
			power = "Botas dos Passos Carmesins",
			desc = "[Passivo] +10 Velocidade, +2% Esquiva, +150 HP Máx.",
			stats = { speed = 10, dodgePct = 2, maxHp = 150 }
		},
		[18] = {
			power = "Botas dos Passos Sagrados",
			desc = "[Passivo] +10 Velocidade, -2% Dano Recebido, +180 HP Máx.",
			stats = { speed = 10, reductionPct = 2, maxHp = 180 }
		}
	},
	[37047] = { -- Pair of Soulstalkers
		tier = 2,
		[15] = {
			power = "Botas do Caçador Espectral",
			desc = "[Passivo] +10 Velocidade, +3% Esquiva, +100 HP Máx.",
			stats = { speed = 10, dodgePct = 3, maxHp = 100 }
		},
		[16] = {
			power = "Botas do Sentinela Espectral",
			desc = "[Passivo] +8 Velocidade, +2% Esquiva, -2% Dano Recebido",
			stats = { speed = 8, dodgePct = 2, reductionPct = 2 }
		}
	},
	[37048] = { -- Soulbastion
		tier = 2,
		[17] = {
			power = "Bastião da Fúria Sombria",
			desc = "[Passivo] +2 Melee, +4% Dano HP <=50%, +180 HP Máx.",
			stats = { melee = 2, lowHpOffPct = 4, maxHp = 180 }
		},
		[18] = {
			power = "Bastião da Égide Eterna",
			desc = "[Passivo] +3 Shielding, -3% Dano Recebido, +3% Reflexão, +200 HP Máx.",
			stats = { shielding = 3, reductionPct = 3, reflectPct = 3, maxHp = 200 }
		}
	},
	[38601] = { -- Spiritthorn Armor (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[17] = {
				power = "Couraça de Espinhos Carmesim",
				desc = "[Passivo] +1% Chance Crítica, +4% Dano Crítico, +200 HP Máx., +2% Reflexão",
				stats = { critChance = 1, critDamage = 4, maxHp = 200, reflectPct = 2 }
			},
			[18] = {
				power = "Couraça de Espinhos Templária",
				desc = "[Passivo] -3% Dano Recebido, +3% Reflexão, +240 HP Máx.",
				stats = { reductionPct = 3, reflectPct = 3, maxHp = 240 }
			}
		},
		[3] = {
			[17] = {
				power = "Couraça de Espinhos Carmesim Astral",
				desc = "[Passivo] +1 Melee, +2% Chance Crítica, +5% Dano Crítico, +240 Max HP, +3% Reflexão",
				stats = { melee = 1, critChance = 2, critDamage = 5, maxHp = 240, reflectPct = 3 }
			},
			[18] = {
				power = "Couraça de Espinhos Templária Astral",
				desc = "[Passivo] +1 Shielding, -4% Dano Recebido, +4% Reflexão, +280 Max HP",
				stats = { shielding = 1, reductionPct = 4, reflectPct = 4, maxHp = 280 }
			}
		}
		}
	},
	[38602] = { -- Spiritthorn Helmet
		tier = 2,
		[17] = {
			power = "Elmo de Espinhos Feroz",
			desc = "[Passivo] +2 Melee, +3% Execução (<=40% HP), +140 HP Máx.",
			stats = { melee = 2, executePct = 3, maxHp = 140 }
		},
		[18] = {
			power = "Elmo de Espinhos Protetor",
			desc = "[Passivo] +2 Shielding, -2% Dano Recebido, +4% Def. HP <=45%",
			stats = { shielding = 2, reductionPct = 2, lowHpDefPct = 4 }
		}
	},
	[38614] = { -- Charged Spiritthorn Ring
		tier = 2,
		[17] = {
			power = "Anel de Espinhos Sanguinário",
			desc = "[Passivo] +1 Melee, +3% Dano Curta Distância (<=1 SQM), +120 HP Máx.",
			stats = { melee = 1, closeRangePct = 3, maxHp = 120 }
		},
		[18] = {
			power = "Anel de Espinhos da Égide",
			desc = "[Passivo] +2 Shielding, +2% Reflexão, +5% Res. Física",
			stats = { shielding = 2, reflectPct = 2, physResPct = 5 }
		}
	},
	[38603] = { -- Alicorn Headguard (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[15] = {
				power = "Elmo do Alicórnio Solar",
				desc = "[Passivo] +2 Distance, +4% Dano Holy, +120 HP Máx.",
				stats = { distance = 2, holyPct = 4, maxHp = 120 }
			},
			[16] = {
				power = "Elmo do Alicórnio Blindado",
				desc = "[Passivo] +2 Shielding, -2% Dano Recebido, +160 HP Máx.",
				stats = { shielding = 2, reductionPct = 2, maxHp = 160 }
			}
		},
		[3] = {
			[15] = {
				power = "Elmo do Alicórnio Solar Astral",
				desc = "[Passivo] +3 Distance, +5% Dano Holy, +3% Dano Crítico, +160 Max HP",
				stats = { distance = 3, holyPct = 5, critDamage = 3, maxHp = 160 }
			},
			[16] = {
				power = "Elmo do Alicórnio Blindado Astral",
				desc = "[Passivo] +3 Shielding, -3% Dano Recebido, +210 Max HP, +4% Res. Física",
				stats = { shielding = 3, reductionPct = 3, maxHp = 210, physResPct = 4 }
			}
		}
		}
	},
	[38604] = { -- Alicorn Quiver (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[15] = {
				power = "Aljava do Alicórnio Seráfico",
				desc = "[Passivo] +2 Distance, +3% Proc Sagrado | [Ao acertar: 16% chance] +65 Mana fora de PZ (Recarga: 2.6s)",
				stats = { distance = 2, holyProcPct = 3 },
				mechanics = {
					{ kind = "mana_refund", id = "i38604_v15_mp", trigger = "attack", maxManaBelowPct = 90, refundMana = 65, chance = 16, icdMs = 2600, effect = CONST_ME_HOLYDAMAGE }
				}
			},
			[16] = {
				power = "Aljava do Alicórnio de Cerco",
				desc = "[Passivo] +2 Distance, +2 Shielding, +4% Pen. Armadura | [Ao atacar: 16% chance] Barreira de 280 HP por 4s (Recarga: 5s)",
				stats = { distance = 2, shielding = 2, armorPenPct = 4 },
				mechanics = {
					{ kind = "barrier", id = "i38604_v16_bar", trigger = "on_attack", chance = 16, flatAmount = 280, durationMs = 4000, icdMs = 5000, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		},
		[3] = {
			[15] = {
				power = "Aljava do Alicórnio Seráfico Astral",
				desc = "[Passivo] +3 Distance, +4% Proc Sagrado, +2% Dano Crítico | [Ao acertar: 18% chance] +95 Mana fora de PZ (Recarga: 2.5s)",
				stats = { distance = 3, holyProcPct = 4, critDamage = 2 },
				mechanics = {
					{ kind = "mana_refund", id = "i38604_t3_v15_mp", trigger = "attack", maxManaBelowPct = 90, refundMana = 95, chance = 18, icdMs = 2500, effect = CONST_ME_HOLYDAMAGE }
				}
			},
			[16] = {
				power = "Aljava do Alicórnio de Cerco Astral",
				desc = "[Passivo] +3 Distance, +3 Shielding, +5% Pen. Armadura | [Ao atacar: 18% chance] Barreira de 340 HP por 4s (Recarga: 4.8s)",
				stats = { distance = 3, shielding = 3, armorPenPct = 5 },
				mechanics = {
					{ kind = "barrier", id = "i38604_t3_v16_bar", trigger = "on_attack", chance = 18, flatAmount = 340, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		}
		}
	},
	[38617] = { -- Charged Alicorn Ring
		tier = 2,
		[15] = {
			power = "Anel do Alicórnio Veloz",
			desc = "[Passivo] +1 Distance, +8 Velocidade, +2% Esquiva",
			stats = { distance = 1, speed = 8, dodgePct = 2 }
		},
		[16] = {
			power = "Anel do Alicórnio Firme",
			desc = "[Passivo] +2 Shielding, +4% Defesa Melee, +120 HP Máx.",
			stats = { shielding = 2, boxDefPct = 4, maxHp = 120 }
		}
	},
	[38605] = { -- Arcanomancer Regalia (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[11] = {
				power = "Coroa do Arcanomante Solar",
				desc = "[Passivo] +2 ML, +4% Dano Fogo, +3% Dano Crítico",
				stats = { ml = 2, firePct = 4, critDamage = 3 }
			},
			[12] = {
				power = "Coroa do Arcanomante Sombrio",
				desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano Recebido sob Utamo Vita",
				stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 }
			},
			[19] = {
				power = "Coroa do Arcanomante Voltaico",
				desc = "[Passivo] +2 ML, +4% Dano Energia, +4% Dano Mana >=70%",
				stats = { ml = 2, energyPct = 4, highManaDmgPct = 4 }
			}
		},
		[3] = {
			[11] = {
				power = "Coroa do Arcanomante Solar Astral",
				desc = "[Passivo] +3 ML, +5% Dano Fogo, +4% Dano Crítico, +2% Chance Crítica",
				stats = { ml = 3, firePct = 5, critDamage = 4, critChance = 2 }
			},
			[12] = {
				power = "Coroa do Arcanomante Sombrio Astral",
				desc = "[Passivo] +3 ML, +5% Dano Death, -7% Dano Recebido sob Utamo Vita",
				stats = { ml = 3, deathPct = 5, manaShieldEffPct = 7 }
			},
			[19] = {
				power = "Coroa do Arcanomante Voltaico Astral",
				desc = "[Passivo] +3 ML, +5% Dano Energia, +6% Dano Mana >=70%, +2% Chance Crítica",
				stats = { ml = 3, energyPct = 5, highManaDmgPct = 6, critChance = 2 }
			}
		}
		}
	},
	[38606] = { -- Arcanomancer Folio (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[11] = {
				power = "Fólio do Arcanomante Rubro",
				desc = "[Passivo] +2 ML, +5% Dano vs DoT | [Ao acertar: 18% chance] Pulso Fire em até 2 monstros adjacentes (30% do golpe, máx. 390; Recarga: 2.6s)",
				stats = { ml = 2, dotAmpPct = 5 },
				mechanics = {
					{ kind = "cleave_splash", id = "i38606_v11_clv", chance = 18, pct = 0.30, maxDmg = 390, maxTargets = 2, radius = 2, icdMs = 2600, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
				}
			},
			[12] = {
				power = "Fólio do Arcanomante Abissal",
				desc = "[Passivo] +2 ML, +3% Sifão de Mana, +160 Mana Máx. | [Ao sofrer dano sob Utamo Vita] Absorve 8% via Mana (Recarga: 2.2s)",
				stats = { ml = 2, siphonManaPct = 3, maxMana = 160 },
				mechanics = {
					{ kind = "mana_shield_absorb", id = "i38606_v12_ms", absorbPct = 8, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
				}
			},
			[19] = {
				power = "Fólio do Arcanomante Tempestuoso",
				desc = "[Passivo] +2 ML, +30 Mana/s, +4% Dano Energia | [Ao atacar com Mana <=85%] Restaura +85 Mana fora de PZ (Recarga: 2.5s)",
				stats = { ml = 2, manaRegen = 30, energyPct = 4 },
				mechanics = {
					{ kind = "mana_refund", id = "i38606_v19_mp", trigger = "attack", maxManaBelowPct = 85, refundMana = 85, icdMs = 2500, effect = CONST_ME_ENERGYHIT }
				}
			}
		},
		[3] = {
			[11] = {
				power = "Fólio do Arcanomante Rubro Astral",
				desc = "[Passivo] +3 ML, +7% Dano vs DoT | [Ao acertar: 20% chance] Pulso Fire em até 2 monstros adjacentes (36% do golpe, máx. 450; Recarga: 2.5s)",
				stats = { ml = 3, dotAmpPct = 7 },
				mechanics = {
					{ kind = "cleave_splash", id = "i38606_t3_v11_clv", chance = 20, pctOfHit = 0.36, maxDmg = 450, maxTargets = 2, radius = 2, icdMs = 2500, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
				}
			},
			[12] = {
				power = "Fólio do Arcanomante Abissal Astral",
				desc = "[Passivo] +3 ML, +4% Sifão de Mana, +200 Max Mana | [Sob Utamo Vita] Restaura +125 Mana + Barreira 7% HP ao sofrer golpe (Recarga: 2.2s)",
				stats = { ml = 3, siphonManaPct = 4, maxMana = 200 },
				mechanics = {
					{ kind = "mana_shield_absorb", id = "i38606_t3_v12_ms", manaRestore = 125, convertBarrierPct = 7, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
				}
			},
			[19] = {
				power = "Fólio do Arcanomante Tempestuoso Astral",
				desc = "[Passivo] +3 ML, +38 Mana/s, +5% Dano Energia | [Ao atacar com Mana <=85%] Restaura +115 Mana (Recarga: 2.4s)",
				stats = { ml = 3, manaRegen = 38, energyPct = 5 },
				mechanics = {
					{ kind = "mana_refund", id = "i38606_t3_v19_mp", trigger = "attack", maxManaBelowPct = 85, refundMana = 115, icdMs = 2400, effect = CONST_ME_ENERGYHIT }
				}
			}
		}
		}
	},
	[38620] = { -- Charged Arcanomancer Sigil
		tier = 2,
		[11] = {
			power = "Selo do Arcanomancer Ígneo",
			desc = "[Passivo] +1 ML, +4% Dano Fogo, +20 Mana/s",
			stats = { ml = 1, firePct = 4, manaRegen = 20 }
		},
		[12] = {
			power = "Selo do Arcanomancer Vazio",
			desc = "[Passivo] +1 ML, +4% Dano Death, +150 Mana Máx.",
			stats = { ml = 1, deathPct = 4, maxMana = 150 }
		},
		[19] = {
			power = "Selo do Arcanomancer Estático",
			desc = "[Passivo] +1 ML, +4% Dano Energia, +8 Velocidade",
			stats = { ml = 1, energyPct = 4, speed = 8 }
		}
	},
	[38607] = { -- Arboreal Crown (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[13] = {
				power = "Coroa Arbórea de Gaia",
				desc = "[Passivo] +2 ML, +5% Cura Recebida/Lançada, +140 HP Máx.",
				stats = { ml = 2, healAmpPct = 5, maxHp = 140 }
			},
			[14] = {
				power = "Coroa Arbórea Permafrost",
				desc = "[Passivo] +2 ML, +4% Dano Gelo, +5% Dano vs Slow",
				stats = { ml = 2, icePct = 4, ccAmpPct = 5 }
			}
		},
		[3] = {
			[13] = {
				power = "Coroa Arbórea de Gaia Astral",
				desc = "[Passivo] +3 ML, +7% Cura Recebida/Lançada, +180 Max HP, +4% Dano Terra",
				stats = { ml = 3, healAmpPct = 7, maxHp = 180, earthPct = 4 }
			},
			[14] = {
				power = "Coroa Arbórea Permafrost Astral",
				desc = "[Passivo] +3 ML, +5% Dano Gelo, +7% Dano vs Slow, +3% Dano Crítico",
				stats = { ml = 3, icePct = 5, ccAmpPct = 7, critDamage = 3 }
			}
		}
		}
	},
	[38608] = { -- Arboreal Tome (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[13] = {
				power = "Tomo Arbóreo Simbiótico",
				desc = "[Passivo] +2 ML, +5% Dano Terra | [Ao curar] +1 carga (máx. 3, 6.5s); na 3ª pulso aliado 3x3 (120 + 1.5x ML; 70% solo; Recarga: 5s)",
				stats = { ml = 2, earthPct = 5 },
				mechanics = {
					{ kind = "charge", id = "i38608_v13_chg", trigger = "heal", maxStacks = 3, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "heal_pulse", baseDmg = 120, scaleStat = "ml", scaleMult = 1.5, effect = CONST_ME_MAGIC_GREEN }
				}
			},
			[14] = {
				power = "Tomo Arbóreo Criogênico",
				desc = "[Passivo] +2 ML, +4% Dano Gelo, +2% Esquiva | [Ao atacar: 18% chance] Barreira de 280 HP por 4s (Recarga: 5s)",
				stats = { ml = 2, icePct = 4, dodgePct = 2 },
				mechanics = {
					{ kind = "barrier", id = "i38608_v14_bar", trigger = "on_attack", chance = 18, flatAmount = 280, durationMs = 4000, icdMs = 5000, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		},
		[3] = {
			[13] = {
				power = "Tomo Arbóreo Simbiótico Astral",
				desc = "[Passivo] +3 ML, +6% Dano Terra, +4% Eficácia Cura | [Ao curar] +1 carga (3ª pulso aliado 3x3: 150 + 1.55x ML; Recarga: 4.8s)",
				stats = { ml = 3, earthPct = 6, healAmpPct = 4 },
				mechanics = {
					{ kind = "charge", id = "i38608_t3_v13_chg", trigger = "heal", maxStacks = 3, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4800, climaxType = "heal_pulse", baseDmg = 150, scaleStat = "ml", scaleMult = 1.55, effect = CONST_ME_MAGIC_GREEN }
				}
			},
			[14] = {
				power = "Tomo Arbóreo Criogênico Astral",
				desc = "[Passivo] +3 ML, +5% Dano Gelo, +3% Esquiva | [Ao atacar: 18% chance] Barreira de 340 HP por 4s (Recarga: 4.8s)",
				stats = { ml = 3, icePct = 5, dodgePct = 3 },
				mechanics = {
					{ kind = "barrier", id = "i38608_t3_v14_bar", trigger = "on_attack", chance = 18, flatAmount = 340, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		}
		}
	},
	[38623] = { -- Charged Arboreal Ring
		tier = 2,
		[13] = {
			power = "Anel Arbóreo Vital",
			desc = "[Passivo] +1 ML, +4% Cura Recebida/Lançada, +25 HP/s",
			stats = { ml = 1, healAmpPct = 4, hpRegen = 25 }
		},
		[14] = {
			power = "Anel Arbóreo Glacial",
			desc = "[Passivo] +1 ML, +4% Dano Gelo, +8 Velocidade",
			stats = { ml = 1, icePct = 4, speed = 8 }
		}
	},

	-- === TIER 3: LEVEL 500-600 (SANGUINE & GRAND SANGUINE) ===
	[39157] = { -- Sanguine Legs
		tier = 3,
		[17] = {
			power = "Grevas Sanguíneas Carmesins",
			desc = "[Passivo] +2 Melee, +4% Execução (<=40% HP), +160 HP Máx.",
			stats = { melee = 2, executePct = 4, maxHp = 160 }
		},
		[18] = {
			power = "Grevas Sanguíneas Consagradas",
			desc = "[Passivo] +2 Shielding, -3% Dano Recebido, +200 HP Máx.",
			stats = { shielding = 2, reductionPct = 3, maxHp = 200 }
		}
	},
	[39162] = { -- Sanguine Greaves
		tier = 3,
		[15] = {
			power = "Grevas Sanguíneas Seráficas",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +3% Esquiva",
			stats = { distance = 2, holyPct = 4, dodgePct = 3 }
		},
		[16] = {
			power = "Grevas Sanguíneas de Cerco",
			desc = "[Passivo] +2 Shielding, -2% Dano Recebido, +160 HP Máx., +4% Pen. Armadura",
			stats = { shielding = 2, reductionPct = 2, maxHp = 160, armorPenPct = 4 }
		}
	},
	[39165] = { -- Sanguine Boots
		tier = 3,
		[11] = {
			power = "Botas Sanguíneas Solares",
			desc = "[Passivo] +1 ML, +12 Velocidade, +4% Dano Fogo",
			stats = { ml = 1, speed = 12, firePct = 4 }
		},
		[12] = {
			power = "Botas Sanguíneas do Vazio",
			desc = "[Passivo] +1 ML, +12 Velocidade, +4% Dano Death, -4% Dano Recebido sob Utamo Vita",
			stats = { ml = 1, speed = 12, deathPct = 4, manaShieldEffPct = 4 }
		},
		[19] = {
			power = "Botas Sanguíneas Voltaicas",
			desc = "[Passivo] +1 ML, +15 Velocidade, +4% Dano Energia",
			stats = { ml = 1, speed = 15, energyPct = 4 }
		}
	},
	[39168] = { -- Sanguine Galoshes
		tier = 3,
		[13] = {
			power = "Galochas Sanguíneas de Gaia",
			desc = "[Passivo] +1 ML, +12 Velocidade, +5% Cura Recebida/Lançada",
			stats = { ml = 1, speed = 12, healAmpPct = 5 }
		},
		[14] = {
			power = "Galochas Sanguíneas Glaciais",
			desc = "[Passivo] +1 ML, +15 Velocidade, +4% Dano Gelo",
			stats = { ml = 1, speed = 15, icePct = 4 }
		}
	},
	[39145] = { -- Sanguine Blade
		tier = 3,
		[17] = {
			power = "Lâmina Sanguínea Ardente",
			desc = "[Passivo] +2 Sword, +5% Dano vs DoT | [Ao acertar Fogo/Físico: 16% chance] Queimadura de 105/s por 3s (50% PvP; Recarga: 2s)",
			stats = { sword = 2, dotAmpPct = 5, burnChance = 16, burnDmg = 105 }
		},
		[18] = {
			power = "Lâmina Sanguínea Purificadora",
			desc = "[Passivo] +2 Sword, +2 Shielding, +5% Res. Fogo | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.5s)",
			stats = { sword = 2, shielding = 2, fireResPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "i39145_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4500, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[39146] = { -- Grand Sanguine Blade
		tier = 3,
		[17] = {
			power = "Lâmina Grã-Sanguínea Rubra",
			desc = "[Passivo] +2 Sword, +6% Dano vs DoT, +4% Execução (<=40% HP) | [Ao acertar com HP <=70%: 18% chance] Dreno de 3% HP Máx. (Recarga: 3.5s)",
			stats = { sword = 2, dotAmpPct = 6, executePct = 4 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "i39146_v17_vit", trigger = "hit", chance = 18, hpBelowPct = 70, healPctMaxHp = 3, icdMs = 3500 }
			}
		},
		[18] = {
			power = "Lâmina Grã-Sanguínea Solar",
			desc = "[Passivo] +2 Sword, +3 Shielding, -2% Dano Recebido | [Ao acertar: 20% chance] Pulso aliado 3x3 (135 + 1.3x Shielding; 50% solo; Recarga: 4s)",
			stats = { sword = 2, shielding = 3, reductionPct = 2 },
			mechanics = {
				{ kind = "ally_pulse", id = "i39146_v18_pls", trigger = "hit", chance = 20, radius = 3, healBase = 135, scaleStat = "shielding", scaleMult = 1.3, soloFactor = 0.5, icdMs = 4000, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[39147] = { -- Sanguine Cudgel
		tier = 3,
		[17] = {
			power = "Clava Sanguínea Maldita",
			desc = "[Passivo] +2 Club, +4% Dano Death, +4% Execução (<=40% HP) | [Alvo sob Sangramento] +20% do golpe + 65 em Death (máx. 440; 50% PvP; Recarga: 2.4s)",
			stats = { club = 2, deathPct = 4, executePct = 4 },
			mechanics = {
				{ kind = "cond_exploit", id = "i39147_v17_exp", requires = "bleed", pctOfHit = 0.20, baseBonus = 65, maxDmg = 440, icdMs = 2400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[18] = {
			power = "Clava Sanguínea do Juramento",
			desc = "[Passivo] +2 Club, +2 Shielding, +5% Res. Death | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.4x Shielding; Recarga: 3.2s)",
			stats = { club = 2, shielding = 2, deathResPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i39147_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.4, icdMs = 3200, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[39148] = { -- Grand Sanguine Cudgel
		tier = 3,
		[17] = {
			power = "Clava Grã-Sanguínea Sombria",
			desc = "[Passivo] +2 Club, +5% Dano Death, +5% Dano HP <=50% | [Ao acertar: 20% chance] Eco após 160ms de 34% do golpe em Death (máx. 450; 50% PvP; Recarga: 2.6s)",
			stats = { club = 2, deathPct = 5, lowHpOffPct = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "i39148_v17_echo", chance = 20, pctOfHit = 0.34, maxDmg = 450, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[18] = {
			power = "Clava Grã-Sanguínea da Égide",
			desc = "[Passivo] +2 Club, +3 Shielding, -2% Dano Recebido | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Holy 3x3 (120 + 1.4x Shielding; 75% em 3 adj.; 50% PvP; Recarga: 5s)",
			stats = { club = 2, shielding = 3, reductionPct = 2 },
			mechanics = {
				{ kind = "charge", id = "i39148_v18_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_burst", baseDmg = 120, scaleStat = "shielding", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[39149] = { -- Sanguine Hatchet
		tier = 3,
		[17] = {
			power = "Machado Sanguíneo das Chamas",
			desc = "[Passivo] +2 Axe, +5% Dano vs DoT | [Ao acertar: 16% chance] Sangramento de 105/s por 3s (50% PvP; Recarga: 2s)",
			stats = { axe = 2, dotAmpPct = 5, bleedChance = 16, bleedDmg = 105 }
		},
		[18] = {
			power = "Machado Sanguíneo Guardião",
			desc = "[Passivo] +2 Axe, +2 Shielding, +5% Defesa Melee | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.5s)",
			stats = { axe = 2, shielding = 2, boxDefPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "i39149_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4500, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[39150] = { -- Grand Sanguine Hatchet
		tier = 3,
		[17] = {
			power = "Machado Grã-Sanguíneo da Pira",
			desc = "[Passivo] +2 Axe, +6% Dano Curta Distância (<=1 SQM), +4% Execução (<=40% HP) | [Ao acertar: 18% chance] Corte em área 2 monstros adjacentes (30% do golpe, máx. 410; Recarga: 2.5s)",
			stats = { axe = 2, closeRangePct = 6, executePct = 4 },
			mechanics = {
				{ kind = "cleave_splash", id = "i39150_v17_clv", chance = 18, pct = 0.30, maxDmg = 410, maxTargets = 2, radius = 2, icdMs = 2500, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[18] = {
			power = "Machado Grã-Sanguíneo Consagrado",
			desc = "[Passivo] +2 Axe, +3 Shielding, -2% Dano Recebido | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (105 + 1.4x Shielding) +120 HP (Recarga: 3.5s)",
			stats = { axe = 2, shielding = 3, reductionPct = 2 },
			mechanics = {
				{ kind = "shield_counter", id = "i39150_v18_cnt", chance = 18, baseDmg = 105, scaleStat = "shielding", scaleMult = 1.4, healSelf = 120, icdMs = 3500, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[39151] = { -- Sanguine Razor
		tier = 3,
		[17] = {
			power = "Espada Sanguínea Voltaica",
			desc = "[Passivo] +2 Sword, +5% Dano Energia, +4% Dano Crítico | [Ao acertar: 18% chance] Descarga Energy em até 2 monstros adjacentes (30% do golpe, máx. 410; Recarga: 2.6s)",
			stats = { sword = 2, energyPct = 5, critDamage = 4 },
			mechanics = {
				{ kind = "cleave_splash", id = "i39151_v17_clv", chance = 18, pct = 0.30, maxDmg = 410, maxTargets = 2, radius = 2, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		},
		[18] = {
			power = "Espada Sanguínea da Citadela",
			desc = "[Passivo] +2 Sword, +3 Shielding, -2% Dano Recebido | [Ao acertar: 18% chance] Pulso aliado 3x3 (135 + 1.3x Shielding; 50% solo; Recarga: 4.2s)",
			stats = { sword = 2, shielding = 3, reductionPct = 2 },
			mechanics = {
				{ kind = "ally_pulse", id = "i39151_v18_pls", trigger = "hit", chance = 18, radius = 3, healBase = 135, scaleStat = "shielding", scaleMult = 1.3, soloFactor = 0.5, icdMs = 4200, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[39152] = { -- Grand Sanguine Razor
		tier = 3,
		[17] = {
			power = "Espada Grã-Sanguínea Tempestuosa",
			desc = "[Passivo] +2 Sword, +5% Dano Energia, +5% Pen. Armadura | [Ao acertar: 20% chance] Eco após 160ms de 35% do golpe em Energia (máx. 450; 50% PvP; Recarga: 2.6s)",
			stats = { sword = 2, energyPct = 5, armorPenPct = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "i39152_v17_echo", chance = 20, pctOfHit = 0.35, maxDmg = 450, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		},
		[18] = {
			power = "Espada Grã-Sanguínea Soberana",
			desc = "[Passivo] +2 Sword, +3 Shielding, -3% Dano Recebido | [Último Suspiro: HP <=22%] Mitiga 30% do golpe, cura 18% HP e concede Barreira 450 HP (Recarga: 60s)",
			stats = { sword = 2, shielding = 3, reductionPct = 3 },
			mechanics = {
				{ kind = "last_stand", id = "i39152_v18_ls", triggerHpPct = 22, hitMitigatePct = 30, healPct = 18, barrierAmount = 450, barrierMs = 5000, icdMs = 60000, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[39153] = { -- Sanguine Bludgeon
		tier = 3,
		[17] = {
			power = "Martelo Sanguíneo Telúrico",
			desc = "[Passivo] +2 Club, +5% Pen. Armadura, +4% Execução (<=40% HP) | [Ao acertar: 18% chance] Impacto Físico em até 2 monstros adjacentes (30% do golpe, máx. 410; Recarga: 2.6s)",
			stats = { club = 2, armorPenPct = 5, executePct = 4 },
			mechanics = {
				{ kind = "cleave_splash", id = "i39153_v17_clv", chance = 18, pct = 0.30, maxDmg = 410, maxTargets = 2, radius = 2, icdMs = 2600, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		},
		[18] = {
			power = "Martelo Sanguíneo Inabalável",
			desc = "[Passivo] +2 Club, +3 Shielding, +5% Res. Terra | [Ao atacar: 18% chance] Barreira de 340 HP por 4s (Recarga: 4.5s)",
			stats = { club = 2, shielding = 3, earthResPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "i39153_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 340, durationMs = 4000, icdMs = 4500, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[39154] = { -- Grand Sanguine Bludgeon
		tier = 3,
		[17] = {
			power = "Martelo Grã-Sanguíneo Sísmico",
			desc = "[Passivo] +2 Club, +6% Dano Físico, +5% Dano HP <=50% | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Físico 3x3 (125 + 1.4x Melee; 75% em 3 adj.; 50% PvP; Recarga: 5s)",
			stats = { club = 2, physicalPct = 6, lowHpOffPct = 5 },
			mechanics = {
				{ kind = "charge", id = "i39154_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_burst", baseDmg = 125, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		},
		[18] = {
			power = "Martelo Grã-Sanguíneo Baluarte",
			desc = "[Passivo] +2 Club, +3 Shielding, -3% Dano Recebido | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (105 + 1.4x Shielding; Recarga: 3.2s)",
			stats = { club = 2, shielding = 3, reductionPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i39154_v18_cnt", chance = 18, baseDmg = 105, scaleStat = "shielding", scaleMult = 1.4, icdMs = 3200, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[39155] = { -- Sanguine Battleaxe
		tier = 3,
		[17] = {
			power = "Machado de Guerra Sanguíneo",
			desc = "[Passivo] +2 Axe, +5% Dano Death, +4% Dano HP <=50% | [Ao acertar: 18% chance] Eco após 160ms de 34% do golpe em Death (máx. 440; 50% PvP; Recarga: 2.6s)",
			stats = { axe = 2, deathPct = 5, lowHpOffPct = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "i39155_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 440, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[18] = {
			power = "Machado de Guerra Templário",
			desc = "[Passivo] +2 Axe, +3 Shielding, +5% Res. Death | [Ao acertar: 18% chance] Pulso aliado 3x3 (135 + 1.3x Shielding; 50% solo; Recarga: 4.2s)",
			stats = { axe = 2, shielding = 3, deathResPct = 5 },
			mechanics = {
				{ kind = "ally_pulse", id = "i39155_v18_pls", trigger = "hit", chance = 18, radius = 3, healBase = 135, scaleStat = "shielding", scaleMult = 1.3, soloFactor = 0.5, icdMs = 4200, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[39156] = { -- Grand Sanguine Battleaxe
		tier = 3,
		[17] = {
			power = "Machado Grã-Sanguíneo Carniceiro",
			desc = "[Passivo] +2 Axe, +5% Dano Death, +5% Execução (<=40% HP) | [Alvo sob Sangramento] +22% do golpe + 70 em Death (máx. 460; 50% PvP; Recarga: 2.4s)",
			stats = { axe = 2, deathPct = 5, executePct = 5 },
			mechanics = {
				{ kind = "cond_exploit", id = "i39156_v17_exp", requires = "bleed", pctOfHit = 0.22, baseBonus = 70, maxDmg = 460, icdMs = 2400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[18] = {
			power = "Machado Grã-Sanguíneo da Cruzada",
			desc = "[Passivo] +2 Axe, +3 Shielding, -3% Dano Recebido | [Ao atacar: 20% chance] Barreira de 360 HP por 4s (Recarga: 4.5s)",
			stats = { axe = 2, shielding = 3, reductionPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i39156_v18_bar", trigger = "on_attack", chance = 20, flatAmount = 360, durationMs = 4000, icdMs = 4500, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[39158] = { -- Sanguine Bow
		tier = 3,
		[15] = {
			power = "Arco Sanguíneo Seráfico",
			desc = "[Passivo] +2 Distance, +5% Dano Holy, +4% Dano Sniper (>=4 SQMs) | [Alvo com Selo Seráfico] +22% do golpe + 65 em Holy (máx. 450; 50% PvP; Recarga: 2.4s)",
			stats = { distance = 2, holyPct = 5, sniperPct = 4 },
			mechanics = {
				{ kind = "cond_exploit", id = "i39158_v15_exp", requires = "seraph", pctOfHit = 0.22, baseBonus = 65, maxDmg = 450, icdMs = 2400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Arco Sanguíneo do Bastião",
			desc = "[Passivo] +2 Distance, +2 Shielding, +5% Pen. Armadura | [Ao acertar: 18% chance] Ricochete Holy em até 2 monstros (45% do golpe, máx. 410; Recarga: 2.6s)",
			stats = { distance = 2, shielding = 2, armorPenPct = 5 },
			mechanics = {
				{ kind = "ricochet", id = "i39158_v16_ric", chance = 18, pctOfHit = 0.45, maxDmg = 410, maxTargets = 2, range = 3, icdMs = 2600, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_SMALLHOLY }
			}
		}
	},
	[39159] = { -- Grand Sanguine Bow
		tier = 3,
		[15] = {
			power = "Arco Grã-Sanguíneo Celestial",
			desc = "[Passivo] +2 Distance, +5% Dano Holy, +4% Proc Sagrado | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Holy 3x3 (125 + 1.5x Distance; 75% em 3 adj.; 50% PvP; Recarga: 5s)",
			stats = { distance = 2, holyPct = 5, holyProcPct = 4 },
			mechanics = {
				{ kind = "charge", id = "i39159_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_burst", baseDmg = 125, scaleStat = "distance", scaleMult = 1.5, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Arco Grã-Sanguíneo da Muralha",
			desc = "[Passivo] +2 Distance, +3 Shielding, -2% Dano Recebido | [Ao atacar: 20% chance] Barreira de 340 HP por 4s (Recarga: 4.5s)",
			stats = { distance = 2, shielding = 3, reductionPct = 2 },
			mechanics = {
				{ kind = "barrier", id = "i39159_v16_bar", trigger = "on_attack", chance = 20, flatAmount = 340, durationMs = 4000, icdMs = 4500, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[39160] = { -- Sanguine Crossbow
		tier = 3,
		[15] = {
			power = "Besta Sanguínea Perfurante",
			desc = "[Passivo] +2 Distance, +5% Pen. Armadura, +4% Dano Holy | [Ao acertar: 18% chance] Eco após 160ms de 35% do golpe em Holy (máx. 450; 50% PvP; Recarga: 2.6s)",
			stats = { distance = 2, armorPenPct = 5, holyPct = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "i39160_v15_echo", chance = 18, pctOfHit = 0.35, maxDmg = 450, delayMs = 160, icdMs = 2600, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_SMALLHOLY }
			}
		},
		[16] = {
			power = "Besta Sanguínea de Cerco",
			desc = "[Passivo] +2 Distance, +2 Shielding, +5% Defesa Melee | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (95 + 1.4x Shielding; Recarga: 3.4s)",
			stats = { distance = 2, shielding = 2, boxDefPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i39160_v16_cnt", chance = 18, baseDmg = 95, scaleStat = "shielding", scaleMult = 1.4, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[39161] = { -- Grand Sanguine Crossbow
		tier = 3,
		[15] = {
			power = "Besta Grã-Sanguínea Radiante",
			desc = "[Passivo] +2 Distance, +6% Pen. Armadura, +5% Dano Sniper (>=4 SQMs) | [Ao acertar: 20% chance] Ricochete Holy em até 2 monstros (45% do golpe, máx. 430; Recarga: 2.6s)",
			stats = { distance = 2, armorPenPct = 6, sniperPct = 5 },
			mechanics = {
				{ kind = "ricochet", id = "i39161_v15_ric", chance = 20, pctOfHit = 0.45, maxDmg = 430, maxTargets = 2, range = 3, icdMs = 2600, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_SMALLHOLY }
			}
		},
		[16] = {
			power = "Besta Grã-Sanguínea Colossal",
			desc = "[Passivo] +2 Distance, +3 Shielding, -2% Dano Recebido | [Último Suspiro: HP <=22%] Mitiga 30% do golpe, cura 18% HP e concede Barreira 440 HP (Recarga: 60s)",
			stats = { distance = 2, shielding = 3, reductionPct = 2 },
			mechanics = {
				{ kind = "last_stand", id = "i39161_v16_ls", triggerHpPct = 22, hitMitigatePct = 30, healPct = 18, barrierAmount = 440, barrierMs = 5000, icdMs = 60000, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[39163] = { -- Sanguine Coil
		tier = 3,
		[11] = {
			power = "Espiral Sanguínea Solar",
			desc = "[Passivo] +2 ML, +5% Dano Fogo, +4% Dano vs DoT | [Alvo com Escaldar] +22% do golpe + 65 em Fogo (máx. 440; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, firePct = 5, dotAmpPct = 4 },
			mechanics = {
				{ kind = "cond_exploit", id = "i39163_v11_exp", requires = "scald", pctOfHit = 0.22, baseBonus = 65, maxDmg = 440, icdMs = 2400, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Espiral Sanguínea do Vazio",
			desc = "[Passivo] +2 ML, +5% Dano Death, -5% Dano Recebido sob Utamo Vita | [Alvo com Entropia] +22% do golpe + 65 em Death (máx. 440; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, deathPct = 5, manaShieldEffPct = 5 },
			mechanics = {
				{ kind = "cond_exploit", id = "i39163_v12_exp", requires = "entropy", pctOfHit = 0.22, baseBonus = 65, maxDmg = 440, icdMs = 2400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Espiral Sanguínea Voltaica",
			desc = "[Passivo] +2 ML, +5% Dano Energia, +4% Dano Mana >=70% | [Ao acertar: 18% chance] Descarga Energy em até 2 monstros (32% do golpe, máx. 420; Recarga: 2.6s)",
			stats = { ml = 2, energyPct = 5, highManaDmgPct = 4 },
			mechanics = {
				{ kind = "cleave_splash", id = "i39163_v19_clv", chance = 18, pct = 0.32, maxDmg = 420, maxTargets = 2, radius = 2, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT }
			}
		}
	},
	[39164] = { -- Grand Sanguine Coil
		tier = 3,
		[11] = {
			power = "Espiral Grã-Sanguínea Supernova",
			desc = "[Passivo] +2 ML, +6% Dano Fogo, +5% Dano vs DoT | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Fire 3x3 (125 + 1.5x ML; 75% em 3 adj.; 50% PvP; Recarga: 5s)",
			stats = { ml = 2, firePct = 6, dotAmpPct = 5 },
			mechanics = {
				{ kind = "charge", id = "i39164_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_burst", baseDmg = 125, scaleStat = "ml", scaleMult = 1.5, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Espiral Grã-Sanguínea Eclipse",
			desc = "[Passivo] +2 ML, +6% Dano Death, +2% Sifão de Mana | [Ao atacar com Mana <=85%] Restaura +90 Mana fora de PZ (Recarga: 2.5s)",
			stats = { ml = 2, deathPct = 6, siphonManaPct = 2 },
			mechanics = {
				{ kind = "mana_refund", id = "i39164_v12_mp", trigger = "attack", maxManaBelowPct = 85, refundMana = 90, icdMs = 2500, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Espiral Grã-Sanguínea Maelstrom",
			desc = "[Passivo] +2 ML, +6% Dano Energia, +5% Dano Mana >=70% | [Ao acertar: 20% chance] Eco após 160ms de 36% do golpe em Energia (máx. 460; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 2, energyPct = 6, highManaDmgPct = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "i39164_v19_echo", chance = 20, pctOfHit = 0.36, maxDmg = 460, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT }
			}
		}
	},
	[39166] = { -- Sanguine Rod
		tier = 3,
		[13] = {
			power = "Cajado Sanguíneo Silvestre",
			desc = "[Passivo] +2 ML, +5% Dano Terra, +5% Cura Recebida/Lançada | [Alvo com Esporos] +22% do golpe + 65 em Terra (máx. 440; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, earthPct = 5, healAmpPct = 5 },
			mechanics = {
				{ kind = "cond_exploit", id = "i39166_v13_exp", requires = "spores", pctOfHit = 0.22, baseBonus = 65, maxDmg = 440, icdMs = 2400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_GREEN_RINGS }
			}
		},
		[14] = {
			power = "Cajado Sanguíneo Glacial",
			desc = "[Passivo] +2 ML, +5% Dano Gelo, +5% Dano vs Slow | [Alvo Cristalizado] +22% do golpe + 65 em Gelo (máx. 440; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, icePct = 5, ccAmpPct = 5 },
			mechanics = {
				{ kind = "cond_exploit", id = "i39166_v14_exp", requires = "crystal", pctOfHit = 0.22, baseBonus = 65, maxDmg = 440, icdMs = 2400, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK }
			}
		}
	},
	[39167] = { -- Grand Sanguine Rod
		tier = 3,
		[13] = {
			power = "Cajado Grã-Sanguíneo de Gaia",
			desc = "[Passivo] +2 ML, +5% Dano Terra, +6% Cura Recebida/Lançada | [Ao curar] +1 carga (máx. 3, 6.5s); na 3ª pulso aliado 3x3 (135 + 1.5x ML; 70% solo; Recarga: 5s)",
			stats = { ml = 2, earthPct = 5, healAmpPct = 6 },
			mechanics = {
				{ kind = "charge", id = "i39167_v13_chg", trigger = "heal", maxStacks = 3, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "heal_pulse", baseDmg = 135, scaleStat = "ml", scaleMult = 1.5, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Cajado Grã-Sanguíneo Boreal",
			desc = "[Passivo] +2 ML, +6% Dano Gelo, +5% Dano vs Slow | [Ao acertar: 20% chance] Eco após 160ms de 36% do golpe em Gelo (máx. 460; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 2, icePct = 6, ccAmpPct = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "i39167_v14_echo", chance = 20, pctOfHit = 0.36, maxDmg = 460, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK }
			}
		}
	},
	-- === EXPANSÃO: MONGE & NOVOS SETS (TIER 1, TIER 2 & TIER 3) ===
	[40050] = { -- amber bludgeon (Lv 330)
		tier = 2,
		[17] = {
			power = "amber bludgeon Carmesim",
			desc = "[Passivo] +2 Club, +4% Dano Death, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { club = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40050_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "amber bludgeon Templária",
			desc = "[Passivo] +2 Club, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { club = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40050_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40051] = { -- amber cudgel (Lv 330)
		tier = 2,
		[17] = {
			power = "amber cudgel Carmesim",
			desc = "[Passivo] +2 Club, +4% Dano Death, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { club = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40051_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "amber cudgel Templária",
			desc = "[Passivo] +2 Club, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { club = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40051_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40052] = { -- crypt breaker (Lv 450)
		tier = 3,
		[17] = {
			power = "crypt breaker Carmesim",
			desc = "[Passivo] +2 Club, +4% Dano Death, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { club = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40052_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "crypt breaker Templária",
			desc = "[Passivo] +2 Club, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { club = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40052_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40053] = { -- draining inferniarch flail (Lv 300)
		tier = 2,
		[17] = {
			power = "draining inferniarch flail Carmesim",
			desc = "[Passivo] +2 Club, +4% Dano Death, +2% Mana Leech | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { club = 2, deathPct = 4, manaLeech = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40053_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "draining inferniarch flail Templária",
			desc = "[Passivo] +2 Club, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { club = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40053_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40054] = { -- draining inferniarch warhammer (Lv 300)
		tier = 2,
		[17] = {
			power = "draining inferniarch warhammer Carmesim",
			desc = "[Passivo] +2 Club, +4% Dano Death, +2% Mana Leech | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { club = 2, deathPct = 4, manaLeech = 2 },
			mechanics = {
				{ kind = "charge", id = "i40054_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "draining inferniarch warhammer Templária",
			desc = "[Passivo] +2 Club, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { club = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40054_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40060] = { -- inferniarch flail (Lv 300)
		tier = 2,
		[17] = {
			power = "inferniarch flail Carmesim",
			desc = "[Passivo] +2 Club, +4% Dano Death, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { club = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40060_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "inferniarch flail Templária",
			desc = "[Passivo] +2 Club, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { club = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40060_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40061] = { -- inferniarch warhammer (Lv 300)
		tier = 2,
		[17] = {
			power = "inferniarch warhammer Carmesim",
			desc = "[Passivo] +2 Club, +4% Dano Death, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { club = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40061_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "inferniarch warhammer Templária",
			desc = "[Passivo] +2 Club, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { club = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40061_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40062] = { -- jungle flail (Lv 150)
		[17] = {
			power = "jungle flail Carmesim",
			desc = "[Passivo] +1 Club, +3% Dano Death, +2% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (75 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { club = 1, deathPct = 3, critChance = 2 },
			mechanics = {
				{ kind = "charge", id = "i40062_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 75, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "jungle flail Templária",
			desc = "[Passivo] +1 Club, -1% Dano Recebido, +2% Reflexão | [Ao atacar: 18% chance] Barreira de 200 HP por 4s (Recarga: 4.8s)",
			stats = { club = 1, reductionPct = 1, reflectPct = 2 },
			mechanics = {
				{ kind = "barrier", id = "i40062_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 200, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40063] = { -- mortal mace (Lv 220)
		[17] = {
			power = "mortal mace Carmesim",
			desc = "[Passivo] +2 Club, +4% Dano Death, +2% Chance Crítica | [Ao acertar: 18% chance] Eco Death de 28% (máx. 340; 50% PvP; Recarga: 2.6s)",
			stats = { club = 2, deathPct = 4, critChance = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40063_v17_echo", chance = 18, pctOfHit = 0.28, maxDmg = 340, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "mortal mace Templária",
			desc = "[Passivo] +2 Club, -2% Dano Recebido, +2% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (75 + 1.25x Shielding) + 75 HP (Recarga: 3.4s)",
			stats = { club = 2, reductionPct = 2, reflectPct = 2 },
			mechanics = {
				{ kind = "shield_counter", id = "i40063_v18_cnt", chance = 18, baseDmg = 75, scaleStat = "shielding", scaleMult = 1.25, healSelf = 75, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40064] = { -- rending inferniarch flail (Lv 300)
		tier = 2,
		[17] = {
			power = "rending inferniarch flail Carmesim",
			desc = "[Passivo] +2 Club, +4% Dano Death, +5% Dano Crítico | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { club = 2, deathPct = 4, critDamage = 5 },
			mechanics = {
				{ kind = "charge", id = "i40064_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "rending inferniarch flail Templária",
			desc = "[Passivo] +2 Club, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { club = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40064_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40065] = { -- rending inferniarch warhammer (Lv 300)
		tier = 2,
		[17] = {
			power = "rending inferniarch warhammer Carmesim",
			desc = "[Passivo] +2 Club, +4% Dano Death, +5% Dano Crítico | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { club = 2, deathPct = 4, critDamage = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "i40065_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "rending inferniarch warhammer Templária",
			desc = "[Passivo] +2 Club, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { club = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40065_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40067] = { -- siphoning inferniarch flail (Lv 300)
		tier = 2,
		[17] = {
			power = "siphoning inferniarch flail Carmesim",
			desc = "[Passivo] +2 Club, +4% Dano Death, +2% Life Leech | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { club = 2, deathPct = 4, lifeLeech = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40067_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "siphoning inferniarch flail Templária",
			desc = "[Passivo] +2 Club, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { club = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40067_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40068] = { -- siphoning inferniarch warhammer (Lv 300)
		tier = 2,
		[17] = {
			power = "siphoning inferniarch warhammer Carmesim",
			desc = "[Passivo] +2 Club, +4% Dano Death, +2% Life Leech | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { club = 2, deathPct = 4, lifeLeech = 2 },
			mechanics = {
				{ kind = "charge", id = "i40068_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "siphoning inferniarch warhammer Templária",
			desc = "[Passivo] +2 Club, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { club = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40068_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40069] = { -- stomper (Lv 100)
		[17] = {
			power = "stomper Carmesim",
			desc = "[Passivo] +1 Club, +3% Dano Death, +2% Chance Crítica | [Ao acertar: 18% chance] Eco Death de 28% (máx. 290; 50% PvP; Recarga: 2.6s)",
			stats = { club = 1, deathPct = 3, critChance = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40069_v17_echo", chance = 18, pctOfHit = 0.28, maxDmg = 290, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "stomper Templária",
			desc = "[Passivo] +1 Club, -1% Dano Recebido, +2% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (55 + 1.25x Shielding) + 75 HP (Recarga: 3.4s)",
			stats = { club = 1, reductionPct = 1, reflectPct = 2 },
			mechanics = {
				{ kind = "shield_counter", id = "i40069_v18_cnt", chance = 18, baseDmg = 55, scaleStat = "shielding", scaleMult = 1.25, healSelf = 75, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40070] = { -- Amber Bow (Lv 330)
		tier = 2,
		[15] = {
			power = "Amber Bow Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Holy 3x3 (120 + 1.4x Distance; 50% PvP; Recarga: 4.5s)",
			stats = { distance = 2, holyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40070_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "distance", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Amber Bow do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { distance = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40070_v16_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40071] = { -- Amber Crossbow (Lv 330)
		tier = 2,
		[15] = {
			power = "Amber Crossbow Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Holy de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { distance = 2, holyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40071_v15_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Amber Crossbow do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Físico (100 + 1.25x Distance) + 120 HP (Recarga: 3.4s)",
			stats = { distance = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40071_v16_cnt", chance = 18, baseDmg = 100, scaleStat = "distance", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[40072] = { -- Bow of Cataclysm (Lv 250)
		[15] = {
			power = "Bow of Cataclysm Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +2% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Holy 3x3 (95 + 1.4x Distance; 50% PvP; Recarga: 4.5s)",
			stats = { distance = 2, holyPct = 4, critChance = 2 },
			mechanics = {
				{ kind = "charge", id = "i40072_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 95, scaleStat = "distance", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Bow of Cataclysm do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +2% Reflexão | [Ao atacar: 18% chance] Barreira de 200 HP por 4s (Recarga: 4.8s)",
			stats = { distance = 2, reductionPct = 2, reflectPct = 2 },
			mechanics = {
				{ kind = "barrier", id = "i40072_v16_bar", trigger = "on_attack", chance = 18, flatAmount = 200, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40074] = { -- Crypt Spine (Lv 450)
		tier = 3,
		[15] = {
			power = "Crypt Spine Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Holy 3x3 (120 + 1.4x Distance; 50% PvP; Recarga: 4.5s)",
			stats = { distance = 2, holyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40074_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "distance", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Crypt Spine do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { distance = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40074_v16_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40075] = { -- Draining Inferniarch Arbalest (Lv 300)
		tier = 2,
		[15] = {
			power = "Draining Inferniarch Arbalest Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +2% Mana Leech | [Ao acertar: 18% chance] Eco Holy de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { distance = 2, holyPct = 4, manaLeech = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40075_v15_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Draining Inferniarch Arbalest do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Físico (100 + 1.25x Distance) + 120 HP (Recarga: 3.4s)",
			stats = { distance = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40075_v16_cnt", chance = 18, baseDmg = 100, scaleStat = "distance", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[40076] = { -- Draining Inferniarch Bow (Lv 300)
		tier = 2,
		[15] = {
			power = "Draining Inferniarch Bow Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +2% Mana Leech | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Holy 3x3 (120 + 1.4x Distance; 50% PvP; Recarga: 4.5s)",
			stats = { distance = 2, holyPct = 4, manaLeech = 2 },
			mechanics = {
				{ kind = "charge", id = "i40076_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "distance", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Draining Inferniarch Bow do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { distance = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40076_v16_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40077] = { -- Inferniarch Arbalest (Lv 300)
		tier = 2,
		[15] = {
			power = "Inferniarch Arbalest Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Holy de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { distance = 2, holyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40077_v15_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Inferniarch Arbalest do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Físico (100 + 1.25x Distance) + 120 HP (Recarga: 3.4s)",
			stats = { distance = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40077_v16_cnt", chance = 18, baseDmg = 100, scaleStat = "distance", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[40078] = { -- Inferniarch Bow (Lv 300)
		tier = 2,
		[15] = {
			power = "Inferniarch Bow Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Holy 3x3 (120 + 1.4x Distance; 50% PvP; Recarga: 4.5s)",
			stats = { distance = 2, holyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40078_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "distance", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Inferniarch Bow do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { distance = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40078_v16_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40079] = { -- Jungle Bow (Lv 150)
		[15] = {
			power = "Jungle Bow Seráfica",
			desc = "[Passivo] +1 Distance, +3% Dano Holy, +2% Chance Crítica | [Ao acertar: 18% chance] Eco Holy de 28% (máx. 290; 50% PvP; Recarga: 2.6s)",
			stats = { distance = 1, holyPct = 3, critChance = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40079_v15_echo", chance = 18, pctOfHit = 0.28, maxDmg = 290, delayMs = 160, icdMs = 2600, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Jungle Bow do Bastião",
			desc = "[Passivo] +1 Distance, -1% Dano Recebido, +2% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Físico (55 + 1.25x Distance) + 75 HP (Recarga: 3.4s)",
			stats = { distance = 1, reductionPct = 1, reflectPct = 2 },
			mechanics = {
				{ kind = "shield_counter", id = "i40079_v16_cnt", chance = 18, baseDmg = 55, scaleStat = "distance", scaleMult = 1.25, healSelf = 75, icdMs = 3400, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[40081] = { -- Moonsilver Bow (Lv 1000)
		tier = 3,
		[15] = {
			power = "Moonsilver Bow Seráfica",
			desc = "[Passivo] +3 Distance, +5% Dano Holy, +4% Chance Crítica | [Ao acertar: 18% chance] Eco Holy de 34% (máx. 490; 50% PvP; Recarga: 2.6s)",
			stats = { distance = 3, holyPct = 5, critChance = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "i40081_v15_echo", chance = 18, pctOfHit = 0.34, maxDmg = 490, delayMs = 160, icdMs = 2600, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Moonsilver Bow do Bastião",
			desc = "[Passivo] +3 Distance, -3% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Físico (135 + 1.25x Distance) + 120 HP (Recarga: 3.4s)",
			stats = { distance = 3, reductionPct = 3, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40081_v16_cnt", chance = 18, baseDmg = 135, scaleStat = "distance", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[40082] = { -- Moonsilver Crossbow (Lv 1000)
		tier = 3,
		[15] = {
			power = "Moonsilver Crossbow Seráfica",
			desc = "[Passivo] +3 Distance, +5% Dano Holy, +4% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Holy 3x3 (155 + 1.4x Distance; 50% PvP; Recarga: 4.5s)",
			stats = { distance = 3, holyPct = 5, critChance = 4 },
			mechanics = {
				{ kind = "charge", id = "i40082_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 155, scaleStat = "distance", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Moonsilver Crossbow do Bastião",
			desc = "[Passivo] +3 Distance, -3% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { distance = 3, reductionPct = 3, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40082_v16_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40084] = { -- Rending Inferniarch Arbalest (Lv 300)
		tier = 2,
		[15] = {
			power = "Rending Inferniarch Arbalest Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +5% Dano Crítico | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Holy 3x3 (120 + 1.4x Distance; 50% PvP; Recarga: 4.5s)",
			stats = { distance = 2, holyPct = 4, critDamage = 5 },
			mechanics = {
				{ kind = "charge", id = "i40084_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "distance", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Rending Inferniarch Arbalest do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { distance = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40084_v16_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40085] = { -- Rending Inferniarch Bow (Lv 300)
		tier = 2,
		[15] = {
			power = "Rending Inferniarch Bow Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +5% Dano Crítico | [Ao acertar: 18% chance] Eco Holy de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { distance = 2, holyPct = 4, critDamage = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "i40085_v15_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Rending Inferniarch Bow do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Físico (100 + 1.25x Distance) + 120 HP (Recarga: 3.4s)",
			stats = { distance = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40085_v16_cnt", chance = 18, baseDmg = 100, scaleStat = "distance", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[40086] = { -- Siphoning Inferniarch Arbalest (Lv 300)
		tier = 2,
		[15] = {
			power = "Siphoning Inferniarch Arbalest Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +2% Life Leech | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Holy 3x3 (120 + 1.4x Distance; 50% PvP; Recarga: 4.5s)",
			stats = { distance = 2, holyPct = 4, lifeLeech = 2 },
			mechanics = {
				{ kind = "charge", id = "i40086_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "distance", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Siphoning Inferniarch Arbalest do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { distance = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40086_v16_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40087] = { -- Siphoning Inferniarch Bow (Lv 300)
		tier = 2,
		[15] = {
			power = "Siphoning Inferniarch Bow Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +2% Life Leech | [Ao acertar: 18% chance] Eco Holy de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { distance = 2, holyPct = 4, lifeLeech = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40087_v15_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Siphoning Inferniarch Bow do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Físico (100 + 1.25x Distance) + 120 HP (Recarga: 3.4s)",
			stats = { distance = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40087_v16_cnt", chance = 18, baseDmg = 100, scaleStat = "distance", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[40089] = { -- Stellar Moonsilver Bow (Lv 1000)
		tier = 3,
		[15] = {
			power = "Stellar Moonsilver Bow Seráfica",
			desc = "[Passivo] +3 Distance, +5% Dano Holy, +6% Dano Crítico | [Ao acertar: 18% chance] Eco Holy de 34% (máx. 490; 50% PvP; Recarga: 2.6s)",
			stats = { distance = 3, holyPct = 5, critDamage = 6 },
			mechanics = {
				{ kind = "echo_strike", id = "i40089_v15_echo", chance = 18, pctOfHit = 0.34, maxDmg = 490, delayMs = 160, icdMs = 2600, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Stellar Moonsilver Bow do Bastião",
			desc = "[Passivo] +3 Distance, -3% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Físico (135 + 1.25x Distance) + 120 HP (Recarga: 3.4s)",
			stats = { distance = 3, reductionPct = 3, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40089_v16_cnt", chance = 18, baseDmg = 135, scaleStat = "distance", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[40090] = { -- Stellar Moonsilver Crossbow (Lv 1000)
		tier = 3,
		[15] = {
			power = "Stellar Moonsilver Crossbow Seráfica",
			desc = "[Passivo] +3 Distance, +5% Dano Holy, +6% Dano Crítico | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Holy 3x3 (155 + 1.4x Distance; 50% PvP; Recarga: 4.5s)",
			stats = { distance = 3, holyPct = 5, critDamage = 6 },
			mechanics = {
				{ kind = "charge", id = "i40090_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 155, scaleStat = "distance", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Stellar Moonsilver Crossbow do Bastião",
			desc = "[Passivo] +3 Distance, -3% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { distance = 3, reductionPct = 3, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40090_v16_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40093] = { -- Amber Sabre (Lv 330)
		tier = 2,
		[17] = {
			power = "Amber Sabre Carmesim",
			desc = "[Passivo] +2 Sword, +4% Dano Death, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { sword = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40093_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Amber Sabre Templária",
			desc = "[Passivo] +2 Sword, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { sword = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40093_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40094] = { -- Amber Slayer (Lv 330)
		tier = 2,
		[17] = {
			power = "Amber Slayer Carmesim",
			desc = "[Passivo] +2 Sword, +4% Dano Death, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { sword = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40094_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Amber Slayer Templária",
			desc = "[Passivo] +2 Sword, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { sword = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40094_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40096] = { -- Crypt Slicer (Lv 450)
		tier = 3,
		[17] = {
			power = "Crypt Slicer Carmesim",
			desc = "[Passivo] +2 Sword, +4% Dano Death, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { sword = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40096_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Crypt Slicer Templária",
			desc = "[Passivo] +2 Sword, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { sword = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40096_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40097] = { -- Draining Inferniarch Blade (Lv 300)
		tier = 2,
		[17] = {
			power = "Draining Inferniarch Blade Carmesim",
			desc = "[Passivo] +2 Sword, +4% Dano Death, +2% Mana Leech | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { sword = 2, deathPct = 4, manaLeech = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40097_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Draining Inferniarch Blade Templária",
			desc = "[Passivo] +2 Sword, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { sword = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40097_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40098] = { -- Draining Inferniarch Slayer (Lv 300)
		tier = 2,
		[17] = {
			power = "Draining Inferniarch Slayer Carmesim",
			desc = "[Passivo] +2 Sword, +4% Dano Death, +2% Mana Leech | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { sword = 2, deathPct = 4, manaLeech = 2 },
			mechanics = {
				{ kind = "charge", id = "i40098_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Draining Inferniarch Slayer Templária",
			desc = "[Passivo] +2 Sword, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { sword = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40098_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40101] = { -- Inferniarch Blade (Lv 300)
		tier = 2,
		[17] = {
			power = "Inferniarch Blade Carmesim",
			desc = "[Passivo] +2 Sword, +4% Dano Death, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { sword = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40101_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Inferniarch Blade Templária",
			desc = "[Passivo] +2 Sword, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { sword = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40101_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40102] = { -- Inferniarch Slayer (Lv 300)
		tier = 2,
		[17] = {
			power = "Inferniarch Slayer Carmesim",
			desc = "[Passivo] +2 Sword, +4% Dano Death, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { sword = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40102_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Inferniarch Slayer Templária",
			desc = "[Passivo] +2 Sword, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { sword = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40102_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40105] = { -- Moonsilver Claymore (Lv 1000)
		tier = 3,
		[17] = {
			power = "Moonsilver Claymore Carmesim",
			desc = "[Passivo] +3 Sword, +5% Dano Death, +4% Chance Crítica | [Ao acertar: 18% chance] Eco Death de 34% (máx. 490; 50% PvP; Recarga: 2.6s)",
			stats = { sword = 3, deathPct = 5, critChance = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "i40105_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 490, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Moonsilver Claymore Templária",
			desc = "[Passivo] +3 Sword, -3% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (135 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { sword = 3, reductionPct = 3, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40105_v18_cnt", chance = 18, baseDmg = 135, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40106] = { -- Moonsilver Epee (Lv 1000)
		tier = 3,
		[17] = {
			power = "Moonsilver Epee Carmesim",
			desc = "[Passivo] +3 Sword, +5% Dano Death, +4% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (155 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { sword = 3, deathPct = 5, critChance = 4 },
			mechanics = {
				{ kind = "charge", id = "i40106_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 155, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Moonsilver Epee Templária",
			desc = "[Passivo] +3 Sword, -3% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { sword = 3, reductionPct = 3, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40106_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40107] = { -- Rending Inferniarch Blade (Lv 300)
		tier = 2,
		[17] = {
			power = "Rending Inferniarch Blade Carmesim",
			desc = "[Passivo] +2 Sword, +4% Dano Death, +5% Dano Crítico | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { sword = 2, deathPct = 4, critDamage = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "i40107_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Rending Inferniarch Blade Templária",
			desc = "[Passivo] +2 Sword, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { sword = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40107_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40108] = { -- Rending Inferniarch Slayer (Lv 300)
		tier = 2,
		[17] = {
			power = "Rending Inferniarch Slayer Carmesim",
			desc = "[Passivo] +2 Sword, +4% Dano Death, +5% Dano Crítico | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { sword = 2, deathPct = 4, critDamage = 5 },
			mechanics = {
				{ kind = "charge", id = "i40108_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Rending Inferniarch Slayer Templária",
			desc = "[Passivo] +2 Sword, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { sword = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40108_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40110] = { -- Siphoning Inferniarch Blade (Lv 300)
		tier = 2,
		[17] = {
			power = "Siphoning Inferniarch Blade Carmesim",
			desc = "[Passivo] +2 Sword, +4% Dano Death, +2% Life Leech | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { sword = 2, deathPct = 4, lifeLeech = 2 },
			mechanics = {
				{ kind = "charge", id = "i40110_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Siphoning Inferniarch Blade Templária",
			desc = "[Passivo] +2 Sword, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { sword = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40110_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40111] = { -- Siphoning Inferniarch Slayer (Lv 300)
		tier = 2,
		[17] = {
			power = "Siphoning Inferniarch Slayer Carmesim",
			desc = "[Passivo] +2 Sword, +4% Dano Death, +2% Life Leech | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { sword = 2, deathPct = 4, lifeLeech = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40111_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Siphoning Inferniarch Slayer Templária",
			desc = "[Passivo] +2 Sword, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { sword = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40111_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40112] = { -- Stellar Moonsilver Claymore (Lv 1000)
		tier = 3,
		[17] = {
			power = "Stellar Moonsilver Claymore Carmesim",
			desc = "[Passivo] +3 Sword, +5% Dano Death, +6% Dano Crítico | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (155 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { sword = 3, deathPct = 5, critDamage = 6 },
			mechanics = {
				{ kind = "charge", id = "i40112_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 155, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Stellar Moonsilver Claymore Templária",
			desc = "[Passivo] +3 Sword, -3% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { sword = 3, reductionPct = 3, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40112_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40113] = { -- Stellar Moonsilver Epee (Lv 1000)
		tier = 3,
		[17] = {
			power = "Stellar Moonsilver Epee Carmesim",
			desc = "[Passivo] +3 Sword, +5% Dano Death, +6% Dano Crítico | [Ao acertar: 18% chance] Eco Death de 34% (máx. 490; 50% PvP; Recarga: 2.6s)",
			stats = { sword = 3, deathPct = 5, critDamage = 6 },
			mechanics = {
				{ kind = "echo_strike", id = "i40113_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 490, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Stellar Moonsilver Epee Templária",
			desc = "[Passivo] +3 Sword, -3% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (135 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { sword = 3, reductionPct = 3, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40113_v18_cnt", chance = 18, baseDmg = 135, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40114] = { -- Tagralt Blade (Lv 250)
		[17] = {
			power = "Tagralt Blade Carmesim",
			desc = "[Passivo] +2 Sword, +4% Dano Death, +2% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (95 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { sword = 2, deathPct = 4, critChance = 2 },
			mechanics = {
				{ kind = "charge", id = "i40114_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 95, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Tagralt Blade Templária",
			desc = "[Passivo] +2 Sword, -2% Dano Recebido, +2% Reflexão | [Ao atacar: 18% chance] Barreira de 200 HP por 4s (Recarga: 4.8s)",
			stats = { sword = 2, reductionPct = 2, reflectPct = 2 },
			mechanics = {
				{ kind = "barrier", id = "i40114_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 200, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40115] = { -- Amber Axe (Lv 330)
		tier = 2,
		[17] = {
			power = "Amber Axe Carmesim",
			desc = "[Passivo] +2 Axe, +4% Dano Death, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { axe = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40115_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Amber Axe Templária",
			desc = "[Passivo] +2 Axe, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { axe = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40115_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40116] = { -- Amber Greataxe (Lv 330)
		tier = 2,
		[17] = {
			power = "Amber Greataxe Carmesim",
			desc = "[Passivo] +2 Axe, +4% Dano Death, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { axe = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40116_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Amber Greataxe Templária",
			desc = "[Passivo] +2 Axe, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { axe = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40116_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40117] = { -- Crypt Splitter (Lv 450)
		tier = 3,
		[17] = {
			power = "Crypt Splitter Carmesim",
			desc = "[Passivo] +2 Axe, +4% Dano Death, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { axe = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40117_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Crypt Splitter Templária",
			desc = "[Passivo] +2 Axe, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { axe = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40117_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40118] = { -- Draining Inferniarch Battleaxe (Lv 300)
		tier = 2,
		[17] = {
			power = "Draining Inferniarch Battleaxe Carmesim",
			desc = "[Passivo] +2 Axe, +4% Dano Death, +2% Mana Leech | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { axe = 2, deathPct = 4, manaLeech = 2 },
			mechanics = {
				{ kind = "charge", id = "i40118_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Draining Inferniarch Battleaxe Templária",
			desc = "[Passivo] +2 Axe, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { axe = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40118_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40119] = { -- Draining Inferniarch Greataxe (Lv 300)
		tier = 2,
		[17] = {
			power = "Draining Inferniarch Greataxe Carmesim",
			desc = "[Passivo] +2 Axe, +4% Dano Death, +2% Mana Leech | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { axe = 2, deathPct = 4, manaLeech = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40119_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Draining Inferniarch Greataxe Templária",
			desc = "[Passivo] +2 Axe, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { axe = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40119_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40121] = { -- Inferniarch Battleaxe (Lv 300)
		tier = 2,
		[17] = {
			power = "Inferniarch Battleaxe Carmesim",
			desc = "[Passivo] +2 Axe, +4% Dano Death, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { axe = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40121_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Inferniarch Battleaxe Templária",
			desc = "[Passivo] +2 Axe, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { axe = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40121_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40122] = { -- Inferniarch Greataxe (Lv 300)
		tier = 2,
		[17] = {
			power = "Inferniarch Greataxe Carmesim",
			desc = "[Passivo] +2 Axe, +4% Dano Death, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { axe = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40122_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Inferniarch Greataxe Templária",
			desc = "[Passivo] +2 Axe, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { axe = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40122_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40123] = { -- Moonsilver Axe (Lv 1000)
		tier = 3,
		[17] = {
			power = "Moonsilver Axe Carmesim",
			desc = "[Passivo] +3 Axe, +5% Dano Death, +4% Chance Crítica | [Ao acertar: 18% chance] Eco Death de 34% (máx. 490; 50% PvP; Recarga: 2.6s)",
			stats = { axe = 3, deathPct = 5, critChance = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "i40123_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 490, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Moonsilver Axe Templária",
			desc = "[Passivo] +3 Axe, -3% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (135 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { axe = 3, reductionPct = 3, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40123_v18_cnt", chance = 18, baseDmg = 135, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40124] = { -- Moonsilver Chopper (Lv 1000)
		tier = 3,
		[17] = {
			power = "Moonsilver Chopper Carmesim",
			desc = "[Passivo] +3 Axe, +5% Dano Death, +4% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (155 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { axe = 3, deathPct = 5, critChance = 4 },
			mechanics = {
				{ kind = "charge", id = "i40124_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 155, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Moonsilver Chopper Templária",
			desc = "[Passivo] +3 Axe, -3% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { axe = 3, reductionPct = 3, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40124_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40125] = { -- Phantasmal Axe (Lv 180)
		[17] = {
			power = "Phantasmal Axe Carmesim",
			desc = "[Passivo] +1 Axe, +3% Dano Death, +2% Chance Crítica | [Ao acertar: 18% chance] Eco Death de 28% (máx. 290; 50% PvP; Recarga: 2.6s)",
			stats = { axe = 1, deathPct = 3, critChance = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40125_v17_echo", chance = 18, pctOfHit = 0.28, maxDmg = 290, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Phantasmal Axe Templária",
			desc = "[Passivo] +1 Axe, -1% Dano Recebido, +2% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (55 + 1.25x Shielding) + 75 HP (Recarga: 3.4s)",
			stats = { axe = 1, reductionPct = 1, reflectPct = 2 },
			mechanics = {
				{ kind = "shield_counter", id = "i40125_v18_cnt", chance = 18, baseDmg = 55, scaleStat = "shielding", scaleMult = 1.25, healSelf = 75, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40126] = { -- Rending Inferniarch Battleaxe (Lv 300)
		tier = 2,
		[17] = {
			power = "Rending Inferniarch Battleaxe Carmesim",
			desc = "[Passivo] +2 Axe, +4% Dano Death, +5% Dano Crítico | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { axe = 2, deathPct = 4, critDamage = 5 },
			mechanics = {
				{ kind = "charge", id = "i40126_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Rending Inferniarch Battleaxe Templária",
			desc = "[Passivo] +2 Axe, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { axe = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40126_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40127] = { -- Rending Inferniarch Greataxe (Lv 300)
		tier = 2,
		[17] = {
			power = "Rending Inferniarch Greataxe Carmesim",
			desc = "[Passivo] +2 Axe, +4% Dano Death, +5% Dano Crítico | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { axe = 2, deathPct = 4, critDamage = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "i40127_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Rending Inferniarch Greataxe Templária",
			desc = "[Passivo] +2 Axe, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { axe = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40127_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40128] = { -- Siphoning Inferniarch Battleaxe (Lv 300)
		tier = 2,
		[17] = {
			power = "Siphoning Inferniarch Battleaxe Carmesim",
			desc = "[Passivo] +2 Axe, +4% Dano Death, +2% Life Leech | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { axe = 2, deathPct = 4, lifeLeech = 2 },
			mechanics = {
				{ kind = "charge", id = "i40128_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Siphoning Inferniarch Battleaxe Templária",
			desc = "[Passivo] +2 Axe, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { axe = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40128_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40129] = { -- Siphoning Inferniarch Greataxe (Lv 300)
		tier = 2,
		[17] = {
			power = "Siphoning Inferniarch Greataxe Carmesim",
			desc = "[Passivo] +2 Axe, +4% Dano Death, +2% Life Leech | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { axe = 2, deathPct = 4, lifeLeech = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40129_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Siphoning Inferniarch Greataxe Templária",
			desc = "[Passivo] +2 Axe, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { axe = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40129_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40130] = { -- Stellar Moonsilver Axe (Lv 1000)
		tier = 3,
		[17] = {
			power = "Stellar Moonsilver Axe Carmesim",
			desc = "[Passivo] +3 Axe, +5% Dano Death, +6% Dano Crítico | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (155 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { axe = 3, deathPct = 5, critDamage = 6 },
			mechanics = {
				{ kind = "charge", id = "i40130_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 155, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Stellar Moonsilver Axe Templária",
			desc = "[Passivo] +3 Axe, -3% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { axe = 3, reductionPct = 3, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40130_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40131] = { -- Stellar Moonsilver Chopper (Lv 1000)
		tier = 3,
		[17] = {
			power = "Stellar Moonsilver Chopper Carmesim",
			desc = "[Passivo] +3 Axe, +5% Dano Death, +6% Dano Crítico | [Ao acertar: 18% chance] Eco Death de 34% (máx. 490; 50% PvP; Recarga: 2.6s)",
			stats = { axe = 3, deathPct = 5, critDamage = 6 },
			mechanics = {
				{ kind = "echo_strike", id = "i40131_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 490, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Stellar Moonsilver Chopper Templária",
			desc = "[Passivo] +3 Axe, -3% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (135 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { axe = 3, reductionPct = 3, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40131_v18_cnt", chance = 18, baseDmg = 135, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40132] = { -- Throwing Axe (Lv 150)
		[17] = {
			power = "Throwing Axe Carmesim",
			desc = "[Passivo] +1 Axe, +3% Dano Death, +2% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (75 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { axe = 1, deathPct = 3, critChance = 2 },
			mechanics = {
				{ kind = "charge", id = "i40132_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 75, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Throwing Axe Templária",
			desc = "[Passivo] +1 Axe, -1% Dano Recebido, +2% Reflexão | [Ao atacar: 18% chance] Barreira de 200 HP por 4s (Recarga: 4.8s)",
			stats = { axe = 1, reductionPct = 1, reflectPct = 2 },
			mechanics = {
				{ kind = "barrier", id = "i40132_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 200, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40133] = { -- Amber Rod (Lv 330)
		tier = 2,
		[13] = {
			power = "Amber Rod Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40133_v13_cnt", chance = 18, baseDmg = 100, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_SMALLPLANTS }
			}
		},
		[14] = {
			power = "Amber Rod Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Gelo 3x3 (120 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 2, icePct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40133_v14_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEAREA }
			}
		}
	},
	[40134] = { -- Crypt Jaw (Lv 450)
		tier = 3,
		[13] = {
			power = "Crypt Jaw Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40134_v13_cnt", chance = 18, baseDmg = 100, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_SMALLPLANTS }
			}
		},
		[14] = {
			power = "Crypt Jaw Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Gelo de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 2, icePct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40134_v14_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEAREA }
			}
		}
	},
	[40135] = { -- Draining Inferniarch Rod (Lv 300)
		tier = 2,
		[13] = {
			power = "Draining Inferniarch Rod Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40135_v13_cnt", chance = 18, baseDmg = 100, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_SMALLPLANTS }
			}
		},
		[14] = {
			power = "Draining Inferniarch Rod Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +2% Mana Leech | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Gelo 3x3 (120 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 2, icePct = 4, manaLeech = 2 },
			mechanics = {
				{ kind = "charge", id = "i40135_v14_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEAREA }
			}
		}
	},
	[40136] = { -- Inferniarch Rod (Lv 300)
		tier = 2,
		[13] = {
			power = "Inferniarch Rod Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40136_v13_cnt", chance = 18, baseDmg = 100, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_SMALLPLANTS }
			}
		},
		[14] = {
			power = "Inferniarch Rod Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Gelo de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 2, icePct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40136_v14_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEAREA }
			}
		}
	},
	[40137] = { -- Jungle Rod (Lv 150)
		[13] = {
			power = "Jungle Rod Silvestre",
			desc = "[Passivo] +1 ML, +5% Eficácia Cura, +2% Dano Terra | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (55 + 1.25x ML) + 75 HP (Recarga: 3.4s)",
			stats = { ml = 1, healAmpPct = 5, earthPct = 2 },
			mechanics = {
				{ kind = "shield_counter", id = "i40137_v13_cnt", chance = 18, baseDmg = 55, scaleStat = "ml", scaleMult = 1.25, healSelf = 75, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_SMALLPLANTS }
			}
		},
		[14] = {
			power = "Jungle Rod Glacial",
			desc = "[Passivo] +1 ML, +3% Dano Gelo, +2% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Gelo 3x3 (75 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 1, icePct = 3, critChance = 2 },
			mechanics = {
				{ kind = "charge", id = "i40137_v14_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 75, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEAREA }
			}
		}
	},
	[40138] = { -- Moonsilver Sceptre (Lv 1000)
		tier = 3,
		[13] = {
			power = "Moonsilver Sceptre Silvestre",
			desc = "[Passivo] +3 ML, +7% Eficácia Cura, +4% Dano Terra | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (135 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 3, healAmpPct = 7, earthPct = 4 },
			mechanics = {
				{ kind = "shield_counter", id = "i40138_v13_cnt", chance = 18, baseDmg = 135, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_SMALLPLANTS }
			}
		},
		[14] = {
			power = "Moonsilver Sceptre Glacial",
			desc = "[Passivo] +3 ML, +5% Dano Gelo, +4% Chance Crítica | [Ao acertar: 18% chance] Eco Gelo de 34% (máx. 490; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 3, icePct = 5, critChance = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "i40138_v14_echo", chance = 18, pctOfHit = 0.34, maxDmg = 490, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEAREA }
			}
		}
	},
	[40139] = { -- Rending Inferniarch Rod (Lv 300)
		tier = 2,
		[13] = {
			power = "Rending Inferniarch Rod Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40139_v13_cnt", chance = 18, baseDmg = 100, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_SMALLPLANTS }
			}
		},
		[14] = {
			power = "Rending Inferniarch Rod Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +5% Dano Crítico | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Gelo 3x3 (120 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 2, icePct = 4, critDamage = 5 },
			mechanics = {
				{ kind = "charge", id = "i40139_v14_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEAREA }
			}
		}
	},
	[40140] = { -- Siphoning Inferniarch Rod (Lv 300)
		tier = 2,
		[13] = {
			power = "Siphoning Inferniarch Rod Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40140_v13_cnt", chance = 18, baseDmg = 100, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_SMALLPLANTS }
			}
		},
		[14] = {
			power = "Siphoning Inferniarch Rod Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +2% Life Leech | [Ao acertar: 18% chance] Eco Gelo de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 2, icePct = 4, lifeLeech = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40140_v14_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEAREA }
			}
		}
	},
	[40141] = { -- Stellar Moonsilver Sceptre (Lv 1000)
		tier = 3,
		[13] = {
			power = "Stellar Moonsilver Sceptre Silvestre",
			desc = "[Passivo] +3 ML, +7% Eficácia Cura, +4% Dano Terra | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (135 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 3, healAmpPct = 7, earthPct = 4 },
			mechanics = {
				{ kind = "shield_counter", id = "i40141_v13_cnt", chance = 18, baseDmg = 135, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_SMALLPLANTS }
			}
		},
		[14] = {
			power = "Stellar Moonsilver Sceptre Glacial",
			desc = "[Passivo] +3 ML, +5% Dano Gelo, +6% Dano Crítico | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Gelo 3x3 (155 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 3, icePct = 5, critDamage = 6 },
			mechanics = {
				{ kind = "charge", id = "i40141_v14_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 155, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEAREA }
			}
		}
	},
	[40142] = { -- Amber Wand (Lv 330)
		tier = 2,
		[11] = {
			power = "Amber Wand Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Fogo 3x3 (120 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 2, firePct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40142_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Amber Wand Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Death (100 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i40142_v12_cnt", chance = 18, baseDmg = 100, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Amber Wand Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (120 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 2, energyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40142_v19_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA }
			}
		}
	},
	[40143] = { -- Crypt Bile (Lv 450)
		tier = 3,
		[11] = {
			power = "Crypt Bile Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Fogo de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 2, firePct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40143_v11_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Crypt Bile Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Death (100 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i40143_v12_cnt", chance = 18, baseDmg = 100, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Crypt Bile Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 2, energyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40143_v19_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA }
			}
		}
	},
	[40144] = { -- Draining Inferniarch Wand (Lv 300)
		tier = 2,
		[11] = {
			power = "Draining Inferniarch Wand Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +2% Mana Leech | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Fogo 3x3 (120 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 2, firePct = 4, manaLeech = 2 },
			mechanics = {
				{ kind = "charge", id = "i40144_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Draining Inferniarch Wand Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Death (100 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i40144_v12_cnt", chance = 18, baseDmg = 100, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Draining Inferniarch Wand Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +2% Mana Leech | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (120 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 2, energyPct = 4, manaLeech = 2 },
			mechanics = {
				{ kind = "charge", id = "i40144_v19_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA }
			}
		}
	},
	[40145] = { -- Inferniarch Wand (Lv 300)
		tier = 2,
		[11] = {
			power = "Inferniarch Wand Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Fogo de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 2, firePct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40145_v11_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Inferniarch Wand Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Death (100 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i40145_v12_cnt", chance = 18, baseDmg = 100, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Inferniarch Wand Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 2, energyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40145_v19_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA }
			}
		}
	},
	[40146] = { -- Jungle Wand (Lv 150)
		[11] = {
			power = "Jungle Wand Solar",
			desc = "[Passivo] +1 ML, +3% Dano Fogo, +2% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Fogo 3x3 (75 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 1, firePct = 3, critChance = 2 },
			mechanics = {
				{ kind = "charge", id = "i40146_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 75, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Jungle Wand Abissal",
			desc = "[Passivo] +1 ML, +3% Dano Death, -4% Dano em Mana Shield | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Death (55 + 1.25x ML) + 75 HP (Recarga: 3.4s)",
			stats = { ml = 1, deathPct = 3, manaShieldEffPct = 4 },
			mechanics = {
				{ kind = "shield_counter", id = "i40146_v12_cnt", chance = 18, baseDmg = 55, scaleStat = "ml", scaleMult = 1.25, healSelf = 75, icdMs = 3400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Jungle Wand Voltaica",
			desc = "[Passivo] +1 ML, +3% Dano Energia, +2% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (75 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 1, energyPct = 3, critChance = 2 },
			mechanics = {
				{ kind = "charge", id = "i40146_v19_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 75, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA }
			}
		}
	},
	[40147] = { -- Moonsilver Channeler (Lv 1000)
		tier = 3,
		[11] = {
			power = "Moonsilver Channeler Solar",
			desc = "[Passivo] +3 ML, +5% Dano Fogo, +4% Chance Crítica | [Ao acertar: 18% chance] Eco Fogo de 34% (máx. 490; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 3, firePct = 5, critChance = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "i40147_v11_echo", chance = 18, pctOfHit = 0.34, maxDmg = 490, delayMs = 160, icdMs = 2600, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Moonsilver Channeler Abissal",
			desc = "[Passivo] +3 ML, +5% Dano Death, -6% Dano em Mana Shield | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Death (135 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 3, deathPct = 5, manaShieldEffPct = 6 },
			mechanics = {
				{ kind = "shield_counter", id = "i40147_v12_cnt", chance = 18, baseDmg = 135, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Moonsilver Channeler Voltaica",
			desc = "[Passivo] +3 ML, +5% Dano Energia, +4% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 490; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 3, energyPct = 5, critChance = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "i40147_v19_echo", chance = 18, pctOfHit = 0.34, maxDmg = 490, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA }
			}
		}
	},
	[40148] = { -- Rending Inferniarch Wand (Lv 300)
		tier = 2,
		[11] = {
			power = "Rending Inferniarch Wand Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +5% Dano Crítico | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Fogo 3x3 (120 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 2, firePct = 4, critDamage = 5 },
			mechanics = {
				{ kind = "charge", id = "i40148_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Rending Inferniarch Wand Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Death (100 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i40148_v12_cnt", chance = 18, baseDmg = 100, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Rending Inferniarch Wand Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +5% Dano Crítico | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (120 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 2, energyPct = 4, critDamage = 5 },
			mechanics = {
				{ kind = "charge", id = "i40148_v19_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA }
			}
		}
	},
	[40149] = { -- Siphoning Inferniarch Wand (Lv 300)
		tier = 2,
		[11] = {
			power = "Siphoning Inferniarch Wand Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +2% Life Leech | [Ao acertar: 18% chance] Eco Fogo de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 2, firePct = 4, lifeLeech = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40149_v11_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Siphoning Inferniarch Wand Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Death (100 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i40149_v12_cnt", chance = 18, baseDmg = 100, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Siphoning Inferniarch Wand Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +2% Life Leech | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 2, energyPct = 4, lifeLeech = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40149_v19_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA }
			}
		}
	},
	[40151] = { -- Stellar Moonsilver Channeler (Lv 1000)
		tier = 3,
		[11] = {
			power = "Stellar Moonsilver Channeler Solar",
			desc = "[Passivo] +3 ML, +5% Dano Fogo, +6% Dano Crítico | [Ao acertar: 18% chance] Eco Fogo de 34% (máx. 490; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 3, firePct = 5, critDamage = 6 },
			mechanics = {
				{ kind = "echo_strike", id = "i40151_v11_echo", chance = 18, pctOfHit = 0.34, maxDmg = 490, delayMs = 160, icdMs = 2600, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Stellar Moonsilver Channeler Abissal",
			desc = "[Passivo] +3 ML, +5% Dano Death, -6% Dano em Mana Shield | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Death (135 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 3, deathPct = 5, manaShieldEffPct = 6 },
			mechanics = {
				{ kind = "shield_counter", id = "i40151_v12_cnt", chance = 18, baseDmg = 135, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Stellar Moonsilver Channeler Voltaica",
			desc = "[Passivo] +3 ML, +5% Dano Energia, +6% Dano Crítico | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 490; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 3, energyPct = 5, critDamage = 6 },
			mechanics = {
				{ kind = "echo_strike", id = "i40151_v19_echo", chance = 18, pctOfHit = 0.34, maxDmg = 490, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA }
			}
		}
	},
	[40152] = { -- Black Rat Quiver (Lv 150)
		[15] = {
			power = "Black Rat Quiver Seráfica",
			desc = "[Passivo] +1 Distance, +3% Dano Holy, +2% Chance Crítica",
			stats = { distance = 1, holyPct = 3, critChance = 2 }
		},
		[16] = {
			power = "Black Rat Quiver do Bastião",
			desc = "[Passivo] +1 Shielding, -1% Dano Recebido, +2% Reflexão",
			stats = { shielding = 1, reductionPct = 1, reflectPct = 2 }
		}
	},
	[40154] = { -- Candy-Coated Quiver (Lv 200)
		[15] = {
			power = "Candy-Coated Quiver Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +2% Chance Crítica",
			stats = { distance = 2, holyPct = 4, critChance = 2 }
		},
		[16] = {
			power = "Candy-Coated Quiver do Bastião",
			desc = "[Passivo] +2 Shielding, -2% Dano Recebido, +2% Reflexão",
			stats = { shielding = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40155] = { -- Dusk Rat Quiver (Lv 150)
		[15] = {
			power = "Dusk Rat Quiver Seráfica",
			desc = "[Passivo] +1 Distance, +3% Dano Holy, +2% Chance Crítica",
			stats = { distance = 1, holyPct = 3, critChance = 2 }
		},
		[16] = {
			power = "Dusk Rat Quiver do Bastião",
			desc = "[Passivo] +1 Shielding, -1% Dano Recebido, +2% Reflexão",
			stats = { shielding = 1, reductionPct = 1, reflectPct = 2 }
		}
	},
	[40156] = { -- Jungle Quiver (Lv 150)
		[15] = {
			power = "Jungle Quiver Seráfica",
			desc = "[Passivo] +1 Distance, +3% Dano Holy, +2% Chance Crítica",
			stats = { distance = 1, holyPct = 3, critChance = 2 }
		},
		[16] = {
			power = "Jungle Quiver do Bastião",
			desc = "[Passivo] +1 Shielding, -1% Dano Recebido, +2% Reflexão",
			stats = { shielding = 1, reductionPct = 1, reflectPct = 2 }
		}
	},
	[40157] = { -- Pearl Rat Quiver (Lv 150)
		[15] = {
			power = "Pearl Rat Quiver Seráfica",
			desc = "[Passivo] +1 Distance, +3% Dano Holy, +2% Chance Crítica",
			stats = { distance = 1, holyPct = 3, critChance = 2 }
		},
		[16] = {
			power = "Pearl Rat Quiver do Bastião",
			desc = "[Passivo] +1 Shielding, -1% Dano Recebido, +2% Reflexão",
			stats = { shielding = 1, reductionPct = 1, reflectPct = 2 }
		}
	},
	[40161] = { -- Soil Rat Quiver (Lv 150)
		[15] = {
			power = "Soil Rat Quiver Seráfica",
			desc = "[Passivo] +1 Distance, +3% Dano Holy, +2% Chance Crítica",
			stats = { distance = 1, holyPct = 3, critChance = 2 }
		},
		[16] = {
			power = "Soil Rat Quiver do Bastião",
			desc = "[Passivo] +1 Shielding, -1% Dano Recebido, +2% Reflexão",
			stats = { shielding = 1, reductionPct = 1, reflectPct = 2 }
		}
	},
	[40162] = { -- Verdant Rat Quiver (Lv 150)
		[15] = {
			power = "Verdant Rat Quiver Seráfica",
			desc = "[Passivo] +1 Distance, +3% Dano Holy, +2% Chance Crítica",
			stats = { distance = 1, holyPct = 3, critChance = 2 }
		},
		[16] = {
			power = "Verdant Rat Quiver do Bastião",
			desc = "[Passivo] +1 Shielding, -1% Dano Recebido, +2% Reflexão",
			stats = { shielding = 1, reductionPct = 1, reflectPct = 2 }
		}
	},
	[40163] = { -- Arcane Dragon Robe (Lv 300)
		tier = 2,
		[11] = {
			power = "Arcane Dragon Robe Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +3% Chance Crítica",
			stats = { ml = 2, firePct = 4, critChance = 3 }
		},
		[12] = {
			power = "Arcane Dragon Robe Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 }
		},
		[19] = {
			power = "Arcane Dragon Robe Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +3% Chance Crítica",
			stats = { ml = 2, energyPct = 4, critChance = 3 }
		}
	},
	[40164] = { -- Bear Skin (Lv 230)
		[13] = {
			power = "Bear Skin Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 }
		},
		[14] = {
			power = "Bear Skin Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +2% Chance Crítica",
			stats = { ml = 2, icePct = 4, critChance = 2 }
		}
	},
	[40167] = { -- Dauntless Dragon Scale Armor (Lv 300)
		tier = 2,
		[17] = {
			power = "Dauntless Dragon Scale Armor Carmesim",
			desc = "[Passivo] +2 Melee, +4% Dano Death, +3% Chance Crítica",
			stats = { melee = 2, deathPct = 4, critChance = 3 }
		},
		[18] = {
			power = "Dauntless Dragon Scale Armor Templária",
			desc = "[Passivo] +2 Melee, -2% Dano Recebido, +3% Reflexão",
			stats = { melee = 2, reductionPct = 2, reflectPct = 3 }
		}
	},
	[40168] = { -- Death Oyoroi (Lv 230)
		[22] = {
			power = "Death Oyoroi da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Chance Crítica",
			stats = { fist = 2, energyPct = 4, critChance = 2 }
		},
		[23] = {
			power = "Death Oyoroi de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 }
		}
	},
	[40169] = { -- Embrace of Nature (Lv 220)
		[15] = {
			power = "Embrace of Nature Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +2% Chance Crítica",
			stats = { distance = 2, holyPct = 4, critChance = 2 }
		},
		[16] = {
			power = "Embrace of Nature do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +2% Reflexão",
			stats = { distance = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40170] = { -- Energy Robe (Lv 200)
		[22] = {
			power = "Energy Robe da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Chance Crítica",
			stats = { fist = 2, energyPct = 4, critChance = 2 }
		},
		[23] = {
			power = "Energy Robe de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 }
		}
	},
	[40171] = { -- Ghazbaran Oyoroi (Lv 75)
		[22] = {
			power = "Ghazbaran Oyoroi da Tormenta",
			desc = "[Passivo] +1 Fist, +2% Dano Energia, +2% Chance Crítica",
			stats = { fist = 1, energyPct = 2, critChance = 2 }
		},
		[23] = {
			power = "Ghazbaran Oyoroi de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +3% Eficácia Cura",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 3 }
		}
	},
	[40172] = { -- Ghost Chestplate (Lv 230)
		[15] = {
			power = "Ghost Chestplate Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +2% Chance Crítica",
			stats = { distance = 2, holyPct = 4, critChance = 2 }
		},
		[16] = {
			power = "Ghost Chestplate do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +2% Reflexão",
			stats = { distance = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40173] = { -- Gnomish Cuirass (Lv 150)
		[22] = {
			power = "Gnomish Cuirass da Tormenta",
			desc = "[Passivo] +1 Fist, +3% Dano Energia, +2% Chance Crítica",
			stats = { fist = 1, energyPct = 3, critChance = 2 }
		},
		[23] = {
			power = "Gnomish Cuirass de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +4% Eficácia Cura",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 4 }
		}
	},
	[40175] = { -- Ice Robe (Lv 200)
		[22] = {
			power = "Ice Robe da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Chance Crítica",
			stats = { fist = 2, energyPct = 4, critChance = 2 }
		},
		[23] = {
			power = "Ice Robe de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 }
		}
	},
	[40176] = { -- Leaf Robe (Lv 200)
		[22] = {
			power = "Leaf Robe da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Chance Crítica",
			stats = { fist = 2, energyPct = 4, critChance = 2 }
		},
		[23] = {
			power = "Leaf Robe de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 }
		}
	},
	[40177] = { -- Magma Robe (Lv 200)
		[22] = {
			power = "Magma Robe da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Chance Crítica",
			stats = { fist = 2, energyPct = 4, critChance = 2 }
		},
		[23] = {
			power = "Magma Robe de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 }
		}
	},
	[40178] = { -- Merudri Battle Mail (Lv 300)
		tier = 2,
		[22] = {
			power = "Merudri Battle Mail da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica",
			stats = { fist = 2, energyPct = 4, critChance = 3 }
		},
		[23] = {
			power = "Merudri Battle Mail de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 }
		}
	},
	[40179] = { -- Merudri Nanbando (Lv 125)
		[22] = {
			power = "Merudri Nanbando da Tormenta",
			desc = "[Passivo] +1 Fist, +3% Dano Energia, +2% Chance Crítica",
			stats = { fist = 1, energyPct = 3, critChance = 2 }
		},
		[23] = {
			power = "Merudri Nanbando de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +4% Eficácia Cura",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 4 }
		}
	},
	[40180] = { -- Merudri Scale Mail (Lv 100)
		[22] = {
			power = "Merudri Scale Mail da Tormenta",
			desc = "[Passivo] +1 Fist, +3% Dano Energia, +2% Chance Crítica",
			stats = { fist = 1, energyPct = 3, critChance = 2 }
		},
		[23] = {
			power = "Merudri Scale Mail de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +4% Eficácia Cura",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 4 }
		}
	},
	[40182] = { -- Mutated Skin Armor (Lv 270)
		[15] = {
			power = "Mutated Skin Armor Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +2% Chance Crítica",
			stats = { distance = 2, holyPct = 4, critChance = 2 }
		},
		[16] = {
			power = "Mutated Skin Armor do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +2% Reflexão",
			stats = { distance = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40183] = { -- Mystical Dragon Robe (Lv 300)
		tier = 2,
		[13] = {
			power = "Mystical Dragon Robe Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 }
		},
		[14] = {
			power = "Mystical Dragon Robe Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +3% Chance Crítica",
			stats = { ml = 2, icePct = 4, critChance = 3 }
		}
	},
	[40184] = { -- Naga Tanko (Lv 270)
		[22] = {
			power = "Naga Tanko da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Chance Crítica",
			stats = { fist = 2, energyPct = 4, critChance = 2 }
		},
		[23] = {
			power = "Naga Tanko de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 }
		}
	},
	[40185] = { -- Norcferatu Bloodhide (Lv 270)
		[11] = {
			power = "Norcferatu Bloodhide Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +2% Chance Crítica",
			stats = { ml = 2, firePct = 4, critChance = 2 }
		},
		[12] = {
			power = "Norcferatu Bloodhide Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 }
		},
		[19] = {
			power = "Norcferatu Bloodhide Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +2% Chance Crítica",
			stats = { ml = 2, energyPct = 4, critChance = 2 }
		}
	},
	[40186] = { -- Norcferatu Bonecloak (Lv 270)
		[13] = {
			power = "Norcferatu Bonecloak Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 }
		},
		[14] = {
			power = "Norcferatu Bonecloak Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +2% Chance Crítica",
			stats = { ml = 2, icePct = 4, critChance = 2 }
		}
	},
	[40187] = { -- Norcferatu Tuskplate (Lv 270)
		[17] = {
			power = "Norcferatu Tuskplate Carmesim",
			desc = "[Passivo] +2 Melee, +4% Dano Death, +2% Chance Crítica",
			stats = { melee = 2, deathPct = 4, critChance = 2 }
		},
		[18] = {
			power = "Norcferatu Tuskplate Templária",
			desc = "[Passivo] +2 Melee, -2% Dano Recebido, +2% Reflexão",
			stats = { melee = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40190] = { -- Robe of Enlightenment (Lv 150) (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[22] = {
				power = "Robe of Enlightenment da Tormenta",
				desc = "[Passivo] +1 Fist, +3% Dano Energia, +2% Chance Crítica",
				stats = { fist = 1, energyPct = 3, critChance = 2 }
			},
			[23] = {
				power = "Robe of Enlightenment de Jade",
				desc = "[Passivo] +1 Fist, -1% Dano Recebido, +4% Eficácia Cura",
				stats = { fist = 1, reductionPct = 1, healAmpPct = 4 }
			}
		},
		[2] = {
			[22] = {
				power = "Robe of Enlightenment da Tormenta Primordial",
				desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica | [Ao acertar] +1 carga (4ª explode Energia 3x3: 110 + 1.2x Fist; Recarga: 4.6s)",
				stats = { fist = 2, energyPct = 4, critChance = 3 },
				mechanics = {
					{ kind = "charge", id = "i40190_t2_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4600, climaxType = "area_burst", baseDmg = 110, scaleStat = "fist", scaleMult = 1.2, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Robe of Enlightenment de Jade Primordial",
				desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 240 HP por 4s (Recarga: 5s)",
				stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
				mechanics = {
					{ kind = "barrier", id = "i40190_t2_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 240, durationMs = 4000, icdMs = 5000, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		},
		[3] = {
			[22] = {
				power = "Robe of Enlightenment da Tormenta Astral",
				desc = "[Passivo] +3 Fist, +5% Dano Energia, +3% Chance Crítica, +4% Dano Crítico | [Ao acertar] +1 carga (4ª explode Energia 3x3: 135 + 1.35x Fist; Recarga: 4.5s)",
				stats = { fist = 3, energyPct = 5, critChance = 3, critDamage = 4 },
				mechanics = {
					{ kind = "charge", id = "i40190_t3_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 135, scaleStat = "fist", scaleMult = 1.35, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Robe of Enlightenment de Jade Astral",
				desc = "[Passivo] +3 Fist, -3% Dano Recebido, +6% Eficácia Cura, +160 Max HP | [Ao atacar: 18% chance] Barreira de 300 HP por 4s (Recarga: 4.8s)",
				stats = { fist = 3, reductionPct = 3, healAmpPct = 6, maxHp = 160 },
				mechanics = {
					{ kind = "barrier", id = "i40190_t3_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 300, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		}
		}
	},
	[40191] = { -- Soulgarb (Lv 400) (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[22] = {
				power = "Soulgarb da Tormenta",
				desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (120 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
				stats = { fist = 2, energyPct = 4, critChance = 3 },
				mechanics = {
					{ kind = "charge", id = "i40191_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Soulgarb de Jade",
				desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
				stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
				mechanics = {
					{ kind = "barrier", id = "i40191_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		},
		[3] = {
			[22] = {
				power = "Soulgarb da Tormenta Astral",
				desc = "[Passivo] +3 Fist, +5% Dano Energia, +4% Chance Crítica | [Ao acertar] +1 carga (4ª explode Energia 3x3: 145 + 1.45x Fist; Recarga: 4.4s)",
				stats = { fist = 3, energyPct = 5, critChance = 4 },
				mechanics = {
					{ kind = "charge", id = "i40191_t3_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4400, climaxType = "area_burst", baseDmg = 145, scaleStat = "fist", scaleMult = 1.45, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Soulgarb de Jade Astral",
				desc = "[Passivo] +3 Fist, -3% Dano Recebido, +6% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 360 HP por 4s (Recarga: 4.5s)",
				stats = { fist = 3, reductionPct = 3, healAmpPct = 6 },
				mechanics = {
					{ kind = "barrier", id = "i40191_t3_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 360, durationMs = 4000, icdMs = 4500, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		}
		}
	},
	[40192] = { -- Spirit Bind (Lv 75)
		[22] = {
			power = "Spirit Bind da Tormenta",
			desc = "[Passivo] +1 Fist, +2% Dano Energia, +2% Chance Crítica",
			stats = { fist = 1, energyPct = 2, critChance = 2 }
		},
		[23] = {
			power = "Spirit Bind de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +3% Eficácia Cura",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 3 }
		}
	},
	[40193] = { -- Stag Plate (Lv 350)
		tier = 2,
		[15] = {
			power = "Stag Plate Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Holy de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { distance = 2, holyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40193_v15_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Stag Plate do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Físico (100 + 1.25x Distance) + 120 HP (Recarga: 3.4s)",
			stats = { distance = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40193_v16_cnt", chance = 18, baseDmg = 100, scaleStat = "distance", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[40194] = { -- Stag Robe (Lv 350)
		tier = 2,
		[22] = {
			power = "Stag Robe da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { fist = 2, energyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40194_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Stag Robe de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x Fist) + 120 HP (Recarga: 3.4s)",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i40194_v23_cnt", chance = 18, baseDmg = 100, scaleStat = "fist", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
			}
		}
	},
	[40195] = { -- Stoic Iks Chestplate (Lv 250)
		[17] = {
			power = "Stoic Iks Chestplate Carmesim",
			desc = "[Passivo] +2 Melee, +4% Dano Death, +2% Chance Crítica",
			stats = { melee = 2, deathPct = 4, critChance = 2 }
		},
		[18] = {
			power = "Stoic Iks Chestplate Templária",
			desc = "[Passivo] +2 Melee, -2% Dano Recebido, +2% Reflexão",
			stats = { melee = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40196] = { -- Stoic Iks Cuirass (Lv 250)
		[13] = {
			power = "Stoic Iks Cuirass Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 }
		},
		[14] = {
			power = "Stoic Iks Cuirass Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +2% Chance Crítica",
			stats = { ml = 2, icePct = 4, critChance = 2 }
		}
	},
	[40197] = { -- Stoic Iks Robe (Lv 250)
		[22] = {
			power = "Stoic Iks Robe da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Chance Crítica",
			stats = { fist = 2, energyPct = 4, critChance = 2 }
		},
		[23] = {
			power = "Stoic Iks Robe de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 }
		}
	},
	[40198] = { -- Toga Mortis (Lv 220)
		[11] = {
			power = "Toga Mortis Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +2% Chance Crítica",
			stats = { ml = 2, firePct = 4, critChance = 2 }
		},
		[12] = {
			power = "Toga Mortis Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 }
		},
		[19] = {
			power = "Toga Mortis Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +2% Chance Crítica",
			stats = { ml = 2, energyPct = 4, critChance = 2 }
		}
	},
	[40200] = { -- Unerring Dragon Scale Armor (Lv 300)
		tier = 2,
		[15] = {
			power = "Unerring Dragon Scale Armor Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +3% Chance Crítica",
			stats = { distance = 2, holyPct = 4, critChance = 3 }
		},
		[16] = {
			power = "Unerring Dragon Scale Armor do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +3% Reflexão",
			stats = { distance = 2, reductionPct = 2, reflectPct = 3 }
		}
	},
	[40201] = { -- Zaoan Monk Robe (Lv 50)
		[22] = {
			power = "Zaoan Monk Robe da Tormenta",
			desc = "[Passivo] +1 Fist, +2% Dano Energia, +2% Chance Crítica",
			stats = { fist = 1, energyPct = 2, critChance = 2 }
		},
		[23] = {
			power = "Zaoan Monk Robe de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +3% Eficácia Cura",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 3 }
		}
	},
	[40202] = { -- Alchemist's Boots (Lv 250)
		[11] = {
			power = "Alchemist's Boots Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +2% Chance Crítica",
			stats = { ml = 2, firePct = 4, critChance = 2 }
		},
		[12] = {
			power = "Alchemist's Boots Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 }
		},
		[19] = {
			power = "Alchemist's Boots Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +2% Chance Crítica",
			stats = { ml = 2, energyPct = 4, critChance = 2 }
		}
	},
	[40206] = { -- Corrupted Moonsilver Footwraps (Lv 700)
		tier = 3,
		[22] = {
			power = "Corrupted Moonsilver Footwraps da Tormenta",
			desc = "[Passivo] +3 Fist, +5% Dano Energia, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 460; 50% PvP; Recarga: 2.6s)",
			stats = { fist = 3, energyPct = 5, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40206_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 460, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Corrupted Moonsilver Footwraps de Jade",
			desc = "[Passivo] +3 Fist, -3% Dano Recebido, +6% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (125 + 1.25x Fist) + 120 HP (Recarga: 3.4s)",
			stats = { fist = 3, reductionPct = 3, healAmpPct = 6 },
			mechanics = {
				{ kind = "shield_counter", id = "i40206_v23_cnt", chance = 18, baseDmg = 125, scaleStat = "fist", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
			}
		}
	},
	[40207] = { -- Corrupted Moonsilver Sabatons (Lv 700)
		tier = 3,
		[17] = {
			power = "Corrupted Moonsilver Sabatons Carmesim",
			desc = "[Passivo] +3 Melee, +5% Dano Death, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Death de 34% (máx. 460; 50% PvP; Recarga: 2.6s)",
			stats = { melee = 3, deathPct = 5, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40207_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 460, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Corrupted Moonsilver Sabatons Templária",
			desc = "[Passivo] +3 Melee, -3% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (125 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { melee = 3, reductionPct = 3, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40207_v18_cnt", chance = 18, baseDmg = 125, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40208] = { -- Corrupted Moonsilver Scorchsteps (Lv 700)
		tier = 3,
		[15] = {
			power = "Corrupted Moonsilver Scorchsteps Seráfica",
			desc = "[Passivo] +3 Distance, +5% Dano Holy, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Holy 3x3 (145 + 1.4x Distance; 50% PvP; Recarga: 4.5s)",
			stats = { distance = 3, holyPct = 5, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40208_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 145, scaleStat = "distance", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Corrupted Moonsilver Scorchsteps do Bastião",
			desc = "[Passivo] +3 Distance, -3% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { distance = 3, reductionPct = 3, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40208_v16_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40209] = { -- Eldritch Monk Boots (Lv 300)
		tier = 2,
		[22] = {
			power = "Eldritch Monk Boots da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica",
			stats = { fist = 2, energyPct = 4, critChance = 3 }
		},
		[23] = {
			power = "Eldritch Monk Boots de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 }
		}
	},
	[40210] = { -- Gnomish Footwraps (Lv 150) (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[22] = {
				power = "Gnomish Footwraps da Tormenta",
				desc = "[Passivo] +1 Fist, +3% Dano Energia, +2% Chance Crítica",
				stats = { fist = 1, energyPct = 3, critChance = 2 }
			},
			[23] = {
				power = "Gnomish Footwraps de Jade",
				desc = "[Passivo] +1 Fist, -1% Dano Recebido, +4% Eficácia Cura",
				stats = { fist = 1, reductionPct = 1, healAmpPct = 4 }
			}
		},
		[2] = {
			[22] = {
				power = "Gnomish Footwraps da Tormenta Primordial",
				desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 30% (máx. 360; Recarga: 2.6s)",
				stats = { fist = 2, energyPct = 4, critChance = 3 },
				mechanics = {
					{ kind = "echo_strike", id = "i40210_t2_v22_echo", chance = 18, pctOfHit = 0.3, maxDmg = 360, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Gnomish Footwraps de Jade Primordial",
				desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 240 HP por 4s (Recarga: 5s)",
				stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
				mechanics = {
					{ kind = "barrier", id = "i40210_t2_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 240, durationMs = 4000, icdMs = 5000, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		},
		[3] = {
			[22] = {
				power = "Gnomish Footwraps da Tormenta Astral",
				desc = "[Passivo] +3 Fist, +5% Dano Energia, +3% Chance Crítica, +10 Velocidade | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 440; Recarga: 2.6s)",
				stats = { fist = 3, energyPct = 5, critChance = 3, speed = 10 },
				mechanics = {
					{ kind = "echo_strike", id = "i40210_t3_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 440, delayMs = 150, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Gnomish Footwraps de Jade Astral",
				desc = "[Passivo] +3 Fist, -3% Dano Recebido, +6% Eficácia Cura, +10 Velocidade | [Ao atacar: 18% chance] Barreira de 300 HP por 4s (Recarga: 4.8s)",
				stats = { fist = 3, reductionPct = 3, healAmpPct = 6, speed = 10 },
				mechanics = {
					{ kind = "barrier", id = "i40210_t3_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 300, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		}
		}
	},
	[40212] = { -- Iks Footwraps (Lv 250)
		[22] = {
			power = "Iks Footwraps da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Chance Crítica",
			stats = { fist = 2, energyPct = 4, critChance = 2 }
		},
		[23] = {
			power = "Iks Footwraps de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 }
		}
	},
	[40213] = { -- Make-do Boots (Lv 150)
		[13] = {
			power = "Make-do Boots Silvestre",
			desc = "[Passivo] +1 ML, +5% Eficácia Cura, +2% Dano Terra",
			stats = { ml = 1, healAmpPct = 5, earthPct = 2 }
		},
		[14] = {
			power = "Make-do Boots Glacial",
			desc = "[Passivo] +1 ML, +3% Dano Gelo, +2% Chance Crítica",
			stats = { ml = 1, icePct = 3, critChance = 2 }
		}
	},
	[40214] = { -- Makeshift Boots (Lv 150)
		[11] = {
			power = "Makeshift Boots Solar",
			desc = "[Passivo] +1 ML, +3% Dano Fogo, +2% Chance Crítica",
			stats = { ml = 1, firePct = 3, critChance = 2 }
		},
		[12] = {
			power = "Makeshift Boots Abissal",
			desc = "[Passivo] +1 ML, +3% Dano Death, -4% Dano em Mana Shield",
			stats = { ml = 1, deathPct = 3, manaShieldEffPct = 4 }
		},
		[19] = {
			power = "Makeshift Boots Voltaica",
			desc = "[Passivo] +1 ML, +3% Dano Energia, +2% Chance Crítica",
			stats = { ml = 1, energyPct = 3, critChance = 2 }
		}
	},
	[40215] = { -- Mutant Bone Boots (Lv 250)
		[13] = {
			power = "Mutant Bone Boots Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 }
		},
		[14] = {
			power = "Mutant Bone Boots Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +2% Chance Crítica",
			stats = { ml = 2, icePct = 4, critChance = 2 }
		}
	},
	[40216] = { -- Norcferatu Fangstompers (Lv 270)
		[11] = {
			power = "Norcferatu Fangstompers Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +2% Chance Crítica",
			stats = { ml = 2, firePct = 4, critChance = 2 }
		},
		[12] = {
			power = "Norcferatu Fangstompers Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 }
		},
		[19] = {
			power = "Norcferatu Fangstompers Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +2% Chance Crítica",
			stats = { ml = 2, energyPct = 4, critChance = 2 }
		}
	},
	[40217] = { -- Norcferatu Goretrampers (Lv 270)
		[17] = {
			power = "Norcferatu Goretrampers Carmesim",
			desc = "[Passivo] +2 Melee, +4% Dano Death, +2% Chance Crítica",
			stats = { melee = 2, deathPct = 4, critChance = 2 }
		},
		[18] = {
			power = "Norcferatu Goretrampers Templária",
			desc = "[Passivo] +2 Melee, -2% Dano Recebido, +2% Reflexão",
			stats = { melee = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40218] = { -- Pair of Nightmare Boots (Lv 140)
		[13] = {
			power = "Pair of Nightmare Boots Silvestre",
			desc = "[Passivo] +1 ML, +5% Eficácia Cura, +2% Dano Terra",
			stats = { ml = 1, healAmpPct = 5, earthPct = 2 }
		},
		[14] = {
			power = "Pair of Nightmare Boots Glacial",
			desc = "[Passivo] +1 ML, +3% Dano Gelo, +2% Chance Crítica",
			stats = { ml = 1, icePct = 3, critChance = 2 }
		},
		[11] = {
			power = "Pair of Nightmare Boots Solar",
			desc = "[Passivo] +1 ML, +3% Dano Fogo, +2% Chance Crítica",
			stats = { ml = 1, firePct = 3, critChance = 2 }
		},
		[12] = {
			power = "Pair of Nightmare Boots Abissal",
			desc = "[Passivo] +1 ML, +3% Dano Death, -4% Dano em Mana Shield",
			stats = { ml = 1, deathPct = 3, manaShieldEffPct = 4 }
		},
		[19] = {
			power = "Pair of Nightmare Boots Voltaica",
			desc = "[Passivo] +1 ML, +3% Dano Energia, +2% Chance Crítica",
			stats = { ml = 1, energyPct = 3, critChance = 2 }
		}
	},
	[40219] = { -- Soulsoles (Lv 400)
		tier = 2,
		[22] = {
			power = "Soulsoles da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (120 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
			stats = { fist = 2, energyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40219_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Soulsoles de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "i40219_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40220] = { -- Stag Boots (Lv 350)
		tier = 2,
		[13] = {
			power = "Stag Boots Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40220_v13_cnt", chance = 18, baseDmg = 100, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_SMALLPLANTS }
			}
		},
		[14] = {
			power = "Stag Boots Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Gelo de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 2, icePct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40220_v14_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEAREA }
			}
		}
	},
	[40221] = { -- Stag Footwraps (Lv 350)
		tier = 2,
		[22] = {
			power = "Stag Footwraps da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (120 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
			stats = { fist = 2, energyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40221_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Stag Footwraps de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "i40221_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40222] = { -- Stag Shinguards (Lv 350)
		tier = 2,
		[15] = {
			power = "Stag Shinguards Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Holy 3x3 (120 + 1.4x Distance; 50% PvP; Recarga: 4.5s)",
			stats = { distance = 2, holyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40222_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "distance", scaleMult = 1.4, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Stag Shinguards do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { distance = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40222_v16_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40223] = { -- Stoic Iks Boots (Lv 250)
		[15] = {
			power = "Stoic Iks Boots Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +2% Chance Crítica",
			stats = { distance = 2, holyPct = 4, critChance = 2 }
		},
		[16] = {
			power = "Stoic Iks Boots do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +2% Reflexão",
			stats = { distance = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40224] = { -- Stoic Iks Sandals (Lv 250)
		[11] = {
			power = "Stoic Iks Sandals Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +2% Chance Crítica",
			stats = { ml = 2, firePct = 4, critChance = 2 }
		},
		[12] = {
			power = "Stoic Iks Sandals Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 }
		},
		[19] = {
			power = "Stoic Iks Sandals Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +2% Chance Crítica",
			stats = { ml = 2, energyPct = 4, critChance = 2 }
		}
	},
	[40226] = { -- Winged Boots (Lv 220)
		[15] = {
			power = "Winged Boots Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +2% Chance Crítica",
			stats = { distance = 2, holyPct = 4, critChance = 2 }
		},
		[16] = {
			power = "Winged Boots do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +2% Reflexão",
			stats = { distance = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40227] = { -- Yalahari Footwraps (Lv 80)
		[22] = {
			power = "Yalahari Footwraps da Tormenta",
			desc = "[Passivo] +1 Fist, +2% Dano Energia, +2% Chance Crítica",
			stats = { fist = 1, energyPct = 2, critChance = 2 }
		},
		[23] = {
			power = "Yalahari Footwraps de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +3% Eficácia Cura",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 3 }
		}
	},
	[40229] = { -- Bast Legs (Lv 150)
		[15] = {
			power = "Bast Legs Seráfica",
			desc = "[Passivo] +1 Distance, +3% Dano Holy, +2% Chance Crítica",
			stats = { distance = 1, holyPct = 3, critChance = 2 }
		},
		[16] = {
			power = "Bast Legs do Bastião",
			desc = "[Passivo] +1 Distance, -1% Dano Recebido, +2% Reflexão",
			stats = { distance = 1, reductionPct = 1, reflectPct = 2 }
		}
	},
	[40231] = { -- Corrupted Moonsilver Ashstrider (Lv 700)
		tier = 3,
		[13] = {
			power = "Corrupted Moonsilver Ashstrider Silvestre",
			desc = "[Passivo] +3 ML, +7% Eficácia Cura, +4% Dano Terra | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (125 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 3, healAmpPct = 7, earthPct = 4 },
			mechanics = {
				{ kind = "shield_counter", id = "i40231_v13_cnt", chance = 18, baseDmg = 125, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_SMALLPLANTS }
			}
		},
		[14] = {
			power = "Corrupted Moonsilver Ashstrider Glacial",
			desc = "[Passivo] +3 ML, +5% Dano Gelo, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Gelo 3x3 (145 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 3, icePct = 5, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40231_v14_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 145, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEAREA }
			}
		}
	},
	[40232] = { -- Corrupted Moonsilver Flamestrider (Lv 700)
		tier = 3,
		[11] = {
			power = "Corrupted Moonsilver Flamestrider Solar",
			desc = "[Passivo] +3 ML, +5% Dano Fogo, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Fogo 3x3 (145 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 3, firePct = 5, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40232_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 145, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Corrupted Moonsilver Flamestrider Abissal",
			desc = "[Passivo] +3 ML, +5% Dano Death, -6% Dano em Mana Shield | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Death (125 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 3, deathPct = 5, manaShieldEffPct = 6 },
			mechanics = {
				{ kind = "shield_counter", id = "i40232_v12_cnt", chance = 18, baseDmg = 125, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Corrupted Moonsilver Flamestrider Voltaica",
			desc = "[Passivo] +3 ML, +5% Dano Energia, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (145 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 3, energyPct = 5, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40232_v19_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 145, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA }
			}
		}
	},
	[40233] = { -- Exotic Legs (Lv 130)
		[17] = {
			power = "Exotic Legs Carmesim",
			desc = "[Passivo] +1 Melee, +3% Dano Death, +2% Chance Crítica",
			stats = { melee = 1, deathPct = 3, critChance = 2 }
		},
		[18] = {
			power = "Exotic Legs Templária",
			desc = "[Passivo] +1 Melee, -1% Dano Recebido, +2% Reflexão",
			stats = { melee = 1, reductionPct = 1, reflectPct = 2 }
		}
	},
	[40234] = { -- Fabulous Legs (Lv 225)
		[17] = {
			power = "Fabulous Legs Carmesim",
			desc = "[Passivo] +2 Melee, +4% Dano Death, +2% Chance Crítica",
			stats = { melee = 2, deathPct = 4, critChance = 2 }
		},
		[18] = {
			power = "Fabulous Legs Templária",
			desc = "[Passivo] +2 Melee, -2% Dano Recebido, +2% Reflexão",
			stats = { melee = 2, reductionPct = 2, reflectPct = 2 }
		},
		[15] = {
			power = "Fabulous Legs Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +2% Chance Crítica",
			stats = { distance = 2, holyPct = 4, critChance = 2 }
		},
		[16] = {
			power = "Fabulous Legs do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +2% Reflexão",
			stats = { distance = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40236] = { -- Jade Legs (Lv 210)
		[22] = {
			power = "Jade Legs da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Chance Crítica",
			stats = { fist = 2, energyPct = 4, critChance = 2 }
		},
		[23] = {
			power = "Jade Legs de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 }
		}
	},
	[40237] = { -- Jungle Survivor Legs (Lv 130)
		[22] = {
			power = "Jungle Survivor Legs da Tormenta",
			desc = "[Passivo] +1 Fist, +3% Dano Energia, +2% Chance Crítica",
			stats = { fist = 1, energyPct = 3, critChance = 2 }
		},
		[23] = {
			power = "Jungle Survivor Legs de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +4% Eficácia Cura",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 4 }
		}
	},
	[40239] = { -- Legs of Enlightenment (Lv 40)
		[22] = {
			power = "Legs of Enlightenment da Tormenta",
			desc = "[Passivo] +1 Fist, +2% Dano Energia, +2% Chance Crítica",
			stats = { fist = 1, energyPct = 2, critChance = 2 }
		},
		[23] = {
			power = "Legs of Enlightenment de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +3% Eficácia Cura",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 3 }
		}
	},
	[40240] = { -- Legs of Wisdom (Lv 80)
		[22] = {
			power = "Legs of Wisdom da Tormenta",
			desc = "[Passivo] +1 Fist, +2% Dano Energia, +2% Chance Crítica",
			stats = { fist = 1, energyPct = 2, critChance = 2 }
		},
		[23] = {
			power = "Legs of Wisdom de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +3% Eficácia Cura",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 3 }
		}
	},
	[40241] = { -- Mutant Bone Kilt (Lv 300)
		tier = 2,
		[13] = {
			power = "Mutant Bone Kilt Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 }
		},
		[14] = {
			power = "Mutant Bone Kilt Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +3% Chance Crítica",
			stats = { ml = 2, icePct = 4, critChance = 3 }
		}
	},
	[40242] = { -- Mutant Hide Trousers (Lv 300)
		tier = 2,
		[22] = {
			power = "Mutant Hide Trousers da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica",
			stats = { fist = 2, energyPct = 4, critChance = 3 }
		},
		[23] = {
			power = "Mutant Hide Trousers de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 }
		}
	},
	[40243] = { -- Mutated Skin Legs (Lv 270)
		[15] = {
			power = "Mutated Skin Legs Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +2% Chance Crítica",
			stats = { distance = 2, holyPct = 4, critChance = 2 }
		},
		[16] = {
			power = "Mutated Skin Legs do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +2% Reflexão",
			stats = { distance = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40244] = { -- Norcferatu Bloodstrider (Lv 270)
		[13] = {
			power = "Norcferatu Bloodstrider Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 }
		},
		[14] = {
			power = "Norcferatu Bloodstrider Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +2% Chance Crítica",
			stats = { ml = 2, icePct = 4, critChance = 2 }
		}
	},
	[40245] = { -- Norcferatu Fleshguards (Lv 230)
		[22] = {
			power = "Norcferatu Fleshguards da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Chance Crítica",
			stats = { fist = 2, energyPct = 4, critChance = 2 }
		},
		[23] = {
			power = "Norcferatu Fleshguards de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 }
		}
	},
	[40246] = { -- Norcferatu Thornwraps (Lv 270)
		[15] = {
			power = "Norcferatu Thornwraps Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +2% Chance Crítica",
			stats = { distance = 2, holyPct = 4, critChance = 2 }
		},
		[16] = {
			power = "Norcferatu Thornwraps do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +2% Reflexão",
			stats = { distance = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40247] = { -- Sanguine Trousers (Lv 500)
		tier = 3,
		[22] = {
			power = "Sanguine Trousers da Tormenta",
			desc = "[Passivo] +2 Fist, +5% Dano Energia, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (135 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
			stats = { fist = 2, energyPct = 5, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40247_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 135, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Sanguine Trousers de Jade",
			desc = "[Passivo] +2 Fist, -3% Dano Recebido, +6% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { fist = 2, reductionPct = 3, healAmpPct = 6 },
			mechanics = {
				{ kind = "barrier", id = "i40247_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40248] = { -- Soulful Legs (Lv 180)
		[13] = {
			power = "Soulful Legs Silvestre",
			desc = "[Passivo] +1 ML, +5% Eficácia Cura, +2% Dano Terra",
			stats = { ml = 1, healAmpPct = 5, earthPct = 2 }
		},
		[14] = {
			power = "Soulful Legs Glacial",
			desc = "[Passivo] +1 ML, +3% Dano Gelo, +2% Chance Crítica",
			stats = { ml = 1, icePct = 3, critChance = 2 }
		},
		[11] = {
			power = "Soulful Legs Solar",
			desc = "[Passivo] +1 ML, +3% Dano Fogo, +2% Chance Crítica",
			stats = { ml = 1, firePct = 3, critChance = 2 }
		},
		[12] = {
			power = "Soulful Legs Abissal",
			desc = "[Passivo] +1 ML, +3% Dano Death, -4% Dano em Mana Shield",
			stats = { ml = 1, deathPct = 3, manaShieldEffPct = 4 }
		},
		[19] = {
			power = "Soulful Legs Voltaica",
			desc = "[Passivo] +1 ML, +3% Dano Energia, +2% Chance Crítica",
			stats = { ml = 1, energyPct = 3, critChance = 2 }
		}
	},
	[40249] = { -- Stag Legs (Lv 350)
		tier = 2,
		[17] = {
			power = "Stag Legs Carmesim",
			desc = "[Passivo] +2 Melee, +4% Dano Death, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Death de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { melee = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40249_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Stag Legs Templária",
			desc = "[Passivo] +2 Melee, -2% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (100 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { melee = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40249_v18_cnt", chance = 18, baseDmg = 100, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40250] = { -- Stitched Mutant Hide Legs (Lv 270)
		[17] = {
			power = "Stitched Mutant Hide Legs Carmesim",
			desc = "[Passivo] +2 Melee, +4% Dano Death, +2% Chance Crítica",
			stats = { melee = 2, deathPct = 4, critChance = 2 }
		},
		[18] = {
			power = "Stitched Mutant Hide Legs Templária",
			desc = "[Passivo] +2 Melee, -2% Dano Recebido, +2% Reflexão",
			stats = { melee = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40251] = { -- Stoic Iks Culet (Lv 250)
		[17] = {
			power = "Stoic Iks Culet Carmesim",
			desc = "[Passivo] +2 Melee, +4% Dano Death, +2% Chance Crítica",
			stats = { melee = 2, deathPct = 4, critChance = 2 }
		},
		[18] = {
			power = "Stoic Iks Culet Templária",
			desc = "[Passivo] +2 Melee, -2% Dano Recebido, +2% Reflexão",
			stats = { melee = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40252] = { -- Stoic Iks Faulds (Lv 250)
		[11] = {
			power = "Stoic Iks Faulds Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +2% Chance Crítica",
			stats = { ml = 2, firePct = 4, critChance = 2 }
		},
		[12] = {
			power = "Stoic Iks Faulds Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 }
		},
		[19] = {
			power = "Stoic Iks Faulds Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +2% Chance Crítica",
			stats = { ml = 2, energyPct = 4, critChance = 2 }
		}
	},
	[40253] = { -- Antler-Horn Helmet (Lv 250)
		[17] = {
			power = "Antler-Horn Helmet Carmesim",
			desc = "[Passivo] +2 Melee, +4% Dano Death, +2% Chance Crítica",
			stats = { melee = 2, deathPct = 4, critChance = 2 }
		},
		[18] = {
			power = "Antler-Horn Helmet Templária",
			desc = "[Passivo] +2 Melee, -2% Dano Recebido, +2% Reflexão",
			stats = { melee = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40258] = { -- Dark Vision Bandana (Lv 180) (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[22] = {
				power = "Dark Vision Bandana da Tormenta",
				desc = "[Passivo] +1 Fist, +3% Dano Energia, +2% Chance Crítica",
				stats = { fist = 1, energyPct = 3, critChance = 2 }
			},
			[23] = {
				power = "Dark Vision Bandana de Jade",
				desc = "[Passivo] +1 Fist, -1% Dano Recebido, +4% Eficácia Cura",
				stats = { fist = 1, reductionPct = 1, healAmpPct = 4 }
			}
		},
		[2] = {
			[22] = {
				power = "Dark Vision Bandana da Tormenta Primordial",
				desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica | [Ao acertar] +1 carga (4ª explode Energia 3x3: 110 + 1.25x Fist; Recarga: 4.6s)",
				stats = { fist = 2, energyPct = 4, critChance = 3 },
				mechanics = {
					{ kind = "charge", id = "i40258_t2_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4600, climaxType = "area_burst", baseDmg = 110, scaleStat = "fist", scaleMult = 1.25, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Dark Vision Bandana de Jade Primordial",
				desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 250 HP por 4s (Recarga: 5s)",
				stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
				mechanics = {
					{ kind = "barrier", id = "i40258_t2_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 250, durationMs = 4000, icdMs = 5000, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		},
		[3] = {
			[22] = {
				power = "Dark Vision Bandana da Tormenta Astral",
				desc = "[Passivo] +3 Fist, +5% Dano Energia, +3% Chance Crítica, +4% Dano Crítico | [Ao acertar] +1 carga (4ª explode Energia 3x3: 135 + 1.35x Fist; Recarga: 4.5s)",
				stats = { fist = 3, energyPct = 5, critChance = 3, critDamage = 4 },
				mechanics = {
					{ kind = "charge", id = "i40258_t3_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 135, scaleStat = "fist", scaleMult = 1.35, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Dark Vision Bandana de Jade Astral",
				desc = "[Passivo] +3 Fist, -3% Dano Recebido, +6% Eficácia Cura, +140 Max HP | [Ao atacar: 18% chance] Barreira de 310 HP por 4s (Recarga: 4.8s)",
				stats = { fist = 3, reductionPct = 3, healAmpPct = 6, maxHp = 140 },
				mechanics = {
					{ kind = "barrier", id = "i40258_t3_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 310, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		}
		}
	},
	[40259] = { -- Demon Mengu (Lv 300)
		tier = 2,
		[22] = {
			power = "Demon Mengu da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica",
			stats = { fist = 2, energyPct = 4, critChance = 3 }
		},
		[23] = {
			power = "Demon Mengu de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 }
		}
	},
	[40260] = { -- Demonfang Mask (Lv 300)
		tier = 2,
		[13] = {
			power = "Demonfang Mask Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 }
		},
		[14] = {
			power = "Demonfang Mask Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +3% Chance Crítica",
			stats = { ml = 2, icePct = 4, critChance = 3 }
		}
	},
	[40261] = { -- Dreadfire Headpiece (Lv 300)
		tier = 2,
		[11] = {
			power = "Dreadfire Headpiece Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +3% Chance Crítica",
			stats = { ml = 2, firePct = 4, critChance = 3 }
		},
		[12] = {
			power = "Dreadfire Headpiece Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 }
		},
		[19] = {
			power = "Dreadfire Headpiece Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +3% Chance Crítica",
			stats = { ml = 2, energyPct = 4, critChance = 3 }
		}
	},
	[40262] = { -- Ethereal Coned Hat (Lv 400)
		tier = 2,
		[22] = {
			power = "Ethereal Coned Hat da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { fist = 2, energyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40262_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Ethereal Coned Hat de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x Fist) + 120 HP (Recarga: 3.4s)",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i40262_v23_cnt", chance = 18, baseDmg = 100, scaleStat = "fist", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
			}
		}
	},
	[40264] = { -- Galea Mortis (Lv 220)
		[11] = {
			power = "Galea Mortis Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +2% Chance Crítica",
			stats = { ml = 2, firePct = 4, critChance = 2 }
		},
		[12] = {
			power = "Galea Mortis Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 }
		},
		[19] = {
			power = "Galea Mortis Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +2% Chance Crítica",
			stats = { ml = 2, energyPct = 4, critChance = 2 }
		}
	},
	[40269] = { -- Hellstalker Visor (Lv 300)
		tier = 2,
		[15] = {
			power = "Hellstalker Visor Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +3% Chance Crítica",
			stats = { distance = 2, holyPct = 4, critChance = 3 }
		},
		[16] = {
			power = "Hellstalker Visor do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +3% Reflexão",
			stats = { distance = 2, reductionPct = 2, reflectPct = 3 }
		}
	},
	[40271] = { -- Jade Conical Hat (Lv 35)
		[22] = {
			power = "Jade Conical Hat da Tormenta",
			desc = "[Passivo] +1 Fist, +2% Dano Energia, +2% Chance Crítica",
			stats = { fist = 1, energyPct = 2, critChance = 2 }
		},
		[23] = {
			power = "Jade Conical Hat de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +3% Eficácia Cura",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 3 }
		}
	},
	[40273] = { -- Maliceforged Helmet (Lv 300)
		tier = 2,
		[17] = {
			power = "Maliceforged Helmet Carmesim",
			desc = "[Passivo] +2 Melee, +4% Dano Death, +3% Chance Crítica",
			stats = { melee = 2, deathPct = 4, critChance = 3 }
		},
		[18] = {
			power = "Maliceforged Helmet Templária",
			desc = "[Passivo] +2 Melee, -2% Dano Recebido, +3% Reflexão",
			stats = { melee = 2, reductionPct = 2, reflectPct = 3 }
		}
	},
	[40275] = { -- Moonsilver Battle Visor (Lv 800)
		tier = 3,
		[17] = {
			power = "Moonsilver Battle Visor Carmesim",
			desc = "[Passivo] +3 Melee, +5% Dano Death, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Death de 34% (máx. 460; 50% PvP; Recarga: 2.6s)",
			stats = { melee = 3, deathPct = 5, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40275_v17_echo", chance = 18, pctOfHit = 0.34, maxDmg = 460, delayMs = 160, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Moonsilver Battle Visor Templária",
			desc = "[Passivo] +3 Melee, -3% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Holy (125 + 1.25x Shielding) + 120 HP (Recarga: 3.4s)",
			stats = { melee = 3, reductionPct = 3, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40275_v18_cnt", chance = 18, baseDmg = 125, scaleStat = "shielding", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[40276] = { -- Moonsilver Nimbus Hat (Lv 800)
		tier = 3,
		[11] = {
			power = "Moonsilver Nimbus Hat Solar",
			desc = "[Passivo] +3 ML, +5% Dano Fogo, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Fogo 3x3 (145 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 3, firePct = 5, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40276_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 145, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Moonsilver Nimbus Hat Abissal",
			desc = "[Passivo] +3 ML, +5% Dano Death, -6% Dano em Mana Shield | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Death (125 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 3, deathPct = 5, manaShieldEffPct = 6 },
			mechanics = {
				{ kind = "shield_counter", id = "i40276_v12_cnt", chance = 18, baseDmg = 125, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Moonsilver Nimbus Hat Voltaica",
			desc = "[Passivo] +3 ML, +5% Dano Energia, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (145 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 3, energyPct = 5, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40276_v19_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 145, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA }
			}
		}
	},
	[40277] = { -- Moonsilver Spirit Mask (Lv 800)
		tier = 3,
		[13] = {
			power = "Moonsilver Spirit Mask Silvestre",
			desc = "[Passivo] +3 ML, +7% Eficácia Cura, +4% Dano Terra | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (125 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 3, healAmpPct = 7, earthPct = 4 },
			mechanics = {
				{ kind = "shield_counter", id = "i40277_v13_cnt", chance = 18, baseDmg = 125, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_SMALLPLANTS }
			}
		},
		[14] = {
			power = "Moonsilver Spirit Mask Glacial",
			desc = "[Passivo] +3 ML, +5% Dano Gelo, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Gelo 3x3 (145 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 3, icePct = 5, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40277_v14_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 145, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEAREA }
			}
		}
	},
	[40278] = { -- Moonsilver Strike Helm (Lv 800)
		tier = 3,
		[22] = {
			power = "Moonsilver Strike Helm da Tormenta",
			desc = "[Passivo] +3 Fist, +5% Dano Energia, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 460; 50% PvP; Recarga: 2.6s)",
			stats = { fist = 3, energyPct = 5, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40278_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 460, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Moonsilver Strike Helm de Jade",
			desc = "[Passivo] +3 Fist, -3% Dano Recebido, +6% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (125 + 1.25x Fist) + 120 HP (Recarga: 3.4s)",
			stats = { fist = 3, reductionPct = 3, healAmpPct = 6 },
			mechanics = {
				{ kind = "shield_counter", id = "i40278_v23_cnt", chance = 18, baseDmg = 125, scaleStat = "fist", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
			}
		}
	},
	[40279] = { -- Moonsilver Trail Hood (Lv 800)
		tier = 3,
		[15] = {
			power = "Moonsilver Trail Hood Seráfica",
			desc = "[Passivo] +3 Distance, +5% Dano Holy, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Holy de 34% (máx. 460; 50% PvP; Recarga: 2.6s)",
			stats = { distance = 3, holyPct = 5, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40279_v15_echo", chance = 18, pctOfHit = 0.34, maxDmg = 460, delayMs = 160, icdMs = 2600, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Moonsilver Trail Hood do Bastião",
			desc = "[Passivo] +3 Distance, -3% Dano Recebido, +3% Reflexão | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Físico (125 + 1.25x Distance) + 120 HP (Recarga: 3.4s)",
			stats = { distance = 3, reductionPct = 3, reflectPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40279_v16_cnt", chance = 18, baseDmg = 125, scaleStat = "distance", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[40280] = { -- Norcferatu Bonehood (Lv 230)
		[22] = {
			power = "Norcferatu Bonehood da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Chance Crítica",
			stats = { fist = 2, energyPct = 4, critChance = 2 }
		},
		[23] = {
			power = "Norcferatu Bonehood de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 }
		}
	},
	[40281] = { -- Norcferatu Skullguard (Lv 270)
		[15] = {
			power = "Norcferatu Skullguard Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +2% Chance Crítica",
			stats = { distance = 2, holyPct = 4, critChance = 2 }
		},
		[16] = {
			power = "Norcferatu Skullguard do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +2% Reflexão",
			stats = { distance = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40287] = { -- Stag Helmet (Lv 350)
		tier = 2,
		[11] = {
			power = "Stag Helmet Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Fogo de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 2, firePct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40287_v11_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Stag Helmet Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Death (100 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i40287_v12_cnt", chance = 18, baseDmg = 100, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Stag Helmet Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 2, energyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40287_v19_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA }
			}
		}
	},
	[40288] = { -- Stoic Iks Casque (Lv 250)
		[15] = {
			power = "Stoic Iks Casque Seráfica",
			desc = "[Passivo] +2 Distance, +4% Dano Holy, +2% Chance Crítica",
			stats = { distance = 2, holyPct = 4, critChance = 2 }
		},
		[16] = {
			power = "Stoic Iks Casque do Bastião",
			desc = "[Passivo] +2 Distance, -2% Dano Recebido, +2% Reflexão",
			stats = { distance = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40289] = { -- Stoic Iks Headpiece (Lv 250)
		[13] = {
			power = "Stoic Iks Headpiece Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 }
		},
		[14] = {
			power = "Stoic Iks Headpiece Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +2% Chance Crítica",
			stats = { ml = 2, icePct = 4, critChance = 2 }
		}
	},
	[40290] = { -- Terra Helmet (Lv 230)
		[17] = {
			power = "Terra Helmet Carmesim",
			desc = "[Passivo] +2 Melee, +4% Dano Death, +2% Chance Crítica",
			stats = { melee = 2, deathPct = 4, critChance = 2 }
		},
		[18] = {
			power = "Terra Helmet Templária",
			desc = "[Passivo] +2 Melee, -2% Dano Recebido, +2% Reflexão",
			stats = { melee = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40326] = { -- Amber Kusarigama (Lv 330)
		tier = 2,
		[22] = {
			power = "Amber Kusarigama da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { fist = 2, energyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40326_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Amber Kusarigama de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x Fist) + 120 HP (Recarga: 3.4s)",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i40326_v23_cnt", chance = 18, baseDmg = 100, scaleStat = "fist", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
			}
		}
	},
	[40327] = { -- Bambus Jo (Lv 150)
		[22] = {
			power = "Bambus Jo da Tormenta",
			desc = "[Passivo] +1 Fist, +3% Dano Energia, +2% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (75 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
			stats = { fist = 1, energyPct = 3, critChance = 2 },
			mechanics = {
				{ kind = "charge", id = "i40327_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 75, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Bambus Jo de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +4% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 200 HP por 4s (Recarga: 4.8s)",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 4 },
			mechanics = {
				{ kind = "barrier", id = "i40327_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 200, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40328] = { -- Cobra Bo (Lv 250) (Multi-Tier: T1 + T2)
		tiers = {
		[1] = {
			[22] = {
				power = "Cobra Bo da Tormenta",
				desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 28% (máx. 340; 50% PvP; Recarga: 2.6s)",
				stats = { fist = 2, energyPct = 4, critChance = 2 },
				mechanics = {
					{ kind = "echo_strike", id = "i40328_v22_echo", chance = 18, pctOfHit = 0.28, maxDmg = 340, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Cobra Bo de Jade",
				desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (75 + 1.25x Fist) + 75 HP (Recarga: 3.4s)",
				stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
				mechanics = {
					{ kind = "shield_counter", id = "i40328_v23_cnt", chance = 18, baseDmg = 75, scaleStat = "fist", scaleMult = 1.25, healSelf = 75, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
				}
			}
		},
		[2] = {
			[22] = {
				power = "Cobra Bo da Tormenta Primordial",
				desc = "[Passivo] +3 Fist, +5% Dano Energia, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 32% (máx. 390; 50% PvP; Recarga: 2.6s)",
				stats = { fist = 3, energyPct = 5, critChance = 3 },
				mechanics = {
					{ kind = "echo_strike", id = "i40328_t2_v22_echo", chance = 18, pctOfHit = 0.32, maxDmg = 390, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Cobra Bo de Jade Primordial",
				desc = "[Passivo] +3 Fist, -3% Dano Recebido, +6% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x Fist) + 100 HP (Recarga: 3.4s)",
				stats = { fist = 3, reductionPct = 3, healAmpPct = 6 },
				mechanics = {
					{ kind = "shield_counter", id = "i40328_t2_v23_cnt", chance = 18, baseDmg = 100, scaleStat = "fist", scaleMult = 1.25, healSelf = 100, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
				}
			}
		}
		}
	},
	[40329] = { -- Crude Umbral Katar (Lv 75)
		[22] = {
			power = "Crude Umbral Katar da Tormenta",
			desc = "[Passivo] +1 Fist, +2% Dano Energia, +2% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (60 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
			stats = { fist = 1, energyPct = 2, critChance = 2 },
			mechanics = {
				{ kind = "charge", id = "i40329_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 60, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Crude Umbral Katar de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +3% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 200 HP por 4s (Recarga: 4.8s)",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40329_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 200, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40330] = { -- Crypt Strike (Lv 450)
		tier = 3,
		[22] = {
			power = "Crypt Strike da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { fist = 2, energyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40330_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Crypt Strike de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x Fist) + 120 HP (Recarga: 3.4s)",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i40330_v23_cnt", chance = 18, baseDmg = 100, scaleStat = "fist", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
			}
		}
	},
	[40331] = { -- Depth Claws (Lv 135)
		[22] = {
			power = "Depth Claws da Tormenta",
			desc = "[Passivo] +1 Fist, +3% Dano Energia, +2% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (75 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
			stats = { fist = 1, energyPct = 3, critChance = 2 },
			mechanics = {
				{ kind = "charge", id = "i40331_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 75, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Depth Claws de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +4% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 200 HP por 4s (Recarga: 4.8s)",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 4 },
			mechanics = {
				{ kind = "barrier", id = "i40331_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 200, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40332] = { -- Draining Inferniarch Claws (Lv 300)
		tier = 2,
		[22] = {
			power = "Draining Inferniarch Claws da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Mana Leech | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { fist = 2, energyPct = 4, manaLeech = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40332_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Draining Inferniarch Claws de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x Fist) + 120 HP (Recarga: 3.4s)",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i40332_v23_cnt", chance = 18, baseDmg = 100, scaleStat = "fist", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
			}
		}
	},
	[40333] = { -- Eldritch Crescent Moon Spade (Lv 250)
		[22] = {
			power = "Eldritch Crescent Moon Spade da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (95 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
			stats = { fist = 2, energyPct = 4, critChance = 2 },
			mechanics = {
				{ kind = "charge", id = "i40333_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 95, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Eldritch Crescent Moon Spade de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 200 HP por 4s (Recarga: 4.8s)",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "i40333_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 200, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40334] = { -- Falcon Sai (Lv 300) (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[22] = {
				power = "Falcon Sai da Tormenta",
				desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
				stats = { fist = 2, energyPct = 4, critChance = 3 },
				mechanics = {
					{ kind = "echo_strike", id = "i40334_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Falcon Sai de Jade",
				desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x Fist) + 120 HP (Recarga: 3.4s)",
				stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
				mechanics = {
					{ kind = "shield_counter", id = "i40334_v23_cnt", chance = 18, baseDmg = 100, scaleStat = "fist", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
				}
			}
		},
		[3] = {
			[22] = {
				power = "Falcon Sai da Tormenta Astral",
				desc = "[Passivo] +3 Fist, +5% Dano Energia, +4% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 38% (máx. 465; 50% PvP; Recarga: 2.5s)",
				stats = { fist = 3, energyPct = 5, critChance = 4 },
				mechanics = {
					{ kind = "echo_strike", id = "i40334_t3_v22_echo", chance = 18, pctOfHit = 0.38, maxDmg = 465, delayMs = 150, icdMs = 2500, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Falcon Sai de Jade Astral",
				desc = "[Passivo] +3 Fist, -3% Dano Recebido, +6% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (130 + 1.3x Fist) + 140 HP (Recarga: 3.4s)",
				stats = { fist = 3, reductionPct = 3, healAmpPct = 6 },
				mechanics = {
					{ kind = "shield_counter", id = "i40334_t3_v23_cnt", chance = 18, baseDmg = 130, scaleStat = "fist", scaleMult = 1.3, healSelf = 140, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
				}
			}
		}
		}
	},
	[40335] = { -- Fists of Enlightenment (Lv 20)
		[22] = {
			power = "Fists of Enlightenment da Tormenta",
			desc = "[Passivo] +1 Fist, +2% Dano Energia, +2% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (60 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
			stats = { fist = 1, energyPct = 2, critChance = 2 },
			mechanics = {
				{ kind = "charge", id = "i40335_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 60, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Fists of Enlightenment de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +3% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 200 HP por 4s (Recarga: 4.8s)",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40335_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 200, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40337] = { -- Grand Sanguine Claws (Lv 600)
		tier = 3,
		[22] = {
			power = "Grand Sanguine Claws da Tormenta",
			desc = "[Passivo] +2 Fist, +5% Dano Energia, +5% Dano Crítico | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (135 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
			stats = { fist = 2, energyPct = 5, critDamage = 5 },
			mechanics = {
				{ kind = "charge", id = "i40337_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 135, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Grand Sanguine Claws de Jade",
			desc = "[Passivo] +2 Fist, -3% Dano Recebido, +6% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { fist = 2, reductionPct = 3, healAmpPct = 6 },
			mechanics = {
				{ kind = "barrier", id = "i40337_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40338] = { -- Inferniarch Claws (Lv 300)
		tier = 2,
		[22] = {
			power = "Inferniarch Claws da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { fist = 2, energyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i40338_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Inferniarch Claws de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x Fist) + 120 HP (Recarga: 3.4s)",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i40338_v23_cnt", chance = 18, baseDmg = 100, scaleStat = "fist", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
			}
		}
	},
	[40341] = { -- Lion Claws (Lv 270)
		[22] = {
			power = "Lion Claws da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (95 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
			stats = { fist = 2, energyPct = 4, critChance = 2 },
			mechanics = {
				{ kind = "charge", id = "i40341_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 95, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Lion Claws de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 200 HP por 4s (Recarga: 4.8s)",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "i40341_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 200, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40342] = { -- Moonsilver Katar (Lv 1000)
		tier = 3,
		[22] = {
			power = "Moonsilver Katar da Tormenta",
			desc = "[Passivo] +3 Fist, +5% Dano Energia, +4% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 490; 50% PvP; Recarga: 2.6s)",
			stats = { fist = 3, energyPct = 5, critChance = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "i40342_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 490, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Moonsilver Katar de Jade",
			desc = "[Passivo] +3 Fist, -3% Dano Recebido, +6% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (135 + 1.25x Fist) + 120 HP (Recarga: 3.4s)",
			stats = { fist = 3, reductionPct = 3, healAmpPct = 6 },
			mechanics = {
				{ kind = "shield_counter", id = "i40342_v23_cnt", chance = 18, baseDmg = 135, scaleStat = "fist", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
			}
		}
	},
	[40343] = { -- Naga Katar (Lv 300)
		tier = 2,
		[22] = {
			power = "Naga Katar da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (120 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
			stats = { fist = 2, energyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40343_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Naga Katar de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "i40343_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40344] = { -- Nunchaku (Lv 40)
		[22] = {
			power = "Nunchaku da Tormenta",
			desc = "[Passivo] +1 Fist, +2% Dano Energia, +2% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 28% (máx. 240; 50% PvP; Recarga: 2.6s)",
			stats = { fist = 1, energyPct = 2, critChance = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40344_v22_echo", chance = 18, pctOfHit = 0.28, maxDmg = 240, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Nunchaku de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +3% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (40 + 1.25x Fist) + 75 HP (Recarga: 3.4s)",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40344_v23_cnt", chance = 18, baseDmg = 40, scaleStat = "fist", scaleMult = 1.25, healSelf = 75, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
			}
		}
	},
	[40345] = { -- Nunchaku of Destruction (Lv 200) (Multi-Tier: T1 + T2)
		tiers = {
		[1] = {
			[22] = {
				power = "Nunchaku of Destruction da Tormenta",
				desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (95 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
				stats = { fist = 2, energyPct = 4, critChance = 2 },
				mechanics = {
					{ kind = "charge", id = "i40345_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 95, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Nunchaku of Destruction de Jade",
				desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 200 HP por 4s (Recarga: 4.8s)",
				stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
				mechanics = {
					{ kind = "barrier", id = "i40345_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 200, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		},
		[2] = {
			[22] = {
				power = "Nunchaku of Destruction da Tormenta Primordial",
				desc = "[Passivo] +3 Fist, +5% Dano Energia, +3% Chance Crítica | [Ao acertar] +1 carga (4ª explode Energia 3x3: 115 + 1.4x Fist; Recarga: 4.5s)",
				stats = { fist = 3, energyPct = 5, critChance = 3 },
				mechanics = {
					{ kind = "charge", id = "i40345_t2_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 115, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Nunchaku of Destruction de Jade Primordial",
				desc = "[Passivo] +3 Fist, -3% Dano Recebido, +6% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 260 HP por 4s (Recarga: 4.8s)",
				stats = { fist = 3, reductionPct = 3, healAmpPct = 6 },
				mechanics = {
					{ kind = "barrier", id = "i40345_t2_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 260, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
				}
			}
		}
		}
	},
	[40346] = { -- Nunchaku of Enlightenment (Lv 50)
		[22] = {
			power = "Nunchaku of Enlightenment da Tormenta",
			desc = "[Passivo] +1 Fist, +2% Dano Energia, +2% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 28% (máx. 240; 50% PvP; Recarga: 2.6s)",
			stats = { fist = 1, energyPct = 2, critChance = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40346_v22_echo", chance = 18, pctOfHit = 0.28, maxDmg = 240, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Nunchaku of Enlightenment de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +3% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (40 + 1.25x Fist) + 75 HP (Recarga: 3.4s)",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40346_v23_cnt", chance = 18, baseDmg = 40, scaleStat = "fist", scaleMult = 1.25, healSelf = 75, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
			}
		}
	},
	[40348] = { -- Rat Claws (Lv 150)
		[22] = {
			power = "Rat Claws da Tormenta",
			desc = "[Passivo] +1 Fist, +3% Dano Energia, +2% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 28% (máx. 290; 50% PvP; Recarga: 2.6s)",
			stats = { fist = 1, energyPct = 3, critChance = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40348_v22_echo", chance = 18, pctOfHit = 0.28, maxDmg = 290, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Rat Claws de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +4% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (55 + 1.25x Fist) + 75 HP (Recarga: 3.4s)",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 4 },
			mechanics = {
				{ kind = "shield_counter", id = "i40348_v23_cnt", chance = 18, baseDmg = 55, scaleStat = "fist", scaleMult = 1.25, healSelf = 75, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
			}
		}
	},
	[40349] = { -- Rending Inferniarch Claws (Lv 330)
		tier = 2,
		[22] = {
			power = "Rending Inferniarch Claws da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +5% Dano Crítico | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (120 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
			stats = { fist = 2, energyPct = 4, critDamage = 5 },
			mechanics = {
				{ kind = "charge", id = "i40349_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Rending Inferniarch Claws de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "i40349_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40350] = { -- Sai of Enlightenment (Lv 100)
		[22] = {
			power = "Sai of Enlightenment da Tormenta",
			desc = "[Passivo] +1 Fist, +3% Dano Energia, +2% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 28% (máx. 290; 50% PvP; Recarga: 2.6s)",
			stats = { fist = 1, energyPct = 3, critChance = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40350_v22_echo", chance = 18, pctOfHit = 0.28, maxDmg = 290, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Sai of Enlightenment de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +4% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (55 + 1.25x Fist) + 75 HP (Recarga: 3.4s)",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 4 },
			mechanics = {
				{ kind = "shield_counter", id = "i40350_v23_cnt", chance = 18, baseDmg = 55, scaleStat = "fist", scaleMult = 1.25, healSelf = 75, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
			}
		}
	},
	[40351] = { -- Sanguine Claws (Lv 600)
		tier = 3,
		[22] = {
			power = "Sanguine Claws da Tormenta",
			desc = "[Passivo] +2 Fist, +5% Dano Energia, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (135 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
			stats = { fist = 2, energyPct = 5, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40351_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 135, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Sanguine Claws de Jade",
			desc = "[Passivo] +2 Fist, -3% Dano Recebido, +6% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { fist = 2, reductionPct = 3, healAmpPct = 6 },
			mechanics = {
				{ kind = "barrier", id = "i40351_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40353] = { -- Siphoning Inferniarch Claws (Lv 300)
		tier = 2,
		[22] = {
			power = "Siphoning Inferniarch Claws da Tormenta",
			desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Life Leech | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (120 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
			stats = { fist = 2, energyPct = 4, lifeLeech = 2 },
			mechanics = {
				{ kind = "charge", id = "i40353_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Siphoning Inferniarch Claws de Jade",
			desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "i40353_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40354] = { -- Soulkamas (Lv 400) (Multi-Tier: T2 + T3)
		tiers = {
		[2] = {
			[22] = {
				power = "Soulkamas da Tormenta",
				desc = "[Passivo] +2 Fist, +4% Dano Energia, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 34% (máx. 410; 50% PvP; Recarga: 2.6s)",
				stats = { fist = 2, energyPct = 4, critChance = 3 },
				mechanics = {
					{ kind = "echo_strike", id = "i40354_v22_echo", chance = 18, pctOfHit = 0.34, maxDmg = 410, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Soulkamas de Jade",
				desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x Fist) + 120 HP (Recarga: 3.4s)",
				stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
				mechanics = {
					{ kind = "shield_counter", id = "i40354_v23_cnt", chance = 18, baseDmg = 100, scaleStat = "fist", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
				}
			}
		},
		[3] = {
			[22] = {
				power = "Soulkamas da Tormenta Astral",
				desc = "[Passivo] +3 Fist, +5% Dano Energia, +4% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 38% (máx. 470; 50% PvP; Recarga: 2.5s)",
				stats = { fist = 3, energyPct = 5, critChance = 4 },
				mechanics = {
					{ kind = "echo_strike", id = "i40354_t3_v22_echo", chance = 18, pctOfHit = 0.38, maxDmg = 470, delayMs = 150, icdMs = 2500, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Soulkamas de Jade Astral",
				desc = "[Passivo] +3 Fist, -3% Dano Recebido, +6% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (135 + 1.3x Fist) + 140 HP (Recarga: 3.4s)",
				stats = { fist = 3, reductionPct = 3, healAmpPct = 6 },
				mechanics = {
					{ kind = "shield_counter", id = "i40354_t3_v23_cnt", chance = 18, baseDmg = 135, scaleStat = "fist", scaleMult = 1.3, healSelf = 140, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
				}
			}
		}
		}
	},
	[40355] = { -- Stellar Moonsilver Katar (Lv 1000)
		tier = 3,
		[22] = {
			power = "Stellar Moonsilver Katar da Tormenta",
			desc = "[Passivo] +3 Fist, +5% Dano Energia, +6% Dano Crítico | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (155 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
			stats = { fist = 3, energyPct = 5, critDamage = 6 },
			mechanics = {
				{ kind = "charge", id = "i40355_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 155, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Stellar Moonsilver Katar de Jade",
			desc = "[Passivo] +3 Fist, -3% Dano Recebido, +6% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { fist = 3, reductionPct = 3, healAmpPct = 6 },
			mechanics = {
				{ kind = "barrier", id = "i40355_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40356] = { -- Traditional Sai (Lv 30)
		[22] = {
			power = "Traditional Sai da Tormenta",
			desc = "[Passivo] +1 Fist, +2% Dano Energia, +2% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 28% (máx. 240; 50% PvP; Recarga: 2.6s)",
			stats = { fist = 1, energyPct = 2, critChance = 2 },
			mechanics = {
				{ kind = "echo_strike", id = "i40356_v22_echo", chance = 18, pctOfHit = 0.28, maxDmg = 240, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Traditional Sai de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +3% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (40 + 1.25x Fist) + 75 HP (Recarga: 3.4s)",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40356_v23_cnt", chance = 18, baseDmg = 40, scaleStat = "fist", scaleMult = 1.25, healSelf = 75, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
			}
		}
	},
	[40357] = { -- Umbral Katar (Lv 120)
		[22] = {
			power = "Umbral Katar da Tormenta",
			desc = "[Passivo] +1 Fist, +3% Dano Energia, +2% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (75 + 1.4x Fist; 50% PvP; Recarga: 4.5s)",
			stats = { fist = 1, energyPct = 3, critChance = 2 },
			mechanics = {
				{ kind = "charge", id = "i40357_v22_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 75, scaleStat = "fist", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
			}
		},
		[23] = {
			power = "Umbral Katar de Jade",
			desc = "[Passivo] +1 Fist, -1% Dano Recebido, +4% Eficácia Cura | [Ao atacar: 18% chance] Barreira de 200 HP por 4s (Recarga: 4.8s)",
			stats = { fist = 1, reductionPct = 1, healAmpPct = 4 },
			mechanics = {
				{ kind = "barrier", id = "i40357_v23_bar", trigger = "on_attack", chance = 18, flatAmount = 200, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40358] = { -- Umbral Master Katar (Lv 250) (Multi-Tier: T1 + T2 + T3)
		tiers = {
		[1] = {
			[22] = {
				power = "Umbral Master Katar da Tormenta",
				desc = "[Passivo] +2 Fist, +4% Dano Energia, +2% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 28% (máx. 340; 50% PvP; Recarga: 2.6s)",
				stats = { fist = 2, energyPct = 4, critChance = 2 },
				mechanics = {
					{ kind = "echo_strike", id = "i40358_v22_echo", chance = 18, pctOfHit = 0.28, maxDmg = 340, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Umbral Master Katar de Jade",
				desc = "[Passivo] +2 Fist, -2% Dano Recebido, +5% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (75 + 1.25x Fist) + 75 HP (Recarga: 3.4s)",
				stats = { fist = 2, reductionPct = 2, healAmpPct = 5 },
				mechanics = {
					{ kind = "shield_counter", id = "i40358_v23_cnt", chance = 18, baseDmg = 75, scaleStat = "fist", scaleMult = 1.25, healSelf = 75, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
				}
			}
		},
		[2] = {
			[22] = {
				power = "Umbral Master Katar da Tormenta Primordial",
				desc = "[Passivo] +3 Fist, +5% Dano Energia, +3% Chance Crítica | [Ao acertar: 18% chance] Eco Energia de 32% (máx. 390; 50% PvP; Recarga: 2.6s)",
				stats = { fist = 3, energyPct = 5, critChance = 3 },
				mechanics = {
					{ kind = "echo_strike", id = "i40358_t2_v22_echo", chance = 18, pctOfHit = 0.32, maxDmg = 390, delayMs = 160, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Umbral Master Katar de Jade Primordial",
				desc = "[Passivo] +3 Fist, -3% Dano Recebido, +6% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (105 + 1.25x Fist) + 105 HP (Recarga: 3.4s)",
				stats = { fist = 3, reductionPct = 3, healAmpPct = 6 },
				mechanics = {
					{ kind = "shield_counter", id = "i40358_t2_v23_cnt", chance = 18, baseDmg = 105, scaleStat = "fist", scaleMult = 1.25, healSelf = 105, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
				}
			}
		},
		[3] = {
			[22] = {
				power = "Umbral Master Katar da Tormenta Astral",
				desc = "[Passivo] +4 Fist, +6% Dano Energia, +3% Chance Crítica, +3% Dano Crítico | [Ao acertar: 18% chance] Eco Energia de 36% (máx. 460; 50% PvP; Recarga: 2.6s)",
				stats = { fist = 4, energyPct = 6, critChance = 3, critDamage = 3 },
				mechanics = {
					{ kind = "echo_strike", id = "i40358_t3_v22_echo", chance = 18, pctOfHit = 0.36, maxDmg = 460, delayMs = 150, icdMs = 2600, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT }
				}
			},
			[23] = {
				power = "Umbral Master Katar de Jade Astral",
				desc = "[Passivo] +4 Fist, -3% Dano Recebido, +7% Eficácia Cura | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (135 + 1.3x Fist) + 130 HP (Recarga: 3.4s)",
				stats = { fist = 4, reductionPct = 3, healAmpPct = 7 },
				mechanics = {
					{ kind = "shield_counter", id = "i40358_t3_v23_cnt", chance = 18, baseDmg = 135, scaleStat = "fist", scaleMult = 1.3, healSelf = 130, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS }
				}
			}
		}
		}
	},
	[40360] = { -- Biscuit Barrier (Lv 200)
		[17] = {
			power = "Biscuit Barrier Carmesim",
			desc = "[Passivo] +2 Shielding, +4% Dano Death, +2% Chance Crítica",
			stats = { shielding = 2, deathPct = 4, critChance = 2 }
		},
		[18] = {
			power = "Biscuit Barrier Templária",
			desc = "[Passivo] +2 Shielding, -2% Dano Recebido, +2% Reflexão",
			stats = { shielding = 2, reductionPct = 2, reflectPct = 2 }
		}
	},
	[40367] = { -- Ratguard (Lv 150)
		[17] = {
			power = "Ratguard Carmesim",
			desc = "[Passivo] +1 Shielding, +3% Dano Death, +2% Chance Crítica",
			stats = { shielding = 1, deathPct = 3, critChance = 2 }
		},
		[18] = {
			power = "Ratguard Templária",
			desc = "[Passivo] +1 Shielding, -1% Dano Recebido, +2% Reflexão",
			stats = { shielding = 1, reductionPct = 1, reflectPct = 2 }
		}
	},
	[40368] = { -- Refined Stag Shield (Lv 350)
		tier = 2,
		[17] = {
			power = "Refined Stag Shield Carmesim",
			desc = "[Passivo] +2 Shielding, +4% Dano Death, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { shielding = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40368_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Refined Stag Shield Templária",
			desc = "[Passivo] +2 Shielding, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { shielding = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40368_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40370] = { -- Stag Shield (Lv 350)
		tier = 2,
		[17] = {
			power = "Stag Shield Carmesim",
			desc = "[Passivo] +2 Shielding, +4% Dano Death, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Death 3x3 (120 + 1.4x Melee; 50% PvP; Recarga: 4.5s)",
			stats = { shielding = 2, deathPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40370_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "melee", scaleMult = 1.4, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Stag Shield Templária",
			desc = "[Passivo] +2 Shielding, -2% Dano Recebido, +3% Reflexão | [Ao atacar: 18% chance] Barreira de 320 HP por 4s (Recarga: 4.8s)",
			stats = { shielding = 2, reductionPct = 2, reflectPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i40370_v18_bar", trigger = "on_attack", chance = 18, flatAmount = 320, durationMs = 4000, icdMs = 4800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[40372] = { -- Alchemist's Notepad (Lv 250)
		[11] = {
			power = "Alchemist's Notepad Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +2% Chance Crítica",
			stats = { ml = 2, firePct = 4, critChance = 2 }
		},
		[12] = {
			power = "Alchemist's Notepad Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 }
		},
		[19] = {
			power = "Alchemist's Notepad Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +2% Chance Crítica",
			stats = { ml = 2, energyPct = 4, critChance = 2 }
		}
	},
	[40373] = { -- Arcane Ratbook (Lv 150)
		[11] = {
			power = "Arcane Ratbook Solar",
			desc = "[Passivo] +1 ML, +3% Dano Fogo, +2% Chance Crítica",
			stats = { ml = 1, firePct = 3, critChance = 2 }
		},
		[12] = {
			power = "Arcane Ratbook Abissal",
			desc = "[Passivo] +1 ML, +3% Dano Death, -4% Dano em Mana Shield",
			stats = { ml = 1, deathPct = 3, manaShieldEffPct = 4 }
		},
		[19] = {
			power = "Arcane Ratbook Voltaica",
			desc = "[Passivo] +1 ML, +3% Dano Energia, +2% Chance Crítica",
			stats = { ml = 1, energyPct = 3, critChance = 2 }
		}
	},
	[40374] = { -- Cocoa Grimoire (Lv 200)
		[11] = {
			power = "Cocoa Grimoire Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +2% Chance Crítica",
			stats = { ml = 2, firePct = 4, critChance = 2 }
		},
		[12] = {
			power = "Cocoa Grimoire Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 }
		},
		[19] = {
			power = "Cocoa Grimoire Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +2% Chance Crítica",
			stats = { ml = 2, energyPct = 4, critChance = 2 }
		}
	},
	[40375] = { -- Creamy Grimoire (Lv 200)
		[13] = {
			power = "Creamy Grimoire Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 }
		},
		[14] = {
			power = "Creamy Grimoire Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +2% Chance Crítica",
			stats = { ml = 2, icePct = 4, critChance = 2 }
		}
	},
	[40377] = { -- Stag Scrolls (Lv 350)
		tier = 2,
		[13] = {
			power = "Stag Scrolls Silvestre",
			desc = "[Passivo] +2 ML, +6% Eficácia Cura, +3% Dano Terra | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Terra (100 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 2, healAmpPct = 6, earthPct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i40377_v13_cnt", chance = 18, baseDmg = 100, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_SMALLPLANTS }
			}
		},
		[14] = {
			power = "Stag Scrolls Glacial",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Gelo 3x3 (120 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 2, icePct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40377_v14_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEAREA }
			}
		}
	},
	[40378] = { -- Stag Spellbook (Lv 350)
		tier = 2,
		[11] = {
			power = "Stag Spellbook Solar",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Fogo 3x3 (120 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 2, firePct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40378_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Stag Spellbook Abissal",
			desc = "[Passivo] +2 ML, +4% Dano Death, -5% Dano em Mana Shield | [Ao sofrer ataque <=2 SQMs: 18% chance] Contragolpe Death (100 + 1.25x ML) + 120 HP (Recarga: 3.4s)",
			stats = { ml = 2, deathPct = 4, manaShieldEffPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i40378_v12_cnt", chance = 18, baseDmg = 100, scaleStat = "ml", scaleMult = 1.25, healSelf = 120, icdMs = 3400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[19] = {
			power = "Stag Spellbook Voltaica",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +3% Chance Crítica | [Ao acertar] +1 carga (máx. 4, 6.5s); na 4ª explode Energia 3x3 (120 + 1.4x ML; 50% PvP; Recarga: 4.5s)",
			stats = { ml = 2, energyPct = 4, critChance = 3 },
			mechanics = {
				{ kind = "charge", id = "i40378_v19_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA }
			}
		}
	},
	[40379] = { -- Verdant Ratbook (Lv 150)
		[13] = {
			power = "Verdant Ratbook Silvestre",
			desc = "[Passivo] +1 ML, +5% Eficácia Cura, +2% Dano Terra",
			stats = { ml = 1, healAmpPct = 5, earthPct = 2 }
		},
		[14] = {
			power = "Verdant Ratbook Glacial",
			desc = "[Passivo] +1 ML, +3% Dano Gelo, +2% Chance Crítica",
			stats = { ml = 1, icePct = 3, critChance = 2 }
		}
	}

}

-- Variantes ativas / aliases para itens com tempo de uso ou brilho
SuperPromotions.AFFINITY_ALIASES = {
	[2640] = 6132, -- Soft Boots ativa
	[2206] = 2169, -- Time Ring ativo
	[18528] = 18408, -- Prismatic Ring ativo
	[26183] = 26199, -- Collar of Green Plasma ativo
	[26198] = 26182, -- Collar of Blue Plasma inativo
	[26200] = 26184, -- Collar of Red Plasma inativo
	[26186] = 26185, -- Ring of Blue Plasma ativo
	[26188] = 26187, -- Ring of Green Plasma ativo
	[26190] = 26189, -- Ring of Red Plasma ativo
	[25424] = 25423, -- Ferumbras' Amulet variante
	[6301] = 6300, -- Death Ring ativo
	[29034] = 29213, -- Sun Catcher base
	[29035] = 29213, -- Sun Catcher carregado
	[9933] = 9932, -- Firewalker Boots inativa
	[2202] = 2165, -- Stealth Ring ativo
	[2204] = 2167, -- Energy Ring ativo
	[2212] = 2209, -- Club Ring ativo
	[2343] = 2342, -- Helmet of the Ancients encantado
	[7746] = 7384, -- Fiery Mystic Blade
	[7765] = 7384, -- Icy Mystic Blade
	[7856] = 7384, -- Earth Mystic Blade
	[7871] = 7384, -- Energy Mystic Blade
	[8906] = 8905, -- Fiery Rainbow Shield
	[8907] = 8905, -- Icy Rainbow Shield
	[8908] = 8905, -- Sparking Rainbow Shield
	[8909] = 8905, -- Terran Rainbow Shield
	[10309] = 10310, -- Claw of The Noxious Spawn variante
	[10311] = 10310, -- Claw of The Noxious Spawn ativa
	[10312] = 10310, -- Claw of The Noxious Spawn exaurida
	[10314] = 10310, -- Claw of The Noxious Spawn variante 2
	[10315] = 10310, -- Claw of The Noxious Spawn variante 3
	[22646] = 22645, -- Snow Globe ativo
	[24790] = 24717, -- Enchanted Werewolf Amulet ativo
	[2163] = 2162, -- Magic Light Wand acesa
	[18389] = 18388, -- Crystal Lamp acesa
	[18392] = 18391, -- Glowing Mushroom aceso
	[2205] = 2168, -- Life Ring ativo
	[2048] = 2047, -- Candlestick aceso
	[2049] = 2047, -- Candlestick usado
	[2045] = 2044, -- Lamp acesa
	[2046] = 2044, -- Lamp usada
	[5812] = 5813, -- Skull Candle acesa
	[38615] = 38614, -- Charged Spiritthorn Ring (ativo)
	[38618] = 38617, -- Charged Alicorn Ring (ativo)
	[38621] = 38620, -- Charged Arcanomancer Sigil (ativo)
	[38624] = 38623, -- Charged Arboreal Ring (ativo)
	[38616] = 38614, -- Spiritthorn Ring (base)
	[38619] = 38617, -- Alicorn Ring (base)
	[38622] = 38620, -- Arcanomancer Sigil (base)
	[38625] = 38623, -- Arboreal Ring (base)
	[40336] = 40333 -- Gilded Eldritch Crescent Moon Spade
}

-- Divisao oficial em 2 Tiers:
-- Tier 1 (Despertar Inicial): equipamentos abaixo de Level 300 (automatico na Super Classe).
-- Tier 2 (Despertar Primordial): equipamentos Level 300 a 400 (requer Super Classe + Level 550+ + Quest Tier 2).
-- Tier 3 (Despertar Astral): equipamentos acima do Level 400 (requer Super Classe + Tier 2 + Level 700+ + Quest Tier 3).
SuperPromotions.AFFINITY_TIER1_MAX_ITEM_LEVEL = 299
SuperPromotions.AFFINITY_TIER2_MIN_ITEM_LEVEL = 300
SuperPromotions.AFFINITY_TIER2_MAX_ITEM_LEVEL = 400
SuperPromotions.AFFINITY_TIER3_MIN_ITEM_LEVEL = 401

for aliasId, baseId in pairs(SuperPromotions.AFFINITY_ALIASES) do
	if SuperPromotions.AFFINITY_ITEMS[baseId] then
		SuperPromotions.AFFINITY_ITEMS[aliasId] = SuperPromotions.AFFINITY_ITEMS[baseId]
	end
end

function SuperPromotions.resolveAffinityId(itemId)
	return SuperPromotions.AFFINITY_ALIASES[itemId] or itemId
end

-- Itens temporarios / com cargas: balanceamento em 3 niveis apenas na Super Classe que desperta o item
-- mode = "infinite"    : nao gasta durabilidade/cargas enquanto equipado pela Super Classe correta
-- mode = "slow_dur"    : reduz desgaste de tempo (keepNum/keepDen ticks preservados, ex: 1/2 = 2x mais lento)
-- mode = "slow_charge" : chance (savePct%) de poupar a carga consumida ao receber dano
SuperPromotions.TEMPORARY_WEAR_ITEMS = {
	-- === TIER 1: INFINITOS (sustento, utilidade, luz e armas/escudos encantados de hunt) ===
	[2045]  = { mode = "infinite", durMs = 180000 },   -- lit lamp
	[2048]  = { mode = "infinite", durMs = 240000 },   -- lit candlestick
	[2049]  = { mode = "infinite", durMs = 60000 },    -- used candlestick
	[2163]  = { mode = "infinite", durMs = 3000000 },  -- magic light wand
	[2202]  = { mode = "infinite", durMs = 600000 },   -- stealth ring
	[2205]  = { mode = "infinite", durMs = 1200000 },  -- life ring
	[2206]  = { mode = "infinite", durMs = 600000 },   -- time ring
	[2212]  = { mode = "infinite", durMs = 1800000 },  -- club ring
	[2343]  = { mode = "infinite", durMs = 1800000 },  -- helmet of the ancients (encantado)
	[2640]  = { mode = "infinite", durMs = 14400000 }, -- pair of soft boots
	[5812]  = { mode = "infinite", durMs = 3000000 },  -- skull candle (acesa)
	[6301]  = { mode = "infinite", durMs = 480000 },   -- death ring
	[8906]  = { mode = "infinite", durMs = 1200000 },  -- fiery rainbow shield
	[8907]  = { mode = "infinite", durMs = 1200000 },  -- icy rainbow shield
	[8908]  = { mode = "infinite", durMs = 1200000 },  -- sparking rainbow shield
	[8909]  = { mode = "infinite", durMs = 1200000 },  -- terran rainbow shield
	[9932]  = { mode = "infinite", durMs = 3600000 },  -- firewalker boots
	[10311] = { mode = "infinite", durMs = 15000 },    -- claw of 'The Noxious Spawn' (ativa)
	[10312] = { mode = "infinite", durMs = 86400000 }, -- claw of 'The Noxious Spawn' (exaurida)
	[10315] = { mode = "infinite", durMs = 86400000 }, -- claw of 'The Noxious Spawn' (variante)
	[7746]  = { mode = "infinite", charges = 1000 },   -- fiery mystic blade
	[7765]  = { mode = "infinite", charges = 1000 },   -- icy mystic blade
	[7856]  = { mode = "infinite", charges = 1000 },   -- earth mystic blade
	[7871]  = { mode = "infinite", charges = 1000 },   -- energy mystic blade

	-- === TIER 2: DESGASTE LENTO POR TEMPO (2x mais duravel) ===
	[2204]  = { mode = "slow_dur", durMs = 600000,  keepNum = 1, keepDen = 2, multLabel = "2x" }, -- energy ring
	[18528] = { mode = "slow_dur", durMs = 3600000, keepNum = 1, keepDen = 2, multLabel = "2x" }, -- prismatic ring
	[24790] = { mode = "slow_dur", durMs = 3600000, keepNum = 1, keepDen = 2, multLabel = "2x" }, -- enchanted werewolf amulet
	[26182] = { mode = "slow_dur", durMs = 1800000, keepNum = 1, keepDen = 2, multLabel = "2x" }, -- collar of blue plasma
	[26183] = { mode = "slow_dur", durMs = 1800000, keepNum = 1, keepDen = 2, multLabel = "2x" }, -- collar of green plasma
	[26184] = { mode = "slow_dur", durMs = 1800000, keepNum = 1, keepDen = 2, multLabel = "2x" }, -- collar of red plasma
	[26186] = { mode = "slow_dur", durMs = 1800000, keepNum = 1, keepDen = 2, multLabel = "2x" }, -- ring of blue plasma
	[26188] = { mode = "slow_dur", durMs = 1800000, keepNum = 1, keepDen = 2, multLabel = "2x" }, -- ring of green plasma
	[26190] = { mode = "slow_dur", durMs = 1800000, keepNum = 1, keepDen = 2, multLabel = "2x" }, -- ring of red plasma
	[29057] = { mode = "slow_dur", durMs = 3600000, keepNum = 1, keepDen = 2, multLabel = "2x" }, -- diamond arrow (tempo)
	[29058] = { mode = "slow_dur", durMs = 3600000, keepNum = 1, keepDen = 2, multLabel = "2x" }, -- spectral bolt (tempo)
	[29060] = { mode = "slow_dur", durMs = 900000,  keepNum = 1, keepDen = 2, multLabel = "2x" }, -- wand of darkness

	-- === TIER 3: CARGAS PRESERVADAS POR CHANCE (gastam mais devagar sem quebrar PvP/bosses) ===
	[2197]  = { mode = "slow_charge", charges = 5,   savePct = 35 }, -- stone skin amulet
	[2164]  = { mode = "slow_charge", charges = 20,  savePct = 40 }, -- might ring
	[10219] = { mode = "slow_charge", charges = 5,   savePct = 50 }, -- sacred tree amulet
	[10220] = { mode = "slow_charge", charges = 5,   savePct = 50 }, -- leviathan's amulet
	[10221] = { mode = "slow_charge", charges = 5,   savePct = 50 }, -- shockwave amulet
	[18407] = { mode = "slow_charge", charges = 750, savePct = 50 }, -- prismatic necklace
	[2198]  = { mode = "slow_charge", charges = 50,  savePct = 60 }, -- elven amulet
	[15403] = { mode = "slow_charge", charges = 50,  savePct = 60 }, -- necklace of the deep
	[23554] = { mode = "slow_charge", charges = 20,  savePct = 60 }, -- glooth amulet
	[2161]  = { mode = "slow_charge", charges = 200, savePct = 65 }, -- strange talisman
	[2170]  = { mode = "slow_charge", charges = 200, savePct = 65 }, -- silver amulet
	[2201]  = { mode = "slow_charge", charges = 200, savePct = 65 }, -- dragon necklace
	[7887]  = { mode = "slow_charge", charges = 200, savePct = 65 }, -- terra amulet
	[7888]  = { mode = "slow_charge", charges = 200, savePct = 65 }, -- glacier amulet
	[7890]  = { mode = "slow_charge", charges = 200, savePct = 65 }, -- magma amulet

	-- === VARIANTES INATIVAS (apenas aviso no onLook; modo espelha a variante ativa) ===
	[2044]  = { hintOnly = true, mode = "infinite" },
	[2047]  = { hintOnly = true, mode = "infinite" },
	[2162]  = { hintOnly = true, mode = "infinite" },
	[2165]  = { hintOnly = true, mode = "infinite" },
	[2167]  = { hintOnly = true, mode = "slow_dur", multLabel = "2x" },
	[2168]  = { hintOnly = true, mode = "infinite" },
	[2169]  = { hintOnly = true, mode = "infinite" },
	[2209]  = { hintOnly = true, mode = "infinite" },
	[5813]  = { hintOnly = true, mode = "infinite" },
	[6132]  = { hintOnly = true, mode = "infinite" },
	[6300]  = { hintOnly = true, mode = "infinite" },
	[9933]  = { hintOnly = true, mode = "infinite" },
	[10310] = { hintOnly = true, mode = "infinite" },
	[18408] = { hintOnly = true, mode = "slow_dur", multLabel = "2x" },
	[24717] = { hintOnly = true, mode = "slow_dur", multLabel = "2x" },
	[26185] = { hintOnly = true, mode = "slow_dur", multLabel = "2x" },
	[26187] = { hintOnly = true, mode = "slow_dur", multLabel = "2x" },
	[26189] = { hintOnly = true, mode = "slow_dur", multLabel = "2x" },
	[26198] = { hintOnly = true, mode = "slow_dur", multLabel = "2x" },
	[26199] = { hintOnly = true, mode = "slow_dur", multLabel = "2x" },
	[26200] = { hintOnly = true, mode = "slow_dur", multLabel = "2x" }
}

for aliasId, baseId in pairs(SuperPromotions.AFFINITY_ALIASES) do
	if SuperPromotions.AFFINITY_ITEMS[baseId] then
		SuperPromotions.AFFINITY_ITEMS[aliasId] = SuperPromotions.AFFINITY_ITEMS[baseId]
	end
end

function SuperPromotions.resolveAffinityId(itemId)
	return SuperPromotions.AFFINITY_ALIASES[itemId] or itemId
end


local function getCombatState(pid)
	local st = SuperPromotions.combatState[pid]
	if not st then
		st = {
			cds = {},
			reflectCds = {},
			stacks = {},
			classRes = {},
			totemExpiresMs = 0,
			barrier = { amount = 0, untilMs = 0, durationMs = 4500 },
			potionFuryUntilMs = 0,
			potionFuryPct = 0,
			capBonusActive = false,
			capDodgeBonus = 0,
			lastActiveCombatMs = 0,
			lastSoulTickAt = 0,
			lastSigCheckMs = 0,
			hudPending = {},
			hudPendingOrder = {},
			hudFlushScheduled = false,
			hudFlushToken = 0,
			hudBatchCapable = false,
			lastHudEmit = {},
			combatWearCache = nil,
			hasCombatWear = nil,
			lastInfiniteWearMs = 0
		}
		SuperPromotions.combatState[pid] = st
	end
	if not st.lastSigCheckMs then
		st.lastSigCheckMs = 0
	end
	if not st.classRes then
		st.classRes = {}
	end
	if not st.reflectCds then
		st.reflectCds = {}
	end
	if not st.wearSnapshots then
		st.wearSnapshots = {}
	end
	if not st.hudPending then
		st.hudPending = {}
	end
	if not st.hudPendingOrder then
		st.hudPendingOrder = {}
	end
	if not st.lastHudEmit then
		st.lastHudEmit = {}
	end
	return st
end

local function applyWearSnapshotOnSlot(item, snap, spec, phase, nowMs, st)
	if spec.mode == "infinite" then
		if phase ~= "combat" and spec.durMs and snap.dur then
			local curDur = tonumber(item:getAttribute(ITEM_ATTRIBUTE_DURATION)) or 0
			if curDur < snap.dur then
				item:setAttribute(ITEM_ATTRIBUTE_DURATION, snap.dur)
			end
		end
		if spec.charges and snap.charges then
			local curChg = tonumber(item:getAttribute(ITEM_ATTRIBUTE_CHARGES)) or 0
			if curChg < snap.charges then
				item:setAttribute(ITEM_ATTRIBUTE_CHARGES, snap.charges)
			end
			st.lastInfiniteWearMs = nowMs
		end
	elseif spec.mode == "slow_dur" and phase == "tick" and spec.durMs then
		local curDur = tonumber(item:getAttribute(ITEM_ATTRIBUTE_DURATION)) or 0
		if curDur > 0 and snap.dur and curDur < snap.dur then
			snap.tick = (snap.tick or 0) + 1
			local keepNum = spec.keepNum or 1
			local keepDen = spec.keepDen or 2
			if ((snap.tick - 1) % keepDen) < keepNum then
				item:setAttribute(ITEM_ATTRIBUTE_DURATION, snap.dur)
			else
				snap.dur = curDur
			end
		elseif curDur > (snap.dur or 0) then
			snap.dur = curDur
		end
	elseif spec.mode == "slow_charge" and spec.charges then
		local curChg = tonumber(item:getAttribute(ITEM_ATTRIBUTE_CHARGES)) or 0
		if curChg > 0 and snap.charges and curChg < snap.charges then
			if math.random(1, 100) <= (spec.savePct or 0) then
				local restored = math.min(spec.charges, curChg + 1)
				item:setAttribute(ITEM_ATTRIBUTE_CHARGES, restored)
				snap.charges = restored
			else
				snap.charges = curChg
			end
		elseif curChg > (snap.charges or 0) then
			snap.charges = curChg
		end
	end
end

local function preserveAwakenedItemWear(player, st, phase)
	if not player or not st then
		return
	end
	if phase == "combat" and st.hasCombatWear ~= nil then
		if not st.hasCombatWear or not st.combatWearCache then
			return
		end
		local nowMs = os.mtime()
		local snaps = st.wearSnapshots
		for i = 1, #st.combatWearCache do
			local cached = st.combatWearCache[i]
			local spec = cached.spec
			if spec.mode ~= "infinite" or (nowMs - (st.lastInfiniteWearMs or 0)) >= 250 or (spec.charges and spec.charges <= 2) then
				local item = player:getSlotItem(cached.slot)
				if item and item:getId() == cached.id then
					local snap = snaps[cached.slot]
					if snap and snap.id == cached.id then
						applyWearSnapshotOnSlot(item, snap, spec, phase, nowMs, st)
					end
				end
			end
		end
		return
	end

	local vocId = player:getVocation():getId()
	if not getEffectiveClassInfo(player, vocId) then
		st.hasCombatWear = false
		st.combatWearCache = nil
		return
	end
	local nowMs = os.mtime()
	local snaps = st.wearSnapshots
	local combatCache = {}
	for slot = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
		local item = player:getSlotItem(slot)
		if not item then
			snaps[slot] = nil
		else
			local iid = item:getId()
			local spec = SuperPromotions.TEMPORARY_WEAR_ITEMS[iid]
			if not spec or spec.hintOnly then
				snaps[slot] = nil
			else
				local canonicalId = SuperPromotions.resolveAffinityId(iid)
				local entry = SuperPromotions.AFFINITY_ITEMS[canonicalId]
				local activeTier, affList = SuperPromotions.getEffectiveTierForPlayer(canonicalId, player, vocId, entry)
				local awakened = (activeTier ~= nil) and (#affList > 0)
				if not awakened then
					snaps[slot] = nil
				else
					local snap = snaps[slot]
					if not snap or snap.id ~= iid then
						snap = { id = iid, tick = 0 }
						if spec.durMs then
							local curDur = tonumber(item:getAttribute(ITEM_ATTRIBUTE_DURATION)) or 0
							if curDur <= 0 then
								curDur = spec.durMs
							end
							snap.dur = (spec.mode == "infinite") and math.max(curDur, 15000) or curDur
						end
						if spec.charges then
							local curChg = tonumber(item:getAttribute(ITEM_ATTRIBUTE_CHARGES)) or 0
							if curChg <= 0 then
								curChg = spec.charges
							end
							if spec.mode == "infinite" then
								snap.charges = math.min(spec.charges, math.max(curChg, 5))
							else
								snap.charges = curChg
							end
						end
						snaps[slot] = snap
					end

					if (spec.mode == "infinite" and spec.charges) or (spec.mode == "slow_charge" and spec.charges) then
						combatCache[#combatCache + 1] = { slot = slot, id = iid, spec = spec }
					end
					applyWearSnapshotOnSlot(item, snap, spec, phase, nowMs, st)
				end
			end
		end
	end
	st.combatWearCache = combatCache
	st.hasCombatWear = (#combatCache > 0)
end

local function clearAffinityConditions(player)
	player:removeCondition(CONDITION_ATTRIBUTES, SuperPromotions.AFFINITY_COND_ATTR)
	player:removeCondition(CONDITION_HASTE, SuperPromotions.AFFINITY_COND_HASTE)
	player:removeCondition(CONDITION_REGENERATION, SuperPromotions.AFFINITY_COND_REGEN)
	if player.setBagWeightReductionPct then
		player:setBagWeightReductionPct(0)
	end
	if player.setArmorPenPct then
		player:setArmorPenPct(0)
	end
end

local function clearTemporaryAffinityConditions(player)
	player:removeCondition(CONDITION_HASTE, SuperPromotions.AFFINITY_COND_TEMP_HASTE)
	player:removeCondition(CONDITION_ATTRIBUTES, SuperPromotions.AFFINITY_COND_TEMP_ATTR)
end

local function isOutsidePz(player)
	if not player or player:isRemoved() then
		return false
	end
	return player:getZone() ~= ZONE_PROTECTION
end

local function isPvpCombat(attacker, target)
	return attacker and target and attacker:isPlayer() and target:isPlayer()
end

local function isMonsterTarget(target)
	return target and target:isMonster() and not target:getMaster() and not target:isRemoved() and target:getHealth() > 0
end

local function safeCombatHealth(casterId, target, combatType, minDmg, maxDmg, effect, distEffect, originOverride, allowSuperImmunity)
	if not target or target:isRemoved() or target:getHealth() <= 0 then
		return false
	end
	local prevProc = SuperPromotions.procGuard
	local prevReflect = SuperPromotions.reflectGuard
	local prevDepth = SuperPromotions.reflectDepth or 0
	SuperPromotions.procGuard = true
	SuperPromotions.reflectGuard = true
	SuperPromotions.reflectDepth = prevDepth + 1
	local ok = pcall(doTargetCombatHealth, casterId, target, combatType, minDmg, maxDmg, effect, originOverride or ORIGIN_SPELL, allowSuperImmunity == true)
	SuperPromotions.procGuard = prevProc
	SuperPromotions.reflectGuard = prevReflect
	SuperPromotions.reflectDepth = prevDepth
	if ok and distEffect then
		local caster = Player(casterId)
		if caster and not caster:isRemoved() then
			local cPos = caster:getPosition()
			local tPos = target:getPosition()
			if cPos.z == tPos.z then
				cPos:sendDistanceEffect(tPos, distEffect)
			end
		end
	end
	return ok
end

local function safeReflectCombat(casterId, target, combatType, dmg, effect, distEffect)
	if not target or target:isRemoved() or target:getHealth() <= 0 or dmg <= 0 then
		return false
	end
	if SuperPromotions.reflectGuard or (SuperPromotions.reflectDepth or 0) > 0 then
		return false
	end
	return safeCombatHealth(casterId, target, combatType, -dmg, -dmg, effect, distEffect, ORIGIN_REFLECT or ORIGIN_NONE, false)
end

local function applyTempHaste(player, speedBonus, durationMs)
	if not player or player:isRemoved() or not speedBonus or speedBonus <= 0 then
		return
	end
	local haste = Condition(CONDITION_HASTE, SuperPromotions.AFFINITY_COND_TEMP_HASTE)
	haste:setParameter(CONDITION_PARAM_TICKS, durationMs or 9000)
	haste:setParameter(CONDITION_PARAM_SPEED, speedBonus * 2)
	player:addCondition(haste, true)
end

local function applyTempAttr(player, params, durationMs)
	if not player or player:isRemoved() or type(params) ~= "table" then
		return
	end
	local cond = Condition(CONDITION_ATTRIBUTES, SuperPromotions.AFFINITY_COND_TEMP_ATTR)
	cond:setParameter(CONDITION_PARAM_TICKS, durationMs or 4000)
	for k, v in pairs(params) do
		cond:setParameter(k, v)
	end
	player:addCondition(cond, true)
end

local function grantBarrier(player, amount, durationMs)
	if not player or player:isRemoved() or amount <= 0 then
		return 0
	end
	local caps = SuperPromotions.CAPS
	local maxAllowed = math.min(caps.barrierHardCap, math.max(100, math.floor(player:getMaxHealth() * (caps.barrierMaxPct / 100))))
	local pid = player:getId()
	local st = getCombatState(pid)
	local nowMs = os.mtime()
	local current = (st.barrier.untilMs >= nowMs) and st.barrier.amount or 0
	local nextAmt = math.min(maxAllowed, current + math.floor(amount))
	if nextAmt <= current and st.barrier.untilMs >= nowMs then
		return 0
	end
	local durMs = durationMs or 4500
	st.barrier.amount = nextAmt
	st.barrier.untilMs = nowMs + durMs
	st.barrier.durationMs = durMs
	sendAffinityHudBuff(player, {
		k = "barrier",
		name = "Barreira de Absorção",
		info = nextAmt .. " HP",
		dur = durMs,
		val = nextAmt,
		cat = "def"
	})
	return nextAmt
end

function SuperPromotions.grantBarrier(player, amount, durationMs)
	return grantBarrier(player, amount, durationMs)
end

function SuperPromotions.sendClassBuffHud(player, evt)
	return sendAffinityHudBuff(player, evt)
end

function SuperPromotions.getClassResource(player, key)
	if not player or not key then
		return 0
	end
	local st = getCombatState(player:getId())
	local entry = st.classRes and st.classRes[key]
	if not entry or entry.expiresMs < os.mtime() then
		return 0
	end
	return entry.count or 0
end

function SuperPromotions.addClassResource(player, key, delta, maxVal, durationMs, hudName, cat)
	if not player or not key then
		return 0
	end
	local st = getCombatState(player:getId())
	local nowMs = os.mtime()
	local entry = st.classRes[key]
	local cur = (entry and entry.expiresMs >= nowMs) and (entry.count or 0) or 0
	local nextVal = math.max(0, math.min(maxVal or 5, cur + (delta or 1)))
	local dur = durationMs or 14000
	st.classRes[key] = { count = nextVal, expiresMs = nowMs + dur, durationMs = dur, name = hudName, maxVal = maxVal or 5, cat = cat or "charge" }
	if hudName then
		sendAffinityHudBuff(player, {
			k = "cls:" .. key,
			name = hudName,
			info = string.format("%d/%d", nextVal, maxVal or 5),
			dur = dur,
			stacks = nextVal,
			maxStacks = maxVal or 5,
			cat = cat or "charge"
		})
	end
	return nextVal
end

function SuperPromotions.consumeClassResource(player, key)
	if not player or not key then
		return 0
	end
	local st = getCombatState(player:getId())
	local nowMs = os.mtime()
	local entry = st.classRes[key]
	local cur = (entry and entry.expiresMs >= nowMs) and (entry.count or 0) or 0
	st.classRes[key] = nil
	sendAffinityHudBuff(player, { k = "cls:" .. key, name = (entry and entry.name) or key, dur = 0, rem = 0, cat = (entry and entry.cat) or "charge" })
	return cur
end

function SuperPromotions.consumeHpSacrifice(player, pctCurrentHp, minRemainPctMaxHp)
	if not player or player:isRemoved() then
		return 0
	end
	local curHp = player:getHealth()
	local maxHp = math.max(1, player:getMaxHealth())
	local floorHp = math.floor(maxHp * ((minRemainPctMaxHp or 25) / 100))
	if curHp <= floorHp then
		return 0
	end
	local cost = math.floor(curHp * ((pctCurrentHp or 5) / 100))
	cost = math.min(cost, curHp - floorHp)
	if cost > 0 then
		player:addHealth(-cost)
	end
	return cost
end

function SuperPromotions.addSeraphSeal(player, target, durationSec)
	if not player or not target or target == player or target:isRemoved() then
		return 0
	end
	local tid = target:getId()
	local pid = player:getId()
	local now = os.time()
	local nowMs = os.mtime()
	local cur = SuperPromotions.activeMarks[tid]
	local stacks = (cur and cur.kind == "seraph" and cur.untilTs >= now) and (cur.stacks or 1) or 0
	stacks = math.min(3, stacks + 1)
	SuperPromotions.activeMarks[tid] = { kind = "seraph", pct = 4 * stacks, stacks = stacks, untilTs = now + (durationSec or 6), ownerId = pid }
	target:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
	sendAffinityHudBuff(player, { k = "cls:seraph", name = "Selo Seráfico", info = string.format("%d/3 Selos", stacks), dur = (durationSec or 6) * 1000, stacks = stacks, maxStacks = 3, cat = "off" })
	if stacks == 3 and isOutsidePz(player) then
		local st = getCombatState(pid)
		if (st.cds["cls_seraph_rain"] or 0) <= nowMs then
			st.cds["cls_seraph_rain"] = nowMs + 2500
			local dist = player:getEffectiveSkillLevel(SKILL_DISTANCE)
			local ml = player:getMagicLevel()
			local rainDmg = math.min(420, math.max(90, math.floor(45 + dist * 1.6 + ml * 1.9)))
			if target:isPlayer() then
				rainDmg = math.max(1, math.floor(rainDmg * 0.5))
			end
			safeCombatHealth(pid, target, COMBAT_HOLYDAMAGE, -rainDmg, -rainDmg, CONST_ME_SERAPH_SMITE, nil, ORIGIN_SPELL, true)
			local hAmt = math.min(240, math.max(50, math.floor(player:getMaxHealth() * 0.03)))
			player:addHealth(hAmt)
			sendAffinityHudBuff(player, { k = "cls:seraph_rain", name = "Cadência Seráfica", info = "+" .. rainDmg .. " Holy", dur = 2500, cat = "off" })
		end
	end
	return stacks
end

function SuperPromotions.consumeSeraphSeals(target)
	if not target then
		return 0
	end
	local tid = target:getId()
	local cur = SuperPromotions.activeMarks[tid]
	if cur and cur.kind == "seraph" and cur.untilTs >= os.time() then
		local stacks = cur.stacks or 1
		SuperPromotions.activeMarks[tid] = nil
		return stacks
	end
	return 0
end

function SuperPromotions.pulseTemplarAura(player, radius, barrierPct, healBase)
	if not player or player:isRemoved() then
		return 0
	end
	local pos = player:getPosition()
	local r = radius or 3
	local specs = Game.getSpectators(pos, false, true, r, r, r, r)
	if not specs then
		return 0
	end
	local count = 0
	local party = player:getParty()
	for i = 1, #specs do
		local ally = specs[i]
		if ally and ally:isPlayer() and (ally == player or (party and ally:getParty() == party)) then
			if ally ~= player then
				local bAmt = math.max(80, math.floor(ally:getMaxHealth() * ((barrierPct or 4) / 100)))
				if SuperPromotions.isSuperPromoted(ally) then
					grantBarrier(ally, bAmt, 4000)
				end
				if healBase and healBase > 0 then
					ally:addHealth(healBase)
				end
				ally:getPosition():sendMagicEffect(CONST_ME_IRON_AEGIS)
				count = count + 1
			end
		end
	end
	return count
end

function SuperPromotions.pullMonstersToCenter(player, centerPos, radius, maxPull)
	if not player or not centerPos then
		return 0
	end
	local centerTile = Tile(centerPos)
	if not centerTile or centerTile:hasFlag(TILESTATE_PROTECTIONZONE) then
		return 0
	end
	local r = radius or 2
	local specs = Game.getSpectators(centerPos, false, false, r, r, r, r)
	if not specs then
		return 0
	end
	local playerPos = player:getPosition()
	local pulled = 0
	for i = 1, #specs do
		if pulled >= (maxPull or 6) then
			break
		end
		local mob = specs[i]
		if mob and mob:isMonster() and not mob:getMaster() and not mob:isRemoved() then
			local mPos = mob:getPosition()
			local mType = mob:getType()
			local isBoss = mType and (mType:isBoss() or mob:getMaxHealth() >= 25000)
			if not isBoss and mPos.z == centerPos.z then
				local dist = mPos:getDistance(centerPos)
				if dist >= 2 and dist <= r then
					local dx = (centerPos.x > mPos.x) and 1 or ((centerPos.x < mPos.x) and -1 or 0)
					local dy = (centerPos.y > mPos.y) and 1 or ((centerPos.y < mPos.y) and -1 or 0)
					local stepPos = Position(mPos.x + dx, mPos.y + dy, mPos.z)
					local stepTile = Tile(stepPos)
					if stepTile and not stepTile:hasFlag(TILESTATE_PROTECTIONZONE) and not stepTile:hasFlag(TILESTATE_BLOCKSOLID) and not stepTile:getTopCreature() and playerPos:isSightClear(stepPos, true) then
						mob:teleportTo(stepPos, true)
						stepPos:sendMagicEffect(CONST_ME_PURPLESMOKE)
						pulled = pulled + 1
					end
				end
			end
		end
	end
	return pulled
end

function SuperPromotions.getEquippedWeaponAttack(player)
	if not player then
		return 40
	end
	local bestAtk = 0
	local usesAmmo = false
	local ammoItem = player:getSlotItem(CONST_SLOT_AMMO)
	local ammoAtk = 0
	if ammoItem then
		local aType = ammoItem:getType()
		if aType and aType:getWeaponType() == WEAPON_AMMO then
			ammoAtk = math.max(0, aType:getAttack() or 0) + math.max(0, aType:getElementDamage() or 0)
		end
	end
	local slots = {CONST_SLOT_LEFT, CONST_SLOT_RIGHT}
	for i = 1, #slots do
		local it = player:getSlotItem(slots[i])
		if it then
			local iType = it:getType()
			local wType = iType:getWeaponType()
			if wType ~= WEAPON_NONE and wType ~= WEAPON_SHIELD and wType ~= WEAPON_AMMO then
				local atk = math.max(0, iType:getAttack() or 0) + math.max(0, iType:getElementDamage() or 0)
				if wType == WEAPON_DISTANCE and iType.getAmmoType and iType:getAmmoType() ~= 0 then
					usesAmmo = true
					atk = atk + ((ammoAtk > 0) and ammoAtk or 35)
				end
				if atk > bestAtk then
					bestAtk = atk
				end
			end
		end
	end
	if bestAtk == 0 and ammoAtk > 0 and usesAmmo then
		bestAtk = ammoAtk
	end
	bestAtk = (bestAtk > 0) and bestAtk or 40
	return math.min(85, bestAtk)
end

function SuperPromotions.getEquippedShieldDefense(player)
	if not player then
		return 30
	end
	local bestDef = 0
	local slots = {CONST_SLOT_LEFT, CONST_SLOT_RIGHT}
	for i = 1, #slots do
		local it = player:getSlotItem(slots[i])
		if it then
			local iType = it:getType()
			if iType:getWeaponType() == WEAPON_SHIELD then
				local def = math.max(0, iType:getDefense() or 0) + math.max(0, iType:getExtraDefense() or 0)
				if def > bestDef then
					bestDef = def
				end
			end
		end
	end
	return math.min(55, (bestDef > 0) and bestDef or 30)
end

function SuperPromotions.getIronBastionSkill(player)
	if not player then
		return 10
	end
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local hasShield = false
	local slots = {CONST_SLOT_LEFT, CONST_SLOT_RIGHT}
	for i = 1, #slots do
		local it = player:getSlotItem(slots[i])
		if it and it:getType():getWeaponType() == WEAPON_SHIELD then
			hasShield = true
			break
		end
	end
	if hasShield then
		return shieldSkill + math.floor(distSkill * 0.25)
	end
	return math.max(shieldSkill, math.floor(distSkill * 0.72))
end

function SuperPromotions.safeSecondaryCombat(casterId, target, combatType, minDmg, maxDmg, effect, allowSuperImmunity)
	if not target or target:isRemoved() then
		return false
	end
	local mn = math.max(1, math.floor(minDmg))
	local mx = math.max(mn, math.floor(maxDmg))
	if target:isPlayer() then
		mn = math.max(1, math.floor(mn * 0.5))
		mx = math.max(mn, math.floor(mx * 0.5))
	end
	local prevProc = SuperPromotions.procGuard
	local prevReflect = SuperPromotions.reflectGuard
	SuperPromotions.procGuard = true
	SuperPromotions.reflectGuard = true
	local ok = doTargetCombatHealth(casterId, target, combatType, -mn, -mx, effect or CONST_ME_NONE, ORIGIN_SPELL, allowSuperImmunity == true)
	SuperPromotions.procGuard = prevProc
	SuperPromotions.reflectGuard = prevReflect
	return ok
end

function SuperPromotions.pullMonstersToPlayer(player, radius, maxPull)
	if not player then
		return 0
	end
	return SuperPromotions.pullMonstersToCenter(player, player:getPosition(), radius or 3, maxPull or 5)
end

local SP_CIRCLE2X2_AREA = createCombatArea({
	{0, 1, 1, 1, 0},
	{1, 1, 1, 1, 1},
	{1, 1, 3, 1, 1},
	{1, 1, 1, 1, 1},
	{0, 1, 1, 1, 0}
})
local emberArea = SP_CIRCLE2X2_AREA
local function pulseEmberGround(playerId, centerPos, pulsesLeft)
	local player = Player(playerId)
	if not player or player:isRemoved() then
		return
	end
	local tile = Tile(centerPos)
	if not tile or tile:hasFlag(TILESTATE_PROTECTIONZONE) then
		return
	end
	local ml = player:getMagicLevel()
	local dmg = math.min(440, math.max(55, math.floor(40 + ml * 1.45)))
	local prevProc = SuperPromotions.procGuard
	local prevReflect = SuperPromotions.reflectGuard
	SuperPromotions.procGuard = true
	SuperPromotions.reflectGuard = true
	pcall(doAreaCombatHealth, playerId, COMBAT_FIREDAMAGE, centerPos, emberArea, -dmg, -math.floor(dmg * 1.15), CONST_ME_EMBER_VORTEX or CONST_ME_FIREAREA, ORIGIN_SPELL, true)
	SuperPromotions.procGuard = prevProc
	SuperPromotions.reflectGuard = prevReflect
	if pulsesLeft > 1 then
		addEvent(pulseEmberGround, 900, playerId, centerPos, pulsesLeft - 1)
	end
end

function SuperPromotions.spawnEmberGround(player, centerPos)
	if not player or player:isRemoved() or not centerPos then
		return false
	end
	local pid = player:getId()
	local st = getCombatState(pid)
	local nowMs = os.mtime()
	if (st.cds["cls_ember_ground"] or 0) > nowMs then
		return false
	end
	local tile = Tile(centerPos)
	if not tile or tile:hasFlag(TILESTATE_PROTECTIONZONE) then
		return false
	end
	st.cds["cls_ember_ground"] = nowMs + 6000
	sendAffinityHudBuff(player, { k = "cls:ember_ground", name = "Solo em Brasas", info = "Forja Incandescente", dur = 2800, cat = "off" })
	addEvent(pulseEmberGround, 250, pid, centerPos, 3)
	return true
end

function SuperPromotions.triggerVoltChain(player, primaryTarget, baseDmg)
	if not player or player:isRemoved() or not primaryTarget or primaryTarget:isRemoved() then
		return 0
	end
	if not isOutsidePz(player) or SuperPromotions.procGuard then
		return 0
	end
	local pid = player:getId()
	local st = getCombatState(pid)
	local nowMs = os.mtime()
	if (st.cds["cls_volt_chain"] or 0) > nowMs then
		return 0
	end
	st.cds["cls_volt_chain"] = nowMs + 1800
	local isPvP = primaryTarget:isPlayer()
	local ml = player:getMagicLevel()
	local maxJumps = isPvP and 1 or 3
	local capBase = isPvP and 210 or 460
	local startDmg = math.min(capBase, math.max(50, math.floor((baseDmg or (ml * 2.6 + 65)) * (isPvP and 0.5 or 1.0))))
	local tPos = primaryTarget:getPosition()
	local specs = Game.getSpectators(tPos, false, false, 3, 3, 3, 3)
	if not specs then
		return 0
	end
	local prevPos = tPos
	local jumps = 0
	local decay = {0.72, 0.54, 0.40}
	local primaryId = primaryTarget:getId()
	for i = 1, #specs do
		if jumps >= maxJumps then
			break
		end
		local cand = specs[i]
		if cand and cand:getId() ~= primaryId and cand:getId() ~= pid and not cand:isRemoved() and cand:getHealth() > 0 then
			local valid = (isPvP and cand:isPlayer() and cand:getTile() and not cand:getTile():hasFlag(TILESTATE_PROTECTIONZONE))
				or (not isPvP and isMonsterTarget(cand))
			if valid then
				jumps = jumps + 1
				local jDmg = math.max(15, math.floor(startDmg * decay[jumps]))
				local cPos = cand:getPosition()
				if prevPos.z == cPos.z then
					prevPos:sendDistanceEffect(cPos, CONST_ANI_VOLT_BOLT or CONST_ANI_ENERGY)
				end
				safeCombatHealth(pid, cand, COMBAT_ENERGYDAMAGE, -jDmg, -jDmg, CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT, nil, ORIGIN_REFLECT or ORIGIN_SPELL, true)
				prevPos = cPos
			end
		end
	end
	if jumps > 0 then
		sendAffinityHudBuff(player, { k = "cls:volt_chain", name = "Arco em Cadeia", info = jumps .. " Saltos", dur = 1800, cat = "off" })
	end
	return jumps
end

local bastionWaveArea = SP_CIRCLE2X2_AREA
function SuperPromotions.triggerBastionConcussion(player, centerPos)
	if not player or player:isRemoved() or not isOutsidePz(player) or SuperPromotions.procGuard then
		return false
	end
	local pid = player:getId()
	local st = getCombatState(pid)
	local nowMs = os.mtime()
	if (st.cds["cls_bastion_wave"] or 0) > nowMs then
		return false
	end
	local stacks = SuperPromotions.getClassResource(player, "bastion")
	if stacks < 3 then
		return false
	end
	local pos = centerPos or player:getPosition()
	local tile = Tile(pos)
	if not tile or tile:hasFlag(TILESTATE_PROTECTIONZONE) then
		return false
	end
	st.cds["cls_bastion_wave"] = nowMs + 2200
	SuperPromotions.addClassResource(player, "bastion", -1, 4, 15000, "Carga de Bastião", "charge")
	local bSkill = SuperPromotions.getIronBastionSkill(player)
	local sDef = SuperPromotions.getEquippedShieldDefense(player)
	local dmg = math.min(520, math.max(90, math.floor(45 + bSkill * 2.1 + sDef * 2.6)))
	local prevProc = SuperPromotions.procGuard
	local prevReflect = SuperPromotions.reflectGuard
	SuperPromotions.procGuard = true
	SuperPromotions.reflectGuard = true
	pcall(doAreaCombatHealth, pid, COMBAT_PHYSICALDAMAGE, pos, bastionWaveArea, -dmg, -math.floor(dmg * 1.15), CONST_ME_BASTION_WAVE or CONST_ME_GROUNDSHAKER, ORIGIN_REFLECT or ORIGIN_NONE, true)
	SuperPromotions.procGuard = prevProc
	SuperPromotions.reflectGuard = prevReflect
	sendAffinityHudBuff(player, { k = "cls:bastion_wave", name = "Onda de Concussão", info = dmg .. " Área", dur = 2200, cat = "def" })
	return true
end

function SuperPromotions.addCrystalStack(player, target, gain, durationSec)
	if not player or not target or target == player or target:isRemoved() then
		return 0
	end
	local tid = target:getId()
	local now = os.time()
	local cur = SuperPromotions.activeMarks[tid]
	local curStacks = (cur and cur.kind == "crystal" and cur.untilTs >= now) and (cur.stacks or 1) or 0
	local nextStacks = math.min(3, curStacks + (gain or 1))
	SuperPromotions.activeMarks[tid] = {
		kind = "crystal",
		pct = 4 + (nextStacks * 3),
		stacks = nextStacks,
		untilTs = now + (durationSec or 6)
	}
	if nextStacks >= 3 and target:isMonster() and not target:getMaster() then
		local st = getCombatState(player:getId())
		local nowMs = os.mtime()
		if (st.cds["cls_crystal_auto"] or 0) <= nowMs then
			st.cds["cls_crystal_auto"] = nowMs + 2000
			SuperPromotions.activeMarks[tid] = nil
			local ml = player:getMagicLevel()
			local lvl = player:getLevel()
			local sMin = math.floor((lvl / 5) + (ml * 2.6) + 65)
			local sMax = math.floor((lvl / 5) + (ml * 3.6) + 95)
			local tPos = target:getPosition()
			local prevProc = SuperPromotions.procGuard
			local prevReflect = SuperPromotions.reflectGuard
			SuperPromotions.procGuard = true
			SuperPromotions.reflectGuard = true
			doAreaCombatHealth(player:getId(), COMBAT_ICEDAMAGE, tPos, SP_CIRCLE2X2_AREA, -sMin, -sMax, CONST_ME_CRYSTAL_SHATTER, ORIGIN_SPELL, true)
			SuperPromotions.procGuard = prevProc
			SuperPromotions.reflectGuard = prevReflect
			player:addMana(70)
			sendAffinityHudBuff(player, { k = "cls:shatter", name = "Estilhaço Cinético", info = "+70 MP", dur = 2000, cat = "util" })
			return 0
		end
	end
	return nextStacks
end

function SuperPromotions.detonateCrystal(player, target)
	if not target then return 0 end
	local tid = target:getId()
	local cur = SuperPromotions.activeMarks[tid]
	if cur and cur.kind == "crystal" and cur.untilTs >= os.time() then
		local s = cur.stacks or 1
		SuperPromotions.activeMarks[tid] = nil
		return s
	end
	return 0
end

local function getScaleStatValue(player, scaleStat)
	if not player then
		return 0
	end
	if scaleStat == "ml" then
		return player:getMagicLevel()
	elseif scaleStat == "distance" then
		return player:getEffectiveSkillLevel(SKILL_DISTANCE)
	elseif scaleStat == "shielding" then
		return player:getEffectiveSkillLevel(SKILL_SHIELD)
	elseif scaleStat == "fist" then
		return player:getEffectiveSkillLevel(SKILL_FIST)
	elseif scaleStat == "melee" then
		return math.max(
			player:getEffectiveSkillLevel(SKILL_SWORD),
			player:getEffectiveSkillLevel(SKILL_AXE),
			player:getEffectiveSkillLevel(SKILL_CLUB)
		)
	elseif scaleStat == "sword" then
		return player:getEffectiveSkillLevel(SKILL_SWORD)
	elseif scaleStat == "axe" then
		return player:getEffectiveSkillLevel(SKILL_AXE)
	elseif scaleStat == "club" then
		return player:getEffectiveSkillLevel(SKILL_CLUB)
	elseif scaleStat == "maxhp" then
		return math.floor(player:getMaxHealth() / 40)
	end
	return player:getLevel()
end

local function addStatNumeric(acc, s, key, maxCap)
	if s[key] and s[key] ~= 0 then
		local val = acc[key] + s[key]
		if maxCap then
			val = math.min(maxCap, val)
		end
		acc[key] = val
	end
end

local function accumulateEquipStats(acc, s)
	if not s then
		return
	end
	local caps = SuperPromotions.CAPS
	addStatNumeric(acc, s, "ml", caps.mlMax)
	if s.melee then
		acc.sword = math.min(caps.skillMax, acc.sword + s.melee)
		acc.axe = math.min(caps.skillMax, acc.axe + s.melee)
		acc.club = math.min(caps.skillMax, acc.club + s.melee)
	end
	addStatNumeric(acc, s, "sword", caps.skillMax)
	addStatNumeric(acc, s, "axe", caps.skillMax)
	addStatNumeric(acc, s, "club", caps.skillMax)
	addStatNumeric(acc, s, "distance", caps.skillMax)
	addStatNumeric(acc, s, "shielding", caps.skillMax)
	addStatNumeric(acc, s, "fist", caps.skillMax)
	addStatNumeric(acc, s, "maxHp", caps.maxHpMax)
	addStatNumeric(acc, s, "maxMana", caps.maxManaMax)
	addStatNumeric(acc, s, "hpRegen", caps.hpRegenMax)
	addStatNumeric(acc, s, "manaRegen", caps.manaRegenMax)
	addStatNumeric(acc, s, "soulRegen", caps.soulRegenMax)

	addStatNumeric(acc, s, "critChance", caps.critChanceMax)
	addStatNumeric(acc, s, "critDamage", caps.critDamageMax)
	addStatNumeric(acc, s, "lifeLeech", caps.lifeLeechMax)
	addStatNumeric(acc, s, "manaLeech", caps.manaLeechMax)
	addStatNumeric(acc, s, "speed", caps.speedMax)
	addStatNumeric(acc, s, "firePct", caps.elementalMax)
	addStatNumeric(acc, s, "energyPct", caps.elementalMax)
	addStatNumeric(acc, s, "deathPct", caps.elementalMax)
	addStatNumeric(acc, s, "earthPct", caps.elementalMax)
	addStatNumeric(acc, s, "icePct", caps.elementalMax)
	addStatNumeric(acc, s, "holyPct", caps.elementalMax)
	addStatNumeric(acc, s, "physicalPct", caps.elementalMax)
	addStatNumeric(acc, s, "healAmpPct", caps.healAmpMax)
	addStatNumeric(acc, s, "holyProcPct", caps.holyProcMax)
	addStatNumeric(acc, s, "siphonManaPct", caps.siphonManaMax)
	addStatNumeric(acc, s, "executePct", caps.executeMax)
	addStatNumeric(acc, s, "reductionPct", caps.reductionEquipMax)
	addStatNumeric(acc, s, "lowHpDefPct", caps.lowHpDefMax)
	addStatNumeric(acc, s, "boxDefPct", caps.boxDefMax)
	addStatNumeric(acc, s, "manaShieldEffPct", caps.manaShieldEffMax)
	addStatNumeric(acc, s, "reflectPct", caps.reflectMax)
	addStatNumeric(acc, s, "dodgePct", caps.dodgeMax)
	addStatNumeric(acc, s, "armorPenPct", caps.armorPenMax)
	addStatNumeric(acc, s, "bagWeightReductionPct", caps.bagWeightMax)
	addStatNumeric(acc, s, "potionAmpPct", caps.potionAmpMax)

	addStatNumeric(acc, s, "dotAmpPct", caps.dotAmpMax)
	addStatNumeric(acc, s, "ccAmpPct", caps.ccAmpMax)
	addStatNumeric(acc, s, "highManaDmgPct", caps.highManaDmgMax)
	addStatNumeric(acc, s, "lowHpOffPct", caps.lowHpOffMax)
	addStatNumeric(acc, s, "sniperPct", caps.sniperMax)
	addStatNumeric(acc, s, "closeRangePct", caps.closeRangeMax)
	addStatNumeric(acc, s, "berserkTakenPct", caps.berserkTakenMax)

	addStatNumeric(acc, s, "fireResPct", caps.elemResMax)
	addStatNumeric(acc, s, "iceResPct", caps.elemResMax)
	addStatNumeric(acc, s, "energyResPct", caps.elemResMax)
	addStatNumeric(acc, s, "earthResPct", caps.elemResMax)
	addStatNumeric(acc, s, "deathResPct", caps.elemResMax)
	addStatNumeric(acc, s, "holyResPct", caps.elemResMax)
	addStatNumeric(acc, s, "physResPct", caps.elemResMax)

	if s.capSpeedThreshold and s.capSpeedThreshold > 0 then
		if acc.capSpeedThreshold == 0 or s.capSpeedThreshold < acc.capSpeedThreshold then
			acc.capSpeedThreshold = s.capSpeedThreshold
		end
		acc.capSpeedBonus = math.min(20, acc.capSpeedBonus + (s.capSpeedBonus or 0))
		acc.capDodgeBonus = math.min(4, acc.capDodgeBonus + (s.capDodgeBonus or 0))
	end
	if s.killHealHp then acc.killHealHp = math.min(500, acc.killHealHp + s.killHealHp) end
	if s.killHealMana then acc.killHealMana = math.min(350, acc.killHealMana + s.killHealMana) end
	if s.killHasteSpeed then acc.killHasteSpeed = math.min(35, acc.killHasteSpeed + s.killHasteSpeed) end
	if s.killSoulChance then acc.killSoulChance = math.min(50, acc.killSoulChance + s.killSoulChance) end

	if s.potionExtraMana then acc.potionExtraMana = math.min(350, acc.potionExtraMana + s.potionExtraMana) end
	if s.potionExtraHp then acc.potionExtraHp = math.min(550, acc.potionExtraHp + s.potionExtraHp) end
	if s.potionSpeed then acc.potionSpeed = math.min(30, acc.potionSpeed + s.potionSpeed) end
	if s.potionCleanse then acc.potionCleanse = true end
	if s.potionBarrierPct then acc.potionBarrierPct = math.min(10, acc.potionBarrierPct + s.potionBarrierPct) end
	if s.potionFuryPct then acc.potionFuryPct = math.min(10, acc.potionFuryPct + s.potionFuryPct) end

	if s.bleedChance then
		acc.bleedChance = math.min(35, acc.bleedChance + s.bleedChance)
		acc.bleedDmg = math.max(acc.bleedDmg, s.bleedDmg or 60)
	end
	if s.burnChance then
		acc.burnChance = math.min(35, acc.burnChance + s.burnChance)
		acc.burnDmg = math.max(acc.burnDmg, s.burnDmg or 55)
	end
	if s.poisonChance then
		acc.poisonChance = math.min(35, acc.poisonChance + s.poisonChance)
		acc.poisonDmg = math.max(acc.poisonDmg, s.poisonDmg or 55)
	end
	if s.curseChance then
		acc.curseChance = math.min(35, acc.curseChance + s.curseChance)
		acc.curseDmg = math.max(acc.curseDmg, s.curseDmg or 60)
	end
	if s.frostSlowChance then
		acc.frostSlowChance = math.min(35, acc.frostSlowChance + s.frostSlowChance)
		acc.frostSlowPct = math.max(acc.frostSlowPct, s.frostSlowPct or 28)
	end
	if s.chainShockChance then
		acc.chainShockChance = math.min(30, acc.chainShockChance + s.chainShockChance)
		acc.chainShockDmg = math.max(acc.chainShockDmg, s.chainShockDmg or 60)
	end
end

local function applyClassPassives(acc, pStats)
	if not pStats then
		return
	end
	local caps = SuperPromotions.CAPS
	if pStats.firePct then acc.firePct = acc.firePct + pStats.firePct end
	if pStats.energyPct then acc.energyPct = acc.energyPct + pStats.energyPct end
	if pStats.deathPct then acc.deathPct = acc.deathPct + pStats.deathPct end
	if pStats.earthPct then acc.earthPct = acc.earthPct + pStats.earthPct end
	if pStats.icePct then acc.icePct = acc.icePct + pStats.icePct end
	if pStats.holyPct then acc.holyPct = acc.holyPct + pStats.holyPct end
	if pStats.healAmpPct then acc.healAmpPct = acc.healAmpPct + pStats.healAmpPct end
	if pStats.holyProcPct then acc.holyProcPct = acc.holyProcPct + pStats.holyProcPct end
	if pStats.siphonManaPct then acc.siphonManaPct = acc.siphonManaPct + pStats.siphonManaPct end
	if pStats.executePct then acc.executePct = acc.executePct + pStats.executePct end
	if pStats.critChance then acc.critChance = math.min(caps.critChanceMax, acc.critChance + pStats.critChance) end
	if pStats.critDamage then acc.critDamage = math.min(caps.critDamageMax, acc.critDamage + pStats.critDamage) end
	if pStats.dotAmpPct then acc.dotAmpPct = math.min(caps.dotAmpMax, acc.dotAmpPct + pStats.dotAmpPct) end
	if pStats.ccAmpPct then acc.ccAmpPct = math.min(caps.ccAmpMax, acc.ccAmpPct + pStats.ccAmpPct) end
	if pStats.manaShieldEffPct then acc.manaShieldEffPct = math.min(caps.manaShieldEffMax, acc.manaShieldEffPct + pStats.manaShieldEffPct) end
	if pStats.lifeLeech then acc.lifeLeech = math.min(caps.lifeLeechMax, acc.lifeLeech + pStats.lifeLeech) end
	if pStats.speed then acc.speed = math.min(caps.speedMax, acc.speed + pStats.speed) end
	if pStats.reductionPct then
		acc.reductionPct = math.min(caps.reductionEquipMax, acc.reductionPct + pStats.reductionPct)
	end
	if pStats.reflectPct then
		acc.reflectPct = math.min(caps.reflectMax, acc.reflectPct + pStats.reflectPct)
	end
	if pStats.armorPenPct then
		acc.armorPenPct = math.min(caps.armorPenMax, acc.armorPenPct + pStats.armorPenPct)
	end
	if pStats.fist then
		acc.fist = math.min(caps.skillMax, acc.fist + pStats.fist)
	end
end

local function applyDynamicHaste(player, acc, st, emitCapEvent)
	local totalSpeed = acc.speed
	local capActive = false
	local capDodge = 0
	if acc.capSpeedThreshold > 0 then
		local freeOz = math.floor((player:getFreeCapacity() or 0) / 100)
		if freeOz >= acc.capSpeedThreshold then
			capActive = true
			totalSpeed = math.min(SuperPromotions.CAPS.speedMax, totalSpeed + acc.capSpeedBonus)
			capDodge = acc.capDodgeBonus
		end
	end
	local prevCapActive = st.capBonusActive
	st.capBonusActive = capActive
	st.capDodgeBonus = capDodge
	if emitCapEvent and prevCapActive ~= capActive and SuperPromotions.isSuperPromoted(player) then
		sendHudOpcode(player, {
			t = "c",
			capActive = capActive,
			capSpeedBonus = capActive and acc.capSpeedBonus or 0,
			capDodgeBonus = capActive and acc.capDodgeBonus or 0
		})
	end

	player:removeCondition(CONDITION_HASTE, SuperPromotions.AFFINITY_COND_HASTE)
	if totalSpeed > 0 then
		local haste = Condition(CONDITION_HASTE, SuperPromotions.AFFINITY_COND_HASTE)
		haste:setParameter(CONDITION_PARAM_TICKS, -1)
		haste:setParameter(CONDITION_PARAM_SPEED, totalSpeed * 2)
		player:addCondition(haste, true)
	end
end

local HUD_STAT_KEYS = {
	"ml", "sword", "axe", "club", "distance", "shielding", "fist",
	"maxHp", "maxMana", "critChance", "critDamage",
	"lifeLeech", "manaLeech", "speed", "hpRegen", "manaRegen", "soulRegen",
	"firePct", "energyPct", "deathPct", "earthPct", "icePct", "holyPct", "physicalPct",
	"healAmpPct", "holyProcPct", "reductionPct", "executePct",
	"reflectPct", "siphonManaPct",
	"armorPenPct", "bagWeightReductionPct", "potionAmpPct",
	"dodgePct", "lowHpDefPct", "boxDefPct", "manaShieldEffPct",
	"dotAmpPct", "ccAmpPct", "highManaDmgPct", "lowHpOffPct",
	"sniperPct", "closeRangePct", "berserkTakenPct",
	"fireResPct", "iceResPct", "energyResPct", "earthResPct", "deathResPct", "holyResPct", "physResPct",
	"capSpeedThreshold", "capSpeedBonus", "capDodgeBonus",
	"killHealHp", "killHealMana", "killHasteSpeed", "killSoulChance",
	"potionExtraMana", "potionExtraHp", "potionSpeed", "potionBarrierPct", "potionFuryPct",
	"bleedChance", "burnChance", "poisonChance", "curseChance", "frostSlowChance", "chainShockChance"
}

local function getMechMeta(stats, m)
	if stats and stats.mechMeta and m then
		return stats.mechMeta[m]
	end
	return nil
end

local function getVocTierClientMap(vocId, isTheOthers)
	local cacheKey = isTheOthers and 24 or tonumber(vocId) or 0
	if vocTierClientMapCache[cacheKey] then
		return vocTierClientMapCache[cacheKey]
	end
	local t1, t2, t3 = {}, {}, {}
	local seenByTier = { [1] = {}, [2] = {}, [3] = {} }
	for sid, entry in pairs(SuperPromotions.AFFINITY_ITEMS) do
		if type(entry) == "table" then
			local tiers = SuperPromotions.getItemTiers(sid, entry)
			local itType = ItemType(sid)
			local cid = (itType and itType:getId() > 0 and itType:getClientId() > 0) and itType:getClientId() or sid
			if cid > 0 then
				for i = 1, #tiers do
					local t = tiers[i]
					local vocTbl = SuperPromotions.getEntryVocTableForTier(entry, t)
					if vocTbl then
						local compatible = false
						if isTheOthers then
							for _, subVoc in ipairs(THE_OTHERS_ORDER) do
								if vocTbl[subVoc] then
									compatible = true
									break
								end
							end
						elseif vocTbl[cacheKey] then
							compatible = true
						end
						if compatible then
							seenByTier[t][cid] = true
						end
					end
				end
			end
		end
	end
	for cid in pairs(seenByTier[1]) do t1[#t1 + 1] = cid end
	for cid in pairs(seenByTier[2]) do t2[#t2 + 1] = cid end
	for cid in pairs(seenByTier[3]) do t3[#t3 + 1] = cid end
	table.sort(t1)
	table.sort(t2)
	table.sort(t3)
	local out = { t1 = t1, t2 = t2, t3 = t3 }
	vocTierClientMapCache[cacheKey] = out
	return out
end

function SuperPromotions.sendAffinityHudSnapshot(player, forceCatalog)
	if not player or not SuperPromotions.isSuperPromoted(player) then
		return false
	end
	if not player:isUsingOtClient() then
		return false
	end
	local pid = player:getId()
	local vocId = player:getVocation():getId()
	local classInfo = getEffectiveClassInfo(player, vocId)
	local stats = SuperPromotions.playerStats[pid]
	if not classInfo or not stats then
		return false
	end
	if PerfDiag then
		PerfDiag.inc("spHud")
	end
	local st = getCombatState(pid)
	local nowMs = os.mtime()
	local t2Status = SuperPromotions.getTier2Status(player)
	local t3Status = SuperPromotions.getTier3Status(player)

	local outStats = {}
	for i = 1, #HUD_STAT_KEYS do
		local k = HUD_STAT_KEYS[i]
		local v = stats[k]
		if type(v) == "number" and v ~= 0 then
			outStats[k] = v
		end
	end
	if stats.potionCleanse then
		outStats.potionCleanse = true
	end
	if st.capBonusActive then
		outStats.capBonusActive = true
	end

	local activeBuffs = {}
	if st.barrier and st.barrier.amount > 0 and st.barrier.untilMs > nowMs then
		activeBuffs[#activeBuffs + 1] = {
			k = "barrier",
			name = "Barreira de Absorção",
			info = st.barrier.amount .. " HP",
			dur = st.barrier.durationMs or 4500,
			rem = st.barrier.untilMs - nowMs,
			val = st.barrier.amount,
			cat = "def"
		}
	end
	if (st.potionFuryUntilMs or 0) > nowMs and (st.potionFuryPct or 0) > 0 then
		activeBuffs[#activeBuffs + 1] = {
			k = "potion_fury",
			name = "Fúria da Poção",
			info = "+" .. st.potionFuryPct .. "% Dano",
			dur = 4000,
			rem = st.potionFuryUntilMs - nowMs,
			cat = "off"
		}
	end
	for i = 1, #(stats.mechanics or {}) do
		local m = stats.mechanics[i]
		local meta = getMechMeta(stats, m)
		if m.kind == "charge" and m.id then
			local entry = st.stacks[m.id]
			if entry and entry.count > 0 and entry.expiresMs > nowMs then
				activeBuffs[#activeBuffs + 1] = {
					k = "charge:" .. m.id,
					name = (meta and meta.power) or "Acúmulo Arcano",
					info = string.format("Cargas %d/%d", entry.count, m.maxStacks or 4),
					dur = m.durationMs or 6500,
					rem = entry.expiresMs - nowMs,
					stacks = entry.count,
					maxStacks = m.maxStacks or 4,
					cat = "charge",
					tier = (meta and meta.tier) or 1
				}
			end
		elseif m.kind == "last_stand" then
			local cdUntil = SuperPromotions.lastStandCds[player:getGuid()] or 0
			if cdUntil > nowMs then
				activeBuffs[#activeBuffs + 1] = {
					k = "last_stand",
					name = (meta and meta.power) or "Último Recurso",
					info = string.format("-%d%% Dano (Recarga)", m.hitMitigatePct or 35),
					dur = m.icdMs or 50000,
					rem = cdUntil - nowMs,
					cat = "def"
				}
			end
		end
	end

	if st.classRes then
		for rKey, entry in pairs(st.classRes) do
			if entry and (entry.count or 0) > 0 and (entry.expiresMs or 0) > nowMs then
				activeBuffs[#activeBuffs + 1] = {
					k = "cls:" .. rKey,
					name = entry.name or rKey,
					info = string.format("%d/%d", entry.count, entry.maxVal or 5),
					dur = entry.durationMs or 14000,
					rem = entry.expiresMs - nowMs,
					stacks = entry.count,
					maxStacks = entry.maxVal or 5,
					cat = entry.cat or "charge"
				}
			end
		end
	end

	local isTheOthers = isStaffTheOthers(player)
	local effectiveVocKey = isTheOthers and 24 or vocId
	local includeCatalog = forceCatalog or (SuperPromotions.hudSentCatalogVoc[pid] ~= effectiveVocKey)
	local payload = {
		t = "s",
		super = true,
		vocId = vocId,
		vocName = classInfo.name,
		playerLevel = player:getLevel(),
		tier2Unlocked = t2Status.unlocked,
		tier2Stage = t2Status.stage,
		tier2Kills = t2Status.kills,
		tier2ReqKills = t2Status.reqKills,
		tier2ReqLevel = t2Status.reqLevel,
		tier2BossKilled = t2Status.bossKilled,
		tier2LevelOk = t2Status.levelOk,
		tier3Unlocked = t3Status.unlocked,
		tier3Stage = t3Status.stage,
		tier3Kills = t3Status.kills,
		tier3ReqKills = t3Status.reqKills,
		tier3ReqLevel = t3Status.reqLevel,
		tier3BossKilled = t3Status.bossKilled,
		tier3LevelOk = t3Status.levelOk,
		items = stats.hudItems or {},
		stats = outStats,
		buffs = activeBuffs
	}
	if includeCatalog then
		payload.tierMap = getVocTierClientMap(vocId, isTheOthers)
	end
	clearPendingHudQueue(st)
	local sent = sendHudOpcode(player, payload)
	if sent and includeCatalog then
		SuperPromotions.hudSentCatalogVoc[pid] = effectiveVocKey
	end
	return sent
end

function SuperPromotions.onHudExtendedOpcode(player, opcode, buffer)
	if not player or not player:isPlayer() or opcode ~= SuperPromotions.config.affinityHudOpcode then
		return true
	end
	local req = parseOpcodeBuffer(buffer)
	if req.batch == true then
		getCombatState(player:getId()).hudBatchCapable = true
	end
	if not SuperPromotions.isSuperPromoted(player) then
		if req.action == "hello" or req.action == "sync" then
			SuperPromotions.sendAffinityHudReset(player)
		end
		return true
	end
	if req.action == "hello" then
		SuperPromotions.hudSentCatalogVoc[player:getId()] = nil
		SuperPromotions.syncAffinity(player, true)
	elseif req.action == "sync" then
		SuperPromotions.syncAffinity(player, true)
	end
	return true
end

function SuperPromotions.syncAffinity(player, forceHudSync, skipHudSend)
	if not player or not player:isPlayer() then
		return
	end
	local pid = player:getId()
	local vocId = player:getVocation():getId()

	if not getEffectiveClassInfo(player, vocId) then
		if SuperPromotions.activeSignatures[pid] then
			clearAffinityConditions(player)
			clearTemporaryAffinityConditions(player)
			SuperPromotions.activeSignatures[pid] = nil
			SuperPromotions.playerStats[pid] = nil
			SuperPromotions.sendAffinityHudReset(player)
		end
		return
	end

	local t2Status = SuperPromotions.getTier2Status(player)
	local t3Status = SuperPromotions.getTier3Status(player)
	local tier2Active = t2Status.unlocked
	local tier3Active = t3Status.unlocked
	local sigParts = {
		tostring(vocId),
		tier2Active and "1" or "0",
		tostring(t2Status.stage),
		tostring(t2Status.kills),
		t2Status.levelOk and "1" or "0",
		tier3Active and "1" or "0",
		tostring(t3Status.stage),
		tostring(t3Status.kills),
		t3Status.levelOk and "1" or "0"
	}
	for slot = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
		local item = player:getSlotItem(slot)
		sigParts[#sigParts + 1] = item and tostring(item:getId()) or "0"
	end
	local sig = table.concat(sigParts, ":")
	local effectiveVocKey = isStaffTheOthers(player) and 24 or vocId
	if SuperPromotions.activeSignatures[pid] == sig then
		if PerfDiag then
			PerfDiag.inc("spSyncHit")
		end
		if not skipHudSend and (forceHudSync or SuperPromotions.hudSentCatalogVoc[pid] ~= effectiveVocKey) then
			SuperPromotions.sendAffinityHudSnapshot(player)
		end
		return
	end
	if PerfDiag then
		PerfDiag.inc("spSyncReb")
	end
	SuperPromotions.activeSignatures[pid] = sig

	local acc = {
		ml = 0, sword = 0, axe = 0, club = 0, distance = 0, shielding = 0, fist = 0,
		maxHp = 0, maxMana = 0, critChance = 0, critDamage = 0,
		lifeLeech = 0, manaLeech = 0, speed = 0, hpRegen = 0, manaRegen = 0, soulRegen = 0,
		firePct = 0, energyPct = 0, deathPct = 0, earthPct = 0, icePct = 0, holyPct = 0, physicalPct = 0,
		healAmpPct = 0, holyProcPct = 0, reductionPct = 0, executePct = 0,
		reflectPct = 0, siphonManaPct = 0,
		armorPenPct = 0, bagWeightReductionPct = 0, potionAmpPct = 0,
		dodgePct = 0, lowHpDefPct = 0, boxDefPct = 0, manaShieldEffPct = 0,
		dotAmpPct = 0, ccAmpPct = 0, highManaDmgPct = 0, lowHpOffPct = 0,
		sniperPct = 0, closeRangePct = 0, berserkTakenPct = 0,
		fireResPct = 0, iceResPct = 0, energyResPct = 0, earthResPct = 0, deathResPct = 0, holyResPct = 0, physResPct = 0,
		capSpeedThreshold = 0, capSpeedBonus = 0, capDodgeBonus = 0,
		killHealHp = 0, killHealMana = 0, killHasteSpeed = 0, killSoulChance = 0,
		potionExtraMana = 0, potionExtraHp = 0, potionSpeed = 0, potionCleanse = false, potionBarrierPct = 0, potionFuryPct = 0,
		bleedChance = 0, bleedDmg = 0,
		burnChance = 0, burnDmg = 0,
		poisonChance = 0, poisonDmg = 0,
		curseChance = 0, curseDmg = 0,
		frostSlowChance = 0, frostSlowPct = 0,
		chainShockChance = 0, chainShockDmg = 0,
		mechanics = {},
		hasChargeId = {},
		hudItems = {},
		mechMeta = {}
	}

	-- Soma afinidades ocultas nos 10 slots (deduplicado por ID canonico; Multi-Tier ativa somente o maior Tier desbloqueado)
	local seenCanonical = {}
	local isTheOthers = isStaffTheOthers(player)
	for slot = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
		local item = player:getSlotItem(slot)
		if item then
			local iid = item:getId()
			local canonicalId = SuperPromotions.resolveAffinityId(iid)
			local entry = SuperPromotions.AFFINITY_ITEMS[canonicalId]
			if entry and not seenCanonical[canonicalId] then
				local activeTier, activeList, nextLockedTier, tiers, lowestTier, lowestList =
					SuperPromotions.getEffectiveTierForPlayer(canonicalId, player, vocId, entry, isTheOthers, tier2Active, tier3Active)
				local shownTier = activeTier or lowestTier
				local shownList = (activeTier ~= nil) and activeList or lowestList
				if #shownList > 0 then
					seenCanonical[canonicalId] = true
					local isLocked = (activeTier == nil)
					local itType = ItemType(iid)
					local cid = (itType and itType:getId() > 0 and itType:getClientId() > 0) and itType:getClientId() or iid
					local itemName = item:getName()
					local powerLabels = {}
					for _, pairAff in ipairs(shownList) do
						if pairAff.aff and pairAff.aff.power and not isInArray(powerLabels, pairAff.aff.power) then
							powerLabels[#powerLabels + 1] = pairAff.aff.power
						end
					end
					local powerTitle = (#powerLabels > 0) and table.concat(powerLabels, " + ") or ""
					local lockedText = powerTitle
					if isLocked then
						if shownTier == 3 then
							lockedText = tier2Active
								and string.format("Adormecido (Quest Astral: Nv. %d+)", SuperPromotions.config.tier3RequiredLevel or 700)
								or string.format("Adormecido (Quest T2 + Quest Astral Nv. %d+)", SuperPromotions.config.tier3RequiredLevel or 700)
						else
							lockedText = string.format("Adormecido (Quest Primordial: Nv. %d+)", SuperPromotions.config.tier2RequiredLevel or 550)
						end
					end
					acc.hudItems[#acc.hudItems + 1] = {
						id = iid,
						cid = cid,
						name = itemName,
						power = lockedText,
						tier = shownTier,
						maxTier = tiers[#tiers] or shownTier,
						nextTier = nextLockedTier,
						tiers = tiers,
						locked = isLocked
					}
					if not isLocked then
						for _, pairAff in ipairs(shownList) do
							local aff = pairAff.aff
							accumulateEquipStats(acc, aff.stats)
							local mechList = aff.mechanics
							if mechList then
								for i = 1, #mechList do
									local m = mechList[i]
									acc.mechanics[#acc.mechanics + 1] = m
									acc.mechMeta[m] = { power = aff.power or "", itemName = itemName, tier = shownTier }
									if m.kind == "charge" and m.id then
										acc.hasChargeId[m.id] = true
									end
								end
							end
						end
					end
				end
			end
		end
	end

	-- Passivas inatas da super classe somam respeitando os tetos combinados
	applyClassPassives(acc, SuperPromotions.CLASS_PASSIVES[vocId])

	SuperPromotions.playerStats[pid] = acc
	local st = getCombatState(pid)
	preserveAwakenedItemWear(player, st, "sync")
	for chargeId in pairs(st.stacks) do
		if not acc.hasChargeId[chargeId] then
			st.stacks[chargeId] = nil
		end
	end

	clearAffinityConditions(player)

	if player.setBagWeightReductionPct and acc.bagWeightReductionPct > 0 then
		player:setBagWeightReductionPct(acc.bagWeightReductionPct)
	end
	if player.setArmorPenPct then
		local extraPen = (player:getStorageValue(SuperPromotions.config.storages.holyQuiverUntil) >= os.time()) and 8 or 0
		player:setArmorPenPct(math.min(SuperPromotions.CAPS.armorPenMax, (acc.armorPenPct or 0) + extraPen))
	end

	local hasAttr = acc.ml > 0 or acc.sword > 0 or acc.axe > 0 or acc.club > 0
		or acc.distance > 0 or acc.shielding > 0 or acc.fist > 0 or acc.maxHp > 0 or acc.maxMana > 0
		or acc.critChance > 0 or acc.critDamage > 0 or acc.lifeLeech > 0 or acc.manaLeech > 0

	if hasAttr then
		local cond = Condition(CONDITION_ATTRIBUTES, SuperPromotions.AFFINITY_COND_ATTR)
		cond:setParameter(CONDITION_PARAM_TICKS, -1)
		if acc.ml > 0 then cond:setParameter(CONDITION_PARAM_STAT_MAGICPOINTS, acc.ml) end
		if acc.sword > 0 then cond:setParameter(CONDITION_PARAM_SKILL_SWORD, acc.sword) end
		if acc.axe > 0 then cond:setParameter(CONDITION_PARAM_SKILL_AXE, acc.axe) end
		if acc.club > 0 then cond:setParameter(CONDITION_PARAM_SKILL_CLUB, acc.club) end
		if acc.distance > 0 then cond:setParameter(CONDITION_PARAM_SKILL_DISTANCE, acc.distance) end
		if acc.shielding > 0 then cond:setParameter(CONDITION_PARAM_SKILL_SHIELD, acc.shielding) end
		if acc.fist > 0 then cond:setParameter(CONDITION_PARAM_SKILL_FIST, acc.fist) end
		if acc.maxHp > 0 then cond:setParameter(CONDITION_PARAM_STAT_MAXHITPOINTS, acc.maxHp) end
		if acc.maxMana > 0 then cond:setParameter(CONDITION_PARAM_STAT_MAXMANAPOINTS, acc.maxMana) end
		if acc.critChance > 0 then cond:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_CHANCE, acc.critChance) end
		if acc.critDamage > 0 then cond:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_DAMAGE, acc.critDamage) end
		if acc.lifeLeech > 0 then
			cond:setParameter(CONDITION_PARAM_SKILL_LIFE_LEECH_CHANCE, 100)
			cond:setParameter(CONDITION_PARAM_SKILL_LIFE_LEECH_AMOUNT, acc.lifeLeech)
		end
		if acc.manaLeech > 0 then
			cond:setParameter(CONDITION_PARAM_SKILL_MANA_LEECH_CHANCE, 100)
			cond:setParameter(CONDITION_PARAM_SKILL_MANA_LEECH_AMOUNT, acc.manaLeech)
		end
		player:addCondition(cond, true)
	end

	applyDynamicHaste(player, acc, st)

	if acc.hpRegen > 0 or acc.manaRegen > 0 then
		local regen = Condition(CONDITION_REGENERATION, SuperPromotions.AFFINITY_COND_REGEN)
		regen:setParameter(CONDITION_PARAM_TICKS, -1)
		if acc.hpRegen > 0 then
			regen:setParameter(CONDITION_PARAM_HEALTHGAIN, acc.hpRegen)
			regen:setParameter(CONDITION_PARAM_HEALTHTICKS, 1000)
		end
		if acc.manaRegen > 0 then
			regen:setParameter(CONDITION_PARAM_MANAGAIN, acc.manaRegen)
			regen:setParameter(CONDITION_PARAM_MANATICKS, 1000)
		end
		player:addCondition(regen, true)
	end
	if not skipHudSend then
		SuperPromotions.sendAffinityHudSnapshot(player)
	end
end

local function ensureSynced(player, nowMs)
	if not player or not SuperPromotions.isSuperPromoted(player) then
		return nil
	end
	local pid = player:getId()
	local st = getCombatState(pid)
	local stats = SuperPromotions.playerStats[pid]
	if not stats or (nowMs - (st.lastSigCheckMs or 0)) >= 1500 then
		st.lastSigCheckMs = nowMs
		SuperPromotions.syncAffinity(player)
		stats = SuperPromotions.playerStats[pid]
	end
	return stats, st
end

local function delayedSync(playerId)
	if SuperPromotions.pendingSync then
		SuperPromotions.pendingSync[playerId] = nil
	end
	local player = Player(playerId)
	if player then
		SuperPromotions.syncAffinity(player)
	end
end

function SuperPromotions.scheduleSync(playerId)
	if not playerId then
		return
	end
	if not SuperPromotions.pendingSync then
		SuperPromotions.pendingSync = {}
	end
	if SuperPromotions.pendingSync[playerId] then
		return
	end
	SuperPromotions.pendingSync[playerId] = true
	addEvent(delayedSync, 50, playerId)
end

function SuperPromotions.syncAllOnline()
	for _, p in ipairs(Game.getPlayers()) do
		if p and SuperPromotions.isSuperPromoted(p) then
			SuperPromotions.syncAffinity(p)
		end
	end
end

function SuperPromotions.onAffinityTick()
	local _pdT0 = PerfDiag and os.mtime() or 0
	local now = os.time()
	local nowMs = (os.mtime and os.mtime()) or (now * 1000)
	for tid, mark in pairs(SuperPromotions.activeMarks) do
		if not mark or mark.untilTs < now then
			SuperPromotions.activeMarks[tid] = nil
		end
	end

	for _, p in ipairs(Game.getPlayers()) do
		if p and SuperPromotions.isSuperPromoted(p) then
			local pid = p:getId()
			local stats = SuperPromotions.playerStats[pid]
			local st = getCombatState(pid)
			if st.reflectCds and next(st.reflectCds) ~= nil then
				for aid, untilMs in pairs(st.reflectCds) do
					if untilMs <= nowMs then
						st.reflectCds[aid] = nil
					end
				end
			end
			if st.cds and next(st.cds) ~= nil then
				for cdKey, untilMs in pairs(st.cds) do
					if untilMs <= nowMs then
						st.cds[cdKey] = nil
					end
				end
			end
			preserveAwakenedItemWear(p, st, "tick")
			if stats then
				if stats.capSpeedThreshold > 0 then
					local freeOz = math.floor((p:getFreeCapacity() or 0) / 100)
					local shouldActive = (freeOz >= stats.capSpeedThreshold)
					if shouldActive ~= st.capBonusActive then
						applyDynamicHaste(p, stats, st, true)
					end
				end
				if stats.soulRegen > 0 and isOutsidePz(p) and p:getSoul() < p:getMaxSoul() then
					if (now - (st.lastSoulTickAt or 0)) >= 12 then
						st.lastSoulTickAt = now
						p:addSoul(math.min(stats.soulRegen, p:getMaxSoul() - p:getSoul()))
					end
				end
			end
		end
	end
	if PerfDiag then
		PerfDiag.addElapsed("spTick", _pdT0)
	end
end

function SuperPromotions.onDeath(player)
	if not player then
		return
	end
	local st = SuperPromotions.config.storages
	if player:getStorageValue(st.inArena) == 1 or isPositionInArenaRegion(player:getPosition()) then
		player:setStorageValue(st.inArena, -1)
		player:setStorageValue(st.arenaSlot, -1)
		if not SuperPromotions.isArenaStaff(player) and player:getStorageValue(st.sentinelKilled) ~= 1 then
			player:setStorageValue(st.trialFailed, 1)
		end
		clearSavedReturnPos(player)
		releaseArenasOwnedBy(player:getGuid())
	end
	local pid = player:getId()
	local cState = SuperPromotions.combatState[pid]
	if cState then
		cState.barrier.amount = 0
		cState.barrier.untilMs = 0
		cState.cds = {}
		cState.reflectCds = {}
		cState.stacks = {}
		cState.classRes = {}
		cState.totemExpiresMs = 0
		cState.potionFuryUntilMs = 0
		clearPendingHudQueue(cState)
	end
	if SuperPromotions.onTier2Death then
		SuperPromotions.onTier2Death(player)
	end
	if SuperPromotions.onTier3Death then
		SuperPromotions.onTier3Death(player)
	end
	clearTemporaryAffinityConditions(player)
	SuperPromotions.sendAffinityHudClear(player)
end

function SuperPromotions.onLogout(player)
	if player then
		SuperPromotions.clientHasUi[player:getId()] = nil
	end
	if not player then
		return
	end
	if SuperPromotions.onTier2Logout then
		SuperPromotions.onTier2Logout(player)
	end
	if SuperPromotions.onTier3Logout then
		SuperPromotions.onTier3Logout(player)
	end
	local st = SuperPromotions.config.storages
	local inside = player:getStorageValue(st.inArena) == 1 or isPositionInArenaRegion(player:getPosition())
	if inside then
		releaseArenasOwnedBy(player:getGuid())
		player:setStorageValue(st.inArena, -1)
		player:setStorageValue(st.arenaSlot, -1)
		if not SuperPromotions.isArenaStaff(player) then
			if player:getStorageValue(st.sentinelKilled) ~= 1 then
				player:setStorageValue(st.trialFailed, 1)
				player:teleportTo(getSafeTemplePos(player))
			else
				player:teleportTo(getSavedReturnPos(player))
			end
		end
		clearSavedReturnPos(player)
	end
	local pid = player:getId()
	SuperPromotions.activeSignatures[pid] = nil
	if SuperPromotions.pendingSync then
		SuperPromotions.pendingSync[pid] = nil
	end
	SuperPromotions.hudSentCatalogVoc[pid] = nil
	SuperPromotions.playerStats[pid] = nil
	SuperPromotions.combatState[pid] = nil
	SuperPromotions.procCooldowns[pid] = nil
	SuperPromotions.dodgeCooldowns[pid] = nil
	local accId = player.getAccountId and player:getAccountId() or 0
	if accId and accId > 0 then
		local otherOnline = false
		for _, online in ipairs(Game.getPlayers()) do
			if online:getId() ~= pid and online:getAccountId() == accId then
				otherOnline = true
				break
			end
		end
		if not otherOnline then
			SuperPromotions.discoveryCache[accId] = nil
			SuperPromotions.discoveryCacheState[accId] = nil
		end
	end
end

local function triggerAllyPulse(player, radius, healBase, scaleStat, scaleMult, manaAmount, soloFactor, effect)
	if not player or player:isRemoved() or not isOutsidePz(player) then
		return false
	end
	local statVal = getScaleStatValue(player, scaleStat or "ml")
	local healAmt = math.floor((healBase or 100) + statVal * (scaleMult or 1.4))
	local amp = SuperPromotions.getHealingBonusPct(player, true)
	if amp > 0 then
		healAmt = math.floor(healAmt * (1 + amp / 100))
	end

	local bestTarget = nil
	local lowestRatio = 0.96
	local party = player:getParty()
	if party then
		local pPos = player:getPosition()
		local members = party:getMembers() or {}
		local leader = party:getLeader()
		local candidates = { player }
		if leader and leader ~= player then
			candidates[#candidates + 1] = leader
		end
		for i = 1, #members do
			if members[i] ~= player then
				candidates[#candidates + 1] = members[i]
			end
		end
		for i = 1, #candidates do
			local member = candidates[i]
			if member and member:isPlayer() and not member:isRemoved() and member:getHealth() > 0 then
				local mPos = member:getPosition()
				if mPos.z == pPos.z and pPos:getDistance(mPos) <= (radius or 4) then
					local ratio = member:getHealth() / math.max(1, member:getMaxHealth())
					if ratio < lowestRatio then
						lowestRatio = ratio
						bestTarget = member
					end
				end
			end
		end
	end

	if bestTarget then
		safeCombatHealth(0, bestTarget, COMBAT_HEALING, healAmt, healAmt, effect or CONST_ME_MAGIC_GREEN)
		if manaAmount and manaAmount > 0 then
			bestTarget:addMana(manaAmount)
		end
		return true
	end

	local factor = soloFactor or 0.5
	if factor > 0 and (player:getHealth() < player:getMaxHealth() or (manaAmount and manaAmount > 0)) then
		local selfHeal = math.floor(healAmt * factor)
		if selfHeal > 0 and player:getHealth() < player:getMaxHealth() then
			safeCombatHealth(0, player, COMBAT_HEALING, selfHeal, selfHeal, effect or CONST_ME_MAGIC_GREEN)
		end
		if manaAmount and manaAmount > 0 then
			player:addMana(math.floor(manaAmount * factor))
		end
		return true
	end
	return false
end

local function triggerMonsterSplash(attackerId, primaryTargetId, centerPos, radius, maxTargets, dmg, dmgType, effect, distEffect)
	local attacker = Player(attackerId)
	if not attacker or attacker:isRemoved() or dmg <= 0 then
		return
	end
	local r = radius or 2
	local specs = Game.getSpectators(centerPos, false, false, r, r, r, r)
	local hitCount = 0
	for _, spec in ipairs(specs) do
		if spec and spec:getId() ~= primaryTargetId and isMonsterTarget(spec) then
			safeCombatHealth(attackerId, spec, dmgType or COMBAT_ENERGYDAMAGE, -dmg, -dmg, effect or CONST_ME_ENERGYHIT, distEffect)
			hitCount = hitCount + 1
			if hitCount >= (maxTargets or 2) then
				break
			end
		end
	end
end

local function triggerEchoStrike(attackerId, targetId, dmg, dmgType, effect, distEffect)
	local attacker = Player(attackerId)
	local target = Creature(targetId)
	if not attacker or attacker:isRemoved() or not target or target:isRemoved() or target:getHealth() <= 0 then
		return
	end
	if not isOutsidePz(attacker) then
		return
	end
	local aPos = attacker:getPosition()
	local tPos = target:getPosition()
	if aPos.z ~= tPos.z or aPos:getDistance(tPos) > 8 then
		return
	end
	safeCombatHealth(attackerId, target, dmgType, -dmg, -dmg, effect, distEffect)
end

local function handleChargeMechanic(player, st, m, nowMs, target, isPvP)
	if not m.id then
		return
	end
	local climaxKey = "climax:" .. m.id
	if (st.cds[climaxKey] or 0) > nowMs then
		return
	end
	local stackKey = "stack:" .. m.id
	if (st.cds[stackKey] or 0) > nowMs then
		return
	end

	local entry = st.stacks[m.id]
	if not entry or entry.expiresMs < nowMs then
		entry = { count = 0, expiresMs = 0 }
		st.stacks[m.id] = entry
	end
	entry.count = entry.count + 1
	entry.expiresMs = nowMs + (m.durationMs or 6500)
	st.cds[stackKey] = nowMs + (m.stackIcdMs or 800)

	local pidStats = SuperPromotions.playerStats[player:getId()]
	local meta = getMechMeta(pidStats, m)
	local maxSt = m.maxStacks or 4
	if entry.count < maxSt then
		sendAffinityHudBuff(player, {
			k = "charge:" .. m.id,
			name = (meta and meta.power) or "Acúmulo Arcano",
			info = string.format("Cargas %d/%d", entry.count, maxSt),
			dur = m.durationMs or 6500,
			stacks = entry.count,
			maxStacks = maxSt,
			cat = "charge",
			tier = (meta and meta.tier) or 1
		})
		return
	end

	entry.count = 0
	entry.expiresMs = 0
	st.cds[climaxKey] = nowMs + (m.climaxIcdMs or 4500)
	sendAffinityHudBuff(player, {
		k = "charge:" .. m.id,
		name = (meta and meta.power) or "Acúmulo Arcano",
		dur = 0,
		rem = 0,
		cat = "charge",
		tier = (meta and meta.tier) or 1
	})
	sendAffinityHudBuff(player, {
		k = "climax:" .. m.id,
		name = (meta and meta.power) or "Clímax Arcano",
		info = "Clímax Ativado!",
		dur = m.climaxIcdMs or 4500,
		cat = "proc",
		tier = (meta and meta.tier) or 1
	})

	local pid = player:getId()
	local statVal = getScaleStatValue(player, m.scaleStat or "ml")
	local power = math.floor((m.baseDmg or 120) + statVal * (m.scaleMult or 1.6))
	if isPvP then
		power = math.max(1, math.floor(power * 0.5))
	end

	if m.climaxType == "burst" and target and not target:isRemoved() then
		addEvent(triggerEchoStrike, 1, pid, target:getId(), power, m.dmgType or COMBAT_FIREDAMAGE, m.effect or CONST_ME_EXPLOSIONHIT, m.distEffect)
	elseif m.climaxType == "area_burst" and target and not target:isRemoved() then
		local tPos = target:getPosition()
		addEvent(triggerEchoStrike, 1, pid, target:getId(), power, m.dmgType or COMBAT_FIREDAMAGE, m.effect or CONST_ME_FIREAREA)
		if not isPvP then
			addEvent(triggerMonsterSplash, 1, pid, target:getId(), tPos, 1, 3, math.max(1, math.floor(power * 0.75)), m.dmgType or COMBAT_FIREDAMAGE, m.effect or CONST_ME_FIREAREA)
		end
	elseif m.climaxType == "heal_pulse" then
		triggerAllyPulse(player, 4, m.baseDmg or 140, m.scaleStat or "ml", m.scaleMult or 1.6, m.manaAmt or 0, 0.7, m.effect or CONST_ME_MAGIC_GREEN)
	elseif m.climaxType == "barrier" then
		local bAmt = math.floor(player:getMaxHealth() * ((m.barrierPct or 9) / 100))
		if grantBarrier(player, bAmt, 4500) > 0 then
			player:getPosition():sendMagicEffect(m.effect or CONST_ME_MAGIC_BLUE)
		end
	elseif m.climaxType == "area_slow" and target and not target:isRemoved() then
		local tPos = target:getPosition()
		local eff = m.effect or CONST_ME_ICETORNADO
		addEvent(triggerEchoStrike, 1, pid, target:getId(), power, m.dmgType or COMBAT_ICEDAMAGE, eff)
		applyAffinitySlow(target, m.slowPct or 28, 2600, eff)
		if not isPvP then
			addEvent(triggerMonsterSplash, 1, pid, target:getId(), tPos, 1, 3, math.max(1, math.floor(power * 0.75)), m.dmgType or COMBAT_ICEDAMAGE, eff)
		end
	elseif m.climaxType == "mana_surge" then
		local mGain = math.max(40, math.floor(player:getMaxMana() * ((m.manaPct or 5) / 100)))
		player:addMana(mGain)
		player:getPosition():sendMagicEffect(m.effect or CONST_ME_MAGIC_BLUE)
	elseif m.climaxType == "vital_surge" then
		local hGain = math.max(50, math.floor(player:getMaxHealth() * ((m.healPct or 4) / 100)))
		local mGain = math.max(30, math.floor(player:getMaxMana() * ((m.manaPct or 3) / 100)))
		player:addHealth(hGain)
		player:addMana(mGain)
		player:getPosition():sendMagicEffect(m.effect or CONST_ME_MAGIC_GREEN)
	end
end

local function processHealMechanics(player, nowMs)
	if not isOutsidePz(player) or SuperPromotions.procGuard then
		return
	end
	local stats, st = ensureSynced(player, nowMs)
	if not stats then
		return
	end
	if player:getVocation():getId() == 13 and (st.cds["cls_terra_overheal"] or 0) <= nowMs then
		local curHp = player:getHealth()
		local maxHp = math.max(1, player:getMaxHealth())
		if curHp >= math.floor(maxHp * 0.85) then
			st.cds["cls_terra_overheal"] = nowMs + 1800
			local sapAmt = math.min(380, math.max(85, math.floor(80 + player:getMagicLevel() * 1.65)))
			grantBarrier(player, sapAmt, 5000)
			player:setStorageValue(SuperPromotions.config.storages.terraSapShield, os.time() + 6)
			sendAffinityHudBuff(player, { k = "cls:terra_sap", name = "Simbiose de Espinhos", info = "Seiva +" .. sapAmt, dur = 6000, cat = "def" })
		end
	end
	if not stats.mechanics then
		return
	end
	local firedPulse, firedBarrier = false, false
	for i = 1, #stats.mechanics do
		local m = stats.mechanics[i]
		if m.kind == "ally_pulse" and m.trigger == "heal" and not firedPulse then
			local cdKey = "ally_pulse:" .. (m.id or tostring(i))
			if (st.cds[cdKey] or 0) <= nowMs then
				if triggerAllyPulse(player, m.radius or 4, m.healBase or 120, m.scaleStat or "ml", m.scaleMult or 1.6, m.manaAmount or 0, m.soloFactor or 0.5, m.effect) then
					local icd = m.icdMs or 4000
					st.cds[cdKey] = nowMs + icd
					firedPulse = true
					local meta = getMechMeta(stats, m)
					sendAffinityHudBuff(player, {
						k = cdKey,
						name = (meta and meta.power) or "Pulso Vital",
						info = "Cura em Grupo",
						dur = icd,
						cat = "heal",
						tier = (meta and meta.tier) or 1
					})
				end
			end
		elseif m.kind == "barrier" and m.trigger == "on_heal" and not firedBarrier then
			local cdKey = "barrier:" .. (m.id or "heal")
			if (st.cds[cdKey] or 0) <= nowMs then
				local bAmt = math.floor(player:getMaxHealth() * ((m.pctMaxHp or 7) / 100))
				if grantBarrier(player, bAmt, m.durationMs or 4500) > 0 then
					st.cds[cdKey] = nowMs + (m.icdMs or 8000)
					player:getPosition():sendMagicEffect(m.effect or CONST_ME_MAGIC_BLUE)
					firedBarrier = true
				end
			end
		elseif m.kind == "charge" and m.trigger == "heal" then
			handleChargeMechanic(player, st, m, nowMs, nil, false)
		end
	end
end

function SuperPromotions.getHealingBonusPct(player, skipProc)
	if not player then
		return 0
	end
	local nowMs = os.mtime()
	local stats = ensureSynced(player, nowMs)
	local total = stats and (stats.healAmpPct or 0) or 0
	local stStorage = SuperPromotions.config.storages
	if player:getStorageValue(stStorage.terraSanctuaryUntil) >= os.time() then
		total = total + 15
	end
	if not skipProc and SuperPromotions.isSuperPromoted(player) then
		processHealMechanics(player, nowMs)
	end
	return total
end

function SuperPromotions.getPlayerPotionAmpPct(player)
	if not player or not SuperPromotions.isSuperPromoted(player) then
		return 0
	end
	local stats = ensureSynced(player, os.mtime())
	return stats and math.min(SuperPromotions.CAPS.potionAmpMax, stats.potionAmpPct or 0) or 0
end

local CLEANSE_CONDITIONS = {
	CONDITION_POISON,
	CONDITION_FIRE,
	CONDITION_ENERGY,
	CONDITION_BLEEDING,
	CONDITION_CURSED,
	CONDITION_PARALYZE
}

function SuperPromotions.onUsePotion(player, itemId, potion)
	if not player or not SuperPromotions.isSuperPromoted(player) then
		return
	end
	local nowMs = os.mtime()
	local stats, st = ensureSynced(player, nowMs)
	if not stats or not st then
		return
	end
	local hasSynergy = (stats.potionExtraMana > 0) or (stats.potionExtraHp > 0) or (stats.potionSpeed > 0)
		or stats.potionCleanse or (stats.potionBarrierPct > 0) or (stats.potionFuryPct > 0)
	if not hasSynergy then
		return
	end
	if (st.cds["potion_react"] or 0) > nowMs then
		return
	end

	st.cds["potion_react"] = nowMs + 8000
	if stats.potionExtraMana > 0 then
		player:addMana(stats.potionExtraMana)
	end
	if stats.potionExtraHp > 0 then
		player:addHealth(stats.potionExtraHp)
	end
	local emittedPotionTimed = false
	if stats.potionSpeed > 0 then
		applyTempHaste(player, stats.potionSpeed, 10500)
		emittedPotionTimed = true
		sendAffinityHudBuff(player, {
			k = "potion_haste",
			name = "Impulso da Poção",
			info = "+" .. stats.potionSpeed .. " Vel.",
			dur = 10500,
			cat = "util"
		})
	end
	if stats.potionCleanse then
		for i = 1, #CLEANSE_CONDITIONS do
			local cType = CLEANSE_CONDITIONS[i]
			if player:hasCondition(cType) then
				player:removeCondition(cType)
				break
			end
		end
	end
	if isOutsidePz(player) then
		if stats.potionBarrierPct > 0 then
			local bAmt = math.floor(player:getMaxHealth() * (stats.potionBarrierPct / 100))
			if grantBarrier(player, bAmt, 4500) > 0 then
				emittedPotionTimed = true
			end
		end
		if stats.potionFuryPct > 0 then
			st.potionFuryUntilMs = nowMs + 4000
			st.potionFuryPct = stats.potionFuryPct
			emittedPotionTimed = true
			sendAffinityHudBuff(player, {
				k = "potion_fury",
				name = "Fúria da Poção",
				info = "+" .. stats.potionFuryPct .. "% Dano",
				dur = 4000,
				cat = "off"
			})
		end
	end
	if not emittedPotionTimed then
		sendAffinityHudBuff(player, {
			k = "potion_react",
			name = "Sinergia de Poção",
			info = "Ativada",
			dur = 8000,
			cat = "util"
		})
	end
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
end

function SuperPromotions.handleAffinityKill(player, target)
	if not player or not target or not SuperPromotions.isSuperPromoted(player) then
		return
	end
	if not isMonsterTarget(target) then
		return
	end
	SuperPromotions.activeMarks[target:getId()] = nil
	local tName = target:getName():lower()
	if SuperPromotions.TRIAL_BOSS_NAMES[tName] then
		return
	end
	local nowMs = os.mtime()
	local stats, st = ensureSynced(player, nowMs)
	if not stats or not st then
		return
	end

	if (stats.killHealHp > 0 or stats.killHealMana > 0 or stats.killHasteSpeed > 0) and (st.cds["on_kill"] or 0) <= nowMs then
		st.cds["on_kill"] = nowMs + 1500
		if stats.killHealHp > 0 then
			player:addHealth(stats.killHealHp)
		end
		if stats.killHealMana > 0 then
			player:addMana(stats.killHealMana)
		end
		if stats.killHasteSpeed > 0 then
			applyTempHaste(player, stats.killHasteSpeed, 9000)
			sendAffinityHudBuff(player, {
				k = "kill_haste",
				name = "Ímpeto ao Abater",
				info = "+" .. stats.killHasteSpeed .. " Vel.",
				dur = 9000,
				cat = "kill"
			})
		else
			local parts = {}
			if stats.killHealHp > 0 then parts[#parts + 1] = "+" .. stats.killHealHp .. " HP" end
			if stats.killHealMana > 0 then parts[#parts + 1] = "+" .. stats.killHealMana .. " MP" end
			sendAffinityHudBuff(player, {
				k = "kill_vital",
				name = "Sifão ao Abater",
				info = table.concat(parts, " "),
				dur = 1500,
				cat = "kill"
			})
		end
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_RED)
	end

	if stats.killSoulChance > 0 and player:getSoul() < player:getMaxSoul() and (st.cds["soul_kill"] or 0) <= nowMs then
		st.cds["soul_kill"] = nowMs + 12000
		if math.random(1, 100) <= stats.killSoulChance then
			player:addSoul(1)
			player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
			sendAffinityHudBuff(player, {
				k = "kill_soul",
				name = "Colheita de Alma",
				info = "+1 Soul",
				dur = 12000,
				cat = "util"
			})
		end
	end
end

function SuperPromotions.onCombatSpell(player, normalDamage, elementDamage, elementType, changeDamage)
	if not player or SuperPromotions.procGuard or not SuperPromotions.isSuperPromoted(player) then
		return normalDamage, elementDamage, elementType, changeDamage
	end
	local nowMs = os.mtime()
	local stats, st = ensureSynced(player, nowMs)
	if not stats or not st then
		return normalDamage, elementDamage, elementType, changeDamage
	end

	if normalDamage < 0 then
		st.lastActiveCombatMs = nowMs
		if isOutsidePz(player) and stats.mechanics then
			for i = 1, #stats.mechanics do
				local m = stats.mechanics[i]
				if m.kind == "mana_refund" and (m.trigger == "attack" or not m.trigger) then
					local cdKey = "mana_refund:" .. (m.id or tostring(i))
					if (st.cds[cdKey] or 0) <= nowMs then
						local manaPct = (player:getMana() / math.max(1, player:getMaxMana())) * 100
						local chanceOk = (not m.chance) or (math.random(1, 100) <= m.chance)
						if chanceOk and manaPct <= (m.maxManaBelowPct or 100) then
							local icd = m.icdMs or 2200
							st.cds[cdKey] = nowMs + icd
							local gain = m.refundMana or math.max(25, math.floor(player:getMaxMana() * ((m.refundPct or 1.5) / 100)))
							player:addMana(gain)
							if m.effect then
								player:getPosition():sendMagicEffect(m.effect)
							end
							local meta = getMechMeta(stats, m)
							sendAffinityHudBuff(player, {
								k = cdKey,
								name = (meta and meta.power) or "Refluxo de Mana",
								info = "+" .. gain .. " Mana",
								dur = icd,
								cat = "util",
								tier = (meta and meta.tier) or 1
							})
							break
						end
					end
				end
			end
		end
	elseif normalDamage > 0 then
		local healPct = SuperPromotions.getHealingBonusPct(player, true)
		if healPct > 0 then
			normalDamage = math.floor(normalDamage * (1 + healPct / 100))
		end
		processHealMechanics(player, nowMs)
		if isOutsidePz(player) and stats.mechanics then
			for i = 1, #stats.mechanics do
				local m = stats.mechanics[i]
				if m.kind == "mana_refund" and m.trigger == "heal" then
					local cdKey = "mana_refund:" .. (m.id or tostring(i))
					if (st.cds[cdKey] or 0) <= nowMs then
						local icd = m.icdMs or 2500
						local gain = m.refundMana or 40
						st.cds[cdKey] = nowMs + icd
						player:addMana(gain)
						local meta = getMechMeta(stats, m)
						sendAffinityHudBuff(player, {
							k = cdKey,
							name = (meta and meta.power) or "Refluxo de Mana",
							info = "+" .. gain .. " Mana",
							dur = icd,
							cat = "util",
							tier = (meta and meta.tier) or 1
						})
					end
				end
			end
		end
	end
	return normalDamage, elementDamage, elementType, changeDamage
end

local function applyAffinityDot(target, attackerId, condType, tickDmg, effect, isPvP)
	if not target or target:isRemoved() or tickDmg <= 0 then
		return
	end
	local finalTick = isPvP and math.max(1, math.floor(tickDmg * 0.5)) or math.max(1, math.floor(tickDmg))
	local cond = Condition(condType)
	cond:setParameter(CONDITION_PARAM_DELAYED, true)
	cond:setParameter(CONDITION_PARAM_OWNER, attackerId)
	cond:addDamage(3, 1000, -finalTick)
	target:addCondition(cond)
	if effect then
		target:getPosition():sendMagicEffect(effect)
	end
end

local function applyAffinitySlow(target, slowPct, durationMs, effect)
	if not target or target:isRemoved() or target:hasCondition(CONDITION_PARALYZE) then
		return
	end
	local factor = -math.min(0.45, math.max(0.15, (slowPct or 28) / 100))
	local slow = Condition(CONDITION_PARALYZE)
	slow:setParameter(CONDITION_PARAM_TICKS, durationMs or 2500)
	slow:setFormula(factor, 0, factor, 0)
	target:addCondition(slow)
	target:getPosition():sendMagicEffect(effect or CONST_ME_ICETORNADO)
end

local function hasRequiredCondition(target, req)
	if req == "fire" then return target:hasCondition(CONDITION_FIRE)
	elseif req == "bleed" then return target:hasCondition(CONDITION_BLEEDING)
	elseif req == "poison" then return target:hasCondition(CONDITION_POISON)
	elseif req == "curse" then return target:hasCondition(CONDITION_CURSED)
	elseif req == "slow" then return target:hasCondition(CONDITION_PARALYZE)
	elseif req == "crystal" or req == "entropy" or req == "spores" or req == "seraph" or req == "scald" or req == "volt" then
		local mk = SuperPromotions.activeMarks[target:getId()]
		return mk ~= nil and mk.kind == req and (mk.untilTs or 0) >= os.time()
	end
	return false
end

local function hasAnyDotCondition(target)
	return target:hasCondition(CONDITION_FIRE)
		or target:hasCondition(CONDITION_BLEEDING)
		or target:hasCondition(CONDITION_POISON)
		or target:hasCondition(CONDITION_CURSED)
end

local ELEM_RESIST_MAP = {
	[COMBAT_FIREDAMAGE] = "fireResPct",
	[COMBAT_ICEDAMAGE] = "iceResPct",
	[COMBAT_ENERGYDAMAGE] = "energyResPct",
	[COMBAT_EARTHDAMAGE] = "earthResPct",
	[COMBAT_DEATHDAMAGE] = "deathResPct",
	[COMBAT_HOLYDAMAGE] = "holyResPct",
	[COMBAT_PHYSICALDAMAGE] = "physResPct"
}

local UNDEF_DAMAGE_COLORS = {
	[11] = TEXTCOLOR_ORANGE,
	[12] = TEXTCOLOR_PURPLE,
	[13] = TEXTCOLOR_LIGHTGREEN,
	[14] = TEXTCOLOR_SKYBLUE,
	[15] = TEXTCOLOR_YELLOW,
	[16] = TEXTCOLOR_YELLOW,
	[17] = TEXTCOLOR_RED,
	[18] = TEXTCOLOR_YELLOW,
	[19] = TEXTCOLOR_LIGHTBLUE,
	[22] = TEXTCOLOR_LIGHTBLUE,
	[23] = TEXTCOLOR_LIGHTGREEN
}

function SuperPromotions.onDrainHealth(target, attacker, typePrimary, damagePrimary, typeSecondary, damageSecondary, colorPrimary, colorSecondary)
	if not target or not attacker or typePrimary == COMBAT_HEALING then
		return typePrimary, damagePrimary, typeSecondary, damageSecondary, colorPrimary, colorSecondary
	end

	local now = os.time()
	local nowMs = os.mtime()
	local stStorage = SuperPromotions.config.storages
	local isPvP = isPvpCombat(attacker, target)

	if typePrimary == COMBAT_UNDEFINEDDAMAGE and attacker:isPlayer() and target:isMonster() then
		colorPrimary = UNDEF_DAMAGE_COLORS[attacker:getVocation():getId()] or TEXTCOLOR_LIGHTGREY
	end

	-- 1) MODIFICADORES OFENSIVOS (Super Promovido atacando; procGuard impede loops)
	if attacker:isPlayer() and SuperPromotions.isSuperPromoted(attacker) and not SuperPromotions.procGuard then
		local aid = attacker:getId()
		local stats, attState = ensureSynced(attacker, nowMs)
		if attState then
			preserveAwakenedItemWear(attacker, attState, "combat")
		end
		local isDirectHit = attState and ((nowMs - (attState.lastActiveCombatMs or 0)) <= 35)

		if stats and attState then
			local mult = 1.0
			local vocId = attacker:getVocation():getId()
			local fireBonus = stats.firePct or 0
			if vocId == 11 and target ~= attacker then
				if (typePrimary == COMBAT_FIREDAMAGE or typePrimary == COMBAT_ENERGYDAMAGE) and target:hasCondition(CONDITION_FIRE) then
					fireBonus = fireBonus + 6
				end
				local heatStacks = SuperPromotions.getClassResource(attacker, "heat")
				if heatStacks > 0 and (typePrimary == COMBAT_FIREDAMAGE or typePrimary == COMBAT_ENERGYDAMAGE or typePrimary == COMBAT_UNDEFINEDDAMAGE) then
					fireBonus = fireBonus + math.floor(heatStacks * 1.5)
				end
				if isDirectHit and heatStacks >= 5 and typePrimary == COMBAT_FIREDAMAGE then
					if SuperPromotions.spawnEmberGround(attacker, target:getPosition()) then
						SuperPromotions.addClassResource(attacker, "heat", -3, 5, 16000, "Calor Arcano", "charge")
					end
				end
			end
			local deathBonus = stats.deathPct or 0
			local energyBonus = stats.energyPct or 0
			local siphonPct = stats.siphonManaPct or 0
			if attacker:getStorageValue(stStorage.voidPactUntil) >= now then
				deathBonus = deathBonus + 12
				siphonPct = siphonPct + 4
			end
			if attacker:getStorageValue(stStorage.tempestSurgeUntil) >= now then
				energyBonus = energyBonus + 10
			end
			if isDirectHit and vocId == 12 and target ~= attacker and (typePrimary == COMBAT_DEATHDAMAGE or typePrimary == COMBAT_ENERGYDAMAGE or typePrimary == COMBAT_UNDEFINEDDAMAGE) then
				local eStacks = SuperPromotions.getClassResource(attacker, "entropy")
				if eStacks >= 3 and (target:hasCondition(CONDITION_CURSED) or (SuperPromotions.activeMarks[target:getId()] and SuperPromotions.activeMarks[target:getId()].kind == "entropy")) and (attState.cds["cls_void_osc"] or 0) <= nowMs then
					attState.cds["cls_void_osc"] = nowMs + 2200
					SuperPromotions.addClassResource(attacker, "entropy", -2, 4, 15000, "Entropia Abissal", "charge")
					mult = mult + 0.06
					local mpGain = math.min(180, math.max(30, math.floor(attacker:getMaxMana() * 0.025)))
					attacker:addMana(mpGain)
					local voidShield = math.min(480, math.max(100, math.floor(attacker:getMaxMana() * 0.04)))
					grantBarrier(attacker, voidShield, 4500)
					sendAffinityHudBuff(attacker, { k = "cls:void_osc", name = "Fissura Entrópica", info = "+" .. mpGain .. " MP", dur = 2200, cat = "util" })
				end
			elseif isDirectHit and vocId == 19 and target ~= attacker and (typePrimary == COMBAT_ENERGYDAMAGE or typePrimary == COMBAT_FIREDAMAGE or typePrimary == COMBAT_UNDEFINEDDAMAGE) then
				local vStacks = SuperPromotions.getClassResource(attacker, "volt")
				if vStacks > 0 then
					energyBonus = energyBonus + vStacks
				end
				if vStacks >= 3 and damagePrimary > 0 then
					if SuperPromotions.triggerVoltChain(attacker, target, math.floor(damagePrimary * 0.48)) > 0 then
						SuperPromotions.addClassResource(attacker, "volt", -1, 5, 16000, "Carga Voltaica", "charge")
					end
				end
			end
			local earthBonus = stats.earthPct or 0
			if attacker:getStorageValue(stStorage.terraSanctuaryUntil) >= now then
				earthBonus = earthBonus + 10
			end
			local execBonus = stats.executePct or 0
			local leechBonus = 0
			if attacker:getStorageValue(stStorage.bloodFrenzyUntil) >= now then
				execBonus = execBonus + 10
				leechBonus = 5
			end
			local holyProcBonus = stats.holyProcPct or 0
			if attacker:getStorageValue(stStorage.holyFocusUntil) >= now then
				holyProcBonus = holyProcBonus + 5
			end
			if attacker:getStorageValue(stStorage.holyQuiverUntil) >= now then
				holyProcBonus = math.min(SuperPromotions.CAPS.holyProcMax, holyProcBonus + 3)
			end

			if typePrimary == COMBAT_FIREDAMAGE and fireBonus > 0 then
				mult = mult + (fireBonus / 100)
			elseif typePrimary == COMBAT_ENERGYDAMAGE and energyBonus > 0 then
				mult = mult + (energyBonus / 100)
				if vocId == 11 then mult = mult + ((fireBonus - (stats.firePct or 0)) / 100) end
			elseif typePrimary == COMBAT_DEATHDAMAGE and deathBonus > 0 then
				mult = mult + (deathBonus / 100)
			elseif typePrimary == COMBAT_EARTHDAMAGE and earthBonus > 0 then
				mult = mult + (earthBonus / 100)
			elseif typePrimary == COMBAT_ICEDAMAGE and (stats.icePct or 0) > 0 then
				mult = mult + (stats.icePct / 100)
			elseif typePrimary == COMBAT_HOLYDAMAGE and (stats.holyPct or 0) > 0 then
				mult = mult + (stats.holyPct / 100)
			elseif typePrimary == COMBAT_PHYSICALDAMAGE then
				local physBonus = stats.physicalPct or 0
				if attacker:getStorageValue(stStorage.bloodFrenzyUntil) >= now then
					physBonus = physBonus + 8
				end
				if physBonus > 0 then
					mult = mult + (physBonus / 100)
				end
			elseif typePrimary == COMBAT_UNDEFINEDDAMAGE and target:isMonster() then
				colorPrimary = UNDEF_DAMAGE_COLORS[vocId] or TEXTCOLOR_LIGHTGREY
				if vocId == 17 and attacker:getStorageValue(stStorage.bloodFrenzyUntil) >= now then
					mult = mult + 0.08
				end
			end

			-- Templar Radiant Citadel no longer penalizes solo/PvE damage

			if execBonus > 0 and target ~= attacker and target:getHealth() <= math.floor(target:getMaxHealth() * 0.4) then
				mult = mult + (execBonus / 100)
			end

			local mark = SuperPromotions.activeMarks[target:getId()]
			if mark and mark.untilTs >= now then
				if (mark.kind == "fire" or mark.kind == "scald") and (typePrimary == COMBAT_FIREDAMAGE or (vocId == 11 and (typePrimary == COMBAT_ENERGYDAMAGE or typePrimary == COMBAT_UNDEFINEDDAMAGE))) then
					mult = mult + (mark.pct or 8) / 100
				elseif (mark.kind == "death" or mark.kind == "entropy") and (typePrimary == COMBAT_DEATHDAMAGE or typePrimary == COMBAT_ENERGYDAMAGE or typePrimary == COMBAT_UNDEFINEDDAMAGE) then
					mult = mult + (mark.pct or 8) / 100
				elseif (mark.kind == "overload" or mark.kind == "volt") and (typePrimary == COMBAT_ENERGYDAMAGE or (vocId == 19 and (typePrimary == COMBAT_FIREDAMAGE or typePrimary == COMBAT_UNDEFINEDDAMAGE))) then
					mult = mult + (mark.pct or 8) / 100
				elseif (mark.kind == "holy" or mark.kind == "seraph") and (typePrimary == COMBAT_HOLYDAMAGE or typePrimary == COMBAT_PHYSICALDAMAGE or typePrimary == COMBAT_FIREDAMAGE or typePrimary == COMBAT_UNDEFINEDDAMAGE) then
					mult = mult + (mark.pct or 8) / 100
				elseif (mark.kind == "ice" or mark.kind == "crystal") and (typePrimary == COMBAT_ICEDAMAGE or (vocId == 14 and (typePrimary == COMBAT_PHYSICALDAMAGE or typePrimary == COMBAT_UNDEFINEDDAMAGE))) then
					mult = mult + (mark.pct or 7) / 100
				elseif (mark.kind == "earth" or mark.kind == "spores") and (typePrimary == COMBAT_EARTHDAMAGE or (vocId == 13 and (typePrimary == COMBAT_PHYSICALDAMAGE or typePrimary == COMBAT_UNDEFINEDDAMAGE))) then
					mult = mult + (mark.pct or 8) / 100
				elseif (mark.kind == "phys" or mark.kind == "bleed" or mark.kind == "hemorrhage") and (typePrimary == COMBAT_PHYSICALDAMAGE or (vocId == 17 and (typePrimary == COMBAT_DEATHDAMAGE or typePrimary == COMBAT_UNDEFINEDDAMAGE))) then
					mult = mult + (mark.pct or 8) / 100
				end
			end

			if isDirectHit and target ~= attacker then
				local sitBonus = 0
				if stats.dotAmpPct > 0 and hasAnyDotCondition(target) then
					sitBonus = sitBonus + stats.dotAmpPct
				end
				if stats.ccAmpPct > 0 and target:hasCondition(CONDITION_PARALYZE) then
					sitBonus = sitBonus + stats.ccAmpPct
				end
				if stats.highManaDmgPct > 0 and attacker:getMana() >= math.floor(attacker:getMaxMana() * 0.70) then
					sitBonus = sitBonus + stats.highManaDmgPct
				end
				if stats.lowHpOffPct > 0 and attacker:getHealth() <= math.floor(attacker:getMaxHealth() * 0.50) then
					sitBonus = sitBonus + stats.lowHpOffPct
				end
				if attState.potionFuryUntilMs >= nowMs and attState.potionFuryPct > 0 then
					sitBonus = sitBonus + attState.potionFuryPct
				end
				if stats.sniperPct > 0 or stats.closeRangePct > 0 then
					local aPos = attacker:getPosition()
					local tPos = target:getPosition()
					if aPos.z == tPos.z then
						local dist = aPos:getDistance(tPos)
						if stats.sniperPct > 0 and dist >= 4 then
							sitBonus = sitBonus + stats.sniperPct
						end
						if stats.closeRangePct > 0 and dist <= 1 then
							sitBonus = sitBonus + stats.closeRangePct
						end
					end
				end
				if sitBonus > 0 then
					mult = mult + (math.min(35, sitBonus) / 100)
				end
			end

			if mult ~= 1.0 and damagePrimary > 0 then
				damagePrimary = math.floor(damagePrimary * mult)
			end

			if isDirectHit and holyProcBonus > 0 and target ~= attacker and typePrimary == COMBAT_PHYSICALDAMAGE and (typeSecondary == COMBAT_NONE or damageSecondary == 0) then
				local pct = isPvP and (holyProcBonus * 0.5) or holyProcBonus
				local bonusHoly = math.max(1, math.floor(damagePrimary * (pct / 100)))
				typeSecondary = COMBAT_HOLYDAMAGE
				damageSecondary = bonusHoly
			end
			if isDirectHit and vocId == 15 and target ~= attacker and typePrimary == COMBAT_PHYSICALDAMAGE and (attState.cds["cls_seraph_proc"] or 0) <= nowMs then
				if math.random(1, 100) <= 22 then
					attState.cds["cls_seraph_proc"] = nowMs + 1500
					SuperPromotions.addSeraphSeal(attacker, target, 6)
				end
			end

			if isDirectHit and siphonPct > 0 and target ~= attacker and (typePrimary == COMBAT_DEATHDAMAGE or typePrimary == COMBAT_ENERGYDAMAGE or (vocId == 12 and typePrimary == COMBAT_UNDEFINEDDAMAGE)) and damagePrimary > 0 then
				local effSiphon = isPvP and (siphonPct * 0.5) or siphonPct
				local manaGain = math.max(1, math.floor(damagePrimary * (effSiphon / 100)))
				attacker:addMana(manaGain)
			end

			if isDirectHit and leechBonus > 0 and target ~= attacker and damagePrimary > 0 then
				local effLeech = isPvP and (leechBonus * 0.5) or leechBonus
				attacker:addHealth(math.max(1, math.floor(damagePrimary * (effLeech / 100))))
			end

			if isDirectHit and target ~= attacker and damagePrimary > 0 then
				if stats.bleedChance > 0 and typePrimary == COMBAT_PHYSICALDAMAGE and (attState.cds["dot_bleed"] or 0) <= nowMs then
					if math.random(1, 100) <= stats.bleedChance then
						attState.cds["dot_bleed"] = nowMs + 1600
						applyAffinityDot(target, aid, CONDITION_BLEEDING, stats.bleedDmg, CONST_ME_DRAWBLOOD, isPvP)
						sendAffinityHudBuff(attacker, { k = "dot_bleed", name = "Sangramento", info = stats.bleedDmg .. "/tick", dur = 1600, cat = "off" })
					end
				end
				if stats.burnChance > 0 and (typePrimary == COMBAT_FIREDAMAGE or typePrimary == COMBAT_PHYSICALDAMAGE) and (attState.cds["dot_burn"] or 0) <= nowMs then
					if math.random(1, 100) <= stats.burnChance then
						attState.cds["dot_burn"] = nowMs + 1600
						applyAffinityDot(target, aid, CONDITION_FIRE, stats.burnDmg, CONST_ME_HITBYFIRE, isPvP)
						sendAffinityHudBuff(attacker, { k = "dot_burn", name = "Queimadura", info = stats.burnDmg .. "/tick", dur = 1600, cat = "off" })
					end
				end
				if stats.poisonChance > 0 and (typePrimary == COMBAT_EARTHDAMAGE or typePrimary == COMBAT_PHYSICALDAMAGE) and (attState.cds["dot_poison"] or 0) <= nowMs then
					if math.random(1, 100) <= stats.poisonChance then
						attState.cds["dot_poison"] = nowMs + 1600
						applyAffinityDot(target, aid, CONDITION_POISON, stats.poisonDmg, CONST_ME_GREEN_RINGS, isPvP)
						sendAffinityHudBuff(attacker, { k = "dot_poison", name = "Veneno Oculto", info = stats.poisonDmg .. "/tick", dur = 1600, cat = "off" })
					end
				end
				if stats.curseChance > 0 and (typePrimary == COMBAT_DEATHDAMAGE or typePrimary == COMBAT_ENERGYDAMAGE or typePrimary == COMBAT_PHYSICALDAMAGE) and (attState.cds["dot_curse"] or 0) <= nowMs then
					if math.random(1, 100) <= stats.curseChance then
						attState.cds["dot_curse"] = nowMs + 1600
						applyAffinityDot(target, aid, CONDITION_CURSED, stats.curseDmg, CONST_ME_MORTAREA, isPvP)
						sendAffinityHudBuff(attacker, { k = "dot_curse", name = "Maldição", info = stats.curseDmg .. "/tick", dur = 1600, cat = "off" })
					end
				end
				if stats.frostSlowChance > 0 and (typePrimary == COMBAT_ICEDAMAGE or typePrimary == COMBAT_PHYSICALDAMAGE) and (attState.cds["frost_slow"] or 0) <= nowMs then
					if math.random(1, 100) <= stats.frostSlowChance then
						attState.cds["frost_slow"] = nowMs + 1800
						applyAffinitySlow(target, stats.frostSlowPct, 2600, CONST_ME_ICETORNADO)
						sendAffinityHudBuff(attacker, { k = "frost_slow", name = "Congelamento", info = "-" .. stats.frostSlowPct .. "% Vel. Alvo", dur = 2600, cat = "off" })
					end
				end
				if stats.chainShockChance > 0 and (typePrimary == COMBAT_ENERGYDAMAGE or typePrimary == COMBAT_PHYSICALDAMAGE) and (attState.cds["chain_shock"] or 0) <= nowMs then
					if math.random(1, 100) <= stats.chainShockChance then
						attState.cds["chain_shock"] = nowMs + 1600
						addEvent(triggerMonsterSplash, 1, aid, target:getId(), target:getPosition(), 2, 2, stats.chainShockDmg, COMBAT_ENERGYDAMAGE, CONST_ME_ENERGYHIT, CONST_ANI_ENERGY)
						sendAffinityHudBuff(attacker, { k = "chain_shock", name = "Descarga em Cadeia", info = stats.chainShockDmg .. " Dano", dur = 1600, cat = "off" })
					end
				end

				local mechs = stats.mechanics
				if mechs and #mechs > 0 then
					local firedExploit, firedEcho, firedRicochet, firedCleave, firedAtkBarrier, firedPulse = false, false, false, false, false, false
					for i = 1, #mechs do
						local m = mechs[i]
						if m.kind == "hybrid_split" and (typeSecondary == COMBAT_NONE or damageSecondary == 0) then
							if not m.fromType or typePrimary == m.fromType then
								local splitAmt = math.min(m.maxDmg or 260, math.max(1, math.floor(damagePrimary * (m.pct or 0.14))))
								if isPvP then splitAmt = math.max(1, math.floor(splitAmt * 0.5)) end
								typeSecondary = m.toType
								damageSecondary = splitAmt
							end
						elseif m.kind == "cond_exploit" and not firedExploit and hasRequiredCondition(target, m.requires) then
							local cdKey = "cond_exploit:" .. (m.id or m.requires)
							if (attState.cds[cdKey] or 0) <= nowMs then
								attState.cds[cdKey] = nowMs + (m.icdMs or 1800)
								local bonus = math.min(m.maxDmg or 420, math.floor(damagePrimary * (m.pctOfHit or 0.25) + (m.baseBonus or 50)))
								if isPvP then bonus = math.max(1, math.floor(bonus * 0.5)) end
								addEvent(triggerEchoStrike, 1, aid, target:getId(), bonus, m.dmgType or typePrimary, m.effect or CONST_ME_HITAREA)
								if (m.splashRadius or 0) > 0 and not isPvP then
									addEvent(triggerMonsterSplash, 1, aid, target:getId(), target:getPosition(), m.splashRadius, 3, math.floor(bonus * 0.65), m.dmgType or typePrimary, m.effect)
								end
								if m.healPct and m.healPct > 0 then
									attacker:addHealth(math.max(10, math.floor(bonus * m.healPct)))
								end
								if m.manaPct and m.manaPct > 0 then
									attacker:addMana(math.max(10, math.floor(bonus * m.manaPct)))
								end
								firedExploit = true
								local meta = getMechMeta(stats, m)
								sendAffinityHudBuff(attacker, { k = cdKey, name = (meta and meta.power) or "Explorar Condição", info = "+" .. bonus .. " Dano", dur = m.icdMs or 1800, cat = "off", tier = (meta and meta.tier) or 1 })
							end
						elseif m.kind == "echo_strike" and not firedEcho then
							local cdKey = "echo:" .. (m.id or tostring(i))
							if (attState.cds[cdKey] or 0) <= nowMs then
								local typeOk = (not m.onlyType) or (typePrimary == m.onlyType)
								if typeOk and math.random(1, 100) <= (m.chance or 20) then
									local icd = m.icdMs or 2400
									attState.cds[cdKey] = nowMs + icd
									local echoDmg = math.min(m.maxDmg or 480, math.max(20, math.floor(damagePrimary * (m.pctOfHit or 0.40))))
									if isPvP then echoDmg = math.max(1, math.floor(echoDmg * 0.5)) end
									addEvent(triggerEchoStrike, m.delayMs or 160, aid, target:getId(), echoDmg, m.dmgType or typePrimary, m.effect or CONST_ME_HITAREA, m.distEffect)
									firedEcho = true
									local meta = getMechMeta(stats, m)
									sendAffinityHudBuff(attacker, { k = cdKey, name = (meta and meta.power) or "Golpe Eco", info = echoDmg .. " Dano", dur = icd, cat = "off", tier = (meta and meta.tier) or 1 })
								end
							end
						elseif m.kind == "charge" and m.trigger == "hit" then
							if not m.onlyType or typePrimary == m.onlyType then
								handleChargeMechanic(attacker, attState, m, nowMs, target, isPvP)
							end
						elseif m.kind == "ricochet" and not firedRicochet then
							local cdKey = "ricochet:" .. (m.id or tostring(i))
							if (attState.cds[cdKey] or 0) <= nowMs and math.random(1, 100) <= (m.chance or 22) then
								local icd = m.icdMs or 1700
								attState.cds[cdKey] = nowMs + icd
								local rDmg = math.min(m.maxDmg or 360, math.max(25, math.floor(damagePrimary * (m.pctOfHit or 0.42))))
								addEvent(triggerMonsterSplash, 1, aid, target:getId(), target:getPosition(), m.radius or 2, m.maxTargets or 2, rDmg, m.dmgType or typePrimary, m.effect or CONST_ME_HITAREA, m.distEffect)
								firedRicochet = true
								local meta = getMechMeta(stats, m)
								sendAffinityHudBuff(attacker, { k = cdKey, name = (meta and meta.power) or "Ricochete", info = rDmg .. " Dano", dur = icd, cat = "off", tier = (meta and meta.tier) or 1 })
							end
						elseif m.kind == "cleave_splash" and not firedCleave then
							local cdKey = "cleave:" .. (m.id or tostring(i))
							if (attState.cds[cdKey] or 0) <= nowMs and math.random(1, 100) <= (m.chance or 22) then
								local icd = m.icdMs or 1800
								attState.cds[cdKey] = nowMs + icd
								local cDmg = math.min(m.maxDmg or 400, math.max(30, math.floor(damagePrimary * (m.pctOfHit or m.pct or 0.36))))
								addEvent(triggerMonsterSplash, 1, aid, target:getId(), target:getPosition(), m.radius or 1, m.maxTargets or 3, cDmg, m.dmgType or typePrimary, m.effect or CONST_ME_GROUNDSHAKER)
								firedCleave = true
								local meta = getMechMeta(stats, m)
								sendAffinityHudBuff(attacker, { k = cdKey, name = (meta and meta.power) or "Corte Amplo", info = cDmg .. " Dano", dur = icd, cat = "off", tier = (meta and meta.tier) or 1 })
							end
						elseif m.kind == "barrier" and m.trigger == "on_attack" and not firedAtkBarrier then
							local cdKey = "barrier:" .. (m.id or "atk")
							if (attState.cds[cdKey] or 0) <= nowMs and ((not m.chance) or (math.random(1, 100) <= m.chance)) then
								local hpPct = (attacker:getHealth() / math.max(1, attacker:getMaxHealth())) * 100
								if hpPct <= (m.hpBelowPct or 100) then
									local bAmt = m.flatAmount or math.floor(attacker:getMaxHealth() * ((m.pctMaxHp or 7) / 100))
									if grantBarrier(attacker, bAmt, m.durationMs or 4500) > 0 then
										attState.cds[cdKey] = nowMs + (m.icdMs or 8000)
										attacker:getPosition():sendMagicEffect(m.effect or CONST_ME_MAGIC_BLUE)
										firedAtkBarrier = true
									end
								end
							end
						elseif m.kind == "ally_pulse" and m.trigger == "hit" and not firedPulse then
							local cdKey = "ally_pulse:" .. (m.id or tostring(i))
							if (attState.cds[cdKey] or 0) <= nowMs then
								if triggerAllyPulse(attacker, m.radius or 4, m.healBase or 100, m.scaleStat or "ml", m.scaleMult or 1.3, m.manaAmount or 0, m.soloFactor or 0.5, m.effect) then
									local icd = m.icdMs or 4500
									attState.cds[cdKey] = nowMs + icd
									firedPulse = true
									local meta = getMechMeta(stats, m)
									sendAffinityHudBuff(attacker, { k = cdKey, name = (meta and meta.power) or "Pulso Vital", info = "Cura Aliada", dur = icd, cat = "heal", tier = (meta and meta.tier) or 1 })
								end
							end
						elseif m.kind == "elemental_mark" then
							local cdKey = "mark:" .. (m.id or m.markKind)
							if (attState.cds[cdKey] or 0) <= nowMs then
								local durSec = m.durationSec or 4
								attState.cds[cdKey] = nowMs + (m.icdMs or 3500)
								SuperPromotions.activeMarks[target:getId()] = {
									kind = m.markKind,
									pct = m.bonusPct or 8,
									untilTs = now + durSec
								}
								if m.effect then
									target:getPosition():sendMagicEffect(m.effect)
								end
								local meta = getMechMeta(stats, m)
								sendAffinityHudBuff(attacker, { k = cdKey, name = (meta and meta.power) or "Marca Elemental", info = string.format("+%d%% %s", m.bonusPct or 8, tostring(m.markKind or "")), dur = durSec * 1000, cat = "off", tier = (meta and meta.tier) or 1 })
							end
						elseif m.kind == "vital_leech_proc" and m.trigger == "hit" then
							local cdKey = "vital:" .. (m.id or tostring(i))
							if (attState.cds[cdKey] or 0) <= nowMs and math.random(1, 100) <= (m.chance or 25) then
								local hpPct = (attacker:getHealth() / math.max(1, attacker:getMaxHealth())) * 100
								if hpPct <= (m.hpBelowPct or 100) then
									local icd = m.icdMs or 2000
									attState.cds[cdKey] = nowMs + icd
									local infoParts = {}
									if m.healPctMaxHp and m.healPctMaxHp > 0 then
										local hAmt = math.max(25, math.floor(attacker:getMaxHealth() * (m.healPctMaxHp / 100)))
										attacker:addHealth(hAmt)
										infoParts[#infoParts + 1] = "+" .. hAmt .. " HP"
									end
									if m.manaPctMaxMana and m.manaPctMaxMana > 0 then
										local mAmt = math.max(20, math.floor(attacker:getMaxMana() * (m.manaPctMaxMana / 100)))
										attacker:addMana(mAmt)
										infoParts[#infoParts + 1] = "+" .. mAmt .. " MP"
									end
									if m.effect then attacker:getPosition():sendMagicEffect(m.effect) end
									local meta = getMechMeta(stats, m)
									sendAffinityHudBuff(attacker, { k = cdKey, name = (meta and meta.power) or "Sifão Vital", info = table.concat(infoParts, " "), dur = icd, cat = "heal", tier = (meta and meta.tier) or 1 })
								end
							end
						end
					end
				end
			end
		end
	end

	-- 2) MODIFICADORES DEFENSIVOS, BARREIRA, ESQUIVA, ULTIMO RECURSO E CONTRA-ATAQUE
	if target:isPlayer() and SuperPromotions.isSuperPromoted(target) then
		local tid = target:getId()
		local stats, defState = ensureSynced(target, nowMs)
		if defState then
			preserveAwakenedItemWear(target, defState, "combat")
		end
		local caps = SuperPromotions.CAPS

		if stats and defState then
			local effDodge = math.min(caps.dodgeMax, (stats.dodgePct or 0) + (defState.capDodgeBonus or 0))
			if effDodge > 0 and attacker ~= target and not SuperPromotions.procGuard and damagePrimary > 0 then
				local lastDodge = SuperPromotions.dodgeCooldowns[tid] or 0
				if (nowMs - lastDodge) >= 1200 and math.random(1, 100) <= effDodge then
					SuperPromotions.dodgeCooldowns[tid] = nowMs
					target:getPosition():sendMagicEffect(CONST_ME_POFF)
					local emittedDodge = false
					if stats.mechanics then
						for i = 1, #stats.mechanics do
							local m = stats.mechanics[i]
							if m.kind == "dodge_react" then
								local cdKey = "dodge_react:" .. (m.id or tostring(i))
								if (defState.cds[cdKey] or 0) <= nowMs then
									local icd = m.icdMs or 2000
									defState.cds[cdKey] = nowMs + icd
									local meta = getMechMeta(stats, m)
									if m.hasteSpeed and m.hasteSpeed > 0 then
										local hMs = m.hasteMs or 7500
										applyTempHaste(target, m.hasteSpeed, hMs)
										emittedDodge = true
										sendAffinityHudBuff(target, { k = "dodge_haste", name = (meta and meta.power) or "Reflexo de Esquiva", info = "+" .. m.hasteSpeed .. " Vel.", dur = hMs, cat = "def", tier = (meta and meta.tier) or 1 })
									end
									if m.manaGainPct and m.manaGainPct > 0 then
										target:addMana(math.max(20, math.floor(target:getMaxMana() * (m.manaGainPct / 100))))
									end
									if m.healGainPct and m.healGainPct > 0 then
										target:addHealth(math.max(30, math.floor(target:getMaxHealth() * (m.healGainPct / 100))))
									end
									if m.counterDmg and m.counterDmg > 0 then
										local tPos = target:getPosition()
										local aPos = attacker:getPosition()
										if tPos.z == aPos.z and tPos:getDistance(aPos) <= 6 then
											local cDmg = math.floor(m.counterDmg + getScaleStatValue(target, m.scaleStat or "distance") * (m.scaleMult or 0.9))
											if isPvP then cDmg = math.max(1, math.floor(cDmg * 0.5)) end
											addEvent(triggerEchoStrike, 1, tid, attacker:getId(), cDmg, m.dmgType or COMBAT_PHYSICALDAMAGE, m.effect or CONST_ME_HITAREA, m.distEffect)
										end
									end
									if not emittedDodge then
										emittedDodge = true
										sendAffinityHudBuff(target, { k = cdKey, name = (meta and meta.power) or "Contra-Esquiva", info = "Ativada", dur = icd, cat = "def", tier = (meta and meta.tier) or 1 })
									end
								end
							elseif m.kind == "barrier" and m.trigger == "on_dodge" then
								local cdKey = "barrier:" .. (m.id or "dodge")
								if (defState.cds[cdKey] or 0) <= nowMs then
									local bAmt = math.floor(target:getMaxHealth() * ((m.pctMaxHp or 6) / 100))
									if grantBarrier(target, bAmt, m.durationMs or 4000) > 0 then
										defState.cds[cdKey] = nowMs + (m.icdMs or 7000)
									end
								end
							end
						end
					end
					if not emittedDodge then
						sendAffinityHudBuff(target, { k = "dodge", name = "Esquiva", info = "Dano Evitado", dur = 1200, cat = "def" })
					end
					return typePrimary, 0, typeSecondary, 0, colorPrimary, colorSecondary
				end
			end

			if defState.barrier.amount > 0 then
				if defState.barrier.untilMs < nowMs then
					defState.barrier.amount = 0
				elseif attacker ~= target and (damagePrimary + damageSecondary) > 0 then
					local absorbed = 0
					if damagePrimary > 0 then
						local take = math.min(defState.barrier.amount, damagePrimary)
						damagePrimary = damagePrimary - take
						defState.barrier.amount = defState.barrier.amount - take
						absorbed = absorbed + take
					end
					if damageSecondary > 0 and defState.barrier.amount > 0 then
						local take2 = math.min(defState.barrier.amount, damageSecondary)
						damageSecondary = damageSecondary - take2
						defState.barrier.amount = defState.barrier.amount - take2
						absorbed = absorbed + take2
					end
					if absorbed > 0 then
						target:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
						if defState.barrier.amount <= 0 then
							sendAffinityHudBuff(target, { k = "barrier", name = "Barreira de Absorção", dur = 0, rem = 0, val = 0, cat = "def" })
						else
							sendAffinityHudUpdate(target, { k = "barrier", val = defState.barrier.amount, info = defState.barrier.amount .. " HP", rem = math.max(0, defState.barrier.untilMs - nowMs) })
						end
					end
					if damagePrimary == 0 and damageSecondary == 0 then
						return typePrimary, 0, typeSecondary, 0, colorPrimary, colorSecondary
					end
				end
			end

			local equipReduction = stats.reductionPct or 0
			if (stats.lowHpDefPct or 0) > 0 and target:getHealth() <= math.floor(target:getMaxHealth() * 0.45) then
				equipReduction = equipReduction + stats.lowHpDefPct
			end
			if (stats.boxDefPct or 0) > 0 and attacker ~= target then
				local tPos = target:getPosition()
				local aPos = attacker:getPosition()
				if tPos.z == aPos.z and tPos:getDistance(aPos) <= 1 then
					equipReduction = equipReduction + stats.boxDefPct
				end
			end
			if (stats.manaShieldEffPct or 0) > 0 and target:hasCondition(CONDITION_MANASHIELD) then
				equipReduction = equipReduction + stats.manaShieldEffPct
			end
			local resKey = ELEM_RESIST_MAP[typePrimary]
			if resKey and (stats[resKey] or 0) > 0 then
				equipReduction = equipReduction + stats[resKey]
			end
			equipReduction = math.min(caps.reductionEquipMax, equipReduction)

			local buffReduction = 0
			if target:getStorageValue(stStorage.voidAegisUntil) >= now then buffReduction = buffReduction + 15 end
			if target:getStorageValue(stStorage.wardenWardUntil) >= now then buffReduction = buffReduction + 14 end
			if target:getStorageValue(stStorage.templarBastionUntil) >= now then buffReduction = buffReduction + 14 end
			if target:getStorageValue(stStorage.ironStanceUntil) >= now then buffReduction = buffReduction + 16 end
			if target:getStorageValue(stStorage.templarCitadelUntil) >= now then buffReduction = buffReduction + 16 end
			if target:getStorageValue(stStorage.jadeBambooUntil) >= now then buffReduction = buffReduction + 12 end
			if MonkSystem and MonkSystem.getVirtueModifiers then
				local mods = MonkSystem.getVirtueModifiers(target)
				if mods and mods.mitigationBonus > 0 then
					buffReduction = buffReduction + mods.mitigationBonus
				end
			end

			if attacker:isMonster() then
				local attMark = SuperPromotions.activeMarks[attacker:getId()]
				if attMark and attMark.kind == "entropy" and attMark.untilTs >= now then
					buffReduction = buffReduction + 10
				end
			end
			buffReduction = math.min(caps.reductionBuffMax or 18, buffReduction)

			local totalReduction = equipReduction + buffReduction
			if totalReduction > 0 then
				totalReduction = math.min(caps.reductionTotalMax, totalReduction)
				local factor = 1 - (totalReduction / 100)
				if damagePrimary > 0 then damagePrimary = math.max(1, math.floor(damagePrimary * factor)) end
				if damageSecondary > 0 then damageSecondary = math.max(1, math.floor(damageSecondary * factor)) end
			end

			local dmgAmpTaken = stats.berserkTakenPct or 0
			if target:getStorageValue(stStorage.infernoOverdriveUntil) >= now and typePrimary == COMBAT_PHYSICALDAMAGE then
				dmgAmpTaken = dmgAmpTaken + 8
			end
			if target:getStorageValue(stStorage.voidPactUntil) >= now then dmgAmpTaken = dmgAmpTaken + 10 end
			if target:getStorageValue(stStorage.bloodFrenzyUntil) >= now then dmgAmpTaken = dmgAmpTaken + 10 end

			local targetVocId = target:getVocation():getId()
			local defGuarded = SuperPromotions.procGuard or SuperPromotions.reflectGuard or ((SuperPromotions.reflectDepth or 0) > 0)
			if targetVocId == 14 and not defGuarded and attacker ~= target and target:getStorageValue(stStorage.frostMirrorUntil) >= now then
				local charges = math.max(0, target:getStorageValue(stStorage.frostMirrorCharges))
				if charges <= 0 then
					charges = 1
				end
				local incTotal = math.abs(damagePrimary) + math.abs(damageSecondary)
				if incTotal >= math.floor(math.max(1, target:getMaxHealth()) * 0.03) and (defState.cds["cls_mirror_icd"] or 0) <= nowMs then
					defState.cds["cls_mirror_icd"] = nowMs + 250
					local mitRatio = (charges >= 2) and 0.78 or 0.85
					if damagePrimary > 0 then damagePrimary = math.max(1, math.floor(damagePrimary * mitRatio)) end
					if damageSecondary > 0 then damageSecondary = math.max(1, math.floor(damageSecondary * mitRatio)) end
					target:getPosition():sendMagicEffect(CONST_ME_FROST_NOVA or CONST_ME_ICEATTACK)
					charges = charges - 1
					if charges <= 0 then
						target:setStorageValue(stStorage.frostMirrorUntil, -1)
						target:setStorageValue(stStorage.frostMirrorCharges, -1)
						sendAffinityHudBuff(target, { k = "cls:frost_mirror", name = "Espelho Permafrost", dur = 0, rem = 0, cat = "def" })
					else
						target:setStorageValue(stStorage.frostMirrorCharges, charges)
						sendAffinityHudBuff(target, { k = "cls:frost_mirror", name = "Espelho Permafrost", info = charges .. "/2 Carga", dur = math.max(1000, (target:getStorageValue(stStorage.frostMirrorUntil) - now) * 1000), cat = "def" })
					end
					if attacker:isMonster() and not attacker:getMaster() then
						applyAffinitySlow(attacker, 35, 3000, CONST_ME_ICEATTACK)
						SuperPromotions.addCrystalStack(target, attacker, 1, 6)
					elseif isPvP then
						applyAffinitySlow(attacker, 25, 1800, CONST_ME_ICEATTACK)
					end
				end
			end
			if targetVocId == 13 and not defGuarded and attacker ~= target and isOutsidePz(target) and damagePrimary > 0 then
				local sapActive = (target:getStorageValue(stStorage.terraSapShield) >= now) or (target:getStorageValue(stStorage.terraSanctuaryUntil) >= now)
				if sapActive and (defState.cds["cls_terra_thorns"] or 0) <= nowMs then
					local tPos = target:getPosition()
					local aPos = attacker:getPosition()
					if tPos.z == aPos.z and tPos:getDistance(aPos) <= 5 then
						defState.cds["cls_terra_thorns"] = nowMs + 1400
						local thornDmg = math.min(340, math.max(55, math.floor(45 + target:getMagicLevel() * 1.9)))
						if isPvP then
							thornDmg = math.max(1, math.floor(thornDmg * 0.5))
						end
						local thornType = COMBAT_EARTHDAMAGE
						if attacker:isMonster() and attacker:getType() then
							-- Respect monster earth immunity cleanly via Physical spines
							local mInfo = attacker:getType()
							local ePct = mInfo.getElementList and mInfo:getElementList()[COMBAT_EARTHDAMAGE] or 0
							if ePct >= 85 or attacker:isImmune(COMBAT_EARTHDAMAGE) then
								thornType = COMBAT_PHYSICALDAMAGE
								thornDmg = math.max(1, math.floor(thornDmg * 0.65))
							end
						end
						safeReflectCombat(tid, attacker, thornType, thornDmg, CONST_ME_CARNIPHILA, CONST_ANI_VERDANT_THORN or CONST_ANI_SMALLEARTH)
						SuperPromotions.activeMarks[attacker:getId()] = { kind = "spores", pct = 8, untilTs = now + 6 }
						sendAffinityHudBuff(target, { k = "cls:terra_thorns", name = "Espinhos Reativos", info = thornDmg .. " Dano", dur = 1400, cat = "def" })
					end
				end
			end
			if targetVocId == 16 and not defGuarded and attacker ~= target and isOutsidePz(target) and (defState.cds["cls_bastion_hit"] or 0) <= nowMs then
				local tPos = target:getPosition()
				local aPos = attacker:getPosition()
				if tPos.z == aPos.z and tPos:getDistance(aPos) <= 2 then
					defState.cds["cls_bastion_hit"] = nowMs + 2200
					local bCount = SuperPromotions.addClassResource(target, "bastion", 1, 4, 15000, "Carga de Bastião", "charge")
					if bCount >= 3 then
						SuperPromotions.triggerBastionConcussion(target, tPos)
					end
				end
			end
			if targetVocId == 22 and not defGuarded and attacker ~= target and isOutsidePz(target) and target:getStorageValue(stStorage.stormMantraUntil) >= now and (defState.cds["cls_storm_mantra_arc"] or 0) <= nowMs then
				local tPos = target:getPosition()
				local aPos = attacker:getPosition()
				if tPos.z == aPos.z and tPos:getDistance(aPos) <= 3 then
					defState.cds["cls_storm_mantra_arc"] = nowMs + 1500
					local arcDmg = math.min(190, math.max(55, math.floor(45 + target:getEffectiveSkillLevel(SKILL_FIST) * 1.15)))
					if isPvP then arcDmg = math.max(1, math.floor(arcDmg * 0.5)) end
					safeReflectCombat(tid, attacker, COMBAT_ENERGYDAMAGE, arcDmg, CONST_ME_STORM_PALM or CONST_ME_ENERGYHIT, CONST_ANI_STORM_CHI)
				end
			end
			if targetVocId == 23 and not defGuarded and attacker ~= target and isOutsidePz(target) and target:getStorageValue(stStorage.jadeBambooUntil) >= now and (defState.cds["cls_jade_thorns"] or 0) <= nowMs then
				local tPos = target:getPosition()
				local aPos = attacker:getPosition()
				if tPos.z == aPos.z and tPos:getDistance(aPos) <= 2 then
					defState.cds["cls_jade_thorns"] = nowMs + 1800
					SuperPromotions.addClassResource(target, "jade_seal", 1, 4, 15000, "Selo de Jade", "def")
					local jDmg = math.min(165, math.max(45, math.floor(40 + target:getEffectiveSkillLevel(SKILL_FIST) * 0.95)))
					if isPvP then jDmg = math.max(1, math.floor(jDmg * 0.5)) end
					safeReflectCombat(tid, attacker, COMBAT_EARTHDAMAGE, jDmg, CONST_ME_JADE_PALM or CONST_ME_SMALLPLANTS, CONST_ANI_JADE_CHI)
				end
			end
			if targetVocId == 18 and not defGuarded and attacker ~= target and isOutsidePz(target) and (defState.cds["cls_templar_fervor"] or 0) <= nowMs then
				local tPos = target:getPosition()
				local aPos = attacker:getPosition()
				if tPos.z == aPos.z and tPos:getDistance(aPos) <= 5 then
					defState.cds["cls_templar_fervor"] = nowMs + 1400
					SuperPromotions.addClassResource(target, "fervor", 1, 5, 14000, "Fervor da Égide", "charge")
				end
			end
			if dmgAmpTaken > 0 then
				local ampFactor = 1 + (dmgAmpTaken / 100)
				if damagePrimary > 0 then damagePrimary = math.floor(damagePrimary * ampFactor) end
				if damageSecondary > 0 then damageSecondary = math.floor(damageSecondary * ampFactor) end
			end

			if not SuperPromotions.procGuard and attacker ~= target and (damagePrimary + damageSecondary) > 0 then
				local incoming = damagePrimary + damageSecondary
				local maxHp = math.max(1, target:getMaxHealth())
				local curHp = target:getHealth()
				local tGuid = target:getGuid()

				if stats.mechanics then
					local firedDefBarrier, firedCounter, firedMsAbsorb = false, false, false
					for i = 1, #stats.mechanics do
						local m = stats.mechanics[i]
						if m.kind == "last_stand" then
							local nextHp = curHp - incoming
							if incoming >= math.floor(maxHp * 0.12) and nextHp <= math.floor(maxHp * ((m.thresholdPct or 28) / 100)) then
								if (SuperPromotions.lastStandCds[tGuid] or 0) <= nowMs then
									local icd = m.icdMs or 50000
									SuperPromotions.lastStandCds[tGuid] = nowMs + icd
									local mitFactor = 1 - ((m.hitMitigatePct or 35) / 100)
									if damagePrimary > 0 then damagePrimary = math.max(1, math.floor(damagePrimary * mitFactor)) end
									if damageSecondary > 0 then damageSecondary = math.max(1, math.floor(damageSecondary * mitFactor)) end
									if m.cleanse then
										target:removeCondition(CONDITION_PARALYZE)
										target:removeCondition(CONDITION_BLEEDING)
									end
									grantBarrier(target, math.floor(maxHp * ((m.barrierPct or 12) / 100)), 4500)
									target:getPosition():sendMagicEffect(m.effect or CONST_ME_HOLYAREA)
									local meta = getMechMeta(stats, m)
									sendAffinityHudBuff(target, { k = "last_stand", name = (meta and meta.power) or "Último Recurso", info = string.format("-%d%% Dano (Recarga)", m.hitMitigatePct or 35), dur = icd, cat = "def", tier = (meta and meta.tier) or 1 })
								end
							end
						elseif m.kind == "mana_shield_absorb" and not firedMsAbsorb and target:hasCondition(CONDITION_MANASHIELD) and target:getMana() > 0 then
							local cdKey = "ms_absorb:" .. (m.id or tostring(i))
							if (defState.cds[cdKey] or 0) <= nowMs then
								local icd = m.icdMs or 2500
								defState.cds[cdKey] = nowMs + icd
								local infoTxt = "Mana Shield"
								if m.manaRestore and m.manaRestore > 0 then
									target:addMana(m.manaRestore)
									infoTxt = "+" .. m.manaRestore .. " MP"
								end
								if m.healHpPct and m.healHpPct > 0 then
									local hAmt = math.max(25, math.floor(maxHp * (m.healHpPct / 100)))
									target:addHealth(hAmt)
									infoTxt = "+" .. hAmt .. " HP"
								end
								if m.convertBarrierPct and m.convertBarrierPct > 0 then
									grantBarrier(target, math.floor(maxHp * (m.convertBarrierPct / 100)), 4000)
									infoTxt = "Barreira"
								end
								if m.effect then target:getPosition():sendMagicEffect(m.effect) end
								firedMsAbsorb = true
								local meta = getMechMeta(stats, m)
								sendAffinityHudBuff(target, { k = cdKey, name = (meta and meta.power) or "Égide Arcana", info = infoTxt, dur = icd, cat = "def", tier = (meta and meta.tier) or 1 })
							end
						elseif m.kind == "barrier" and m.trigger == "on_hurt" and not firedDefBarrier then
							local cdKey = "barrier:" .. (m.id or "hurt")
							if (defState.cds[cdKey] or 0) <= nowMs and incoming >= math.floor(maxHp * ((m.minHitPct or 3) / 100)) and ((not m.chance) or (math.random(1, 100) <= m.chance)) then
								local bAmt = m.flatAmount or math.floor(maxHp * ((m.pctMaxHp or 8) / 100))
								if grantBarrier(target, bAmt, m.durationMs or 4500) > 0 then
									defState.cds[cdKey] = nowMs + (m.icdMs or 8000)
									target:getPosition():sendMagicEffect(m.effect or CONST_ME_MAGIC_BLUE)
									firedDefBarrier = true
								end
							end
						elseif m.kind == "shield_counter" and not firedCounter and typePrimary == COMBAT_PHYSICALDAMAGE then
							local cdKey = "shield_cnt:" .. (m.id or tostring(i))
							if (defState.cds[cdKey] or 0) <= nowMs and ((not m.chance) or (math.random(1, 100) <= m.chance)) then
								local tPos = target:getPosition()
								local aPos = attacker:getPosition()
								if tPos.z == aPos.z and tPos:getDistance(aPos) <= 2 then
									local icd = m.icdMs or 2200
									defState.cds[cdKey] = nowMs + icd
									local scDmg = math.floor((m.baseDmg or 55) + getScaleStatValue(target, m.scaleStat or "shielding") * (m.scaleMult or 2.2))
									if isPvP then scDmg = math.max(1, math.floor(scDmg * 0.5)) end
									addEvent(triggerEchoStrike, 1, tid, attacker:getId(), scDmg, m.dmgType or COMBAT_HOLYDAMAGE, m.effect or CONST_ME_HOLYDAMAGE)
									if m.applySlow then
										applyAffinitySlow(attacker, 25, 2200, CONST_ME_ICETORNADO)
									end
									if m.healSelf and m.healSelf > 0 then
										target:addHealth(m.healSelf)
									end
									firedCounter = true
									local meta = getMechMeta(stats, m)
									sendAffinityHudBuff(target, { k = cdKey, name = (meta and meta.power) or "Contra-Ataque", info = scDmg .. " Dano", dur = icd, cat = "def", tier = (meta and meta.tier) or 1 })
								end
							end
						elseif m.kind == "charge" and m.trigger == "hurt" then
							handleChargeMechanic(target, defState, m, nowMs, attacker, isPvP)
						elseif m.kind == "vital_leech_proc" and m.trigger == "hurt" then
							local cdKey = "vital_hurt:" .. (m.id or tostring(i))
							if (defState.cds[cdKey] or 0) <= nowMs and math.random(1, 100) <= (m.chance or 25) then
								if (curHp / maxHp) * 100 <= (m.hpBelowPct or 100) then
									local icd = m.icdMs or 2500
									defState.cds[cdKey] = nowMs + icd
									local infoParts = {}
									if m.healPctMaxHp and m.healPctMaxHp > 0 then
										local hAmt = math.max(25, math.floor(maxHp * (m.healPctMaxHp / 100)))
										target:addHealth(hAmt)
										infoParts[#infoParts + 1] = "+" .. hAmt .. " HP"
									end
									if m.manaPctMaxMana and m.manaPctMaxMana > 0 then
										local mAmt = math.max(20, math.floor(target:getMaxMana() * (m.manaPctMaxMana / 100)))
										target:addMana(mAmt)
										infoParts[#infoParts + 1] = "+" .. mAmt .. " MP"
									end
									local meta = getMechMeta(stats, m)
									sendAffinityHudBuff(target, { k = cdKey, name = (meta and meta.power) or "Sifão Vital", info = table.concat(infoParts, " "), dur = icd, cat = "heal", tier = (meta and meta.tier) or 1 })
								end
							end
						end
					end
				end

				if not defGuarded and (SuperPromotions.reflectDepth or 0) == 0 then
					local totalReflect = stats.reflectPct or 0
					if target:getStorageValue(stStorage.ironStanceUntil) >= now then totalReflect = totalReflect + 6 end
					if target:getStorageValue(stStorage.templarCitadelUntil) >= now then totalReflect = totalReflect + 8 end

					if totalReflect > 0 and (damagePrimary + damageSecondary) > 0 then
						local aidKey = attacker:getId()
						local refCds = defState.reflectCds
						if not refCds then
							refCds = {}
							defState.reflectCds = refCds
						end
						if (refCds[aidKey] or 0) <= nowMs then
							local tPos = target:getPosition()
							local aPos = attacker:getPosition()
							if tPos.z == aPos.z then
								local dist = tPos:getDistance(aPos)
								local isClosePhys = (typePrimary == COMBAT_PHYSICALDAMAGE and dist <= 2)
								local isTemplarMagic = (targetVocId == 18 and dist <= 5)
								if isClosePhys or isTemplarMagic then
									local effReflect = math.min(caps.reflectTotalMax, totalReflect)
									local incSum = math.max(0, damagePrimary) + math.max(0, damageSecondary)
									local rate = isClosePhys and (effReflect / 100) or ((effReflect * 0.5) / 100)
									local reflectDmg = math.floor(incSum * rate)
									local reflectCap = math.max(50, math.floor(maxHp * (isClosePhys and 0.15 or 0.10)))
									reflectDmg = math.min(reflectCap, reflectDmg)
									if isPvP then
										reflectDmg = math.min(480, math.max(1, math.floor(reflectDmg * 0.5)))
									end
									if reflectDmg > 0 then
										refCds[aidKey] = nowMs + 450
										local fx = isClosePhys and CONST_ME_HOLYDAMAGE or (CONST_ME_AEGIS_RETRIBUTION or CONST_ME_HOLYAREA)
										local dFx = (not isClosePhys and dist > 1) and CONST_ANI_SMALLHOLY or nil
										safeReflectCombat(tid, attacker, COMBAT_HOLYDAMAGE, reflectDmg, fx, dFx)
									end
								end
							end
						end
					end
				end
			end
		end
	end

	return typePrimary, damagePrimary, typeSecondary, damageSecondary, colorPrimary, colorSecondary
end

local function formatAffinityClassList(names)
	local n = #names
	if n == 0 then
		return ""
	elseif n == 1 then
		return names[1]
	elseif n == 2 then
		return names[1] .. " ou " .. names[2]
	end
	return table.concat(names, ", ", 1, n - 1) .. " ou " .. names[n]
end

local function getTierWakeLabel(tier)
	if tier == 3 then
		return "Despertar Astral"
	elseif tier == 2 then
		return "Despertar Primordial"
	end
	return "Despertar Inicial"
end

function SuperPromotions.getLookAffinityText(viewer, item)
	if not viewer or not item or not viewer:isPlayer() then
		return nil
	end
	local canonicalId = SuperPromotions.resolveAffinityId(item:getId())
	local entry = SuperPromotions.AFFINITY_ITEMS[canonicalId]
	if not entry then
		return nil
	end

	local tiers = SuperPromotions.getItemTiers(canonicalId, entry)
	local minTier = tiers[1] or 1
	local maxTier = tiers[#tiers] or minTier
	local isMulti = (#tiers > 1)
	local tierLabel = getTierWakeLabel(minTier)
	if isMulti then
		local tParts = {}
		for i = 1, #tiers do
			tParts[#tParts + 1] = "T" .. tiers[i]
		end
		tierLabel = "Multi-Tier " .. table.concat(tParts, " / ")
	end
	local t2ReqLvl = SuperPromotions.config.tier2RequiredLevel or 550
	local t3ReqLvl = SuperPromotions.config.tier3RequiredLevel or 700

	local compatNames = {}
	local displayOrder = { 11, 12, 19, 13, 14, 15, 16, 17, 18, 22, 23 }
	local firstVocTbl = SuperPromotions.getEntryVocTableForTier(entry, minTier)
	for i = 1, #displayOrder do
		local id = displayOrder[i]
		if firstVocTbl and firstVocTbl[id] and SuperPromotions.CLASSES[id] then
			compatNames[#compatNames + 1] = SuperPromotions.CLASSES[id].name
		end
	end
	local compatStr = formatAffinityClassList(compatNames)

	if not SuperPromotions.isSuperPromoted(viewer) then
		if minTier == 3 then
			if compatStr ~= "" then
				return string.format(
					"\n[Potencial Adormecido (%s)]: Esta relíquia suprema 401+ guarda uma essência astral compatível com %s. Requer Super Classe, Despertar Primordial (Tier 2), Nível %d+ e a jornada do Despertar Astral.",
					tierLabel, compatStr, t3ReqLvl
				)
			end
			return string.format("\n[Potencial Adormecido (%s)]: Requer Super Classe, Despertar Primordial (Tier 2), Nível %d+ e concluir o Despertar Astral.", tierLabel, t3ReqLvl)
		elseif minTier == 2 then
			if compatStr ~= "" then
				return string.format(
					"\n[Potencial Adormecido (%s)]: Esta relíquia primordial guarda uma essência compatível com %s. Requer Super Classe, Nível %d+ e a jornada do Despertar Primordial.",
					tierLabel, compatStr, t2ReqLvl
				)
			end
			return string.format("\n[Potencial Adormecido (%s)]: Requer Super Classe, Nível %d+ e concluir o Despertar Primordial.", tierLabel, t2ReqLvl)
		end
		if compatStr ~= "" then
			return string.format(
				"\n[Potencial Adormecido (%s)]: Esta peça guarda uma essência oculta na forja que apenas a maestria de %s consegue extrair.",
				tierLabel, compatStr
			)
		end
		return string.format("\n[Potencial Adormecido (%s)]: Esta peça guarda um poder oculto acessível apenas pela maestria de uma Super Classe.", tierLabel)
	end

	local vocId = viewer:getVocation():getId()
	local isTheOthers = isStaffTheOthers(viewer)
	local t2Ok = SuperPromotions.hasTier2Unlocked(viewer)
	local t3Ok = t2Ok and SuperPromotions.hasTier3Unlocked(viewer)
	local activeTier, activeList, nextLockedTier, _, lowestTier, lowestList =
		SuperPromotions.getEffectiveTierForPlayer(canonicalId, viewer, vocId, entry, isTheOthers, t2Ok, t3Ok)

	if isTheOthers and vocId == THE_OTHERS_VOC_ID and #activeList > 0 then
		local parts = {}
		for _, pairAff in ipairs(activeList) do
			local srcCls = SuperPromotions.CLASSES[pairAff.vocId]
			parts[#parts + 1] = string.format("[%s] %s: %s", srcCls and srcCls.name or ("Vocação " .. pairAff.vocId), pairAff.aff.power or "", pairAff.aff.desc or "")
		end
		return string.format("\n[Poder Oculto Extraído (Tier %d - The Others)]:\n%s", activeTier or maxTier, table.concat(parts, "\n"))
	end

	if #activeList > 0 and activeTier ~= nil then
		local aff = activeList[1].aff
		local classInfo = SuperPromotions.CLASSES[vocId]
		SuperPromotions.recordAffinityDiscovery(viewer, canonicalId, vocId, activeTier, aff.power)

		local wearNote = ""
		local wearSpec = SuperPromotions.TEMPORARY_WEAR_ITEMS[item:getId()] or SuperPromotions.TEMPORARY_WEAR_ITEMS[canonicalId]
		if wearSpec then
			if wearSpec.mode == "infinite" then
				wearNote = "\n[Desgaste Anulado]: Infinito enquanto extraído por esta Super Classe."
			elseif wearSpec.mode == "slow_dur" then
				wearNote = string.format("\n[Desgaste Reduzido]: Dura %s mais enquanto extraído por esta Super Classe.", wearSpec.multLabel or "2x")
			elseif wearSpec.mode == "slow_charge" then
				wearNote = string.format("\n[Cargas Preservadas]: %d%% de chance de poupar carga nesta Super Classe.", wearSpec.savePct or 0)
			end
		end

		local dormantNextNote = ""
		if nextLockedTier == 2 then
			dormantNextNote = string.format(
				"\n[Potencial Superior Adormecido -> Tier 2 (Despertar Primordial)]: Exige Nível %d+ E concluir a Quest Despertar Primordial (fale {primordial} com Archon Aurelius em Thais).",
				t2ReqLvl
			)
		elseif nextLockedTier == 3 then
			if not t2Ok then
				dormantNextNote = string.format(
					"\n[Potencial Superior Adormecido -> Tier 3 (Despertar Astral)]: Exige concluir a Quest Despertar Primordial (Tier 2, Nv. %d+ - {primordial}) E a Quest Despertar Astral no Nível %d+ ({astral} com Archon Aurelius em Thais).",
					t2ReqLvl, t3ReqLvl
				)
			else
				dormantNextNote = string.format(
					"\n[Potencial Superior Adormecido -> Tier 3 (Despertar Astral)]: Exige Nível %d+ E concluir a Quest Despertar Astral (fale {astral} com Archon Aurelius em Thais).",
					t3ReqLvl
				)
			end
		end

		return string.format(
			"\n[Poder Oculto Extraído (Tier %d - %s)]: %s\nDespertado pela maestria da sua Super Classe: %s%s%s",
			activeTier, classInfo.name, aff.power, aff.desc, wearNote, dormantNextNote
		)
	end

	if #lowestList > 0 then
		local classInfo = SuperPromotions.CLASSES[vocId]
		if lowestTier == 2 then
			return string.format(
				"\n[Potencial Oculto Adormecido (Despertar Primordial - %s)]: Compatível com sua Super Classe, mas sua essência primordial (Tier 2) permanece selada e requer Nível %d+ e o Despertar Primordial (fale {primordial} com Archon Aurelius em Thais).",
				classInfo.name, t2ReqLvl
			)
		elseif lowestTier == 3 then
			if not t2Ok then
				return string.format(
					"\n[Potencial Oculto Adormecido (Despertar Astral - %s)]: Relíquia suprema (Tier 3, Lv. 401+) compatível com sua Super Classe! Para despertá-la, conclua primeiro o Despertar Primordial (Tier 2, Nv. %d+ - {primordial}) e depois o Despertar Astral no Nível %d+ ({astral} com Archon Aurelius em Thais).",
					classInfo.name, t2ReqLvl, t3ReqLvl
				)
			end
			return string.format(
				"\n[Potencial Oculto Adormecido (Despertar Astral - %s)]: Compatível com sua Super Classe, mas sua essência astral (Tier 3, Lv. 401+) permanece selada e requer Nível %d+ e o Despertar Astral (fale {astral} com Archon Aurelius em Thais).",
				classInfo.name, t3ReqLvl
			)
		end
	end

	if compatStr ~= "" then
		return string.format(
			"\n[Potencial Adormecido (%s)]: Este item sela uma essência oculta que apenas %s consegue extrair.",
			tierLabel, compatStr
		)
	end
	return string.format("\n[Potencial Adormecido (%s)]: Este item sela um potencial oculto destinado a outra Super Classe.", tierLabel)
end

local RESET_STORAGE_KEYS = {
	650000, 650001, 650002, 650003, 650004, 650005,
	650011, 650012, 650013, 650014, 650015, 650016,
	650017, 650018, 650019, 650020, 650021, 650022,
	650023, 650024, 650025, 650026, 650027, 650028,
	650029, 650030, 650031, 650032, 650033,
	650040, 650041, 650042, 650043, 650044, 650045,
	650046, 650047, 650048, 650049, 650050,
	650051, 650052, 650053, 650054, 650055,
	650056, 650057, 650058, 650059, 650060, 650061,
	55001, 55002, 55003, 55004, 55005, 55006, 55007, 55008, 55009
}

function SuperPromotions.adminResetPlayer(targetName, requestedBy)
	if type(targetName) ~= "string" or targetName == "" then
		return false
	end

	local target = Player(targetName)
	if target and target:isPlayer() then
		local guid = target:getGuid()
		local st = SuperPromotions.config.storages
		local wasInArena = (target:getStorageValue(st.inArena) == 1)
			or isPositionInArenaRegion(target:getPosition())
			or (target:getStorageValue(st.tier2InArena) == 1)
			or (SuperPromotions.isPositionInTier2ArenaRegion and SuperPromotions.isPositionInTier2ArenaRegion(target:getPosition()))
			or (target:getStorageValue(st.tier3InArena) == 1)
			or (SuperPromotions.isPositionInTier3ArenaRegion and SuperPromotions.isPositionInTier3ArenaRegion(target:getPosition()))

		releaseArenasOwnedBy(guid)
		if SuperPromotions.releaseTier2ArenasOwnedBy then
			SuperPromotions.releaseTier2ArenasOwnedBy(guid)
		end
		if SuperPromotions.releaseTier3ArenasOwnedBy then
			SuperPromotions.releaseTier3ArenasOwnedBy(guid)
		end
		if wasInArena then
			local tPos = getSafeTemplePos(target)
			target:teleportTo(tPos)
			tPos:sendMagicEffect(CONST_ME_TELEPORT)
		end

		for i = 1, #RESET_STORAGE_KEYS do
			target:setStorageValue(RESET_STORAGE_KEYS[i], -1)
		end
		if target.removeAchievement then
			target:removeAchievement("Ascension Challenger")
			target:removeAchievement("Ascended Sovereign")
			target:removeAchievement("Primordial Awakener")
			target:removeAchievement("Astral Sovereign")
		end

		local oldVocId = target:getVocation():getId()
		local classInfo = SuperPromotions.CLASSES[oldVocId]
		local revertedName = nil
		if classInfo and classInfo.parentVocId then
			local baseVoc = Vocation(classInfo.parentVocId)
			if baseVoc then
				target:setVocation(baseVoc)
				revertedName = baseVoc:getName()
			end
		end

		SuperPromotions.sanitizePlayerQuestItems(target)
		clearAffinityConditions(target)
		local pid = target:getId()
		SuperPromotions.activeSignatures[pid] = nil
		if SuperPromotions.pendingSync then
			SuperPromotions.pendingSync[pid] = nil
		end
		SuperPromotions.playerStats[pid] = nil
		SuperPromotions.combatState[pid] = nil
		SuperPromotions.lastStandCds[guid] = nil
		clearAffinityConditions(target)
		clearTemporaryAffinityConditions(target)

		if SuperPromotions.syncAffinity then
			SuperPromotions.syncAffinity(target)
		end
		if SuperPromotions.syncClientVocation then
			SuperPromotions.syncClientVocation(target)
		end
		if SuperPromotions.sendAffinityHudReset then
			SuperPromotions.sendAffinityHudReset(target)
		end

		target:getPosition():sendMagicEffect(CONST_ME_POFF)
		if revertedName then
			target:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format(
				"[Painel Admin] Sua Super Promoção foi resetada para %s e todo o progresso da jornada foi limpo. Você já pode falar novamente com Archon Aurelius!",
				revertedName
			))
		else
			target:sendTextMessage(MESSAGE_EVENT_ADVANCE,
				"[Painel Admin] Todo o seu progresso da jornada de Super Promoção foi resetado. Você já pode reiniciar a missão com Archon Aurelius!")
		end
		target:save()
		print(string.format("[SuperPromotions] Reset administrativo aplicado AO VIVO em '%s' por '%s'.", target:getName(), tostring(requestedBy or "Admin")))
		return true
	end

	-- Fallback caso o jogador tenha deslogado antes do polling de 10s
	local rowId = db.storeQuery(string.format(
		"SELECT `id`, `vocation`, `posx`, `posy`, `posz` FROM `players` WHERE `name` = %s LIMIT 1;",
		db.escapeString(targetName)
	))
	if rowId == false then
		return false
	end
	local guid = result.getDataInt(rowId, "id")
	local vocId = result.getDataInt(rowId, "vocation")
	local px = result.getDataInt(rowId, "posx")
	local py = result.getDataInt(rowId, "posy")
	local pz = result.getDataInt(rowId, "posz")
	result.free(rowId)

	local classInfo = SuperPromotions.CLASSES[vocId]
	if classInfo and classInfo.parentVocId then
		db.query(string.format("UPDATE `players` SET `vocation` = %d WHERE `id` = %d;", classInfo.parentVocId, guid))
	end
	if px >= 28050 and py >= 28050 and pz == 7 then
		db.query(string.format("UPDATE `players` SET `posx` = 0, `posy` = 0, `posz` = 0 WHERE `id` = %d;", guid))
	end
	db.query(string.format("DELETE FROM `player_storage` WHERE `player_id` = %d AND `key` BETWEEN 650000 AND 650099;", guid))
	print(string.format("[SuperPromotions] Reset administrativo aplicado via DB em '%s' (GUID %d) por '%s'.", targetName, guid, tostring(requestedBy or "Admin")))
	return true
end
