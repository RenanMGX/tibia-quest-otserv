minimapWidget = nil
minimapButton = nil
minimapWindow = nil
fullmapView = false
loaded = false
oldZoom = nil
oldPos = nil

npcToggleButton = nil
expandMapButton = nil
local npcByFloor = nil
local npcMarkerPool = {}
local activeNpcMarkers = {}
local showNpcMarkers = true
local lastNpcFloor = nil
local lastNpcCamX = nil
local lastNpcCamY = nil
local lastNpcFullmap = nil

local function loadNpcCatalog()
  if npcByFloor then
    return npcByFloor
  end
  npcByFloor = {}
  local dataPath = '/modules/game_worldmap/npcs_map_data.lua'
  if not g_resources.fileExists(dataPath) then
    return npcByFloor
  end
  local code = g_resources.readFileContents(dataPath)
  if type(code) ~= 'string' or #code == 0 then
    return npcByFloor
  end

  local env = {}
  local okLoad = pcall(function()
    if setfenv and loadstring then
      local chunk = assert(loadstring(code, 'npcs_map_data'))
      setfenv(chunk, env)
      chunk()
    else
      local chunk = assert(load(code, 'npcs_map_data', 't', env))
      chunk()
    end
  end)
  if not okLoad or type(env.WorldMapNpcs) ~= 'table' then
    return npcByFloor
  end

  for _, npc in ipairs(env.WorldMapNpcs) do
    if npc and npc.z and npc.x and npc.y then
      local z = npc.z
      if not npcByFloor[z] then
        npcByFloor[z] = {}
      end
      npcByFloor[z][#npcByFloor[z] + 1] = npc
    end
  end
  return npcByFloor
end

local function clearNpcMarkers()
  if not minimapWidget or minimapWidget:isDestroyed() then
    activeNpcMarkers = {}
    return
  end
  local layout = minimapWidget:getLayout()
  if layout and layout.disableUpdates then layout:disableUpdates() end
  for i = 1, #activeNpcMarkers do
    local w = activeNpcMarkers[i]
    if w and not w:isDestroyed() and w:getParent() == minimapWidget then
      minimapWidget:removeChild(w)
    end
  end
  activeNpcMarkers = {}
  if layout and layout.enableUpdates then
    layout:enableUpdates()
    layout:update()
  end
end

local function destroyNpcMarkerPool()
  clearNpcMarkers()
  for _, w in pairs(npcMarkerPool) do
    if w and not w:isDestroyed() then
      w:destroy()
    end
  end
  npcMarkerPool = {}
end

local function getOrCreateCornerNpcMarker(idx, npc, iconPx)
  local marker = npcMarkerPool[idx]
  if not marker or marker:isDestroyed() then
    marker = g_ui.createWidget('UIWidget')
    npcMarkerPool[idx] = marker
    marker.onMousePress = function(self, pos, button)
      if minimapWidget and minimapWidget.onMousePress then
        return minimapWidget:onMousePress(pos, button)
      end
      return false
    end
    marker.onMouseRelease = function(self, pos, button)
      if minimapWidget and minimapWidget.onMouseRelease then
        return minimapWidget:onMouseRelease(pos, button)
      end
      return false
    end
    marker.onMouseWheel = function(self, pos, dir)
      if minimapWidget and minimapWidget.onMouseWheel then
        minimapWidget:onMouseWheel(pos, dir)
        return true
      end
      return false
    end
    marker.onDragEnter = function(self, pos)
      if minimapWidget and minimapWidget.onDragEnter then
        return minimapWidget:onDragEnter(pos)
      end
      return false
    end
    marker.onDragMove = function(self, pos, moved)
      if minimapWidget and minimapWidget.onDragMove then
        return minimapWidget:onDragMove(pos, moved)
      end
      return false
    end
    marker.onDragLeave = function(self, widget, pos)
      if minimapWidget and minimapWidget.onDragLeave then
        return minimapWidget:onDragLeave(widget, pos)
      end
      return false
    end
  end

  marker:setId('mmNpc_' .. tostring(idx))
  marker:setSize({ width = iconPx, height = iconPx })
  marker:setImageSize({ width = iconPx, height = iconPx })
  marker:setImageSource('/images/game/minimap/flag' .. tostring(npc.icon or 1))
  marker:setPhantom(false)
  marker:setFocusable(false)
  marker:setDraggable(true)
  marker:setTooltip(string.format('%s\n%s (%s) - %d, %d, %d',
    tostring(npc.name or 'NPC'),
    tostring(npc.role or 'NPC'),
    tostring(npc.city or 'Continente'),
    npc.x, npc.y, npc.z))
  return marker
end

local function updateNpcToggleStyle()
  if not npcToggleButton or npcToggleButton:isDestroyed() then return end
  npcToggleButton:setOn(showNpcMarkers == true)
  npcToggleButton:setColor(showNpcMarkers and '#fbbf24' or '#94a3b8')
  npcToggleButton:setBorderColor(showNpcMarkers and '#fbbf24' or '#334155')
  npcToggleButton:setTooltip(showNpcMarkers and tr('NPCs no minimapa: ATIVADO (clique para ocultar)') or tr('NPCs no minimapa: OCULTO (clique para exibir)'))
end

local function saveNpcTogglePref()
  local node = g_settings.getNode('MinimapNpcs') or {}
  node.showNpcs = showNpcMarkers
  g_settings.setNode('MinimapNpcs', node)
  g_settings.save()
end

local function loadNpcTogglePref()
  local node = g_settings.getNode('MinimapNpcs')
  if type(node) == 'table' and node.showNpcs ~= nil then
    showNpcMarkers = (node.showNpcs == true)
  else
    showNpcMarkers = true
  end
  updateNpcToggleStyle()
end

local function refreshNpcMarkers(force)
  if not minimapWidget or minimapWidget:isDestroyed() then return end
  if not g_game.isOnline() or not showNpcMarkers then
    clearNpcMarkers()
    lastNpcFloor = nil
    lastNpcCamX = nil
    lastNpcCamY = nil
    lastNpcFullmap = nil
    if npcToggleButton and not npcToggleButton:isDestroyed() then npcToggleButton:raise() end
    if expandMapButton and not expandMapButton:isDestroyed() then expandMapButton:raise() end
    return
  end

  local catalog = loadNpcCatalog()
  local cam = minimapWidget:getCameraPosition()
  local player = g_game.getLocalPlayer()
  local ppos = player and player:getPosition() or nil
  local ref = (cam and cam.x and cam.x > 0) and cam or ppos
  if not ref then return end

  if not force and lastNpcFloor == ref.z and lastNpcFullmap == fullmapView and lastNpcCamX and lastNpcCamY then
    if math.abs(ref.x - lastNpcCamX) < 24 and math.abs(ref.y - lastNpcCamY) < 24 then
      return
    end
  end

  lastNpcFloor = ref.z
  lastNpcCamX = ref.x
  lastNpcCamY = ref.y
  lastNpcFullmap = fullmapView

  clearNpcMarkers()

  local list = catalog[ref.z]
  if not list or #list == 0 then
    return
  end

  local layout = minimapWidget:getLayout()
  if layout and layout.disableUpdates then layout:disableUpdates() end

  local range = fullmapView and 2000 or 135
  local iconPx = fullmapView and 12 or 9
  local idx = 0
  for i = 1, #list do
    local npc = list[i]
    if math.abs(npc.x - ref.x) <= range and math.abs(npc.y - ref.y) <= range then
      idx = idx + 1
      local marker = getOrCreateCornerNpcMarker(idx, npc, iconPx)
      minimapWidget:insertChild(1, marker)
      minimapWidget:centerInPosition(marker, { x = npc.x, y = npc.y, z = npc.z })
      activeNpcMarkers[#activeNpcMarkers + 1] = marker
    end
  end

  if layout and layout.enableUpdates then
    layout:enableUpdates()
    layout:update()
  end

  if npcToggleButton and not npcToggleButton:isDestroyed() then
    npcToggleButton:raise()
  end
  if expandMapButton and not expandMapButton:isDestroyed() then
    expandMapButton:raise()
  end
end

function toggleNpcMarkers()
  showNpcMarkers = not showNpcMarkers
  updateNpcToggleStyle()
  saveNpcTogglePref()
  refreshNpcMarkers(true)
end

function setExpandButtonActive(expanded)
  if not expandMapButton or expandMapButton:isDestroyed() then return end
  local active = (expanded == true)
  expandMapButton:setOn(active)
  expandMapButton:setColor(active and '#fbbf24' or '#93c5fd')
  expandMapButton:setBorderColor(active and '#fbbf24' or '#334155')
  expandMapButton:setTooltip(active and tr('Recolher mapa interativo expandido') or tr('Expandir mapa interativo com busca de NPCs'))
end

local function createNpcToggleButton()
  if not minimapWidget or minimapWidget:isDestroyed() then return end
  if not npcToggleButton or npcToggleButton:isDestroyed() then
    npcToggleButton = g_ui.createWidget('UIButton', minimapWidget)
    npcToggleButton:setId('npcToggleButton')
    npcToggleButton:setSize({ width = 28, height = 16 })
    npcToggleButton:addAnchor(AnchorLeft, 'parent', AnchorLeft)
    npcToggleButton:addAnchor(AnchorBottom, 'parent', AnchorBottom)
    npcToggleButton:setMarginLeft(4)
    npcToggleButton:setMarginBottom(4)
    npcToggleButton:setText('NPC')
    npcToggleButton:setFont('verdana-9px')
    npcToggleButton:setBackgroundColor('#111317dd')
    npcToggleButton:setBorderWidth(1)
    npcToggleButton:setFocusable(false)
    npcToggleButton.onClick = toggleNpcMarkers
    updateNpcToggleStyle()
    npcToggleButton:raise()
  end
  if not expandMapButton or expandMapButton:isDestroyed() then
    expandMapButton = g_ui.createWidget('UIButton', minimapWidget)
    expandMapButton:setId('expandMapButton')
    expandMapButton:setSize({ width = 54, height = 16 })
    expandMapButton:addAnchor(AnchorLeft, 'npcToggleButton', AnchorRight)
    expandMapButton:addAnchor(AnchorBottom, 'parent', AnchorBottom)
    expandMapButton:setMarginLeft(4)
    expandMapButton:setMarginBottom(4)
    expandMapButton:setText('Expandir')
    expandMapButton:setFont('verdana-9px')
    expandMapButton:setBackgroundColor('#111317dd')
    expandMapButton:setBorderWidth(1)
    expandMapButton:setFocusable(false)
    expandMapButton.onClick = function()
      if modules.game_worldmap and modules.game_worldmap.toggle then
        if fullmapView then
          toggleFullMap()
        end
        modules.game_worldmap.toggle()
      elseif toggleFullMap then
        toggleFullMap()
      end
    end
    local isExp = modules.game_worldmap and modules.game_worldmap.isVisible and modules.game_worldmap.isVisible()
    setExpandButtonActive(isExp)
    expandMapButton:raise()
  end
end

function init()
  minimapWindow = g_ui.loadUI('minimap', modules.game_interface.getRightPanel())
  minimapWindow:setContentMinimumHeight(64)

  if not minimapWindow.forceOpen then
    minimapButton = modules.client_topmenu.addRightGameToggleButton('minimapButton', 
      tr('Minimap') .. ' (Ctrl+M)', '/images/topbuttons/minimap', toggle)
    minimapButton:setOn(true)
  end

  minimapWidget = minimapWindow:recursiveGetChildById('minimap')
  createNpcToggleButton()
  loadNpcTogglePref()

  minimapWidget.onCameraPositionChange = function(self, cameraPos)
    if self.cross then
      self:setCrossPosition(self.cross.pos)
    end
    refreshNpcMarkers(false)
  end

  local gameRootPanel = modules.game_interface.getRootPanel()
  g_keyboard.bindKeyPress('Alt+Left', function() minimapWidget:move(1,0) end, gameRootPanel)
  g_keyboard.bindKeyPress('Alt+Right', function() minimapWidget:move(-1,0) end, gameRootPanel)
  g_keyboard.bindKeyPress('Alt+Up', function() minimapWidget:move(0,1) end, gameRootPanel)
  g_keyboard.bindKeyPress('Alt+Down', function() minimapWidget:move(0,-1) end, gameRootPanel)
  g_keyboard.bindKeyDown('Ctrl+M', toggle)
  g_keyboard.bindKeyDown('Ctrl+Shift+M', toggleFullMap)

  minimapWindow:setup()

  connect(g_game, {
    onGameStart = online,
    onGameEnd = offline,
  })

  connect(LocalPlayer, {
    onPositionChange = updateCameraPosition
  })

  if g_game.isOnline() then
    online()
  end
end

function terminate()
  if g_game.isOnline() then
    saveMap()
  end

  destroyNpcMarkerPool()
  if expandMapButton and not expandMapButton:isDestroyed() then
    expandMapButton:destroy()
  end
  expandMapButton = nil
  if npcToggleButton and not npcToggleButton:isDestroyed() then
    npcToggleButton:destroy()
  end
  npcToggleButton = nil

  disconnect(g_game, {
    onGameStart = online,
    onGameEnd = offline,
  })

  disconnect(LocalPlayer, {
    onPositionChange = updateCameraPosition
  })

  local gameRootPanel = modules.game_interface.getRootPanel()
  g_keyboard.unbindKeyPress('Alt+Left', gameRootPanel)
  g_keyboard.unbindKeyPress('Alt+Right', gameRootPanel)
  g_keyboard.unbindKeyPress('Alt+Up', gameRootPanel)
  g_keyboard.unbindKeyPress('Alt+Down', gameRootPanel)
  g_keyboard.unbindKeyDown('Ctrl+M')
  g_keyboard.unbindKeyDown('Ctrl+Shift+M')

  minimapWindow:destroy()
  if minimapButton then
    minimapButton:destroy()
  end
end

function toggle()
  if not minimapButton then return end
  if minimapButton:isOn() then
    minimapWindow:close()
    minimapButton:setOn(false)
  else
    minimapWindow:open()
    minimapButton:setOn(true)
  end
end

function onMiniWindowClose()
  if minimapButton then
    minimapButton:setOn(false)
  end
end

function online()
  loadNpcTogglePref()
  local isExp = modules.game_worldmap and modules.game_worldmap.isVisible and modules.game_worldmap.isVisible()
  setExpandButtonActive(isExp)
  loadMap()
  updateCameraPosition()
  refreshNpcMarkers(true)
end

function offline()
  saveMap()
  clearNpcMarkers()
  lastNpcFloor = nil
  lastNpcCamX = nil
  lastNpcCamY = nil
  lastNpcFullmap = nil
end

function loadMap()
  local clientVersion = g_game.getClientVersion()

  g_minimap.clean()
  loaded = false

  local minimapFile = '/minimap.otmm'
  local dataMinimapFile = '/data' .. minimapFile
  local versionedMinimapFile = '/minimap' .. clientVersion .. '.otmm'
  if g_resources.fileExists(dataMinimapFile) then
    loaded = g_minimap.loadOtmm(dataMinimapFile)
  end
  if not loaded and g_resources.fileExists(versionedMinimapFile) then
    loaded = g_minimap.loadOtmm(versionedMinimapFile)
  end
  if not loaded and g_resources.fileExists(minimapFile) then
    loaded = g_minimap.loadOtmm(minimapFile)
  end
  if not loaded then
    print("Minimap couldn't be loaded, file missing?")
  end
  minimapWidget:load()
end

function saveMap()
  local clientVersion = g_game.getClientVersion()
  local minimapFile = '/minimap' .. clientVersion .. '.otmm' 
  g_minimap.saveOtmm(minimapFile)
  minimapWidget:save()
end

function updateCameraPosition()
  local player = g_game.getLocalPlayer()
  if not player then return end
  local pos = player:getPosition()
  if not pos then return end
  if not minimapWidget:isDragging() then
    if not fullmapView then
      minimapWidget:setCameraPosition(player:getPosition())
    end
    minimapWidget:setCrossPosition(player:getPosition())
  end
  refreshNpcMarkers(false)
end

function toggleFullMap()
  if not fullmapView then
    fullmapView = true
    minimapWindow:hide()
    minimapWidget:setParent(modules.game_interface.getRootPanel())
    minimapWidget:fill('parent')
    minimapWidget:setAlternativeWidgetsVisible(true)
  else
    fullmapView = false
    minimapWidget:setParent(minimapWindow:getChildById('contentsPanel'))
    minimapWidget:fill('parent')
    minimapWindow:show()
    minimapWidget:setAlternativeWidgetsVisible(false)
  end

  local zoom = oldZoom or 0
  local pos = oldPos or minimapWidget:getCameraPosition()
  oldZoom = minimapWidget:getZoom()
  oldPos = minimapWidget:getCameraPosition()
  minimapWidget:setZoom(zoom)
  minimapWidget:setCameraPosition(pos)
  refreshNpcMarkers(true)
end
