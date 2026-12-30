-- Mapa Interativo Fullscreen (Botão Expandir no Minimapa / TopMenu)
-- Bot-safe: MainWindow com focusable=false, ativando foco somente ao clicar no TextEdit de busca.
-- Eventos nativos do UIMinimap (drag, scroll, zoom, floor, click walk/center) ligados explicitamente,
-- incluindo fallback discreto de NPCs no minimapa WebClient (Mehah mapController) quando aplicavel.

local worldMapWindow = nil
local worldMinimap = nil
local mapControlsBar = nil
local topMenuButton = nil
local searchInput = nil
local currentFloorCheck = nil
local walkOnClickCheck = nil
local npcListScroll = nil
local resultsCountLabel = nil
local playerPosLabel = nil
local rashidTodayBtn = nil
local cameraLabel = nil
local cursorLabel = nil
local selectedNpcCard = nil
local categoriesPanel = nil

local markerPool = {}
local attachedMarkers = {}
local highlightWidget = nil
local categoryChips = {}
local activeCategories = {}
local filterOnlyCurrentFloor = false
local walkOnClickEnabled = true
local selectedNpc = nil
local lastCameraFloor = nil
local searchDebounceEvent = nil
local initializedCamera = false
local minimapSyncDone = false

-- Fallback discreto de NPCs para o minimapa pequeno no WebClient (Mehah mapController)
local webCornerButton = nil
local webCornerExpandButton = nil
local webCornerMarkerPool = {}
local webCornerActive = {}
local webCornerShowNpcs = true
local webCornerLastZ = nil
local webCornerLastX = nil
local webCornerLastY = nil
local webCornerEvent = nil

local MAX_LIST_RESULTS = 120

local FOLD_CHAR_MAP = {
  [string.char(225)] = 'a', [string.char(224)] = 'a', [string.char(226)] = 'a', [string.char(227)] = 'a', [string.char(228)] = 'a',
  [string.char(193)] = 'a', [string.char(192)] = 'a', [string.char(194)] = 'a', [string.char(195)] = 'a', [string.char(196)] = 'a',
  [string.char(233)] = 'e', [string.char(232)] = 'e', [string.char(234)] = 'e', [string.char(235)] = 'e',
  [string.char(201)] = 'e', [string.char(200)] = 'e', [string.char(202)] = 'e', [string.char(203)] = 'e',
  [string.char(237)] = 'i', [string.char(236)] = 'i', [string.char(238)] = 'i', [string.char(239)] = 'i',
  [string.char(205)] = 'i', [string.char(204)] = 'i', [string.char(206)] = 'i', [string.char(207)] = 'i',
  [string.char(243)] = 'o', [string.char(242)] = 'o', [string.char(244)] = 'o', [string.char(245)] = 'o', [string.char(246)] = 'o',
  [string.char(211)] = 'o', [string.char(210)] = 'o', [string.char(212)] = 'o', [string.char(213)] = 'o', [string.char(214)] = 'o',
  [string.char(250)] = 'u', [string.char(249)] = 'u', [string.char(251)] = 'u', [string.char(252)] = 'u',
  [string.char(218)] = 'u', [string.char(217)] = 'u', [string.char(219)] = 'u', [string.char(220)] = 'u',
  [string.char(231)] = 'c', [string.char(199)] = 'c', [string.char(241)] = 'n', [string.char(209)] = 'n',
}

local function foldText(s)
  if type(s) ~= 'string' then return '' end
  local out = s:gsub('[\128-\255]', FOLD_CHAR_MAP)
  return out:lower()
end

local function clampCoord(v, lo, hi)
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function isTerminalActive()
  if modules.client_terminal and modules.client_terminal.isVisible and modules.client_terminal.isVisible() then
    local termWin = modules.client_terminal.terminalWindow
    if termWin and termWin:isVisible() and termWin:isFocused() then
      return true
    end
  end
  return false
end

local function isTextEditFocused()
  if isTerminalActive() then
    return true
  end
  if g_ui.isMouseGrabbed and g_ui.isMouseGrabbed() then
    return true
  end
  local cur = g_ui.getRootWidget()
  local depth = 0
  while cur and depth < 32 do
    depth = depth + 1
    if cur.getClassName and cur:getClassName() == 'UITextEdit' and cur:isFocused() and cur:isVisible() then
      return true
    end
    if cur.isEditable and cur:isEditable() and cur:isFocused() then
      return true
    end
    cur = cur.getFocusedChild and cur:getFocusedChild() or nil
  end
  return false
end

local function isChatCapturingKeys()
  local gc = modules.game_console
  if not gc then return false end
  if gc.consoleTextEdit and gc.consoleTextEdit.isVisible then
    return gc.consoleTextEdit:isVisible() and gc.consoleTextEdit:isFocused()
  end
  if gc.isChatEnabled and gc.isChatEnabled() then
    return true
  end
  return false
end

local function isAnyTextInputFocused()
  if isTextEditFocused() then
    return true
  end
  if isChatCapturingKeys() then
    return true
  end
  return false
end

local function releaseTextInputFocus(win, editWidget)
  local wasFocused = editWidget and editWidget:isFocused()
  if win and not win:isDestroyed() then
    win:setFocusable(false)
  end
  if wasFocused and modules.game_interface and modules.game_interface.getRootPanel then
    local gameRoot = modules.game_interface.getRootPanel()
    if gameRoot and not gameRoot:isDestroyed() then
      gameRoot:focus()
    end
  end
end

local function attachTextInputFocus(win, editWidget)
  if not win or not editWidget then return end
  editWidget.onMousePress = function(self, mousePos, button)
    if button == MouseLeftButton or button == MouseTouch then
      win:setFocusable(true)
      self:focus()
    end
    return false
  end
  editWidget.onFocusChange = function(self, focused)
    if not focused then
      win:setFocusable(false)
    end
  end
end

local function getCornerMinimapWidget()
  local gm = modules.game_minimap
  if not gm then return nil end
  if gm.getMiniMapUi then
    local okUi, ui = pcall(gm.getMiniMapUi)
    if okUi and ui and not ui:isDestroyed() then
      return ui
    end
  end
  if gm.minimapWidget and not gm.minimapWidget:isDestroyed() then
    return gm.minimapWidget
  end
  if gm.mapController and gm.mapController.ui and gm.mapController.ui.minimapBorder then
    local w = gm.mapController.ui.minimapBorder.minimap
    if w and not w:isDestroyed() then
      return w
    end
  end
  return nil
