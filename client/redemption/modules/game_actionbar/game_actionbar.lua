HOTKEY_USE = nil
HOTKEY_USEONSELF = 1
HOTKEY_USEONTARGET = 2
HOTKEY_USEWITH = 3

local maxSlots = 60
local isLocked = false
actionBar = nil
actionBarPanel = nil
bottomPanel = nil
slotToEdit = nil
spellAssignWindow = nil
spellsPanel = nil
textAssignWindow = nil
objectAssignWindow = nil
mouseGrabberWidget = nil
actionRadioGroup = nil
editHotkeyWindow = nil
missedSlotToEdit = nil
itemDragRetry = nil
slotReassign = nil
lastHotkeyTime = 0
cooldown = {}
groupCooldown = {}

local ProgressCallback = {
    update = 1,
    finish = 2
}

local countRefreshEvent = nil

local function formatSlotCount(n)
    n = math.max(0, math.floor(tonumber(n) or 0))
    if n >= 10000 then
        return math.floor(n / 1000) .. 'k'
    end
    return tostring(n)
end

local function countPlayerItemTotal(itemId)
    if not itemId or itemId <= 100 or not g_game.isOnline() then
        return 0
    end
    local total = 0
    local openIds = {}
    for cid, cont in pairs(g_game.getContainers()) do
        openIds[cid] = true
        if cont and cont.getItems then
            for _, it in ipairs(cont:getItems()) do
                if it and it:getId() == itemId then
                    total = total + (it:getCount() or 1)
                end
            end
        end
    end

    local player = g_game.getLocalPlayer()
    if player and player.getInventoryItem then
        local lastSlot = InventorySlotLast or InventorySlotAmmo or 10
        for slot = 1, lastSlot do
            local eq = player:getInventoryItem(slot)
            if eq and eq:getId() == itemId then
                total = total + (eq:getCount() or 1)
            end
        end
    end

    local gbot = _G.botContext or (modules.game_bot and modules.game_bot.context)
    local sharedG = rawget(_G, 'G') or G
    local store = (gbot and gbot._closedBagsStore) or (sharedG and sharedG._closedBagsStore)
    local enabledMap = sharedG and sharedG._closedBagsEnabled
    local charName = g_game.getCharacterName and g_game.getCharacterName() or ''
    local cbActive = true
    if modules.game_bot and modules.game_bot.isClosedBagsEnabled then
        cbActive = modules.game_bot.isClosedBagsEnabled() == true
    elseif type(enabledMap) == 'table' and charName ~= '' and enabledMap[charName] ~= nil then
        cbActive = enabledMap[charName] == true
    end
    if cbActive and type(store) == 'table' and charName ~= '' then
        local charCache = store[charName]
        if charCache and type(charCache.containers) == 'table' then
            local openKeySet = {}
            for openCid, key in pairs(charCache.openPaths or {}) do
                if openIds[openCid] then
                    openKeySet[key] = true
                end
            end
            for key, entry in pairs(charCache.containers) do
                if not openKeySet[key] and type(entry.items) == 'table' then
                    for _, entryItem in ipairs(entry.items) do
                        if entryItem.id == itemId then
                            total = total + (entryItem.count or 1)
                        end
                    end
                end
            end
        end
    end
    return total
end

local function updateSlotItemCount(slot)
    if not slot or slot:isDestroyed() then
        return
    end
    local lbl = slot:getChildById('countLabel')
    if not lbl then
        return
    end
    if slot.words or slot.text or not slot.itemId or slot.itemId <= 100 or not slot.useType then
        lbl:setText('')
        lbl:hide()
        return
    end
    local total = countPlayerItemTotal(slot.itemId)
    lbl:setText(formatSlotCount(total))
    lbl:setColor(total <= 0 and '#f87171' or '#f8fafc')
    lbl:show()
end

local actionBarCountsDirty = false

local function refreshAllSlotCounts()
    countRefreshEvent = nil
    if not g_game.isOnline() or not actionBarPanel or actionBarPanel:isDestroyed() then
        return
    end
    if actionBar and not actionBar:isVisible() then
        actionBarCountsDirty = true
        return
    end
    actionBarCountsDirty = false
    for _, sl in ipairs(actionBarPanel:getChildren()) do
        updateSlotItemCount(sl)
    end
end

local function scheduleItemCountRefresh()
    if not g_game.isOnline() then
        return
    end
    if countRefreshEvent then
        removeEvent(countRefreshEvent)
    end
    countRefreshEvent = scheduleEvent(refreshAllSlotCounts, 180)
end

local function isSameNonStackableItem(item, oldItem)
    return item and oldItem and item.getId and oldItem.getId
        and item:getId() == oldItem:getId()
        and item.isStackable and not item:isStackable()
end

local function onInventoryChangeCountRefresh(player, slot, item, oldItem)
    if isSameNonStackableItem(item, oldItem) then
        return
    end
    scheduleItemCountRefresh()
end

local function onContainerUpdateCountRefresh(container, slot, item, oldItem)
    if isSameNonStackableItem(item, oldItem) then
        return
    end
    scheduleItemCountRefresh()
end

function refreshItemCounts()
    scheduleItemCountRefresh()
end


function init()
    bottomPanel = modules.game_interface.getBottomPanel()
    actionBar = g_ui.loadUI('game_actionbar', bottomPanel)
    actionBarPanel = actionBar:getChildById('actionBarPanel')
    mouseGrabberWidget = g_ui.createWidget('UIWidget')
    mouseGrabberWidget:setVisible(false)
    mouseGrabberWidget:setFocusable(false)
    mouseGrabberWidget.onMouseRelease = onChooseItemMouseRelease

    if g_game.isOnline() then

        addEvent(function()
            setupActionBar()
            loadActionBar()
            setActionBarVisible(true)
            refreshItemCounts()
        end)
    end

    connect(g_game, {
        onGameStart = online,
        onGameEnd = offline,
        onSpellGroupCooldown = onSpellGroupCooldown,
        onSpellCooldown = onSpellCooldown
    })
    connect(LocalPlayer, {
        onInventoryChange = onInventoryChangeCountRefresh,
        onVocationChange = _otOnVocationChange,
        onLevelChange = _otOnLevelChange
    })
    connect(Container, {
        onOpen = scheduleItemCountRefresh,
        onClose = scheduleItemCountRefresh,
        onUpdateItem = onContainerUpdateCountRefresh
    })

end

function terminate()
    _otUnregisterConsoleFilter()
    actionBar:destroy()
    mouseGrabberWidget:destroy()
    if countRefreshEvent then
        removeEvent(countRefreshEvent)
        countRefreshEvent = nil
    end
    disconnect(g_game, {
        onGameStart = online,
        onGameEnd = offline,
        onSpellGroupCooldown = onSpellGroupCooldown,
        onSpellCooldown = onSpellCooldown
    })
    disconnect(LocalPlayer, {
        onInventoryChange = onInventoryChangeCountRefresh,
        onVocationChange = _otOnVocationChange,
        onLevelChange = _otOnLevelChange
    })
    disconnect(Container, {
        onOpen = scheduleItemCountRefresh,
        onClose = scheduleItemCountRefresh,
        onUpdateItem = onContainerUpdateCountRefresh
    })
    if spellAssignWindow then
        closeSpellAssignWindow()
    end
    if objectAssignWindow then
        closeObjectAssignWindow()
    end
    if textAssignWindow then
        closeTextAssignWindow()
    end
    if editHotkeyWindow then
        closeEditHotkeyWindow()
    end
    if spellsPanel then
        disconnect(spellsPanel, {
            onChildFocusChange = function(self, focusedChild)
                if focusedChild == nil then
                    return
                end
                updatePreviewSpell(focusedChild)
            end
        })
    end

