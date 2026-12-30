-- Persistencia completa por personagem do layout da interface e bags abertas
-- Sem alteracoes em C++: 100% Lua sandboxed (OTClientV8 / WebClient)
-- Grava em g_settings (config.otml via JSON string sem perda de arrays) + /settings/layout_saver.json
-- Protegido contra onContainerClose disparado no logout/desconexao

local SETTINGS_NODE = 'game_layout_saver'
local SETTINGS_DIR = '/settings'
local SETTINGS_FILE = '/settings/layout_saver.json'

local RESTORE_INITIAL_DELAY = 600
local BAG_OPEN_INTERVAL = 250
local BAG_STYLE_DELAY = 80
local CLOSE_DEBOUNCE_MS = 350
local LIVE_WINDOW_SAVE_MS = 3000

local activeCharName = nil
local isLoggingOut = false
local restoring = false
local restoreEvents = {}
local liveSaveEvent = nil
local pendingCloseEvent = nil
local pendingWinSaveEvent = nil
local pendingContainerQueue = {}
local lastPersistedJson = {}

local savedBags = {}             -- [charName] = { { type, rootSlot, slot, itemId, path, depth, parentId, index, height, minimized, locked }, ... }
local containerPaths = {}        -- [containerId] = { type, rootSlot, slot, itemId, path, depth }
local userVisibleContainers = {} -- [containerId] = true
local silentItemIds = {}         -- [itemId] = expireMillis
local silentContainerIds = {}    -- [containerId] = true
local restoreFinishedCallbacks = {}

local origSafeLogout = nil
local origForceLogout = nil
local origLogout = nil

local SYSTEM_WINDOW_MODULES = {
  skillWindow = { mod = 'game_skills', fn = 'toggle' },
  skillsWindow = { mod = 'game_skills', fn = 'toggle' },
  battleWindow = { mod = 'game_battle', fn = 'toggle' },
  vipWindow = { mod = 'game_viplist', fn = 'toggle' },
  inventoryWindow = { mod = 'game_inventory', fn = 'toggle' },
  minimapWindow = { mod = 'game_minimap', fn = 'toggle' },
  healthInfoWindow = { mod = 'game_healthinfo', fn = 'toggle' },
  cooldownWindow = { mod = 'game_cooldown', fn = 'toggle' },
  unjustifiedPointsWindow = { mod = 'game_unjustifiedpoints', fn = 'toggle' },
  huntAnalyserWindow = { mod = 'game_huntanalyser', fn = 'toggle' },
  hiddenPowersWindow = { mod = 'game_hiddenpowers', fn = 'toggle' },
  botWindow = { mod = 'game_bot', fn = 'toggle' },
  preyWindow = { mod = 'game_prey', fn = 'toggle' },
  preyTracker = { mod = 'game_prey', fn = 'toggleTracker' },
  imbuementTracker = { mod = 'game_imbuementtracker', fn = 'toggle' },
  questTracker = { mod = 'game_questlog', fn = 'toggleTracker' },
}

local FIXED_PHANTOM_WINDOWS = {
  mainmappanel = true,
  maininventorypanel = true,
  mainhealthmanapanel = true,
  buttonsWindow = true,
}

local INVENTORY_CONTAINER_SLOTS = {
  InventorySlotBack,
  InventorySlotPurse,
  InventorySlotLeft,
  InventorySlotRight,
  InventorySlotAmmo,
}

local function log(msg)
  print('[LayoutSaver] ' .. tostring(msg))
end

local function cancelRestoreEvents()
  for i = 1, #restoreEvents do
    removeEvent(restoreEvents[i])
  end
  restoreEvents = {}
end

local function stopLiveSaveLoop()
  if liveSaveEvent then
    removeEvent(liveSaveEvent)
    liveSaveEvent = nil
  end
  if pendingCloseEvent then
    removeEvent(pendingCloseEvent)
    pendingCloseEvent = nil
  end
  if pendingWinSaveEvent then
    removeEvent(pendingWinSaveEvent)
    pendingWinSaveEvent = nil
  end
end

