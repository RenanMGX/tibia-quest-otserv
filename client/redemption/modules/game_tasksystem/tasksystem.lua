local OPCODE_TASK = 57

local taskWindow = nil
local topMenuButton = nil
local currentState = nil
local currentTab = 'all'
local currentTier = 0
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
  end, 1500)
end

local function sendPayload(tbl)
  if not g_game or not g_game.isOnline() then
    return false
  end
  local pg = g_game.getProtocolGame()
  if pg and pg.sendExtendedOpcode then
    pg:sendExtendedOpcode(OPCODE_TASK, json.encode(tbl))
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
  if taskWindow then
    return true
  end
  pcall(function() g_ui.importStyle('tasksystem') end)
  local parent = rootWidget or g_ui.getRootWidget()
  local existing = parent and parent:getChildById('taskSystemWindow')
  if existing then
    pcall(function() existing:destroy() end)
  end
  local ok, win = pcall(function() return g_ui.createWidget('TaskSystemWindow', parent) end)
  if ok and win then
    taskWindow = win
    taskWindow:hide()
    return true
  end
  local orphan = parent and parent:getChildById('taskSystemWindow')
  if orphan then
    pcall(function() orphan:destroy() end)
  end
  return false
end

local function updateTabsAndFilters()
  if not taskWindow then return end
  local tabBar = taskWindow:getChildById('tabBar')
  local map = { all = 'tabAllBtn', active = 'tabActiveBtn', bosses = 'tabBossBtn', ranks = 'tabRanksBtn' }
  for k, id in pairs(map) do
    local b = tabBar:getChildById(id)
    if b then b:setOn(currentTab == k) end
  end
  if currentState and tabBar:getChildById('tabActiveBtn') then
    tabBar:getChildById('tabActiveBtn'):setText(string.format('Ativas (%d/%d)', tonumber(currentState.activeCount) or 0, tonumber(currentState.maxActive) or 3))
  end

  local filterBar = taskWindow:getChildById('filterBar')
  local showFilters = (currentTab == 'all')
  filterBar:setVisible(showFilters)
  filterBar:setHeight(showFilters and 22 or 0)
  for t = 0, 5 do
    local fb = filterBar:getChildById('filter' .. t .. 'Btn')
    if fb then fb:setOn(currentTier == t) end
  end
end

local function renderRanksTab(scroll)
  local ranks = {
    { pts = 0, name = 'Iniciante' },
    { pts = 10, name = 'Batedor' },
    { pts = 25, name = 'Caçador' },
    { pts = 50, name = 'Veterano' },
    { pts = 90, name = 'Mestre Caçador' },
    { pts = 150, name = 'Lenda da Caça' },
    { pts = 240, name = 'Grão-Mestre' }
  }
  local info = g_ui.createWidget('Label', scroll)
  info:setText('Como funciona: Você pode manter até 3 Tasks ativas simultaneamente. A XP de conclusão usa o stage atual do servidor sobre as criaturas da task, com trava anti-rush.')
  info:setColor('#93c5fd')
  info:setTextWrap(true)
  info:setTextAutoResize(true)
  info:setMarginBottom(8)

  local curPts = currentState and (tonumber(currentState.taskPoints) or 0) or 0
  for _, r in ipairs(ranks) do
    local row = g_ui.createWidget('Panel', scroll)
    row:setHeight(26)
    row:setBackgroundColor(curPts >= r.pts and '#14261c' or '#1c1e22')
    row:setBorderWidth(1)
    row:setBorderColor(curPts >= r.pts and '#22c55e' or '#2d3138')
    row:setMarginBottom(4)
    row:setPadding(4)
    row:setFocusable(false)

    local lbl = g_ui.createWidget('Label', row)
    lbl:setText(string.format('%s (%d+ Task Points)', r.name, r.pts))
    lbl:setColor(curPts >= r.pts and '#6ee7b7' or '#cbd5e1')
    lbl:setFont('verdana-11px-rounded')
    lbl:setFocusable(false)
    lbl:addAnchor(AnchorLeft, 'parent', AnchorLeft)
    lbl:addAnchor(AnchorVerticalCenter, 'parent', AnchorVerticalCenter)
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

local lastRenderedKey = nil

