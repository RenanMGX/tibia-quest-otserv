local OPCODE_MODALS = 60

local mainWindow = nil
local topMenuButton = nil
local currentTab = 'daily'
local tabStates = {}
local commandFilter = ''
local selectedTopicIdx = 1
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
  end, 1100)
end

local function sendPayload(tbl)
  if not g_game or not g_game.isOnline() then
    return false
  end
  local pg = g_game.getProtocolGame()
  if pg and pg.sendExtendedOpcode then
    pg:sendExtendedOpcode(OPCODE_MODALS, json.encode(tbl))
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
  if mainWindow then
    return true
  end
  pcall(function() g_ui.importStyle('servermodals') end)
  local parent = rootWidget or g_ui.getRootWidget()
  local existing = parent and parent:getChildById('serverModalsWindow')
  if existing then
    pcall(function() existing:destroy() end)
  end
  local ok, win = pcall(function() return g_ui.createWidget('ServerModalsWindow', parent) end)
  if ok and win then
    mainWindow = win
    mainWindow:hide()
    return true
  end
  local orphan = parent and parent:getChildById('serverModalsWindow')
  if orphan then
    pcall(function() orphan:destroy() end)
  end
  return false
end

local function renderDaily(listScroll, data)
  local card = g_ui.createWidget('SmSummaryCard', listScroll)
  card:setFocusable(false)
  card:getChildById('titleLabel'):setText(string.format('Streak Atual: %d dias | Recorde: %d | Total: %d',
    tonumber(data.currentStreak) or 0, tonumber(data.bestStreak) or 0, tonumber(data.totalClaims) or 0))
  card:getChildById('line1Label'):setText(string.format('XP Boost: %s | Skill Boost: %s',
    tostring(data.xpBoostText or 'Inativo'), tostring(data.skillBoostText or 'Inativo')))
  card:getChildById('line2Label'):setText('Próximo reset: ' .. tostring(data.nextResetText or '-'))

  local actionBtn = card:getChildById('actionBtn')
  if data.canClaim then
    actionBtn:setText('Resgatar Hoje!')
    actionBtn:setEnabled(true)
    actionBtn.onClick = function()
      if isSubmitting then return end
      armGuard()
      sendPayload({ tab = 'daily', action = 'claim' })
    end
  else
    actionBtn:setText('Já Resgatado')
    actionBtn:setEnabled(false)
  end

  local days = type(data.days) == 'table' and data.days or {}
  for _, d in ipairs(days) do
    local row = g_ui.createWidget('SmDayRow', listScroll)
    row:setFocusable(false)
    local titleLabel = row:getChildById('titleLabel')
    titleLabel:setText(string.format('Dia %d - %s', tonumber(d.day) or 0, tostring(d.title or '')))
    row:getChildById('descLabel'):setText(tostring(d.desc or ''))
    local badge = row:getChildById('badgeLabel')
    if d.state == 'today' then
      badge:setText('[DISPONÍVEL]')
      badge:setColor('#fbbf24')
      titleLabel:setColor('#34d399')
    elseif d.state == 'done' then
      badge:setText('[RESGATADO]')
      badge:setColor('#6ee7b7')
      titleLabel:setColor('#6ee7b7')
    else
      badge:setText('[PRÓXIMO]')
      badge:setColor('#94a3b8')
      titleLabel:setColor('#cbd5e1')
    end
  end
end