end

local function getCategoryMeta(catId)
  for _, c in ipairs(WorldMapNpcCategories or {}) do
    if c.id == catId then
      return c
    end
  end
  return { id = 'general', label = 'Geral', icon = '/images/game/minimap/flag1', color = '#cbd5e1' }
end

local function getRashidTodayNpc()
  local today = os.date('*t').wday
  for _, npc in ipairs(WorldMapNpcs or {}) do
    if npc.rashidDay == today then
      return npc
    end
  end
  return nil
end

local function updateRashidButton()
  if not rashidTodayBtn then return end
  local rashid = getRashidTodayNpc()
  if rashid then
    rashidTodayBtn:setText('Rashid hoje: ' .. (rashid.rashidDayName or rashid.city))
    rashidTodayBtn:setTooltip(string.format('Rashid hoje em %s (%d, %d, %d) - Clique para localizar', rashid.city, rashid.x, rashid.y, rashid.z))
    rashidTodayBtn:setEnabled(true)
  else
    rashidTodayBtn:setText('Rashid hoje: indisponível')
    rashidTodayBtn:setEnabled(false)
  end
end

local function updateWindowGeometry()
  if not worldMapWindow or worldMapWindow:isDestroyed() then return end
  local root = g_ui.getRootWidget()
  if not root then return end
  local rw = math.max(760, root:getWidth() - 32)
  local rh = math.max(520, root:getHeight() - 44)
  local targetW = math.min(rw, 1520)
  local targetH = math.min(rh, 940)
  worldMapWindow:setSize({ width = targetW, height = targetH })
  worldMapWindow:centerIn('parent')
end

local function ensureHighlightWidget()
  if highlightWidget and not highlightWidget:isDestroyed() then
    return highlightWidget
  end
  highlightWidget = g_ui.createWidget('WorldMapHighlight')
  highlightWidget:hide()
  return highlightWidget
end

local function updateHighlightOnMap()
  if not worldMinimap or worldMinimap:isDestroyed() then return end
  local hw = ensureHighlightWidget()
  local cam = worldMinimap:getCameraPosition()
  if selectedNpc and cam and cam.z == selectedNpc.z then
    if hw:getParent() ~= worldMinimap then
      if hw:getParent() then
        hw:getParent():removeChild(hw)
      end
      worldMinimap:addChild(hw)
    end
    hw:show()
    hw:raise()
    worldMinimap:centerInPosition(hw, { x = selectedNpc.x, y = selectedNpc.y, z = selectedNpc.z })
  else
    if hw:getParent() then
      hw:getParent():removeChild(hw)
    end
    hw:hide()
  end
end

local function updateSelectedCard()
  if not selectedNpcCard then return end
  if not selectedNpc then
    selectedNpcCard:hide()
    return
  end

  local meta = getCategoryMeta(selectedNpc.category)
  local selIcon = selectedNpcCard:getChildById('selIcon')
  local selTitle = selectedNpcCard:getChildById('selTitle')
  local selSub = selectedNpcCard:getChildById('selSub')
  local walkBtn = selectedNpcCard:getChildById('walkThereBtn')

  if selIcon then
    selIcon:setImageSource('/images/game/minimap/flag' .. tostring(selectedNpc.icon or 1))
  end

  local extra = ''
  if selectedNpc.itinerant and selectedNpc.rashidDay then
    local today = os.date('*t').wday
    if selectedNpc.rashidDay == today then
      extra = ' [ATIVO HOJE]'
    else
      extra = ' [' .. tostring(selectedNpc.rashidDayName or '') .. ']'
    end
  elseif selectedNpc.note and #selectedNpc.note > 0 then
    extra = ' (' .. selectedNpc.note .. ')'
  end

  if selTitle then
    selTitle:setText(string.format('%s - %s%s', selectedNpc.name, selectedNpc.role or meta.label, extra))
  end
  if selSub then
    selSub:setText(string.format('Cidade: %s | Coordenadas: %d, %d, %d', selectedNpc.city or 'Continente', selectedNpc.x, selectedNpc.y, selectedNpc.z))
  end
  if walkBtn then
    local player = g_game.getLocalPlayer()
    local ppos = player and player:getPosition() or nil
    local sameFloor = ppos and ppos.z == selectedNpc.z
    walkBtn:setEnabled(sameFloor == true)
    walkBtn:setTooltip(sameFloor and tr('Caminhar pelo minimapa até este NPC') or tr('Disponível apenas quando você está no mesmo andar (Z) do NPC'))
  end

  selectedNpcCard:show()
end

local function updateCameraHud()
  if not worldMinimap or worldMinimap:isDestroyed() then return end
  local cam = worldMinimap:getCameraPosition()
  local zoom = worldMinimap:getZoom()
  if cameraLabel and cam then
    cameraLabel:setText(string.format('Andar Z: %d | Centro: %d, %d | Zoom: %d', cam.z, cam.x, cam.y, zoom))
  end
  if playerPosLabel then
    local player = g_game.getLocalPlayer()
    local pos = player and player:getPosition() or nil
    if pos then
      playerPosLabel:setText(string.format('Sua Posição: %d, %d, %d', pos.x, pos.y, pos.z))
      if not worldMinimap:isDragging() then
        worldMinimap:setCrossPosition({ x = pos.x, y = pos.y, z = pos.z })
      end
    else
      playerPosLabel:setText('Sua Posição: --')
    end
  end
end

local function getQueryTerm()
  if not searchInput then return '' end
  return foldText((searchInput:getText() or ''):trim())
end

local function matchesFilters(npc, query, camZ)
  if not activeCategories[npc.category] then
    return false
  end
  if filterOnlyCurrentFloor and camZ and npc.z ~= camZ then
    return false
  end
  if query ~= '' then
    if not npc.search or not npc.search:find(query, 1, true) then
      return false
    end
  end
  return true
end

local function detachAllMarkers()
  if not worldMinimap then return end
  local layout = worldMinimap:getLayout()
  if layout and layout.disableUpdates then layout:disableUpdates() end
  for i = 1, #attachedMarkers do
    local w = attachedMarkers[i]
    if w and not w:isDestroyed() and w:getParent() == worldMinimap then
      worldMinimap:removeChild(w)
    end
  end
  attachedMarkers = {}
  if layout and layout.enableUpdates then
    layout:enableUpdates()
    layout:update()
  end
end

