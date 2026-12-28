-- /newtype e /looktype (TFS 1.x classic Lua, Tibia.dat max lookType = 1227)
local MAX_LOOKTYPE = 1246

-- IDs sem sprite em Tibia.dat (evita personagem invisivel)
local INVALID_LOOKTYPES = {
	[1] = true, [135] = true, [161] = true, [162] = true, [163] = true, [164] = true, [165] = true, [166] = true, [167] = true, [168] = true, [169] = true, [170] = true, [171] = true, [172] = true, [173] = true,
	[174] = true, [175] = true, [176] = true, [177] = true, [178] = true, [179] = true, [180] = true, [181] = true, [182] = true, [183] = true, [184] = true, [185] = true, [186] = true, [187] = true, [188] = true,
	[189] = true, [190] = true, [191] = true, [411] = true, [415] = true, [424] = true, [439] = true, [440] = true, [468] = true, [469] = true, [474] = true, [475] = true, [476] = true, [477] = true, [478] = true,
	[479] = true, [480] = true, [481] = true, [482] = true, [483] = true, [484] = true, [485] = true, [501] = true, [518] = true, [519] = true, [520] = true, [524] = true, [525] = true, [536] = true, [543] = true,
	[549] = true, [581] = true, [582] = true, [597] = true, [616] = true, [623] = true, [625] = true, [638] = true, [639] = true, [640] = true, [641] = true, [642] = true, [643] = true, [645] = true, [646] = true,
	[652] = true, [653] = true, [654] = true, [655] = true, [656] = true, [657] = true, [658] = true, [659] = true, [660] = true, [661] = true, [662] = true, [663] = true, [678] = true, [700] = true, [701] = true,
	[702] = true, [703] = true, [704] = true, [705] = true, [706] = true, [707] = true, [708] = true, [709] = true, [710] = true, [711] = true, [713] = true, [715] = true, [718] = true, [719] = true, [722] = true,
	[723] = true, [737] = true, [741] = true, [742] = true, [743] = true, [744] = true, [748] = true, [751] = true, [752] = true, [753] = true, [754] = true, [755] = true, [756] = true, [757] = true, [758] = true,
	[764] = true, [765] = true, [766] = true, [767] = true, [768] = true, [769] = true, [770] = true, [771] = true, [772] = true, [773] = true, [774] = true, [775] = true, [776] = true, [777] = true, [778] = true,
	[779] = true, [780] = true, [781] = true, [782] = true, [783] = true, [784] = true, [785] = true, [786] = true, [787] = true, [788] = true, [789] = true, [790] = true, [791] = true, [792] = true, [793] = true,
	[794] = true, [795] = true, [796] = true, [797] = true, [798] = true, [799] = true, [800] = true, [801] = true, [802] = true, [803] = true, [804] = true, [805] = true, [806] = true, [807] = true, [808] = true,
	[809] = true, [810] = true, [811] = true, [812] = true, [813] = true, [814] = true, [815] = true, [816] = true, [817] = true, [818] = true, [819] = true, [820] = true, [821] = true, [822] = true, [823] = true,
	[824] = true, [825] = true, [826] = true, [827] = true, [828] = true, [829] = true, [830] = true, [831] = true, [832] = true, [833] = true, [834] = true, [835] = true, [836] = true, [837] = true, [838] = true,
	[839] = true, [840] = true, [841] = true, [861] = true, [864] = true, [865] = true, [866] = true, [867] = true, [871] = true, [872] = true, [880] = true, [891] = true, [892] = true, [893] = true, [894] = true,
	[895] = true, [896] = true, [897] = true, [898] = true, [917] = true, [930] = true, [941] = true, [942] = true, [946] = true, [953] = true, [954] = true, [995] = true, [996] = true, [997] = true, [998] = true,
	[999] = true, [1000] = true, [1001] = true, [1002] = true, [1003] = true, [1004] = true, [1005] = true, [1006] = true, [1007] = true, [1008] = true, [1009] = true, [1010] = true, [1012] = true, [1014] = true, [1015] = true,
	[1022] = true, [1028] = true, [1074] = true, [1075] = true, [1080] = true, [1081] = true, [1082] = true, [1083] = true, [1084] = true, [1085] = true, [1086] = true, [1087] = true, [1089] = true, [1090] = true, [1096] = true,
	[1097] = true, [1098] = true, [1099] = true, [1100] = true, [1107] = true, [1108] = true, [1109] = true, [1110] = true, [1111] = true, [1112] = true, [1113] = true, [1114] = true, [1115] = true, [1116] = true, [1117] = true,
	[1118] = true, [1119] = true, [1120] = true, [1121] = true, [1122] = true, [1123] = true, [1124] = true, [1125] = true, [1126] = true,
}

local ASCENSION_SUMMARY = {
	{ voc = "Inferno Sorcerer", outfit = "Inferno Sorcerer", male = 1229, female = 1230 },
	{ voc = "Void Sorcerer", outfit = "Void Sorcerer", male = 1231, female = 1232 },
	{ voc = "Tempest Sorcerer", outfit = "Tempest Sorcerer", male = 1245, female = 1246 },
	{ voc = "Terra Druid", outfit = "Terra Druid", male = 1233, female = 1234 },
	{ voc = "Frost Druid", outfit = "Frost Druid", male = 1235, female = 1236 },
	{ voc = "Holy Paladin", outfit = "Holy Paladin", male = 1237, female = 1238 },
	{ voc = "Iron Paladin", outfit = "Iron Paladin", male = 1239, female = 1240 },
	{ voc = "Blood Knight", outfit = "Blood Knight", male = 1241, female = 1242 },
	{ voc = "Templar Knight", outfit = "Templar Knight", male = 1243, female = 1244 },
}

local OUTFIT_CACHE = nil

