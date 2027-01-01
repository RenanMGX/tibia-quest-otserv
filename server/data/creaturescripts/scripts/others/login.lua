local events = {
	'ElementalSpheresOverlords',
	'BigfootBurdenVersperoth',
	'Razzagorn',
	'Shatterer',
	'Zamulosh', 
	'The Hunger',
	'The Rage',
	'Eradicator',
	'Eradicator1',
	'Rupture',
	'World Devourer',   
	'Tarbaz',
	'Shulgrax',
	'Ragiaz',
	'Plagirath',
	'Mazoran',
	'Destabilized',
	'BigfootBurdenWiggler',
	'SvargrondArenaKill',
	'NewFrontierShardOfCorruption',
	'NewFrontierTirecz',
	'ServiceOfYalaharDiseasedTrio',
	'ServiceOfYalaharAzerus',
	'ServiceOfYalaharQuaraLeaders',
	'InquisitionBosses',
	'InquisitionUngreez',
	'KillingInTheNameOfKills',
	'KillingInTheNameOfKillss',
	'KillingInTheNameOfKillsss',
	'MastersVoiceServants',
	'SecretServiceBlackKnight',
	'ThievesGuildNomad',
	'WotELizardMagistratus',
	'WotELizardNoble',
	'WotEKeeper',
	'Maxxed',
	'WotEBosses',
	'WotEZalamon',
	'WarzoneThree',
	'PlayerDeath',
	'AdvanceSave',
	'bossesWarzone',
	'AdvanceRookgaard',
	'PythiusTheRotten',
	'AutoLoot',
	'AutoLootModal',
	'AutoLootOpcode',
	'HuntAnalyserKill',
	'HuntAnalyserOpcode',
	'HuntAnalyserLogout',
	'DailyRewardModal',
	'TaskSystemKill',
	'DreamCourtsKill',
	'TaskSystemModal',
	'TaskSystemOpcode',
	'TaskSystemLogout',
	'TaskSystemDeath',
	'ProgressionKill',
	'ProgressionModal',
	'ProgressionOpcode',
	'ProgressionLogout',
	'ServerModalsOpcode',
	'ServerModalsLogout',
	'LeverConfirmOpcode',
	'LeverConfirmModal',
	'LeverConfirmLogout',
	'PartyFinderModal',
	'PartyFinderLogout',
	'EventShopModal',
	'RookgaardTutorialModal',
	'HelpCommandsModal',
	'DropLoot',
	'Yielothax',
	'BossParticipation',
	'Energized Raging Mage',
	'Raging Mage', 
	'modalMD1',
	'VibrantEgg',
	'DeathCounter',
	'KillCounter',
	'bless1',
	'FreeBlessAdvance',
	'lowerRoshamuul',
	'SpikeTaskQuestCrystal',
	'SpikeTaskQuestDrillworm',
	'petlogin',
	'Idle',
	'petthink',
	'UpperSpikeKill',
	'MiddleSpikeKill',
	'LowerSpikeKill',
  'LadyTenebrisKilled',
  'LloydKilled',
  'ThornKnightKilled',
  'DragonkingKilled',
  'HorrorKilled',
  'TimeGuardianKilled',
  'GoldenServantKilled',
  'DiamondServantKilled',
  'LastLoreKilled',
  'thornknight',
  'timeguardian',
  'dragonking',
  'TreeKill',
  'GrayIslandBosses',
  'SuperPromoKill',
  'SuperPromoModal',
  'SuperPromoLogout',
  'SuperPromoDeath',
  'SuperPromoOpcode',
  'HiddenPowersOpcode',
  'CliportOpcode',
  'PerfDiagOpcode',
  'PerfDiagLogout'
}
 
local function onMovementRemoveProtection(cid, oldPosition, time)
	local player = Player(cid)
	if not player then
		return true
	end
 
	local playerPosition = player:getPosition()
	if (playerPosition.x ~= oldPosition.x or playerPosition.y ~= oldPosition.y or playerPosition.z ~= oldPosition.z) or player:getTarget() then
		player:setStorageValue(Storage.combatProtectionStorage, 0)
		return true
	end
 
	addEvent(onMovementRemoveProtection, 1000, cid, oldPosition, time - 1) 
end
 
