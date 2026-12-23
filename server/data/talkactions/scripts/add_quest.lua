-- /addquest jogador, <quest|all|list>
local QUEST_PRESETS = {
	dreamcourts = {
		label = "The Dream Courts (Summer Court + Ward Stones)",
		storages = {
			{ Storage.TheDreamCourts.Questline, 3 },
			{ Storage.TheDreamCourts.SummerCourtAccess, 1 },
			{ Storage.TheDreamCourts.TalismanReceived, 1 },
			{ Storage.TheDreamCourts.WardStonesMask, 7 },
			{ Storage.TheDreamCourts.DreamKills, 50 },
		},
	},
	falcon = {
		label = "The Order of the Falcon (Bastion + Atalho + Oberon)",
		storages = {
			{ Storage.TheOrderOfTheFalcon.Questline, 1 },
			{ Storage.TheOrderOfTheFalcon.PageTaken, 1 },
			{ Storage.TheOrderOfTheFalcon.BastionAccess, 1 },
			{ Storage.TheOrderOfTheFalcon.DominusKilled, 1 },
			{ Storage.TheOrderOfTheFalcon.BoatShortcut, 1 },
			{ Storage.TheOrderOfTheFalcon.DazedLeafGolemKilled, 1 },
			{ Storage.TheOrderOfTheFalcon.LowerBastionAccess, 1 },
			{ Storage.TheOrderOfTheFalcon.UndergroundBastionAccess, 1 },
		},
	},
	cobra = {
		label = "The Order of the Cobra (Scarlett Access)",
		storages = {
			{ Storage.TheOrderOfTheCobra.Questline, 1 },
			{ Storage.TheOrderOfTheCobra.GaffirKilled, 1 },
			{ Storage.TheOrderOfTheCobra.CustodianKilled, 1 },
			{ Storage.TheOrderOfTheCobra.QuaidKilled, 1 },
			{ Storage.TheOrderOfTheCobra.FireWall, 1 },
		},
	},
	lion = {
		label = "The Order of the Lion (Bounac + Drume)",
		storages = {
			{ Storage.TheOrderOfTheLion.Questline, 1 },
			{ Storage.TheOrderOfTheLion.AccessEastSide, 1 },
			{ Storage.TheOrderOfTheLion.AccessSouthernSide, 1 },
			{ Storage.TheOrderOfTheLion.AccessDoor, 1 },
		},
	},
	soulwar = {
		label = "Soul War (5 Portais + Megalomania Access)",
		storages = {
			{ Storage.SoulWar.Questline, 1 },
			{ Storage.SoulWar.TeleportAccess, 1 },
			{ Storage.SoulWar.HazardousPhantomKills, 20 },
			{ Storage.SoulWar.CrueltyFloorAccess, 3 },
			{ Storage.SoulWar.ApparitionDruid, 25 },
			{ Storage.SoulWar.ApparitionKnight, 25 },
			{ Storage.SoulWar.ApparitionPaladin, 25 },
			{ Storage.SoulWar.ApparitionSorcerer, 25 },
			{ Storage.SoulWar.RottenShrinesMask, 15 },
		},
	},
	wz789 = {
		label = "Too Hot to Handle (WZ 7-9)",
		storages = { { Storage.TooHotToHandle.Questline, 1 } },
	},
	marapur = {
		label = "Within the Tides (Marapur)",
		storages = { { Storage.Marapur.Questline, 1 } },
	},
	rottenblood = {
		label = "Rotten Blood (Hub + 4 Shrines)",
		storages = {
			{ Storage.RottenBlood.Questline, 1 },
			{ Storage.RottenBlood.Access, 5 },
		},
	},
	primal = {
		label = "Primal Ordeal (Gnomprona + Primal Menace Portal)",
		storages = {
			{ Storage.PrimalOrdeal.Questline, 1 },
			{ Storage.PrimalOrdeal.MagmaBubbleKilled, 1 },
		},
	},
	newfrontier = {
		label = "The New Frontier (Completa)",
		storages = {
			{ Storage.TheNewFrontier.Questline, 28 },
			{ Storage.TheNewFrontier.Mission01, 3 },
			{ Storage.TheNewFrontier.Mission02, 6 },
			{ Storage.TheNewFrontier.Mission03, 3 },
			{ Storage.TheNewFrontier.Mission04, 2 },
			{ Storage.TheNewFrontier.Mission05, 7 },
			{ Storage.TheNewFrontier.Mission06, 3 },
			{ Storage.TheNewFrontier.Mission07, 3 },
			{ Storage.TheNewFrontier.Mission08, 2 },
			{ Storage.TheNewFrontier.Mission09, 3 },
			{ Storage.TheNewFrontier.Mission10, 1 },
		},
	},
	inquisition = {
		label = "The Inquisition (Acesso aos Bosses)",
		storages = {
			{ Storage.TheInquisition.Questline, 25 },
			{ Storage.TheInquisition.Mission01, 7 },
			{ Storage.TheInquisition.Mission02, 3 },
			{ Storage.TheInquisition.Mission03, 6 },
			{ Storage.TheInquisition.Mission04, 3 },
			{ Storage.TheInquisition.Mission05, 3 },
			{ Storage.TheInquisition.Mission06, 3 },
			{ Storage.TheInquisition.Mission07, 1 },
			{ Storage.TheInquisition.EnterTeleport, 1 },
		},
	},
	yalahar = {
		label = "In Service of Yalahar (Completa)",
		storages = {
			{ Storage.InServiceofYalahar.Questline, 51 },
			{ Storage.InServiceofYalahar.Mission01, 6 },
			{ Storage.InServiceofYalahar.Mission02, 8 },
			{ Storage.InServiceofYalahar.Mission03, 6 },
			{ Storage.InServiceofYalahar.Mission04, 6 },
			{ Storage.InServiceofYalahar.Mission05, 8 },
			{ Storage.InServiceofYalahar.Mission06, 5 },
			{ Storage.InServiceofYalahar.Mission07, 5 },
			{ Storage.InServiceofYalahar.Mission08, 4 },
			{ Storage.InServiceofYalahar.Mission09, 2 },
			{ Storage.InServiceofYalahar.Mission10, 1 },
		},
	},
}

