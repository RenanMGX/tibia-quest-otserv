PerfDiag = PerfDiag or {
	OPCODE = 64,
	LOG_PATH = "data/logs/perf_diag.log",
	ROTATE_PATH = "data/logs/perf_diag.old.log",
	MAX_LOG_BYTES = 2 * 1024 * 1024,
	HEARTBEAT_MS = 1000,
	counts = {},
	ms = {},
	driftMax = 0,
	driftSum = 0,
	driftSamples = 0,
	heartbeatRunning = false,
	lastBeatMs = 0,
	clientPushAt = {},
	talkCooldownAt = {},
	recentLines = {}
}

local ORDERED_COUNTERS = {
	"tgtCbt",
	"drainHp",
	"spDrain",
	"spSyncHit",
	"spSyncReb",
	"spHud",
	"spTick",
	"twHit",
	"twShieldChg",
	"twShieldTick"
}

local function sanitizeField(text, maxLen)
	local s = tostring(text or ""):gsub("[\r\n%z]", " "):gsub("%s+", " ")
	s = s:gsub("^%s+", ""):gsub("%s+$", "")
	if maxLen and #s > maxLen then
		s = s:sub(1, maxLen)
	end
	return s
end

local function pushRecent(line)
	local rec = PerfDiag.recentLines
	rec[#rec + 1] = line
	while #rec > 30 do
		table.remove(rec, 1)
	end
end

function PerfDiag.inc(key, elapsedMs)
	PerfDiag.counts[key] = (PerfDiag.counts[key] or 0) + 1
	if elapsedMs and elapsedMs > 0 then
		PerfDiag.ms[key] = (PerfDiag.ms[key] or 0) + elapsedMs
	end
end

function PerfDiag.addElapsed(key, t0Ms)
	if not t0Ms or t0Ms <= 0 then
		return
	end
	local dt = (os.mtime() or t0Ms) - t0Ms
	if dt < 0 then
		dt = 0
	end
	PerfDiag.counts[key] = (PerfDiag.counts[key] or 0) + 1
	if dt > 0 then
		PerfDiag.ms[key] = (PerfDiag.ms[key] or 0) + dt
	end
end

function PerfDiag.appendLine(line)
	pushRecent(line)
	local fCheck = io.open(PerfDiag.LOG_PATH, "r")
	if fCheck then
		local sz = fCheck:seek("end") or 0
		fCheck:close()
		if sz >= PerfDiag.MAX_LOG_BYTES then
			os.remove(PerfDiag.ROTATE_PATH)
			os.rename(PerfDiag.LOG_PATH, PerfDiag.ROTATE_PATH)
		end
	end
	local f = io.open(PerfDiag.LOG_PATH, "a")
	if not f then
		return false
	end
	f:write(line .. "\n")
	f:close()
	return true
end

local function heartbeatTick()
	PerfDiag.heartbeatRunning = false
	if Game.getPlayerCount() <= 0 then
		PerfDiag.lastBeatMs = 0
		return
	end
	local nowMs = os.mtime()
	if PerfDiag.lastBeatMs > 0 then
		local drift = nowMs - PerfDiag.lastBeatMs - PerfDiag.HEARTBEAT_MS
		if drift < 0 then
			drift = 0
		end
		if drift > PerfDiag.driftMax then
			PerfDiag.driftMax = drift
		end
		PerfDiag.driftSum = PerfDiag.driftSum + drift
		PerfDiag.driftSamples = PerfDiag.driftSamples + 1
	end
	PerfDiag.lastBeatMs = nowMs
	PerfDiag.heartbeatRunning = true
	addEvent(heartbeatTick, PerfDiag.HEARTBEAT_MS)
end

function PerfDiag.ensureHeartbeat()
	if PerfDiag.heartbeatRunning or Game.getPlayerCount() <= 0 then
		return
	end
	PerfDiag.lastBeatMs = os.mtime()
	PerfDiag.heartbeatRunning = true
	addEvent(heartbeatTick, PerfDiag.HEARTBEAT_MS)
end

function PerfDiag.onStartup()
	PerfDiag.counts = {}
	PerfDiag.ms = {}
	PerfDiag.driftMax = 0
	PerfDiag.driftSum = 0
	PerfDiag.driftSamples = 0
	PerfDiag.appendLine(string.format(
		"[%s] [SERVER] event=startup luaMB=%.1f hasCppPerf=%s",
		os.date("%Y-%m-%d %H:%M:%S"),
		collectgarbage("count") / 1024,
		tostring(type(Game.getPerfStats) == "function")
	))
end

function PerfDiag.flushServerSnapshot(reason, force)
	local pCount = Game.getPlayerCount()
	if pCount <= 0 and not force then
		return nil
	end
	PerfDiag.ensureHeartbeat()

	local driftAvg = PerfDiag.driftSamples > 0 and (PerfDiag.driftSum / PerfDiag.driftSamples) or 0
	local parts = {
		string.format("[%s] [SERVER]", os.date("%Y-%m-%d %H:%M:%S")),
		string.format("players=%d", pCount),
		string.format("monsters=%d", Game.getMonsterCount()),
		string.format("npcs=%d", Game.getNpcCount()),
		string.format("luaMB=%.1f", collectgarbage("count") / 1024),
		string.format("driftMax=%dms", PerfDiag.driftMax),
		string.format("driftAvg=%.1fms", driftAvg)
	}

	if Game.getPerfStats then
		local st = Game.getPerfStats(true)
		if st then
			parts[#parts + 1] = string.format(
				"cppQ=%d/%d tasks=%d exp=%d cppCpu=%.1fms cppMax=%.2fms",
				st.queueCur or 0,
				st.queueMax or 0,
				st.tasks or 0,
				st.expired or 0,
				st.totalMs or 0,
				st.maxTaskMs or 0
			)
		end
	end

	for _, key in ipairs(ORDERED_COUNTERS) do
		local c = PerfDiag.counts[key] or 0
		if c > 0 then
			local m = PerfDiag.ms[key] or 0
			if m > 0 then
				parts[#parts + 1] = string.format("%s=%d(%dms)", key, c, m)
			else
				parts[#parts + 1] = string.format("%s=%d", key, c)
			end
		end
	end

	if reason and reason ~= "" then
		parts[#parts + 1] = "why=" .. sanitizeField(reason, 48)
	end

	PerfDiag.counts = {}
	PerfDiag.ms = {}
	PerfDiag.driftMax = 0
	PerfDiag.driftSum = 0
	PerfDiag.driftSamples = 0

	local line = table.concat(parts, " ")
	PerfDiag.appendLine(line)
	return line
end

function PerfDiag.onGlobalTick()
	if Game.getPlayerCount() <= 0 then
		PerfDiag.counts = {}
		PerfDiag.ms = {}
		PerfDiag.driftMax = 0
		PerfDiag.driftSum = 0
		PerfDiag.driftSamples = 0
		return true
	end
	PerfDiag.flushServerSnapshot("auto", false)
	return true
end

function PerfDiag.handleExtendedOpcode(player, opcode, buffer)
	if not player or opcode ~= PerfDiag.OPCODE or type(buffer) ~= "string" then
		return true
	end
	local pid = player:getId()
	local nowMs = os.mtime()
	local clean = sanitizeField(buffer, 900)
	if clean == "" then
		return true
	end
	local isManual = clean:find("why=manual", 1, true) ~= nil
	local isSpike = clean:find("why=spike", 1, true) ~= nil
	local minInterval = isManual and 1500 or (isSpike and 4000 or 10000)
	local lastAt = PerfDiag.clientPushAt[pid] or 0
	if (nowMs - lastAt) < minInterval then
		return true
	end
	PerfDiag.clientPushAt[pid] = nowMs

	local line = string.format(
		"[%s] [CLIENT] player=%s pid=%d %s",
		os.date("%Y-%m-%d %H:%M:%S"),
		sanitizeField(player:getName(), 36),
		pid,
		clean
	)
	PerfDiag.appendLine(line)
	return true
end

function PerfDiag.onPlayerTalk(player)
	if not player then
		return false
	end
	local pid = player:getId()
	local nowMs = os.mtime()
	local lastAt = PerfDiag.talkCooldownAt[pid] or 0
	if (nowMs - lastAt) < 3000 then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Aguarde alguns segundos antes de gerar outro snapshot de diagnóstico.")
		return false
	end
	PerfDiag.talkCooldownAt[pid] = nowMs

	local line = PerfDiag.flushServerSnapshot("manual:" .. player:getName(), true)
	if player.sendExtendedOpcode then
		player:sendExtendedOpcode(PerfDiag.OPCODE, "flush")
	end
	player:sendTextMessage(
		MESSAGE_STATUS_CONSOLE_BLUE,
		"[PerfDiag] Snapshot gravado em server/data/logs/perf_diag.log (o cliente também enviou os dados atuais e copiou o resumo para a área de transferência, se disponível)."
	)
	if line then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, line)
	end
	return false
end

function PerfDiag.onLogout(player)
	if not player then
		return
	end
	local pid = player:getId()
	PerfDiag.clientPushAt[pid] = nil
	PerfDiag.talkCooldownAt[pid] = nil
end
