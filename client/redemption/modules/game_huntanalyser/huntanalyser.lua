local OPCODE_HUNT_ANALYSER = 53

local huntWindow = nil
local contentsPanel = nil
local topMenuButton = nil
local tickEvent = nil
local feedbackEvent = nil
local currentTab = 'summary'
local renderDirty = false
local renderDebounceEvent = nil
local chunkBuffers = {}
local pendingAutoLoot = {}
local pendingAutoLootFeedback = false

local state = {
  running = false,
  elapsed = 0,
  lastSyncClock = 0,
  kills = 0,
  xpGained = 0,
  lootValue = 0,
  supplyCost = 0,
  lootItems = {},
  lootById = {},
  monsters = {},
  monstersByName = {},
  supplyItems = {},
  supplyById = {}
}

local function formatNumber(n)
  n = math.floor(tonumber(n) or 0)
  local neg = n < 0
  if neg then n = -n end
  local str = tostring(n)
  local formatted = str:reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")
  return neg and ('-' .. formatted) or formatted
end

local function formatCompact(n)
  n = tonumber(n) or 0
  local neg = n < 0
  if neg then n = -n end
  local out
  if n >= 1000000 then
    out = string.format('%.2fkk', n / 1000000)
  elseif n >= 10000 then
    out = string.format('%.1fk', n / 1000)
  else
    out = formatNumber(n)
  end
  return neg and ('-' .. out) or out
end

local function formatDuration(seconds)
  seconds = math.max(0, math.floor(tonumber(seconds) or 0))
  local h = math.floor(seconds / 3600)
  local m = math.floor((seconds % 3600) / 60)
  local s = seconds % 60
  return string.format('%02d:%02d:%02d', h, m, s)
end

local function getEffectiveElapsed()
  local e = state.elapsed or 0
  if state.running and state.lastSyncClock > 0 then
    e = e + math.max(0, os.time() - state.lastSyncClock)
  end
  return e
end

local function expForLevel(level)
  return math.floor((50 / 3) * (level * level * level - 6 * level * level + 17 * level - 12))
end

local function formatNextLevelEta(xpPerHour)
  if not xpPerHour or xpPerHour <= 0 then
    return '--'
  end
  local player = g_game.getLocalPlayer()
  if not player then
    return '--'
  end
  local lvl = player:getLevel()
  local curExp = player:getExperience()
  local nextExp = expForLevel(lvl + 1)
  local remaining = math.max(0, nextExp - curExp)
  if remaining <= 0 then
    return '0m'
  end
  local hours = remaining / xpPerHour
  local totalMinutes = math.ceil(hours * 60)
  if totalMinutes < 60 then
    return string.format('%dm', totalMinutes)
  end
  local h = math.floor(totalMinutes / 60)
  local m = totalMinutes % 60
  if h >= 100 then
    return string.format('%dh', h)
  end
  return string.format('%dh %dm', h, m)
end

local function sendPayload(tbl)
  if not g_game.isOnline() then
    return
  end
  local protocolGame = g_game.getProtocolGame()
  if protocolGame then
    protocolGame:sendExtendedOpcode(OPCODE_HUNT_ANALYSER, json.encode(tbl))
  end
end

local function setStatRow(rowId, labelText, valueText, valueColor)
  if not contentsPanel then return end
  local panelSummary = contentsPanel:getChildById('tabContent'):getChildById('panelSummary')
  if not panelSummary then return end
  local summaryScroll = panelSummary:getChildById('summaryScroll') or panelSummary
  local row = summaryScroll:getChildById(rowId)
  if not row then return end
  local lbl = row:getChildById('label')
  local val = row:getChildById('value')
  if lbl then
    lbl:setText(labelText)
  end
  if val then
    val:setText(valueText)
    if valueColor then
      val:setColor(valueColor)
    end
  end
end

