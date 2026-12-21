-- Sistema de Progressao Alternativa Dinamica: Contratos Diarios & Expedicao Semanal (!contratos)
-- XP 100% dinamica via ExpRate.getDynamicQuestExp, com travas anti-exploit e teto por conta.
Progression = Progression or {}

Progression.config = {
	opcode = 59,
	modalId = 7910,
	dailySlots = 3,
	maxDailyRerolls = 1,
	weeklyBiomeCount = 4,
	weeklyTokenId = 21399, -- Golden Raid Token (max 1 por conta/semana)
	maxStaminaMinutes = 42 * 60,
	storages = {
		dailyDay = 79200,
		dailyRerolls = 79202,
		dailyClaimedCount = 79203,
		slotBase = 79210,       -- slot i (1..3): id = base + (i-1)*3, kills = +1, done = +2 (79210..79218)
		weeklyIndex = 79220,
		weeklySlotsBase = 79221, -- 4 slots id: 79221..79224
		weeklyKillsBase = 79225, -- 4 kills: 79225..79228
		weeklyClaimed = 79229,
		totalDailyDone = 79230,
		totalWeeklyDone = 79231
	},
	-- Pools por faixa de nivel usando exclusivamente monstros existentes no realmap-spawn.xml
	pools = {
		-- Bracket 1: Lv 8..49
		{ id = 1,  bracket = 1, name = "Rotworms & Carrion",     creatures = {"rotworm", "carrion worm"}, kills = 90,  baseGold = 2500 },
		{ id = 2,  bracket = 1, name = "Larvas & Scarabs",       creatures = {"larva", "scarab"}, kills = 85,          baseGold = 3200 },
		{ id = 3,  bracket = 1, name = "Cyclops de Thais/Mist",  creatures = {"cyclops", "cyclops drone", "cyclops smith"}, kills = 75, baseGold = 3800 },
		{ id = 4,  bracket = 1, name = "Mutated Humans",         creatures = {"mutated human"}, kills = 75,            baseGold = 4200 },
		{ id = 5,  bracket = 1, name = "Amazons & Valkyries",    creatures = {"amazon", "valkyrie"}, kills = 80,       baseGold = 3000 },

		-- Bracket 2: Lv 50..99
		{ id = 6,  bracket = 2, name = "Bog Raiders",            creatures = {"bog raider"}, kills = 75,               baseGold = 8000 },
		{ id = 7,  bracket = 2, name = "Mutated Tigers",         creatures = {"mutated tiger"}, kills = 70,            baseGold = 8500 },
		{ id = 8,  bracket = 2, name = "Killer Caimans",         creatures = {"killer caiman"}, kills = 70,            baseGold = 9000 },
		{ id = 9,  bracket = 2, name = "Edron Heroes & Squires", creatures = {"vicious squire", "renegade knight", "hero"}, kills = 75, baseGold = 10500 },
		{ id = 10, bracket = 2, name = "Worker Golems",          creatures = {"worker golem"}, kills = 75,             baseGold = 10000 },
		{ id = 11, bracket = 2, name = "Feyrist Dark Fauns",     creatures = {"dark faun", "boogy"}, kills = 65,       baseGold = 9500 },

		-- Bracket 3: Lv 100..179
		{ id = 12, bracket = 3, name = "Vengoth/Vile Knights",   creatures = {"vile grandmaster", "renegade knight"}, kills = 80, baseGold = 15000 },
		{ id = 13, bracket = 3, name = "Feyrist Enfraquecidos",  creatures = {"enfeebled silencer", "weakened frazzlemaw"}, kills = 75, baseGold = 15500 },
		{ id = 14, bracket = 3, name = "Quaras Submersos",       creatures = {"quara predator", "quara hydromancer", "quara pincher"}, kills = 90, baseGold = 14000 },
		{ id = 15, bracket = 3, name = "Nightmares",             creatures = {"nightmare"}, kills = 80,                baseGold = 16500 },
		{ id = 16, bracket = 3, name = "Insectoids & Hive",      creatures = {"crawler", "waspoid"}, kills = 95,       baseGold = 14500 },
		{ id = 17, bracket = 3, name = "Licantropos (Were)",     creatures = {"werewolf", "wereboar", "werebear", "werebadger"}, kills = 85, baseGold = 17000 },

		-- Bracket 4: Lv 180..259
		{ id = 18, bracket = 4, name = "Oramond Minotaurs",      creatures = {"minotaur amazon", "moohtant", "execowtioner", "worm priestess"}, kills = 95, baseGold = 22000 },
		{ id = 19, bracket = 4, name = "War Golems",             creatures = {"war golem"}, kills = 85,                baseGold = 21000 },
		{ id = 20, bracket = 4, name = "Deeplings Profundos",    creatures = {"deepling warrior", "deepling guard", "deepling spellsinger"}, kills = 100, baseGold = 20500 },
		{ id = 21, bracket = 4, name = "Colmeia Elite (Hive)",   creatures = {"spidris", "kollos"}, kills = 85,        baseGold = 22500 },
		{ id = 22, bracket = 4, name = "Lizards & Drakens",      creatures = {"lizard chosen", "draken warmaster"}, kills = 95, baseGold = 23000 },

		-- Bracket 5: Lv 260..339
		{ id = 23, bracket = 5, name = "Otherworld Rupturas",    creatures = {"dread intruder", "reality reaver", "breach brood", "sparkion"}, kills = 100, baseGold = 28000 },
		{ id = 24, bracket = 5, name = "Destroyers & Torturers", creatures = {"destroyer", "dark torturer"}, kills = 95, baseGold = 27500 },
		{ id = 25, bracket = 5, name = "Glooth Fábrica",         creatures = {"glooth bandit", "glooth brigand"}, kills = 110, baseGold = 27000 },
		{ id = 26, bracket = 5, name = "Cemitério Perdido",      creatures = {"betrayed wraith", "lost soul", "hand of cursed fate"}, kills = 85, baseGold = 29000 },
		{ id = 27, bracket = 5, name = "Furies & Defilers",      creatures = {"fury", "defiler"}, kills = 85,          baseGold = 28500 },

		-- Bracket 6: Lv 340+ (ate 400+)
		{ id = 28, bracket = 6, name = "Palácio das Asuras",     creatures = {"dawnfire asura", "midnight asura", "frost flower asura", "true dawnfire asura", "true midnight asura", "true frost flower asura"}, kills = 110, baseGold = 34000 },
		{ id = 29, bracket = 6, name = "Ponte de Roshamuul",     creatures = {"frazzlemaw", "silencer"}, kills = 105, baseGold = 35000 },
		{ id = 30, bracket = 6, name = "Vales de Roshamuul",     creatures = {"guzzlemaw", "choking fear", "retching horror"}, kills = 100, baseGold = 36500 },
		{ id = 31, bracket = 6, name = "Abismo Ferumbras",       creatures = {"vexclaw", "grimeleech", "hellflayer"}, kills = 100, baseGold = 38000 },
		{ id = 32, bracket = 6, name = "Dragões & Juggernauts",   creatures = {"undead dragon", "blightwalker", "juggernaut"}, kills = 85, baseGold = 37000 }
	}
}

