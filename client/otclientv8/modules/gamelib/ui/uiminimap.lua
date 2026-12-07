function UIMinimap:onCreate()
  self.autowalk = true
end

function UIMinimap:onSetup()
  self.flagWindow = nil
  self.flags = {}
  self.alternatives = {}
  self.onAddAutomapFlag = function(pos, icon, description) self:addFlag(pos, icon, description) end
  self.onRemoveAutomapFlag = function(pos, icon, description) self:removeFlag(pos, icon, description) end
  connect(g_game, {
    onAddAutomapFlag = self.onAddAutomapFlag,
    onRemoveAutomapFlag = self.onRemoveAutomapFlag,
  })
end

function UIMinimap:onDestroy()
  for _,widget in pairs(self.alternatives) do
    widget:destroy()
  end
  self.alternatives = {}
  disconnect(g_game, {
    onAddAutomapFlag = self.onAddAutomapFlag,
    onRemoveAutomapFlag = self.onRemoveAutomapFlag,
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
      for _,flag in pairs(settings.flags) do
        self:addFlag(flag.position, flag.icon, flag.description)
      end
    end
    self:setZoom(settings.zoom)
  end
end

function UIMinimap:save()
  local settings = { flags={} }
  for _,flag in pairs(self.flags) do
    if not flag.temporary then
      table.insert(settings.flags, {
        position = flag.pos,
        icon = flag.icon,
        description = flag.description,
      })
    end
  end
  settings.zoom = self:getZoom()
  g_settings.setNode('Minimap', settings)
end

local function onFlagMouseRelease(widget, pos, button)
  if button == MouseRightButton then
    local menu = g_ui.createWidget('PopupMenu')
    menu:setGameMenu(true)
    menu:addOption(tr('Delete mark'), function() widget:destroy() end)
    menu:display(pos)
    return true
  end
  return false
end

function UIMinimap:setCrossPosition(pos)
  local cross = self.cross
  if not self.cross then
    cross = g_ui.createWidget('MinimapCross', self)
    cross:setIcon('/images/game/minimap/cross')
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
  if not pos or not icon then return end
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
  flag.onDestroy = function() table.removevalue(self.flags, flag) end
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
  for _,widget in pairs(self.alternatives) do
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
  for _,widget in pairs(self.alternatives) do
    if (not widget.minZoom or widget.minZoom >= zoom) and widget.maxZoom <= zoom then
      widget:show()
    else
      widget:hide()
    end
  end
end

function UIMinimap:getFlag(pos)
  for _,flag in pairs(self.flags) do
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
  self:setZoom(0)
  if self.cross then
    self:setCameraPosition(self.cross.pos)
  end
end

function UIMinimap:move(x, y)
  local cameraPos = self:getCameraPosition()
  local scale = self:getScale()
  if scale > 1 then scale = 1 end
  local dx = x/scale
  local dy = y/scale
  local pos = {x = cameraPos.x - dx, y = cameraPos.y - dy, z = cameraPos.z}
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

local function findMinimapPath(startPos, destPos, maxDist)
  if not startPos or not destPos or startPos.z ~= destPos.z then
    return nil
  end
  if not g_map or not g_map.findEveryPath then
    return nil
  end

  local destKey = destPos.x .. "," .. destPos.y .. "," .. destPos.z
  local paths = g_map.findEveryPath(startPos, maxDist or 150, {
    destination = destKey,
    ignoreCreatures = 1,
    ignoreNonPathable = 1,
    allowUnseen = 1
  })
  if not paths then
    return nil
  end

  local targetKey = destKey
  if not paths[targetKey] then
    local bestNode = nil
    local bestKey = nil
    for radius = 1, 2 do
      for dx = -radius, radius do
        for dy = -radius, radius do
          local key = (destPos.x + dx) .. "," .. (destPos.y + dy) .. "," .. destPos.z
          local node = paths[key]
          if node and (not bestNode or bestNode[1] > node[1]) then
            bestNode = node
            bestKey = key
          end
        end
      end
      if bestKey then
        targetKey = bestKey
        break
      end
    end
    if not bestKey then
      return nil
    end
  end

  local predirections = {}
  local curKey = targetKey
  while curKey and curKey:len() > 0 do
    local node = paths[curKey]
    if not node or node[3] < 0 then
      break
    end
    table.insert(predirections, node[3])
    curKey = node[4]
  end

  if #predirections == 0 then
    return nil
  end

  local directions = {}
  for i = #predirections, 1, -1 do
    table.insert(directions, predirections[i])
  end
  return directions
end

local MINIMAP_DIRS = {
  { dx = 0,  dy = -1, dir = North,     cost = 10 },
  { dx = 1,  dy = 0,  dir = East,      cost = 10 },
  { dx = 0,  dy = 1,  dir = South,     cost = 10 },
  { dx = -1, dy = 0,  dir = West,      cost = 10 },
  { dx = 1,  dy = -1, dir = NorthEast, cost = 25 },
  { dx = 1,  dy = 1,  dir = SouthEast, cost = 25 },
  { dx = -1, dy = 1,  dir = SouthWest, cost = 25 },
  { dx = -1, dy = -1, dir = NorthWest, cost = 25 }
}

local function heapPush(heap, node)
  local i = #heap + 1
  heap[i] = node
  while i > 1 do
    local p = math.floor(i / 2)
    if heap[p].f <= heap[i].f then
      break
    end
    heap[p], heap[i] = heap[i], heap[p]
    i = p
  end
end

local function heapPop(heap)
  local n = #heap
  if n == 0 then return nil end
  local top = heap[1]
  heap[1] = heap[n]
  heap[n] = nil
  n = n - 1
  local i = 1
  while true do
    local l = i * 2
    local r = l + 1
    local smallest = i
    if l <= n and heap[l].f < heap[smallest].f then
      smallest = l
    end
    if r <= n and heap[r].f < heap[smallest].f then
      smallest = r
    end
    if smallest == i then
      break
    end
    heap[i], heap[smallest] = heap[smallest], heap[i]
    i = smallest
  end
  return top
end

local function reconstructPath(cameFrom, cameDir, startKey, endKey, maxSteps)
  local rev = {}
  local k = endKey
  while k and k ~= startKey do
    local dir = cameDir[k]
    if dir == nil then break end
    table.insert(rev, dir)
    k = cameFrom[k]
  end
  if #rev == 0 then return nil end

  local dirs = {}
  local limit = math.min(#rev, maxSteps or 100)
  for i = #rev, #rev - limit + 1, -1 do
    table.insert(dirs, rev[i])
  end
  return dirs
end

local function findMinimapWalkablePath(startPos, destPos, maxSteps)
  if not startPos or not destPos or startPos.z ~= destPos.z then
    return nil
  end
  if not g_minimap or not g_minimap.isWalkable then
    return nil
  end

  local z = startPos.z
  local targetX, targetY = destPos.x, destPos.y
  if not g_minimap.isWalkable({ x = targetX, y = targetY, z = z }) then
    local found = false
    for radius = 1, 3 do
      for dx = -radius, radius do
        for dy = -radius, radius do
          if g_minimap.isWalkable({ x = destPos.x + dx, y = destPos.y + dy, z = z }) then
            targetX = destPos.x + dx
            targetY = destPos.y + dy
            found = true
            break
          end
        end
        if found then break end
      end
      if found then break end
    end
    if not found then
      return nil
    end
  end

  local function key(x, y)
    return x * 65536 + y
  end

  local startKey = key(startPos.x, startPos.y)
  local targetKey = key(targetX, targetY)
  if startKey == targetKey then
    return nil
  end

  local open = {}
  heapPush(open, { x = startPos.x, y = startPos.y, k = startKey, g = 0, f = 0 })
  local gScore = { [startKey] = 0 }
  local cameFrom = {}
  local cameDir = {}
  local closed = {}
  local visited = 0
  local maxVisited = 60000

  local bestClosestKey = nil
  local bestClosestH = math.abs(targetX - startPos.x) + math.abs(targetY - startPos.y)

  while #open > 0 and visited < maxVisited do
    local cur = heapPop(open)
    if cur.k == targetKey then
      return reconstructPath(cameFrom, cameDir, startKey, cur.k, maxSteps)
    end

    if not closed[cur.k] then
      closed[cur.k] = true
      visited = visited + 1

      local curH = math.abs(targetX - cur.x) + math.abs(targetY - cur.y)
      if curH < bestClosestH then
        bestClosestH = curH
        bestClosestKey = cur.k
      end

      for _, d in ipairs(MINIMAP_DIRS) do
        local nx = cur.x + d.dx
        local ny = cur.y + d.dy
        local nk = key(nx, ny)
        if not closed[nk] and g_minimap.isWalkable({ x = nx, y = ny, z = z }) then
          local ng = cur.g + d.cost
          if not gScore[nk] or ng < gScore[nk] then
            gScore[nk] = ng
            cameFrom[nk] = cur.k
            cameDir[nk] = d.dir
            local h = (math.abs(targetX - nx) + math.abs(targetY - ny)) * 12
            heapPush(open, { x = nx, y = ny, k = nk, g = ng, f = ng + h })
          end
        end
      end
    end
  end

  if bestClosestKey then
    return reconstructPath(cameFrom, cameDir, startKey, bestClosestKey, maxSteps)
  end
  return nil
end

local activeMinimapWalk = nil
local minimapWalkHooked = false

local function clearMinimapWalk()
  activeMinimapWalk = nil
end

local function computeMinimapSegment(playerPos, destPos)
  local dirs = findMinimapWalkablePath(playerPos, destPos, 80)
  if not dirs or #dirs == 0 then
    dirs = findMinimapPath(playerPos, destPos, 150)
  end
  return dirs
end

local function onMinimapWalkPositionChange(player, newPos, oldPos)
  if not activeMinimapWalk or not newPos then
    return
  end
  local dest = activeMinimapWalk.dest
  if newPos.z ~= dest.z or (math.abs(newPos.x - dest.x) <= 1 and math.abs(newPos.y - dest.y) <= 1) then
    activeMinimapWalk = nil
    return
  end

  activeMinimapWalk.stepsLeft = activeMinimapWalk.stepsLeft - 1
  if not player:isAutoWalking() and activeMinimapWalk.stepsLeft > 15 then
    activeMinimapWalk = nil
    return
  end

  if activeMinimapWalk.stepsLeft <= 15 then
    local dirs = computeMinimapSegment(newPos, dest)
    if dirs and #dirs > 0 then
      activeMinimapWalk.stepsLeft = #dirs
      g_game.autoWalk(dirs, newPos)
    else
      activeMinimapWalk = nil
    end
  end
end

local function ensureMinimapWalkHooks()
  if minimapWalkHooked then return end
  minimapWalkHooked = true
  connect(LocalPlayer, {
    onPositionChange = onMinimapWalkPositionChange
  })
  connect(g_game, {
    onGameEnd = clearMinimapWalk
  })
end

function UIMinimap:onMouseRelease(pos, button)
  if not self.allowNextRelease then return true end
  self.allowNextRelease = false

  local mapPos = self:getTilePosition(pos)
  if not mapPos then return end

  if button == MouseLeftButton then
    local player = g_game.getLocalPlayer()
    if player and self.autowalk then
      ensureMinimapWalkHooks()
      clearMinimapWalk()
      player:stopAutoWalk()

      local playerPos = player:getPosition()
      local dirs = computeMinimapSegment(playerPos, mapPos)
      if dirs and #dirs > 0 then
        activeMinimapWalk = {
          dest = { x = mapPos.x, y = mapPos.y, z = mapPos.z },
          stepsLeft = #dirs
        }
        g_game.autoWalk(dirs, playerPos)
      else
        player:autoWalk(mapPos)
      end
    end
    return true
  elseif button == MouseRightButton then
    local menu = g_ui.createWidget('PopupMenu')
    menu:setGameMenu(true)
    menu:addOption(tr('Create mark'), function() self:createFlagWindow(mapPos) end)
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
  local dx = (self.dragReference.x - pos.x)/scale
  local dy = (self.dragReference.y - pos.y)/scale
  local pos = {x = self.dragCameraReference.x + dx, y = self.dragCameraReference.y + dy, z = self.dragCameraReference.z}
  self:setCameraPosition(pos)
  return true
end

function UIMinimap:onDragLeave(widget, pos)
  return true
end

function UIMinimap:onStyleApply(styleName, styleNode)
  for name,value in pairs(styleNode) do
    if name == 'autowalk' then
      self.autowalk = value
    end
  end
end

function UIMinimap:createFlagWindow(pos)
  if self.flagWindow then return end
  if not pos then return end

  self.flagWindow = g_ui.createWidget('MinimapFlagWindow', rootWidget)

  local positionLabel = self.flagWindow:getChildById('position')
  local description = self.flagWindow:getChildById('description')
  local okButton = self.flagWindow:getChildById('okButton')
  local cancelButton = self.flagWindow:getChildById('cancelButton')

  positionLabel:setText(string.format('%i, %i, %i', pos.x, pos.y, pos.z))

  local flagRadioGroup = UIRadioGroup.create()
  for i=0,19 do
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

  self.flagWindow.onDestroy = function() flagRadioGroup:destroy() end
end

function UIMinimap:destroyFlagWindow()
  if self.flagWindow then
    self.flagWindow:destroy()
    self.flagWindow = nil
  end
end