local function applyPreset(target, preset)
	for i = 1, #preset.storages do
		local pair = preset.storages[i]
		if pair[1] then
			target:setStorageValue(pair[1], pair[2])
		end
	end
end

function onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end

	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return false
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local trimmed = param:trim():lower()
	if trimmed == "" or trimmed == "list" then
		local keys = {}
		for k in pairs(QUEST_PRESETS) do
			table.insert(keys, k)
		end
		table.sort(keys)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "Quests disponíveis: " .. table.concat(keys, ", ") .. ", all. Uso: /addquest jogador, quest")
		return false
	end

	local split = param:split(",")
	local targetName = split[1] and split[1]:trim() or ""
	local questKey = split[2] and split[2]:trim():lower() or ""

	if targetName == "" or questKey == "" then
		player:sendCancelMessage("Uso: /addquest jogador, quest (ou /addquest list).")
		return false
	end

	local target = Player(targetName)
	if not target then
		player:sendCancelMessage("Jogador não encontrado ou offline.")
		return false
	end

	if questKey == "all" then
		for _, preset in pairs(QUEST_PRESETS) do
			applyPreset(target, preset)
		end
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Todas as quests/acessos principais foram liberados para " .. target:getName() .. ".")
		return false
	end

	local preset = QUEST_PRESETS[questKey]
	if not preset then
		player:sendCancelMessage("Quest desconhecida. Use /addquest list para ver todas.")
		return false
	end

	applyPreset(target, preset)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Quest '%s' liberada para %s.", preset.label, target:getName()))
	return false
end