Progression.clientUsers = Progression.clientUsers or {}
Progression.lastKillMonsterId = Progression.lastKillMonsterId or {}
Progression.poolsById = {}
Progression.poolsByBracket = {}
Progression.creatureIndex = {}

for i = 1, #Progression.config.pools do
	local p = Progression.config.pools[i]
	Progression.poolsById[p.id] = p
	Progression.poolsByBracket[p.bracket] = Progression.poolsByBracket[p.bracket] or {}
	table.insert(Progression.poolsByBracket[p.bracket], p)
	for j = 1, #p.creatures do
		local cname = p.creatures[j]:lower()
		Progression.creatureIndex[cname] = Progression.creatureIndex[cname] or {}
		table.insert(Progression.creatureIndex[cname], p)
	end
end

function Progression.ensureSchema()
	if Progression.schemaReady then return end
	Progression.schemaReady = true
	db.query([[
		CREATE TABLE IF NOT EXISTS `player_progression_claims` (
			`account_id` INT NOT NULL,
			`period_key` VARCHAR(24) NOT NULL,
			`reward_type` VARCHAR(32) NOT NULL,
			`claims` INT NOT NULL DEFAULT 0,
			PRIMARY KEY (`account_id`, `period_key`, `reward_type`)
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
	]])
end

function Progression.getTodayIndex()
	local t = (SeasonalEvents and SeasonalEvents.getNowTable) and SeasonalEvents.getNowTable() or os.date("*t")
	local noon = os.time({ year = t.year, month = t.month, day = t.day, hour = 12, min = 0, sec = 0 })
	return math.floor(noon / 86400)
end

function Progression.getWeekIndex()
	local t = (SeasonalEvents and SeasonalEvents.getNowTable) and SeasonalEvents.getNowTable() or os.date("*t")
	local ref = os.time({ year = t.year, month = t.month, day = t.day, hour = 12, min = 0, sec = 0 })
	return tonumber(os.date("%G%V", ref)) or math.floor(Progression.getTodayIndex() / 7)
end

function Progression.getBracketForLevel(level)
	level = tonumber(level) or 8
	if level < 50 then return 1
	elseif level < 100 then return 2
	elseif level < 180 then return 3
	elseif level < 260 then return 4
	elseif level < 340 then return 5
	end
	return 6
end

local function getPoolAvgExp(pool)
	if pool._avgExp then
		return pool._avgExp
	end
	local sum, cnt = 0, 0
	for i = 1, #pool.creatures do
		local mt = MonsterType(pool.creatures[i])
		if mt then
			local e = mt:getExperience()
			if e and e > 0 then
				sum = sum + e
				cnt = cnt + 1
			end
		end
	end
	pool._avgExp = cnt > 0 and math.floor(sum / cnt) or 100
	return pool._avgExp
end

function Progression.computeContractExp(player, pool, isWeekly)
	local avgExp = getPoolAvgExp(pool)
	local ratio = isWeekly and 0.30 or 0.25
	local maxFrac = isWeekly and 0.16 or 0.22 -- Weekly tem 4 biomas (4 * 0.16 <= 0.64 de 1 level no total)
	local kills = isWeekly and math.max(35, math.floor(pool.kills * 0.65)) or pool.kills
	if ExpRate and ExpRate.getDynamicQuestExp then
		return ExpRate.getDynamicQuestExp(player, avgExp, kills, ratio, maxFrac)
	end
	local st = Game.getExperienceStage(player:getLevel())
	return math.floor(avgExp * kills * ratio * st), 0, 0, st
end

local function pickDistinctPools(bracket, count, excludeIds)
	local candidates = {}
	local source = Progression.poolsByBracket[bracket] or Progression.poolsByBracket[1]
	for i = 1, #source do
		if not excludeIds or not excludeIds[source[i].id] then
			candidates[#candidates + 1] = source[i]
		end
	end
	if #candidates < count then
		for _, pool in ipairs(Progression.config.pools) do
			if math.abs(pool.bracket - bracket) <= 1 and (not excludeIds or not excludeIds[pool.id]) then
				candidates[#candidates + 1] = pool
			end
		end
	end
	for i = #candidates, 2, -1 do
		local j = math.random(1, i)
		candidates[i], candidates[j] = candidates[j], candidates[i]
	end
	local picked = {}
	for i = 1, math.min(count, #candidates) do
		picked[#picked + 1] = candidates[i]
	end
	return picked
end

function Progression.ensureDailyGenerated(player)
	local s = Progression.config.storages
	local today = Progression.getTodayIndex()
	local savedDay = player:getStorageValue(s.dailyDay)
	if savedDay == today then
		return
	end

	local bracket = Progression.getBracketForLevel(player:getLevel())
	local picked = pickDistinctPools(bracket, Progression.config.dailySlots, nil)

	player:setStorageValue(s.dailyDay, today)
	player:setStorageValue(s.dailyRerolls, 0)
	player:setStorageValue(s.dailyClaimedCount, 0)
	for i = 1, Progression.config.dailySlots do
		local base = s.slotBase + (i - 1) * 3
		local pool = picked[i]
		player:setStorageValue(base, pool and pool.id or 1)
		player:setStorageValue(base + 1, 0)
		player:setStorageValue(base + 2, 0)
	end
end

function Progression.ensureWeeklyGenerated(player)
	local s = Progression.config.storages
	local week = Progression.getWeekIndex()
	local savedWeek = player:getStorageValue(s.weeklyIndex)
	if savedWeek == week then
		return
	end

	local bracket = Progression.getBracketForLevel(player:getLevel())
	local picked = pickDistinctPools(bracket, Progression.config.weeklyBiomeCount, nil)

	player:setStorageValue(s.weeklyIndex, week)
	player:setStorageValue(s.weeklyClaimed, 0)
	for i = 1, Progression.config.weeklyBiomeCount do
		local pool = picked[i]
		player:setStorageValue(s.weeklySlotsBase + (i - 1), pool and pool.id or 1)
		player:setStorageValue(s.weeklyKillsBase + (i - 1), 0)
	end
end

function Progression.getDailySlots(player)
	Progression.ensureDailyGenerated(player)
	local s = Progression.config.storages
	local slots = {}
	for i = 1, Progression.config.dailySlots do
		local base = s.slotBase + (i - 1) * 3
		local poolId = player:getStorageValue(base)
		local kills = math.max(0, player:getStorageValue(base + 1))
		local done = player:getStorageValue(base + 2) == 1
		local pool = Progression.poolsById[poolId]
		if pool then
			local expVal = select(1, Progression.computeContractExp(player, pool, false))
			slots[#slots + 1] = {
				slot = i,
				pool = pool,
				kills = kills,
				required = pool.kills,
				done = done,
				ready = (not done) and (kills >= pool.kills),
				exp = expVal,
				gold = pool.baseGold,
				staminaBonus = 15
			}
		end
	end
	return slots
end

function Progression.getWeeklyState(player)
	Progression.ensureWeeklyGenerated(player)
	local s = Progression.config.storages
	local biomes = {}
	local totalExp = 0
	local totalGold = 0
	local allReady = true

	for i = 1, Progression.config.weeklyBiomeCount do
		local poolId = player:getStorageValue(s.weeklySlotsBase + (i - 1))
		local kills = math.max(0, player:getStorageValue(s.weeklyKillsBase + (i - 1)))
		local pool = Progression.poolsById[poolId]
		if pool then
			local req = math.max(35, math.floor(pool.kills * 0.65))
			local expVal = select(1, Progression.computeContractExp(player, pool, true))
			totalExp = totalExp + expVal
			totalGold = totalGold + math.floor(pool.baseGold * 0.75)
			if kills < req then
				allReady = false
			end
			biomes[#biomes + 1] = {
				slot = i,
				pool = pool,
				kills = math.min(kills, req),
				required = req,
				completed = kills >= req
			}
		end
	end

	local nextLvlXp = ExpRate and ExpRate.getExpToNextLevel(player:getLevel()) or 1000000
	totalExp = math.min(totalExp, math.floor(nextLvlXp * 0.65))
	local claimed = player:getStorageValue(s.weeklyClaimed) == 1

	return {
		weekIndex = Progression.getWeekIndex(),
		claimed = claimed,
		ready = (not claimed) and allReady,
		exp = totalExp,
		gold = totalGold,
		staminaBonus = 45,
		biomes = biomes
	}
end

function Progression.rerollSlot(player, slotIdx)
	slotIdx = tonumber(slotIdx) or 0
	if slotIdx < 1 or slotIdx > Progression.config.dailySlots then
		return false, "Slot de contrato inválido."
	end
	Progression.ensureDailyGenerated(player)
	local s = Progression.config.storages
	local usedRerolls = math.max(0, player:getStorageValue(s.dailyRerolls))
	if usedRerolls >= Progression.config.maxDailyRerolls then
		return false, "Você já utilizou seu reroll gratuito de hoje (máx. 1/dia)."
	end

	local base = s.slotBase + (slotIdx - 1) * 3
	if player:getStorageValue(base + 2) == 1 then
		return false, "Não é possível trocar um contrato já resgatado."
	end

	local exclude = {}
	for i = 1, Progression.config.dailySlots do
		local pid = player:getStorageValue(s.slotBase + (i - 1) * 3)
		if pid > 0 then
			exclude[pid] = true
		end
	end

	local bracket = Progression.getBracketForLevel(player:getLevel())
	local picked = pickDistinctPools(bracket, 1, exclude)
	if #picked == 0 then
		return false, "Não há outro contrato disponível para esta faixa agora."
	end

	player:setStorageValue(base, picked[1].id)
	player:setStorageValue(base + 1, 0)
	player:setStorageValue(s.dailyRerolls, usedRerolls + 1)
	player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Contratos] Slot #%d trocado para '%s' (%dx).", slotIdx, picked[1].name, picked[1].kills))
	return true, string.format("Slot #%d atualizado para '%s'!", slotIdx, picked[1].name)
end

function Progression.claimDailySlot(player, slotIdx)
	slotIdx = tonumber(slotIdx) or 0
	if slotIdx < 1 or slotIdx > Progression.config.dailySlots then
		return false, "Slot de contrato inválido."
	end
	local slots = Progression.getDailySlots(player)
	local entry = slots[slotIdx]
	if not entry then
		return false, "Contrato inválido."
	end
	if entry.done then
		return false, "Este contrato já foi resgatado hoje."
	end
	if entry.kills < entry.required then
		return false, string.format("Faltam %d abates para concluir '%s'.", entry.required - entry.kills, entry.pool.name)
	end

	local s = Progression.config.storages
	local claimedToday = math.max(0, player:getStorageValue(s.dailyClaimedCount))
	if claimedToday >= Progression.config.dailySlots then
		return false, "Limite diário de contratos atingido por hoje."
	end

	local base = s.slotBase + (slotIdx - 1) * 3
	player:setStorageValue(base + 2, 1)
	player:setStorageValue(s.dailyClaimedCount, claimedToday + 1)
	player:setStorageValue(s.totalDailyDone, math.max(0, player:getStorageValue(s.totalDailyDone)) + 1)

	if entry.exp > 0 then
		player:addExperience(entry.exp, true)
	end
	player:setBankBalance(player:getBankBalance() + entry.gold)
	local newStamina = math.min(Progression.config.maxStaminaMinutes, player:getStamina() + entry.staminaBonus)
	player:setStamina(newStamina)
	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)

	local msg = string.format(
		"[Contrato Diário] '%s' concluído! +%d XP, +%d gp (banco) e +%d min Stamina.",
		entry.pool.name, entry.exp, entry.gold, entry.staminaBonus
	)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, msg)
	return true, string.format("'%s' resgatado! +%d XP, +%d gp, +%d min Stamina.", entry.pool.name, entry.exp, entry.gold, entry.staminaBonus)
end

local function canClaimAccountWeeklyToken(accountId, weekKey)
	Progression.ensureSchema()
	local res = db.storeQuery(string.format(
		"SELECT `claims` FROM `player_progression_claims` WHERE `account_id` = %d AND `period_key` = %s AND `reward_type` = 'weekly_token' LIMIT 1;",
		accountId, db.escapeString(weekKey)
	))
	if res == false then
		return true
	end
	local claims = result.getDataInt(res, "claims")
	result.free(res)
	return claims < 1
end

local function markAccountWeeklyToken(accountId, weekKey)
	db.query(string.format([[
		INSERT INTO `player_progression_claims` (`account_id`, `period_key`, `reward_type`, `claims`)
		VALUES (%d, %s, 'weekly_token', 1)
		ON DUPLICATE KEY UPDATE `claims` = `claims` + 1;
	]], accountId, db.escapeString(weekKey)))
end

function Progression.claimWeekly(player)
	local state = Progression.getWeeklyState(player)
	if state.claimed then
		return false, "Você já resgatou a Expedição Semanal desta semana."
	end
	if not state.ready then
		return false, "Conclua todos os 4 biomas da Expedição Semanal antes de resgatar."
	end

	local s = Progression.config.storages
	player:setStorageValue(s.weeklyClaimed, 1)
	player:setStorageValue(s.totalWeeklyDone, math.max(0, player:getStorageValue(s.totalWeeklyDone)) + 1)

	if state.exp > 0 then
		player:addExperience(state.exp, true)
	end
	player:setBankBalance(player:getBankBalance() + state.gold)
	player:setStamina(math.min(Progression.config.maxStaminaMinutes, player:getStamina() + state.staminaBonus))

	local weekKey = "W" .. tostring(state.weekIndex)
	local gaveToken = false
	if canClaimAccountWeeklyToken(player:getAccountId(), weekKey) then
		markAccountWeeklyToken(player:getAccountId(), weekKey)
		player:addItem(Progression.config.weeklyTokenId, 1)
		gaveToken = true
	end

	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_BLUE)
	local tokenText = gaveToken and " + 1x Golden Raid Token" or " (Token semanal já resgatado nesta conta)"
	local msg = string.format(
		"[Expedição Semanal] Concluída! +%d XP, +%d gp (banco), +%d min Stamina%s.",
		state.exp, state.gold, state.staminaBonus, tokenText
	)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, msg)
	return true, msg
