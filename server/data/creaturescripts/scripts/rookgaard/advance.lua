local function promoteToRookRecruiter(player)
	player:setVocation(Vocation(10))
	if RookgaardLegacy and RookgaardLegacy.removeOracleScroll then
		RookgaardLegacy.removeOracleScroll(player)
	end
	player:addOutfitAddon(128, 3)
	player:addOutfitAddon(136, 3)
	player:getPosition():sendMagicEffect(CONST_ME_HOLYAREA)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
		"Você atingiu o Nível 9 em Rookgaard! Você não pode mais sair de Rookgaard e foi promovido automaticamente para Rook Recruiter!")
	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE,
		"[Rook Recruiter] Sua taxa de XP voltou ao normal do servidor e todos os addons do outfit Citizen foram liberados! Ao alcançar o Nível 32, você será promovido a Rook Guard.")
end

local function promoteToRookGuard(player)
	player:setVocation(Vocation(9))
	if RookgaardLegacy and RookgaardLegacy.removeOracleScroll then
		RookgaardLegacy.removeOracleScroll(player)
	end
	-- Garante addons do Citizen (128/136) e libera outfit de Guarda (Knight 131/139) com todos os addons
	player:addOutfitAddon(128, 3)
	player:addOutfitAddon(136, 3)
	player:addOutfit(131)
	player:addOutfit(139)
	player:addOutfitAddon(131, 3)
	player:addOutfitAddon(139, 3)
	player:getPosition():sendMagicEffect(CONST_ME_HOLYAREA)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
		"Você atingiu o Nível 32 em Rookgaard e foi promovido automaticamente para Rook Guard! Você recebeu o outfit de Guarda (Knight) com todos os addons!")
	Game.broadcastMessage(
		string.format("[ROOKGAARD] Parabéns ao jogador %s por alcançar o Nível 32 em Rookgaard e ser promovido a Rook Guard!", player:getName()),
		MESSAGE_STATUS_WARNING)
end

function onAdvance(player, skill, oldLevel, newLevel)
	if skill ~= SKILL_LEVEL or newLevel <= oldLevel then
		return true
	end

	local vocId = player:getVocation():getId()
	if vocId ~= 0 and vocId ~= 10 then
		return true
	end

	if vocId == 0 then
		if newLevel == 2 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
				"Nivel 2! Agora voce ja pode atravessar a ponte ao norte da vila de Rookgaard para cacar criaturas mais fortes. Digite !tutorial se precisar de ajuda.")
		elseif newLevel == 5 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
				"Nivel 5! Falta pouco para o Nivel 8, quando voce podera escolher sua classe e cidade na The Oracle. Digite !tutorial para conhecer as classes.")
		elseif oldLevel < 8 and newLevel == 8 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
				"Parabens! Voce alcancou o Nivel 8 e ja pode escolher sua classe e cidade! Suba ate o ultimo andar da Academia de Rookgaard e fale com a The Oracle (diga 'hi', 'sim', escolha Thais/Carlin/Venore e Knight/Paladin/Sorcerer/Druid).")
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE,
				"[Legado de Rookgaard] Ao sair pela The Oracle, voce ganha o outfit Citizen Full, o outfit da sua classe Full, montaria Donkey (Burro), 5 bencaos, +50 HP/Mana, +100 Cap e +20% XP/Skills ate o nivel 50! Digite !tutorial para ver o passo a passo.")
			if RookgaardLegacy and RookgaardLegacy.grantOracleScroll then
				RookgaardLegacy.grantOracleScroll(player)
			end
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE,
				"[Rookgaard] No Nível 8, sua taxa de XP e skills fica em 1x (padrão oficial). Atenção: se chegar ao Nível 9, você não poderá mais sair de Rookgaard e será promovido a Rook Recruiter!")
		elseif newLevel >= 9 and newLevel < 32 then
			promoteToRookRecruiter(player)
		elseif newLevel >= 32 then
			promoteToRookGuard(player)
		end
	elseif vocId == 10 and newLevel >= 32 then
		promoteToRookGuard(player)
	end

	return true
end
