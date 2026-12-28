local gameStart = 0
local stackEvent = nil

local function stopStackWorker()
  if stackEvent then
    removeEvent(stackEvent)
    stackEvent = nil
  end
end

local function stepAutoStackContainer(containerId, stepsLeft)
  stackEvent = nil
  if not g_game.isOnline() or (stepsLeft or 0) <= 0 then
    return
  end
  local container = g_game.getContainer(containerId)
  if not container then
    return
  end

  local seenPartial = {}
  local items = container:getItems()
  for idx, item in ipairs(items) do
    local slot = idx - 1
    if item and item:isStackable() then
      local count = item:getCount()
      if count < 100 then
        local itemId = item:getId()
        local prev = seenPartial[itemId]
        if prev then
          local moveCount = math.min(count, 100 - prev.count)
          if moveCount > 0 then
            g_game.move(item, container:getSlotPosition(prev.slot), moveCount)
            stackEvent = scheduleEvent(function()
              stepAutoStackContainer(containerId, stepsLeft - 1)
            end, 130)
            return
          end
        else
          seenPartial[itemId] = { slot = slot, count = count }
        end
      end
    end
  end
end

function autoStackContainer(container)
  if not container or not g_game.isOnline() then return end
  stopStackWorker()
  stepAutoStackContainer(container:getId(), math.min(40, math.max(10, container:getCapacity())))
end

function autoStackAllContainers(stepsLeft)
  if not g_game.isOnline() then return end
  local remaining = (stepsLeft == nil) and 40 or stepsLeft
  if remaining <= 0 then
    stackEvent = nil
    return
  end
  local firstCid = nil
  for cid, cont in pairs(g_game.getContainers()) do
    local seen = {}
    for idx, item in ipairs(cont:getItems()) do
      if item and item:isStackable() and item:getCount() < 100 then
        local iid = item:getId()
        if seen[iid] then
          local moveCount = math.min(item:getCount(), 100 - seen[iid].count)
          if moveCount > 0 then
            g_game.move(item, cont:getSlotPosition(seen[iid].slot), moveCount)
            firstCid = cid
            break
          end
        else
          seen[iid] = { slot = idx - 1, count = item:getCount() }
        end
      end
    end
    if firstCid then break end
  end
  if firstCid then
    stopStackWorker()
    stackEvent = scheduleEvent(function() autoStackAllContainers(remaining - 1) end, 140)
  end
end

function init()
  connect(Container, { onOpen = onContainerOpen,
                       onClose = onContainerClose,
                       onSizeChange = onContainerChangeSize,
                       onUpdateItem = onContainerUpdateItem })
  connect(g_game, {
    onGameStart = markStart,
    onGameEnd = clean
  })

  reloadContainers()
end

function terminate()
  stopStackWorker()
  disconnect(Container, { onOpen = onContainerOpen,
                          onClose = onContainerClose,
                          onSizeChange = onContainerChangeSize,
                          onUpdateItem = onContainerUpdateItem })
  disconnect(g_game, { 
    onGameStart = markStart,
    onGameEnd = clean
  })
end

function reloadContainers()
  clean()
  for _,container in pairs(g_game.getContainers()) do
    onContainerOpen(container)
  end
end

function clean()
  stopStackWorker()
  for containerid,container in pairs(g_game.getContainers()) do
    destroy(container)
  end
end

function markStart()
  gameStart = g_clock.millis()
end

function destroy(container)
  if container.window then
    container.window:destroy()
    container.window = nil
    container.itemsPanel = nil
  end
end

function refreshContainerItems(container)
  if not container or not container.window or not container.itemsPanel then
    return
  end
  for slot=0,container:getCapacity()-1 do
    local itemWidget = container.itemsPanel:getChildById('item' .. slot)
    if itemWidget then
      itemWidget:setItem(container:getItem(slot))
    end
  end

  if container:hasPages() then
    refreshContainerPages(container)
  end
end