local function updateTabButtons()
  if not contentsPanel then return end
  local tabBar = contentsPanel:getChildById('tabBar')
  local map = {
    summary = 'tabSummaryBtn',
    drops = 'tabDropsBtn',
    mobs = 'tabMobsBtn',
    supplies = 'tabSuppliesBtn'
  }
  for key, btnId in pairs(map) do
    local btn = tabBar:getChildById(btnId)
    if btn then
      btn:setOn(currentTab == key)
    end
  end

  local content = contentsPanel:getChildById('tabContent')
  content:getChildById('panelSummary'):setVisible(currentTab == 'summary')
  content:getChildById('panelDrops'):setVisible(currentTab == 'drops')
  content:getChildById('panelMobs'):setVisible(currentTab == 'mobs')
  content:getChildById('panelSupplies'):setVisible(currentTab == 'supplies')
end

local function renderHeader()
  if not contentsPanel then return end
  local statusBar = contentsPanel:getChildById('statusBar')
  local statusLabel = statusBar:getChildById('statusLabel')
  local timerLabel = statusBar:getChildById('timerLabel')

  if state.running then
    statusLabel:setText(tr('Ativo'))
    statusLabel:setColor('#4ade80')
  else
    statusLabel:setText(tr('Pausado'))
    statusLabel:setColor('#fbbf24')
  end

  timerLabel:setText(formatDuration(getEffectiveElapsed()))

  local controlsBar = contentsPanel:getChildById('controlsBar')
  local startBtn = controlsBar:getChildById('startBtn')
  local pauseBtn = controlsBar:getChildById('pauseBtn')
  if startBtn then startBtn:setEnabled(not state.running) end
  if pauseBtn then pauseBtn:setEnabled(state.running) end
end

local function renderSummary()
  if not contentsPanel then return end
  local elapsed = getEffectiveElapsed()
  local hours = elapsed / 3600

  local xpPerHour = hours > 0 and (state.xpGained / hours) or 0
  local killsPerHour = hours > 0 and (state.kills / hours) or 0
  local lootPerHour = hours > 0 and (state.lootValue / hours) or 0
  local profit = state.lootValue - state.supplyCost
  local profitPerHour = hours > 0 and (profit / hours) or 0

  setStatRow('rowXp', 'XP Ganha:', formatCompact(state.xpGained), '#93c5fd')
  setStatRow('rowXpHour', 'XP / hora:', formatCompact(xpPerHour) .. '/h', '#93c5fd')
  setStatRow('rowNextLvl', 'Prox. Level:', formatNextLevelEta(xpPerHour), '#e6e8eb')

  setStatRow('rowKills', 'Monstros:', formatNumber(state.kills), '#fbbf24')
  setStatRow('rowKillsHour', 'Kills / hora:', formatCompact(killsPerHour) .. '/h', '#fbbf24')

  setStatRow('rowLoot', 'Loot (NPC):', formatCompact(state.lootValue) .. ' gp', '#facc15')
  setStatRow('rowLootHour', 'Loot / hora:', formatCompact(lootPerHour) .. ' gp/h', '#facc15')
  setStatRow('rowSupplies', 'Gastos:', formatCompact(state.supplyCost) .. ' gp', '#f87171')

  local profitColor = profit >= 0 and '#4ade80' or '#f87171'
  local profitPrefix = profit > 0 and '+' or ''
  setStatRow('rowProfit', 'Profit:', profitPrefix .. formatCompact(profit) .. ' gp', profitColor)
  setStatRow('rowProfitHour', 'Profit / hora:', profitPrefix .. formatCompact(profitPerHour) .. ' gp/h', profitColor)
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

local function hideDropsFeedback()
  if feedbackEvent then
    removeEvent(feedbackEvent)
    feedbackEvent = nil
  end
  if not contentsPanel then return end
  local panelDrops = contentsPanel:getChildById('tabContent'):getChildById('panelDrops')
  local fb = panelDrops and panelDrops:getChildById('dropsFeedback')
  if fb then
    fb:setText('')
    fb:setHeight(0)
    fb:setMarginTop(0)
    fb:setVisible(false)
  end
end