local function trim(s)
	return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function loadOutfitsCatalog()
	if OUTFIT_CACHE then
		return OUTFIT_CACHE
	end

	local byName = {}
	local byId = {}
	local bySex = { [0] = {}, [1] = {} }
	local f = io.open("data/XML/outfits.xml", "r")
	if f then
		for line in f:lines() do
			local enabled = line:match('enabled%s*=%s*"([^"]+)"')
			if enabled ~= "no" and enabled ~= "0" then
				local t = tonumber(line:match('type%s*=%s*"(%d+)"'))
				local lt = tonumber(line:match('looktype%s*=%s*"(%d+)"'))
				local name = line:match('name%s*=%s*"([^"]+)"')
				if t and lt and name and (t == 0 or t == 1) then
					local idx = #bySex[t] + 1
					local rec = { index = idx, sex = t, lookType = lt, name = name }
					bySex[t][idx] = rec
					byId[lt] = rec
					local key = name:lower()
					byName[key] = byName[key] or { name = name, index = idx }
					if t == 0 then
						byName[key].female = lt
					else
						byName[key].male = lt
					end
				end
			end
		end
		f:close()
	end

	OUTFIT_CACHE = { byName = byName, byId = byId, bySex = bySex }
	return OUTFIT_CACHE
end

local function findOutfitByName(catalog, query, sex)
	local q = trim(query):lower()
	if q == "" then
		return nil
	end
	local entry = catalog.byName[q]
	if not entry then
		for k, v in pairs(catalog.byName) do
			if k:find(q, 1, true) == 1 then
				entry = v
				break
			end
		end
	end
	if not entry then
		return nil
	end
	local lt = (sex == PLAYERSEX_FEMALE) and (entry.female or entry.male) or (entry.male or entry.female)
	return lt, entry
end

local function sendAscensionList(player, catalog)
	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "Uso: /newtype <lookType|nome> [, jogador] [, addons 0..3]")
	local lines = { "=== Outfits das Vocacoes Ascendidas (outfits.xml) ===" }
	for i = 1, #ASCENSION_SUMMARY do
		local info = ASCENSION_SUMMARY[i]
		local rec = catalog.byId[info.male]
		local numStr = rec and ("#" .. rec.index) or "-"
		lines[#lines + 1] = string.format("%s (%s): %s | Masc: %d | Fem: %d", info.voc, info.outfit, numStr, info.male, info.female)
	end
	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, table.concat(lines, "\n"))
end

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	local catalog = loadOutfitsCatalog()
	local raw = trim(param)
	if raw == "" or raw:lower() == "list" or raw:lower() == "lista" then
		sendAscensionList(player, catalog)
		return false
	end

	local parts = {}
	for part in raw:gmatch("([^,]+)") do
		local p = trim(part)
		if p ~= "" then
			parts[#parts + 1] = p
		end
	end

	local target = player
	local lookSpec = parts[1]
	local addonsArg = nil

	-- Permite /newtype <id|nome> [, jogador] [, addons] OU /newtype <jogador>, <id|nome> [, addons]
	if #parts >= 2 then
		local n2 = tonumber(parts[2])
		if n2 and n2 >= 0 and n2 <= 3 and #parts == 2 then
			addonsArg = math.floor(n2)
		else
			local maybeTarget1 = Player(parts[1])
			local maybeTarget2 = Player(parts[2])
			if maybeTarget2 then
				target = maybeTarget2
				addonsArg = tonumber(parts[3] or "")
			elseif maybeTarget1 and #parts >= 2 then
				target = maybeTarget1
				lookSpec = parts[2]
				addonsArg = tonumber(parts[3] or "")
			else
				player:sendCancelMessage("Jogador '" .. parts[2] .. "' não encontrado ou offline.")
				return false
			end
		end
	end

	if target ~= player and StaffRoles and StaffRoles.canActOnTarget and not StaffRoles.canActOnTarget(player, target, false) then
		player:sendCancelMessage("Você não tem permissão para alterar o visual deste jogador.")
		return false
	end

	local lookType = tonumber(lookSpec)
	local matchedEntry = nil
	if lookType then
		lookType = math.floor(lookType)
	else
		lookType, matchedEntry = findOutfitByName(catalog, lookSpec, target:getSex())
		if not lookType then
			player:sendCancelMessage("Outfit ou LookType '" .. lookSpec .. "' não encontrado. Use /newtype list para ver os IDs.")
			return false
		end
	end

	if lookType <= 0 or lookType > MAX_LOOKTYPE or INVALID_LOOKTYPES[lookType] then
		player:sendCancelMessage(string.format("LookType %d inválido ou sem sprite no cliente (válidos: 2 a %d).", lookType, MAX_LOOKTYPE))
		return false
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local playerOutfit = target:getOutfit()
	playerOutfit.lookType = lookType
	playerOutfit.lookTypeEx = 0

	local rec = catalog.byId[lookType]
	if addonsArg ~= nil then
		playerOutfit.lookAddons = math.max(0, math.min(3, math.floor(addonsArg)))
	elseif matchedEntry or rec then
		-- Para outfits de jogador, garante ao menos os addons ja liberados (ou 3 para staff)
		if target:getGroup():getAccess() then
			playerOutfit.lookAddons = 3
		end
	end

	target:setOutfit(playerOutfit)
	target:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)

	local label = (rec and string.format("%s (#%d)", rec.name, rec.index)) or (matchedEntry and matchedEntry.name) or "Custom"
	local msg = string.format("LookType alterado para %d (%s, addons: %d) em %s.", lookType, label, playerOutfit.lookAddons or 0, target:getName())
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, msg)
	if target ~= player then
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Staff] Seu visual foi alterado para LookType " .. lookType .. " (" .. label .. ").")
	end
	return false
end
