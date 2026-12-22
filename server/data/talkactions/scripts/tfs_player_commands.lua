local SEX_COOLDOWN_STORAGE = 79092

local function formatGp(n)
	local val = math.floor(tonumber(n) or 0)
	return tostring(val):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")
end

local SKULL_NAMES = {
	[SKULL_NONE] = "Nenhuma",
	[SKULL_YELLOW] = "Yellow Skull",
	[SKULL_GREEN] = "Green Skull",
	[SKULL_WHITE] = "White Skull",
	[SKULL_RED] = "Red Skull",
	[SKULL_BLACK] = "Black Skull",
	[SKULL_ORANGE] = "Orange Skull"
}

function onSay(player, words, param)
	local cmd = words:lower()

	if cmd == "!bank" or cmd == "!balance" then
		local bank = player:getBankBalance()
		local carried = player:getMoney()
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			string.format("[Banco] Saldo bancário: %s gp | Na mochila: %s gp | Total: %s gp.", formatGp(bank), formatGp(carried), formatGp(bank + carried))
		)
		return false
	end

	if cmd == "!skills" or cmd == "!stats" then
		local voc = player:getVocation()
		local baseMl = player:getBaseMagicLevel()
		local reqMana = voc and voc:getRequiredManaSpent(baseMl + 1) or 0
		local prevMana = baseMl > 0 and (voc and voc:getRequiredManaSpent(baseMl) or 0) or 0
		local mlPct = 0
		if reqMana > prevMana then
			mlPct = math.max(0, math.min(99, math.floor(((player:getManaSpent() - prevMana) * 100) / (reqMana - prevMana))))
		end
		local lines = {
			string.format("=== Status de %s ===", player:getName()),
			string.format("Nível: %d | Vocação: %s", player:getLevel(), voc and voc:getName() or "None"),
			string.format("HP: %d/%d | Mana: %d/%d | Soul: %d/%d", player:getHealth(), player:getMaxHealth(), player:getMana(), player:getMaxMana(), player:getSoul(), player:getMaxSoul()),
			string.format("Cap Livre: %d/%d oz | Velocidade: %d", math.floor(player:getFreeCapacity() / 100), math.floor(player:getCapacity() / 100), player:getSpeed()),
			string.format("Magic Level: %d (%d%%) | Fist: %d (%d%%)", player:getMagicLevel(), mlPct, player:getSkillLevel(SKILL_FIST), player:getSkillPercent(SKILL_FIST)),
			string.format("Club: %d (%d%%) | Sword: %d (%d%%) | Axe: %d (%d%%)",
				player:getSkillLevel(SKILL_CLUB), player:getSkillPercent(SKILL_CLUB),
				player:getSkillLevel(SKILL_SWORD), player:getSkillPercent(SKILL_SWORD),
				player:getSkillLevel(SKILL_AXE), player:getSkillPercent(SKILL_AXE)),
			string.format("Distance: %d (%d%%) | Shielding: %d (%d%%) | Fishing: %d (%d%%)",
				player:getSkillLevel(SKILL_DISTANCE), player:getSkillPercent(SKILL_DISTANCE),
				player:getSkillLevel(SKILL_SHIELD), player:getSkillPercent(SKILL_SHIELD),
				player:getSkillLevel(SKILL_FISHING), player:getSkillPercent(SKILL_FISHING))
		}
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, table.concat(lines, "\n"))
		return false
	end

	if cmd == "!soul" then
		player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("Soul Points: %d/%d.", player:getSoul(), player:getMaxSoul()))
		return false
	end

	if cmd == "!cap" then
		player:sendTextMessage(
			MESSAGE_INFO_DESCR,
			string.format("Capacidade livre: %d oz de %d oz.", math.floor(player:getFreeCapacity() / 100), math.floor(player:getCapacity() / 100))
		)
		return false
	end

	if cmd == "!skull" then
		local skull = player:getSkull()
		local skullTime = player:getSkullTime()
		local fragTime = configManager.getNumber(configKeys.FRAG_TIME)
		local frags = (fragTime > 0 and skullTime > 0) and math.ceil(skullTime / fragTime) or 0
		local redLim = configManager.getNumber(configKeys.KILLS_TO_RED)
		local blackLim = configManager.getNumber(configKeys.KILLS_TO_BLACK)
		local mins = skullTime > 0 and math.ceil(skullTime / 60000) or 0
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			string.format("[Skull] Atual: %s | Tempo restante: %d min | Frags ativas: %d (Red: %d / Black: %d).",
				SKULL_NAMES[skull] or "Nenhuma", mins, frags, redLim, blackLim)
		)
		return false
	end

	if cmd == "!towns" or cmd == "!cidades" then
		local home = player:getTown()
		local homeId = home and home:getId() or 0
		local towns = Game.getTowns()
		table.sort(towns, function(a, b) return a:getId() < b:getId() end)
		local names = {}
		for _, town in ipairs(towns) do
			local mark = (town:getId() == homeId) and " (Sua cidade)" or ""
			names[#names + 1] = string.format("%d - %s%s", town:getId(), town:getName(), mark)
		end
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Cidades do Mundo]\n" .. table.concat(names, "\n"))
		return false
	end

	if cmd == "!boost" or cmd == "!xpboost" then
		local lines = {"[Resumo de Bônus de XP]"}
		if ExpRate then
			local d = ExpRate.getDetails(player)
			lines[#lines + 1] = string.format("Stage Base: %s | Stamina: %s | Total Atual: %s",
				ExpRate.formatMultiplier(d.stageMultiplier),
				ExpRate.formatMultiplier(d.staminaMultiplier),
				ExpRate.formatMultiplier(d.totalMultiplier))
		else
			lines[#lines + 1] = string.format("Stage Atual: %dx", Game.getExperienceStage(player:getLevel()))
		end
		local storePct = player:getStoreXpBoost()
		local storeSec = player:getExpBoostStamina()
		if storePct > 0 and storeSec > 0 then
			lines[#lines + 1] = string.format("- Store XP Boost: +%d%% (%d min restantes)", storePct, math.ceil(storeSec / 60))
		end
		if DailyReward then
			local xpRem, xpPct = DailyReward.getXpBoostRemaining(player)
			if xpRem > 0 then
				lines[#lines + 1] = string.format("- Daily Reward XP: +%d%% (%s restantes)", xpPct, DailyReward.formatDuration(xpRem))
			end
		end
		local expCardRem = math.max(player:getStorageValue(61398) - os.time(), 0)
		if expCardRem > 0 then
			lines[#lines + 1] = string.format("- Experience Card ativo (%d min restantes)", math.ceil(expCardRem / 60))
		end
		if WorldEvents and WorldEvents.isHappyHourActive() then
			lines[#lines + 1] = string.format("- Happy Hour: +%d%% XP", WorldEvents.happyHourBonusPercent)
		end
		if SeasonalEvents then
			local activeKey = SeasonalEvents.getActiveEventKey()
			local ev = activeKey and SeasonalEvents.events[activeKey]
			if ev and ev.xpBonusPercent and ev.xpBonusPercent > 0 then
				lines[#lines + 1] = string.format("- Evento %s: +%d%% XP", ev.name, ev.xpBonusPercent)
			end
		end
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, table.concat(lines, "\n"))
		return false
	end

	if cmd == "!sex" or cmd == "!changesex" then
		local now = os.time()
		local cd = player:getStorageValue(SEX_COOLDOWN_STORAGE) - now
		if cd > 0 then
			player:sendCancelMessage(string.format("Aguarde %d segundo(s) para trocar de sexo novamente.", cd))
			return false
		end

		local freePrem = configManager.getBoolean(configKeys.FREE_PREMIUM)
		local costMsg = ""
		if player:getGroup():getAccess() then
			costMsg = "gratuitamente (Staff)"
		elseif freePrem then
			local gpCost = 10000
			if not player:removeMoneyNpc(gpCost) then
				player:sendCancelMessage("Trocar de sexo custa 10.000 gp (mochila ou banco).")
				player:getPosition():sendMagicEffect(CONST_ME_POFF)
				return false
			end
			costMsg = "por 10.000 gp"
		else
			local premCost = 3
			if player:getPremiumDays() < premCost then
				player:sendCancelMessage("Você precisa de pelo menos 3 dias de Premium Account para trocar de sexo.")
				player:getPosition():sendMagicEffect(CONST_ME_POFF)
				return false
			end
			player:removePremiumDays(premCost)
			costMsg = "por 3 dias de Premium"
		end

		local nextSex = player:getSex() == PLAYERSEX_FEMALE and PLAYERSEX_MALE or PLAYERSEX_FEMALE
		player:setSex(nextSex)
		player:setStorageValue(SEX_COOLDOWN_STORAGE, now + 10)
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Sexo alterado para %s (%s).", nextSex == PLAYERSEX_MALE and "Masculino" or "Feminino", costMsg))
		return false
	end

	return false
end