local OPCODE_AUTOLOOT = 52

local autoLootWindow = nil
local limitWindow = nil
local topMenuButton = nil
local currentState = nil
local currentTab = 'list'
local currentCategoryIndex = 1
local editingLimitItemId = nil

local function sendPayload(tbl)
  if not g_game.isOnline() then
    return
  end
  local protocolGame = g_game.getProtocolGame()
  if protocolGame then
    protocolGame:sendExtendedOpcode(OPCODE_AUTOLOOT, json.encode(tbl))
  end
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
  content:getChildById('panelBackpack'):setVisible(currentTab == 'backpack')
  content:getChildById('panelCategories'):setVisible(currentTab == 'categories')
  content:getChildById('panelSettings'):setVisible(currentTab == 'settings')
end

local function renderListTab()
  if not autoLootWindow or not currentState then return end
  local panel = autoLootWindow:getChildById('tabContent'):getChildById('panelList')
  local scroll = panel:getChildById('listScroll')
  scroll:destroyChildren()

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
    removeBtn.onClick = function()
      sendPayload({ action = 'remove', itemId = entry.id })
    end
  end
end

local function renderBackpackTab()
  if not autoLootWindow or not currentState then return end
  local panel = autoLootWindow:getChildById('tabContent'):getChildById('panelBackpack')
  local scroll = panel:getChildById('bpScroll')
  scroll:destroyChildren()

  local bp = currentState.backpack or {}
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
    addBtn.onClick = function()
      sendPayload({ action = 'add', itemId = entry.id })
    end
  end
end

local function renderCategoriesTab()
  if not autoLootWindow or not currentState then return end
  local panel = autoLootWindow:getChildById('tabContent'):getChildById('panelCategories')
  local sidebar = panel:getChildById('catSidebar')
  local scroll = panel:getChildById('catScroll')
  sidebar:destroyChildren()
  scroll:destroyChildren()

  local categories = currentState.categories or {}
  if #categories == 0 then return end
  if currentCategoryIndex < 1 or currentCategoryIndex > #categories then
    currentCategoryIndex = 1
  end

  for idx, cat in ipairs(categories) do
    local btn = g_ui.createWidget('AutoLootCategoryButton', sidebar)
    btn:setText(cat.name)
    btn:setOn(idx == currentCategoryIndex)
    btn.onClick = function()
      currentCategoryIndex = idx
      renderCategoriesTab()
    end
  end

  local selectedCat = categories[currentCategoryIndex]
  for _, entry in ipairs(selectedCat.items or {}) do
    local row = g_ui.createWidget('AutoLootRow', scroll)
    row:getChildById('itemIcon'):setItemId(entry.clientId or entry.id)
    row:getChildById('itemName'):setText(entry.name or ('ID ' .. tostring(entry.id)))
    row:getChildById('itemSub'):setText(entry.inList and 'Ja esta na sua lista' or ('ID: ' .. tostring(entry.id)))

    local actions = row:getChildById('actionPanel')
    actions:getChildById('limitBtn'):setVisible(false)
    local btn = actions:getChildById('actionBtn')
    if entry.inList then
      btn:setText('Na Lista')
      btn:setEnabled(false)
    else
      btn:setText('+ Adicionar')
      btn:setEnabled(true)
      btn.onClick = function()
        sendPayload({ action = 'add', itemId = entry.id })
      end
    end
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

local function renderAll()
  if not autoLootWindow or not currentState then return end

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

  updateTabButtons()
  renderListTab()
  renderBackpackTab()
  renderCategoriesTab()
  renderSettingsTab()
end

local function onExtendedOpcode(protocol, opcode, buffer)
  if opcode ~= OPCODE_AUTOLOOT then
    return
  end
  local ok, data = pcall(json.decode, buffer)
  if not ok or type(data) ~= 'table' then
    return
  end

  if data.action == 'open' then
    currentState = data.state
    show()
    renderAll()
  elseif data.action == 'state' then
    currentState = data
    renderAll()
  end
end

local function onGameStart()
  sendPayload({ action = 'hello' })
end

local function onGameEnd()
  hide()
  closeLimitWindow()
  currentState = nil
end

function init()
  g_ui.importStyle('autoloot')
  ProtocolGame.registerExtendedOpcode(OPCODE_AUTOLOOT, onExtendedOpcode)
  connect(g_game, { onGameStart = onGameStart, onGameEnd = onGameEnd })

  autoLootWindow = g_ui.createWidget('AutoLootWindow', modules.game_interface.getRootPanel())
  autoLootWindow:hide()

  local dropZone = autoLootWindow:getChildById('tabContent'):getChildById('panelList'):getChildById('dropZone')
  dropZone.onDrop = handleDrop
  autoLootWindow.onDrop = handleDrop

  limitWindow = g_ui.createWidget('AutoLootLimitWindow', modules.game_interface.getRootPanel())
  limitWindow:hide()

  if modules.client_topmenu and modules.client_topmenu.addRightGameToggleButton then
    local ok, btn = pcall(modules.client_topmenu.addRightGameToggleButton, 'autoLootButton', tr('AutoLoot'), '/images/topbuttons/inventory', toggle)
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

function show()
  if not autoLootWindow then return end
  autoLootWindow:show()
  autoLootWindow:raise()
  autoLootWindow:focus()
  if topMenuButton then
    topMenuButton:setOn(true)
  end
  if not currentState then
    sendPayload({ action = 'open' })
  end
end

function hide()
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
    sendPayload({ action = 'open' })
    show()
  end
end

function selectTab(tabName)
  currentTab = tabName or 'list'
  updateTabButtons()
end

function refresh()
  sendPayload({ action = 'refresh' })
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
  limitWindow:focus()
  input:focus()
end

function closeLimitWindow()
  editingLimitItemId = nil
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