local function showDropsFeedback(text, isOk)
  if not contentsPanel or type(text) ~= 'string' or text == '' then return end
  local panelDrops = contentsPanel:getChildById('tabContent'):getChildById('panelDrops')
  local fb = panelDrops and panelDrops:getChildById('dropsFeedback')
  if not fb then return end

  if feedbackEvent then
    removeEvent(feedbackEvent)
    feedbackEvent = nil
  end

  fb:setText(text)
  fb:setColor(isOk and '#4ade80' or '#fca5a5')
  fb:setBorderColor(isOk and '#22c55e' or '#ef4444')
  fb:setMarginTop(4)
  fb:setHeight(18)
  fb:setVisible(true)

  feedbackEvent = scheduleEvent(function()
    feedbackEvent = nil
    hideDropsFeedback()
  end, 4000)
end

local function triggerAutoLootAction(entry, actionMode)
  local al = modules.game_autoloot
  if not al or not g_game.isOnline() then return end

  local itemId = tonumber(entry and entry.id)
  if not itemId or itemId <= 0 then return end

  pendingAutoLoot[itemId] = true
  pendingAutoLootFeedback = true

  if actionMode == 'add' and al.addItem then
    al.addItem(itemId)
  elseif actionMode == 'remove' and al.removeItem then
    al.removeItem(itemId)
  elseif al.toggleItem then
    al.toggleItem(itemId)
  end

  scheduleEvent(function()
    if pendingAutoLoot[itemId] then
      pendingAutoLoot[itemId] = nil
      if huntWindow and not huntWindow:isDestroyed() and huntWindow:isVisible() and currentTab == 'drops' then
        renderDropsTab()
      end
    end
  end, 3000)

  if currentTab == 'drops' then
    renderDropsTab()
  end
end

local function openDropContextMenu(entry, mousePos)
  local al = modules.game_autoloot
  local inAutoLoot = al and al.hasItem and al.hasItem(entry.id) or false
  local isCoin = al and al.isCoinItem and al.isCoinItem(entry.id) or false

  local menu = g_ui.createWidget('PopupMenu')
  menu:setGameMenu(true)

  if inAutoLoot then
    local label = isCoin and tr('Desativar Moedas no AutoLoot') or tr('Remover do Autoloot')
    menu:addOption(label, function()
      triggerAutoLootAction(entry, 'remove')
    end)
  else
    local label = isCoin and tr('Ativar Moedas no AutoLoot') or tr('Adicionar ao Autoloot')
    menu:addOption(label, function()
      triggerAutoLootAction(entry, 'add')
    end)
  end

  if al and al.show then
    menu:addSeparator()
    menu:addOption(tr('Abrir janela do AutoLoot'), function()
      al.show(false)
    end)
  end

  menu:display(mousePos)
end