end

function online()
    _otRegisterConsoleFilter()
    if Spells and Spells.registerSuperPromoListener then
        Spells.registerSuperPromoListener('game_actionbar', _otOnVocationChange)
    end
    local console = modules.game_cooldown.cooldownWindow
    if console then
        console:addAnchor(AnchorTop, actionBar:getId(), AnchorBottom)
    end
    actionBarPanel:destroyChildren()
    addEvent(function()
        setupActionBar()
        loadActionBar()
        setActionBarVisible(true)
        refreshItemCounts()
    end)
    scheduleEvent(function()
        if g_game.isOnline() and actionBarPanel then
            _otApplyDefaultActionBar(false)
            setupHotkeys()
            refreshItemCounts()
        end
    end, 1000)
end

function offline()
    _otUnregisterConsoleFilter()
    if countRefreshEvent then removeEvent(countRefreshEvent); countRefreshEvent = nil end
    saveActionBar()
    unbindHotkeys()
end

function copySlot(fromSlotId, toSlotId, visible)
    local fromSlot = actionBarPanel:getChildById(fromSlotId)
    local tmpslot = actionBarPanel:getChildById(toSlotId)
    if not tmpslot then
        tmpslot = g_ui.createWidget('ActionSlot', actionBarPanel)
        tmpslot:setId(toSlotId)
    end
    tmpslot:setVisible(visible)
    local tmptext = not fromSlot.text
    local tmpid = not fromSlot.itemId
    local tmpwords = not fromSlot.words
    local imageSource = fromSlot:getImageSource()
    local imageClip = fromSlot:getImageClip()
    local imgsrcbool = not imageSource
    local imgclipbool = not imageClip
    imageSource = (imgsrcbool or (tmptext and tmpid and tmpwords)) and '/images/game/actionbar/slot-actionbar' or
                      imageSource
    imageClip = imgclipbool and '0 0 0 0' or imageClip
    tmpslot:setImageSource(imageSource)
    tmpslot:setImageClip(imageClip)
    local tmpItem = fromSlot:getItem()
    if tmpItem then
        tmpslot:setItem(tmpItem)
    else
        tmpslot:setItem(nil)
    end
    tmpslot:setText(fromSlot:getText())
    tmpslot.autoSend = fromSlot.autoSend
    tmpslot.itemId = fromSlot.itemId
    tmpslot.subType = fromSlot.subType
    tmpslot.words = fromSlot.words
    tmpslot.text = fromSlot.text
    tmpslot.parameter = fromSlot.parameter
    tmpslot.useType = fromSlot.useType
    tmpslot.getTier = fromSlot.getTier
    tmpslot:getChildById('text'):setText(fromSlot:getChildById('text'):getText())
    tmpslot:setTooltip(fromSlot:getTooltip())
end

function onDropFunc(slotId)
    if isLocked then
        return
    end

    if slotReassign then
        local fromSlotId = slotToEdit
        local toSlotId = slotId
        local fromSlot = actionBarPanel:getChildById(fromSlotId)
        local toSlot = actionBarPanel:getChildById(toSlotId)
        if fromSlot and toSlot then
            local tmpslotid = 'slot' .. maxSlots + 1
            copySlot(fromSlotId, tmpslotid, false)
            copySlot(toSlotId, fromSlotId, true)
            copySlot(tmpslotid, toSlotId, true)
            clearSlotById(tmpslotid)
        end
        slotReassign = nil
        slotToEdit = nil
    end
    slotToEdit = slotId
    if itemDragRetry and missedSlotToEdit then -- first drag doesn't register slotToEdit
        local widget1 = missedSlotToEdit[1]
        local mousePos1 = missedSlotToEdit[2]
        local item1 = missedSlotToEdit[3]
        if widget1 and mousePos1 and item1 then
            onChooseItemByDrag(widget1, mousePos1, item1)
        end
        itemDragRetry = nil
        missedSlotToEdit = nil
    end
    setupHotkeys()
end

function setupActionBar()
    local slotsToDisplay = math.floor((actionBarPanel:getWidth()) / 34)
    for i = 1, maxSlots do
        slot = g_ui.createWidget('ActionSlot', actionBarPanel)
        slot:setId('slot' .. i)
        slot:setVisible(true)
        slot.itemId = nil
        slot.subType = nil
        slot.words = nil
        slot.text = nil
        slot.useType = nil
        slot.getTier = nil
        g_mouse.bindPress(slot, function()
            slotToEdit = 'slot' .. i .. ''
        end, MouseLeftButton)
        g_mouse.bindPress(slot, function()
            createMenu('slot' .. i)
        end, MouseRightButton)
        if not isLocked then
            g_mouse.bindOnDrop(slot, function()
                if slotToEdit == 'slot' .. i then
                    slotReassign = 'slot' .. i
                end
                onDropFunc('slot' .. i)
            end)
        end
        if i == 1 then
            slot:addAnchor(AnchorLeft, 'parent', AnchorLeft)
        end
    end
end

function createMenu(slotId)
    local menu = g_ui.createWidget('PopupMenu')
    slotToEdit = slotId
    menu:addOption('Assign Spell', function()
        openSpellAssignWindow()
    end)
    menu:addOption('Assign Object', function()
        startChooseItem()
        openObjectAssignWindow()
    end)
    menu:addOption('Assign Text', function()
        openTextAssignWindow()
    end)
    menu:addOption('Edit Hotkey', function()
        openEditHotkeyWindow()
    end)
    local actionSlot = actionBarPanel:recursiveGetChildById(slotToEdit)
    if actionSlot.itemId or actionSlot.words or actionSlot.text or actionSlot.useType or actionSlot.hotkey then
        menu:addOption('Clear Slot', function()
            clearSlot()
            clearHotkey()
        end)
    end
    menu:display()
end

function openSpellAssignWindow()
    spellAssignWindow = g_ui.loadUI('assign_spell', g_ui.getRootWidget())
    spellsPanel = spellAssignWindow:getChildById('spellsPanel')
    addEvent(function()
        initializeSpelllist()
    end)
    spellAssignWindow:raise()
    spellAssignWindow:focus()
    spellAssignWindow:getChildById('filterTextEdit'):focus()
    modules.game_hotkeys.enableHotkeys(false)
end

function closeSpellAssignWindow()
    spellAssignWindow:destroy()
    spellAssignWindow = nil
    spellsPanel = nil
    modules.game_hotkeys.enableHotkeys(true)
end

