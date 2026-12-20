ExpRate = {
	BONUS_EXP_STORAGE = 61398,
	BONUS_EXP_MULT = 1.3
}

function ExpRate.formatMultiplier(mult)
	local formatted = string.format('%.2fx', mult)
	return (formatted:gsub('%.?0+x$', 'x'))
end

function ExpRate.getStageMultiplier(player)
	local vocId = player:getVocation():getId()
	local level = player:getLevel()

	if vocId == VOCATION_NONE then
		if level >= 8 then
			return 1, true
		end
		return configManager.getNumber(configKeys.RATE_ROOK_EXPERIENCE), false
	end

	if level <= 20 then
		return tonumber(os.getenv('GAME_EXP_STAGE_9_20')) or 100, false
	elseif level <= 50 then
		return tonumber(os.getenv('GAME_EXP_STAGE_21_50')) or 80, false
	elseif level <= 100 then
		return tonumber(os.getenv('GAME_EXP_STAGE_51_100')) or 60, false
	elseif level <= 180 then
		return tonumber(os.getenv('GAME_EXP_STAGE_101_180')) or 40, false
	elseif level <= 250 then
		return tonumber(os.getenv('GAME_EXP_STAGE_181_250')) or 20, false
	elseif level <= 350 then
		return tonumber(os.getenv('GAME_EXP_STAGE_251_350')) or 10, false
	end

	return tonumber(os.getenv('GAME_EXP_STAGE_351_PLUS')) or 5, false
end

function ExpRate.getDetails(player)
	local stageMultiplier, isLockedRook8 = ExpRate.getStageMultiplier(player)
	if isLockedRook8 then
		return {
			stageMultiplier = 1,
			isLockedRook8 = true,
			staminaMultiplier = 1,
			bonusCardMultiplier = 1,
			bonusCardRemaining = 0,
			rookLegacyMultiplier = 1,
			dailyExpMultiplier = 1,
			dailyExpRemaining = 0,
			happyHourMultiplier = 1,
			seasonalMultiplier = 1,
			nonStaminaBonusMultiplier = 1,
			totalMultiplier = 1,
			baseXpGainPct = 100,
			xpBoostPct = 0,
			staminaPct = 100,
			xpBoostTime = 0
		}
	end

	local staminaMultiplier = 1
	if configManager.getBoolean(configKeys.STAMINA_SYSTEM) then
		local staminaMinutes = player:getStamina()
		if staminaMinutes > 2400 and player:isPremium() then
			staminaMultiplier = 1.5
		elseif staminaMinutes <= 840 then
			staminaMultiplier = 0.5
		end
	end

	local bonusCardRemaining = math.max(0, player:getStorageValue(ExpRate.BONUS_EXP_STORAGE) - os.time())
	local bonusCardMultiplier = bonusCardRemaining > 0 and ExpRate.BONUS_EXP_MULT or 1

	local rookLegacyMultiplier = 1

	local dailyExpMultiplier = 1
	local dailyExpRemaining = 0
	if DailyReward then
		local mult = DailyReward.getExpMultiplier(player)
		if mult > 1 then
			dailyExpMultiplier = mult
		end
		if DailyReward.getXpBoostRemaining then
			local rem = DailyReward.getXpBoostRemaining(player)
			dailyExpRemaining = math.max(0, rem or 0)
		end
	end

	local happyHourMultiplier = 1
	if WorldEvents then
		local mult = WorldEvents.getHappyHourMultiplier()
		if mult > 1 then
			happyHourMultiplier = mult
		end
	end

	local seasonalMultiplier = 1
	if SeasonalEvents then
		local mult = SeasonalEvents.getExpMultiplier()
		if mult > 1 then
			seasonalMultiplier = mult
		end
	end

	local nonStaminaBonusMultiplier = bonusCardMultiplier
		* rookLegacyMultiplier
		* dailyExpMultiplier
		* happyHourMultiplier
		* seasonalMultiplier

	local totalMultiplier = stageMultiplier * staminaMultiplier * nonStaminaBonusMultiplier

	local baseXpGainPct = math.min(65535, math.max(0, math.floor(stageMultiplier * 100 + 0.5)))
	local xpBoostPct = math.min(65535, math.max(0, math.floor(stageMultiplier * (nonStaminaBonusMultiplier - 1) * 100 + 0.5)))
	local staminaPct = math.floor(staminaMultiplier * 100 + 0.5)
	local xpBoostTime = math.min(65535, math.max(bonusCardRemaining, dailyExpRemaining))

	return {
		stageMultiplier = stageMultiplier,
		isLockedRook8 = false,
		staminaMultiplier = staminaMultiplier,
		bonusCardMultiplier = bonusCardMultiplier,
		bonusCardRemaining = bonusCardRemaining,
		rookLegacyMultiplier = rookLegacyMultiplier,
		dailyExpMultiplier = dailyExpMultiplier,
		dailyExpRemaining = dailyExpRemaining,
		happyHourMultiplier = happyHourMultiplier,
		seasonalMultiplier = seasonalMultiplier,
		nonStaminaBonusMultiplier = nonStaminaBonusMultiplier,
		totalMultiplier = totalMultiplier,
		baseXpGainPct = baseXpGainPct,
		xpBoostPct = xpBoostPct,
		staminaPct = staminaPct,
		xpBoostTime = xpBoostTime
	}
