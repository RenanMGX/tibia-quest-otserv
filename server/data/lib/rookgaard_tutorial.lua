-- Guia e Tutorial Interativo para Iniciantes em Rookgaard
-- Explica o que fazer na ilha, como conseguir uma classe (vocacao),
-- como escolher uma cidade e quais recompensas exclusivas o jogador ganha.

RookgaardTutorial = RookgaardTutorial or {}

RookgaardTutorial.config = {
	menuModalId = 7860,
	topicModalId = 7861,
	buttonRead = 1,
	buttonBack = 2,
	buttonClose = 3,
	minOracleLevel = 8,
	maxOracleLevel = 8,
	storageShown = Storage.RookgaardTutorialShown or 50724
}

RookgaardTutorial.topics = {
	{
		title = "1. Primeiros Passos em Rookgaard (O que fazer)",
		body = table.concat({
			"Bem-vindo a Rookgaard, a ilha dos iniciantes!",
			"",
			"Seu objetivo principal aqui e chegar ao Nivel 8 para escolher",
			"sua Classe (Vocacao) e sua Cidade no continente principal.",
			"",
			"Como comecar rapido:",
			"- Cace Rats no bueiro do centro da vila (clique com o botao",
			"  direito na grade de metal no chao e selecione 'Use').",
			"- No Nivel 2, voce ja pode cruzar a ponte ao norte da vila",
			"  para cacar Snakes, Spiders, Wolves, Trolls e Skeletons.",
			"- Clique com o botao direito no corpo dos monstros mortos para",
			"  pegar Gold Coins e itens. Use !autoloot para pegar automatico!",
			"- Fale 'hi' para o monge Cipfried no templo se precisar de cura.",
			"- Para negociar com NPCs, diga 'hi' e depois 'trade'."
		}, "\n")
	},
	{
		title = "2. Como Conseguir uma Classe (Nivel 8+)",
		body = table.concat({
			"Voce comeca sem classe (No Vocation). Para ganhar uma classe:",
			"",
			"1. Alcance pelo menos o Nivel 8 em Rookgaard.",
			"   (Atencao: voce deve sair antes de passar do Nivel 31!)",
			"2. Va ate a Academia de Rookgaard, no centro da vila.",
			"3. Suba as escadas ate o ultimo andar da Academia.",
			"4. La estara a NPC 'The Oracle' (uma estatua/oraculo).",
			"5. Converse com ela no chat local para escolher:",
			"   - Sua Cidade natal no continente",
			"   - Sua Classe (Knight, Paladin, Sorcerer, Druid ou Monk)",
			"",
			"Dica: se quiser ajuda para decidir, leia os topicos 3, 4 e 5",
			"deste guia usando o comando !tutorial a qualquer momento."
		}, "\n")
	},
	{
		title = "3. Guia das Classes (Qual escolher?)",
		body = table.concat({
			"Escolha o estilo de jogo que mais combina com voce:",
			"",
			"- KNIGHT (Cavaleiro):",
			"  Combate corpo a corpo com espadas, machados ou clavas.",
			"  Tem muita vida e defesa. Otimo para iniciantes e solo.",
			"",
			"- PALADIN (Paladino):",
			"  Combate a distancia usando lancas, arcos e flechas.",
			"  Equilibrio entre dano alto, boa vida e magias sagradas.",
			"",
			"- SORCERER (Feiticeiro):",
			"  Mago ofensivo focado em magias de Fogo, Energia e Morte.",
			"  Tem menos vida, mas causa altissimo dano em area e solo.",
			"",
			"- DRUID (Druida):",
			"  Mago versatil focado em Gelo, Terra e magias de Cura.",
			"  Muito procurado para cacar em grupo e otimo no solo."
		}, "\n")
	},
	{
		title = "4. Como Escolher uma Cidade",
		body = table.concat({
			"Ao falar com a The Oracle, voce escolhera onde vai morar",
			"quando sair de Rookgaard. As 3 opcoes sao:",
			"",
			"- THAIS:",
			"  A cidade mais classica e movimentada. Fica ao sul e tem",
			"  otimo acesso a Trolls, Rotworms, Cyclops e quests iniciais.",
			"",
			"- CARLIN:",
			"  Cidade tranquila ao norte, organizada e facil de navegar.",
			"  Proxima de Amazons, Valkyries e da ilha gelada de Folda.",
			"",
			"- VENORE:",
			"  Cidade pantanosa a leste, muito popular entre jogadores.",
			"  Perto de Rotworms, Swamp Trolls, Amazons e Dragons.",
			"",
			"Dica: Thais e Venore sao excelentes para quem esta comecando!"
		}, "\n")
	},
	{
		title = "5. Passo a Passo na The Oracle (O que digitar)",
		body = table.concat({
			"Quando estiver no Nivel 8+ diante da NPC The Oracle",
			"(ultimo andar da Academia de Rookgaard), digite no chat:",
			"",
			"  1) Digite:  hi",
			"  2) Digite:  yes",
			"  3) Escolha a cidade digitando:  thais   (ou carlin / venore)",
			"  4) Escolha a classe digitando:  knight  (ou paladin / sorcerer / druid / monk)",
			"  5) Confirme digitando:  yes",
			"",
			"Assim que confirmar, voce sera teleportado automaticamente",
			"para o templo da cidade escolhida com:",
			"- Equipamentos iniciais da sua nova classe",
			"- Mochila com corda, pa e pocao",
			"- Todas as recompensas exclusivas do Legado de Rookgaard!"
		}, "\n")
	},
	{
		title = "6. Recompensas Exclusivas de Rookgaard (Legado)",
		body = table.concat({
			"Quem inicia em Rookgaard e sai pela The Oracle recebe",
			"bonus permanentes e exclusivos no personagem:",
			"",
			"- Outfit 'Citizen' e Outfit da sua classe com Full Addons (1 e 2)",
			"- Montaria 'Donkey' (Burro)",
			"- Todas as 5 Bencaos (Blessings) gratuitas na partida",
			"- +50 de Vida Maxima, +50 de Mana e +100 oz de Capacidade",
			"  gravados permanentemente no personagem",
			"- Memoria de Rookgaard: +20% de XP e +20% de treino em",
			"  Skills/Magic Level ate o Nivel 50!",
			"",
			"Vale muito a pena completar sua jornada ate o Nivel 8!"
		}, "\n")
	},
	{
		title = "7. Comandos Uteis do Servidor",
		body = table.concat({
			"Use estes comandos no chat a qualquer momento:",
			"",
			"- !tutorial  (ou !guia / !rook): abre este guia",
			"- !autoloot : configura coleta automatica de gold e itens",
			"- !daily    : resgata sua recompensa diaria (XP/Skill/Itens)",
			"- !task     : abre o sistema de missoes de caca",
			"- !exp      : mostra seu bonus de experiencia atual",
			"- !bless    : compra bencaos (apos sair de Rookgaard)",
			"- !aol      : compra Amulet of Loss (protege itens ao morrer)",
			"- !lfg      : procura grupo (party) para cacar"
		}, "\n")
	}
}

