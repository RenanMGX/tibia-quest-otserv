-- @ Minimap (OTClient Redemption + Mapa Interativo / NPCs)
minimapWidget = nil
loaded = false
npcToggleButton = nil
expandMapButton = nil

local otmm = true
local oldPos = nil
local fullscreenWidget = nil
local virtualFloor = 7
local currentDayTime = {
    h = 12,
    m = 0
}

local npcByFloor = nil
local npcMarkerPool = {}
local activeNpcMarkers = {}
local showNpcMarkers = true
local lastNpcFloor = nil
local lastNpcCamX = nil
local lastNpcCamY = nil
local lastNpcFullmap = nil

local function refreshVirtualFloors()
    if not mapController or not mapController.ui or mapController.ui:isDestroyed() then
        return
    end
    mapController.ui.layersPanel.layersMark:setMarginTop(((virtualFloor + 1) * 4) - 3)
    mapController.ui.layersPanel.automapLayers:setImageClip((virtualFloor * 14) .. ' 0 14 67')
end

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
        if _VERSION == 'Lua 5.1' and type(jit) ~= 'table' and setfenv and loadstring then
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
    if layout and layout.disableUpdates then
        layout:disableUpdates()
    end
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
    if not npcToggleButton or npcToggleButton:isDestroyed() then
        return
    end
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

function refreshNpcMarkers(force)
    if not minimapWidget or minimapWidget:isDestroyed() then
        return
    end
    local fullView = (minimapWidget.fullMapView == true)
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
    if not ref then
        return
    end

    if not force and lastNpcFloor == ref.z and lastNpcFullmap == fullView and lastNpcCamX and lastNpcCamY then
        if math.abs(ref.x - lastNpcCamX) < 24 and math.abs(ref.y - lastNpcCamY) < 24 then
            return
        end
    end

    lastNpcFloor = ref.z
    lastNpcCamX = ref.x
    lastNpcCamY = ref.y
    lastNpcFullmap = fullView

    clearNpcMarkers()

    local list = catalog[ref.z]
    if not list or #list == 0 then
        return
    end

    local layout = minimapWidget:getLayout()
    if layout and layout.disableUpdates then
        layout:disableUpdates()
    end

    local range = fullView and 2000 or 125
    local iconPx = fullView and 12 or 8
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
    if not expandMapButton or expandMapButton:isDestroyed() then
        return
    end
    local active = (expanded == true)
    expandMapButton:setOn(active)
    expandMapButton:setColor(active and '#fbbf24' or '#93c5fd')
    expandMapButton:setBorderColor(active and '#fbbf24' or '#334155')
    expandMapButton:setTooltip(active and tr('Recolher mapa interativo expandido') or tr('Expandir mapa interativo com busca de NPCs'))
end

local function createNpcToggleButton()
    if not minimapWidget or minimapWidget:isDestroyed() then
        return
    end
    if not npcToggleButton or npcToggleButton:isDestroyed() then
        npcToggleButton = g_ui.createWidget('UIButton', minimapWidget)
        npcToggleButton:setId('npcToggleButton')
        npcToggleButton:setSize({ width = 26, height = 14 })
        npcToggleButton:addAnchor(AnchorLeft, 'parent', AnchorLeft)
        npcToggleButton:addAnchor(AnchorBottom, 'parent', AnchorBottom)
        npcToggleButton:setMarginLeft(2)
        npcToggleButton:setMarginBottom(2)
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
        expandMapButton:setSize({ width = 46, height = 14 })
        expandMapButton:addAnchor(AnchorLeft, 'npcToggleButton', AnchorRight)
        expandMapButton:addAnchor(AnchorBottom, 'parent', AnchorBottom)
        expandMapButton:setMarginLeft(2)
        expandMapButton:setMarginBottom(2)
        expandMapButton:setText('Expandir')
        expandMapButton:setFont('verdana-9px')
        expandMapButton:setBackgroundColor('#111317dd')
        expandMapButton:setBorderWidth(1)
        expandMapButton:setFocusable(false)
        expandMapButton.onClick = function()
            if modules.game_worldmap and modules.game_worldmap.toggle then
                if minimapWidget and minimapWidget.fullMapView then
                    fullscreen()
                end
                modules.game_worldmap.toggle()
            elseif fullscreen then
                fullscreen()
            end
        end
        local isExp = modules.game_worldmap and modules.game_worldmap.isVisible and modules.game_worldmap.isVisible()
        setExpandButtonActive(isExp)
        expandMapButton:raise()
    end
