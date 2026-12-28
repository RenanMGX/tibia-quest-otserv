local gameStart = 0

local function markStart()
    gameStart = g_clock.millis()
end

local function notifyActionBarCount()
    if modules and modules.game_actionbar and modules.game_actionbar.refreshItemCounts then
        modules.game_actionbar.refreshItemCounts()
    end
end
function init()
    g_ui.importStyle('container')

    connect(Container, {
        onOpen = onContainerOpen,
        onClose = onContainerClose,
        onSizeChange = onContainerChangeSize,
        onUpdateItem = onContainerUpdateItem
    })
    connect(g_game, {
        onGameStart = markStart,
        onGameEnd = clean
    })

    reloadContainers()
end

function terminate()
    disconnect(Container, {
        onOpen = onContainerOpen,
        onClose = onContainerClose,
        onSizeChange = onContainerChangeSize,
        onUpdateItem = onContainerUpdateItem
    })
    disconnect(g_game, {
        onGameStart = markStart,
        onGameEnd = clean
    })
end

function reloadContainers()
    clean()
    for _, container in pairs(g_game.getContainers()) do
        onContainerOpen(container)
    end
end

function clean()
    for containerid, container in pairs(g_game.getContainers()) do
        destroy(container)
    end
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
    for slot = 0, container:getCapacity() - 1 do
        local itemWidget = container.itemsPanel:getChildById('item' .. slot)
        if itemWidget then
            itemWidget:setItem(container:getItem(slot))
            ItemsDatabase.setRarityItem(itemWidget, container:getItem(slot))
            ItemsDatabase.setTier(itemWidget, container:getItem(slot))
            if modules.client_options.getOption('showExpiryInContainers') then
                ItemsDatabase.setCharges(itemWidget, container:getItem(slot))
                ItemsDatabase.setDuration(itemWidget, container:getItem(slot))
            end
        end
    end

    if container:hasPages() then
        refreshContainerPages(container)
    end
end

function toggleContainerPages(containerWindow, pages)
    containerWindow:getChildById('miniwindowScrollBar'):setMarginTop(pages and 42 or 22)
    containerWindow:getChildById('contentsPanel'):setMarginTop(pages and 42 or 22)
    containerWindow:getChildById('pagePanel'):setVisible(pages)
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
        prevPageButton.onClick = function()
            g_game.seekInContainer(container:getId(), container:getFirstIndex() - container:getCapacity())
        end
    end

    local nextPageButton = container.window:recursiveGetChildById('nextPageButton')
    if currentPage >= pages then
        nextPageButton:setEnabled(false)
    else
        nextPageButton:setEnabled(true)
        nextPageButton.onClick = function()
            g_game.seekInContainer(container:getId(), container:getFirstIndex() + container:getCapacity())
        end
    end
end

