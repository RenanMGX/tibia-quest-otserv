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
		local branches = SuperPromotions.BRANCHES[chosen.parentVocId] or {}
		local others = {}
		for i = 1, #branches do
			if branches[i] ~= vocId and SuperPromotions.CLASSES[branches[i]] then
				others[#others + 1] = SuperPromotions.CLASSES[branches[i]].name
			end
		end
		return string.format(
			"Você já ascendeu como %s (%s). Outros caminhos da sua linhagem (%s): %s. Canalize suas novas spells e sua maestria de extração ({affinities}): Tier 1 (< Nv. 300) desperta na Ascensão; Tier 2 (Lv. 300-400) requer Despertar {primordial} no Nv. 550+; Tier 3 (Lv. 401+) requer Despertar {astral} no Nv. 700+.",
			chosen.name, chosen.archetype, chosen.parentName, table.concat(others, ", ")
		)
	end
	local branches = SuperPromotions.BRANCHES[vocId]
	if not branches then
		return "Apenas Master Sorcerers, Elder Druids, Royal Paladins, Elite Knights e Exalted Monks podem seguir uma das ramificações da {super promotion}."
	end
	local parts = {}
	local parentName = ""
	for i = 1, #branches do
		local c = SuperPromotions.CLASSES[branches[i]]
		if c then
			parentName = c.parentName
			parts[#parts + 1] = string.format("%s (%s: %s)", c.name, c.archetype, c.shortDesc)
		end
	end
	return string.format(
		"Para sua linhagem (%s), existem %d caminhos permanentes: %s. Além das novas magias, a Ascensão desperta a maestria capaz de extrair o potencial adormecido de relíquias clássicas ({affinities}). Diga {mission} para iniciar ou avançar sua jornada.",
		parentName, #branches, table.concat(parts, "; ")
	)
end

local lastTopic = {}

local function handleTier2Progression(cid, isConfirm)
	local player = Player(cid)
	if not player then
		return false
	end

	lastTopic[cid] = "tier2"
	local st = SuperPromotions.config.storages
	local reqLvl = SuperPromotions.config.tier2RequiredLevel or 550
	local reqKills = SuperPromotions.config.tier2RequiredKills or 30

	if not SuperPromotions.isSuperPromoted(player) then
		npcHandler:say("O Despertar {primordial} é reservado apenas a quem já ascendeu em uma {super promotion}. Conclua primeiro sua Prova da Ascensão com {mission}!", cid)
		return true
	end

	if SuperPromotions.hasTier2Unlocked(player) then
		lastTopic[cid] = nil
		npcHandler:say("Seu espírito já selou o Despertar Primordial! Todas as relíquias Nível 300 a 400 (Falcon, Eldritch, Naga, Soul War e Primal) compatíveis despertam seus Poderes Ocultos automaticamente. Ao alcançar Nível 700+, busque o Despertar {astral} (Tier 3) para itens 401+!", cid)
		return true
	end

	if player:getLevel() < reqLvl then
		lastTopic[cid] = nil
		npcHandler:say(string.format(
			"As relíquias Nível 300 a 400 carregam uma ressonância primordial intensa demais para o seu corpo atual. Retorne no Nível %d+ para iniciar a provação do Despertar {primordial}!",
			reqLvl
		), cid)
		return true
	end

	local t2Stage = player:getStorageValue(st.tier2Stage)
	local t2Kills = math.max(0, player:getStorageValue(st.tier2Kills))
	local t2BossKilled = player:getStorageValue(st.tier2BossKilled) == 1

	if t2BossKilled or t2Stage == 3 then
		if SuperPromotions.completeTier2Awakening(player) then
			lastTopic[cid] = nil
			npcHandler:say("O Núcleo Primordial fundiu-se ao seu juramento! O DESPERTAR PRIMORDIAL está completo - examine qualquer relíquia Nível 300 a 400 compatível para contemplar sua essência ativa!", cid)
		else
			npcHandler:say("Houve um impedimento ao selar seu Núcleo Primordial. Verifique se possui o item ou retorne em instantes.", cid)
		end
		return true
	end

	if t2Stage == 1 or t2Stage == 2 then
		if t2Kills < reqKills then
			npcHandler:say(string.format(
				"Sua Sintonização Primordial está em %d/%d abates. Cace criaturas de áreas Nível 300+ (Falcons, Cobras, Nagas, Soul War, Gnomprona/Primal ou Rotten Blood) e retorne falando {primordial} ou {catalyst}!",
				t2Kills, reqKills
			), cid)
			return true
		end

		if t2Stage < 2 then
			player:setStorageValue(st.tier2Stage, 2)
		end
		local hasCat = SuperPromotions.findQuestItem(player, SuperPromotions.config.tier2CatalystItemId, SuperPromotions.config.tier2CatalystActionId)
		if not hasCat then
			local delivered = SuperPromotions.giveTier2Catalyst(player)
			if delivered then
				npcHandler:say("Sintonização 30/30 concluída! Entreguei o Catalisador Primordial à sua mochila. Use-o (sem PZ Lock) para entrar no Santuário Primordial solo contra o Eco da sua linhagem (atenção: em 50% de vida ele manifesta duas Ressonâncias Primordiais). Vença e traga o Núcleo de volta!", cid)
			else
				npcHandler:say("Você completou os 30 abates, mas não havia espaço/peso na mochila. Libere espaço e diga {primordial} ou {catalyst} novamente.", cid)
			end
		else
			npcHandler:say("Você já possui o Catalisador Primordial! Use-o (sem PZ Lock) para enfrentar o Eco Primordial da sua linhagem e depois retorne falando {primordial}!", cid)
		end
		return true
	end

	if isConfirm then
		player:setStorageValue(st.tier2Stage, 1)
		player:setStorageValue(st.tier2Kills, 0)
		player:setStorageValue(st.tier2BossKilled, 0)
		player:setStorageValue(st.tier2TrialFailed, -1)
		lastTopic[cid] = nil
		npcHandler:say(string.format(
			"Iniciado o Despertar Primordial! Abata %d criaturas de territórios Nível 300+ (Falcons, Cobras, Nagas, Soul War, Gnomprona ou Rotten Blood) e volte dizendo {primordial} para receber o Catalisador Primordial!",
			reqKills
		), cid)
	else
		npcHandler:say(string.format(
			"No Despertar Inicial (Tier 1) você extrai relíquias abaixo de Nível 300. Para despertar relíquias Tier 2 (Lv. 300 a 400: Falcon, Eldritch, Naga, Soul War e Primal), é exigido Nível %d+ e superar a Sintonização Primordial (%d criaturas 300+) seguida do duelo solo no Santuário Primordial. Deseja iniciar o Despertar Primordial agora? Diga {yes}.",
			reqLvl, reqKills
		), cid)
	end
	return true
end

local function handleTier3Progression(cid, isConfirm)
	local player = Player(cid)
	if not player then
		return false
	end

	lastTopic[cid] = "tier3"
	local st = SuperPromotions.config.storages
	local reqLvl = SuperPromotions.config.tier3RequiredLevel or 700
	local reqKills = SuperPromotions.config.tier3RequiredKills or 40

	if not SuperPromotions.isSuperPromoted(player) then
		npcHandler:say("O Despertar {astral} (Tier 3) é reservado a Super Classes que já selaram a Ascensão ({mission}) e o Despertar {primordial} (Tier 2 - Lv. 550+).", cid)
		return true
	end
	if not SuperPromotions.hasTier2Unlocked(player) then
		npcHandler:say("Antes de encarar o Despertar {astral} (Tier 3), conclua primeiro o Despertar {primordial} (Tier 2 - Nível 550+) comigo!", cid)
		return true
	end
	if SuperPromotions.hasTier3Unlocked(player) then
		lastTopic[cid] = nil
		npcHandler:say("Você já alcançou o Despertar Astral completo! Todas as relíquias supremas 401+ (Crypt, Sanguine e Moonsilver) já liberam seus Poderes Ocultos Tier 3 automaticamente!", cid)
		return true
	end
	if player:getLevel() < reqLvl then
		lastTopic[cid] = nil
		npcHandler:say(string.format(
			"Os artefatos Tier 3 (Nível 401+: Crypt, Sanguine e Moonsilver) carregam uma energia estelar destrutiva demais no seu nível atual. Alcance o Nível %d+ e fale {astral} novamente!",
			reqLvl
		), cid)
		return true
	end

	local t3Stage = player:getStorageValue(st.tier3Stage)
	local t3Kills = math.max(0, player:getStorageValue(st.tier3Kills))
	local t3BossKilled = player:getStorageValue(st.tier3BossKilled) == 1

	if t3BossKilled or t3Stage == 3 then
		if SuperPromotions.completeTier3Awakening(player) then
			lastTopic[cid] = nil
			npcHandler:say("O Núcleo Astral fundiu-se ao seu espírito! O DESPERTAR ASTRAL (Tier 3) está ativo para todas as relíquias 401+ da sua Super Classe!", cid)
		else
			npcHandler:say("Houve um impedimento ao selar o Núcleo Astral. Tente novamente em instantes.", cid)
		end
		return true
	end

	if t3Stage == 1 or t3Stage == 2 then
		if t3Kills < reqKills then
			npcHandler:say(string.format(
				"Sua Sintonização Astral está em %d/%d abates. Derrote criaturas apex de Soul War, Gnomprona (Primal) ou Rotten Blood e retorne falando {astral}!",
				t3Kills, reqKills
			), cid)
			return true
		end
		if t3Stage < 2 then
			player:setStorageValue(st.tier3Stage, 2)
		end
		local hasCat = SuperPromotions.findQuestItem(player, SuperPromotions.config.tier3CatalystItemId, SuperPromotions.config.tier3CatalystActionId)
		if not hasCat then
			if SuperPromotions.giveTier3Catalyst(player) then
				npcHandler:say(string.format("Sintonização Astral %d/%d concluída! Entreguei o Catalisador Astral à sua mochila. Use-o (sem PZ Lock) para entrar no Santuário Astral solo contra o Soberano Astral da sua linhagem (fases aos 60%% e 25%% de HP)!", reqKills, reqKills), cid)
			else
				npcHandler:say("Você completou os 40 abates, mas não havia espaço/peso na mochila para o Catalisador Astral. Libere espaço e diga {astral} novamente.", cid)
			end
		else
			npcHandler:say("Você já possui o Catalisador Astral! Use-o (sem PZ Lock) para enfrentar o Soberano Astral no santuário solo e volte dizendo {astral}.", cid)
		end
		return true
	end

	if isConfirm then
		player:setStorageValue(st.tier3Stage, 1)
		player:setStorageValue(st.tier3Kills, 0)
		player:setStorageValue(st.tier3BossKilled, 0)
		player:setStorageValue(st.tier3TrialFailed, -1)
		lastTopic[cid] = nil
		npcHandler:say(string.format(
			"Iniciado o Despertar Astral (Tier 3)! Abata %d criaturas apex em Soul War, Gnomprona (Primal) ou Rotten Blood e retorne dizendo {astral} para receber o Catalisador Astral!",
			reqKills
		), cid)
	else
		npcHandler:say(string.format(
			"As relíquias acima do Nível 400 (Tier 3: Crypt, Sanguine e Moonsilver) guardam os segredos mais profundos das Super Classes. Para despertá-las no Nível %d+, você precisará abater %d criaturas apex (Soul War, Gnomprona ou Rotten Blood) e vencer o Soberano Astral da sua linhagem solo. Aceita iniciar o Despertar Astral agora? Diga {yes}.",
			reqLvl, reqKills
		), cid)
	end
	return true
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
		npcHandler:say("Você já selou seu destino como " .. info.name .. "! Sua maestria de Super Classe agora ressoa com relíquias clássicas do continente - examine equipamentos compatíveis no Look para despertar e extrair suas {affinities} ocultas.", cid)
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
		npcHandler:say("Para transcender em uma {super promotion}, você deve superar a Prova dos Ecos (20 criaturas de alto escalão) e enfrentar o guardião exclusivo da sua classe em uma arena individual para forjar o {seal}. Ao ascender, você também desperta a habilidade própria de extrair poderes ocultos adormecidos em certas relíquias ({affinities}). Aceita iniciar sua {mission} agora? Diga {yes}.", cid)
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
		lastTopic[cid] = nil
		npcHandler:say(describePaths(player), cid)
		return true
	elseif hasAnyKeyword(lowerMsg, {"tier 3", "tier3", "astral", "supremo", "401+", "700+"}) then
		return handleTier3Progression(cid, false)
	elseif hasAnyKeyword(lowerMsg, {"tier 2", "tier2", "primordial", "despertar", "awaken", "awakening", "catalyst", "catalisador", "nucleo", "core", "300+"}) then
		return handleTier2Progression(cid, false)
	elseif hasAnyKeyword(lowerMsg, {"affinit", "afinidade", "oculto", "ocultos", "extracao", "ressonancia", "potencial", "adormecido"}) then
		lastTopic[cid] = SuperPromotions.hasTier2Unlocked(player) and "tier3" or "tier2"
		npcHandler:say("Os Poderes Ocultos dividem-se em 3 Tiers: Tier 1 (< Nv. 300) desperta automaticamente na {super promotion}; Tier 2 (Lv. 300-400) exige Nível 550+ e o Despertar {primordial}; Tier 3 (Lv. 401+: Crypt, Sanguine e Moonsilver) exige Tier 2, Nível 700+ e o Despertar {astral}!", cid)
		return true
	elseif hasAnyKeyword(lowerMsg, {"yes", "accept", "start", "confirm", "sim", "aceito", "iniciar"}) then
		if lastTopic[cid] == "tier3" then
			return handleTier3Progression(cid, true)
		end
		if SuperPromotions.isSuperPromoted(player) or lastTopic[cid] == "tier2" then
			if SuperPromotions.hasTier2Unlocked(player) then
				return handleTier3Progression(cid, true)
			end
			return handleTier2Progression(cid, true)
		end
		return handleProgression(cid, true)
	elseif hasAnyKeyword(lowerMsg, {"super promotion", "promotion", "super", "ascens", "mission", "quest", "task", "trial", "status", "progress", "advance", "complete", "done", "crystal", "seal", "choose", "select", "retry", "again", "boss", "arena", "missao", "prova", "escolher", "selo", "cristal", "avancar", "promoc", "tentar"}) then
		if SuperPromotions.isSuperPromoted(player) and hasAnyKeyword(lowerMsg, {"mission", "quest", "task", "trial", "status", "progress", "advance", "missao", "prova", "boss", "arena", "avancar"}) then
			if SuperPromotions.hasTier2Unlocked(player) then
				return handleTier3Progression(cid, false)
			end
			return handleTier2Progression(cid, false)
		end
		lastTopic[cid] = nil
		return handleProgression(cid, false)
	end

	return true
end

npcHandler:setMessage(MESSAGE_GREET, "Saudações, |PLAYERNAME|. Eu sou Archon Aurelius, guardião dos Onze Caminhos. Busca compreender a {super promotion}, conhecer seus {paths}, desvendar as {affinities}, iniciar sua {mission}, buscar o Despertar {primordial} (Lv 550+) ou o Despertar {astral} (Lv 700+)?")
npcHandler:setMessage(MESSAGE_FAREWELL, "Que a chama da Ascensão guie seus passos, |PLAYERNAME|.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Retorne quando estiver preparado para transcender.")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