function initializeSpelllist()
    g_keyboard.bindKeyPress('Down', function()
        spellsPanel:focusNextChild(KeyboardFocusReason)
    end, spellsPanel:getParent())
    g_keyboard.bindKeyPress('Up', function()
        spellsPanel:focusPreviousChild(KeyboardFocusReason)
    end, spellsPanel:getParent())

    for spellProfile, _ in pairs(SpelllistSettings) do
        for i = 1, #SpelllistSettings[spellProfile].spellOrder do
            local spell = SpelllistSettings[spellProfile].spellOrder[i]
            local info = SpellInfo[spellProfile][spell]
            if info then
                local tmpLabel = g_ui.createWidget('SpellListLabel', spellsPanel)
                tmpLabel:setId(spell)
                tmpLabel:setText(spell .. '\n\'' .. info.words .. '\'')
                tmpLabel:setPhantom(false)
                tmpLabel.defaultHeight = tmpLabel:getHeight()
                tmpLabel.words = info.words:lower()
                tmpLabel.name = spell:lower()

                local iconId = tonumber(info.icon)
                if not iconId and SpellIcons[info.icon] then
                    iconId = SpellIcons[info.icon][1]
                end

                tmpLabel:setHeight(SpelllistSettings[spellProfile].iconSize.height + 4)
                tmpLabel:setTextOffset(topoint((SpelllistSettings[spellProfile].iconSize.width + 10) .. ' ' ..
                                                   (SpelllistSettings[spellProfile].iconSize.height - 32) / 2 + 3))
                tmpLabel:setImageSource(SpelllistSettings[spellProfile].iconFile)
                tmpLabel:setImageClip(Spells.getImageClip(iconId, spellProfile))
                tmpLabel:setImageSize(tosize(SpelllistSettings[spellProfile].iconSize.width .. ' ' ..
                                                 SpelllistSettings[spellProfile].iconSize.height))
            end
        end
    end

    for v, k in ipairs(spellsPanel:getChildren()) do
        if k:isVisible() then
            spellsPanel:focusChild(k, KeyboardFocusReason)
            updatePreviewSpell(k)
            break
        end
    end
    connect(spellsPanel, {
        onChildFocusChange = function(self, focusedChild)
            if focusedChild == nil then
                return
            end
            updatePreviewSpell(focusedChild)
        end
    })
end

function updatePreviewSpell(focusedChild)
    local spellName = focusedChild:getId()
    iconId = tonumber(Spells.getClientId(spellName))
    local spell = Spells.getSpellByName(spellName)
    local profile = Spells.getSpellProfileByName(spellName)
    spellsPanel:getParent():getChildById('previewSpell'):setImageSource(SpelllistSettings[profile].iconFile)
    spellsPanel:getParent():getChildById('previewSpell'):setImageClip(Spells.getImageClip(iconId, profile))
    spellsPanel:getParent():getChildById('previewSpellName'):setText(spellName)
    spellsPanel:getParent():getChildById('previewSpellWords'):setText('\'' .. spell.words .. '\'')
    if spell.parameter then
        spellAssignWindow:getChildById('parameterTextEdit'):enable()
    else
        spellAssignWindow:getChildById('parameterTextEdit'):disable()
    end
end

function spellAssignAccept()
    clearSlot()
    local focusedChild = spellsPanel:getFocusedChild()
    if not focusedChild then
        return
    end
    local spellName = focusedChild:getId()
    iconId = tonumber(Spells.getClientId(spellName))
    local spell = Spells.getSpellByName(spellName)
    local profile = Spells.getSpellProfileByName(spellName)
    local slot = actionBarPanel:getChildById(slotToEdit)
    slot:setImageSource(Spells.getIconFileByProfile(profile))
    slot:setImageClip(Spells.getImageClip(iconId, profile))
    slot.words = spell.words
    slot.itemId = 469
    slot:setItemId(469)
    if spell.parameter then
        slot.parameter = spellAssignWindow:getChildById('parameterTextEdit'):getText():gsub('"', '')
    else
        slot.parameter = nil
    end
    closeSpellAssignWindow()
    setupHotkeys()
end

function clearSlot()
    local slot = actionBarPanel:getChildById(slotToEdit)
    slot:setImageSource('/images/game/actionbar/slot-actionbar')
    slot:setImageClip('0 0 0 0')
    slot:clearItem()
    slot:setText('')
    slot.itemId = nil
    slot.subType = nil
    slot.words = nil
    slot.text = nil
    slot.useType = nil
    slot.getTier = nil
    slot:getChildById('tier'):setVisible(false)
    slot:getChildById('text'):setText('')
    local lbl = slot:getChildById('countLabel')
    if lbl then
        lbl:setText('')
        lbl:hide()
    end
    slot:setTooltip('')
end

function clearSlotById(slotId)
    local slot = actionBarPanel:getChildById(slotId)
    slot:setImageSource('/images/game/actionbar/slot-actionbar')
    slot:setImageClip('0 0 0 0')
    slot:clearItem()
    slot:setText('')
    slot.itemId = nil
    slot.subType = nil
    slot.words = nil
    slot.text = nil
    slot.useType = nil
    slot.getTier = nil
    slot:getChildById('tier'):setVisible(false)
    slot:getChildById('text'):setText('')
    local lbl = slot:getChildById('countLabel')
    if lbl then
        lbl:setText('')
        lbl:hide()
    end
    slot:setTooltip('')
end

function clearHotkey()
    local slot = actionBarPanel:getChildById(slotToEdit)
    slot.hotkey = nil
    slot:getChildById('key'):setText('')
end

function openTextAssignWindow()
    textAssignWindow = g_ui.loadUI('assign_text', g_ui.getRootWidget())
    textAssignWindow:raise()
    textAssignWindow:focus()
    modules.game_hotkeys.enableHotkeys(false)
end

function closeTextAssignWindow()
    textAssignWindow:destroy()
    textAssignWindow = nil
    modules.game_hotkeys.enableHotkeys(true)
end