local function configureDropRow(row, entry, al)
  local cid = entry.clientId or entry.id
  if row._cid ~= cid then
    row._cid = cid
    row:getChildById('itemIcon'):setItemId(cid)
  end
  local nameText = string.format('%dx %s', entry.count or 0, entry.name or ('ID ' .. tostring(entry.id)))
  if row._nameText ~= nameText then
    row._nameText = nameText
    row:getChildById('itemName'):setText(nameText)
  end

  local unit = tonumber(entry.unitPrice) or 0
  local total = tonumber(entry.totalValue) or 0
  local subText, subColor
  if unit > 0 then
    subText = string.format('%s gp/un | %s gp', formatNumber(unit), formatCompact(total))
    subColor = '#facc15'
  else
    subText = 'Sem preco NPC'
    subColor = '#6b7280'
  end
  if row._subText ~= subText then
    row._subText = subText
    local sub = row:getChildById('itemSub')
    sub:setText(subText)
    sub:setColor(subColor)
  end

  local inAutoLoot = al and al.hasItem and al.hasItem(entry.id) or false
  local isCoin = al and al.isCoinItem and al.isCoinItem(entry.id) or false
  local isPending = pendingAutoLoot[entry.id] == true
  row._entry = entry
  row._inAutoLoot = inAutoLoot

  local stateTag = (inAutoLoot and '1' or '0') .. (isCoin and '1' or '0') .. (isPending and '1' or '0')
  if row._stateTag ~= stateTag then
    row._stateTag = stateTag
    if inAutoLoot then
      row:setBackgroundColor('#14261c')
      row:setBorderColor('#22c55e')
      row:setTooltip(isCoin and tr('Coleta de moedas ativa no AutoLoot (clique direito para opcoes)') or tr('Item ja esta no AutoLoot (clique direito para opcoes)'))
    else
      row:setBackgroundColor('#1a1c20')
      row:setBorderColor('#2a2e35')
      row:setTooltip(isCoin and tr('Coleta de moedas desativada (clique em + ou botao direito)') or tr('Clique em + ou botao direito para adicionar ao AutoLoot'))
    end

    local btn = row:getChildById('autolootBtn')
    if btn then
      if isPending then
        btn:setText('...')
        btn:setColor('#fbbf24')
        btn:setEnabled(false)
        btn:setTooltip(tr('Atualizando AutoLoot...'))
      elseif inAutoLoot then
        btn:setText('OK')
        btn:setColor('#4ade80')
        btn:setEnabled(true)
        btn:setTooltip(isCoin and tr('Moedas ativas no AutoLoot (clique para desativar)') or tr('No AutoLoot (clique para remover)'))
      else
        btn:setText('+')
        btn:setColor('#93c5fd')
        btn:setEnabled(true)
        btn:setTooltip(isCoin and tr('Ativar coleta de moedas no AutoLoot') or tr('Adicionar ao AutoLoot'))
      end
    end
  end

  if not row._hooksAttached then
    row._hooksAttached = true
    local btn = row:getChildById('autolootBtn')
    if btn then
      btn.onClick = function()
        if row._entry then
          triggerAutoLootAction(row._entry, row._inAutoLoot and 'remove' or 'add')
        end
      end
      btn.onMouseRelease = function(self, mousePos, mouseButton)
        if mouseButton == MouseRightButton and row._entry and self:containsPoint(mousePos) then
          openDropContextMenu(row._entry, mousePos)
          return true
        end
        return false
      end
    end
    row.onMouseRelease = function(self, mousePos, mouseButton)
      if mouseButton == MouseRightButton and row._entry and self:containsPoint(mousePos) then
        openDropContextMenu(row._entry, mousePos)
        return true
      end
      return false
    end
  end
end

local function renderDropsTab()
  if not contentsPanel then return end
  local panelDrops = contentsPanel:getChildById('tabContent'):getChildById('panelDrops')
  local scroll = panelDrops:getChildById('dropsScroll')
  local scrollBar = panelDrops:getChildById('dropsScrollBar')
  local al = modules.game_autoloot
  local n = #state.lootItems

  if n > 0 and scroll._isListMode and scroll:getChildCount() == n then
    for i = 1, n do
      local row = scroll:getChildByIndex(i)
      if row and not row:isDestroyed() then
        configureDropRow(row, state.lootItems[i], al)
      end
    end
    return
  end

  preserveScrollDuring(scroll, scrollBar, function()
    scroll:destroyChildren()
    if n == 0 then
      scroll._isListMode = false
      local empty = g_ui.createWidget('Label', scroll)
      empty:setText(tr('Nenhum drop registrado.'))
      empty:setColor('#9aa4b2')
      empty:setFont('verdana-11px-rounded')
      return
    end
    scroll._isListMode = true
    for i = 1, n do
      local row = g_ui.createWidget('HuntDropRow', scroll)
      configureDropRow(row, state.lootItems[i], al)
    end
  end)
end

