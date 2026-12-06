function onAdvance(player, skill, oldLevel, newLevel)
	if skill ~= SKILL_LEVEL or newLevel <= oldLevel or player:getVocation():getId() ~= 0 then
		return true
	end

	if newLevel == 2 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
			"Nivel 2! Agora voce ja pode atravessar a ponte ao norte da vila de Rookgaard para cacar criaturas mais fortes. Digite !tutorial se precisar de ajuda.")
	elseif newLevel == 5 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
			"Nivel 5! Falta pouco para o Nivel 8, quando voce podera escolher sua classe e cidade na The Oracle. Digite !tutorial para conhecer as classes.")
	elseif oldLevel < 8 and newLevel >= 8 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
			"Parabens! Voce alcancou o Nivel 8 e ja pode escolher sua classe e cidade! Suba ate o ultimo andar da Academia de Rookgaard e fale com a The Oracle (diga 'hi', 'yes', escolha Thais/Carlin/Venore e Knight/Paladin/Sorcerer/Druid).")
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE,
			"[Legado de Rookgaard] Ao sair pela The Oracle, voce ganha o outfit Citizen Full, o outfit da sua classe Full, montaria Donkey (Burro), 5 bencaos, +50 HP/Mana, +100 Cap e +20% XP/Skills ate o nivel 50! Digite !tutorial para ver o passo a passo.")
		if RookgaardLegacy and RookgaardLegacy.grantOracleScroll then
			RookgaardLegacy.grantOracleScroll(player)
		end
	elseif newLevel == 10 or newLevel == 20 or newLevel == 30 then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE,
			string.format("[Guia de Rookgaard] Voce esta no Nivel %d! Lembre-se de ir ate a The Oracle (topo da Academia) antes de passar do Nivel 31 para escolher sua classe e cidade. Digite !tutorial para ajuda.", newLevel))
	end

	return true
end
