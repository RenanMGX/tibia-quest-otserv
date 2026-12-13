local function formatNumber(n)
	n = math.floor(tonumber(n) or 0)
	local neg = n < 0
	if neg then n = -n end
	local str = tostring(n)
	local formatted = str:reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")
	return neg and ("-" .. formatted) or formatted
end

local function formatDuration(seconds)
	seconds = math.max(0, math.floor(tonumber(seconds) or 0))
	local h = math.floor(seconds / 3600)
	local m = math.floor((seconds % 3600) / 60)
	local s = seconds % 60
	return string.format("%02d:%02d:%02d", h, m, s)
end

local function sendStatus(player)
	local session = HuntAnalyser.getSession(player)
	local elapsed = HuntAnalyser.getElapsedSeconds(session)
	local hours = elapsed / 3600
	local xpHour = hours > 0 and math.floor(session.xpGained / hours) or 0
	local profit = session.lootValue - session.supplyCost
	local statusText = session.running and "ATIVO" or "PAUSADO"

	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format(
		"[HuntAnalyser] Status: %s | Tempo: %s | Abates: %s | XP: %s (%s/h) | Loot (NPC): %s gp | Gastos: %s gp | Profit: %s%s gp",
		statusText,
		formatDuration(elapsed),
		formatNumber(session.kills),
		formatNumber(session.xpGained),
		formatNumber(xpHour),
		formatNumber(session.lootValue),
		formatNumber(session.supplyCost),
		profit > 0 and "+" or "",
		formatNumber(profit)
	))
	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE,
		"[HuntAnalyser] Comandos: !hunt start | !hunt pause | !hunt reset | !hunt status (ou use o icone no cliente).")
end

function onSay(player, words, param)
	if not HuntAnalyser then
		player:sendCancelMessage("Sistema HuntAnalyser indisponivel no momento.")
		return false
	end

	local cmd = (param or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")

	if cmd == "" or cmd == "status" or cmd == "info" then
		sendStatus(player)
		return false
	elseif cmd == "start" or cmd == "iniciar" or cmd == "on" or cmd == "resume" or cmd == "retomar" then
		HuntAnalyser.start(player)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[HuntAnalyser] Sessao iniciada/retomada.")
		return false
	elseif cmd == "pause" or cmd == "pausar" or cmd == "stop" or cmd == "off" or cmd == "parar" then
		HuntAnalyser.pause(player)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[HuntAnalyser] Sessao pausada.")
		return false
	elseif cmd == "reset" or cmd == "resetar" or cmd == "clear" or cmd == "limpar" then
		HuntAnalyser.reset(player)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[HuntAnalyser] Contadores e tempo resetados.")
		return false
	else
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE,
			"[HuntAnalyser] Uso: !huntanalyser start | pause | reset | status (atalho: !hunt)")
		return false
	end
end
