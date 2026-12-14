local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

-- Normaliza maiúsculas e acentos ISO-8859-1 para garantir detecção confiável das keywords
local ACCENT_MAP = {
	["\225"] = "a", ["\224"] = "a", ["\226"] = "a", ["\227"] = "a",
	["\233"] = "e", ["\234"] = "e", ["\237"] = "i", ["\243"] = "o",
	["\244"] = "o", ["\245"] = "o", ["\250"] = "u", ["\231"] = "c",
	["\193"] = "a", ["\192"] = "a", ["\194"] = "a", ["\195"] = "a",
	["\201"] = "e", ["\202"] = "e", ["\205"] = "i", ["\211"] = "o",
	["\212"] = "o", ["\213"] = "o", ["\218"] = "u", ["\199"] = "c"
}

local function normalizeMsg(msg)
	local s = string.lower(tostring(msg or ""))
	return (s:gsub("[\192-\255]", function(ch)
		return ACCENT_MAP[ch] or ch
	end))
end

local function hasAnyKeyword(lowerMsg, list)
	for i = 1, #list do
		if msgcontains(lowerMsg, list[i]) then
			return true
		end
	end
	return false
end

local function describePaths(player)
	local vocId = player:getVocation():getId()
	if SuperPromotions.isSuperPromoted(player) then
		local chosen = SuperPromotions.getClassInfo(vocId)
		local branches = SuperPromotions.BRANCHES[chosen.parentVocId]
		local otherId = (branches[1] == vocId) and branches[2] or branches[1]
		local other = SuperPromotions.CLASSES[otherId]
		return string.format(
			"Você já ascendeu como %s (%s). O caminho alternativo da sua linhagem (%s) era %s. Explore suas novas spells e as {affinities} ocultas ao dar Look em equipamentos poderosos!",
			chosen.name, chosen.archetype, chosen.parentName, other.name
		)
	end
	local branches = SuperPromotions.BRANCHES[vocId]
	if not branches then
		return "Apenas Master Sorcerers, Elder Druids, Royal Paladins e Elite Knights podem seguir uma das duas ramificações da {super promotion}."
	end
	local c1 = SuperPromotions.CLASSES[branches[1]]
	local c2 = SuperPromotions.CLASSES[branches[2]]
	return string.format(
		"Para sua linhagem (%s), existem dois caminhos permanentes: %s (%s: %s) e %s (%s: %s). Diga {mission} para iniciar ou avançar sua jornada.",
		c1.parentName, c1.name, c1.archetype, c1.shortDesc, c2.name, c2.archetype, c2.shortDesc
	)
end