local function walkToWorldPos(destPos, hideAfter)
  if not destPos then return false end
  local player = g_game.getLocalPlayer()
  local ppos = player and player:getPosition() or nil
  if not player or not ppos or ppos.z ~= destPos.z then
    return false
  end
  if ppos.x == destPos.x and ppos.y == destPos.y then
    return true
  end

  local dist = math.max(math.abs(ppos.x - destPos.x), math.abs(ppos.y - destPos.y))
  if dist > 250 then
    if modules.game_textmessage then
      modules.game_textmessage.displayStatusMessage(tr('Destino muito distante (%d sqm). Câmera centralizada no ponto.', dist))
    end
    return false
  end

  local walked = false
  if g_map and g_map.findPath then
    local allowNull = PathFindFlags and PathFindFlags.AllowNullTiles or 1
    local okCode = PathFindResults and PathFindResults.Ok or 0
    local dirs, result = g_map.findPath(ppos, destPos, 1500, allowNull)
    if result == okCode and dirs and #dirs > 0 then
      local limit = math.min(#dirs, 80)
      local seg = {}
      for i = 1, limit do
        seg[i] = dirs[i]
      end
      g_game.autoWalk(seg, ppos)
      walked = true
    end
  end

  if not walked and player.autoWalk then
    walked = pcall(function() player:autoWalk(destPos) end)
  end

  if walked and cursorLabel then
    cursorLabel:setText(string.format('Caminhando para: %d, %d, %d', destPos.x, destPos.y, destPos.z))
    cursorLabel:setColor('#6ee7b7')
  end
  if walked and hideAfter then
    hide()
  end
  return walked
end

local function showNpcPopupMenu(npc, mousePos)
  local menu = g_ui.createWidget('PopupMenu')
  menu:setGameMenu(true)
  menu:addOption(tr('Centralizar em ') .. npc.name, function()
    focusNpc(npc)
  end)
  menu:addOption(tr('Marcar no Minimapa'), function()
    selectedNpc = npc
    markSelectedOnMinimap()
  end)
  local player = g_game.getLocalPlayer()
  local ppos = player and player:getPosition() or nil
  if ppos and ppos.z == npc.z then
    menu:addOption(tr('Caminhar até o local'), function()
      selectedNpc = npc
      walkToSelected()
    end)
  end
  if g_window and g_window.setClipboardText then
    menu:addSeparator()
    menu:addOption(tr('Copiar coordenadas'), function()
      g_window.setClipboardText(string.format('%d, %d, %d', npc.x, npc.y, npc.z))
      if modules.game_textmessage then
        modules.game_textmessage.displayStatusMessage(string.format('Coordenadas de %s copiadas: %d, %d, %d', npc.name, npc.x, npc.y, npc.z))
      end
    end)
  end
  menu:display(mousePos)
end

local function getOrCreateMarker(idx, npc)
  local marker = markerPool[idx]
  if not marker or marker:isDestroyed() then
    marker = g_ui.createWidget('WorldMapMarker')
    markerPool[idx] = marker
  end

  local today = os.date('*t').wday
  local isRashidToday = (npc.rashidDay and npc.rashidDay == today)
  local iconPath = '/images/game/minimap/flag' .. tostring(npc.icon or 1)
  marker:setImageSource(iconPath)
  marker:setId('wmNpc_' .. tostring(idx))
  marker:setPhantom(false)
  marker:setFocusable(false)
  marker:setDraggable(true)

  local meta = getCategoryMeta(npc.category)
  local tip = string.format('%s\nFunção: %s\nCidade: %s\nCoords: %d, %d, %d',
    npc.name, npc.role or meta.label, npc.city or 'Continente', npc.x, npc.y, npc.z)
  if npc.note and #npc.note > 0 then
    tip = tip .. '\nNota: ' .. npc.note .. (isRashidToday and ' (HOJE)' or '')
  end
  if npc.itinerant then
    tip = tip .. '\n[NPC Itinerante]'
  end
  marker:setTooltip(tip)
  marker.npc = npc
  marker.pos = { x = npc.x, y = npc.y, z = npc.z }

  if isRashidToday then
    marker:setSize({ width = 16, height = 16 })
    marker:setImageSize({ width = 16, height = 16 })
    marker:setBorderWidth(1)
    marker:setBorderColor('#fbbf24')
  else
    marker:setSize({ width = 14, height = 14 })
    marker:setImageSize({ width = 14, height = 14 })
    marker:setBorderWidth(0)
  end

  marker.onHoverChange = function(self, hovered)
    if hovered and self.npc then
      if cursorLabel then
        cursorLabel:setText(string.format('NPC: %s (%s) | %d, %d, %d', self.npc.name, self.npc.city or '', self.npc.x, self.npc.y, self.npc.z))
        cursorLabel:setColor('#fbbf24')
      end
    elseif cursorLabel then
      cursorLabel:setColor('#cbd5e1')
    end
  end

  marker.onMousePress = function(self, mousePos, mouseButton)
    self._clickPending = (mouseButton == MouseLeftButton or mouseButton == MouseRightButton)
    if worldMinimap and worldMinimap.onMousePress then
      worldMinimap:onMousePress(mousePos, mouseButton)
    end
    return false
  end

  marker.onDragEnter = function(self, mousePos)
    self._clickPending = false
    if worldMinimap and worldMinimap.onDragEnter then
      return worldMinimap:onDragEnter(mousePos)
    end
    return false
  end

  marker.onDragMove = function(self, mousePos, moved)
    if worldMinimap and worldMinimap.onDragMove then
      return worldMinimap:onDragMove(mousePos, moved)
    end
    return false
  end

  marker.onDragLeave = function(self, droppedWidget, mousePos)
    if worldMinimap and worldMinimap.onDragLeave then
      return worldMinimap:onDragLeave(droppedWidget, mousePos)
    end
    return false
  end

  marker.onMouseWheel = function(self, mousePos, direction)
    if worldMinimap and worldMinimap.onMouseWheel then
      return worldMinimap:onMouseWheel(mousePos, direction)
    end
    return false
  end

  marker.onMouseRelease = function(self, mousePos, mouseButton)
    local wasClick = self._clickPending
    self._clickPending = false
    if not wasClick or not self.npc or not self:containsPoint(mousePos) then
      return false
    end
    if worldMinimap then
      worldMinimap.allowNextRelease = false
    end
    releaseTextInputFocus(worldMapWindow, searchInput)
    if mouseButton == MouseLeftButton then
      focusNpc(self.npc)
      return true
    elseif mouseButton == MouseRightButton then
      showNpcPopupMenu(self.npc, mousePos)
      return true
    end
    return false
  end

  return marker
end

local function refreshVisibleMarkers()
  if not worldMinimap or not worldMapWindow or not worldMapWindow:isVisible() then
    return
  end

  local cam = worldMinimap:getCameraPosition()
  local camZ = cam and cam.z or 7
  local query = getQueryTerm()

  detachAllMarkers()

  local layout = worldMinimap:getLayout()
  if layout and layout.disableUpdates then layout:disableUpdates() end

  local count = 0
  for _, npc in ipairs(WorldMapNpcs or {}) do
    if npc.z == camZ and matchesFilters(npc, query, camZ) then
      count = count + 1
      local marker = getOrCreateMarker(count, npc)
      worldMinimap:insertChild(1, marker)
      worldMinimap:centerInPosition(marker, marker.pos)
      attachedMarkers[#attachedMarkers + 1] = marker
    end
  end

  if layout and layout.enableUpdates then
    layout:enableUpdates()
    layout:update()
  end

  updateHighlightOnMap()
end

local function refreshSidebarList()
  if not npcListScroll or not resultsCountLabel then return end

  local cam = worldMinimap and worldMinimap:getCameraPosition() or { z = 7 }
  local camZ = cam and cam.z or 7
  local query = getQueryTerm()
  local today = os.date('*t').wday

  local matches = {}
  for _, npc in ipairs(WorldMapNpcs or {}) do
    if matchesFilters(npc, query, camZ) then
      matches[#matches + 1] = npc
    end
  end

  table.sort(matches, function(a, b)
    local aRashid = (a.rashidDay == today) and 1 or 0
    local bRashid = (b.rashidDay == today) and 1 or 0
    if aRashid ~= bRashid then return aRashid > bRashid end

    local aFloor = (a.z == camZ) and 1 or 0
    local bFloor = (b.z == camZ) and 1 or 0
    if aFloor ~= bFloor then return aFloor > bFloor end

    return a.name < b.name
  end)

  npcListScroll:destroyChildren()

  local total = #matches
  local shown = math.min(total, MAX_LIST_RESULTS)
  if total == 0 then
    resultsCountLabel:setText('Nenhum NPC encontrado para o filtro atual.')
    local empty = g_ui.createWidget('Label', npcListScroll)
    empty:setText(tr('Tente outro termo (ex: bank, potion, boat, bless).'))
    empty:setColor('#9aa4b2')
    empty:setFont('verdana-11px-rounded')
    empty:setTextWrap(true)
    empty:setHeight(36)
    return
  end

  if total > shown then
    resultsCountLabel:setText(string.format('Exibindo %d de %d NPCs (refine a busca)', shown, total))
  else
    resultsCountLabel:setText(string.format('%d NPCs encontrados', total))
  end

  for i = 1, shown do
    local npc = matches[i]
    local row = g_ui.createWidget('WorldMapNpcRow', npcListScroll)
    local iconW = row:getChildById('icon')
    local nameW = row:getChildById('npcName')
    local floorW = row:getChildById('floorBadge')
    local metaW = row:getChildById('npcMeta')

    if iconW then
      iconW:setImageSource('/images/game/minimap/flag' .. tostring(npc.icon or 1))
    end
    local displayName = npc.name
    if npc.rashidDay == today then
      displayName = npc.name .. ' [HOJE]'
    elseif npc.rashidDay then
      displayName = npc.name .. ' (' .. (npc.city or '') .. ')'
    end
    if nameW then
      nameW:setText(displayName)
      if npc.rashidDay == today then
        nameW:setColor('#fbbf24')
      end
    end
    if floorW then
      floorW:setText('Z: ' .. tostring(npc.z))
    end
    if metaW then
      metaW:setText(string.format('%s - %s', npc.city or 'Continente', npc.role or ''))
    end

    local isSel = selectedNpc and selectedNpc.name == npc.name and selectedNpc.x == npc.x and selectedNpc.y == npc.y and selectedNpc.z == npc.z
    row:setOn(isSel == true)

    row.onMouseRelease = function(self, mousePos, mouseButton)
      if not self:containsPoint(mousePos) then return false end
      if mouseButton == MouseLeftButton then
        releaseTextInputFocus(worldMapWindow, searchInput)
        focusNpc(npc)
        return true
      elseif mouseButton == MouseRightButton then
        showNpcPopupMenu(npc, mousePos)
        return true
      end
      return false
    end
  end
end

local function refreshAll()
  refreshVisibleMarkers()
  refreshSidebarList()
  updateCameraHud()
  updateSelectedCard()
end

local function buildCategoryChips()
  if not categoriesPanel then return end
  categoriesPanel:destroyChildren()
  categoryChips = {}

  for _, cat in ipairs(WorldMapNpcCategories or {}) do
    activeCategories[cat.id] = true
    local chip = g_ui.createWidget('WorldMapCategoryChip', categoriesPanel)
    chip:setId('cat_' .. cat.id)
    chip:setOn(true)
    local icon = chip:getChildById('icon')
    local lbl = chip:getChildById('label')
    if icon then icon:setImageSource(cat.icon) end
    if lbl then
      lbl:setText(cat.label)
      lbl:setOn(true)
    end
    chip.onClick = function()
      activeCategories[cat.id] = not activeCategories[cat.id]
      chip:setOn(activeCategories[cat.id])
      if lbl then lbl:setOn(activeCategories[cat.id]) end
      refreshAll()
    end
    categoryChips[cat.id] = chip
  end
end

function setAllCategories(enabled)
  for _, cat in ipairs(WorldMapNpcCategories or {}) do
    activeCategories[cat.id] = enabled
    local chip = categoryChips[cat.id]
    if chip then
      chip:setOn(enabled)
      local lbl = chip:getChildById('label')
      if lbl then lbl:setOn(enabled) end
    end
  end
  refreshAll()
end

function focusNpc(npc)
  if not npc or not worldMinimap then return end
  selectedNpc = npc
  worldMinimap:setCameraPosition({ x = npc.x, y = npc.y, z = npc.z })
  if worldMinimap:getZoom() < 1 then
    worldMinimap:setZoom(1)
  end
  lastCameraFloor = npc.z
  refreshAll()
end

function locateRashidToday()
  local rashid = getRashidTodayNpc()
  if rashid then
    activeCategories['equipment'] = true
    local chip = categoryChips['equipment']
    if chip then
      chip:setOn(true)
      local lbl = chip:getChildById('label')
      if lbl then lbl:setOn(true) end
    end
    focusNpc(rashid)
  elseif modules.game_textmessage then
    modules.game_textmessage.displayStatusMessage(tr('Não foi possível determinar a cidade de Rashid hoje.'))
  end
end

function clearSelection()
  selectedNpc = nil
  updateHighlightOnMap()
  updateSelectedCard()
  refreshSidebarList()
end

function clearSearch()
  if searchInput then
    searchInput:setText('')
    releaseTextInputFocus(worldMapWindow, searchInput)
  end
  refreshAll()
end

function centerOnPlayer()
  if not worldMinimap then return end
  local player = g_game.getLocalPlayer()
  local pos = player and player:getPosition() or nil
  if pos then
    worldMinimap:setCameraPosition({ x = pos.x, y = pos.y, z = pos.z })
    lastCameraFloor = pos.z
    refreshVisibleMarkers()
    if filterOnlyCurrentFloor then
      refreshSidebarList()
    end
    updateCameraHud()
  end
end

function floorUp()
  if worldMinimap then
    worldMinimap:floorUp(1)
  end
end

function floorDown()
  if worldMinimap then
    worldMinimap:floorDown(1)
  end
end

function zoomIn()
  if worldMinimap then
    worldMinimap:zoomIn()
    updateCameraHud()
  end
end

function zoomOut()
  if worldMinimap then
    worldMinimap:zoomOut()
    updateCameraHud()
  end
end

function resetZoom()
  if worldMinimap then
    worldMinimap:setZoom(0)
    updateCameraHud()
  end
end

function markSelectedOnMinimap()
  if not selectedNpc then return end
  local minimap = getCornerMinimapWidget()
  if minimap and minimap.addFlag then
    local pos = { x = selectedNpc.x, y = selectedNpc.y, z = selectedNpc.z }
    minimap:addFlag(pos, selectedNpc.icon or 1, string.format('%s (%s)', selectedNpc.name, selectedNpc.role or 'NPC'))
    if modules.game_minimap and modules.game_minimap.saveMap then
      modules.game_minimap.saveMap()
    elseif minimap.save then
      pcall(function() minimap:save() end)
    end
    if modules.game_textmessage then
      modules.game_textmessage.displayStatusMessage(string.format('Marcador "%s" adicionado ao minimapa em %d, %d, %d.', selectedNpc.name, pos.x, pos.y, pos.z))
    end
  end
end

function walkToSelected()
  if not selectedNpc then return end
  local player = g_game.getLocalPlayer()
  if not player then return end
  local ppos = player:getPosition()
  if not ppos or ppos.z ~= selectedNpc.z then
    if modules.game_textmessage then
      modules.game_textmessage.displayFailureMessage(tr('Você precisa estar no mesmo andar (Z) do NPC para caminhar até ele.'))
    end
    return
  end
  walkToWorldPos({ x = selectedNpc.x, y = selectedNpc.y, z = selectedNpc.z }, true)
end

-- =====================================================================
-- FALLBACK DISCRETO DE NPCS NO MINIMAPA PEQUENO DO WEBCLIENT (MEHAH)
-- (No Desktop, game_minimap/minimap.lua faz isso nativamente!)
-- =====================================================================
local function clearWebCornerMarkers()
  for i = 1, #webCornerActive do
    local w = webCornerActive[i]
    if w and not w:isDestroyed() then
      local p = w:getParent()
      if p then p:removeChild(w) end
    end
  end
  webCornerActive = {}
end

local function isWebMehahMinimap()
  local gm = modules.game_minimap
  return gm and gm.mapController and not gm.npcToggleButton and not gm.loadMap
end

local function updateWebCornerToggleStyle()
  if not webCornerButton or webCornerButton:isDestroyed() then return end
  webCornerButton:setOn(webCornerShowNpcs == true)
  webCornerButton:setColor(webCornerShowNpcs and '#fbbf24' or '#94a3b8')
  webCornerButton:setTooltip(webCornerShowNpcs and tr('NPCs no minimapa: VISÍVEL (clique para ocultar)') or tr('NPCs no minimapa: OCULTO (clique para exibir)'))
end

local function updateWebCornerExpandStyle()
  if not webCornerExpandButton or webCornerExpandButton:isDestroyed() then return end
  local active = (worldMapWindow ~= nil and not worldMapWindow:isDestroyed() and worldMapWindow:isVisible())
  webCornerExpandButton:setOn(active)
  webCornerExpandButton:setColor(active and '#fbbf24' or '#93c5fd')
  webCornerExpandButton:setBorderColor(active and '#fbbf24' or '#334155')
  webCornerExpandButton:setTooltip(active and tr('Recolher mapa interativo expandido') or tr('Expandir mapa interativo com busca de NPCs'))
end

local function syncCornerExpandState(expanded)
  if modules.game_minimap and modules.game_minimap.setExpandButtonActive then
    modules.game_minimap.setExpandButtonActive(expanded)
  end
  updateWebCornerExpandStyle()
end

local function refreshWebCornerMarkers(force)
  if not isWebMehahMinimap() then return end
  local minimap = getCornerMinimapWidget()
  if not minimap then return end

  if not webCornerButton or webCornerButton:isDestroyed() then
    webCornerButton = g_ui.createWidget('UIButton', minimap)
    webCornerButton:setId('wmCornerNpcToggle')
    webCornerButton:setSize({ width = 26, height = 14 })
    webCornerButton:addAnchor(AnchorLeft, 'parent', AnchorLeft)
    webCornerButton:addAnchor(AnchorBottom, 'parent', AnchorBottom)
    webCornerButton:setMarginLeft(2)
    webCornerButton:setMarginBottom(2)
    webCornerButton:setText('NPC')
    webCornerButton:setFont('verdana-9px')
    webCornerButton:setBackgroundColor('#111317cc')
    webCornerButton:setBorderWidth(1)
    webCornerButton:setBorderColor('#334155')
    webCornerButton:setFocusable(false)
    webCornerButton.onClick = function()
      webCornerShowNpcs = not webCornerShowNpcs
      updateWebCornerToggleStyle()
      refreshWebCornerMarkers(true)
    end
    updateWebCornerToggleStyle()
    webCornerButton:raise()
  end
  if not webCornerExpandButton or webCornerExpandButton:isDestroyed() then
    webCornerExpandButton = g_ui.createWidget('UIButton', minimap)
    webCornerExpandButton:setId('wmCornerExpandMap')
    webCornerExpandButton:setSize({ width = 46, height = 14 })
    webCornerExpandButton:addAnchor(AnchorLeft, 'wmCornerNpcToggle', AnchorRight)
    webCornerExpandButton:addAnchor(AnchorBottom, 'parent', AnchorBottom)
    webCornerExpandButton:setMarginLeft(2)
    webCornerExpandButton:setMarginBottom(2)
    webCornerExpandButton:setText('Expandir')
    webCornerExpandButton:setFont('verdana-9px')
    webCornerExpandButton:setBackgroundColor('#111317cc')
    webCornerExpandButton:setBorderWidth(1)
    webCornerExpandButton:setBorderColor('#334155')
    webCornerExpandButton:setFocusable(false)
    webCornerExpandButton.onClick = function()
      toggle()
    end
    updateWebCornerExpandStyle()
    webCornerExpandButton:raise()
  end

  if not webCornerShowNpcs or not g_game.isOnline() then
    clearWebCornerMarkers()
    if webCornerButton and not webCornerButton:isDestroyed() then webCornerButton:raise() end
    if webCornerExpandButton and not webCornerExpandButton:isDestroyed() then webCornerExpandButton:raise() end
    return
  end

  local cam = minimap:getCameraPosition()
  local player = g_game.getLocalPlayer()
  local ref = (cam and cam.x and cam.x > 0) and cam or (player and player:getPosition())
  if not ref then return end

  if not force and webCornerLastZ == ref.z and webCornerLastX and webCornerLastY then
    if math.abs(ref.x - webCornerLastX) < 24 and math.abs(ref.y - webCornerLastY) < 24 then
      return
    end
  end

  webCornerLastZ = ref.z
  webCornerLastX = ref.x
  webCornerLastY = ref.y

  clearWebCornerMarkers()
  local range = minimap.fullMapView and 900 or 120
  local idx = 0
  for _, npc in ipairs(WorldMapNpcs or {}) do
    if npc.z == ref.z and math.abs(npc.x - ref.x) <= range and math.abs(npc.y - ref.y) <= range then
      idx = idx + 1
      local w = webCornerMarkerPool[idx]
      if not w or w:isDestroyed() then
        w = g_ui.createWidget('UIWidget')
        w:setSize({ width = 8, height = 8 })
        w:setImageSize({ width = 8, height = 8 })
        w:setPhantom(false)
        w:setFocusable(false)
        w:setDraggable(true)
        w.onMouseWheel = function(_, mousePos, dir)
          if minimap and minimap.onMouseWheel then return minimap:onMouseWheel(mousePos, dir) end
          return false
        end
        w.onDragEnter = function(_, mousePos)
          if minimap and minimap.onDragEnter then return minimap:onDragEnter(mousePos) end
          return false
        end
        w.onDragMove = function(_, mousePos, moved)
          if minimap and minimap.onDragMove then return minimap:onDragMove(mousePos, moved) end
          return false
        end
        w.onDragLeave = function(_, dw, mousePos)
          if minimap and minimap.onDragLeave then return minimap:onDragLeave(dw, mousePos) end
          return false
        end
        w.onMouseRelease = function(_, mousePos, btn)
          if minimap and minimap.onMouseRelease then
            minimap.allowNextRelease = true
            return minimap:onMouseRelease(mousePos, btn)
          end
          return false
        end
        webCornerMarkerPool[idx] = w
      end
      w:setImageSource('/images/game/minimap/flag' .. tostring(npc.icon or 1))
      w:setTooltip(string.format('%s (%s) - %d, %d, %d', npc.name, npc.role or 'NPC', npc.x, npc.y, npc.z))
      minimap:insertChild(1, w)
      minimap:centerInPosition(w, { x = npc.x, y = npc.y, z = npc.z })
      webCornerActive[#webCornerActive + 1] = w
    end
  end
  if webCornerButton and not webCornerButton:isDestroyed() then
    webCornerButton:raise()
  end
  if webCornerExpandButton and not webCornerExpandButton:isDestroyed() then
    webCornerExpandButton:raise()
  end
end

local function onPlayerPositionChange(player, newPos)
  if worldMapWindow and worldMapWindow:isVisible() then
    updateCameraHud()
    updateSelectedCard()
  end
  if isWebMehahMinimap() then
    refreshWebCornerMarkers(false)
  end
end

local function ensureMinimapLoaded()
  if minimapSyncDone then return end
  minimapSyncDone = true
  if modules.game_minimap and modules.game_minimap.loadMap then
    if not modules.game_minimap.loaded then
      pcall(modules.game_minimap.loadMap)
    end
    return
  end
  -- Fallback para WebClient / cliente sem loaded flag
  local clientVersion = g_game.getClientVersion and g_game.getClientVersion() or 1100
  local candidates = {
    '/data/minimap.otmm',
    '/minimap' .. tostring(clientVersion) .. '.otmm',
    '/minimap.otmm',
  }
  for _, path in ipairs(candidates) do
    if g_resources.fileExists(path) then
      local ok, loaded = pcall(g_minimap.loadOtmm, path)
      if ok and loaded then
        break
      end
    end
  end
end

function isVisible()
  return worldMapWindow ~= nil and not worldMapWindow:isDestroyed() and worldMapWindow:isVisible()
end

function show()
  if not worldMapWindow then return end
  ensureMinimapLoaded()
  updateWindowGeometry()
  updateRashidButton()
  worldMapWindow:show()
  worldMapWindow:raise()
  if topMenuButton then
    topMenuButton:setOn(true)
  end
  syncCornerExpandState(true)

  if not initializedCamera then
    initializedCamera = true
    local player = g_game.getLocalPlayer()
    local pos = player and player:getPosition() or { x = 32369, y = 32241, z = 7 }
    worldMinimap:setZoom(0)
    worldMinimap:setCameraPosition({ x = pos.x, y = pos.y, z = pos.z })
    lastCameraFloor = pos.z
  end

  refreshAll()
end

function hide()
  if not worldMapWindow then return end
  releaseTextInputFocus(worldMapWindow, searchInput)
  worldMapWindow:hide()
  if topMenuButton then
    topMenuButton:setOn(false)
  end
  syncCornerExpandState(false)
end

function toggle()
  if not worldMapWindow then return end
  if not g_game.isOnline() then return end
  if worldMapWindow:isVisible() then
    hide()
  else
    show()
  end
end

local function onKeyPageUp()
  if not worldMapWindow or not worldMapWindow:isVisible() or isTextEditFocused() then
    return false
  end
  floorUp()
  return true
end

local function onKeyPageDown()
  if not worldMapWindow or not worldMapWindow:isVisible() or isTextEditFocused() then
    return false
  end
  floorDown()
  return true
end

local function onKeyEscape()
  if not worldMapWindow or not worldMapWindow:isVisible() then
    return false
  end
  if isTerminalActive() then
    return false
  end
  if searchInput and searchInput:isFocused() then
    releaseTextInputFocus(worldMapWindow, searchInput)
    return true
  end
  hide()
  return true
end

local function onGameStart()
  initializedCamera = false
  minimapSyncDone = false
  selectedNpc = nil
  updateRashidButton()
  if isWebMehahMinimap() then
    if webCornerEvent then removeEvent(webCornerEvent) end
    webCornerEvent = scheduleEvent(function()
      webCornerEvent = nil
      refreshWebCornerMarkers(true)
    end, 700)
  end
end

local function onGameEnd()
  initializedCamera = false
  minimapSyncDone = false
  selectedNpc = nil
  detachAllMarkers()
  clearWebCornerMarkers()
  webCornerLastZ = nil
  webCornerLastX = nil
  webCornerLastY = nil
  if webCornerEvent then
    removeEvent(webCornerEvent)
    webCornerEvent = nil
  end
  hide()
end

function init()
  g_ui.importStyle('worldmap')

  local root = g_ui.getRootWidget()
  worldMapWindow = g_ui.createWidget('WorldMapWindow', root)
  worldMapWindow:hide()

  worldMapWindow.onFocusChange = function(self, focused)
    if not focused then
      self:setFocusable(false)
    end
  end

  worldMinimap = worldMapWindow:recursiveGetChildById('worldMinimap')
  mapControlsBar = worldMapWindow:recursiveGetChildById('mapControlsBar')
  searchInput = worldMapWindow:recursiveGetChildById('searchInput')
  currentFloorCheck = worldMapWindow:recursiveGetChildById('currentFloorCheck')
  walkOnClickCheck = worldMapWindow:recursiveGetChildById('walkOnClickCheck')
  npcListScroll = worldMapWindow:recursiveGetChildById('npcListScroll')
  resultsCountLabel = worldMapWindow:recursiveGetChildById('resultsCountLabel')
  playerPosLabel = worldMapWindow:recursiveGetChildById('playerPosLabel')
  rashidTodayBtn = worldMapWindow:recursiveGetChildById('rashidTodayBtn')
  cameraLabel = worldMapWindow:recursiveGetChildById('cameraLabel')
  cursorLabel = worldMapWindow:recursiveGetChildById('cursorLabel')
  selectedNpcCard = worldMapWindow:recursiveGetChildById('selectedNpcCard')
  categoriesPanel = worldMapWindow:recursiveGetChildById('categoriesPanel')

  attachTextInputFocus(worldMapWindow, searchInput)

  if searchInput then
    searchInput.onTextChange = function()
      if searchDebounceEvent then
        removeEvent(searchDebounceEvent)
      end
      searchDebounceEvent = scheduleEvent(function()
        searchDebounceEvent = nil
        refreshAll()
      end, 80)
    end
    searchInput.onKeyPress = function(self, keyCode)
      if keyCode == KeyEscape then
        releaseTextInputFocus(worldMapWindow, self)
        return true
      end
      return false
    end
  end

  if currentFloorCheck then
    currentFloorCheck:setChecked(false)
    currentFloorCheck.onCheckChange = function(self, checked)
      filterOnlyCurrentFloor = checked == true
      refreshAll()
    end
  end

  if walkOnClickCheck then
    walkOnClickCheck:setChecked(true)
    walkOnClickEnabled = true
    walkOnClickCheck.onCheckChange = function(self, checked)
      walkOnClickEnabled = checked == true
    end
  end

  if mapControlsBar then
    mapControlsBar.onMouseWheel = function(self, mousePos, direction)
      if worldMinimap and worldMinimap.onMouseWheel then
        return worldMinimap:onMouseWheel(mousePos, direction)
      end
      return false
    end
  end

  buildCategoryChips()

  if worldMinimap then
    worldMinimap:setDraggable(true)
    worldMinimap:setPhantom(false)

    worldMinimap.onMousePress = function(self, mousePos, mouseButton)
      if not self:isDragging() and (mouseButton == MouseLeftButton or mouseButton == MouseRightButton) then
        self.allowNextRelease = true
      end
      return false
    end

    worldMinimap.onDragEnter = function(self, mousePos)
      self.allowNextRelease = false
      self.dragReference = { x = mousePos.x, y = mousePos.y }
      self.dragCameraReference = self:getCameraPosition()
      return true
    end

    worldMinimap.onDragMove = function(self, mousePos, moved)
      local ref = self.dragReference
      local camRef = self.dragCameraReference
      if not ref or not camRef then
        self.dragReference = { x = mousePos.x, y = mousePos.y }
        self.dragCameraReference = self:getCameraPosition()
        return true
      end
      local scale = self:getScale()
      if not scale or scale <= 0 then
        scale = 1
      end
      local dx = (ref.x - mousePos.x) / scale
      local dy = (ref.y - mousePos.y) / scale
      local nextX = clampCoord(math.floor(camRef.x + dx + 0.5), 1, 65535)
      local nextY = clampCoord(math.floor(camRef.y + dy + 0.5), 1, 65535)
      self:setCameraPosition({ x = nextX, y = nextY, z = camRef.z })
      return true
    end

    worldMinimap.onDragLeave = function(self, droppedWidget, mousePos)
      return true
    end

    worldMinimap.onMouseWheel = function(self, mousePos, direction)
      if g_keyboard.isCtrlPressed() then
        if direction == MouseWheelDown then
          self:floorUp(1)
        elseif direction == MouseWheelUp then
          self:floorDown(1)
        end
      else
        if direction == MouseWheelUp then
          self:zoomIn()
        elseif direction == MouseWheelDown then
          self:zoomOut()
        end
      end
      updateCameraHud()
      return true
    end

    worldMinimap.onCameraPositionChange = function(self, cameraPos)
      if not worldMapWindow or not worldMapWindow:isVisible() then
        return
      end
      updateCameraHud()
      if cameraPos and cameraPos.z ~= lastCameraFloor then
        lastCameraFloor = cameraPos.z
        refreshVisibleMarkers()
        if filterOnlyCurrentFloor then
          refreshSidebarList()
        end
      elseif highlightWidget and highlightWidget:isVisible() and highlightWidget:getParent() == worldMinimap and selectedNpc then
        worldMinimap:centerInPosition(highlightWidget, { x = selectedNpc.x, y = selectedNpc.y, z = selectedNpc.z })
      end
    end

    worldMinimap.onZoomChange = function(self, zoom)
      if worldMapWindow and worldMapWindow:isVisible() then
        updateCameraHud()
        updateHighlightOnMap()
      end
    end

    worldMinimap.onMouseMove = function(self, mousePos)
      if not worldMapWindow or not worldMapWindow:isVisible() or not cursorLabel then
        return false
      end
      local mapPos = self:getTilePosition(mousePos)
      if mapPos then
        cursorLabel:setText(string.format('Cursor: %d, %d, %d', mapPos.x, mapPos.y, mapPos.z))
      end
      return false
    end

    worldMinimap.onMouseRelease = function(self, mousePos, mouseButton)
      releaseTextInputFocus(worldMapWindow, searchInput)
      if not self.allowNextRelease then
        return true
      end
      self.allowNextRelease = false
      if not self:containsPoint(mousePos) then
        return false
      end
      local mapPos = self:getTilePosition(mousePos)
      if not mapPos then
        return true
      end

      if mouseButton == MouseLeftButton then
        local player = g_game.getLocalPlayer()
        local ppos = player and player:getPosition() or nil
        local tryWalk = walkOnClickEnabled and not g_keyboard.isAltPressed() and ppos and ppos.z == mapPos.z
        if tryWalk and walkToWorldPos(mapPos, false) then
          return true
        end
        self:setCameraPosition({ x = mapPos.x, y = mapPos.y, z = mapPos.z })
        updateCameraHud()
        if cursorLabel then
          cursorLabel:setText(string.format('Centro: %d, %d, %d', mapPos.x, mapPos.y, mapPos.z))
          cursorLabel:setColor('#93c5fd')
        end
        return true
      elseif mouseButton == MouseRightButton then
        local menu = g_ui.createWidget('PopupMenu')
        menu:setGameMenu(true)
        menu:addOption(tr('Centralizar aqui'), function()
          self:setCameraPosition(mapPos)
          updateCameraHud()
        end)
        local player = g_game.getLocalPlayer()
        local ppos = player and player:getPosition() or nil
        if ppos and ppos.z == mapPos.z then
          menu:addOption(tr('Caminhar até aqui'), function()
            walkToWorldPos(mapPos, false)
          end)
        end
        menu:addOption(tr('Marcar este ponto no Minimapa'), function()
          local minimap = getCornerMinimapWidget()
          if minimap and minimap.createFlagWindow then
            minimap:createFlagWindow(mapPos)
          end
        end)
        if g_window and g_window.setClipboardText then
          menu:addOption(tr('Copiar coordenadas'), function()
            g_window.setClipboardText(string.format('%d, %d, %d', mapPos.x, mapPos.y, mapPos.z))
            if modules.game_textmessage then
              modules.game_textmessage.displayStatusMessage(string.format('Coordenadas copiadas: %d, %d, %d', mapPos.x, mapPos.y, mapPos.z))
            end
          end)
        end
        menu:display(mousePos)
        return true
      end
      return true
    end
  end

  if modules.client_topmenu then
    topMenuButton = modules.client_topmenu.addRightGameToggleButton(
      'worldMapButton',
      tr('Mapa Interativo'),
      '/images/options/button_worldmap',
      toggle,
      false,
      5
    )
    if topMenuButton then
      topMenuButton:setOn(false)
    end
  end

  connect(g_game, {
    onGameStart = onGameStart,
    onGameEnd = onGameEnd,
  })
  connect(LocalPlayer, {
    onPositionChange = onPlayerPositionChange,
  })
  if root then
    connect(root, { onGeometryChange = updateWindowGeometry })
  end

  g_keyboard.bindKeyDown('PageUp', onKeyPageUp)
  g_keyboard.bindKeyDown('PageDown', onKeyPageDown)
  g_keyboard.bindKeyDown('Escape', onKeyEscape)

  if g_game.isOnline() then
    onGameStart()
  end
end

function terminate()
  if searchDebounceEvent then
    removeEvent(searchDebounceEvent)
    searchDebounceEvent = nil
  end
  if webCornerEvent then
    removeEvent(webCornerEvent)
    webCornerEvent = nil
  end

  g_keyboard.unbindKeyDown('PageUp', onKeyPageUp)
  g_keyboard.unbindKeyDown('PageDown', onKeyPageDown)
  g_keyboard.unbindKeyDown('Escape', onKeyEscape)

  disconnect(g_game, {
    onGameStart = onGameStart,
    onGameEnd = onGameEnd,
  })
  disconnect(LocalPlayer, {
    onPositionChange = onPlayerPositionChange,
  })
  local root = g_ui.getRootWidget()
  if root then
    disconnect(root, { onGeometryChange = updateWindowGeometry })
  end

  detachAllMarkers()
  for _, w in pairs(markerPool) do
    if w and not w:isDestroyed() then
      w:destroy()
    end
  end
  markerPool = {}

  clearWebCornerMarkers()
  for _, w in pairs(webCornerMarkerPool) do
    if w and not w:isDestroyed() then
      w:destroy()
    end
  end
  webCornerMarkerPool = {}
  if webCornerExpandButton and not webCornerExpandButton:isDestroyed() then
    webCornerExpandButton:destroy()
  end
  webCornerExpandButton = nil
  if webCornerButton and not webCornerButton:isDestroyed() then
    webCornerButton:destroy()
  end
  webCornerButton = nil

  if highlightWidget and not highlightWidget:isDestroyed() then
    highlightWidget:destroy()
  end
  highlightWidget = nil

  if topMenuButton and not topMenuButton:isDestroyed() then
    topMenuButton:destroy()
  end
  topMenuButton = nil

  if worldMapWindow and not worldMapWindow:isDestroyed() then
    worldMapWindow:destroy()
  end
  worldMapWindow = nil
  worldMinimap = nil
  mapControlsBar = nil
end
