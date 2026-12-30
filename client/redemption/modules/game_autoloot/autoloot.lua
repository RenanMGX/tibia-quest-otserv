local OPCODE_AUTOLOOT = 52
local COIN_ITEM_IDS = {
  [2148] = true, -- gold coin
  [2152] = true, -- platinum coin
  [2160] = true  -- crystal coin
}

local autoLootWindow = nil
local limitWindow = nil
local topMenuButton = nil
local currentState = nil
local cachedBackpack = nil
local cachedCategories = nil
local cachedSearchResults = nil
local cachedSearchQuery = ''
local loadingBackpack = false
local loadingCategories = false
local loadingSearch = false
local currentTab = 'list'
local currentCategoryIndex = 1
local editingLimitItemId = nil
local chunkBuffers = {}
local stateListeners = {}

local function notifyStateListeners()
  for _, cb in pairs(stateListeners) do
    if type(cb) == 'function' then
      local ok, err = pcall(cb, currentState)
      if not ok and g_logger and g_logger.error then
        g_logger.error('[AutoLoot] listener error: ' .. tostring(err))
      end
    end
  end
end

local function sendPayload(tbl)
  if not g_game.isOnline() then
    return
  end
  local protocolGame = g_game.getProtocolGame()
  if protocolGame then
    protocolGame:sendExtendedOpcode(OPCODE_AUTOLOOT, json.encode(tbl))
  end
end

local function getInListSet()
  local set = {}
  if currentState and currentState.items then
    for _, entry in ipairs(currentState.items) do
      if entry and entry.id then
        set[entry.id] = true
      end
    end
  end
  return set
end

local function handleDrop(self, draggedWidget, mousePos)
  if not draggedWidget then
    return false
  end

  local item = nil
  if draggedWidget.getItem then
    item = draggedWidget:getItem()
  end
  if not item and draggedWidget.currentDragThing and draggedWidget.currentDragThing.getId then
    item = draggedWidget.currentDragThing
  end
  if not item or not item.getId then
    return false
  end

  local clientId = item:getId()
  if clientId and clientId > 0 then
    sendPayload({ action = 'add', clientId = clientId })
    return true
  end
  return false
end

local function updateTabButtons()
  if not autoLootWindow then return end
  local tabBar = autoLootWindow:getChildById('tabBar')
  local map = {
    list = 'tabListBtn',
    search = 'tabSearchBtn',
    backpack = 'tabBackpackBtn',
    categories = 'tabCategoriesBtn',
    settings = 'tabSettingsBtn'
  }
  for key, btnId in pairs(map) do
    local btn = tabBar:getChildById(btnId)
    if btn then
      btn:setOn(currentTab == key)
    end
  end

  local content = autoLootWindow:getChildById('tabContent')
  content:getChildById('panelList'):setVisible(currentTab == 'list')
  content:getChildById('panelSearch'):setVisible(currentTab == 'search')
  content:getChildById('panelBackpack'):setVisible(currentTab == 'backpack')
  content:getChildById('panelCategories'):setVisible(currentTab == 'categories')
  content:getChildById('panelSettings'):setVisible(currentTab == 'settings')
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