end


function ExpRate.getExpForLevel(level)
	level = math.max(1, math.floor(tonumber(level) or 1))
	local lv = level - 1
	return math.floor(((50 * lv * lv * lv) - (150 * lv * lv) + (400 * lv)) / 3)
end

function ExpRate.getExpToNextLevel(level)
	level = math.max(1, math.floor(tonumber(level) or 1))
	return math.max(100, ExpRate.getExpForLevel(level + 1) - ExpRate.getExpForLevel(level))
end

function ExpRate.getStageMultiplierForLevel(level)
	level = math.max(1, math.floor(tonumber(level) or 1))
	if level <= 20 then
		return tonumber(os.getenv('GAME_EXP_STAGE_9_20')) or 100
	elseif level <= 50 then
		return tonumber(os.getenv('GAME_EXP_STAGE_21_50')) or 80
	elseif level <= 100 then
		return tonumber(os.getenv('GAME_EXP_STAGE_51_100')) or 60
	elseif level <= 180 then
		return tonumber(os.getenv('GAME_EXP_STAGE_101_180')) or 40
	elseif level <= 250 then
		return tonumber(os.getenv('GAME_EXP_STAGE_181_250')) or 20
	elseif level <= 350 then
		return tonumber(os.getenv('GAME_EXP_STAGE_251_350')) or 10
	end
	return tonumber(os.getenv('GAME_EXP_STAGE_351_PLUS')) or 5
end

-- Calcula recompensa de XP 100% dinamica com teto estrito por fracao do nivel atual.
-- Se os stages (GAME_EXP_STAGE_*) ou a XP XML das criaturas forem ajustados, o valor escala automaticamente.
function ExpRate.getDynamicQuestExp(player, baseMonsterExp, killCount, bonusRatio, maxLevelFraction)
	if not player then
		return 0, 0, 0, 1
	end
	local stageMult, isLockedRook8 = ExpRate.getStageMultiplier(player)
	if isLockedRook8 then
		return 0, 0, 0, 1
	end

	local rawMonster = math.max(0, tonumber(baseMonsterExp) or 0)
	local kills = math.max(0, tonumber(killCount) or 0)
	local ratio = math.max(0.01, tonumber(bonusRatio) or 0.20)
	local maxFrac = math.max(0.01, math.min(1.0, tonumber(maxLevelFraction) or 0.45))

	local rawExp = math.floor(rawMonster * kills * ratio * stageMult)
	local nextLvlExp = ExpRate.getExpToNextLevel(player:getLevel())
	local capExp = math.floor(nextLvlExp * maxFrac)
	local finalExp = math.max(0, math.min(rawExp, capExp))
	return finalExp, rawExp, capExp, stageMult
end