local function renderMobsTab()
  if not contentsPanel then return end
  local panelMobs = contentsPanel:getChildById('tabContent'):getChildById('panelMobs')
  local scroll = panelMobs:getChildById('mobsScroll')
  local scrollBar = panelMobs:getChildById('mobsScrollBar')
  local n = #state.monsters

  if n > 0 and scroll._isListMode and scroll:getChildCount() == n then
    for i = 1, n do
      local entry = state.monsters[i]
      local row = scroll:getChildByIndex(i)
      if row and not row:isDestroyed() then
        local mName = entry.name or 'Monster'
        local mCnt = formatNumber(entry.count or 0) .. 'x'
        if row._mName ~= mName then
          row._mName = mName
          row:getChildById('mobName'):setText(mName)
        end
        if row._mCnt ~= mCnt then
          row._mCnt = mCnt
          row:getChildById('mobCount'):setText(mCnt)
        end
      end
    end
    return
  end

  preserveScrollDuring(scroll, scrollBar, function()
    scroll:destroyChildren()
    if n == 0 then
      scroll._isListMode = false
      local empty = g_ui.createWidget('Label', scroll)
      empty:setText(tr('Nenhum monstro abatido.'))
      empty:setColor('#9aa4b2')
      empty:setFont('verdana-11px-rounded')
      return
    end
    scroll._isListMode = true
    for i = 1, n do
      local entry = state.monsters[i]
      local row = g_ui.createWidget('HuntMonsterRow', scroll)
      row._mName = entry.name or 'Monster'
      row._mCnt = formatNumber(entry.count or 0) .. 'x'
      row:getChildById('mobName'):setText(row._mName)
      row:getChildById('mobCount'):setText(row._mCnt)
    end
  end)
end

local function renderSuppliesTab()
  if not contentsPanel then return end
  local panelSupplies = contentsPanel:getChildById('tabContent'):getChildById('panelSupplies')
  local scroll = panelSupplies:getChildById('suppliesScroll')
  local scrollBar = panelSupplies:getChildById('suppliesScrollBar')
  local n = #state.supplyItems

  if n > 0 and scroll._isListMode and scroll:getChildCount() == n then
    for i = 1, n do
      local entry = state.supplyItems[i]
      local row = scroll:getChildByIndex(i)
      if row and not row:isDestroyed() then
        local cid = entry.clientId or entry.id
        if row._cid ~= cid then
          row._cid = cid
          row:getChildById('itemIcon'):setItemId(cid)
        end
        local nameText = string.format('%dx %s', entry.count or 0, entry.name or ('ID ' .. tostring(entry.id)))
        if row._nameText ~= nameText then
          row._nameText = nameText
          row:getChildById('itemName'):setText(nameText)
        end
        local unit = tonumber(entry.unitCost) or 0
        local total = tonumber(entry.totalCost) or 0
        local subText = string.format('%s gp/un | -%s gp', formatNumber(unit), formatCompact(total))
        if row._subText ~= subText then
          row._subText = subText
          local sub = row:getChildById('itemSub')
          sub:setText(subText)
          sub:setColor('#f87171')
        end
      end
    end
    return
  end

  preserveScrollDuring(scroll, scrollBar, function()
    scroll:destroyChildren()
    if n == 0 then
      scroll._isListMode = false
      local empty = g_ui.createWidget('Label', scroll)
      empty:setText(tr('Nenhum gasto registrado.'))
      empty:setColor('#9aa4b2')
      empty:setFont('verdana-11px-rounded')
      return
    end
    scroll._isListMode = true
    for i = 1, n do
      local entry = state.supplyItems[i]
      local row = g_ui.createWidget('HuntItemRow', scroll)
      row._cid = entry.clientId or entry.id
      row._nameText = string.format('%dx %s', entry.count or 0, entry.name or ('ID ' .. tostring(entry.id)))
      local unit = tonumber(entry.unitCost) or 0
      local total = tonumber(entry.totalCost) or 0
      row._subText = string.format('%s gp/un | -%s gp', formatNumber(unit), formatCompact(total))
      row:getChildById('itemIcon'):setItemId(row._cid)
      row:getChildById('itemName'):setText(row._nameText)
      local sub = row:getChildById('itemSub')
      sub:setText(row._subText)
      sub:setColor('#f87171')
    end
  end)
end

