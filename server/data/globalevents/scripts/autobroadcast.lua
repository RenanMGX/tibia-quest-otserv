function onThink(interval, lastExecution)
	local templeCooldownMinutes = tonumber(os.getenv("GAME_TEMPLE_COOLDOWN_MINUTES")) or 10
	templeCooldownMinutes = math.max(0, templeCooldownMinutes)

	local messages = {
		string.format("[COMANDOS] Use !temple para voltar ao templo da sua cidade uma vez a cada %d minuto(s).", templeCooldownMinutes),
		string.format("[COMANDOS] Precisa voltar em segurança? Use !temple e aguarde %d minuto(s) entre os retornos.", templeCooldownMinutes),
		string.format("[COMANDOS] Não use !temple em combate ou com caveira vermelha/preta. O tempo de espera é de %d minuto(s).", templeCooldownMinutes),
		string.format("[COMANDOS] Digite !temple para teleportar ao templo da sua cidade. Tempo de espera: %d minuto(s).", templeCooldownMinutes),
		"[COMANDOS] Use !kills para ver seus frags e !online para listar os jogadores conectados.",
		"[COMANDOS] Use !bless para conferir ou obter as bênçãos disponíveis. Use !aol para obter o Amuleto da Perda.",
		"[COMANDOS] Use !serverinfo para ver experiência, loot, magia e outras informações do servidor.",
		"[COMANDOS] Use !uptime para saber há quanto tempo o servidor está online.",
		"[AUTOLOOT] Colete itens e moedas automaticamente! Digite !autoloot no jogo ou veja o guia completo na aba AutoLoot do site.",
		"[AUTOLOOT] Ative a coleta de moedas com !autoloot gold e adicione seus itens favoritos com !autoloot add <item>.",
		"[REWARD CHEST] Em bosses especiais, todo jogador que participa causando dano, tankando ou curando aliados recebe seu próprio loot no corpo ou no Baú de Recompensas (Depot)!",
		"[DAILY REWARD] Já pegou sua recompensa diária hoje? Digite !daily para resgatar suprimentos, stamina, bônus de treino e XP boost progressivo!",
		"[TASKS] Aceite missões de caça com !task, acompanhe o contador na tela e ganhe XP, gold, Task Points e Boss Points para enfrentar bosses exclusivos!",
		"[PARTY FINDER] Procurando time para hunt, quest ou boss? Digite !lfg (ou !party) para anunciar seu grupo ou encontrar jogadores compatíveis com seu nível e vocação!",
		"[FORGE] Aprimore seus equipamentos até +5 ou funda itens iguais com !forge para ganhar bônus de atributo, Fatal (Onslaught) e Esquiva (Ruse)!",
		"[MAESTRIA] A cada nível você ganha +3 pontos para evoluir Vida, Mana, Cap, Magic Level ou Skills! Digite !points no jogo.",
		"[LIVE CAST] Quer transmitir sua hunt ao vivo? Use !cast (ou !cast senha) e apareça na página Live Cast do site!",
		"[RECOMPENSA DE NÍVEL] Alcance os níveis 8, 40, 50, 75, 100, 150 e 200 para ganhar bônus automáticos em ouro e itens!",
		"[RAIDS] Fique atento aos avisos de invasão! Montarias raras (Draptor, Panther, Cavebear, Manta Ray, Crustacea), Roshamuul e Bosses acontecem o dia todo - veja a lista completa na aba Raids do site.",
		"[LOTERIA & MYSTERY BOX] A cada 2 horas um jogador online (Lv 20+) ganha 1x Golden Raid Token + 1x Mystery Box! Você também pode trocar Tokens por Mystery Boxes em !eventshop.",
		"[HAPPY HOUR] Todos os dias às 21:00 começa a Happy Hour com +30% de XP global por 1 hora! Reúna seu time com !lfg.",
		"[SEGURANÇA] Nunca compartilhe sua senha. Use uma senha diferente das usadas em outros servidores.",
		"[REGRAS] Respeite os jogadores e a equipe. Acusações e denúncias devem ser enviadas pelos canais oficiais.",
		"[CASAS] Use !buyhouse próximo à casa desejada para comprar ou conferir a disponibilidade.",
		"[PROGRESSO] Organize suas tarefas, conserve poções e prepare-se antes de enfrentar áreas difíceis.",
		"[EVENTOS] Fique atento aos avisos do servidor para participar dos eventos especiais."
	}

	Game.broadcastMessage(messages[math.random(1, #messages)], MESSAGE_STATUS_WARNING)
	return true
end