end

function Progression.handleKill(player, target)
	if not TaskSystem or not TaskSystem.canCreditKill(player, target) then
		return
	end
	local pid = player:getId()
	local tid = target:getId()
	if Progression.lastKillMonsterId[pid] == tid then
		return
	end

	local cname = target:getName():lower()
	local matchedPools = Progression.creatureIndex[cname]
	if not matchedPools then
		return
	end

	local lookup = {}
	for i = 1, #matchedPools do
		lookup[matchedPools[i].id] = true
	end

	Progression.ensureDailyGenerated(player)
	Progression.ensureWeeklyGenerated(player)

	local s = Progression.config.storages
	local credited = false

	for i = 1, Progression.config.dailySlots do
		local base = s.slotBase + (i - 1) * 3
		local poolId = player:getStorageValue(base)
		local done = player:getStorageValue(base + 2) == 1
		local pool = Progression.poolsById[poolId]
		if not done and pool and lookup[poolId] then
			local kills = math.max(0, player:getStorageValue(base + 1))
			if kills < pool.kills then
				kills = kills + 1
				player:setStorageValue(base + 1, kills)
				credited = true
				player:sendTextMessage(MESSAGE_STATUS_SMALL, string.format("[Contrato #%d] %s: %d/%d", i, pool.name, kills, pool.kills))
				if kills >= pool.kills then
					player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
					player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Contrato Diário] '%s' pronto para resgate em !contratos!", pool.name))
				end
			end
		end
	end

	if player:getStorageValue(s.weeklyClaimed) ~= 1 then
		for i = 1, Progression.config.weeklyBiomeCount do
			local poolId = player:getStorageValue(s.weeklySlotsBase + (i - 1))
			local pool = Progression.poolsById[poolId]
			if pool and lookup[poolId] then
				local req = math.max(35, math.floor(pool.kills * 0.65))
				local kills = math.max(0, player:getStorageValue(s.weeklyKillsBase + (i - 1)))
				if kills < req then
					kills = kills + 1
					player:setStorageValue(s.weeklyKillsBase + (i - 1), kills)
					credited = true
					if kills == req then
						player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Expedição Semanal] Bioma '%s' completo (%d/%d)! Confira em !contratos.", pool.name, kills, req))
					end
				end
			end
		end
	end

	if credited then
		Progression.lastKillMonsterId[pid] = tid
	end
