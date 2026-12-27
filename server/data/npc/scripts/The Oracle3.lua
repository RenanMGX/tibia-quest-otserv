local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)
local destination = Position(32206, 32152, 7)

local vocation = {}
local town = {}

local config = {

	towns = {
		["venore"] = 1,
		["thais"] = 2,
		["carlin"] = 4
	},

	vocationAliases = {
		["sorcerer"] = "sorcerer",
		["feiticeiro"] = "sorcerer",
		["mago"] = "sorcerer",
		["druid"] = "druid",
		["druida"] = "druid",
		["paladin"] = "paladin",
		["paladino"] = "paladin",
		["arqueiro"] = "paladin",
		["knight"] = "knight",
		["cavaleiro"] = "knight",
		["guerreiro"] = "knight",
		["monk"] = "monk",
		["monge"] = "monk"
	},

	vocations = {
		["sorcerer"] = {
			text = "UM SORCERER (FEITICEIRO)! TEM CERTEZA? ESTA DECISÃO É IRREVERSÍVEL! Diga {sim} para confirmar.",
			vocationId = 1,
			--equipment spellbook, wand of vortex, magician's robe, mage hat, studded legs, leather boots, scarf
			{{2175, 1}, {2190, 1}, {8819, 1}, {8820, 1}, {2468, 1}, {2643, 1}, {2661, 1}},
			--container rope, shovel, mana potion
			{{2120, 1}, {2554, 1}, {7620, 1}}
		},

		["druid"] = {
			text = "UM DRUID (DRUIDA)! TEM CERTEZA? ESTA DECISÃO É IRREVERSÍVEL! Diga {sim} para confirmar.",
			vocationId = 2,
			--equipment spellbook, snakebite rod, magician's robe, mage hat, studded legs, leather boots scarf
			{{2175, 1}, {2182, 1}, {8819, 1}, {8820, 1}, {2468, 1}, {2643, 1}, {2661, 1}},
			--container rope, shovel, mana potion
			{{2120, 1}, {2554, 1}, {7620, 1}}
		},

		["paladin"] = {
			text = "UM PALADIN (PALADINO)! TEM CERTEZA? ESTA DECISÃO É IRREVERSÍVEL! Diga {sim} para confirmar.",
			vocationId = 3,
			--equipment dwrven shield, 5 spear, ranger's cloak, ranger legs scarf, legion helmet
			{{2525, 1}, {2389, 5}, {2660, 1}, {8923, 1}, {2643, 1}, {2661, 1}, {2480, 1}},
			--container rope, shovel, health potion, bow, 50 arrow
			{{2120, 1}, {2554, 1}, {7618, 1}, {2456, 1}, {2544, 50}}
		},

		["knight"] = {
			text = "UM KNIGHT (CAVALEIRO)! TEM CERTEZA? ESTA DECISÃO É IRREVERSÍVEL! Diga {sim} para confirmar.",
			vocationId = 4,
			--equipment dwarven shield, steel axe, brass armor, brass helmet, brass legs scarf
			{{2525, 1}, {8601, 1}, {2465, 1}, {2460, 1}, {2478, 1}, {2643, 1}, {2661, 1}},
			--container jagged sword, daramian mace, rope, shovel, health potion
			{{8602, 1}, {2439, 1}, {2120, 1}, {2554, 1}, {7618, 1}}
		},

		["monk"] = {
			text = "UM MONK (MONGE)! TEM CERTEZA? ESTA DECISÃO É IRREVERSÍVEL! Diga {sim} para confirmar.",
			vocationId = 20,
			--equipment simple jo staff, plain monk robe, light bandana, studded legs, boots of enlightenment, scarf
			{{40352, 1}, {40189, 1}, {40272, 1}, {2468, 1}, {40203, 1}, {2661, 1}},
			--container pair of monk fists, rope, shovel, health potion, mana potion
			{{40347, 1}, {2120, 1}, {2554, 1}, {7618, 1}, {7620, 1}}
		}
	}
}

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local function greetCallback(cid)
	local player = Player(cid)
	local level = player:getLevel()
	if level < 8 then
		npcHandler:say("CRIANÇA! VOLTE QUANDO TIVER CRESCIDO! (Alcance o nível 8 primeiro.)", cid)
		npcHandler:resetNpc(cid)
		return false
	elseif player:getVocation():getId() == 10 then
		npcHandler:say("VOCÊ É UM ROOK RECRUITER! Não é possível mais sair de Rookgaard.", cid)
		npcHandler:resetNpc(cid)
		return false
	elseif level > 8 then
		npcHandler:say(player:getName() .. ", VOCÊ JÁ PASSOU DO NÍVEL 8 E NÃO PODE MAIS SAIR DE ROOKGAARD!", cid)
		npcHandler:resetNpc(cid)
		return false
	elseif player:getVocation():getId() == 9 then
		npcHandler:say("VOCÊ JÁ É UM ROOK GUARD! Não é possível mais sair de Rookgaard.", cid)
		npcHandler:resetNpc(cid)
		return false
	elseif player:getVocation():getId() > 0 then
		npcHandler:say("VOCÊ JÁ POSSUI UMA CLASSE!", cid)
		npcHandler:resetNpc(cid)
		return false
	else
		npcHandler:setMessage(MESSAGE_GREET, player:getName() .. ", VOCÊ ESTÁ PREPARADO PARA ENFRENTAR O SEU DESTINO? Diga {sim} (ou {yes}) para continuar.")
	end
	return true