local function scheduleTracked(fn, delay)
  local ev = scheduleEvent(fn, delay)
  restoreEvents[#restoreEvents + 1] = ev
  return ev
end

local function getCharKey()
  local name = g_game.getCharacterName()
  if name and #name > 0 then
    activeCharName = name
    return name
  end
  if activeCharName and #activeCharName > 0 then
    return activeCharName
  end
  return nil
end

local function clonePath(path)
  local out = {}
  if type(path) == 'table' then
    for i = 1, #path do
      out[i] = { slot = path[i].slot, itemId = path[i].itemId }
    end
  end
  return out
end

local function pathToKey(rootSlot, path)
  local parts = { tostring(rootSlot or 0) }
  if type(path) == 'table' then
    for i = 1, #path do
      parts[#parts + 1] = tostring(path[i].slot) .. ':' .. tostring(path[i].itemId)
    end
  end
  return table.concat(parts, '/')
end

-- Leitura/escrita resiliente em g_settings (config.otml) + espelho JSON em /settings/layout_saver.json
local function loadCharData(charKey)
  if not charKey then return nil end

  -- 1. Tenta ler de g_settings (config.otml)
  local node = g_settings.getNode(SETTINGS_NODE)
  if type(node) == 'table' and type(node[charKey]) == 'string' and #node[charKey] > 2 then
    local ok, decoded = pcall(function() return json.decode(node[charKey]) end)
    if ok and type(decoded) == 'table' then
      return decoded
    end
  end

  -- 2. Fallback: arquivo /settings/layout_saver.json
  if g_resources.fileExists(SETTINGS_FILE) then
    local ok, all = pcall(function() return json.decode(g_resources.readFileContents(SETTINGS_FILE)) end)
    if ok and type(all) == 'table' and type(all[charKey]) == 'table' then
      return all[charKey]
    end
  end

  return nil
end

local function persistCharData(charKey, layout)
  if not charKey or type(layout) ~= 'table' then return false end

  local okEnc, encoded = pcall(function() return json.encode(layout) end)
  if not okEnc or type(encoded) ~= 'string' then
    return false
  end

  if lastPersistedJson[charKey] == encoded then
    return true
  end
  lastPersistedJson[charKey] = encoded

  -- Grava imediatamente no config.otml via g_settings.save()
  local node = g_settings.getNode(SETTINGS_NODE) or {}
  node[charKey] = encoded
  g_settings.setNode(SETTINGS_NODE, node)
  g_settings.save()

  -- Espelho em /settings/layout_saver.json
  if not g_resources.directoryExists(SETTINGS_DIR) then
    g_resources.makeDir(SETTINGS_DIR)
  end
  local allDisk = {}
  if g_resources.fileExists(SETTINGS_FILE) then
    local okRead, decoded = pcall(function() return json.decode(g_resources.readFileContents(SETTINGS_FILE)) end)
    if okRead and type(decoded) == 'table' then
      allDisk = decoded
    end
  end
  allDisk[charKey] = layout
  local okAll, allEnc = pcall(function() return json.encode(allDisk, 2) end)
  if okAll and type(allEnc) == 'string' then
    g_resources.writeFileContents(SETTINGS_FILE, allEnc)
  end
  return true
end

local function getAllSidePanels()
  local panels = {}
  local seen = {}
  local function addPanel(p)
    if p and not p:isDestroyed() and not seen[p] then
      if p.getClassName and p:getClassName() == 'UIMiniWindowContainer' then
        seen[p] = true
        panels[#panels + 1] = p
      end
    end
  end

  local gi = modules.game_interface
  if not gi then return panels end

  if gi.gameLeftPanels then
    for _, panel in ipairs(gi.gameLeftPanels:getChildren()) do
      addPanel(panel)
    end
  end
  if gi.gameRightPanels then
    for _, panel in ipairs(gi.gameRightPanels:getChildren()) do
      addPanel(panel)
    end
  end
  -- Fallback para WebClient / layout Mehah (paineis nomeados)
  for _, getter in ipairs({
    gi.getMainRightPanel,
    gi.getRightPanel,
    gi.getRightExtraPanel,
    gi.getLeftPanel,
    gi.getLeftExtraPanel,
  }) do
    if type(getter) == 'function' then
      local ok, res = pcall(getter)
      if ok then addPanel(res) end
    end
  end
  for _, direct in ipairs({
    gi.gameMainRightPanel,
    gi.gameRightPanel,
    gi.gameRightExtraPanel,
    gi.gameLeftPanel,
    gi.gameLeftExtraPanel,
  }) do
    addPanel(direct)
  end
  return panels
end

local function findSidePanelById(panelId)
  if not panelId or panelId == '' then return nil end
  local panels = getAllSidePanels()
  for i = 1, #panels do
    if panels[i]:getId() == panelId then
      return panels[i]
    end
  end
  local gi = modules.game_interface
  if gi and gi.getRootPanel then
    local root = gi.getRootPanel()
    if root then
      return root:recursiveGetChildById(panelId)
    end
  end
  return nil
end

local function describeSidePanel(panel)
  local gi = modules.game_interface
  if not gi or not panel or panel:isDestroyed() then
    return nil, nil
  end
  if gi.gameLeftPanels then
    local children = gi.gameLeftPanels:getChildren()
    for i = 1, #children do
      if children[i] == panel then
        return 'left', i
      end
    end
  end
  if gi.gameRightPanels then
    local children = gi.gameRightPanels:getChildren()
    for i = 1, #children do
      if children[i] == panel then
        return 'right', i
      end
    end
  end
  return nil, nil
end

local function resolveTargetPanel(panelId, panelSide, panelSlot)
  if panelId and panelId ~= '' then
    local byId = findSidePanelById(panelId)
    if byId and byId.getClassName and byId:getClassName() == 'UIMiniWindowContainer' then
      return byId
    end
  end
  local gi = modules.game_interface
  if gi and panelSide == 'left' and gi.gameLeftPanels then
    local count = gi.gameLeftPanels:getChildCount()
    if count > 0 then
      local idx = math.max(1, math.min(tonumber(panelSlot) or 1, count))
      local child = gi.gameLeftPanels:getChildByIndex(idx)
      if child and child.getClassName and child:getClassName() == 'UIMiniWindowContainer' then
        return child
      end
    end
  elseif gi and panelSide == 'right' and gi.gameRightPanels then
    local count = gi.gameRightPanels:getChildCount()
    if count > 0 then
      local idx = math.max(1, math.min(tonumber(panelSlot) or 1, count))
      local child = gi.gameRightPanels:getChildByIndex(idx)
      if child and child.getClassName and child:getClassName() == 'UIMiniWindowContainer' then
        return child
      end
    end
  end
  return findSidePanelById(panelId)
end

local function isMiniWindowWidget(widget)
  if not widget then return false end
  if widget.UIMiniWindowContainer == true then
    return true
  end
  return widget:getClassName() == 'UIMiniWindow'
end

-- API publica (usada tambem pelo scanner silencioso do game_bot)
function isRestoring()
  return restoring
end

function registerSilentOpen(itemId, durationMs)
  if not itemId then return end
  silentItemIds[itemId] = g_clock.millis() + (durationMs or 2500)
end

function isSilentContainer(containerId)
  return silentContainerIds[containerId] == true
end

function markContainerSilent(containerId, state)
  if state then
    silentContainerIds[containerId] = true
    userVisibleContainers[containerId] = nil
  else
    silentContainerIds[containerId] = nil
  end
end

function getUserVisibleContainers()
  local copy = {}
  for cid, v in pairs(userVisibleContainers) do
    if v then
      copy[cid] = true
    end
  end
  return copy
end

function getContainerPath(containerId)
  return containerPaths[containerId]
end

function onRestoreFinished(cb)
  if type(cb) == 'function' then
    restoreFinishedCallbacks[#restoreFinishedCallbacks + 1] = cb
  end
end

local function notifyRestoreFinished()
  restoring = false
  for i = 1, #restoreFinishedCallbacks do
    pcall(restoreFinishedCallbacks[i])
  end
end

local function isIgnoredContainer(container)
  if not container or not container.getContainerItem then
    return true
  end
  local cid = container:getId()
  if G and G._closedBagsTempIds and G._closedBagsTempIds[cid] then
    return true
  end
  local lowerName = (container.getName and container:getName() or ''):lower()
  if lowerName == '' then
    return true
  end
  for _, pat in ipairs({ 'browse field', 'depot', 'locker', 'inbox', 'reward', 'dead ', 'slain ', 'remains', 'corpse', 'skeleton', 'grave', 'tomb', 'urn' }) do
    if lowerName:find(pat, 1, true) then
      return true
    end
  end
  if container.isLootContainer and container:isLootContainer() then
    return true
  end
  if container.hasPages and container:hasPages() then
    return true
  end
  if container.isUnlocked and container:isUnlocked() == false then
    return true
  end
  return false
end

-- Mapeamento exato do caminho da bag (inventory vs nested)
local function resolveContainerPath(container, claimedKeys)
  if isIgnoredContainer(container) then
    return nil
  end
  local cid = container:getId()
  if containerPaths[cid] then
    return containerPaths[cid]
  end

  local cItem = container:getContainerItem()
  local itemId = cItem and cItem:getId() or 0
  local player = g_game.getLocalPlayer()
  if not player or itemId == 0 then
    return nil
  end

  -- 1. Bag raiz no inventario (InventorySlotBack, InventorySlotPurse, etc.)
  if not container:hasParent() then
    for i = 1, #INVENTORY_CONTAINER_SLOTS do
      local slot = INVENTORY_CONTAINER_SLOTS[i]
      local invItem = player:getInventoryItem(slot)
      if invItem and invItem:isContainer() and invItem:getId() == itemId then
        local key = pathToKey(slot, {})
        if not claimedKeys or not claimedKeys[key] then
          if claimedKeys then claimedKeys[key] = true end
          local info = {
            type = 'inventory',
            rootSlot = slot,
            slot = slot,
            itemId = itemId,
            path = {},
            depth = 0,
          }
          containerPaths[cid] = info
          return info
        end
      end
    end
  end

  -- 2. Sub-bag aberta de dentro de outra bag ja aberta
  local allContainers = g_game.getContainers()
  for parentId, parentCont in pairs(allContainers) do
    if parentId ~= cid then
      local parentInfo = containerPaths[parentId]
      if parentInfo and not isIgnoredContainer(parentCont) then
        local items = parentCont:getItems()
        for idx, item in ipairs(items) do
          local slotIndex = idx - 1
          if item and item:isContainer() and item:getId() == itemId then
            local newPath = clonePath(parentInfo.path)
            newPath[#newPath + 1] = { slot = slotIndex, itemId = itemId }
            local key = pathToKey(parentInfo.rootSlot, newPath)
            if not claimedKeys or not claimedKeys[key] then
              if claimedKeys then claimedKeys[key] = true end
              local info = {
                type = 'nested',
                rootSlot = parentInfo.rootSlot,
                slot = slotIndex,
                itemId = itemId,
                path = newPath,
                depth = #newPath,
              }
              containerPaths[cid] = info
              return info
            end
          end
        end
      end
    end
  end

  return nil
end

local function refreshAllContainerPaths()
  local allContainers = g_game.getContainers()
  local list = {}
  for _, cont in pairs(allContainers) do
    list[#list + 1] = cont
  end
  table.sort(list, function(a, b)
    local ap = a:hasParent() and 1 or 0
    local bp = b:hasParent() and 1 or 0
    if ap ~= bp then return ap < bp end
    return a:getId() < b:getId()
  end)

  local claimed = {}
  for cid, info in pairs(containerPaths) do
    if allContainers[cid] then
      claimed[pathToKey(info.rootSlot, info.path)] = true
    else
      containerPaths[cid] = nil
    end
  end

  for _ = 1, 5 do
    local resolvedAny = false
    for i = 1, #list do
      local cont = list[i]
      if not containerPaths[cont:getId()] then
        if resolveContainerPath(cont, claimed) then
          resolvedAny = true
        end
      end
    end
    if not resolvedAny then break end
  end
end

-- Captura estado das janelas/paineis + lista atual de bags abertas em memoria
local function buildBagsSnapshot()
  refreshAllContainerPaths()
  local bags = {}
  local allContainers = g_game.getContainers()
  for contId, cont in pairs(allContainers) do
    if not silentContainerIds[contId] and cont.window then
      local win = cont.window
      local parent = win:getParent()
      local parentId = parent and parent:getId() or nil
      local isDocked = parent and parent.getClassName and parent:getClassName() == 'UIMiniWindowContainer'
      local panelSide, panelSlot = describeSidePanel(parent)
      local childIdx = parent and parent:getChildIndex(win) or 1
      local isMin = win:isOn() == true
      local expHeight = isMin and (win.maximizedHeight or win:getHeight()) or win:getHeight()
      local pos = win.getPosition and win:getPosition() or { x = win:getX(), y = win:getY() }
      local pInfo = containerPaths[contId]
      if pInfo then
        bags[#bags + 1] = {
          type = pInfo.type or (#pInfo.path == 0 and 'inventory' or 'nested'),
          rootSlot = pInfo.rootSlot,
          slot = pInfo.slot,
          itemId = pInfo.itemId,
          path = clonePath(pInfo.path),
          depth = pInfo.depth or #pInfo.path,
          parentId = parentId,
          panelSide = panelSide,
          panelSlot = panelSlot,
          floating = not isDocked,
          posX = pos and pos.x or nil,
          posY = pos and pos.y or nil,
          index = childIdx,
          height = expHeight,
          minimized = isMin,
          locked = not win:isDraggable(),
        }
      end
    end
  end

  table.sort(bags, function(a, b)
    if (a.depth or 0) ~= (b.depth or 0) then
      return (a.depth or 0) < (b.depth or 0)
    end
    return (a.index or 999) < (b.index or 999)
  end)
  return bags
end

local function buildPanelsAndWindowsSnapshot()
  local gi = modules.game_interface
  if not gi or not gi.gameRootPanel or not gi.gameRootPanel:isVisible() then
    return nil
  end

  local panelOptions = nil
  if modules.client_options and modules.client_options.getOption then
    panelOptions = {
      showLeftPanel = modules.client_options.getOption('showLeftPanel') == true,
      showLeftExtraPanel = modules.client_options.getOption('showLeftExtraPanel') == true,
      showRightExtraPanel = modules.client_options.getOption('showRightExtraPanel') == true,
    }
  end

  local data = {
    rightPanelsCount = gi.gameRightPanels and gi.gameRightPanels:getChildCount() or g_settings.getNumber('rightPanels', 1),
    leftPanelsCount = gi.gameLeftPanels and gi.gameLeftPanels:getChildCount() or math.max(0, g_settings.getNumber('leftPanels', 1) - 1),
    splitterMarginBottom = gi.bottomSplitter and gi.bottomSplitter:getMarginBottom() or nil,
    panelOptions = panelOptions,
    panels = {},
    windows = {},
  }

  local panels = getAllSidePanels()
  for pIdx = 1, #panels do
    local panel = panels[pIdx]
    local pid = panel:getId()
    local panelSide, panelSlot = describeSidePanel(panel)
    data.panels[pid] = {
      width = panel:getWidth(),
      visible = panel:isVisible(),
      panelSide = panelSide,
      panelSlot = panelSlot,
    }

    local children = panel:getChildren()
    for cIdx = 1, #children do
      local child = children[cIdx]
      local cid = child:getId()
      if cid and cid ~= '' and not FIXED_PHANTOM_WINDOWS[cid] and not child.botWidget and isMiniWindowWidget(child) then
        if not cid:match('^container%d+$') then
          local isMin = child:isOn() == true
          local expHeight = isMin and (child.maximizedHeight or child:getHeight()) or child:getHeight()
          data.windows[#data.windows + 1] = {
            id = cid,
            visible = child:isExplicitlyVisible(),
            parentId = pid,
            panelSide = panelSide,
            panelSlot = panelSlot,
            index = cIdx,
            height = expHeight,
            minimized = isMin,
            locked = not child:isDraggable(),
          }
        end
      end
    end
  end

  return data
end

-- =========================================================================
-- SALVAMENTO EM TEMPO REAL (protegido contra logout)
-- =========================================================================
function saveLayout(reason, updateBagsNow)
  if restoring or isLoggingOut then
    return
  end
  if not g_game.isOnline() then
    return
  end

  local charKey = getCharKey()
  if not charKey then
    return
  end

  if updateBagsNow ~= false then
    savedBags[charKey] = buildBagsSnapshot()
  end

  local uiSnap = buildPanelsAndWindowsSnapshot()
  if not uiSnap then
    return
  end

  local layout = {
    version = 3,
    rightPanelsCount = uiSnap.rightPanelsCount,
    leftPanelsCount = uiSnap.leftPanelsCount,
    splitterMarginBottom = uiSnap.splitterMarginBottom,
    panelOptions = uiSnap.panelOptions,
    panels = uiSnap.panels,
    windows = uiSnap.windows,
    containers = savedBags[charKey] or {},
  }

  persistCharData(charKey, layout)
  if reason then
    log(string.format('Salvo (%s) para %s: %d bags, %d janelas.', reason, charKey, #layout.containers, #layout.windows))
  end
end

local function hookContainerWindowChanges(win)
  if not win or win._layoutSaverHooked then
    return
  end
  win._layoutSaverHooked = true

  local function scheduleDebouncedSave()
    if restoring or isLoggingOut or not g_game.isOnline() then
      return
    end
    if pendingWinSaveEvent then
      removeEvent(pendingWinSaveEvent)
    end
    pendingWinSaveEvent = scheduleEvent(function()
      pendingWinSaveEvent = nil
      if not restoring and not isLoggingOut and g_game.isOnline() then
        saveLayout(nil, true)
      end
    end, 250)
  end

  local function onWinChanged()
    scheduleDebouncedSave()
  end

  connect(win, {
    onMinimize = onWinChanged,
    onMaximize = onWinChanged,
    onGeometryChange = onWinChanged,
    onLockChange = onWinChanged,
    onDragLeave = onWinChanged,
  })
end

local function startLiveSaveLoop()
  stopLiveSaveLoop()
  local function tick()
    if not g_game.isOnline() or isLoggingOut then
      liveSaveEvent = nil
      return
    end
    if not restoring then
      saveLayout(nil, true)
    end
    liveSaveEvent = scheduleEvent(tick, LIVE_WINDOW_SAVE_MS)
  end
  liveSaveEvent = scheduleEvent(tick, LIVE_WINDOW_SAVE_MS)
end

-- =========================================================================
-- APLICACAO DE GEOMETRIA E RESTAURACAO SEQUENCIAL (onGameStart)
-- =========================================================================
local function applyMiniWindowGeometry(win, data)
  if not win or win:isDestroyed() or not data then return end
  if win.containerWindow then
    if win.clearSettings then
      pcall(function() win:clearSettings() end)
    elseif win.eraseSettings then
      pcall(function() win:eraseSettings({ parentId = true, index = true, position = true, minimized = true, height = true, closed = true }) end)
    end
  end

  win.miniLoaded = true
  win.save = true

  local targetPanel = nil
  if data.floating or (data.parentId == 'gameRootPanel' and data.posX ~= nil and data.posY ~= nil) then
    local gi = modules.game_interface
    local floatParent = (gi and gi.getRootPanel and gi.getRootPanel()) or findSidePanelById(data.parentId) or g_ui.getRootWidget()
    if floatParent and not floatParent:isDestroyed() then
      local curParent = win:getParent()
      if curParent ~= floatParent then
        if curParent then
          curParent:removeChild(win)
        end
        floatParent:addChild(win)
      end
      win.free = true
      if data.posX ~= nil and data.posY ~= nil then
        local px = math.max(0, math.min(tonumber(data.posX) or 0, math.max(0, floatParent:getWidth() - math.max(120, win:getWidth()))))
        local py = math.max(0, math.min(tonumber(data.posY) or 0, math.max(0, floatParent:getHeight() - 40)))
        pcall(function() win:setPosition({ x = px, y = py }) end)
      end
    end
  else
    targetPanel = resolveTargetPanel(data.parentId, data.panelSide, data.panelSlot)
    if targetPanel and targetPanel:getClassName() == 'UIMiniWindowContainer' then
      win.free = false
      if data.index and tonumber(data.index) then
        win.miniIndex = tonumber(data.index)
      end
      local curParent = win:getParent()
      if curParent ~= targetPanel then
        if curParent then
          curParent:removeChild(win)
        end
        targetPanel:addChild(win)
      end
      if data.index and data.index >= 1 then
        local maxIdx = math.max(1, targetPanel:getChildCount())
        local targetIdx = math.min(data.index, maxIdx)
        pcall(function() targetPanel:moveChildToIndex(win, targetIdx) end)
      end
    end
  end

  if data.height and data.height > 20 then
    win.maximizedHeight = data.height
    if win.setSettings then
      pcall(function() win:setSettings({ height = data.height }) end)
    end
    if not data.minimized then
      pcall(function() win:setHeight(data.height) end)
    end
  end

  if data.minimized then
    if not win:isOn() and win.minimize then
      pcall(function() win:minimize(true) end)
    end
  else
    if win:isOn() and win.maximize then
      pcall(function() win:maximize(true) end)
    end
    if data.height and data.height > 20 then
      pcall(function() win:setHeight(data.height) end)
    end
  end

  if data.locked ~= nil then
    if data.locked and win.lock then
      pcall(function() win:lock(true) end)
    elseif not data.locked and win.unlock then
      pcall(function() win:unlock(true) end)
    end
  end

  if win.setSettings then
    local realParent = win:getParent()
    local realParentId = realParent and realParent:getId() or nil
    pcall(function()
      win:setSettings({
        parentId = realParentId,
        index = win.miniIndex,
        height = data.height,
        minimized = data.minimized == true,
        locked = data.locked == true,
      })
    end)
  end
end

local function openSystemWindow(win, id)
  if win:isExplicitlyVisible() then return end
  local mapping = SYSTEM_WINDOW_MODULES[id]
  if mapping and modules[mapping.mod] and modules[mapping.mod][mapping.fn] then
    pcall(modules[mapping.mod][mapping.fn])
    if win:isExplicitlyVisible() then return end
  end
  pcall(function() win:open(true) end)
end

local function closeSystemWindow(win, id)
  if not win:isExplicitlyVisible() or win.forceOpen then return end
  local mapping = SYSTEM_WINDOW_MODULES[id]
  if mapping and modules[mapping.mod] and modules[mapping.mod][mapping.fn] then
    pcall(modules[mapping.mod][mapping.fn])
    if not win:isExplicitlyVisible() then return end
  end
  pcall(function() win:close(true) end)
end

local function reapplySystemWindows(layout)
  local gi = modules.game_interface
  if not gi or type(layout.windows) ~= 'table' then return end

  local ordered = {}
  for i = 1, #layout.windows do
    ordered[i] = layout.windows[i]
  end
  table.sort(ordered, function(a, b)
    if (a.parentId or '') ~= (b.parentId or '') then
      return (a.parentId or '') < (b.parentId or '')
    end
    return (a.index or 999) < (b.index or 999)
  end)

  local root = gi.getRootPanel and gi.getRootPanel() or g_ui.getRootWidget()
  for i = 1, #ordered do
    local wData = ordered[i]
    if wData.id and not FIXED_PHANTOM_WINDOWS[wData.id] then
    local win = root and root:recursiveGetChildById(wData.id) or nil
    if win then
      if wData.visible then
        openSystemWindow(win, wData.id)
        applyMiniWindowGeometry(win, wData)
      else
        closeSystemWindow(win, wData.id)
      end
    end
    end
  end
  if modules.game_mainpanel and modules.game_mainpanel.refreshButtonsLayout then
    pcall(modules.game_mainpanel.refreshButtonsLayout)
  end
end

local function findOpenContainerByPath(rootSlot, path)
  refreshAllContainerPaths()
  local wantKey = pathToKey(rootSlot, path)
  for cid, info in pairs(containerPaths) do
    if pathToKey(info.rootSlot, info.path) == wantKey then
      local cont = g_game.getContainer(cid)
      if cont then
        return cont
      end
    end
  end
  return nil
end

local function processNextBagRestore(charKey, layout, bags, idx)
  if not g_game.isOnline() or isLoggingOut then
    notifyRestoreFinished()
    return
  end

  if idx > #bags then
    scheduleTracked(function()
      pendingContainerQueue = {}
      reapplySystemWindows(layout)
      local sortedBags = {}
      for i = 1, #bags do
        sortedBags[i] = bags[i]
      end
      table.sort(sortedBags, function(a, b)
        return (tonumber(a.index) or 999) < (tonumber(b.index) or 999)
      end)
      for i = 1, #sortedBags do
        local entry = sortedBags[i]
        local cont = findOpenContainerByPath(entry.rootSlot, entry.path)
        if cont and cont.window then
          applyMiniWindowGeometry(cont.window, entry)
          hookContainerWindowChanges(cont.window)
        end
      end
      for _, sp in ipairs(getAllSidePanels()) do
        if sp.order then
          pcall(function() sp:order() end)
        end
        if sp.saveChildren then
          pcall(function() sp:saveChildren() end)
        end
      end
      scheduleTracked(function()
        savedBags[charKey] = buildBagsSnapshot()
        log(string.format('Restauracao concluida para %s (%d bags ativas).', charKey, #savedBags[charKey]))
        notifyRestoreFinished()
        startLiveSaveLoop()
      end, 120)
    end, 260)
    return
  end

  local entry = bags[idx]
  local player = g_game.getLocalPlayer()
  if not player then
    notifyRestoreFinished()
    return
  end

  local existing = findOpenContainerByPath(entry.rootSlot, entry.path)
  if existing then
    userVisibleContainers[existing:getId()] = true
    if existing.window then
      applyMiniWindowGeometry(existing.window, entry)
      hookContainerWindowChanges(existing.window)
    end
    scheduleTracked(function()
      processNextBagRestore(charKey, layout, bags, idx + 1)
    end, 60)
    return
  end

  local itemToOpen = nil
  if entry.type == 'inventory' or not entry.path or #entry.path == 0 then
    local invSlot = entry.rootSlot or entry.slot or InventorySlotBack
    local invItem = player:getInventoryItem(invSlot)
    if invItem and invItem:isContainer() then
      itemToOpen = invItem
    end
  else
    local parentPath = {}
    for i = 1, #entry.path - 1 do
      parentPath[i] = entry.path[i]
    end
    local lastStep = entry.path[#entry.path]
    local parentCont = findOpenContainerByPath(entry.rootSlot, parentPath)
    if parentCont then
      local candidate = parentCont:getItem(lastStep.slot)
      if candidate and candidate:isContainer() and candidate:getId() == lastStep.itemId then
        itemToOpen = candidate
      else
        for _, it in ipairs(parentCont:getItems()) do
          if it and it:isContainer() and it:getId() == lastStep.itemId then
            itemToOpen = it
            break
          end
        end
      end
    end
  end

  if itemToOpen then
    log(string.format('Abrindo bag %d/%d (type=%s, slot=%s, itemId=%d)', idx, #bags, tostring(entry.type), tostring(entry.slot), itemToOpen:getId()))
    pendingContainerQueue[#pendingContainerQueue + 1] = entry
    g_game.open(itemToOpen)
    scheduleTracked(function()
      processNextBagRestore(charKey, layout, bags, idx + 1)
    end, BAG_OPEN_INTERVAL)
  else
    log(string.format('Bag %d/%d nao encontrada (itemId=%s), pulando.', idx, #bags, tostring(entry.itemId)))
    scheduleTracked(function()
      processNextBagRestore(charKey, layout, bags, idx + 1)
    end, 60)
  end
end

local function restoreLayout()
  if not g_game.isOnline() or isLoggingOut then
    restoring = false
    return
  end

  local charKey = getCharKey()
  if not charKey then
    restoring = false
    return
  end

  local layout = loadCharData(charKey)
  if type(layout) ~= 'table' then
    log('Nenhum layout salvo ainda para ' .. charKey .. '. Aguardando alteracoes.')
    savedBags[charKey] = buildBagsSnapshot()
    notifyRestoreFinished()
    startLiveSaveLoop()
    return
  end

  local bagsCount = type(layout.containers) == 'table' and #layout.containers or 0
  local winCount = type(layout.windows) == 'table' and #layout.windows or 0
  log(string.format('Restaurando %d bags e %d janelas para %s...', bagsCount, winCount, charKey))

  local gi = modules.game_interface
  if not gi then
    notifyRestoreFinished()
    startLiveSaveLoop()
    return
  end

  -- Etapa A: Paineis laterais e bottomSplitter
  if layout.rightPanelsCount and layout.rightPanelsCount >= 1 then
    g_settings.set('rightPanels', layout.rightPanelsCount)
  end
  if layout.leftPanelsCount ~= nil then
    g_settings.set('leftPanels', layout.leftPanelsCount + 1)
  end
  if gi.refreshViewMode then
    pcall(gi.refreshViewMode)
  end

  if type(layout.panelOptions) == 'table' and modules.client_options and modules.client_options.setOption then
    for optKey, optVal in pairs(layout.panelOptions) do
      if optVal ~= nil then
        pcall(modules.client_options.setOption, optKey, optVal == true)
      end
    end
  end

  if type(layout.panels) == 'table' then
    for pid, pData in pairs(layout.panels) do
      local panel = resolveTargetPanel(pid, pData.panelSide, pData.panelSlot)
      if panel then
        if pData.visible ~= nil and panel.setOn then
          pcall(function() panel:setOn(pData.visible == true) end)
        end
        if pData.width and pData.width >= 100 then
          pcall(function() panel:setWidth(pData.width) end)
        end
        if pData.visible ~= nil then
          pcall(function() panel:setVisible(pData.visible) end)
        end
      end
    end
  end

  if layout.splitterMarginBottom and gi.bottomSplitter then
    pcall(function() gi.bottomSplitter:setMarginBottom(layout.splitterMarginBottom) end)
  end

  -- Etapa A2: Janelas de sistema
  reapplySystemWindows(layout)

  -- Etapa B: Fila de reabertura de bags (1 bag a cada 250ms)
  if bagsCount > 0 then
    local bags = {}
    for i = 1, bagsCount do
      bags[i] = layout.containers[i]
    end
    table.sort(bags, function(a, b)
      if (a.depth or 0) ~= (b.depth or 0) then
        return (a.depth or 0) < (b.depth or 0)
      end
      return (a.index or 999) < (b.index or 999)
    end)
    savedBags[charKey] = bags
    scheduleTracked(function()
      processNextBagRestore(charKey, layout, bags, 1)
    end, 120)
  else
    savedBags[charKey] = buildBagsSnapshot()
    notifyRestoreFinished()
    startLiveSaveLoop()
  end
end

-- =========================================================================
-- EVENTOS DE CONTAINER, LOGOUT E SESSAO
-- =========================================================================
local function onContainerOpen(container, previousContainer)
  local cid = container:getId()
  local cItem = container:getContainerItem()
  local itemId = cItem and cItem:getId() or 0

  if not previousContainer and G then
    if G._closedBagsTempIds and G._closedBagsTempIds[cid] then
      silentContainerIds[cid] = true
      userVisibleContainers[cid] = nil
      return
    end
    local p = (not restoring and #pendingContainerQueue == 0) and G._closedBagsPendingOpen or nil
    if p and (p.expectedCid == nil or p.expectedCid == cid) and itemId > 0 and p.itemId == itemId and p.deadline and g_clock.millis() <= p.deadline and not isIgnoredContainer(container) then
      silentContainerIds[cid] = true
      userVisibleContainers[cid] = nil
      return
    end
  end

  if itemId > 0 and silentItemIds[itemId] and silentItemIds[itemId] >= g_clock.millis() then
    silentItemIds[itemId] = nil
    silentContainerIds[cid] = true
    return
  end

  if isIgnoredContainer(container) then
    silentContainerIds[cid] = nil
    userVisibleContainers[cid] = nil
    containerPaths[cid] = nil
    return
  end

  silentContainerIds[cid] = nil
  userVisibleContainers[cid] = true
  containerPaths[cid] = nil
  local claimed = {}
  local allConts = g_game.getContainers()
  for otherCid, info in pairs(containerPaths) do
    if allConts[otherCid] then
      claimed[pathToKey(info.rootSlot, info.path)] = true
    else
      containerPaths[otherCid] = nil
    end
  end
  resolveContainerPath(container, claimed)

  if #pendingContainerQueue > 0 then
    local resolved = containerPaths[cid]
    local resolvedKey = resolved and pathToKey(resolved.rootSlot, resolved.path) or nil
    local matchedIdx = nil
    if resolvedKey then
      for i = 1, #pendingContainerQueue do
        if pathToKey(pendingContainerQueue[i].rootSlot, pendingContainerQueue[i].path) == resolvedKey then
          matchedIdx = i
          break
        end
      end
    end
    if not matchedIdx then
      for i = 1, #pendingContainerQueue do
        if pendingContainerQueue[i].itemId == itemId then
          matchedIdx = i
          break
        end
      end
    end
    if matchedIdx then
      local entry = table.remove(pendingContainerQueue, matchedIdx)
      containerPaths[cid] = {
        type = entry.type or (#entry.path == 0 and 'inventory' or 'nested'),
        rootSlot = entry.rootSlot,
        slot = entry.slot,
        itemId = itemId,
        path = clonePath(entry.path),
        depth = entry.depth or #entry.path,
      }
      scheduleTracked(function()
        local cont = g_game.getContainer(cid)
        if cont and cont.window then
          applyMiniWindowGeometry(cont.window, entry)
          hookContainerWindowChanges(cont.window)
        end
      end, BAG_STYLE_DELAY)
      return
    end
  end

  if not restoring and not isLoggingOut then
    scheduleEvent(function()
      local cont = g_game.getContainer(cid)
      if cont and cont.window then
        hookContainerWindowChanges(cont.window)
      end
      if g_game.isOnline() and not restoring and not isLoggingOut then
        saveLayout('onContainerOpen itemId=' .. tostring(itemId), true)
      end
    end, 120)
  end
end

local function onContainerClose(container)
  local cid = container:getId()
  local wasSilent = silentContainerIds[cid]
  containerPaths[cid] = nil
  userVisibleContainers[cid] = nil
  silentContainerIds[cid] = nil

  if wasSilent then
    return
  end

  if isLoggingOut or not g_game.isOnline() then
    log('Ignorando onContainerClose durante logout/desconexao (cid=' .. tostring(cid) .. ').')
    return
  end

  if restoring then
    return
  end

  -- Debounce de 350ms: se for desconexao abrupta, isLoggingOut/offline bloqueia antes de gravar!
  if pendingCloseEvent then
    removeEvent(pendingCloseEvent)
  end
  pendingCloseEvent = scheduleEvent(function()
    pendingCloseEvent = nil
    if isLoggingOut or restoring or not g_game.isOnline() then
      log('Fechamento de bag cancelado (sessao encerrada).')
      return
    end
    saveLayout('onContainerClose manual', true)
  end, CLOSE_DEBOUNCE_MS)
end

local function markLoggingOut(source)
  if not isLoggingOut then
    if g_game.isOnline() and not restoring then
      -- Garante o ultimo estado de janelas + bags gravado ANTES de travar
      saveLayout('pre-logout:' .. tostring(source), true)
    end
    isLoggingOut = true
    log('Logout detectado (' .. tostring(source) .. ') - lista de bags protegida contra fechamento automatico.')
  end
end

local function onGameStart()
  cancelRestoreEvents()
  stopLiveSaveLoop()
  isLoggingOut = false
  pendingContainerQueue = {}
  containerPaths = {}
  userVisibleContainers = {}
  silentItemIds = {}
  silentContainerIds = {}

  activeCharName = g_game.getCharacterName()
  restoring = true

  log('Login detectado (' .. tostring(activeCharName) .. '). Aguardando ' .. RESTORE_INITIAL_DELAY .. 'ms para restaurar...')
  scheduleTracked(restoreLayout, RESTORE_INITIAL_DELAY)
end

local function onGameEnd()
  if not isLoggingOut then
    -- Caso desconexao nao tenha passado por safeLogout/forceLogout
    isLoggingOut = true
    log('onGameEnd recebido - preservando ultimo estado salvo em disco.')
  end
  stopLiveSaveLoop()
  cancelRestoreEvents()
  restoring = false
  pendingContainerQueue = {}
  containerPaths = {}
  userVisibleContainers = {}
  silentItemIds = {}
  silentContainerIds = {}
  activeCharName = nil
end

local function onAppExit()
  markLoggingOut('onExit')
  stopLiveSaveLoop()
end

function init()
  -- Intercepta safeLogout / forceLogout para marcar isLoggingOut ANTES dos pacotes onContainerClose
  if not origSafeLogout and g_game.safeLogout then
    origSafeLogout = g_game.safeLogout
    g_game.safeLogout = function(...)
      markLoggingOut('safeLogout')
      return origSafeLogout(...)
    end
  end
  if not origForceLogout and g_game.forceLogout then
    origForceLogout = g_game.forceLogout
    g_game.forceLogout = function(...)
      markLoggingOut('forceLogout')
      return origForceLogout(...)
    end
  end
  if not origLogout and g_game.logout then
    origLogout = g_game.logout
    g_game.logout = function(...)
      markLoggingOut('logout')
      return origLogout(...)
    end
  end

  connect(g_game, {
    onGameStart = onGameStart,
    onGameEnd = onGameEnd,
  }, true)

  connect(g_app, {
    onExit = onAppExit,
  }, true)

  connect(Container, {
    onOpen = onContainerOpen,
    onClose = onContainerClose,
  })

  if g_game.isOnline() then
    isLoggingOut = false
    activeCharName = g_game.getCharacterName()
    refreshAllContainerPaths()
    for cid, cont in pairs(g_game.getContainers()) do
      userVisibleContainers[cid] = true
      if cont.window then
        hookContainerWindowChanges(cont.window)
      end
    end
    saveLayout('init-online', true)
    startLiveSaveLoop()
  end

  log('Modulo carregado com sucesso')
end

function terminate()
  markLoggingOut('terminate')
  stopLiveSaveLoop()
  cancelRestoreEvents()

  if origSafeLogout then
    g_game.safeLogout = origSafeLogout
    origSafeLogout = nil
  end
  if origForceLogout then
    g_game.forceLogout = origForceLogout
    origForceLogout = nil
  end
  if origLogout then
    g_game.logout = origLogout
    origLogout = nil
  end

  disconnect(g_game, {
    onGameStart = onGameStart,
    onGameEnd = onGameEnd,
  })
  disconnect(g_app, {
    onExit = onAppExit,
  })
  disconnect(Container, {
    onOpen = onContainerOpen,
    onClose = onContainerClose,
  })
end