end

function Progression.buildClientPayload(player, feedbackMsg, okFlag)
	local slots = Progression.getDailySlots(player)
	local weekly = Progression.getWeeklyState(player)
	local s = Progression.config.storages
	local nextLvlXp = ExpRate and ExpRate.getExpToNextLevel(player:getLevel()) or 1000000
	local stageMult = ExpRate and ExpRate.getStageMultiplier(player) or Game.getExperienceStage(player:getLevel())

	local dailyPayload = {}
	for i = 1, #slots do
		local sl = slots[i]
		dailyPayload[#dailyPayload + 1] = {
			slot = sl.slot,
			name = sl.pool.name,
			creatures = table.concat(sl.pool.creatures, ", "),
			kills = math.min(sl.kills, sl.required),
			required = sl.required,
			done = sl.done,
			ready = sl.ready,
			exp = sl.exp,
			pctLevel = math.min(100, math.floor((sl.exp * 1000) / math.max(1, nextLvlXp)) / 10),
			gold = sl.gold,
			staminaBonus = sl.staminaBonus
		}
	end

	local biomesPayload = {}
	for i = 1, #weekly.biomes do
		local b = weekly.biomes[i]
		biomesPayload[#biomesPayload + 1] = {
			slot = b.slot,
			name = b.pool.name,
			creatures = table.concat(b.pool.creatures, ", "),
			kills = b.kills,
			required = b.required,
			completed = b.completed
		}
	end

	return {
		action = "state",
		ok = okFlag ~= false,
		feedback = feedbackMsg or "",
		playerLevel = player:getLevel(),
		stageMult = stageMult,
		rerollsUsed = math.max(0, player:getStorageValue(s.dailyRerolls)),
		maxRerolls = Progression.config.maxDailyRerolls,
		totalDailyDone = math.max(0, player:getStorageValue(s.totalDailyDone)),
		totalWeeklyDone = math.max(0, player:getStorageValue(s.totalWeeklyDone)),
		daily = dailyPayload,
		weekly = {
			claimed = weekly.claimed,
			ready = weekly.ready,
			exp = weekly.exp,
			pctLevel = math.min(100, math.floor((weekly.exp * 1000) / math.max(1, nextLvlXp)) / 10),
			gold = weekly.gold,
			staminaBonus = weekly.staminaBonus,
			biomes = biomesPayload
		}
	}
