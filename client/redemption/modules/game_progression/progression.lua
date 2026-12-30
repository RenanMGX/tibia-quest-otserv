local OPCODE_PROG = 59

local progWindow = nil
local topMenuButton = nil
local currentState = nil
local currentTab = 'daily'
local chunkBuffers = {}
local isSubmitting = false
local submitGuard = nil

local function utf8ToLatin1(str)
  if type(str) ~= 'string' or #str == 0 then
    return ''
  end
  local out = {}
  local i = 1
  local n = #str
  while i <= n do
    local b1 = str:byte(i)
    if (b1 == 0xC2 or b1 == 0xC3) and i < n then
      local b2 = str:byte(i + 1)
      if b2 >= 0x80 and b2 <= 0xBF then
        local cp = (b1 - 0xC0) * 64 + (b2 - 0x80)
        if cp <= 255 then
          out[#out + 1] = string.char(cp)
          i = i + 2
        else
          out[#out + 1] = string.char(b1)
          i = i + 1
        end
      else
        out[#out + 1] = string.char(b1)
        i = i + 1
      end
    else
      out[#out + 1] = string.char(b1)
      i = i + 1
    end
  end
  return table.concat(out)
end

local function decodeLatin1(val)
  local t = type(val)
  if t == 'string' then
    return utf8ToLatin1(val)
  elseif t == 'table' then
    for k, v in pairs(val) do
      val[k] = decodeLatin1(v)
    end
  end
  return val
end

local function formatNum(n)
  n = math.floor(tonumber(n) or 0)
  return tostring(n):reverse():gsub('(%d%d%d)', '%1.'):reverse():gsub('^%.', '')
end

local function clearGuard()
  if submitGuard then
    removeEvent(submitGuard)
    submitGuard = nil
  end
  isSubmitting = false
end

local function armGuard()
  clearGuard()
  isSubmitting = true
  submitGuard = scheduleEvent(function()
    submitGuard = nil
    isSubmitting = false
  end, 1200)
end

local function sendPayload(tbl)
  if not g_game or not g_game.isOnline() then
    return false
  end
  local pg = g_game.getProtocolGame()
  if pg and pg.sendExtendedOpcode then
    pg:sendExtendedOpcode(OPCODE_PROG, json.encode(tbl))
    return true
  end
  return false
end

local function reassembleChunk(buffer)
  if type(buffer) ~= 'string' or buffer:sub(1, 2) ~= 'C|' then
    return buffer
  end
  local seqStr, idxStr, totalStr, part = buffer:match('^C|(%d+)|(%d+)|(%d+)|(.*)$')
  local seq, idx, total = tonumber(seqStr), tonumber(idxStr), tonumber(totalStr)
  if not seq or not idx or not total or total < 1 or idx < 1 or idx > total then
    return nil
  end
  local entry = chunkBuffers[seq]
  if not entry then
    chunkBuffers[seq] = { total = total, received = 0, parts = {} }
    entry = chunkBuffers[seq]
  end
  if entry.parts[idx] == nil then
    entry.parts[idx] = part
    entry.received = entry.received + 1
  end
  if entry.received >= entry.total then
    chunkBuffers[seq] = nil
    return table.concat(entry.parts, '')
  end
  return nil
end

local function ensureWindow()
  if progWindow then
    return true
  end
  pcall(function() g_ui.importStyle('progression') end)
  local parent = rootWidget or g_ui.getRootWidget()
  local existing = parent and parent:getChildById('progressionWindow')
  if existing then
    pcall(function() existing:destroy() end)
  end
  local ok, win = pcall(function() return g_ui.createWidget('ProgressionWindow', parent) end)
  if ok and win then
    progWindow = win
    progWindow:hide()
    return true
  end
  local orphan = parent and parent:getChildById('progressionWindow')
  if orphan then
    pcall(function() orphan:destroy() end)
  end
  return false
end

local function renderDaily(listScroll)
  if not currentState or type(currentState.daily) ~= 'table' then
    return
  end
  local rerollsUsed = tonumber(currentState.rerollsUsed) or 0
  local maxRerolls = tonumber(currentState.maxRerolls) or 1
  local canReroll = rerollsUsed < maxRerolls

  for _, slotData in ipairs(currentState.daily) do
    local row = g_ui.createWidget('ProgContractRow', listScroll)
    row:setFocusable(false)

    local tag = '[ATIVA]'
    local titleColor = '#fbbf24'
    if slotData.done then
      tag = '[RESGATADO]'
      titleColor = '#6ee7b7'
    elseif slotData.ready then
      tag = '[PRONTA]'
      titleColor = '#34d399'
    end

    local titleLabel = row:getChildById('titleLabel')
    titleLabel:setText(string.format('#%d %s %s', tonumber(slotData.slot) or 0, tostring(slotData.name or ''), tag))
    titleLabel:setColor(titleColor)

    local creaturesLabel = row:getChildById('creaturesLabel')
    creaturesLabel:setText('Alvos: ' .. tostring(slotData.creatures or '-'))

    local rewardLabel = row:getChildById('rewardLabel')
    rewardLabel:setText(string.format('Recompensa: +%s XP (~%.1f%% Lv) | +%s gp | +%d min Stamina',
      formatNum(slotData.exp), tonumber(slotData.pctLevel) or 0, formatNum(slotData.gold), tonumber(slotData.staminaBonus) or 15))

    local kills = tonumber(slotData.kills) or 0
    local req = math.max(1, tonumber(slotData.required) or 1)
    local pct = math.min(100, math.floor((kills * 100) / req))
    local progLabel = row:getChildById('progressLabel')
    progLabel:setText(string.format('Progresso: %d / %d abates (%d%%)', kills, req, pct))
    progLabel:setColor(slotData.ready and '#34d399' or (slotData.done and '#6ee7b7' or '#93c5fd'))

    local actionCol = row:getChildById('actionCol')
    local rerollBtn = actionCol:getChildById('rerollBtn')
    local claimBtn = actionCol:getChildById('claimBtn')

    rerollBtn:setEnabled((not slotData.done) and canReroll)
    rerollBtn:setText(canReroll and 'Trocar' or '0/1 hoje')
    local slotIdx = tonumber(slotData.slot) or 1
    rerollBtn.onClick = function()
      if isSubmitting then return end
      armGuard()
      sendPayload({ action = 'reroll', slot = slotIdx })
    end

    if slotData.done then
      claimBtn:setText('Concluído')
      claimBtn:setEnabled(false)
    elseif slotData.ready then
      claimBtn:setText('Resgatar!')
      claimBtn:setEnabled(true)
      claimBtn.onClick = function()
        if isSubmitting then return end
        armGuard()
        sendPayload({ action = 'claimDaily', slot = slotIdx })
      end
    else
      claimBtn:setText(string.format('%d/%d', kills, req))
      claimBtn:setEnabled(false)
    end
  end
end

local function renderWeekly(listScroll)
  if not currentState or type(currentState.weekly) ~= 'table' then
    return
  end
  local weekly = currentState.weekly
  local summary = g_ui.createWidget('ProgWeeklySummary', listScroll)
  summary:setFocusable(false)

  local titleLabel = summary:getChildById('titleLabel')
  local statusTxt = weekly.claimed and 'Resgatada esta semana' or (weekly.ready and 'PRONTA PARA RESGATE!' or 'Conclua os 4 biomas da semana')
  titleLabel:setText('Expedição Semanal de Biomas - ' .. statusTxt)
  titleLabel:setColor(weekly.ready and '#34d399' or (weekly.claimed and '#6ee7b7' or '#fbbf24'))

  summary:getChildById('rewardLabel'):setText(string.format('Prêmio: +%s XP (~%.1f%% Lv) | +%s gp | +%d min Stamina',
    formatNum(weekly.exp), tonumber(weekly.pctLevel) or 0, formatNum(weekly.gold), tonumber(weekly.staminaBonus) or 45))

  summary:getChildById('tokenLabel'):setText('Bônus da Conta: +1 Golden Raid Token (máx. 1/semana por conta)')

  local claimBtn = summary:getChildById('claimWeeklyBtn')
  if weekly.claimed then
    claimBtn:setText('Já Resgatada')
    claimBtn:setEnabled(false)
  elseif weekly.ready then
    claimBtn:setText('Resgatar Expedição!')
    claimBtn:setEnabled(true)
    claimBtn.onClick = function()
      if isSubmitting then return end
      armGuard()
      sendPayload({ action = 'claimWeekly' })
    end
  else
    claimBtn:setText('Em Andamento')
    claimBtn:setEnabled(false)
  end

  local biomes = type(weekly.biomes) == 'table' and weekly.biomes or {}
  for _, b in ipairs(biomes) do
    local row = g_ui.createWidget('ProgBiomeRow', listScroll)
    row:setFocusable(false)
    local bTitle = row:getChildById('titleLabel')
    bTitle:setText(string.format('Bioma #%d: %s', tonumber(b.slot) or 0, tostring(b.name or '-')))
    bTitle:setColor(b.completed and '#6ee7b7' or '#fbbf24')

    row:getChildById('creaturesLabel'):setText('Criaturas: ' .. tostring(b.creatures or '-'))
    local st = row:getChildById('statusLabel')
    st:setText(string.format('%d / %d %s', tonumber(b.kills) or 0, tonumber(b.required) or 1, b.completed and '(OK)' or ''))
    st:setColor(b.completed and '#34d399' or '#93c5fd')
  end
end

local function renderRules(listScroll)
  local rules = {
    {
      title = '1. XP 100% Dinâmico ao Stage do Servidor',
      desc = 'Todas as recompensas multiplicam pelo stage atual do seu level (ExpRate), respeitando um teto máximo por contrato.'
    },
    {
      title = '2. Travas Anti-Rush (Equilíbrio até Lv 400+)',
      desc = 'Cada contrato diário é limitado a no máximo 22% de 1 level (3 slots/dia). A Expedição Semanal tem teto de 65% de 1 level.'
    },
    {
      title = '3. Proteção Anti-Exploit (MC / Grupo / Summons)',
      desc = 'Summons não contam. Party credita apenas membros até 14 sqm no mesmo andar. Golden Token semanal limitado a 1 por conta.'
    },
    {
      title = '4. Reroll Gratuito & Comandos Rápidos',
      desc = 'Você tem 1 reroll gratuito por dia para trocar qualquer contrato não resgatado. Comandos: !contratos, !task e !points.'
    }
  }
  for _, r in ipairs(rules) do
    local row = g_ui.createWidget('ProgRuleRow', listScroll)
    row:setFocusable(false)
    row:getChildById('titleLabel'):setText(r.title)
    row:getChildById('descLabel'):setText(r.desc)
  end
end

local function preserveScrollDuring(scrollPanel, scrollBar, rebuildFn)
  if not scrollPanel or scrollPanel:isDestroyed() then
    rebuildFn()
    return
  end
  local sb = scrollBar or scrollPanel.verticalScrollBar
  if not sb and scrollPanel.getParent then
    local p = scrollPanel:getParent()
    if p then
      for _, child in ipairs(p:getChildren() or {}) do
        if child.getClassName and child:getClassName() == 'UIScrollBar' then
          sb = child
          break
        end
      end
    end
  end
  local savedVal = (sb and not sb:isDestroyed()) and (tonumber(sb:getValue()) or 0) or 0
  rebuildFn()
  if not scrollPanel or scrollPanel:isDestroyed() then return end
  local layout = scrollPanel.getLayout and scrollPanel:getLayout() or nil
  if layout and layout.update then
    pcall(function() layout:update() end)
  end
  if scrollPanel.updateScrollBars then
    pcall(function() scrollPanel:updateScrollBars() end)
  end
  if sb and not sb:isDestroyed() and savedVal > 0 then
    local minV = tonumber(sb:getMinimum()) or 0
    local maxV = tonumber(sb:getMaximum()) or 0
    sb:setValue(math.max(minV, math.min(savedVal, maxV)))
    local gen = (scrollPanel._scrollPreserveGen or 0) + 1
    scrollPanel._scrollPreserveGen = gen
    scheduleEvent(function()
      if scrollPanel and not scrollPanel:isDestroyed()
        and scrollPanel._scrollPreserveGen == gen
        and sb and not sb:isDestroyed() then
        if scrollPanel.updateScrollBars then
          pcall(function() scrollPanel:updateScrollBars() end)
        end
        local min2 = tonumber(sb:getMinimum()) or 0
        local max2 = tonumber(sb:getMaximum()) or 0
        sb:setValue(math.max(min2, math.min(savedVal, max2)))
      end
    end, 1)
  end
end

local lastRenderedTab = nil

local function renderAll(forceReset)
  if not progWindow then return end

  local topBar = progWindow:getChildById('topInfoBar')
  local tabBar = progWindow:getChildById('tabBar')
  local fb = progWindow:getChildById('feedbackLabel')

  local dailyDoneCount = 0
  local dailyTotal = 3
  local weeklyDoneCount = 0
  local weeklyTotal = 4

  if currentState then
    local daily = type(currentState.daily) == 'table' and currentState.daily or {}
    dailyTotal = #daily > 0 and #daily or 3
    for _, sl in ipairs(daily) do
      if sl.done or sl.ready then
        dailyDoneCount = dailyDoneCount + 1
      end
    end

    local weekly = type(currentState.weekly) == 'table' and currentState.weekly or {}
    local biomes = type(weekly.biomes) == 'table' and weekly.biomes or {}
    weeklyTotal = #biomes > 0 and #biomes or 4
    for _, b in ipairs(biomes) do
      if b.completed then
        weeklyDoneCount = weeklyDoneCount + 1
      end
    end

    topBar:getChildById('levelLabel'):setText(string.format('Lv %d | Stage %.1fx | Rerolls: %d/%d',
      tonumber(currentState.playerLevel) or 1,
      tonumber(currentState.stageMult) or 1,
      tonumber(currentState.rerollsUsed) or 0,
      tonumber(currentState.maxRerolls) or 1))
    topBar:getChildById('statsLabel'):setText(string.format('Concluídos: %d diários | %d semanais',
      tonumber(currentState.totalDailyDone) or 0,
      tonumber(currentState.totalWeeklyDone) or 0))

    if currentState.feedback and currentState.feedback ~= '' then
      fb:setText(currentState.feedback)
      fb:setColor(currentState.ok == false and '#fca5a5' or '#6ee7b7')
    else
      fb:setText('Cace biomas variados para ganhar XP dinâmico, Gold e Stamina extra.')
      fb:setColor('#93c5fd')
    end
  end

  local tabDailyBtn = tabBar:getChildById('tabDailyBtn')
  local tabWeeklyBtn = tabBar:getChildById('tabWeeklyBtn')
  local tabRulesBtn = tabBar:getChildById('tabRulesBtn')
  tabDailyBtn:setText(string.format('Contratos Diários (%d/%d)', dailyDoneCount, dailyTotal))
  tabWeeklyBtn:setText(string.format('Expedição Semanal (%d/%d)', weeklyDoneCount, weeklyTotal))
  tabDailyBtn:setOn(currentTab == 'daily')
  tabWeeklyBtn:setOn(currentTab == 'weekly')
  tabRulesBtn:setOn(currentTab == 'rules')

  local listScroll = progWindow:getChildById('listScroll')
  local listSB = progWindow:getChildById('listScrollBar')
  local sameTab = (not forceReset) and (lastRenderedTab == currentTab)
  lastRenderedTab = currentTab

  local function rebuild()
    listScroll:destroyChildren()
    if currentTab == 'daily' then
      renderDaily(listScroll)
    elseif currentTab == 'weekly' then
      renderWeekly(listScroll)
    else
      renderRules(listScroll)
    end
  end

  if sameTab then
    preserveScrollDuring(listScroll, listSB, rebuild)
  else
    rebuild()
    if listSB and not listSB:isDestroyed() then listSB:setValue(0) end
  end
end

local function onExtendedOpcode(protocol, opcode, buffer)
  if opcode ~= OPCODE_PROG then return end
  local full = reassembleChunk(buffer)
  if not full then return end
  local ok, data = pcall(json.decode, full)
  if not ok or type(data) ~= 'table' then return end
  data = decodeLatin1(data)

  clearGuard()
  currentState = data
  if data.action == 'open' then
    show(true)
  else
    renderAll()
  end
end

local function onGameStart()
  chunkBuffers = {}
  clearGuard()
  ensureWindow()
  sendPayload({ action = 'hello' })
end

local function onGameEnd()
  hide()
  currentState = nil
  chunkBuffers = {}
  clearGuard()
end

function init()
  ensureWindow()
  ProtocolGame.registerExtendedOpcode(OPCODE_PROG, onExtendedOpcode)
  connect(g_game, { onGameStart = onGameStart, onGameEnd = onGameEnd })

  if modules.client_topmenu and modules.client_topmenu.addRightGameToggleButton then
    local ok, btn = pcall(modules.client_topmenu.addRightGameToggleButton, 'progressionButton', tr('Contratos (!contratos)'), '/images/options/button_contracts', toggle, false, 11)
    if ok and btn then
      topMenuButton = btn
      topMenuButton:setOn(false)
    end
  end
  if g_game and g_game.isOnline() then
    onGameStart()
  end
end

function terminate()
  clearGuard()
  disconnect(g_game, { onGameStart = onGameStart, onGameEnd = onGameEnd })
  pcall(ProtocolGame.unregisterExtendedOpcode, OPCODE_PROG)
  if topMenuButton then topMenuButton:destroy(); topMenuButton = nil end
  if progWindow then progWindow:destroy(); progWindow = nil end
end

function show(skipRequest)
  if not ensureWindow() then return end
  progWindow:show()
  progWindow:raise()
  if topMenuButton then topMenuButton:setOn(true) end
  if not skipRequest then
    sendPayload({ action = 'open' })
  end
  renderAll()
end

function hide()
  if progWindow then progWindow:hide() end
  if topMenuButton then topMenuButton:setOn(false) end
end

function toggle()
  if progWindow and progWindow:isVisible() then
    hide()
  else
    show(false)
  end
end

function selectTab(tab)
  currentTab = tab or 'daily'
  renderAll(true)
end

function refresh()
  sendPayload({ action = 'refresh' })
end