end

local function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then
		return false
	end

	local player = Player(cid)
	if npcHandler.topic[cid] == 0 then
		if msgcontains(msg, "yes") or msgcontains(msg, "sim") then
			npcHandler:say("EM QUAL CIDADE VOCÊ DESEJA MORAR: {CARLIN}, {THAIS} OU {VENORE}?", cid)
			npcHandler.topic[cid] = 1
		end
	elseif npcHandler.topic[cid] == 1 then
		local cityTable = config.towns[msg:lower()]
		if cityTable then
			town[cid] = cityTable
			npcHandler:say("EM " .. string.upper(msg) .. "! E QUAL PROFISSÃO VOCÊ ESCOLHEU: {KNIGHT} ({cavaleiro}), {PALADIN} ({paladino}), {SORCERER} ({feiticeiro}), {DRUID} ({druida}) OU {MONK} ({monge})?", cid)
			npcHandler.topic[cid] = 2
		else
			npcHandler:say("EM QUAL CIDADE VOCÊ DESEJA MORAR: {CARLIN}, {THAIS} OU {VENORE}?", cid)
		end
	elseif npcHandler.topic[cid] == 2 then
		local vocationKey = config.vocationAliases[msg:lower()]
		local vocationTable = vocationKey and config.vocations[vocationKey]
		if vocationTable then
			npcHandler:say(vocationTable.text, cid)
			npcHandler.topic[cid] = 3
			vocation[cid] = vocationTable.vocationId
		else
			npcHandler:say("{KNIGHT} ({cavaleiro}), {PALADIN} ({paladino}), {SORCERER} ({feiticeiro}), {DRUID} ({druida}) OU {MONK} ({monge})?", cid)
		end
	elseif npcHandler.topic[cid] == 3 then
		if msgcontains(msg, "yes") or msgcontains(msg, "sim") then
			npcHandler:say("QUE ASSIM SEJA!", cid)
			RookgaardLegacy.clearInventory(player)
			player:setVocation(Vocation(vocation[cid]))
			player:setTown(Town(town[cid]))
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
			player:teleportTo(destination)
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você recebeu uma mochila com os itens iniciais ao chegar ao continente principal.")
			local targetVocation = config.vocations[Vocation(vocation[cid]):getName():lower()]
			for i = 1, #targetVocation[1] do
				player:addItem(targetVocation[1][i][1], targetVocation[1][i][2])
			end
			local backpack = player:addItem(1988)
			for i = 1, #targetVocation[2] do
				backpack:addItem(targetVocation[2][i][1], targetVocation[2][i][2])
			end
			RookgaardLegacy.grant(player)
		else
			npcHandler:say("ENTÃO QUAL? {KNIGHT} ({cavaleiro}), {PALADIN} ({paladino}), {SORCERER} ({feiticeiro}), {DRUID} ({druida}) OU {MONK} ({monge})?", cid)
			npcHandler.topic[cid] = 2
		end
	end
	return true
end

local function onAddFocus(cid)
	town[cid] = 0
	vocation[cid] = 0
end

local function onReleaseFocus(cid)
	town[cid] = nil
	vocation[cid] = nil
end

npcHandler:setCallback(CALLBACK_ONADDFOCUS, onAddFocus)
npcHandler:setCallback(CALLBACK_ONRELEASEFOCUS, onReleaseFocus)

npcHandler:setCallback(CALLBACK_GREET, greetCallback)
npcHandler:setMessage(MESSAGE_FAREWELL, "VOLTE QUANDO ESTIVER PREPARADO PARA ENFRENTAR O SEU DESTINO!")
npcHandler:setMessage(MESSAGE_WALKAWAY, "VOLTE QUANDO ESTIVER PREPARADO PARA ENFRENTAR O SEU DESTINO!")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)

local focusModule = FocusModule:new()
focusModule:addGreetMessage({"hi", "hello", "oi", "ola", "olá"})
focusModule:addFarewellMessage({"bye", "farewell", "tchau", "adeus"})
npcHandler:addModule(focusModule)