end

function Progression.sendClientState(player, feedbackMsg, okFlag)
	if not OpcodeJson or not player then
		return false
	end
	return OpcodeJson.send(player, Progression.config.opcode, Progression.buildClientPayload(player, feedbackMsg, okFlag))
end

function Progression.openUI(player)
	if not player then
		return false
	end
	if Progression.clientUsers[player:getId()] and OpcodeJson then
		local payload = Progression.buildClientPayload(player, "", true)
		payload.action = "open"
		return OpcodeJson.send(player, Progression.config.opcode, payload)
	end
	return Progression.openModal(player)
end

function Progression.openModal(player)
	local slots = Progression.getDailySlots(player)
	local weekly = Progression.getWeeklyState(player)
	local header = "Contratos Diários & Expedição Semanal (use !contratos claim ou !contratos reroll <1-3>):"
	local win = ModalWindow(Progression.config.modalId, "Contratos & Expedições", header)
	for i = 1, #slots do
		local sl = slots[i]
		local tag = sl.done and "[OK]" or (sl.ready and "[PRONTA]" or "[ATIVA]")
		win:addChoice(i, string.format("%s #%d %s (%d/%d) - %d XP", tag, i, sl.pool.name, sl.kills, sl.required, sl.exp))
	end
	win:addChoice(4, string.format("[Semanal] %s - %d XP", weekly.claimed and "Resgatada" or (weekly.ready and "PRONTA!" or "Em andamento"), weekly.exp))
	win:addButton(1, "Resgatar")
	win:addButton(2, "Reroll")
	win:addButton(3, "Fechar")
	win:setDefaultEnterButton(1)
	win:setDefaultEscapeButton(3)
	win:sendToPlayer(player)
	return true