local function renderLfg(listScroll, data)
  local ctrl = g_ui.createWidget('SmLfgControls', listScroll)
  ctrl:setFocusable(false)
  local filterMode = tostring(data.filterMode or 'ALL')
  ctrl:getChildById('infoLabel'):setText('Faixa Shared XP: ' .. tostring(data.sharedRange or '-'))

  local filterBtn = ctrl:getChildById('filterBtn')
  filterBtn:setText(filterMode == 'ME' and 'Filtro: Compatíveis' or 'Filtro: Todos')
  filterBtn.onClick = function()
    if isSubmitting then return end
    armGuard()
    sendPayload({ tab = 'lfg', action = 'filter' })
  end

  local removeBtn = ctrl:getChildById('removeBtn')
  removeBtn:setEnabled(data.hasOwn == true)
  removeBtn.onClick = function()
    if isSubmitting then return end
    armGuard()
    sendPayload({ tab = 'lfg', action = 'remove' })
  end

  local presetsRow = ctrl:getChildById('presetsRow')
  local presets = type(data.presets) == 'table' and data.presets or {}
  for _, p in ipairs(presets) do
    local pbtn = g_ui.createWidget('Button', presetsRow)
    pbtn:setFocusable(false)
    pbtn:setWidth(148)
    pbtn:setHeight(22)
    pbtn:setMarginRight(4)
    pbtn:setText(string.format('Anunciar: %s (%s)', tostring(p.activity or 'Hunt'), tostring(p.wanted or 'ALL')))
    local idx = tonumber(p.index) or 1
    pbtn.onClick = function()
      if isSubmitting then return end
      armGuard()
      sendPayload({ tab = 'lfg', action = 'createPreset', presetIndex = idx })
    end
  end

  local activityInput = ctrl:getChildById('activityInput')
  local wantedInput = ctrl:getChildById('wantedInput')
  local noteInput = ctrl:getChildById('noteInput')
  local shareXpCheck = ctrl:getChildById('shareXpCheck')
  local publishBtn = ctrl:getChildById('publishBtn')
  publishBtn.onClick = function()
    if isSubmitting then return end
    armGuard()
    sendPayload({
      tab = 'lfg',
      action = 'createCustom',
      activity = activityInput:getText(),
      wanted = wantedInput:getText(),
      note = noteInput:getText(),
      shareXp = shareXpCheck:isChecked()
    })
  end

  local listings = type(data.listings) == 'table' and data.listings or {}
  if #listings == 0 then
    local empty = g_ui.createWidget('SmDayRow', listScroll)
    empty:setFocusable(false)
    empty:getChildById('titleLabel'):setText('Nenhum anúncio ativo no Party Finder')
    empty:getChildById('descLabel'):setText('Use os botões acima para publicar seu grupo e procurar parceiros.')
    empty:getChildById('badgeLabel'):setText('[VAZIO]')
    empty:getChildById('badgeLabel'):setColor('#94a3b8')
    return
  end

  for _, l in ipairs(listings) do
    local row = g_ui.createWidget('SmLfgRow', listScroll)
    row:setFocusable(false)
    local titleLabel = row:getChildById('titleLabel')
    titleLabel:setText(string.format('%s (Lv %d %s) - %s',
      tostring(l.name or ''), tonumber(l.level) or 1, tostring(l.vocation or ''), tostring(l.activity or 'Hunt')))
    titleLabel:setColor(l.isMine and '#6ee7b7' or (l.compatible and '#fbbf24' or '#cbd5e1'))

    row:getChildById('metaLabel'):setText(string.format('Vaga: %s | Faixa Lv %d-%d | Shared XP: %s',
      tostring(l.wanted or 'ALL'), tonumber(l.minLevel) or 1, tonumber(l.maxLevel) or 999,
      l.shareXp and 'Sim' or 'Não'))
    row:getChildById('noteLabel'):setText('Obs: ' .. tostring((l.note and l.note ~= '') and l.note or '-'))

    local joinBtn = row:getChildById('joinBtn')
    local targetGuid = tonumber(l.guid) or 0
    if l.isMine then
      joinBtn:setText('Seu Anúncio')
      joinBtn:setEnabled(false)
    else
      joinBtn:setText(l.compatible and 'Pedir Grupo' or 'Fora Faixa')
      joinBtn:setEnabled(l.compatible == true)
      joinBtn.onClick = function()
        if isSubmitting then return end
        armGuard()
        sendPayload({ tab = 'lfg', action = 'join', targetGuid = targetGuid })
      end
    end
  end
end

local function renderEventShop(listScroll, data)
  local card = g_ui.createWidget('SmSummaryCard', listScroll)
  card:setFocusable(false)
  card:getChildById('titleLabel'):setText(string.format('Golden Raid Tokens Disponíveis: %s', formatNum(data.tokens)))
  card:getChildById('line1Label'):setText('Ganhe tokens participando de raids e concluindo a Expedição Semanal.')
  card:getChildById('line2Label'):setText('As compras entregam os itens diretamente na sua backpack.')
  local refreshBtn = card:getChildById('actionBtn')
  refreshBtn:setText('Atualizar Saldo')
  refreshBtn.onClick = function()
    sendPayload({ tab = 'eventshop', action = 'refresh' })
  end

  local items = type(data.items) == 'table' and data.items or {}
  for _, it in ipairs(items) do
    local row = g_ui.createWidget('SmShopRow', listScroll)
    row:setFocusable(false)
    local preview = row:getChildById('itemPreview')
    local cid = tonumber(it.clientId) or 0
    if cid > 0 and preview.setItemId then
      pcall(function() preview:setItemId(cid) end)
    end

    local titleLabel = row:getChildById('titleLabel')
    local costVal = tonumber(it.cost) or 0
    titleLabel:setText(string.format('%dx %s (%d Token%s)',
      tonumber(it.count) or 1, tostring(it.name or 'Item'), costVal, costVal == 1 and '' or 's'))
    titleLabel:setColor(it.canAfford and '#fbbf24' or '#94a3b8')
    row:getChildById('descLabel'):setText(tostring(it.desc or ''))

    local buyBtn = row:getChildById('buyBtn')
    local idx = tonumber(it.index) or 1
    buyBtn:setText(it.canAfford and string.format('Trocar (%d)', tonumber(it.cost) or 0) or 'Saldo Insuf.')
    buyBtn:setEnabled(it.canAfford == true)
    buyBtn.onClick = function()
      if isSubmitting then return end
      armGuard()
      sendPayload({ tab = 'eventshop', action = 'buy', index = idx })
    end
  end