end

local function onPositionChange()
    local player = g_game.getLocalPlayer()
    if not player then
        return
    end

    local pos = player:getPosition()
    if not pos then
        return
    end

    local mw = (mapController and mapController.ui and not mapController.ui:isDestroyed()) and mapController.ui.minimapBorder.minimap or minimapWidget
    if not mw or mw:isDragging() then
        return
    end

    if not mw.fullMapView then
        mw:setCameraPosition(pos)
    end

    mw:setCrossPosition(pos)
    virtualFloor = pos.z
    refreshVirtualFloors()
    refreshNpcMarkers(false)
end

mapController = Controller:new()
mapController:setUI('minimap', modules.game_interface.getMainRightPanel())

function onChangeWorldTime(hour, minute)
    currentDayTime = {
        h = hour % 24,
        m = minute
    }

    mapController:scheduleEvent(function()
        local nextH = currentDayTime.h
        local nextM = currentDayTime.m + 12
        if nextM >= 60 then
            nextH = nextH + 1
            nextM = nextM - 60
        end

        onChangeWorldTime(nextH, nextM)
    end, 30000, 'dayTime')

    if not mapController.ui or mapController.ui:isDestroyed() then
        return
    end

    local position = math.floor((124 / (24 * 60)) * ((hour * 60) + minute))
    local mainWidth = 31
    local secondaryWidth = 0

    if (position + 31) >= 124 then
        secondaryWidth = ((position + 31) - 124) + 1
        mainWidth = 31 - secondaryWidth
    end

    mapController.ui.rosePanel.ambients.main:setWidth(mainWidth)
    mapController.ui.rosePanel.ambients.secondary:setWidth(secondaryWidth)

    if secondaryWidth == 0 then
        mapController.ui.rosePanel.ambients.secondary:hide()
    else
        mapController.ui.rosePanel.ambients.secondary:setImageClip('0 0 ' .. secondaryWidth .. ' 31')
        mapController.ui.rosePanel.ambients.secondary:show()
    end

    if mainWidth == 0 then
        mapController.ui.rosePanel.ambients.main:hide()
    else
        mapController.ui.rosePanel.ambients.main:setImageClip(position .. ' 0 ' .. mainWidth .. ' 31')
        mapController.ui.rosePanel.ambients.main:show()
    end
end

function loadMap()
    local clientVersion = g_game.getClientVersion()
    g_minimap.clean()
    loaded = false

    local minimapFile = '/minimap'
    if otmm then
        minimapFile = minimapFile .. '.otmm'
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
    else
        local otcmFile = '/minimap_' .. clientVersion .. '.otcm'
        if g_resources.fileExists(otcmFile) then
            loaded = g_map.loadOtcm(otcmFile)
        end
    end

    local mw = getMiniMapUi()
    if mw then
        mw:load()
    end
end

function saveMap()
    local clientVersion = g_game.getClientVersion()
    if otmm then
        g_minimap.saveOtmm('/minimap' .. clientVersion .. '.otmm')
    else
        g_map.saveOtcm('/minimap_' .. clientVersion .. '.otcm')
    end
    local mw = getMiniMapUi()
    if mw then
        mw:save()
    end
end

function mapController:onInit()
    minimapWidget = self.ui.minimapBorder.minimap
    minimapWidget:getChildById('floorUpButton'):hide()
    minimapWidget:getChildById('floorDownButton'):hide()
    minimapWidget:getChildById('zoomInButton'):hide()
    minimapWidget:getChildById('zoomOutButton'):hide()
    minimapWidget:getChildById('resetButton'):hide()

    minimapWidget.onCameraPositionChange = function(mw, cameraPos)
        if mw.cross then
            mw:setCrossPosition(mw.cross.pos)
        end
        refreshNpcMarkers(false)
    end

    createNpcToggleButton()
    loadNpcTogglePref()