function onContainerOpen(container, previousContainer)
    if not previousContainer and G then
        local cid = container and container:getId()
        if cid and G._closedBagsTempIds and G._closedBagsTempIds[cid] then
            notifyActionBarCount()
            return
        end
        local layoutRestoring = modules and modules.game_layout_saver and modules.game_layout_saver.isRestoring and modules.game_layout_saver.isRestoring()
        local p = not layoutRestoring and G._closedBagsPendingOpen or nil
        if p then
            local cItem = container and container:getContainerItem()
            local lowerName = (container and container:getName() or ''):lower()
            local excluded = lowerName == '' or lowerName:find('browse field', 1, true) or lowerName:find('depot', 1, true) or lowerName:find('locker', 1, true) or lowerName:find('inbox', 1, true) or lowerName:find('reward', 1, true) or (container.isLootContainer and container:isLootContainer()) or (container.hasPages and container:hasPages()) or (container.isUnlocked and container:isUnlocked() == false)
            local cidMatches = (p.expectedCid == nil) or (cid == p.expectedCid)
            if not excluded and cidMatches and cItem and cItem:getId() == p.itemId and p.deadline and g_clock.millis() <= p.deadline then
                notifyActionBarCount()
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
        containerWindow = g_ui.createWidget('ContainerWindow')
    end
    local layoutRestoring = modules and modules.game_layout_saver and modules.game_layout_saver.isRestoring and modules.game_layout_saver.isRestoring() == true
    containerWindow:setId('container' .. container:getId())
    containerWindow.save = true
    containerWindow.containerWindow = true
    if layoutRestoring or gameStart + 1000 < g_clock.millis() then
        if containerWindow.clearSettings then
            containerWindow:clearSettings()
        elseif containerWindow.eraseSettings then
            containerWindow:eraseSettings({ parentId = true, index = true, position = true, minimized = true, height = true, closed = true })
        end
    end
    local containerPanel = containerWindow:getChildById('contentsPanel')
    local containerItemWidget = containerWindow:getChildById('containerItemWidget')
    containerWindow.onClose = function()
        g_game.close(container)
        containerWindow:hide()
    end

    -- this disables scrollbar auto hiding
    local scrollbar = containerWindow:getChildById('miniwindowScrollBar')
    scrollbar:mergeStyle({
        ['$!on'] = {}
    })

    local upButton = containerWindow:getChildById('upButton')
    upButton.onClick = function()
        g_game.openParent(container)
    end
    upButton:setVisible(container:hasParent())

    local name = container:getName()
    name = name:sub(1, 1):upper() .. name:sub(2)

    if name:len() > 14 then
        name = name:sub(1, 14) .. "..."
    end

    containerWindow:setText(name)

    containerItemWidget:setItem(container:getContainerItem())
    containerItemWidget:setPhantom(true)

    containerPanel:destroyChildren()
    for slot = 0, container:getCapacity() - 1 do
        local itemWidget = g_ui.createWidget('Item', containerPanel)
        itemWidget:setId('item' .. slot)
        itemWidget:setItem(container:getItem(slot))
        ItemsDatabase.setRarityItem(itemWidget, container:getItem(slot))
        ItemsDatabase.setTier(itemWidget, container:getItem(slot))
        if modules.client_options.getOption('showExpiryInContainers') then
            ItemsDatabase.setCharges(itemWidget, container:getItem(slot))
            ItemsDatabase.setDuration(itemWidget, container:getItem(slot))
        end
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
    containerWindow:setContentMaximumHeight(cellSize.height * layout:getNumLines() + 15)

    if not previousContainer then
        local panel = modules.game_interface.findContentPanelAvailable(containerWindow, cellSize.height)
        panel:addChild(containerWindow)

        if not layoutRestoring then
            if modules.client_options.getOption('openMaximized') then
                containerWindow:setContentHeight(cellSize.height * layout:getNumLines())
            else
                local filledLines = math.max(math.ceil(container:getItemsCount() / layout:getNumColumns()), 1)
                containerWindow:setContentHeight(filledLines * cellSize.height)
            end
        end
    end

    containerWindow:setup()
    notifyActionBarCount()
end

function onContainerClose(container)
    destroy(container)
    notifyActionBarCount()
end

function onContainerChangeSize(container, size)
    if not container or not container.window then
        return
    end
    refreshContainerItems(container)
    notifyActionBarCount()
end

function onContainerUpdateItem(container, slot, item, oldItem)
    if not container or not container.window or not container.itemsPanel then
        notifyActionBarCount()
        return
    end
    local itemWidget = container.itemsPanel:getChildById('item' .. slot)
    if not itemWidget then
        notifyActionBarCount()
        return
    end
    itemWidget:setItem(item)
    if modules.client_options.getOption('showExpiryInContainers') then
        ItemsDatabase.setCharges(itemWidget, container:getItem(slot))
        ItemsDatabase.setDuration(itemWidget, container:getItem(slot))
    end
    notifyActionBarCount()
end