local function renderList(forceReset)
  if not taskWindow then return end
  local scroll = taskWindow:getChildById('listScroll')
  local scrollBar = taskWindow:getChildById('listScrollBar')
  local curKey = tostring(currentTab) .. ':' .. tostring(currentTier)
  local sameKey = (not forceReset) and (lastRenderedKey == curKey)
  lastRenderedKey = curKey

  local function rebuild()
    scroll:destroyChildren()

  if not currentState then
    local loading = g_ui.createWidget('Label', scroll)
    loading:setText('Carregando missões do servidor...')
    loading:setColor('#93c5fd')
    return
  end

  if currentTab == 'ranks' then
    renderRanksTab(scroll)
    return
  end

  local tasks = currentState.tasks or {}
  local shown = 0
  for _, t in ipairs(tasks) do
    local include = false
    if currentTab == 'all' then
      include = (currentTier == 0 or t.tier == currentTier)
    elseif currentTab == 'active' then
      include = (t.status == 'active' or t.status == 'ready')
    elseif currentTab == 'bosses' then
      include = ((tonumber(t.completions) or 0) > 0)
    end

    if include then
      shown = shown + 1
      local row = g_ui.createWidget('TaskRow', scroll)
      local title = row:getChildById('titleLabel')
      local meta = row:getChildById('metaLabel')
      local reward = row:getChildById('rewardLabel')
      local actions = row:getChildById('actionCol')
      local primaryBtn = actions:getChildById('primaryBtn')
      local secondaryBtn = actions:getChildById('secondaryBtn')

      local statusTag = ''
      if t.status == 'ready' then
        statusTag = string.format('[PRONTA %d/%d] ', t.progress, t.required)
        title:setColor('#34d399')
        row:setBorderColor('#22c55e')
      elseif t.status == 'active' then
        local pct = math.floor((t.progress / math.max(1, t.required)) * 100)
        statusTag = string.format('[ATIVA %d/%d - %d%%] ', t.progress, t.required, pct)
        title:setColor('#fde047')
      elseif t.status == 'locked' then
        statusTag = string.format('[Lv %d+] ', t.minLevel)
        title:setColor('#9aa4b2')
      else
        statusTag = string.format('[Lv %d+] ', t.minLevel)
        title:setColor('#fbbf24')
      end

      title:setText(statusTag .. t.name .. ' (' .. tostring(t.required) .. ' kills)')
      meta:setText(string.format('Alvos: %s | Boss: %s (%dx feitas)', t.creatures, t.boss, tonumber(t.completions) or 0))

      local firstTag = t.isFirstTime and ' [1ª vez +Bônus!]' or ''
      reward:setText(string.format('+%s XP | +%s gp | +%d Task Pts | +%d Boss Pt%s',
        formatNum(t.exp), formatNum(t.money), tonumber(t.taskPoints) or 0, tonumber(t.bossPoints) or 1, firstTag))

      if currentTab == 'bosses' then
        primaryBtn:setText('Invocar Boss')
        primaryBtn:setEnabled((tonumber(currentState.bossPoints) or 0) >= 1 and (tonumber(currentState.bossCooldown) or 0) <= 0)
        primaryBtn.onClick = function()
          if isSubmitting then return end
          armGuard()
          sendPayload({ action = 'boss', taskId = t.id })
        end
        secondaryBtn:setText('Iniciar Task')
        secondaryBtn:setEnabled(t.status == 'available')
        secondaryBtn.onClick = function()
          if isSubmitting then return end
          armGuard()
          sendPayload({ action = 'start', taskId = t.id })
        end
      else
        if t.status == 'ready' then
          primaryBtn:setText('Resgatar!')
          primaryBtn:setColor('#6ee7b7')
          primaryBtn:setEnabled(true)
          primaryBtn.onClick = function()
            if isSubmitting then return end
            armGuard()
            sendPayload({ action = 'claim', taskId = t.id })
          end
        elseif t.status == 'active' then
          primaryBtn:setText('Em Caça')
          primaryBtn:setColor('#9aa4b2')
          primaryBtn:setEnabled(false)
        elseif t.status == 'locked' then
          primaryBtn:setText('Lv ' .. tostring(t.minLevel))
          primaryBtn:setColor('#fca5a5')
          primaryBtn:setEnabled(false)
        else
          primaryBtn:setText('Iniciar')
          primaryBtn:setColor('#e6e8eb')
          primaryBtn:setEnabled(true)
          primaryBtn.onClick = function()
            if isSubmitting then return end
            armGuard()
            sendPayload({ action = 'start', taskId = t.id })
          end
        end

        if t.status == 'active' or t.status == 'ready' then
          secondaryBtn:setText('Cancelar')
          secondaryBtn:setColor('#fca5a5')
          secondaryBtn:setEnabled(true)
          secondaryBtn.onClick = function()
            if isSubmitting then return end
            armGuard()
            sendPayload({ action = 'cancel', taskId = t.id })
          end
        elseif (tonumber(t.completions) or 0) > 0 then
          secondaryBtn:setText('Boss')
          secondaryBtn:setColor('#fbbf24')
          secondaryBtn:setEnabled((tonumber(currentState.bossPoints) or 0) >= 1)
          secondaryBtn.onClick = function()
            if isSubmitting then return end
            armGuard()
            sendPayload({ action = 'boss', taskId = t.id })
          end
        else
          secondaryBtn:setText('Boss Bloq.')
          secondaryBtn:setColor('#6b7280')
          secondaryBtn:setEnabled(false)
        end
      end
    end
  end

  if shown == 0 then
    local empty = g_ui.createWidget('Label', scroll)
    empty:setText(currentTab == 'bosses' and 'Conclua qualquer task ao menos 1 vez para liberar seu boss.' or 'Nenhuma missão encontrada nesta aba/filtro.')
    empty:setColor('#9aa4b2')
  end
  end

  if sameKey then
    preserveScrollDuring(scroll, scrollBar, rebuild)
  else
    rebuild()
    if scrollBar and not scrollBar:isDestroyed() then scrollBar:setValue(0) end
  end
