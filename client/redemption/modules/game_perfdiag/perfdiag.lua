local OPCODE_PERF_DIAG = 64
local BEAT_INTERVAL_MS = 1000
local SAMPLE_INTERVAL_MS = 10000
local AUTO_UPLOAD_MS = 30000
local SPIKE_UPLOAD_MS = 10000
local MAX_HISTORY = 60
local MAX_WIDGET_SCAN = 25000

local beatEvent = nil
local sampleEvent = nil
local loginFlushEvent = nil
local isOnline = false
local lastBeatMs = 0
local lastUploadMs = 0

local driftMax = 0
local driftSum = 0
local driftSamples = 0
local pingMax = 0
local fpsMin = 9999
local invChgCount = 0
local contUpdCount = 0
local txtMsgCount = 0

local history = {}

local function sanitizeText(s, maxLen)
  s = tostring(s or ''):gsub('[\r\n%z]', ' '):gsub('%s+', ' ')
  s = s:gsub('^%s+', ''):gsub('%s+$', '')
  if maxLen and #s > maxLen then
    s = s:sub(1, maxLen)
  end
  return s
end

local function countWidgetsBounded(root)
  if not root or (root.isDestroyed and root:isDestroyed()) then
    return 0, false
  end
  local count = 0
  local stack = { root }
  while #stack > 0 do
    local w = stack[#stack]
    stack[#stack] = nil
    count = count + 1
    if count >= MAX_WIDGET_SCAN then
      return count, true
    end
    if w.getChildren then
      local children = w:getChildren()
      if children then
        for i = 1, #children do
          stack[#stack + 1] = children[i]
        end
      end
    end
  end
  return count, false
end

local function countVisibleMapStats()
  local lp = g_game and g_game.getLocalPlayer and g_game.getLocalPlayer() or nil
  if not lp or not lp.getPosition then
    return 0, 0
  end
  local pos = lp:getPosition()
  if not pos then
    return 0, 0
  end
  local specCount = 0
  if g_map and g_map.getSpectators then
    local specs = g_map.getSpectators(pos, false)
    specCount = specs and #specs or 0
  end
  local thingCount = 0
  if g_map and g_map.getTile then
    for dx = -7, 7 do
      for dy = -5, 5 do
        local tile = g_map.getTile({ x = pos.x + dx, y = pos.y + dy, z = pos.z })
        if tile and tile.getThingCount then
          thingCount = thingCount + (tile:getThingCount() or 0)
        end
      end
    end
  end
  return specCount, thingCount
end

local function readBotPerfSummary()
  if not modules or not modules.game_bot or not modules.game_bot.getPerfStats then
    return 'bot=na'
  end
  local ok, st = pcall(modules.game_bot.getPerfStats)
  if not ok or type(st) ~= 'table' then
    return 'bot=err'
  end
  if not st.active then
    return 'bot=off'
  end
  local cfgName = sanitizeText(st.config ~= '' and st.config or '?', 28):gsub(' ', '_')
  local cbCount = 0
  local sharedG = rawget(_G, 'G')
  local lpName = g_game.getCharacterName and g_game.getCharacterName() or ''
  local store = sharedG and sharedG._closedBagsStore
  if type(store) == 'table' and lpName ~= '' and type(store[lpName]) == 'table' and type(store[lpName].containers) == 'table' then
    for _ in pairs(store[lpName].containers) do
      cbCount = cbCount + 1
    end
  end
  return string.format('bot=on(%s) cb=%s:%d', cfgName, st.closedBags and 'on' or 'off', cbCount)
end

local function readTerminalCacheCount()
  if modules and modules.client_terminal and modules.client_terminal.getPerfStats then
    local ok, st = pcall(modules.client_terminal.getPerfStats)
    if ok and type(st) == 'table' then
      return st.cached or 0
    end
  end
  return -1
end

local function saveLocalLogs(text)
  if g_resources and g_resources.writeFileContents then
    pcall(g_resources.writeFileContents, '/perf_diag.log', text)
  end
  local osName = g_app and g_app.getOs and g_app.getOs() or ''
  if osName ~= 'wasm' and io and io.open and g_resources and g_resources.getWorkDir then
    local ok, f = pcall(io.open, g_resources.getWorkDir() .. 'perf_diag.log', 'w')
    if ok and f then
      f:write(text)
      f:close()
    end
  end
end

local function pushHistory(line)
  history[#history + 1] = line
  while #history > MAX_HISTORY do
    table.remove(history, 1)
  end
  saveLocalLogs(table.concat(history, '\n') .. '\n')
end

local function uploadToServer(payload)
  if not g_game or not g_game.isOnline or not g_game.isOnline() then
    return
  end
  local pg = g_game.getProtocolGame and g_game.getProtocolGame() or nil
  if pg and pg.sendExtendedOpcode then
    pg:sendExtendedOpcode(OPCODE_PERF_DIAG, payload)
  end
end

local function collectAndRecord(why)
  local nowMs = g_clock and g_clock.millis and g_clock.millis() or 0
  local ping = (g_game and g_game.getPing and g_game.getPing()) or -1
  if ping > pingMax then
    pingMax = ping
  end
  local fps = (g_app and g_app.getFps and g_app.getFps()) or 0
  if fps > 0 and fps < fpsMin then
    fpsMin = fps
  end
  local curFpsMin = fpsMin < 9999 and fpsMin or fps
  local curPingMax = pingMax > 0 and pingMax or ping
  local driftAvg = driftSamples > 0 and (driftSum / driftSamples) or 0
  local luaMB = (collectgarbage and collectgarbage('count') or 0) / 1024
  local root = g_ui and g_ui.getRootWidget and g_ui.getRootWidget() or nil
  local uiW, uiCapped = countWidgetsBounded(root)
  local specCount, vpThings = countVisibleMapStats()
  local termCache = readTerminalCacheCount()
  local botStr = readBotPerfSummary()
  local verStr = sanitizeText((_G.APP_VERSION_STR or (g_app and g_app.getVersion and g_app.getVersion()) or '?'), 16)
  local osName = sanitizeText((g_app and g_app.getOs and g_app.getOs()) or (g_platform and g_platform.getOSName and g_platform.getOSName()) or '?', 16)

  local isAnomaly = (ping >= 250) or (curPingMax >= 250) or (driftMax >= 80) or (fps > 0 and fps <= 25)
  local tag = why or (isAnomaly and 'spike' or 'auto')

  local metrics = string.format(
    'ver=%s os=%s ping=%d pingMax=%d fps=%d fpsMin=%d luaMB=%.1f driftMax=%dms driftAvg=%.1fms uiW=%d%s spec=%d vpThings=%d invChg=%d contUpd=%d txtMsg=%d termCache=%d %s why=%s',
    verStr,
    osName,
    ping,
    curPingMax,
    fps,
    curFpsMin,
    luaMB,
    driftMax,
    driftAvg,
    uiW,
    uiCapped and '+' or '',
    specCount,
    vpThings,
    invChgCount,
    contUpdCount,
    txtMsgCount,
    termCache,
    botStr,
    tag
  )

  local tsLine = string.format('[%s] %s', os.date('%Y-%m-%d %H:%M:%S'), metrics)
  pushHistory(tsLine)

  local uploadCooldown = (tag == 'spike') and SPIKE_UPLOAD_MS or AUTO_UPLOAD_MS
  if tag == 'manual' or tag == 'login' or (nowMs - lastUploadMs) >= uploadCooldown then
    lastUploadMs = nowMs
    uploadToServer(metrics)
    if osName == 'wasm' and (tag == 'spike' or tag == 'manual') and g_logger and g_logger.warning then
      g_logger.warning('[PERF] ' .. metrics)
    end
  end

  driftMax = 0
  driftSum = 0
  driftSamples = 0
  pingMax = 0
  fpsMin = 9999
  invChgCount = 0
  contUpdCount = 0
  txtMsgCount = 0

  return tsLine
end

local function scheduleNextBeat()
  if beatEvent then
    removeEvent(beatEvent)
    beatEvent = nil
  end
  if not isOnline then
    return
  end
  lastBeatMs = g_clock and g_clock.millis and g_clock.millis() or 0
  beatEvent = scheduleEvent(function()
    beatEvent = nil
    if not isOnline then
      return
    end
    local nowMs = g_clock and g_clock.millis and g_clock.millis() or 0
    if lastBeatMs > 0 and nowMs >= lastBeatMs then
      local drift = nowMs - lastBeatMs - BEAT_INTERVAL_MS
      if drift < 0 then
        drift = 0
      end
      if drift > driftMax then
        driftMax = drift
      end
      driftSum = driftSum + drift
      driftSamples = driftSamples + 1
    end
    local ping = (g_game and g_game.getPing and g_game.getPing()) or 0
    if ping > pingMax then
      pingMax = ping
    end
    local fps = (g_app and g_app.getFps and g_app.getFps()) or 0
    if fps > 0 and fps < fpsMin then
      fpsMin = fps
    end
    scheduleNextBeat()
  end, BEAT_INTERVAL_MS)
end

local function scheduleNextSample()
  if sampleEvent then
    removeEvent(sampleEvent)
    sampleEvent = nil
  end
  if not isOnline then
    return
  end
  sampleEvent = scheduleEvent(function()
    sampleEvent = nil
    if not isOnline then
      return
    end
    pcall(collectAndRecord, nil)
    scheduleNextSample()
  end, SAMPLE_INTERVAL_MS)
end

local function copyRecentToClipboard(extraLine)
  if not g_window or not g_window.setClipboardText then
    return false
  end
  local startIdx = math.max(1, #history - 14)
  local slice = {}
  for i = startIdx, #history do
    slice[#slice + 1] = history[i]
  end
  if #slice == 0 and extraLine then
    slice[1] = extraLine
  end
  pcall(g_window.setClipboardText, table.concat(slice, '\n'))
  return true
end

local function dumpManualPerf(notifyPlayer)
  local ok, line = pcall(collectAndRecord, 'manual')
  local copied = copyRecentToClipboard(ok and line or nil)
  if g_logger and g_logger.info and ok and line then
    g_logger.info('[PerfDiag] ' .. line)
  end
  if notifyPlayer and modules and modules.game_textmessage and modules.game_textmessage.displayStatusMessage then
    local msg = copied
      and 'PerfDiag salvo em perf_diag.log e copiado para a �rea de transfer�ncia!'
      or 'PerfDiag salvo em perf_diag.log.'
    modules.game_textmessage.displayStatusMessage(msg)
  end
end

local function onExtendedOpcode(protocol, opcode, buffer)
  if opcode ~= OPCODE_PERF_DIAG then
    return
  end
  if tostring(buffer or '') == 'flush' then
    dumpManualPerf(false)
  end
end

local function onInvChange()
  invChgCount = invChgCount + 1
end

local function onContChange()
  contUpdCount = contUpdCount + 1
end

local function onTxtMessage()
  txtMsgCount = txtMsgCount + 1
end

local function onGameStart()
  isOnline = true
  driftMax = 0
  driftSum = 0
  driftSamples = 0
  pingMax = 0
  fpsMin = 9999
  invChgCount = 0
  contUpdCount = 0
  txtMsgCount = 0
  lastUploadMs = 0
  scheduleNextBeat()
  scheduleNextSample()
  if loginFlushEvent then
    removeEvent(loginFlushEvent)
    loginFlushEvent = nil
  end
  loginFlushEvent = scheduleEvent(function()
    loginFlushEvent = nil
    if isOnline then
      pcall(collectAndRecord, 'login')
    end
  end, 2500)
end

local function onGameEnd()
  isOnline = false
  if beatEvent then
    removeEvent(beatEvent)
    beatEvent = nil
  end
  if sampleEvent then
    removeEvent(sampleEvent)
    sampleEvent = nil
  end
  if loginFlushEvent then
    removeEvent(loginFlushEvent)
    loginFlushEvent = nil
  end
end

function dumpNow()
  dumpManualPerf(true)
end

function init()
  if ProtocolGame and ProtocolGame.registerExtendedOpcode then
    pcall(ProtocolGame.unregisterExtendedOpcode, OPCODE_PERF_DIAG)
    ProtocolGame.registerExtendedOpcode(OPCODE_PERF_DIAG, onExtendedOpcode)
  end
  connect(g_game, {
    onGameStart = onGameStart,
    onGameEnd = onGameEnd,
    onTextMessage = onTxtMessage
  })
  connect(LocalPlayer, {
    onInventoryChange = onInvChange
  })
  if Container then
    connect(Container, {
      onUpdateItem = onContChange,
      onAddItem = onContChange,
      onRemoveItem = onContChange
    })
  end
  if g_keyboard and g_keyboard.bindKeyDown then
    g_keyboard.bindKeyDown('Ctrl+Shift+L', dumpNow)
  end
  if g_game and g_game.isOnline and g_game.isOnline() then
    onGameStart()
  end
end

function terminate()
  onGameEnd()
  if g_keyboard and g_keyboard.unbindKeyDown then
    pcall(g_keyboard.unbindKeyDown, 'Ctrl+Shift+L')
  end
  disconnect(g_game, {
    onGameStart = onGameStart,
    onGameEnd = onGameEnd,
    onTextMessage = onTxtMessage
  })
  disconnect(LocalPlayer, {
    onInventoryChange = onInvChange
  })
  if Container then
    disconnect(Container, {
      onUpdateItem = onContChange,
      onAddItem = onContChange,
      onRemoveItem = onContChange
    })
  end
  if ProtocolGame and ProtocolGame.unregisterExtendedOpcode then
    pcall(ProtocolGame.unregisterExtendedOpcode, OPCODE_PERF_DIAG)
  end
end