local function renderListTab()
  if not autoLootWindow then return end
  local panel = autoLootWindow:getChildById('tabContent'):getChildById('panelList')
  local scroll = panel:getChildById('listScroll')
  local sb = panel:getChildById('listScrollBar')
  preserveScrollDuring(scroll, sb, function()
    scroll:destroyChildren()

  if not currentState then
    local loading = g_ui.createWidget('Label', scroll)
    loading:setText('Carregando sua lista do servidor...')
    loading:setColor('#93c5fd')
    loading:setMarginTop(12)
    return
  end

  local items = currentState.items or {}
  if #items == 0 then
    local empty = g_ui.createWidget('Label', scroll)
    empty:setText('Sua lista esta vazia. Arraste um item acima ou use as abas Backpack / Categorias.')
    empty:setColor('#9aa4b2')
    empty:setMarginTop(12)
    return
  end

  for _, entry in ipairs(items) do
    local row = g_ui.createWidget('AutoLootRow', scroll)
    local icon = row:getChildById('itemIcon')
    icon:setItemId(entry.clientId or entry.id)

    row:getChildById('itemName'):setText(entry.name or ('ID ' .. tostring(entry.id)))
    local lim = tonumber(entry.limit) or 0
    local limText = lim > 0 and string.format('Na bag: %d | Max: %d', tonumber(entry.count) or 0, lim) or string.format('Na bag: %d | Sem limite', tonumber(entry.count) or 0)
    local sub = row:getChildById('itemSub')
    sub:setText(limText)
    sub:setColor(lim > 0 and '#fbbf24' or '#9aa4b2')

    local actions = row:getChildById('actionPanel')
    local limitBtn = actions:getChildById('limitBtn')
    limitBtn.onClick = function()
      modules.game_autoloot.openLimitWindow(entry)
    end

    local removeBtn = actions:getChildById('actionBtn')
    removeBtn:setText('Remover')
    removeBtn:setEnabled(true)
    removeBtn.onClick = function()
      removeBtn:setEnabled(false)
      sendPayload({ action = 'remove', itemId = entry.id })
    end
  end
  end)
end

local function renderSearchTab()
  if not autoLootWindow then return end
  local panel = autoLootWindow:getChildById('tabContent'):getChildById('panelSearch')
  local scroll = panel:getChildById('searchScroll')
  local sb = panel:getChildById('searchScrollBar')
  preserveScrollDuring(scroll, sb, function()
    scroll:destroyChildren()

  if loadingSearch then
    local loading = g_ui.createWidget('Label', scroll)
    loading:setText('Pesquisando itens no servidor...')
    loading:setColor('#93c5fd')
    loading:setMarginTop(12)
    return
  end

  if cachedSearchResults == nil then
    local hint = g_ui.createWidget('Label', scroll)
    hint:setText('Digite o nome (ex: magic plate armor) ou ID (ex: 2472) acima e pesquise.')
    hint:setColor('#9aa4b2')
    hint:setMarginTop(12)
    return
  end

  if #cachedSearchResults == 0 then
    local empty = g_ui.createWidget('Label', scroll)
    empty:setText('Nenhum item encontrado para "' .. tostring(cachedSearchQuery) .. '".')
    empty:setColor('#fca5a5')
    empty:setMarginTop(12)
    return
  end

  local inList = getInListSet()
  for _, entry in ipairs(cachedSearchResults) do
    local isInList = inList[entry.id] == true
    local row = g_ui.createWidget('AutoLootRow', scroll)
    row:getChildById('itemIcon'):setItemId(entry.clientId or entry.id)
    row:getChildById('itemName'):setText(entry.name or ('ID ' .. tostring(entry.id)))
    row:getChildById('itemSub'):setText(isInList and ('ID: ' .. tostring(entry.id) .. ' | Ja esta na lista') or ('ID: ' .. tostring(entry.id)))

    local actions = row:getChildById('actionPanel')
    actions:getChildById('limitBtn'):setVisible(false)
    local btn = actions:getChildById('actionBtn')
    if isInList then
      btn:setText('Na Lista')
      btn:setEnabled(false)
    else
      btn:setText('+ Adicionar')
      btn:setEnabled(true)
      btn.onClick = function()
        btn:setEnabled(false)
        sendPayload({ action = 'add', itemId = entry.id })
      end
    end
  end
  end)
end