end

local function renderAll(forceReset)
  if not taskWindow then return end
  if currentState then
    local topBar = taskWindow:getChildById('topInfoBar')
    topBar:getChildById('rankLabel'):setText(string.format('Rank: %s (%d Task Pts)', tostring(currentState.rank or 'Iniciante'), tonumber(currentState.taskPoints) or 0))
    topBar:getChildById('statusLabel'):setText(string.format('Boss Pts: %d | Ativas: %d/%d | Stage: %sx',
      tonumber(currentState.bossPoints) or 0, tonumber(currentState.activeCount) or 0, tonumber(currentState.maxActive) or 3, tostring(currentState.stageMult or 1)))

    local fb = taskWindow:getChildById('feedbackLabel')
    if currentState.feedback and currentState.feedback ~= '' then
      fb:setText(currentState.feedback)
      fb:setColor(currentState.ok == false and '#fca5a5' or '#6ee7b7')
    else
      fb:setText('Selecione uma missão abaixo (até 3 simultâneas) ou acompanhe seu progresso.')
      fb:setColor('#93c5fd')
    end
  end
  updateTabsAndFilters()
  renderList(forceReset)
end

local function onExtendedOpcode(protocol, opcode, buffer)
  if opcode ~= OPCODE_TASK then return end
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
  ProtocolGame.registerExtendedOpcode(OPCODE_TASK, onExtendedOpcode)
  connect(g_game, { onGameStart = onGameStart, onGameEnd = onGameEnd })

  if modules.client_topmenu and modules.client_topmenu.addRightGameToggleButton then
    local ok, btn = pcall(modules.client_topmenu.addRightGameToggleButton, 'taskSystemButton', tr('Task System (!task)'), '/images/options/button_tasks', toggle, false, 9)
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
  pcall(ProtocolGame.unregisterExtendedOpcode, OPCODE_TASK)
  if topMenuButton then topMenuButton:destroy(); topMenuButton = nil end
  if taskWindow then taskWindow:destroy(); taskWindow = nil end
end

function show(skipRequest)
  if not ensureWindow() then return end
  taskWindow:show()
  taskWindow:raise()
  if topMenuButton then topMenuButton:setOn(true) end
  if not skipRequest then
    sendPayload({ action = 'open' })
  end
  renderAll()
end

function hide()
  if taskWindow then taskWindow:hide() end
  if topMenuButton then topMenuButton:setOn(false) end
end

function toggle()
  if taskWindow and taskWindow:isVisible() then
    hide()
  else
    show(false)
  end
end

function selectTab(tab)
  currentTab = tab or 'all'
  renderAll(true)
end

function selectTier(tier)
  currentTier = tonumber(tier) or 0
  renderAll(true)
end

function refresh()
  sendPayload({ action = 'refresh' })
end
