local _mmMaxDist = 250
local _mmMaxComplexity = 12000
local _mmSegmentSteps = 120
local _mmRepathAt = 15
local _mmLastPathAt = 0
local _mmActiveWalk = nil
local _mmWalkHooked = false
local _mmDirDelta = {
    [North] = { 0, -1 },
    [East] = { 1, 0 },
    [South] = { 0, 1 },
    [West] = { -1, 0 },
    [NorthEast] = { 1, -1 },
    [SouthEast] = { 1, 1 },
    [SouthWest] = { -1, 1 },
    [NorthWest] = { -1, -1 }
}
local function _mmClearWalk() _mmActiveWalk = nil end
_G._otClearMinimapWalk = _mmClearWalk
local function _mmNow()
    return (g_clock and g_clock.millis) and g_clock.millis() or 0
end
local function _mmSliceDirs(dirs, maxSteps)
    if not dirs or #dirs == 0 then return nil end
    local limit = math.min(#dirs, maxSteps)
    if #dirs <= limit then return dirs end
    local seg = {}
    for i = 1, limit do seg[i] = dirs[i] end
    return seg
end
local function _mmFindPathSafe(startPos, destPos, maxComplexity)
    if not startPos or not destPos or startPos.z ~= destPos.z then
        return nil, PathFindResults and PathFindResults.Impossible or 2, destPos
    end
    if not g_map or not g_map.findPath then
        return nil, PathFindResults and PathFindResults.NoWay or 4, destPos
    end
    local flags = 7
    if PathFindFlags then
        flags = (PathFindFlags.AllowNullTiles or 1) + (PathFindFlags.AllowCreatures or 2) + (PathFindFlags.AllowNonPathable or 4)
    end
    local dirs, result = g_map.findPath(startPos, destPos, maxComplexity or _mmMaxComplexity, flags)
    local okCode = PathFindResults and PathFindResults.Ok or 0
    local impCode = PathFindResults and PathFindResults.Impossible or 2
    if result == okCode and dirs and #dirs > 0 then
        return dirs, result, destPos
    end
    if result == impCode then
        local adj = { { 0, -1 }, { 1, 0 }, { 0, 1 }, { -1, 0 } }
        local adjComp = math.min(maxComplexity or _mmMaxComplexity, 6000)
        for _, off in ipairs(adj) do
            local alt = { x = destPos.x + off[1], y = destPos.y + off[2], z = destPos.z }
            local aDirs, aRes = g_map.findPath(startPos, alt, adjComp, flags)
            if aRes == okCode and aDirs and #aDirs > 0 then
                return aDirs, aRes, alt
            end
        end
    end
    return nil, result, destPos
end
local function _mmOnPosChange(player, newPos, oldPos)
    if not _mmActiveWalk or not newPos then return end
    if g_game and g_game.isEnabledBotProtection and g_game.isEnabledBotProtection() then
        _mmActiveWalk = nil
        return
    end
    local now = _mmNow()
    if _mmActiveWalk.lastStepAt > 0 and (now - _mmActiveWalk.lastStepAt) > 5000 then
        _mmActiveWalk = nil
        return
    end
    local dest = _mmActiveWalk.dest
    if newPos.z ~= dest.z or Position.distance(newPos, dest) <= 1 then
        _mmActiveWalk = nil
        return
    end
    if oldPos then
        if Position.distance(newPos, oldPos) > 1 then
            _mmActiveWalk = nil
            return
        end
        if _mmActiveWalk.stepIdx > 2 then
            local expectedDir = _mmActiveWalk.dirs[_mmActiveWalk.stepIdx]
            local delta = expectedDir ~= nil and _mmDirDelta[expectedDir] or nil
            if not delta or (newPos.x - oldPos.x) ~= delta[1] or (newPos.y - oldPos.y) ~= delta[2] then
                _mmActiveWalk = nil
                return
            end
        end
    end
    _mmActiveWalk.stepIdx = _mmActiveWalk.stepIdx + 1
    _mmActiveWalk.lastStepAt = now
    local remainingInSeg = #_mmActiveWalk.dirs - _mmActiveWalk.stepIdx + 1
    if remainingInSeg <= _mmRepathAt then
        if now > 0 and (now - _mmLastPathAt) < 400 then return end
        _mmLastPathAt = now
        local dirs, _, actualDest = _mmFindPathSafe(newPos, dest, _mmMaxComplexity)
        if dirs and #dirs > 0 then
            local seg = _mmSliceDirs(dirs, _mmSegmentSteps)
            if #dirs > _mmSegmentSteps then
                _mmActiveWalk = { dest = { x = actualDest.x, y = actualDest.y, z = actualDest.z }, dirs = seg, stepIdx = 1, lastStepAt = now }
            else
                _mmActiveWalk = nil
            end
            g_game.autoWalk(seg, newPos)
        else
            _mmActiveWalk = nil
        end
    end
end
local function _mmEnsureHooks()
    if _mmWalkHooked then return end
    _mmWalkHooked = true
    connect(LocalPlayer, { onPositionChange = _mmOnPosChange, onAutoWalkFail = _mmClearWalk })
    connect(g_game, { onGameEnd = _mmClearWalk })
end
local function _mmStartAutoWalk(player, mapPos)
    if not player or not mapPos then return false end
    local playerPos = player:getPosition()
    if not playerPos then return false end
    if playerPos.z ~= mapPos.z or Position.distance(playerPos, mapPos) > _mmMaxDist then
        modules.game_textmessage.displayStatusMessage(tr('Destination is out of range.'))
        return false
    end
    if playerPos.x == mapPos.x and playerPos.y == mapPos.y then return true end
    local now = _mmNow()
    if now > 0 and (now - _mmLastPathAt) < 200 then return true end
    _mmLastPathAt = now
    _mmEnsureHooks()
    _mmClearWalk()
    player:stopAutoWalk()
    local dirs, result, actualDest = _mmFindPathSafe(playerPos, mapPos, _mmMaxComplexity)
    if dirs and #dirs > 0 then
        if g_game and g_game.isEnabledBotProtection and g_game.isEnabledBotProtection() then
            if #dirs > _mmSegmentSteps and player.autoWalk and player:autoWalk(actualDest) then
                return true
            end
            local seg = _mmSliceDirs(dirs, _mmSegmentSteps)
            g_game.autoWalk(seg, playerPos)
            return true
        end
        local seg = _mmSliceDirs(dirs, _mmSegmentSteps)
        if #dirs > _mmSegmentSteps then
            _mmActiveWalk = { dest = { x = actualDest.x, y = actualDest.y, z = actualDest.z }, dirs = seg, stepIdx = 1, lastStepAt = now }
        end
        g_game.autoWalk(seg, playerPos)
        return true
    end
    local tooFarCode = PathFindResults and PathFindResults.TooFar or 3
    if result == tooFarCode then
        modules.game_textmessage.displayStatusMessage(tr('Destination is out of range.'))
    else
        modules.game_textmessage.displayStatusMessage(tr('There is no way.'))
    end
    return false
end
function UIMinimap:onCreate()
    self.autowalk = true
end

function UIMinimap:onSetup()
    self.flagWindow = nil
    self.floorUpWidget = self:getChildById('floorUpButton')
    self.floorDownWidget = self:getChildById('floorDownButton')
    self.zoomInWidget = self:getChildById('zoomInButton')
    self.zoomOutWidget = self:getChildById('zoomOutButton')
    self.flags = {}
    self.fullMapView = false
    self.zoomMinimap = 0
    self.zoomFullmap = 0
    self.alternatives = {}
    self.onAddAutomapFlag = function(pos, icon, description)
        self:addFlag(pos, icon, description)
    end
    self.onRemoveAutomapFlag = function(pos, icon, description)
        self:removeFlag(pos, icon, description)
    end
    connect(g_game, {
        onAddAutomapFlag = self.onAddAutomapFlag,
        onRemoveAutomapFlag = self.onRemoveAutomapFlag
    })
end

function UIMinimap:onDestroy()
    for _, widget in pairs(self.alternatives) do
        widget:destroy()
    end
    self.alternatives = {}
    disconnect(g_game, {
        onAddAutomapFlag = self.onAddAutomapFlag,
        onRemoveAutomapFlag = self.onRemoveAutomapFlag
    })
    self:destroyFlagWindow()
    self.flags = {}
end

function UIMinimap:onVisibilityChange()
    if not self:isVisible() then
        self:destroyFlagWindow()
    end
end

function UIMinimap:onCameraPositionChange(cameraPos)
    if self.cross then
        self:setCrossPosition(self.cross.pos)
    end
end

function UIMinimap:hideFloor()
    self.floorUpWidget:hide()
    self.floorDownWidget:hide()
end

function UIMinimap:hideZoom()
    self.zoomInWidget:hide()
    self.zoomOutWidget:hide()
end

function UIMinimap:disableAutoWalk()
    self.autowalk = false
end

function UIMinimap:load()
    local settings = g_settings.getNode('Minimap')
    if settings then
        if settings.flags then
            for _, flag in pairs(settings.flags) do
                self:addFlag(flag.position, flag.icon, flag.description)
            end
        end
        self.zoomMinimap = settings.zoom
        self.zoomFullmap = settings.zoomFull or settings.zoom
        self:setZoom(self.zoomMinimap)

    end
end

function UIMinimap:save()
    local settings = {
        flags = {}
    }
    for _, flag in pairs(self.flags) do
        if not flag.temporary then
            table.insert(settings.flags, {
                position = flag.pos,
                icon = flag.icon,
                description = flag.description
            })
        end
    end
    settings.zoom = self.zoomMinimap
    settings.zoomFull = self.zoomFullmap
    g_settings.setNode('Minimap', settings)
end

local function onFlagMouseRelease(widget, pos, button)
    if button == MouseLeftButton then
        local player = g_game.getLocalPlayer()
        if widget:getParent().autowalk then
            return _mmStartAutoWalk(player, widget.pos)
        end
        return true

    elseif button == MouseRightButton then
        local menu = g_ui.createWidget('PopupMenu')
        menu:setGameMenu(true)
        menu:addOption(tr('Delete mark'), function()
            widget:destroy()
        end)
        menu:display(pos)
        return true
    end
    return false
end

function UIMinimap:setCrossPosition(pos)
    local cross = self.cross
    if not self.cross then
        cross = g_ui.createWidget('MinimapCross', self)
        if self:getParent():getId() == "MapBase" then
            cross:setIcon('/game_cyclopedia/images/icon-map-player')
        else
            cross:setIcon('/images/game/minimap/cross')
        end
        self.cross = cross
    end

    pos.z = self:getCameraPosition().z
    cross.pos = pos
    if pos then
        self:centerInPosition(cross, pos)
    else
        cross:breakAnchors()
    end
end

function UIMinimap:addFlag(pos, icon, description, temporary)
    if not pos or not icon then
        return
    end
    local flag = self:getFlag(pos, icon, description)
    if flag or not icon then
        return
    end
    temporary = temporary or false

    flag = g_ui.createWidget('MinimapFlag')
    self:insertChild(1, flag)
    flag.pos = pos
    flag.description = description
    flag.icon = icon
    flag.temporary = temporary
    if type(tonumber(icon)) == 'number' then
        flag:setIcon('/images/game/minimap/flag' .. icon)
    else
        flag:setIcon(resolvepath(icon, 1))
    end
    flag:setTooltip(description)
    flag.onMouseRelease = onFlagMouseRelease
    flag.onDestroy = function()
        table.removevalue(self.flags, flag)
    end
    table.insert(self.flags, flag)
    self:centerInPosition(flag, pos)
end

function UIMinimap:addAlternativeWidget(widget, pos, maxZoom)
    widget.pos = pos
    widget.maxZoom = maxZoom or 0
    widget.minZoom = minZoom
    table.insert(self.alternatives, widget)
end

function UIMinimap:setAlternativeWidgetsVisible(show)
    local layout = self:getLayout()
    layout:disableUpdates()
    for _, widget in pairs(self.alternatives) do
        if show then
            self:insertChild(1, widget)
            self:centerInPosition(widget, widget.pos)
        else
            self:removeChild(widget)
        end
    end
    layout:enableUpdates()
    layout:update()
end

function UIMinimap:onZoomChange(zoom)
    if self.fullMapView then
        self.zoomFullmap = zoom
    else
        self.zoomMinimap = zoom
    end

    for _, widget in pairs(self.alternatives) do
        if (not widget.minZoom or widget.minZoom >= zoom) and widget.maxZoom <= zoom then
            widget:show()
        else
            widget:hide()
        end
    end
end

function UIMinimap:getFlag(pos)
    for _, flag in pairs(self.flags) do
        if flag.pos.x == pos.x and flag.pos.y == pos.y and flag.pos.z == pos.z then
            return flag
        end
    end
    return nil
end

function UIMinimap:removeFlag(pos, icon, description)
    local flag = self:getFlag(pos)
    if flag then
        flag:destroy()
    end
end

function UIMinimap:reset()
    local player = g_game.getLocalPlayer()
    if player then
        self:setCameraPosition(player:getPosition())
    end
end

function UIMinimap:move(x, y)
    local cameraPos = self:getCameraPosition()
    local scale = self:getScale()
    if scale > 1 then
        scale = 1
    end
    local dx = x / scale
    local dy = y / scale
    local pos = {
        x = cameraPos.x - dx,
        y = cameraPos.y - dy,
        z = cameraPos.z
    }
    self:setCameraPosition(pos)
end

function UIMinimap:onMouseWheel(mousePos, direction)
    local keyboardModifiers = g_keyboard.getModifiers()
    if direction == MouseWheelUp and keyboardModifiers == KeyboardNoModifier then
        self:zoomIn()
    elseif direction == MouseWheelDown and keyboardModifiers == KeyboardNoModifier then
        self:zoomOut()
    elseif direction == MouseWheelDown and keyboardModifiers == KeyboardCtrlModifier then
        self:floorUp(1)
    elseif direction == MouseWheelUp and keyboardModifiers == KeyboardCtrlModifier then
        self:floorDown(1)
    end
end

function UIMinimap:onMousePress(pos, button)
    if not self:isDragging() then
        self.allowNextRelease = true
    end
end

function UIMinimap:onMouseRelease(pos, button)
    if not self.allowNextRelease then
        return true
    end
    self.allowNextRelease = false

    local mapPos = self:getTilePosition(pos)
    if not mapPos then
        return false
    end

    if button == MouseLeftButton then
        local player = g_game.getLocalPlayer()
        if g_game.getClientVersion() > 1288 and g_keyboard.isCtrlPressed() and g_keyboard.isShiftPressed() then
            return g_game.sendGmTeleport(mapPos)
        end
        if self.autowalk then
            return _mmStartAutoWalk(player, mapPos)
        end
        return true
    elseif button == MouseRightButton then
        local menu = g_ui.createWidget('PopupMenu')
        menu:setGameMenu(true)
        menu:addOption(tr('Create mark'), function()
            self:createFlagWindow(mapPos)
        end)
        menu:display(pos)
        return true
    end
    return false
end

function UIMinimap:onDragEnter(pos)
    self.dragReference = pos
    self.dragCameraReference = self:getCameraPosition()
    return true
end

function UIMinimap:onDragMove(pos, moved)
    local scale = self:getScale()
    local dx = (self.dragReference.x - pos.x) / scale
    local dy = (self.dragReference.y - pos.y) / scale
    local pos = {
        x = self.dragCameraReference.x + dx,
        y = self.dragCameraReference.y + dy,
        z = self.dragCameraReference.z
    }
    self:setCameraPosition(pos)
    return true
end

function UIMinimap:onDragLeave(widget, pos)
    return true
end

function UIMinimap:onStyleApply(styleName, styleNode)
    for name, value in pairs(styleNode) do
        if name == 'autowalk' then
            self.autowalk = value
        end
    end
end

function UIMinimap:createFlagWindow(pos)
    if self.flagWindow then
        return
    end
    if not pos then
        return
    end

    self.flagWindow = g_ui.createWidget('MinimapFlagWindow', rootWidget)

    local positionLabel = self.flagWindow:getChildById('position')
    local description = self.flagWindow:getChildById('description')
    local okButton = self.flagWindow:getChildById('okButton')
    local cancelButton = self.flagWindow:getChildById('cancelButton')

    positionLabel:setText(string.format('%i, %i, %i', pos.x, pos.y, pos.z))

    local flagRadioGroup = UIRadioGroup.create()
    for i = 0, 19 do
        local checkbox = self.flagWindow:getChildById('flag' .. i)
        checkbox.icon = i
        flagRadioGroup:addWidget(checkbox)
    end

    flagRadioGroup:selectWidget(flagRadioGroup:getFirstWidget())

    local successFunc = function()
        self:addFlag(pos, flagRadioGroup:getSelectedWidget().icon, description:getText())
        self:destroyFlagWindow()
    end

    local cancelFunc = function()
        self:destroyFlagWindow()
    end

    okButton.onClick = successFunc
    cancelButton.onClick = cancelFunc

    self.flagWindow.onEnter = successFunc
    self.flagWindow.onEscape = cancelFunc

    self.flagWindow.onDestroy = function()
        flagRadioGroup:destroy()
    end
end

function UIMinimap:destroyFlagWindow()
    if self.flagWindow then
        self.flagWindow:destroy()
        self.flagWindow = nil
    end
end