function RookgaardTutorial.openMenu(player)
	if ServerModals and ServerModals.isClient(player) then return ServerModals.openTab(player, "tutorial") end
	if not player then
		return false
	end

	local level = player:getLevel()
	local vocId = player:getVocation():getId()
	local headerLines = {}

	if vocId == 0 then
		if level < RookgaardTutorial.config.minOracleLevel then
			headerLines[#headerLines + 1] = string.format(
				"Status: Nivel %d (Sem Classe) | Meta: chegar ao Nivel 8 para falar com a The Oracle.",
				level
			)
		elseif level <= RookgaardTutorial.config.maxOracleLevel then
			headerLines[#headerLines + 1] = string.format(
				"Status: Nivel %d (PRONTO!) | Va ao topo da Academia e fale com a The Oracle!",
				level
			)
		else
			headerLines[#headerLines + 1] = string.format(
				"Status: Nivel %d (Acima do limite da The Oracle: nivel %d).",
				level, RookgaardTutorial.config.maxOracleLevel
			)
		end
	else
		headerLines[#headerLines + 1] = string.format(
			"Status: Nivel %d (%s) | Voce ja escolheu sua classe!",
			level, player:getVocation():getName()
		)
	end

	headerLines[#headerLines + 1] = "Selecione um topico abaixo e clique em 'Ler' (ou aperte Enter):"

	local window = ModalWindow(
		RookgaardTutorial.config.menuModalId,
		"Guia do Iniciante - Rookgaard",
		table.concat(headerLines, "\n")
	)

	for i, topic in ipairs(RookgaardTutorial.topics) do
		window:addChoice(i, topic.title)
	end

	window:addButton(RookgaardTutorial.config.buttonRead, "Ler")
	window:setDefaultEnterButton(RookgaardTutorial.config.buttonRead)
	window:addButton(RookgaardTutorial.config.buttonClose, "Fechar")
	window:setDefaultEscapeButton(RookgaardTutorial.config.buttonClose)
	window:sendToPlayer(player)
	return true
end

function RookgaardTutorial.openTopic(player, topicIndex)
	if not player then
		return false
	end

	local topic = RookgaardTutorial.topics[topicIndex]
	if not topic then
		return RookgaardTutorial.openMenu(player)
	end

	local window = ModalWindow(
		RookgaardTutorial.config.topicModalId,
		topic.title,
		topic.body
	)

	window:addButton(RookgaardTutorial.config.buttonBack, "Voltar")
	window:setDefaultEnterButton(RookgaardTutorial.config.buttonBack)
	window:addButton(RookgaardTutorial.config.buttonClose, "Fechar")
	window:setDefaultEscapeButton(RookgaardTutorial.config.buttonClose)
	window:sendToPlayer(player)
	return true
end

function RookgaardTutorial.handleModal(player, modalWindowId, buttonId, choiceId)
	if modalWindowId == RookgaardTutorial.config.menuModalId then
		if buttonId == RookgaardTutorial.config.buttonRead then
			RookgaardTutorial.openTopic(player, choiceId)
		end
		return true
	elseif modalWindowId == RookgaardTutorial.config.topicModalId then
		if buttonId == RookgaardTutorial.config.buttonBack then
			RookgaardTutorial.openMenu(player)
		end
		return true
	end
	return false
end

local function openTutorialDelayed(playerId)
	local player = Player(playerId)
	if player then
		RookgaardTutorial.openMenu(player)
	end
end

function RookgaardTutorial.onPlayerLogin(player)
	if not player then
		return
	end
	local vocId = player:getVocation():getId()
	local curLevel = player:getLevel()
	if vocId == 9 then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE,
			"[Rook Guard] Você é um Rook Guard permanente em Rookgaard.")
		return
	end
	if vocId == 10 then
		if curLevel >= 32 then
			player:setVocation(Vocation(9))
			player:addOutfit(131)
			player:addOutfit(139)
			player:addOutfitAddon(131, 3)
			player:addOutfitAddon(139, 3)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
				"Você atingiu o Nível 32 em Rookgaard e foi promovido para Rook Guard! Você recebeu o outfit de Guarda (Knight) com todos os addons!")
		else
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE,
				"[Rook Recruiter] Você é um Rook Recruiter em Rookgaard (próxima promoção: Rook Guard no Nível 32).")
		end
		return
	end
	if vocId ~= 0 then
		return
	end
	if curLevel >= 32 then
		player:setVocation(Vocation(9))
		if RookgaardLegacy and RookgaardLegacy.removeOracleScroll then
			RookgaardLegacy.removeOracleScroll(player)
		end
		player:addOutfitAddon(128, 3)
		player:addOutfitAddon(136, 3)
		player:addOutfit(131)
		player:addOutfit(139)
		player:addOutfitAddon(131, 3)
		player:addOutfitAddon(139, 3)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
			"Você atingiu o Nível 32 em Rookgaard e foi promovido para Rook Guard! Você recebeu o outfit de Guarda (Knight) com todos os addons!")
		return
	elseif curLevel >= 9 then
		player:setVocation(Vocation(10))
		if RookgaardLegacy and RookgaardLegacy.removeOracleScroll then
			RookgaardLegacy.removeOracleScroll(player)
		end
		player:addOutfitAddon(128, 3)
		player:addOutfitAddon(136, 3)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
			"Você atingiu o Nível 9 em Rookgaard e foi promovido para Rook Recruiter! Todos os addons do outfit Citizen foram liberados.")
		return
	end

	local level = player:getLevel()
	local isFirstTime = player:getStorageValue(RookgaardTutorial.config.storageShown) ~= 1

	if isFirstTime then
		player:setStorageValue(RookgaardTutorial.config.storageShown, 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
			"Bem-vindo a Rookgaard! Seu objetivo e alcancar o Nivel 8 e falar com a The Oracle (no andar de cima da Academia) para escolher sua classe e cidade.")
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE,
			"[Guia de Rookgaard] Cace Rats no bueiro para subir de nivel. Ao chegar no Nivel 8, suba na Academia e fale com a The Oracle (cidades: Thais, Carlin ou Venore; classes: Knight, Paladin, Sorcerer ou Druid).")
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE,
			"[Tutorial] Digite !tutorial (ou !guia) a qualquer momento para abrir o guia completo com explicacoes de classes, cidades e recompensas.")
		addEvent(openTutorialDelayed, 1200, player:getId())
	else
		if level < RookgaardTutorial.config.minOracleLevel then
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE,
				string.format("[Guia de Rookgaard] Nivel atual: %d/8. Alcance o Nivel 8 e fale com a The Oracle na Academia para escolher sua classe e cidade. Digite !tutorial para ajuda.", level))
		elseif level <= RookgaardTutorial.config.maxOracleLevel then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
				"Voce ja esta no Nivel 8+! Va ate o ultimo andar da Academia de Rookgaard e fale com a The Oracle para escolher sua classe e sua cidade. Digite !tutorial para ver o passo a passo.")
		end
	end

	if level >= RookgaardTutorial.config.minOracleLevel and RookgaardLegacy and RookgaardLegacy.grantOracleScroll then
		RookgaardLegacy.grantOracleScroll(player)
	end
end