end

local function renderCommandsList(rowsHost, commands)
  rowsHost:destroyChildren()
  local q = commandFilter:lower()
  for _, c in ipairs(commands) do
    local word = tostring(c.word or '')
    local desc = tostring(c.desc or '')
    local rlabel = tostring(c.roleLabel or 'Player')
    if q == '' or word:lower():find(q, 1, true) or desc:lower():find(q, 1, true) or rlabel:lower():find(q, 1, true) then
      local row = g_ui.createWidget('SmCommandRow', rowsHost)
      row:setFocusable(false)
      row:getChildById('wordLabel'):setText(word)
      row:getChildById('roleLabel'):setText('[' .. rlabel .. ']')
      row:getChildById('descLabel'):setText(desc)
    end
  end
end

local function renderCommands(listScroll, data)
  local bar = g_ui.createWidget('SmCommandSearch', listScroll)
  bar:setFocusable(false)
  bar:getChildById('infoLabel'):setText(string.format('Seu Cargo: %s (Access %d)',
    tostring(data.roleLabel or 'Player'), tonumber(data.roleLevel) or 1))

  local searchInput = bar:getChildById('searchInput')
  searchInput:setText(commandFilter)

  local rowsHost = g_ui.createWidget('Panel', listScroll)
  rowsHost:setFocusable(false)
  rowsHost:setLayout(UIVerticalBoxLayout.create())

  local commands = type(data.commands) == 'table' and data.commands or {}
  searchInput.onTextChange = function(_, text)
    commandFilter = text or ''
    renderCommandsList(rowsHost, commands)
  end

  renderCommandsList(rowsHost, commands)
end