end

function Progression.handleModal(player, modalWindowId, buttonId, choiceId)
	if modalWindowId ~= Progression.config.modalId then
		return false
	end
	if buttonId == 1 then
		local ok, msg
		if choiceId == 4 then
			ok, msg = Progression.claimWeekly(player)
		else
			ok, msg = Progression.claimDailySlot(player, choiceId)
		end
		if not ok and msg then player:sendCancelMessage(msg) end
	elseif buttonId == 2 and choiceId >= 1 and choiceId <= 3 then
		local ok, msg = Progression.rerollSlot(player, choiceId)
		if not ok and msg then player:sendCancelMessage(msg) end
	end
	return true
end

function Progression.handleExtendedOpcode(player, opcode, buffer)
	if opcode ~= Progression.config.opcode then
		return false
	end
	Progression.clientUsers[player:getId()] = true
	local req = OpcodeJson and OpcodeJson.decodeFlat(buffer) or {}
	local action = tostring(req.action or "")

	if action == "hello" then
		return true
	end

	if SystemToggles and not SystemToggles.isEnabled("progression_contracts") then
		Progression.sendClientState(player, "Os Contratos Dinâmicos estão desativados pela administração.", false)
		return true
	end

	if action == "open" or action == "refresh" then
		Progression.sendClientState(player, "", true)
		return true
	elseif action == "claimDaily" then
		local ok, msg = Progression.claimDailySlot(player, req.slot)
		Progression.sendClientState(player, msg, ok)
		return true
	elseif action == "reroll" then
		local ok, msg = Progression.rerollSlot(player, req.slot)
		Progression.sendClientState(player, msg, ok)
		return true
	elseif action == "claimWeekly" then
		local ok, msg = Progression.claimWeekly(player)
		Progression.sendClientState(player, msg, ok)
		return true
	end

	return true
end

function Progression.onLogout(player)
	if player then
		local pid = player:getId()
		Progression.clientUsers[pid] = nil
		Progression.lastKillMonsterId[pid] = nil
	end
	return true
end