function textAssignAccept()
    local text = textAssignWindow:getChildById('textToSendTextEdit'):getText()
    if text == '' then
        return
    end
    local checkForParameter = text:split(' "')
    local name, parameter = nil, nil
    if #checkForParameter == 2 then
        name = checkForParameter[1]
        parameter = checkForParameter[2]
    else
        name = text
    end

    local spell, profile, spellName = Spells.getSpellByWords(name)

    local slot = actionBarPanel:getChildById(slotToEdit)
    if spellName then
        iconId = tonumber(Spells.getClientId(spellName))
        clearSlot()
        slot:setImageSource(Spells.getIconFileByProfile(profile))
        slot:setImageClip(Spells.getImageClip(iconId, profile))
        slot.words = spell.words
        slot.itemId = 469
        slot:setItemId(469)
        if parameter and spell.parameter then
            slot.parameter = parameter
        else
            slot.parameter = nil
        end
    else
        clearSlot()
        slot:getChildById('text'):setText(text)
        while slot:getChildById('text'):getTextSize().height > 30 do
            local subString = slot:getChildById('text'):getText()
            subString = string.sub(subString, 1, #subString - 1)
            slot:getChildById('text'):setText(subString)
        end
        slot:setImageSource('/images/game/actionbar/item-background')
        slot.text = text
        slot.itemId = 469
        slot:setItemId(469)
        slot.autoSend = textAssignWindow:recursiveGetChildById('sendAutomaticallyCheckBox'):isChecked()
        slot:setTooltip(slot.text)
        setupHotkeys()
    end
    closeTextAssignWindow()
end

function openObjectAssignWindow()
    if objectAssignWindow ~= nil then
        objectAssignWindow:destroy()
    end
    objectAssignWindow = g_ui.loadUI('assign_object', g_ui.getRootWidget())
    actionRadioGroup = UIRadioGroup.create()
    actionRadioGroup:addWidget(objectAssignWindow:getChildById('useOnYourselfCheckbox'))
    actionRadioGroup:addWidget(objectAssignWindow:getChildById('useOnTargetCheckbox'))
    actionRadioGroup:addWidget(objectAssignWindow:getChildById('useWithCrosshairCheckbox'))
    actionRadioGroup:addWidget(objectAssignWindow:getChildById('equipCheckbox'))
    actionRadioGroup:addWidget(objectAssignWindow:getChildById('useCheckbox'))
    objectAssignWindow:setVisible(false)
end

function closeObjectAssignWindow()
    objectAssignWindow:destroy()
    objectAssignWindow = nil
    actionRadioGroup = nil
    modules.game_hotkeys.enableHotkeys(true)
end

function startChooseItem()
    if g_ui.isMouseGrabbed() then
        return
    end
    mouseGrabberWidget:grabMouse()
    g_mouse.pushCursor('target')
end

function objectAssignAccept()
    clearSlot()
    local item = objectAssignWindow:getChildById('previewItem'):getItem()
    if not item then
        return
    end
    local slot = actionBarPanel:getChildById(slotToEdit)
    slot:setItem(item)
    slot:setImageSource('/images/game/actionbar/item-background')
    slot:setBorderWidth(0)
    slot.itemId = item:getId()
    slot.getTier = objectAssignWindow:getChildById('previewItem').auxTier
    ItemsDatabase.setTier(slot, slot.getTier)
    if item:isFluidContainer() then
        slot.subType = item:getSubType()
    end
    if objectAssignWindow:getChildById('equipCheckbox'):isChecked() then
        slot.useType = 'equip'
    elseif objectAssignWindow:getChildById('useCheckbox'):isChecked() then
        slot.useType = 'use'
    elseif objectAssignWindow:getChildById('useOnYourselfCheckbox'):isChecked() then
        slot.useType = 'useOnSelf'
    elseif objectAssignWindow:getChildById('useOnTargetCheckbox'):isChecked() then
        slot.useType = 'useOnTarget'
    elseif objectAssignWindow:getChildById('useWithCrosshairCheckbox'):isChecked() then
        slot.useType = 'useWith'
    end
    setupHotkeys()
    closeObjectAssignWindow()
end

function onChooseItemMouseRelease(self, mousePosition, mouseButton)
    local item = nil
    if mouseButton == MouseLeftButton then
        local clickedWidget = modules.game_interface.getRootPanel():recursiveGetChildByPos(mousePosition, false)
        if clickedWidget then
            if clickedWidget:getClassName() == 'UIItem' and not clickedWidget:isVirtual() then
                item = clickedWidget:getItem()
            end
        end
    end

    if item and item:getPosition().x == 65535 and slotToEdit then
        objectAssignWindow:getChildById('previewItem'):setItemId(item:getId())
        local tier = item:getTier()
        ItemsDatabase.setTier(objectAssignWindow:getChildById('previewItem'), tier)
        objectAssignWindow:getChildById('previewItem').auxTier = tier
        objectAssignWindow:getChildById('previewItem'):setItemCount(1)
        objectAssignWindow:getChildById('equipCheckbox'):setEnabled(false)
        objectAssignWindow:getChildById('useCheckbox'):setEnabled(false)
        objectAssignWindow:getChildById('useOnYourselfCheckbox'):setEnabled(false)
        objectAssignWindow:getChildById('useOnTargetCheckbox'):setEnabled(false)
        objectAssignWindow:getChildById('useWithCrosshairCheckbox'):setEnabled(false)
        if item:getClothSlot() > 0 then
            objectAssignWindow:getChildById('equipCheckbox'):setEnabled(true)
            if item:isMultiUse() then
                objectAssignWindow:getChildById('useOnYourselfCheckbox'):setEnabled(true)
                objectAssignWindow:getChildById('useOnTargetCheckbox'):setEnabled(true)
                objectAssignWindow:getChildById('useWithCrosshairCheckbox'):setEnabled(true)
            else
                objectAssignWindow:getChildById('useCheckbox'):setEnabled(true)
            end
            actionRadioGroup:selectWidget(objectAssignWindow:getChildById('equipCheckbox'))
        elseif item:isMultiUse() then
            objectAssignWindow:getChildById('useOnYourselfCheckbox'):setEnabled(true)
            objectAssignWindow:getChildById('useOnTargetCheckbox'):setEnabled(true)
            objectAssignWindow:getChildById('useWithCrosshairCheckbox'):setEnabled(true)
            objectAssignWindow:getChildById('equipCheckbox'):setEnabled(true)
            actionRadioGroup:selectWidget(objectAssignWindow:getChildById('useOnYourselfCheckbox'))
        else
            objectAssignWindow:getChildById('useCheckbox'):setEnabled(true)
            actionRadioGroup:selectWidget(objectAssignWindow:getChildById('useCheckbox'))
        end
        if not objectAssignWindow:isVisible() then
            objectAssignWindow:show()
        end
        objectAssignWindow:raise()
        objectAssignWindow:focus()
    end
    g_mouse.popCursor('target')
    self:ungrabMouse()
    return true
end

function onChooseItemByDrag(self, mousePosition, item)
    if isLocked then
        return
    end

    if item and item:getPosition().x == 65535 and slotToEdit then
        openObjectAssignWindow()
        objectAssignWindow:getChildById('previewItem'):setItemId(item:getId())
        local tier = item:getTier()
        ItemsDatabase.setTier(objectAssignWindow:getChildById('previewItem'), tier)
        objectAssignWindow:getChildById('previewItem').auxTier = tier
        objectAssignWindow:getChildById('previewItem'):setItemCount(1)
        objectAssignWindow:getChildById('equipCheckbox'):setEnabled(false)
        objectAssignWindow:getChildById('useCheckbox'):setEnabled(false)
        objectAssignWindow:getChildById('useOnYourselfCheckbox'):setEnabled(false)
        objectAssignWindow:getChildById('useOnTargetCheckbox'):setEnabled(false)
        objectAssignWindow:getChildById('useWithCrosshairCheckbox'):setEnabled(false)
        if item:getClothSlot() > 0 then
            objectAssignWindow:getChildById('equipCheckbox'):setEnabled(true)
            if item:isMultiUse() then
                objectAssignWindow:getChildById('useOnYourselfCheckbox'):setEnabled(true)
                objectAssignWindow:getChildById('useOnTargetCheckbox'):setEnabled(true)
                objectAssignWindow:getChildById('useWithCrosshairCheckbox'):setEnabled(true)
            else
                objectAssignWindow:getChildById('useCheckbox'):setEnabled(true)
            end
            actionRadioGroup:selectWidget(objectAssignWindow:getChildById('equipCheckbox'))
        elseif item:isMultiUse() then
            objectAssignWindow:getChildById('useOnYourselfCheckbox'):setEnabled(true)
            objectAssignWindow:getChildById('useOnTargetCheckbox'):setEnabled(true)
            objectAssignWindow:getChildById('useWithCrosshairCheckbox'):setEnabled(true)
            objectAssignWindow:getChildById('equipCheckbox'):setEnabled(true)
            actionRadioGroup:selectWidget(objectAssignWindow:getChildById('useOnYourselfCheckbox'))
        else
            objectAssignWindow:getChildById('useCheckbox'):setEnabled(true)
            actionRadioGroup:selectWidget(objectAssignWindow:getChildById('useCheckbox'))
        end
        if not objectAssignWindow:isVisible() then
            objectAssignWindow:show()
        end
        objectAssignWindow:raise()
        objectAssignWindow:focus()
    elseif not slotToEdit then
        itemDragRetry = true
        missedSlotToEdit = {self, mousePosition, item}
    end
end

function onDragReassign(self, item)
    slotReassign = self
end

function openEditHotkeyWindow()
    editHotkeyWindow = g_ui.loadUI('edit_hotkey', g_ui.getRootWidget())
    editHotkeyWindow:grabKeyboard()

    local comboLabel = editHotkeyWindow:recursiveGetChildById('comboPreview')
    comboLabel.keyCombo = ''
    editHotkeyWindow.onKeyDown = hotkeyCapture
    editHotkeyWindow:raise()
    editHotkeyWindow:focus()
    modules.game_hotkeys.enableHotkeys(false)
end

function closeEditHotkeyWindow()
    editHotkeyWindow:destroy()
    editHotkeyWindow = nil
    modules.game_hotkeys.enableHotkeys(true)
end

function unbindHotkeys()
    for v, slot in pairs(actionBarPanel:getChildren()) do
        if slot.hotkey and slot.hotkey ~= '' then
            g_keyboard.unbindKeyPress(slot.hotkey)
        end
    end
end

function setupHotkeys()
    local horizontalScroll = actionBar:getChildById('horizontalScroll')
    if horizontalScroll:getValue() == horizontalScroll:getMaximum() then
        actionBar:getChildById('nextButton'):setEnabled(false)
        actionBar:getChildById('nextSkipButton'):setEnabled(false)
    else
        actionBar:getChildById('nextButton'):setEnabled(true)
        actionBar:getChildById('nextSkipButton'):setEnabled(true)
    end
    if horizontalScroll:getValue() == horizontalScroll:getMinimum() then
        actionBar:getChildById('prevButton'):setEnabled(false)
        actionBar:getChildById('prevSkipButton'):setEnabled(false)
    else
        actionBar:getChildById('prevButton'):setEnabled(true)
        actionBar:getChildById('prevSkipButton'):setEnabled(true)
    end

    unbindHotkeys()
    for v, slot in pairs(actionBarPanel:getChildren()) do
        slot.onMouseRelease = function()
            if g_clock.millis() - lastHotkeyTime < modules.client_options.getOption('hotkeyDelay') then
                return
            end

            lastHotkeyTime = g_clock.millis()
            if slot.itemId and slot.useType then
                if slot.useType == 'use' then
                    modules.game_hotkeys.executeHotkeyItem(HOTKEY_USE, slot.itemId, slot.subType)
                elseif slot.useType == 'useOnTarget' then
                    modules.game_hotkeys.executeHotkeyItem(HOTKEY_USEONTARGET, slot.itemId, slot.subType)
                elseif slot.useType == 'useWith' then
                    modules.game_hotkeys.executeHotkeyItem(HOTKEY_USEWITH, slot.itemId, slot.subType)
                elseif slot.useType == 'useOnSelf' then
                    modules.game_hotkeys.executeHotkeyItem(HOTKEY_USEONSELF, slot.itemId, slot.subType)
                elseif slot.useType == 'equip' then
                    if g_game.equipItemId then
                        g_game.equipItemId(slot.itemId, slot.subType or 0)
                    else
                        local item = Item.create(slot.itemId)
                        if item then
                            item:setTier(slot.getTier)
                            g_game.equipItem(item)
                        end
                    end
                end
            elseif slot.words then
                if slot.parameter and slot.parameter ~= '' then
                    g_game.talk(slot.words .. ' "' .. slot.parameter)
                else
                    g_game.talk(slot.words)
                end
            elseif slot.text then
                if slot.autoSend then
                    g_game.talk(slot.text)
                else
                    if not modules.game_console.isChatEnabled() then
                        modules.game_console.switchChatOnCall()
                    end
                    modules.game_console.setTextEditText(slot.text)
                end
            end
        end

        if slot.hotkey and slot.hotkey ~= '' then
            g_keyboard.bindKeyPress(slot.hotkey, function()
                if not modules.game_hotkeys.canPerformKeyCombo(slot.hotkey) then
                    return
                end
                if g_clock.millis() - lastHotkeyTime < modules.client_options.getOption('hotkeyDelay') then
                    return
                end

                lastHotkeyTime = g_clock.millis()
                if slot.itemId and slot.useType then
                    if slot.useType == 'use' then
                        modules.game_hotkeys.executeHotkeyItem(HOTKEY_USE, slot.itemId, slot.subType)
                    elseif slot.useType == 'useOnTarget' then
                        modules.game_hotkeys.executeHotkeyItem(HOTKEY_USEONTARGET, slot.itemId, slot.subType)
                    elseif slot.useType == 'useWith' then
                        modules.game_hotkeys.executeHotkeyItem(HOTKEY_USEWITH, slot.itemId, slot.subType)
                    elseif slot.useType == 'useOnSelf' then
                        modules.game_hotkeys.executeHotkeyItem(HOTKEY_USEONSELF, slot.itemId, slot.subType)
                    elseif slot.useType == 'equip' then
                        if g_game.equipItemId then
                            g_game.equipItemId(slot.itemId, slot.subType or 0)
                        else
                            local item = Item.create(slot.itemId)
                            if item then
                                item:setTier(slot.getTier)
                                g_game.equipItem(item)
                            end
                        end
                    end
                elseif slot.words then
                    if slot.parameter and slot.parameter ~= '' then
                        g_game.talk(slot.words .. ' "' .. slot.parameter)
                    else
                        g_game.talk(slot.words)
                    end
                elseif slot.text then
                    if slot.autoSend then
                        modules.game_console.sendMessage(slot.text)
                    else
                        scheduleEvent(function()
                            if not modules.game_console.isChatEnabled() then
                                modules.game_console.switchChatOnCall()
                            end
                            modules.game_console.setTextEditText(slot.text)
                        end, 1)
                    end
                end
            end)
        end
    end
end

function checkHotkey(hotkey)
    for v, k in pairs(actionBarPanel:getChildren()) do
        if k.hotkey == hotkey then
            return true
        end
    end
end

function hotkeyCapture(assignWindow, keyCode, keyboardModifiers)
    local hotkeyAlreadyUsed = false
    assignWindow:raise()
    assignWindow:focus()
    local keyCombo = determineKeyComboDesc(keyCode, keyboardModifiers)
    local comboPreview = assignWindow:recursiveGetChildById('comboPreview')
    local errorLabel = editHotkeyWindow:recursiveGetChildById('errorLabel')
    if checkHotkey(keyCombo) then
        errorLabel:setVisible(true)
        editHotkeyWindow:setHeight(180)
    else
        errorLabel:setVisible(false)
        editHotkeyWindow:setHeight(160)
    end
    comboPreview:setText(tr('Current hotkey to change: %s', keyCombo))
    comboPreview.keyCombo = keyCombo
    comboPreview:resizeToText()
    assignWindow:getChildById('applyButton'):enable()
    return true
end

function hotkeyClear(assignWindow)
    local comboPreview = assignWindow:recursiveGetChildById('comboPreview')
    comboPreview:setText(tr('Current hotkey to change: none'))
    comboPreview.keyCombo = ''
    comboPreview:resizeToText()
    assignWindow:getChildById('applyButton'):disable()
end

function hotkeyCaptureOk(assignWindow, keyCombo)
    local slot = actionBarPanel:getChildById(slotToEdit)
    if checkHotkey(keyCombo) then
        for v, k in pairs(actionBarPanel:getChildren()) do
            if k.hotkey == keyCombo then
                k.hotkey = ''
                k:getChildById('key'):setText('')
            end
        end
    end
    unbindHotkeys()
    slot.hotkey = keyCombo
    local text = slot.hotkey
    text = text:gsub('Shift', 'S')
    text = text:gsub('Alt', 'A')
    text = text:gsub('Ctrl', 'C')
    text = text:gsub('+', '')
    slot:getChildById('key'):setText(text)
    setupHotkeys()
    if assignWindow == editHotkeyWindow then
        closeEditHotkeyWindow()
        return
    end
    assignWindow:destroy()
end

function saveActionBar()
    local hotkeySettings = g_settings.getNode('game_actionbar') or {}
    local hotkeys = hotkeySettings

    local char = g_game.getCharacterName()
    if not hotkeys[char] then
        hotkeys[char] = {}
    end
    hotkeys = hotkeys[char]

    table.clear(hotkeys)
    local currentHotkeys = actionBarPanel:getChildren()
    for v, slot in ipairs(currentHotkeys) do
        hotkeys[slot:getId()] = {
            hotkey = slot.hotkey,
            autoSend = slot.autoSend,
            itemId = slot.itemId,
            subType = slot.subType,
            useType = slot.useType,
            text = slot.text,
            words = slot.words,
            parameter = slot.parameter,
            getTier = slot.getTier
        }
    end

    g_settings.setNode('game_actionbar', hotkeySettings)
    g_settings.save()
end

function loadSpell(slot)
    local spell, profile, spellName = Spells.getSpellByWords(slot.words)
    iconId = tonumber(Spells.getClientId(spellName))
    slot:setImageSource(Spells.getIconFileByProfile(profile))
    slot:setImageClip(Spells.getImageClip(iconId, profile))
    slot:getChildById('text'):setText('')
    slot:setBorderWidth(0)
    setupHotkeys()
end

function loadObject(slot)
    slot:setItemId(slot.itemId)
    slot:setShowCount(false)
    slot:setImageSource('/images/game/actionbar/item-background')
    slot:setImageClip('0 0 0 0')
    slot:getChildById('text'):setText('')
    slot:setBorderWidth(0)
    ItemsDatabase.setTier(slot, slot.getTier)
    updateSlotItemCount(slot)
    setupHotkeys()
end

function loadText(slot)
    slot:getChildById('text'):setText(slot.text)
    while slot:getChildById('text'):getTextSize().height > 30 do
        local subString = slot:getChildById('text'):getText()
        subString = string.sub(subString, 1, #subString - 1)
        slot:getChildById('text'):setText(subString)
    end
    slot:setImageSource('/images/game/actionbar/item-background')
    slot:setImageClip('0 0 0 0')
    setupHotkeys()
end

local function _otTranslateVocation(id)
    if id == 1 or id == 11 or id == 8 then return 8
    elseif id == 2 or id == 12 or id == 7 then return 7
    elseif id == 3 or id == 13 or id == 5 then return 5
    elseif id == 4 or id == 14 or id == 6 then return 6
    elseif id == 5 or id == 15 then return 20
    end
    return nil
end

local function _otBuildSpellHotkeys()
    local list = {}
    for i = 3, 12 do table.insert(list, 'F' .. i) end
    local prefixes = { 'Shift+F', 'Ctrl+F', 'Alt+F', 'Ctrl+Shift+F', 'Alt+Shift+F' }
    for _, p in ipairs(prefixes) do
        for i = 1, 12 do table.insert(list, p .. i) end
    end
    return list
end

local function _otFormatHotkeyLabel(hk)
    if type(hk) ~= 'string' then return '' end
    return hk:gsub('Shift', 'S'):gsub('Alt', 'A'):gsub('Ctrl', 'C'):gsub('+', '')
end

local function _otClearAllActionSlots()
    for idx = 1, maxSlots do
        local slotId = 'slot' .. idx
        clearSlotById(slotId)
        local sl = actionBarPanel:getChildById(slotId)
        if sl then
            sl.words = nil
            sl.itemId = nil
            sl.useType = nil
            sl.text = nil
            sl.parameter = nil
            sl.hotkey = nil
            pcall(function() sl:setItemId(0) end)
            pcall(function() sl:setImageSource('/images/game/actionbar/slot-actionbar') end)
            pcall(function() sl:getChildById('text'):setText('') end)
            pcall(function() sl:setBorderWidth(0) end)
            sl:getChildById('key'):setText('')
            updateSlotItemCount(sl)
        end
    end
end

local function _otGetDefaultPotions(vocId, playerLevel)
    local lvl = tonumber(playerLevel) or 0
    local hpId = 266
    local mpId = 268
    if vocId == 4 or vocId == 8 or vocId == 17 or vocId == 18 then
        if vocId >= 17 and lvl >= 400 then hpId = 12850
        elseif lvl >= 200 then hpId = 23375
        elseif lvl >= 130 then hpId = 7643
        elseif lvl >= 80 then hpId = 239
        elseif lvl >= 50 then hpId = 236 end
        if lvl >= 50 then mpId = 237 end
    elseif vocId == 3 or vocId == 7 or vocId == 15 or vocId == 16 then
        if (vocId == 15 or vocId == 16) and lvl >= 400 then hpId = 12879
        elseif lvl >= 130 then hpId = 23374
        elseif lvl >= 80 then hpId = 7642
        elseif lvl >= 50 then hpId = 236 end
        if lvl >= 50 then mpId = 237 end
    elseif vocId == 20 or vocId == 21 or vocId == 22 or vocId == 23 then
        if (vocId == 22 or vocId == 23) and lvl >= 400 then hpId = 12879
        elseif lvl >= 130 then hpId = 23374
        elseif lvl >= 80 then hpId = 7642
        elseif lvl >= 50 then hpId = 236 end
        if lvl >= 50 then mpId = 237 end
    elseif vocId == 24 then
        hpId = 12850
        mpId = 12878
    elseif vocId == 1 or vocId == 2 or vocId == 5 or vocId == 6 or (vocId and ((vocId >= 11 and vocId <= 14) or vocId == 19)) then
        hpId = 266
        if ((vocId >= 11 and vocId <= 14) or vocId == 19) and lvl >= 400 then mpId = 12878
        elseif lvl >= 130 then mpId = 23373
        elseif lvl >= 80 then mpId = 238
        elseif lvl >= 50 then mpId = 237 end
    end
    return hpId, mpId
end

local function _otHasVoc(vocs, id)
    if type(vocs) ~= 'table' then return false end
    for _, v in pairs(vocs) do
        if v == id then return true end
    end
    return false
end

function _otApplyDefaultActionBar(force)
    if not actionBarPanel then return false end
    local changed = false
    if force then
        unbindHotkeys()
        _otClearAllActionSlots()
        changed = true
    end
    local spellInfoRoot = SpellInfo or (modules.gamelib and modules.gamelib.SpellInfo)
    local spellsLib = Spells or (modules.gamelib and modules.gamelib.Spells)
    local player = g_game.getLocalPlayer()
    local rawVoc = player and player:getVocation() or 0
    local playerLevel = player and (tonumber(player:getLevel()) or 0) or 0
    local vocId = (spellsLib and spellsLib.getEffectivePrimaryVocationId) and spellsLib.getEffectivePrimaryVocationId(player) or _otTranslateVocation(rawVoc)
    local hpPotionId, mpPotionId = _otGetDefaultPotions(vocId, playerLevel)
    local s1 = actionBarPanel:getChildById('slot1')
    if s1 and (force or (not s1.itemId and not s1.words and not s1.text)) then
        s1.itemId = hpPotionId
        s1.useType = 'useOnSelf'
        s1.hotkey = (not force and s1.hotkey) or 'F1'
        s1:getChildById('key'):setText(_otFormatHotkeyLabel(s1.hotkey))
        loadObject(s1)
        changed = true
    end
    local s2 = actionBarPanel:getChildById('slot2')
    if s2 and (force or (not s2.itemId and not s2.words and not s2.text)) then
        s2.itemId = mpPotionId
        s2.useType = 'useOnSelf'
        s2.hotkey = (not force and s2.hotkey) or 'F2'
        s2:getChildById('key'):setText(_otFormatHotkeyLabel(s2.hotkey))
        loadObject(s2)
        changed = true
    end
    local hasCustom = false
    if not force then
        for idx = 3, maxSlots do
            local sl = actionBarPanel:getChildById('slot' .. idx)
            if sl and (sl.itemId or sl.words or sl.text) then
                hasCustom = true
                break
            end
        end
    end
    if not force and playerLevel <= 0 then
        if changed then saveActionBar() end
        return true, rawVoc, 0
    end
    local allowedVocs = (spellsLib and spellsLib.getPlayerAllowedVocations) and spellsLib.getPlayerAllowedVocations(player) or (vocId and { vocId } or {})
    local spellsCount = 0
    local includeAll = (vocId == 24)
    if (force or not hasCustom) and spellInfoRoot and spellInfoRoot['Default'] and (includeAll or (vocId and vocId > 0)) then
        local spells = {}
        for spellName, info in pairs(spellInfoRoot['Default']) do
            if info.words and (includeAll or info.vocations) then
                local matched = includeAll
                if not matched and info.vocations then
                    for _, av in ipairs(allowedVocs) do
                        if _otHasVoc(info.vocations, av) then matched = true; break end
                    end
                end
                local reqLevel = tonumber(info.level) or 0
                if matched and (includeAll or playerLevel <= 0 or reqLevel <= playerLevel) then
                    table.insert(spells, { name = spellName, level = reqLevel, words = info.words })
                end
            end
        end
        table.sort(spells, function(a, b)
            if a.level ~= b.level then return a.level < b.level end
            return a.name < b.name
        end)
        spellsCount = #spells
        local hkList = _otBuildSpellHotkeys()
        local slotIdx = 3
        for _, sp in ipairs(spells) do
            if slotIdx > maxSlots then break end
            local sl = actionBarPanel:getChildById('slot' .. slotIdx)
            if sl and sp.words then
                sl.words = sp.words
                sl.itemId = 469
                sl:setItemId(469)
                sl.parameter = nil
                sl.hotkey = hkList[slotIdx - 2] or ''
                sl:getChildById('key'):setText(_otFormatHotkeyLabel(sl.hotkey))
                if spellsLib then
                    local ok = pcall(function()
                        local _, profile, sName = spellsLib.getSpellByWords(sp.words)
                        local iconId = tonumber(spellsLib.getClientId(sName or sp.name))
                        sl:setImageSource(spellsLib.getIconFileByProfile(profile or 'Default'))
                        sl:setImageClip(spellsLib.getImageClip(iconId or 1, profile or 'Default'))
                        sl:getChildById('text'):setText('')
                        sl:setBorderWidth(0)
                    end)
                    if not ok then
                        sl:getChildById('text'):setText(sp.words)
                    end
                end
                updateSlotItemCount(sl)
                slotIdx = slotIdx + 1
                changed = true
            end
        end
    end
    if changed then
        saveActionBar()
    end
    return true, rawVoc, spellsCount
end

local _otConsoleFilterRegistered = false
function _otResetToClassDefault()
    if not g_game.isOnline() or not actionBarPanel then return false end
    local _, rawVoc, spellsCount = _otApplyDefaultActionBar(true)
    setupHotkeys()
    refreshItemCounts()
    if modules.game_textmessage then
        if spellsCount > 0 then
            modules.game_textmessage.displayStatusMessage('Hotbar resetada e preenchida para sua classe e level.')
        else
            modules.game_textmessage.displayStatusMessage('Hotbar: vocacao=' .. tostring(rawVoc) .. ', magias=' .. tostring(spellsCount))
        end
    end
    return true
end

local function _otOnConsoleMessageFilter(message)
    local cmd = type(message) == 'string' and message:lower():match('^%s*(.-)%s*$') or ''
    if cmd == '!hotbar' or cmd == '!resethotbar' then
        _otResetToClassDefault()
        return true
    end
    return false
end

function _otRegisterConsoleFilter()
    if _otConsoleFilterRegistered then return end
    if modules.game_console and modules.game_console.addFilter then
        modules.game_console.addFilter(_otOnConsoleMessageFilter)
        _otConsoleFilterRegistered = true
    end
end

function _otOnVocationChange()
    if actionBarPanel then
        _otApplyDefaultActionBar(false)
        setupHotkeys()
        refreshItemCounts()
    end
end

function _otOnLevelChange()
    if actionBarPanel then
        _otApplyDefaultActionBar(false)
        setupHotkeys()
        refreshItemCounts()
    end
end

function onServerVocationSync(data)
    _otOnVocationChange()
end

function _otUnregisterConsoleFilter()
    if not _otConsoleFilterRegistered then return end
    if modules.game_console and modules.game_console.removeFilter then
        modules.game_console.removeFilter(_otOnConsoleMessageFilter)
    end
    _otConsoleFilterRegistered = false
end

function loadActionBar()
    unbindHotkeys()
    local hotkeySettings = g_settings.getNode('game_actionbar')
    local hotkeys = {}

    if not table.empty(hotkeySettings) then
        hotkeys = hotkeySettings
    end
    if not table.empty(hotkeys) then
        hotkeys = hotkeys[g_game.getCharacterName()]
    end
    if hotkeys then
        for slot, setting in pairs(hotkeys) do
            slot = actionBarPanel:getChildById(slot)
            if slot then
                slot.itemId = setting.itemId
                slot:setItemId(setting.itemId)
                slot.subType = setting.subType
                slot.words = setting.words
                slot.text = setting.text
                slot.hotkey = setting.hotkey
                slot.useType = setting.useType
                slot.autoSend = setting.autoSend
                slot.parameter = setting.parameter
                slot.getTier = setting.getTier
                ItemsDatabase.setTier(slot, slot.getTier)
                if slot.hotkey then
                    local text = slot.hotkey
                    if type(text) == 'string' then
                        text = text:gsub('Shift', 'S')
                        text = text:gsub('Alt', 'A')
                        text = text:gsub('Ctrl', 'C')
                        text = text:gsub('+', '')
                    end
                    slot:getChildById('key'):setText(text)
                end
                if slot.words then
                    loadSpell(slot)
                elseif slot.text then
                    loadText(slot)
                elseif slot.itemId and slot.itemId > 0 then
                    loadObject(slot)
                end
            end
        end
    end
    _otApplyDefaultActionBar(false)
    setupHotkeys()
    refreshItemCounts()
end

function setActionBarVisible(visible)
    if visible then
        actionBar:setHeight(38)
        actionBar:show()
        if actionBarCountsDirty then
            actionBarCountsDirty = false
            scheduleItemCountRefresh()
        end
    else
        actionBar:setHeight(0)
        actionBar:hide()
    end
end

function round(n)
    return n % 1 >= 0.5 and math.ceil(n) or math.floor(n)
end

function updateCooldown(progressRect, duration, spellId, count)
    progressRect:setPercent(progressRect:getPercent() + 10000 / duration)
    local cd = round(duration - (progressRect:getPercent() * duration / 100)) / 1000
    if cd > 0 then
        progressRect:setText(cd .. 's')
    end

    if progressRect:getPercent() < 100 then
        removeEvent(progressRect.event)
        cooldown[spellId] = duration - count * 100
        progressRect.event = scheduleEvent(function()
            updateCooldown(progressRect, duration, spellId, count + 1)
        end, 100)
    else
        cooldown[spellId] = nil
        if progressRect and not progressRect:isDestroyed() then
            progressRect:destroy()
            progressRect = nil
        end
    end
end

function updateGroupCooldown(progressRect, duration, groupId)
    progressRect:setPercent(progressRect:getPercent() + 10000 / duration)
    local cd = round(duration - (progressRect:getPercent() * duration / 100)) / 1000
    if cd > 0 then
        progressRect:setText(cd .. 's')
    end

    if progressRect:getPercent() < 100 then
        removeEvent(progressRect.event)
        progressRect.event = scheduleEvent(function()
            updateGroupCooldown(progressRect, duration, groupId)
        end, 100)
    else
        groupCooldown[groupId] = nil
        if progressRect and not progressRect:isDestroyed() then
            progressRect:destroy()
            progressRect = nil
        end
    end
end

function onSpellCooldown(spellId, duration)
    if not actionBarPanel then
        return true
    end
    local spell, profile, spellName = Spells.getSpellByIcon(spellId)
    if not spell then
        return true
    end
    for v, k in pairs(actionBarPanel:getChildren()) do
        if k.words == spell.words or (spell.clientId and spell.clientId == k.itemId) then
            local slot = k
            local progressRect = slot:recursiveGetChildById('progress' .. spell.id)
            if not progressRect then
                progressRect = g_ui.createWidget('SpellProgressRect', slot)
                progressRect:setId('progress' .. spell.id)
                progressRect.item = slot
                progressRect:fill('parent')
                progressRect:setFont('verdana-11px-rounded')
            else
                progressRect:setPercent(0)
            end

            local updateFunc = function()
                updateCooldown(progressRect, duration, spell.id, 0)
            end
            local finishFunc = function()
                cooldown[spell.id] = nil
                progressRect:hide()
            end
            progressRect:setPercent(0)
            updateFunc()
            cooldown[spell.id] = duration
        end
    end
end

function onSpellGroupCooldown(groupId, duration)
    local slot
    local spellGroup = 0
    for v, k in pairs(actionBarPanel:getChildren()) do
        local spell, profile, spellName
        if k.words then
            spell, profile, spellName = Spells.getSpellByWords(k.words)
        else
            if k.itemId and k.itemId > 0 then
                spell, profile, spellName = Spells.getSpellByClientId(k.itemId)
            end
        end
        if spell then
            if spell.group[groupId] ~= nil then
                local continue = false
                if not cooldown[spell.id] or cooldown[spell.id] and cooldown[spell.id] < duration then
                    local oldProgressBar = k:recursiveGetChildById('progress' .. spell.id)
                    if oldProgressBar then
                        cooldown[spell.id] = nil
                        oldProgressBar:hide()
                    end
                    continue = true
                elseif cooldown[spell.id] and cooldown[spell.id] >= duration then
                    continue = false
                end
                if continue then
                    slot = k
                    local progressRect = slot:recursiveGetChildById('progress' .. groupId)
                    if not progressRect then
                        progressRect = g_ui.createWidget('SpellProgressRect', slot)
                        progressRect:setId('progress' .. groupId)
                        progressRect.item = slot
                        progressRect:fill('parent')
                        progressRect:setFont('verdana-11px-rounded')
                    else
                        progressRect:setPercent(0)
                    end

                    local updateFunc = function()
                        updateGroupCooldown(progressRect, duration, groupId)
                    end
                    local finishFunc = function()
                        groupCooldown[groupId] = false
                        progressRect:hide()
                    end
                    progressRect:setPercent(0)
                    updateFunc()
                    groupCooldown[groupId] = true
                end
            end
        end
    end
end

function filterSpells(text)
    if #text > 0 then
        text = text:lower()

        for index, spellListLabel in pairs(spellsPanel:getChildren()) do
            if string.find(spellListLabel.name:lower(), text) or string.find(spellListLabel.words:lower(), text) then
                showSpell(spellListLabel)
            else
                hideSpell(spellListLabel)
            end
        end

    else
        for index, spellListLabel in pairs(spellsPanel:getChildren()) do
            showSpell(spellListLabel)
        end
    end
end

function hideSpell(spellListLabel)
    if spellListLabel:isVisible() then
        spellListLabel:hide()
        spellListLabel:setHeight(0)
    end
end

function showSpell(spellListLabel)
    if not spellListLabel:isVisible() then
        spellListLabel:setHeight(spellListLabel.defaultHeight)
        spellListLabel:show()
    end
end

function onDecrementHorizontalScroll(value)
    if value == 999 then
        value = math.floor(actionBarPanel:getWidth() / 36) * 36
    end

    actionBar:getChildById('nextButton'):setEnabled(true)
    actionBar:getChildById('nextSkipButton'):setEnabled(true)
    local horizontalScroll = actionBar:getChildById('horizontalScroll')
    if (horizontalScroll:getValue() - value) <= horizontalScroll:getMinimum() then
        actionBar:getChildById('prevButton'):setEnabled(false)
        actionBar:getChildById('prevSkipButton'):setEnabled(false)
    else
        actionBar:getChildById('prevButton'):setEnabled(true)
        actionBar:getChildById('prevSkipButton'):setEnabled(true)
    end

    horizontalScroll:decrement(value)
end

function onIncrementHorizontalScroll(value)
    if value == 999 then
        value = math.floor(actionBarPanel:getWidth() / 36) * 36
    end

    actionBar:getChildById('prevButton'):setEnabled(true)
    actionBar:getChildById('prevSkipButton'):setEnabled(true)
    local horizontalScroll = actionBar:getChildById('horizontalScroll')
    if (horizontalScroll:getValue() + value) >= horizontalScroll:getMaximum() then
        actionBar:getChildById('nextButton'):setEnabled(false)
        actionBar:getChildById('nextSkipButton'):setEnabled(false)
    else
        actionBar:getChildById('nextButton'):setEnabled(true)
        actionBar:getChildById('nextSkipButton'):setEnabled(true)
    end

    horizontalScroll:increment(value)
end

function setLocked(v)
    isLocked = v
end

function getPanelActionbar()
    return actionBar
end