local function renderTutorial(listScroll, data)
  local card = g_ui.createWidget('SmSummaryCard', listScroll)
  card:setFocusable(false)
  card:getChildById('titleLabel'):setText(string.format('Guia de Início | Level %d | %s',
    tonumber(data.level) or 1, tostring(data.vocation or 'Adventurer')))
  card:getChildById('line1Label'):setText('Selecione um tópico abaixo para consultar regras, comandos e dicas.')
  card:getChildById('line2Label'):setText('Comandos principais: !task, !contratos, !points, !autoloot, !house')
  local btn = card:getChildById('actionBtn')
  btn:setText('Abrir Tasks')
  btn.onClick = function()
    if modules.game_tasksystem and modules.game_tasksystem.show then
      modules.game_tasksystem.show(false)
    end
  end

  local topics = type(data.topics) == 'table' and data.topics or {}
  if #topics == 0 then return end
  if selectedTopicIdx < 1 or selectedTopicIdx > #topics then
    selectedTopicIdx = 1
  end

  for i = 1, #topics, 2 do
    local selectorRow = g_ui.createWidget('Panel', listScroll)
    selectorRow:setFocusable(false)
    selectorRow:setHeight(24)
    selectorRow:setMarginBottom(3)
    selectorRow:setLayout(UIHorizontalBoxLayout.create())

    for j = i, math.min(#topics, i + 1) do
      local t = topics[j]
      local idx = tonumber(t.index) or j
      local tbtn = g_ui.createWidget('SmTopicBtn', selectorRow)
      tbtn:setWidth(298)
      tbtn:setText(tostring(t.title or ('Tópico ' .. idx)))
      tbtn:setOn(idx == selectedTopicIdx)
      tbtn.onClick = function()
        selectedTopicIdx = idx
        local ls = mainWindow and mainWindow:getChildById('listScroll')
        if ls then
          ls:destroyChildren()
          renderTutorial(ls, data)
        end
      end
    end
  end

  local curTopic = topics[selectedTopicIdx] or topics[1]
  local reader = g_ui.createWidget('SmGuideCard', listScroll)
  reader:setFocusable(false)
  reader:getChildById('titleLabel'):setText(tostring(curTopic.title or ''))
  reader:getChildById('bodyLabel'):setText(tostring(curTopic.body or ''))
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
  if not mainWindow then return end

  local tabBar = mainWindow:getChildById('tabBar')
  tabBar:getChildById('tabDailyBtn'):setOn(currentTab == 'daily')
  tabBar:getChildById('tabLfgBtn'):setOn(currentTab == 'lfg')
  tabBar:getChildById('tabShopBtn'):setOn(currentTab == 'eventshop')
  tabBar:getChildById('tabCommandsBtn'):setOn(currentTab == 'commands')
  tabBar:getChildById('tabTutorialBtn'):setOn(currentTab == 'tutorial')

  local meta = tabStates._lastMeta
  local fb = mainWindow:getChildById('feedbackLabel')
  if meta and meta.feedback and meta.feedback ~= '' then
    fb:setText(meta.feedback)
    fb:setColor(meta.ok == false and '#fca5a5' or '#6ee7b7')
  else
    fb:setText('Use as abas abaixo ou digite !daily, !lfg, !eventshop, !comandos ou !tutorial.')
    fb:setColor('#93c5fd')
  end

  local listScroll = mainWindow:getChildById('listScroll')
  local listSB = mainWindow:getChildById('listScrollBar')
  local sameTab = (not forceReset) and (lastRenderedTab == currentTab)
  lastRenderedTab = currentTab

  local function rebuild()
    listScroll:destroyChildren()

    local data = tabStates[currentTab]
  if not data then
    local loading = g_ui.createWidget('SmDayRow', listScroll)
    loading:setFocusable(false)
    loading:getChildById('titleLabel'):setText('Carregando dados do servidor...')
    loading:getChildById('descLabel'):setText('Aguardando resposta via ExtendedOpcode 60.')
    loading:getChildById('badgeLabel'):setText('[SYNC]')
    loading:getChildById('badgeLabel'):setColor('#93c5fd')
    return
  end

  if currentTab == 'daily' then
    renderDaily(listScroll, data)
  elseif currentTab == 'lfg' then
    renderLfg(listScroll, data)
  elseif currentTab == 'eventshop' then
    renderEventShop(listScroll, data)
  elseif currentTab == 'commands' then
    renderCommands(listScroll, data)
  elseif currentTab == 'tutorial' then
    renderTutorial(listScroll, data)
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
  if opcode ~= OPCODE_MODALS then return end
  local full = reassembleChunk(buffer)
  if not full then return end
  local ok, data = pcall(json.decode, full)
  if not ok or type(data) ~= 'table' then return end
  data = decodeLatin1(data)

  clearGuard()
  local tab = tostring(data.tab or currentTab or 'daily')
  currentTab = tab
  tabStates._lastMeta = { ok = data.ok, feedback = data.feedback }
  if type(data[tab]) == 'table' then
    tabStates[tab] = data[tab]
  end

  if data.action == 'open' then
    show(true)
  else
    renderAll()
  end
end

local function onGameStart()
  chunkBuffers = {}
  tabStates = {}
  clearGuard()
  ensureWindow()
  sendPayload({ action = 'hello' })
end

local function onGameEnd()
  hide()
  tabStates = {}
  chunkBuffers = {}
  clearGuard()
end

function init()
  ensureWindow()
  ProtocolGame.registerExtendedOpcode(OPCODE_MODALS, onExtendedOpcode)
  connect(g_game, { onGameStart = onGameStart, onGameEnd = onGameEnd })

  if modules.client_topmenu and modules.client_topmenu.addRightGameToggleButton then
    local ok, btn = pcall(modules.client_topmenu.addRightGameToggleButton, 'serverModalsButton', tr('Daily / Central (!daily / !lfg / !comandos)'), '/images/options/button_daily', toggle, false, 8)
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
  pcall(ProtocolGame.unregisterExtendedOpcode, OPCODE_MODALS)
  if topMenuButton then topMenuButton:destroy(); topMenuButton = nil end
  if mainWindow then mainWindow:destroy(); mainWindow = nil end
end

function show(skipRequest)
  if not ensureWindow() then return end
  mainWindow:show()
  mainWindow:raise()
  if topMenuButton then topMenuButton:setOn(true) end
  if not skipRequest then
    sendPayload({ action = 'open', tab = currentTab })
  end
  renderAll()
end

function hide()
  if mainWindow then mainWindow:hide() end
  if topMenuButton then topMenuButton:setOn(false) end
end

function toggle()
  if mainWindow and mainWindow:isVisible() then
    hide()
  else
    show(false)
  end
end

function selectTab(tab)
  currentTab = tab or 'daily'
  tabStates._lastMeta = nil
  renderAll(true)
  sendPayload({ action = 'refresh', tab = currentTab })
end

function refresh()
  sendPayload({ action = 'refresh', tab = currentTab })
end