end

function mapController:onTerminate()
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
    minimapWidget = nil
end

function mapController:onGameStart()
    mapController:registerEvents(g_game, {
        onChangeWorldTime = onChangeWorldTime
    })

    mapController:registerEvents(LocalPlayer, {
        onPositionChange = onPositionChange
    }):execute()

    loadNpcTogglePref()
    local isExp = modules.game_worldmap and modules.game_worldmap.isVisible and modules.game_worldmap.isVisible()
    setExpandButtonActive(isExp)
    loadMap()
    onPositionChange()
    refreshNpcMarkers(true)
end

function mapController:onGameEnd()
    saveMap()
    clearNpcMarkers()
    lastNpcFloor = nil
    lastNpcCamX = nil
    lastNpcCamY = nil
    lastNpcFullmap = nil
end

function zoomIn()
    local mw = getMiniMapUi()
    if mw then
        mw:zoomIn()
        refreshNpcMarkers(true)
    end
end

function zoomOut()
    local mw = getMiniMapUi()
    if mw then
        mw:zoomOut()
        refreshNpcMarkers(true)
    end
end

function fullscreen()
    local mw = getMiniMapUi()
    if not mw then
        mw = fullscreenWidget
    end
    if not mw then
        return
    end

    local zoom
    if mw.fullMapView then
        fullscreenWidget = nil
        mw:setParent(mapController.ui.minimapBorder)
        mw:fill('parent')
        mapController.ui:show(true)
        zoom = mw.zoomMinimap
        g_keyboard.unbindKeyDown('Escape')
        mw.fullMapView = false
    else
        fullscreenWidget = mw
        mapController.ui:hide(true)
        mw:setParent(modules.game_interface.getRootPanel())
        mw:fill('parent')
        zoom = mw.zoomFullmap
        g_keyboard.bindKeyDown('Escape', fullscreen)
        mw.fullMapView = true
    end

    local pos = oldPos or mw:getCameraPosition()
    oldPos = mw:getCameraPosition()
    mw:setZoom(zoom)
    mw:setCameraPosition(pos)
    refreshNpcMarkers(true)
end

function upLayer()
    if virtualFloor == 0 then
        return
    end

    local mw = getMiniMapUi()
    if mw then
        mw:floorUp(1)
    end
    virtualFloor = virtualFloor - 1
    refreshVirtualFloors()
    refreshNpcMarkers(true)
end

function downLayer()
    if virtualFloor == 15 then
        return
    end

    local mw = getMiniMapUi()
    if mw then
        mw:floorDown(1)
    end
    virtualFloor = virtualFloor + 1
    refreshVirtualFloors()
    refreshNpcMarkers(true)
end

function onClickRoseButton(dir)
    local mw = getMiniMapUi()
    if not mw then
        return
    end
    if dir == 'north' then
        mw:move(0, 1)
    elseif dir == 'north-east' then
        mw:move(-1, 1)
    elseif dir == 'east' then
        mw:move(-1, 0)
    elseif dir == 'south-east' then
        mw:move(-1, -1)
    elseif dir == 'south' then
        mw:move(0, -1)
    elseif dir == 'south-west' then
        mw:move(1, -1)
    elseif dir == 'west' then
        mw:move(1, 0)
    elseif dir == 'north-west' then
        mw:move(1, 1)
    end
    refreshNpcMarkers(false)
end

function resetMap()
    local mw = getMiniMapUi()
    if mw then
        mw:reset()
    end
    local player = g_game.getLocalPlayer()
    if player then
        virtualFloor = player:getPosition().z
        refreshVirtualFloors()
    end
    refreshNpcMarkers(true)
end

function getMiniMapUi()
    if mapController and mapController.ui and not mapController.ui:isDestroyed() then
        return mapController.ui.minimapBorder.minimap
    end
    return fullscreenWidget or minimapWidget
end

-- @ End of Minimap