local function renderBackpackTab()
  if not autoLootWindow then return end
  local panel = autoLootWindow:getChildById('tabContent'):getChildById('panelBackpack')
  local scroll = panel:getChildById('bpScroll')
  local sb = panel:getChildById('bpScrollBar')
  preserveScrollDuring(scroll, sb, function()
    scroll:destroyChildren()

  if loadingBackpack and not cachedBackpack then
    local loading = g_ui.createWidget('Label', scroll)
    loading:setText('Carregando itens da sua backpack...')
    loading:setColor('#93c5fd')
    loading:setMarginTop(12)
    return
  end

  local inList = getInListSet()
  local bp = {}
  for _, entry in ipairs(cachedBackpack or {}) do
    if entry and entry.id and not inList[entry.id] then
      bp[#bp + 1] = entry
    end
  end

  if #bp == 0 then
    local empty = g_ui.createWidget('Label', scroll)
    empty:setText('Nenhum item novo encontrado na sua backpack.')
    empty:setColor('#9aa4b2')
    empty:setMarginTop(12)
    return
  end

  for _, entry in ipairs(bp) do
    local row = g_ui.createWidget('AutoLootRow', scroll)
    row:getChildById('itemIcon'):setItemId(entry.clientId or entry.id)
    row:getChildById('itemName'):setText(entry.name or ('ID ' .. tostring(entry.id)))
    row:getChildById('itemSub'):setText('ID: ' .. tostring(entry.id))

    local actions = row:getChildById('actionPanel')
    actions:getChildById('limitBtn'):setVisible(false)
    local addBtn = actions:getChildById('actionBtn')
    addBtn:setText('+ Adicionar')
    addBtn:setEnabled(true)
    addBtn.onClick = function()
      addBtn:setEnabled(false)
      sendPayload({ action = 'add', itemId = entry.id })
    end
  end
  end)
end

local function renderCategoriesTab(resetScroll)
  if not autoLootWindow then return end
  local panel = autoLootWindow:getChildById('tabContent'):getChildById('panelCategories')
  local sidebar = panel:getChildById('catSidebar')
  local scroll = panel:getChildById('catScroll')
  local sb = panel:getChildById('catScrollBar')
  local function rebuildCats()
    sidebar:destroyChildren()
    scroll:destroyChildren()

  local categories = cachedCategories or {}
  if #categories == 0 then
    local loading = g_ui.createWidget('Label', scroll)
    loading:setText(loadingCategories and 'Carregando categorias...' or 'Nenhuma categoria disponivel.')
    loading:setColor('#93c5fd')
    loading:setMarginTop(12)
    return
  end

  if currentCategoryIndex < 1 or currentCategoryIndex > #categories then
    currentCategoryIndex = 1
  end

  local inList = getInListSet()

  for idx, cat in ipairs(categories) do
    local btn = g_ui.createWidget('AutoLootCategoryButton', sidebar)
    btn:setText(cat.name)
    btn:setOn(idx == currentCategoryIndex)
    btn.onClick = function()
      currentCategoryIndex = idx
      renderCategoriesTab(true)
    end
  end

  local selectedCat = categories[currentCategoryIndex]
  for _, entry in ipairs(selectedCat.items or {}) do
    local isInList = inList[entry.id] == true
    local row = g_ui.createWidget('AutoLootRow', scroll)
    row:getChildById('itemIcon'):setItemId(entry.clientId or entry.id)
    row:getChildById('itemName'):setText(entry.name or ('ID ' .. tostring(entry.id)))
    row:getChildById('itemSub'):setText(isInList and 'Ja esta na sua lista' or ('ID: ' .. tostring(entry.id)))

    local actions = row:getChildById('actionPanel')
    actions:getChildById('limitBtn'):setVisible(false)
    local btn = actions:getChildById('actionBtn')
    if isInList then
      btn:setText('Na Lista')
      btn:setEnabled(false)
    else
      btn:setText('+ Adicionar')
      btn:setEnabled(true)
      btn.onClick = function()
        btn:setEnabled(false)
        sendPayload({ action = 'add', itemId = entry.id })
      end
    end
  end
  end

  if resetScroll then
    rebuildCats()
    if sb and not sb:isDestroyed() then sb:setValue(0) end
  else
    preserveScrollDuring(scroll, sb, rebuildCats)
  end
end

local function renderSettingsTab()
  if not autoLootWindow or not currentState then return end
  local panel = autoLootWindow:getChildById('tabContent'):getChildById('panelSettings')
  local function setBtnState(widget, active)
    if not widget then return end
    widget:setText(active and 'ATIVADO' or 'DESATIVADO')
    widget:setColor(active and '#6ee7b7' or '#fca5a5')
  end

  setBtnState(panel:recursiveGetChildById('toggleEnabledBtn'), currentState.enabled)
  setBtnState(panel:recursiveGetChildById('toggleGoldBtn'), currentState.gold)
  setBtnState(panel:recursiveGetChildById('toggleMsgBtn'), currentState.messages)
  setBtnState(panel:recursiveGetChildById('toggleEffectBtn'), currentState.effect)
end

local function renderActiveTab()
  if currentTab == 'list' then
    renderListTab()
  elseif currentTab == 'search' then
    renderSearchTab()
  elseif currentTab == 'backpack' then
    renderBackpackTab()
  elseif currentTab == 'categories' then
    renderCategoriesTab()
  elseif currentTab == 'settings' then
    renderSettingsTab()
  end
end

local function renderAll()
  if not autoLootWindow then return end

  if currentState then
    local topBar = autoLootWindow:getChildById('topInfoBar')
    local statusLbl = topBar:getChildById('statusLabel')
    local slotsLbl = topBar:getChildById('slotsLabel')

    statusLbl:setText('AutoLoot: ' .. (currentState.enabled and 'ATIVADO' or 'DESATIVADO') .. ' | Moedas: ' .. (currentState.gold and 'ON' or 'OFF'))
    statusLbl:setColor(currentState.enabled and '#6ee7b7' or '#fca5a5')
    slotsLbl:setText(string.format('Slots: %d/%d (%s)', tonumber(currentState.slots) or 0, tonumber(currentState.maxSlots) or 30, currentState.isPremium and 'Premium' or 'Free'))

    local fb = autoLootWindow:getChildById('feedbackLabel')
    if currentState.feedback and currentState.feedback ~= '' then
      fb:setText(currentState.feedback)
      fb:setColor(currentState.ok == false and '#fca5a5' or '#93c5fd')
    end
  end

  updateTabButtons()
  renderActiveTab()
end

local function requestBackpack()
  loadingBackpack = true
  sendPayload({ action = 'getBackpack' })
end

local function requestCategories()
  if cachedCategories or loadingCategories then
    return
  end
  loadingCategories = true
  sendPayload({ action = 'getCategories' })
end

local function handleDecodedMessage(data)
  if type(data) ~= 'table' then
    return
  end

  if data.action == 'open' then
    currentState = data.state
    if data.state and data.state.categories then
      cachedCategories = data.state.categories
      loadingCategories = false
    end
    if data.state and data.state.backpack then
      cachedBackpack = data.state.backpack
      loadingBackpack = false
    end
    show(true)
    renderAll()
    notifyStateListeners()
    if currentTab == 'backpack' then
      requestBackpack()
    elseif currentTab == 'categories' and not cachedCategories then
      requestCategories()
    end
  elseif data.action == 'state' then
    currentState = data
    if data.categories then
      cachedCategories = data.categories
      loadingCategories = false
    end
    if data.backpack then
      cachedBackpack = data.backpack
      loadingBackpack = false
    end
    renderAll()
    notifyStateListeners()
  elseif data.action == 'backpack' then
    cachedBackpack = data.backpack or {}
    loadingBackpack = false
    if currentTab == 'backpack' then
      renderBackpackTab()
    end
  elseif data.action == 'categories' then
    cachedCategories = data.categories or {}
    loadingCategories = false
    if currentTab == 'categories' then
      renderCategoriesTab()
    end
  elseif data.action == 'search' then
    cachedSearchQuery = tostring(data.query or '')
    cachedSearchResults = data.results or {}
    loadingSearch = false
    if currentTab == 'search' then
      renderSearchTab()
    end
  end
end

local function reassembleChunk(buffer)
  if type(buffer) ~= 'string' or buffer:sub(1, 2) ~= 'C|' then
    return buffer
  end

  local seqStr, idxStr, totalStr, part = buffer:match('^C|(%d+)|(%d+)|(%d+)|(.*)$')
  local seq = tonumber(seqStr)
  local idx = tonumber(idxStr)
  local total = tonumber(totalStr)
  if not seq or not idx or not total or total < 1 or idx < 1 or idx > total then
    return nil
  end

  local entry = chunkBuffers[seq]
  if not entry then
    local count = 0
    for _ in pairs(chunkBuffers) do count = count + 1 end
    if count >= 4 then
      chunkBuffers = {}
    end
    entry = { total = total, received = 0, parts = {} }
    chunkBuffers[seq] = entry
  end

  if entry.parts[idx] == nil then
    entry.parts[idx] = part
    entry.received = entry.received + 1
  end

  if entry.received >= entry.total then
    chunkBuffers[seq] = nil
    local assembled = table.concat(entry.parts, '')
    return assembled
  end

  return nil
end

local function onExtendedOpcode(protocol, opcode, buffer)
  if opcode ~= OPCODE_AUTOLOOT then
    return
  end

  local fullBuffer = reassembleChunk(buffer)
  if not fullBuffer then
    return
  end

  local ok, data = pcall(json.decode, fullBuffer)
  if not ok or type(data) ~= 'table' then
    return
  end

  handleDecodedMessage(utf8ToLatin1(data))
end

local function onGameStart()
  chunkBuffers = {}
  cachedBackpack = nil
  cachedCategories = nil
  cachedSearchResults = nil
  cachedSearchQuery = ''
  loadingBackpack = false
  loadingCategories = false
  loadingSearch = false
  sendPayload({ action = 'refresh' })
end

local function onGameEnd()
  hide()
  closeLimitWindow()
  currentState = nil
  cachedBackpack = nil
  cachedCategories = nil
  cachedSearchResults = nil
  cachedSearchQuery = ''
  loadingBackpack = false
  loadingCategories = false
  loadingSearch = false
  chunkBuffers = {}
  notifyStateListeners()
end

local function getSearchInput()
  if not autoLootWindow then
    return nil
  end
  local tabContent = autoLootWindow:getChildById('tabContent')
  local panelSearch = tabContent and tabContent:getChildById('panelSearch')
  local searchBar = panelSearch and panelSearch:getChildById('searchBar')
  return searchBar and searchBar:getChildById('searchInput') or nil
end

local function releaseTextInputFocus(window, editWidget)
  local wasFocused = editWidget and editWidget:isFocused()
  if window then
    window:setFocusable(false)
  end
  if wasFocused and modules.game_interface and modules.game_interface.getRootPanel then
    local gameRoot = modules.game_interface.getRootPanel()
    if gameRoot then
      gameRoot:focus()
    end
  end
end

local function attachTextInputFocus(window, editWidget)
  if not window or not editWidget then
    return
  end

  editWidget.onMousePress = function(self, mousePos, button)
    if button == MouseLeftButton or button == MouseTouch then
      window:setFocusable(true)
      self:focus()
    end
    return false
  end

  editWidget.onFocusChange = function(self, focused)
    if not focused then
      window:setFocusable(false)
    end
  end
end

function init()
  g_ui.importStyle('autoloot')
  ProtocolGame.registerExtendedOpcode(OPCODE_AUTOLOOT, onExtendedOpcode)
  connect(g_game, { onGameStart = onGameStart, onGameEnd = onGameEnd })

  local parent = rootWidget or g_ui.getRootWidget()
  autoLootWindow = g_ui.createWidget('AutoLootWindow', parent)
  autoLootWindow:hide()
  autoLootWindow.onFocusChange = function(self, focused)
    if not focused then
      self:setFocusable(false)
    end
  end

  local dropZone = autoLootWindow:getChildById('tabContent'):getChildById('panelList'):getChildById('dropZone')
  dropZone.onDrop = handleDrop
  autoLootWindow.onDrop = handleDrop

  local searchInput = getSearchInput()
  if searchInput then
    attachTextInputFocus(autoLootWindow, searchInput)
    searchInput.onKeyPress = function(self, keyCode, keyboardModifiers)
      if keyCode == KeyEnter or (KeyReturn and keyCode == KeyReturn) then
        modules.game_autoloot.performSearch()
        return true
      end
      return false
    end
  end

  limitWindow = g_ui.createWidget('AutoLootLimitWindow', parent)
  limitWindow:hide()
  limitWindow.onFocusChange = function(self, focused)
    if not focused then
      self:setFocusable(false)
    end
  end

  local limitInput = limitWindow:getChildById('limitInput')
  if limitInput then
    attachTextInputFocus(limitWindow, limitInput)
    limitInput.onKeyPress = function(self, keyCode, keyboardModifiers)
      if keyCode == KeyEnter or (KeyReturn and keyCode == KeyReturn) then
        modules.game_autoloot.saveLimitFromDialog()
        return true
      end
      return false
    end
  end

  if modules.client_topmenu and modules.client_topmenu.addRightGameToggleButton then
    local ok, btn = pcall(modules.client_topmenu.addRightGameToggleButton, 'autoLootButton', tr('AutoLoot'), '/images/options/button_autoloot', toggle, false, 6)
    if ok and btn then
      topMenuButton = btn
      topMenuButton:setOn(false)
    end
  end

  if g_game.isOnline() then
    onGameStart()
  end
end

function terminate()
  disconnect(g_game, { onGameStart = onGameStart, onGameEnd = onGameEnd })
  ProtocolGame.unregisterExtendedOpcode(OPCODE_AUTOLOOT)

  if topMenuButton then
    topMenuButton:destroy()
    topMenuButton = nil
  end
  if limitWindow then
    limitWindow:destroy()
    limitWindow = nil
  end
  if autoLootWindow then
    autoLootWindow:destroy()
    autoLootWindow = nil
  end
end

function show(skipRequest)
  if not autoLootWindow then return end
  autoLootWindow:show()
  autoLootWindow:raise()
  if topMenuButton then
    topMenuButton:setOn(true)
  end
  if not skipRequest then
    sendPayload({ action = 'open' })
    if currentTab == 'backpack' then
      requestBackpack()
    elseif currentTab == 'categories' and not cachedCategories then
      requestCategories()
    end
  end
  renderAll()
end

function hide()
  releaseTextInputFocus(autoLootWindow, getSearchInput())
  if autoLootWindow then
    autoLootWindow:hide()
  end
  if topMenuButton then
    topMenuButton:setOn(false)
  end
end

function toggle()
  if autoLootWindow and autoLootWindow:isVisible() then
    hide()
  else
    show(false)
  end
end

function selectTab(tabName)
  currentTab = tabName or 'list'
  if currentTab ~= 'search' then
    releaseTextInputFocus(autoLootWindow, getSearchInput())
  end
  updateTabButtons()
  if currentTab == 'search' then
    renderSearchTab()
  elseif currentTab == 'backpack' then
    requestBackpack()
    renderBackpackTab()
  elseif currentTab == 'categories' then
    if not cachedCategories then
      requestCategories()
    end
    renderCategoriesTab()
  else
    renderActiveTab()
  end
end

function performSearch()
  if not autoLootWindow then return end
  local searchInput = getSearchInput()
  local query = searchInput and searchInput:getText():trim() or ''
  if query == '' then
    cachedSearchResults = nil
    cachedSearchQuery = ''
    loadingSearch = false
    renderSearchTab()
    return
  end
  loadingSearch = true
  cachedSearchQuery = query
  renderSearchTab()
  sendPayload({ action = 'search', query = query })
end

function addBySearchInput()
  if not autoLootWindow then return end
  local searchInput = getSearchInput()
  local query = searchInput and searchInput:getText():trim() or ''
  if query == '' then
    return
  end
  sendPayload({ action = 'add', query = query })
end

function refresh()
  sendPayload({ action = 'refresh' })
  if currentTab == 'backpack' then
    requestBackpack()
  elseif currentTab == 'categories' and not cachedCategories then
    requestCategories()
  end
end

function clearAll()
  sendPayload({ action = 'clear' })
end

function toggleSetting(target)
  sendPayload({ action = 'toggle', target = target })
end

function addCurrentCategory()
  sendPayload({ action = 'addCategory', categoryIndex = currentCategoryIndex })
end

function openLimitWindow(entry)
  if not limitWindow or not entry then return end
  editingLimitItemId = entry.id
  limitWindow:getChildById('limitItemLabel'):setText('Item: ' .. tostring(entry.name or entry.id))
  local input = limitWindow:getChildById('limitInput')
  local lim = tonumber(entry.limit) or 0
  input:setText(lim > 0 and tostring(lim) or '')
  limitWindow:show()
  limitWindow:raise()
end

function closeLimitWindow()
  editingLimitItemId = nil
  local input = limitWindow and limitWindow:getChildById('limitInput') or nil
  releaseTextInputFocus(limitWindow, input)
  if limitWindow then
    limitWindow:hide()
  end
end

function saveLimitFromDialog()
  if not limitWindow or not editingLimitItemId then return end
  local val = tonumber(limitWindow:getChildById('limitInput'):getText()) or 0
  sendPayload({ action = 'setLimit', itemId = editingLimitItemId, limit = math.max(0, math.floor(val)) })
  closeLimitWindow()
end

function clearLimitFromDialog()
  if not editingLimitItemId then return end
  sendPayload({ action = 'setLimit', itemId = editingLimitItemId, limit = 0 })
  closeLimitWindow()
end

function isCoinItem(itemId)
  local id = tonumber(itemId)
  return id ~= nil and COIN_ITEM_IDS[id] == true
end

function isStateLoaded()
  return currentState ~= nil
end

function isGoldEnabled()
  return currentState ~= nil and currentState.gold == true
end

function hasItem(itemId)
  local id = tonumber(itemId)
  if not id or id <= 0 then
    return false
  end
  if COIN_ITEM_IDS[id] then
    return isGoldEnabled()
  end
  if currentState and currentState.items then
    for _, entry in ipairs(currentState.items) do
      if entry and tonumber(entry.id) == id then
        return true
      end
    end
  end
  return false
end

function addItem(itemId)
  local id = tonumber(itemId)
  if not id or id <= 0 or not g_game.isOnline() then
    return false
  end
  if COIN_ITEM_IDS[id] then
    if not isGoldEnabled() then
      sendPayload({ action = 'toggle', target = 'gold' })
    end
    return true
  end
  sendPayload({ action = 'add', itemId = id })
  return true
end

function removeItem(itemId)
  local id = tonumber(itemId)
  if not id or id <= 0 or not g_game.isOnline() then
    return false
  end
  if COIN_ITEM_IDS[id] then
    if isGoldEnabled() then
      sendPayload({ action = 'toggle', target = 'gold' })
    end
    return true
  end
  sendPayload({ action = 'remove', itemId = id })
  return true
end

function toggleItem(itemId)
  local id = tonumber(itemId)
  if not id or id <= 0 or not g_game.isOnline() then
    return false
  end
  if hasItem(id) then
    return removeItem(id)
  end
  return addItem(id)
end

function syncState()
  if g_game.isOnline() then
    sendPayload({ action = 'refresh' })
  end
end

function registerListener(id, cb)
  if id and type(cb) == 'function' then
    stateListeners[id] = cb
  end
end

function unregisterListener(id)
  if id then
    stateListeners[id] = nil
  end
end