function onLogin(player)
	-- Trava de segurança: classe secreta The Others (ID 24) exclusiva de Staff (GM/Admin)
	if player:getVocation():getId() == 24 then
		local grp = player:getGroup()
		if not grp or not grp:getAccess() or grp:getId() < 4 then
			print(string.format("[Security - onLogin] Jogador não-staff '%s' (group %d) tentou logar com vocação 24 (The Others). Revertido.", player:getName(), grp and grp:getId() or 0))
			player:setVocation(1, true)
			player:sendTextMessage(MESSAGE_STATUS_WARNING, "[Segurança] A classe 'The Others' é exclusiva da Staff e foi removida deste personagem.")
		end
	end
	local loginStr = 'Welcome to ' .. configManager.getString(configKeys.SERVER_NAME) .. '!'
	if player:getLastLoginSaved() <= 0 then
		loginStr = loginStr .. ' Please choose your outfit.'        
		player:setBankBalance(0)
		local defaultLook = (player:getSex() == 1 and 128 or 136)
		if player:getVocation():getId() == 20 then
			defaultLook = (player:getSex() == 1 and 1247 or 1248)
			if player:getItemCount(40352) == 0 and player:getItemCount(40347) == 0 then
				local eq = {{40352, 1}, {40189, 1}, {40272, 1}, {2468, 1}, {40203, 1}, {2661, 1}}
				for _, pair in ipairs(eq) do player:addItem(pair[1], pair[2]) end
				local bp = player:addItem(1988)
				if bp then
					for _, pair in ipairs({{40347, 1}, {2120, 1}, {2554, 1}, {7618, 1}, {7620, 1}}) do bp:addItem(pair[1], pair[2]) end
				end
			end
		end
		player:setOutfit({lookType = defaultLook, lookHead = 78, lookBody = 106, lookLegs = 58, lookFeet = 76})     
		player:sendTutorial(1)
	else
		if loginStr ~= "" then
			player:sendTextMessage(MESSAGE_STATUS_DEFAULT, loginStr)
		end

		loginStr = string.format('Your last visit was on %s.', os.date('%a %b %d %X %Y', player:getLastLoginSaved()))
	end
 
	player:sendTextMessage(MESSAGE_STATUS_DEFAULT, loginStr)
   
	local playerId = player:getId()
    
	player:loadSpecialStorage()

    --[[-- Maintenance mode
    if (player:getGroup():getId() < 2) then
        return false
    else
        
    end--]]

	if (player:getGroup():getId() >= 4 or player:getGroup():getAccess()) then
		local savedGhost = player:getStorageValue(79098)
		if savedGhost == 1 then
			player:setGhostMode(true)
		else
			player:setGhostMode(false)
			if savedGhost < 0 then
				player:setStorageValue(79098, 0)
			end
		end
	end

	-- Stamina
	nextUseStaminaTime[playerId] = 1

	-- EXP Stamina
	nextUseXpStamina[playerId] = 1

	-- Prey Stamina
	for i = 1, 3 do
		nextUseStaminaPrey[playerId + i] = {Time = 1}
	end

	-- Prey Data
	if (player:getVocation():getId() ~= 0) then
		local columnUnlocked = getUnlockedColumn(player)
		if (not columnUnlocked) then
			columnUnlocked = 0
		end

		for i = 0, columnUnlocked do
			sendPreyData(player, i)
		end
	end

	local roleId = StaffRoles and StaffRoles.getRole(player) or player:getGroup():getId()
	if roleId == 2 or roleId == 3 then
		local msg = [[:: Regras da Equipe de Tutores ::
			1) Com 3 advertências você perde o cargo.
			2) Sem conversas paralelas no Help; se houver ofensa ou spam, aplique mute.
			3) Seja educado no Help e no privado, orientando os jogadores com clareza.
			4) Mantenha sempre os canais Help e Tutor abertos enquanto estiver online.
			5) O canal Help é exclusivo para dúvidas sobre o jogo e o servidor.
			6) Não é permitido divulgar comércio ou grupos de hunt no canal Help.
			7) Caso o jogador relate um bug, oriente-o a usar !report ou abrir ticket no site.
			8) Mantenha boa escrita e postura exemplar como representante da equipe.
			- Comandos disponíveis: consulte !comandos.]]
		player:popupFYI(msg)
	end
   
	-- OPEN CHANNERLS (ABRIR CHANNELS)
	if table.contains({"Rookgaard", "Dawnport"}, player:getTown():getName())then
		player:openChannel(6) -- advertsing rook main
	else
		player:openChannel(5) -- advertsing main
	end
	player:openChannel(3) -- world chat
	--player:openChannel(7) -- help channel

	-- Rewards
	local rewards = #player:getRewardList()
	if(rewards > 0) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You have %d %s in your reward chest.", rewards, rewards > 1 and "rewards" or "reward"))
	end
 
	-- Update player id
	local stats = player:inBossFight()
	if stats then
		stats.playerId = player:getId()
	end
 
	player:registerEvent("RewardConfirmModal")
	player:registerEvent("RewardConfirmOpcode")
	player:registerEvent("RewardConfirmLogout")

	if DailyReward and (not SystemToggles or SystemToggles.isEnabled("daily_reward")) then
		local dailyStatus = DailyReward.getStatus(player)
		if dailyStatus.canClaim then
			local dailyInfo = DailyReward.config.days[dailyStatus.dayInCycle]
			player:sendTextMessage(
				MESSAGE_EVENT_ADVANCE,
				string.format("[Daily Reward] %s está disponível! Digite !daily para resgatar (Sequência: %d dia(s)).", dailyInfo.title, dailyStatus.nextStreak)
			)
		end
	end

	if RookgaardLegacy then
		RookgaardLegacy.syncPlayerOutfits(player)
	end

	if SeasonalEvents then
		SeasonalEvents.onPlayerLogin(player)
	end

	if TrainerPortals and TrainerPortals.validatePlayerZone then
		TrainerPortals.validatePlayerZone(player)
	end

	if StaffRoles and StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		player:setStorageValue(79094, 0)
		player:sendExtendedOpcode(61, player:getStorageValue(79093) == 1 and "1" or "0")
	end

	if MonkSystem and MonkSystem.onLogin then
		MonkSystem.onLogin(player)
	end

	if RookgaardTutorial then
		RookgaardTutorial.onPlayerLogin(player)
	end

	-- Events
	for i = 1, #events do
		player:registerEvent(events[i])
	end
 
	if player:getStorageValue(Storage.combatProtectionStorage) < 1 then
		player:setStorageValue(Storage.combatProtectionStorage, 1)
		onMovementRemoveProtection(playerId, player:getPosition(), 10)
	end

	-- Exp stats
	local staminaMinutes = player:getStamina()
	local Boost = player:getExpBoostStamina()
	if staminaMinutes > 2400 and player:isPremium() then
		player:setStaminaXpBoost(150) -- 200 = 1.0x, 200 = 2.0x, ... premium account
	elseif staminaMinutes <= 840 then
		player:setStaminaXpBoost(50) -- 50 = 0.5x   all players
	else
		player:setStaminaXpBoost(100)
	end

	player:setStoreXpBoost(Boost > 0 and 50 or 0)
	return true
end