function toggleContainerPages(containerWindow, hasPages)
  if hasPages == containerWindow.pagePanel:isOn() then
    return
  end
  containerWindow.pagePanel:setOn(hasPages)
  if hasPages then
    containerWindow.miniwindowScrollBar:setMarginTop(containerWindow.miniwindowScrollBar:getMarginTop() + containerWindow.pagePanel:getHeight())
    containerWindow.contentsPanel:setMarginTop(containerWindow.contentsPanel:getMarginTop() + containerWindow.pagePanel:getHeight())  
  else  
    containerWindow.miniwindowScrollBar:setMarginTop(containerWindow.miniwindowScrollBar:getMarginTop() - containerWindow.pagePanel:getHeight())
    containerWindow.contentsPanel:setMarginTop(containerWindow.contentsPanel:getMarginTop() - containerWindow.pagePanel:getHeight())
  end
end

function refreshContainerPages(container)
  local currentPage = 1 + math.floor(container:getFirstIndex() / container:getCapacity())
  local pages = 1 + math.floor(math.max(0, (container:getSize() - 1)) / container:getCapacity())
  container.window:recursiveGetChildById('pageLabel'):setText(string.format('Page %i of %i', currentPage, pages))

  local prevPageButton = container.window:recursiveGetChildById('prevPageButton')
  if currentPage == 1 then
    prevPageButton:setEnabled(false)
  else
    prevPageButton:setEnabled(true)
    prevPageButton.onClick = function() g_game.seekInContainer(container:getId(), container:getFirstIndex() - container:getCapacity()) end
  end

  local nextPageButton = container.window:recursiveGetChildById('nextPageButton')
  if currentPage >= pages then
    nextPageButton:setEnabled(false)
  else
    nextPageButton:setEnabled(true)
    nextPageButton.onClick = function() g_game.seekInContainer(container:getId(), container:getFirstIndex() + container:getCapacity()) end
  end
  
  local pagePanel = container.window:recursiveGetChildById('pagePanel')
  if pagePanel then
    pagePanel.onMouseWheel = function(widget, mousePos, mouseWheel)
      if pages == 1 then return end
      if mouseWheel == MouseWheelUp then
        return prevPageButton.onClick()
      else
        return nextPageButton.onClick()
      end
    end
  end
end