local function handleProgression(cid, isConfirm)
	local player = Player(cid)
	if not player then
		return false
	end

	local st = SuperPromotions.config.storages
	local vocId = player:getVocation():getId()

	if SuperPromotions.isSuperPromoted(player) then
		local info = SuperPromotions.getClassInfo(vocId)
		npcHandler:say("Você já selou seu destino como " .. info.name .. "! Examine seus equipamentos com atenção: itens poderosos revelam {affinities} ocultas apenas para quem concluiu a {super promotion}.", cid)
		return true
	end

	if player:getLevel() < SuperPromotions.config.requiredLevel then
		npcHandler:say("A chama da Ascensão ainda queimaria seu espírito, jovem viajante. Retorne quando alcançar o Nível " .. SuperPromotions.config.requiredLevel .. "+ e já possuir sua promoção tradicional.", cid)
		return true
	end

	if not SuperPromotions.BRANCHES[vocId] then
		npcHandler:say("Antes de buscar a {super promotion}, receba a promoção tradicional da sua vocação (Master Sorcerer, Elder Druid, Royal Paladin ou Elite Knight) com um soberano real.", cid)
		return true
	end

	local stage = player:getStorageValue(st.stage)
	local kills = math.max(0, player:getStorageValue(st.kills))
	local sentinelKilled = player:getStorageValue(st.sentinelKilled) == 1

	-- Já completou o Ascension Sentinel e possui (ou precisa recuperar) o Selo
	if sentinelKilled or stage == 2 then
		local seal = SuperPromotions.findQuestItem(player, SuperPromotions.config.sealItemId, SuperPromotions.config.sealActionId)
		if not seal then
			SuperPromotions.giveAscensionSeal(player)
			npcHandler:say("Percebi que você havia perdido seu Selo da Ascensão e o restaurei à sua mochila. Diga {choose} ou {seal} quando estiver pronto para decidir seu caminho definitivo!", cid)
			return true
		end
		npcHandler:say("O {seal} (Selo da Ascensão) resplandece em suas mãos! Abri a janela sagrada para você analisar as imagens, detalhes e escolher sua nova classe com calma. Lembre-se: a decisão é irreversível!", cid)
		SuperPromotions.openSelectionModal(player)
		return true
	end

	-- Prova dos Ecos em andamento
	if stage == 1 then
		if kills < SuperPromotions.config.requiredKills then
			npcHandler:say(string.format(
				"Sua Prova dos Ecos está em %d/%d abates. Cace criaturas de alto escalão (Demons, Hellhounds, Juggernauts, Grim Reapers, Furies, Vexclaws, Grimeleeches, Hellflayers, Frazzlemaws, Guzzlemaws ou Asuras) e retorne falando {mission} ou {crystal} ao completar 20!",
				kills, SuperPromotions.config.requiredKills
			), cid)
			return true
		end

		local hasCrystal = SuperPromotions.findQuestItem(player, SuperPromotions.config.crystalItemId, SuperPromotions.config.crystalActionId)
		if not hasCrystal then
			local delivered = SuperPromotions.giveTrialCrystal(player)
			if delivered then
				npcHandler:say("Você completou os 20 abates! Entreguei o {crystal} (Cristal da Provação) à sua mochila. Use-o (sem PZ Lock) para ser teleportado à arena exclusiva da sua classe. Se vencer o boss, voltará automaticamente com o {seal}; se morrer ou desconectar, perderá o cristal e terá de pedir outro aqui!", cid)
			else
				npcHandler:say("Você completou os 20 abates, mas não foi possível entregar o {crystal} (Cristal da Provação). Libere peso/espaço na mochila e diga {crystal} novamente.", cid)
			end
		else
			npcHandler:say("Você já completou os 20 abates e possui o {crystal} (Cristal da Provação)! Use-o para entrar em sua arena individual contra o guardião da sua classe e retorne aqui falando {seal} ou {choose}.", cid)
		end
		return true
	end

	-- Ainda não iniciou a jornada
	if isConfirm then
		player:setStorageValue(st.stage, 1)
		player:setStorageValue(st.kills, 0)
		player:setStorageValue(st.sentinelKilled, 0)
		npcHandler:say("Que assim seja! Sua Prova dos Ecos começou: abata 20 criaturas primordiais (Demons, Hellhounds, Juggernauts, Grim Reapers, Furies, Vexclaws, Frazzlemaws, Asuras ou similares) e retorne aqui falando {mission} ou {crystal} para receber o Cristal da Provação!", cid)
	else
		npcHandler:say("Para transcender em uma {super promotion}, você deve superar a Prova dos Ecos (20 criaturas de alto escalão) e enfrentar o guardião exclusivo da sua classe em uma arena individual para forjar o {seal}. Aceita iniciar sua {mission} agora? Diga {yes}.", cid)
	end
	return true
end

function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then
		return false
	end

	local player = Player(cid)
	if not player then
		return false
	end

	local lowerMsg = normalizeMsg(msg)
	if hasAnyKeyword(lowerMsg, {"paths", "path", "classes", "details", "options", "caminhos", "opcoes"}) then
		npcHandler:say(describePaths(player), cid)
		return true
	elseif hasAnyKeyword(lowerMsg, {"affinit", "afinidade"}) then
		npcHandler:say("Diversos equipamentos do continente guardam {affinities} secretas reveladas no Look apenas para personagens com {super promotion}, concedendo poderes únicos conforme sua escolha.", cid)
		return true
	elseif hasAnyKeyword(lowerMsg, {"yes", "accept", "start", "confirm", "sim", "aceito", "iniciar"}) then
		return handleProgression(cid, true)
	elseif hasAnyKeyword(lowerMsg, {"super promotion", "promotion", "super", "ascens", "mission", "quest", "task", "trial", "status", "progress", "advance", "complete", "done", "crystal", "seal", "choose", "select", "retry", "again", "boss", "arena", "missao", "prova", "escolher", "selo", "cristal", "avancar", "promoc", "tentar"}) then
		return handleProgression(cid, false)
	end

	return true
end

npcHandler:setMessage(MESSAGE_GREET, "Saudações, |PLAYERNAME|. Eu sou Archon Aurelius, guardião dos Oito Caminhos. Busca informações sobre a {super promotion}, deseja conhecer seus {paths} ou iniciar/avançar sua {mission}?")
npcHandler:setMessage(MESSAGE_FAREWELL, "Que a chama da Ascensão guie seus passos, |PLAYERNAME|.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Retorne quando estiver preparado para transcender.")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