local function renderAll()
  renderHeader()
  updateTabButtons()
  if currentTab == 'summary' then
    renderSummary()
  elseif currentTab == 'drops' then
    renderDropsTab()
  elseif currentTab == 'mobs' then
    renderMobsTab()
  elseif currentTab == 'supplies' then
    renderSuppliesTab()
  end
end

local function rebuildSortedLists()
  state.lootItems = {}
  for _, v in pairs(state.lootById) do
    state.lootItems[#state.lootItems + 1] = v
  end
  table.sort(state.lootItems, function(a, b)
    if (a.totalValue or 0) ~= (b.totalValue or 0) then
      return (a.totalValue or 0) > (b.totalValue or 0)
    end
    return (a.name or '') < (b.name or '')
  end)

  state.monsters = {}
  for _, v in pairs(state.monstersByName) do
    state.monsters[#state.monsters + 1] = v
  end
  table.sort(state.monsters, function(a, b)
    if (a.count or 0) ~= (b.count or 0) then
      return (a.count or 0) > (b.count or 0)
    end
    return (a.name or '') < (b.name or '')
  end)

  state.supplyItems = {}
  for _, v in pairs(state.supplyById) do
    state.supplyItems[#state.supplyItems + 1] = v
  end
  table.sort(state.supplyItems, function(a, b)
    if (a.totalCost or 0) ~= (b.totalCost or 0) then
      return (a.totalCost or 0) > (b.totalCost or 0)
    end
    return (a.name or '') < (b.name or '')
  end)
end

local function handleDecodedMessage(data)
  if type(data) ~= 'table' or not data.action then
    return
  end

  if data.action == 'state' then
    state.running = data.running == true
    state.elapsed = tonumber(data.elapsed) or 0
    state.lastSyncClock = os.time()
    state.kills = tonumber(data.kills) or 0
    state.xpGained = tonumber(data.xpGained) or 0
    state.lootValue = tonumber(data.lootValue) or 0
    state.supplyCost = tonumber(data.supplyCost) or 0

    state.lootById = {}
    for _, item in ipairs(data.lootItems or {}) do
      state.lootById[item.id] = item
    end

    state.monstersByName = {}
    for _, mob in ipairs(data.monsters or {}) do
      state.monstersByName[mob.name] = mob
    end

    state.supplyById = {}
    for _, sup in ipairs(data.supplyItems or {}) do
      state.supplyById[sup.id] = sup
    end

    if huntWindow and huntWindow:isVisible() then
      renderDirty = false
      rebuildSortedLists()
      renderAll()
    else
      renderDirty = true
    end
  elseif data.action == 'update' then
    state.running = data.running == true
    state.elapsed = tonumber(data.elapsed) or state.elapsed
    state.lastSyncClock = os.time()
    state.kills = tonumber(data.kills) or state.kills
    state.xpGained = tonumber(data.xpGained) or state.xpGained
    state.lootValue = tonumber(data.lootValue) or state.lootValue
    state.supplyCost = tonumber(data.supplyCost) or state.supplyCost

    if data.monstersDelta then
      for _, mob in ipairs(data.monstersDelta) do
        if mob and mob.name then
          state.monstersByName[mob.name] = mob
        end
      end
    elseif data.monster and data.monster.name then
      state.monstersByName[data.monster.name] = data.monster
    end
    if data.lootDelta then
      for _, item in ipairs(data.lootDelta) do
        state.lootById[item.id] = item
      end
    end
    if data.supplyDelta then
      for _, sup in ipairs(data.supplyDelta) do
        state.supplyById[sup.id] = sup
      end
    end

    if not huntWindow or not huntWindow:isVisible() then
      renderDirty = true
      return
    end
    if not renderDebounceEvent then
      renderDebounceEvent = scheduleEvent(function()
        renderDebounceEvent = nil
        if huntWindow and not huntWindow:isDestroyed() and huntWindow:isVisible() then
          rebuildSortedLists()
          renderAll()
        else
          renderDirty = true
        end
      end, 180)
    end
  end
end

local function onExtendedOpcode(protocol, opcode, buffer)
  if opcode ~= OPCODE_HUNT_ANALYSER or type(buffer) ~= 'string' or buffer == '' then
    return
  end

  local fullBuffer = buffer
  if buffer:sub(1, 2) == 'C|' then
    local now = g_clock.millis()
    for k, v in pairs(chunkBuffers) do
      if v.createdAt and (now - v.createdAt) > 15000 then
        chunkBuffers[k] = nil
      end
    end
    local seq, idx, total, chunk = buffer:match('^C|(%d+)|(%d+)|(%d+)|(.*)$')
    if not seq then
      return
    end
    seq = tonumber(seq)
    idx = tonumber(idx)
    total = tonumber(total)
    local entry = chunkBuffers[seq]
    if not entry then
      entry = { total = total, parts = {}, received = 0, createdAt = now }
      chunkBuffers[seq] = entry
    end
    if not entry.parts[idx] then
      entry.parts[idx] = chunk
      entry.received = entry.received + 1
    end
    if entry.received < entry.total then
      return
    end
    local merged = {}
    for i = 1, entry.total do
      merged[#merged + 1] = entry.parts[i] or ''
    end
    chunkBuffers[seq] = nil
    fullBuffer = table.concat(merged)
  end

  local ok, data = pcall(json.decode, fullBuffer)
  if ok and type(data) == 'table' then
    handleDecodedMessage(utf8ToLatin1(data))
  end
end

local function onTick()
  if state.running and huntWindow and huntWindow:isVisible() then
    renderHeader()
    if currentTab == 'summary' then
      renderSummary()
    end
  end
end

local function onAutoLootStateChanged(alState)
  pendingAutoLoot = {}
  if pendingAutoLootFeedback then
    pendingAutoLootFeedback = false
    if alState and type(alState.feedback) == 'string' and alState.feedback ~= '' then
      local isOk = alState.ok ~= false
      showDropsFeedback(alState.feedback, isOk)
      if modules.game_textmessage then
        if isOk then
          modules.game_textmessage.displayStatusMessage(alState.feedback)
        else
          modules.game_textmessage.displayFailureMessage(alState.feedback)
        end
      end
    end
  end

  if huntWindow and huntWindow:isVisible() and currentTab == 'drops' then
    renderDropsTab()
  end
end

local function ensureAutoLootListener()
  if modules.game_autoloot and modules.game_autoloot.registerListener then
    modules.game_autoloot.registerListener('game_huntanalyser', onAutoLootStateChanged)
  end
end

local function onGameStart()
  chunkBuffers = {}
  pendingAutoLoot = {}
  pendingAutoLootFeedback = false
  hideDropsFeedback()
  ensureAutoLootListener()
  sendPayload({ action = 'hello' })
  if modules.game_autoloot and modules.game_autoloot.isStateLoaded and not modules.game_autoloot.isStateLoaded() then
    modules.game_autoloot.syncState()
  end
end

local function onGameEnd()
  chunkBuffers = {}
  pendingAutoLoot = {}
  pendingAutoLootFeedback = false
  hideDropsFeedback()
  state.running = false
  state.elapsed = 0
  state.lastSyncClock = 0
  state.kills = 0
  state.xpGained = 0
  state.lootValue = 0
  state.supplyCost = 0
  state.lootById = {}
  state.monstersByName = {}
  state.supplyById = {}
  rebuildSortedLists()
  renderAll()
end

function init()
  ProtocolGame.registerExtendedOpcode(OPCODE_HUNT_ANALYSER, onExtendedOpcode)
  connect(g_game, { onGameStart = onGameStart, onGameEnd = onGameEnd })
  ensureAutoLootListener()

  topMenuButton = modules.client_topmenu.addRightGameToggleButton('huntAnalyserButton',
    tr('Hunt Analyser'), '/images/options/analyzers', toggle, false, 7)
  if topMenuButton then
    topMenuButton:setOn(false)
    topMenuButton:show()
  end
  if modules.game_mainpanel and modules.game_mainpanel.refreshButtonsLayout then
    modules.game_mainpanel.refreshButtonsLayout()
  end

  huntWindow = g_ui.loadUI('huntanalyser', modules.game_interface.getRightPanel())
  huntWindow:setup()
  huntWindow:close()

  contentsPanel = huntWindow:getChildById('contentsPanel')

  tickEvent = cycleEvent(onTick, 1000)

  if g_game.isOnline() then
    onGameStart()
  else
    renderAll()
  end
end

function terminate()
  if renderDebounceEvent then
    removeEvent(renderDebounceEvent)
    renderDebounceEvent = nil
  end
  if tickEvent then
    removeEvent(tickEvent)
    tickEvent = nil
  end
  if feedbackEvent then
    removeEvent(feedbackEvent)
    feedbackEvent = nil
  end
  if modules.game_autoloot and modules.game_autoloot.unregisterListener then
    modules.game_autoloot.unregisterListener('game_huntanalyser')
  end
  disconnect(g_game, { onGameStart = onGameStart, onGameEnd = onGameEnd })
  ProtocolGame.unregisterExtendedOpcode(OPCODE_HUNT_ANALYSER)

  if huntWindow then
    huntWindow:destroy()
    huntWindow = nil
  end
  if topMenuButton then
    topMenuButton:destroy()
    topMenuButton = nil
  end
end

function onMiniWindowClose()
  if topMenuButton then
    topMenuButton:setOn(false)
  end
end

function toggle()
  if not huntWindow or not topMenuButton then return end
  if huntWindow:isVisible() then
    huntWindow:close()
    topMenuButton:setOn(false)
  else
    huntWindow:ensureVisibleParent()
    huntWindow:open()
    if huntWindow:isOn() and huntWindow.maximize then
      huntWindow:maximize(true)
    end
    topMenuButton:setOn(huntWindow:isVisible())
    ensureAutoLootListener()
    sendPayload({ action = 'sync' })
    if modules.game_autoloot and modules.game_autoloot.isStateLoaded and not modules.game_autoloot.isStateLoaded() then
      modules.game_autoloot.syncState()
    end
    if renderDirty then
      renderDirty = false
      rebuildSortedLists()
    end
    renderAll()
  end
end

function selectTab(tabName)
  currentTab = tabName or 'summary'
  if currentTab == 'drops' and modules.game_autoloot and modules.game_autoloot.isStateLoaded and not modules.game_autoloot.isStateLoaded() then
    modules.game_autoloot.syncState()
  end
  if renderDirty then
    renderDirty = false
    rebuildSortedLists()
  end
  renderAll()
end

function startSession()
  sendPayload({ action = 'start' })
end

function pauseSession()
  sendPayload({ action = 'pause' })
end

function resetSession()
  sendPayload({ action = 'reset' })
end

function copyReport()
  local elapsed = getEffectiveElapsed()
  local hours = elapsed / 3600
  local xpHour = hours > 0 and (state.xpGained / hours) or 0
  local lootHour = hours > 0 and (state.lootValue / hours) or 0
  local profit = state.lootValue - state.supplyCost
  local profitHour = hours > 0 and (profit / hours) or 0

  local lines = {
    '=== Hunt Analyser ===',
    string.format('Tempo: %s | Monstros: %s', formatDuration(elapsed), formatNumber(state.kills)),
    string.format('XP: %s (%s/h)', formatNumber(state.xpGained), formatCompact(xpHour)),
    string.format('Loot (NPC): %s gp (%s gp/h)', formatNumber(state.lootValue), formatCompact(lootHour)),
    string.format('Gastos: %s gp', formatNumber(state.supplyCost)),
    string.format('Profit: %s%s gp (%s%s gp/h)', profit > 0 and '+' or '', formatNumber(profit), profit > 0 and '+' or '', formatCompact(profitHour))
  }
  if g_window and g_window.setClipboardText then
    g_window.setClipboardText(table.concat(lines, '\n'))
    if modules.game_textmessage then
      modules.game_textmessage.displayStatusMessage(tr('Resumo do Hunt Analyser copiado!'))
    end
  end
end