function onContainerOpen(container, previousContainer)
  if not previousContainer and G then
    local cid = container and container:getId()
    if cid and G._closedBagsTempIds and G._closedBagsTempIds[cid] then
      return
    end
    local layoutRestoring = modules and modules.game_layout_saver and modules.game_layout_saver.isRestoring and modules.game_layout_saver.isRestoring()
    local p = not layoutRestoring and G._closedBagsPendingOpen or nil
    if p then
      local cItem = container and container:getContainerItem()
      local lowerName = (container and container:getName() or ''):lower()
      local excluded = lowerName == ''
        or lowerName:find('browse field', 1, true)
        or lowerName:find('depot', 1, true)
        or lowerName:find('locker', 1, true)
        or lowerName:find('inbox', 1, true)
        or lowerName:find('reward', 1, true)
        or (container.isLootContainer and container:isLootContainer())
        or (container.hasPages and container:hasPages())
        or (container.isUnlocked and container:isUnlocked() == false)
      local cidMatches = (p.expectedCid == nil) or (cid == p.expectedCid)
      if not excluded and cidMatches and cItem and cItem:getId() == p.itemId and p.deadline and g_clock.millis() <= p.deadline then
        return
      end
    end
  end

  local containerWindow
  if previousContainer then
    containerWindow = previousContainer.window
    previousContainer.window = nil
    previousContainer.itemsPanel = nil
  else
    containerWindow = g_ui.createWidget('ContainerWindow', modules.game_interface.getContainerPanel())

    -- white border flash effect
    containerWindow:setBorderWidth(2)
    containerWindow:setBorderColor("#FFFFFF")
    scheduleEvent(function()
      if containerWindow and not containerWindow:isDestroyed() then
        containerWindow:setBorderWidth(0)
      end
    end, 300)
  end
  
  local layoutRestoring = modules and modules.game_layout_saver and modules.game_layout_saver.isRestoring and modules.game_layout_saver.isRestoring() == true
  containerWindow:setId('container' .. container:getId())
  containerWindow.save = true
  if layoutRestoring or gameStart + 1000 < g_clock.millis() then
    containerWindow:clearSettings()
  end
  
  local containerPanel = containerWindow:getChildById('contentsPanel')
  local containerItemWidget = containerWindow:getChildById('containerItemWidget')
  containerWindow.onClose = function()
    g_game.close(container)
    containerWindow:hide()
  end
  containerWindow.onDrop = function(container, widget, mousePos)
    if containerPanel:getChildByPos(mousePos) then
      return false
    end
    local child = containerPanel:getChildByIndex(-1)
    if child then
      child:onDrop(widget, mousePos, true)        
    end
  end
  
  containerWindow.onMouseRelease = function(widget, mousePos, mouseButton)
    if mouseButton == MouseButton4 then
      if container:hasParent() then
        return g_game.openParent(container)
      end
    elseif mouseButton == MouseButton5 then
      for i, item in ipairs(container:getItems()) do
        if item:isContainer() then
          return g_game.open(item, container)
        end
      end
    end
  end

  -- this disables scrollbar auto hiding
  local scrollbar = containerWindow:getChildById('miniwindowScrollBar')
  scrollbar:mergeStyle({ ['$!on'] = { }})

  local upButton = containerWindow:getChildById('upButton')
  upButton.onClick = function()
    g_game.openParent(container)
  end
  local hasParent = container:hasParent()
  upButton:setVisible(hasParent)

  local stackButton = containerWindow:getChildById('stackButton')
  if stackButton then
    stackButton:setMarginRight(hasParent and 20 or 3)
    stackButton.onClick = function()
      autoStackContainer(container)
    end
    stackButton.onMouseRelease = function(self, mousePos, mouseButton)
      if mouseButton == MouseRightButton and self:containsPoint(mousePos) then
        local menu = g_ui.createWidget('PopupMenu')
        menu:setGameMenu(true)
        menu:addOption(tr('Agrupar stacks desta backpack'), function()
          autoStackContainer(container)
        end)
        menu:addOption(tr('Agrupar stacks em todas as abertas'), function()
          autoStackAllContainers()
        end)
        menu:display(mousePos)
        return true
      end
      return false
    end
  end

  local name = container:getName()
  name = name:sub(1,1):upper() .. name:sub(2)
  containerWindow:setText(name)

  containerItemWidget:setItem(container:getContainerItem())

  containerPanel:destroyChildren()
  for slot=0,container:getCapacity()-1 do
    local itemWidget = g_ui.createWidget('Item', containerPanel)
    itemWidget:setId('item' .. slot)
    itemWidget:setItem(container:getItem(slot))
    itemWidget:setMargin(0)
    itemWidget.position = container:getSlotPosition(slot)

    if not container:isUnlocked() then
      itemWidget:setBorderColor('red')
    end
  end

  container.window = containerWindow
  container.itemsPanel = containerPanel

  toggleContainerPages(containerWindow, container:hasPages())
  refreshContainerPages(container)

  local layout = containerPanel:getLayout()
  local cellSize = layout:getCellSize()
  containerWindow:setContentMinimumHeight(cellSize.height)
  containerWindow:setContentMaximumHeight(cellSize.height*layout:getNumLines())

  if container:hasPages() then
    local height = containerWindow.miniwindowScrollBar:getMarginTop() + containerWindow.pagePanel:getHeight()+17
    if containerWindow:getHeight() < height then
      containerWindow:setHeight(height)
    end
  end

  if not previousContainer and not layoutRestoring then
    local filledLines = math.max(math.ceil(container:getItemsCount() / layout:getNumColumns()), 1)
    containerWindow:setContentHeight(filledLines*cellSize.height)
  end

  containerWindow:setup()
end

function onContainerClose(container)
  destroy(container)
end

function onContainerChangeSize(container, size)
  if not container.window then return end
  refreshContainerItems(container)
end

function onContainerUpdateItem(container, slot, item, oldItem)
  if not container or not container.window or not container.itemsPanel then return end
  local itemWidget = container.itemsPanel:getChildById('item' .. slot)
  if not itemWidget then return end
  itemWidget:setItem(item)
end
