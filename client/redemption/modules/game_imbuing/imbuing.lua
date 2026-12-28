local GOLD_TOKEN_CLIENT_ID = 22721
local GOLD_TOKEN_COSTS = {
    [1] = 2,
    [2] = 4,
    [3] = 6
}

Imbuing = {}
local imbuingWindow
local bankGold = 0
local inventoryGold = 0
local itemImbuements = {}
local emptyImbue
local groupsCombo
local imbueLevelsCombo
local protectionBtn
local clearImbue
local selectedImbue
local imbueItems = {}
local protection = false
local clearConfirmWindow
local imbueConfirmWindow
local hasRequiredSources = false
local usingGoldTokens = false
local currentTokenNeeded = 0

local function getGoldTokenCount()
    for _, item in ipairs(imbueItems) do
        if item and item:getId() == GOLD_TOKEN_CLIENT_ID then
            return item:getCount() or 0
        end
    end
    local lastItem = imbueItems[#imbueItems]
    if lastItem and lastItem:getId() == GOLD_TOKEN_CLIENT_ID then
        return lastItem:getCount() or 0
    end
    local player = g_game and g_game.getLocalPlayer and g_game.getLocalPlayer()
    if player and player.getItemsCount then
        return player:getItemsCount(GOLD_TOKEN_CLIENT_ID) or 0
    end
    return 0
end

local function updateImbueButtonState()
    if not selectedImbue or not emptyImbue then
        return
    end
    local cost = selectedImbue['cost'] or 0
    if protection then
        cost = cost + (selectedImbue['protectionCost'] or 0)
    end
    local hasGold = (bankGold + inventoryGold) >= cost
    emptyImbue.cost:setColor(hasGold and 'white' or 'red')

    if hasGold and (hasRequiredSources or usingGoldTokens) then
        emptyImbue.imbue:setImageSource('/images/game/imbuing/imbue_green')
        emptyImbue.imbue:setEnabled(true)
    else
        emptyImbue.imbue:setImageSource('/images/game/imbuing/imbue_empty')
        emptyImbue.imbue:setEnabled(false)
    end
end

function init()
    connect(g_game, {
        onGameEnd = hide,
        onResourcesBalanceChange = Imbuing.onResourcesBalanceChange,
        onImbuementWindow = Imbuing.onImbuementWindow,
        onCloseImbuementWindow = Imbuing.onCloseImbuementWindow
    })

    imbuingWindow = g_ui.displayUI('imbuing')
    emptyImbue = imbuingWindow.emptyImbue
    groupsCombo = emptyImbue.groups
    imbueLevelsCombo = emptyImbue.imbuement
    protectionBtn = emptyImbue.protection
    clearImbue = imbuingWindow.clearImbue
    imbuingWindow:hide()
    local player = g_game.getLocalPlayer()
    if player then
        bankGold = player:getResourceBalance(ResourceTypes.BANK_BALANCE)
        inventoryGold = player:getResourceBalance(ResourceTypes.GOLD_EQUIPPED)
        imbuingWindow.balance:setText(tr('Balance') .. ':\n' .. (player:getTotalMoney()))
    end

    groupsCombo.onOptionChange = function(widget)
        imbueLevelsCombo:clearOptions()
        if itemImbuements ~= nil then
            local opt = groupsCombo:getCurrentOption()
            local selectedGroup = opt and opt.text
            for _, imbuement in ipairs(itemImbuements) do
                if imbuement['group'] == selectedGroup then
                    emptyImbue.imbuement:addOption(imbuement['name'])
                end
            end
            imbueLevelsCombo.onOptionChange(imbueLevelsCombo)
        end
    end

    imbueLevelsCombo.onOptionChange = function(widget)
        setProtection(false)
        local opt = groupsCombo:getCurrentOption()
        local selectedGroup = opt and opt.text
        for _, imbuement in ipairs(itemImbuements) do
            if imbuement['group'] == selectedGroup then
                if #imbuement['sources'] == widget.currentIndex then
                    selectedImbue = imbuement
                    hasRequiredSources = true
                    for i, source in ipairs(imbuement['sources']) do
                        local owned = 0
                        local needed = source['item']:getCount() or 0
                        for _, item in ipairs(imbueItems) do
                            if item:getId() == source['item']:getId() then
                                owned = item:getCount() or 0
                                break
                            end
                        end
                        if owned < needed then
                            hasRequiredSources = false
                            emptyImbue.requiredItems:getChildByIndex(i).count:setColor('red')
                        else
                            emptyImbue.requiredItems:getChildByIndex(i).count:setColor('white')
                        end
                        emptyImbue.requiredItems:getChildByIndex(i).count:setText(owned .. '/' .. needed)
                        emptyImbue.requiredItems:getChildByIndex(i).item:setItemId(source['item']:getId())
                        emptyImbue.requiredItems:getChildByIndex(i).item:setTooltip('The imbuement requires ' ..
                                                                                        source['description'] .. '.')
                    end
                    for i = 3, widget.currentIndex + 1, -1 do
                        emptyImbue.requiredItems:getChildByIndex(i).count:setText('')
                        emptyImbue.requiredItems:getChildByIndex(i).item:setItemId(0)
                        emptyImbue.requiredItems:getChildByIndex(i).item:setTooltip('')
                    end

                    currentTokenNeeded = GOLD_TOKEN_COSTS[widget.currentIndex] or (widget.currentIndex * 2)
                    local tokenCount = getGoldTokenCount()
                    usingGoldTokens = (not hasRequiredSources) and (tokenCount >= currentTokenNeeded)

                    if emptyImbue.info then
                        if usingGoldTokens then
                            emptyImbue.info:setText(tr('Using Gold Tokens (%d/%d) instead of creature products:', math.min(tokenCount, 999), currentTokenNeeded))
                            emptyImbue.info:setColor('#fbbf24')
                        elseif hasRequiredSources then
                            emptyImbue.info:setText(tr('Requires the following astral sources:'))
                            emptyImbue.info:setColor('white')
                        else
                            emptyImbue.info:setText(tr('Requires astral sources (or %d Gold Tokens: %d/%d):', currentTokenNeeded, math.min(tokenCount, 999), currentTokenNeeded))
                            emptyImbue.info:setColor('#fca5a5')
                        end
                    end

                    emptyImbue.protectionCost:setText(imbuement['protectionCost'])
                    emptyImbue.cost:setText(imbuement['cost'])
                    emptyImbue.successRate:setText(imbuement['successRate'] .. '%')
                    if selectedImbue['successRate'] > 50 then
                        emptyImbue.successRate:setColor('white')
                    else
                        emptyImbue.successRate:setColor('red')
                    end
                    emptyImbue.description:setText(imbuement['description'])
                    updateImbueButtonState()
                end
            end
        end
    end

    protectionBtn.onClick = function()
        setProtection(not protection)
    end
end

function setProtection(value)
    protection = value
    if protection then
        emptyImbue.cost:setText(selectedImbue['cost'] + selectedImbue['protectionCost'])
        emptyImbue.successRate:setText('100%')
        emptyImbue.successRate:setColor('green')
        protectionBtn:setImageClip(torect('66 0 66 66'))
    else
        if selectedImbue then
            emptyImbue.cost:setText(selectedImbue['cost'])
            emptyImbue.successRate:setText(selectedImbue['successRate'] .. '%')
            if selectedImbue['successRate'] > 50 then
                emptyImbue.successRate:setColor('white')
            else
                emptyImbue.successRate:setColor('red')
            end
        end
        protectionBtn:setImageClip(torect('0 0 66 66'))
    end
    updateImbueButtonState()
end

function terminate()
    disconnect(g_game, {
        onGameEnd = hide,
        onResourcesBalanceChange = Imbuing.onResourcesBalanceChange,
        onImbuementWindow = Imbuing.onImbuementWindow,
        onCloseImbuementWindow = Imbuing.onCloseImbuementWindow
    })

    if clearConfirmWindow then
        clearConfirmWindow:destroy()
        clearConfirmWindow = nil
    end
    if imbueConfirmWindow then
        imbueConfirmWindow:destroy()
        imbueConfirmWindow = nil
    end
    imbuingWindow:destroy()
end

function resetSlots()
    emptyImbue:setVisible(false)
    clearImbue:setVisible(false)
    for i = 1, 3 do
        imbuingWindow.itemInfo.slots:getChildByIndex(i):setText('Slot ' .. i)
        imbuingWindow.itemInfo.slots:getChildByIndex(i):setEnabled(false)
        imbuingWindow.itemInfo.slots:getChildByIndex(i):setTooltip(
            'Items can have up to three imbuements slots. This slot is not available for this item.')
        imbuingWindow.itemInfo.slots:getChildByIndex(i).onClick = nil
    end
end

function selectSlot(widget, slotId, activeSlot)
    if activeSlot then
        emptyImbue:setVisible(false)
        widget:setText(activeSlot[1]['name'])
        clearImbue.title:setText('Clear Imbuement "' .. activeSlot[1]['name'] .. '"')
        clearImbue.groups:clearOptions()
        clearImbue.groups:addOption(activeSlot[1]['group'])
        clearImbue.imbuement:clearOptions()
        clearImbue.imbuement:addOption(activeSlot[1]['name'])
        clearImbue.description:setText(activeSlot[1]['description'])

        local hours = string.format('%02.f', math.floor(activeSlot[2] / 3600))
        local mins = string.format('%02.f', math.floor(activeSlot[2] / 60 - (hours * 60)))
        clearImbue.time.timeRemaining:setText(hours .. ':' .. mins .. 'h')

        clearImbue.cost:setText(activeSlot[3])
        local canClear = (bankGold + inventoryGold) >= activeSlot[3]
        clearImbue.clear:setEnabled(canClear)
        clearImbue.cost:setColor(canClear and 'white' or 'red')

        local yesCallback = function()
            g_game.clearImbuement(slotId)
            widget:setText('Slot ' .. (slotId + 1))
            if clearConfirmWindow then
                clearConfirmWindow:destroy()
                clearConfirmWindow = nil
            end
        end
        local noCallback = function()
            imbuingWindow:show()
            imbuingWindow:raise()
            if clearConfirmWindow then
                clearConfirmWindow:destroy()
                clearConfirmWindow = nil
            end
        end

        clearImbue.clear.onClick = function()
            imbuingWindow:hide()
            clearConfirmWindow = displayGeneralBox(tr('Confirm Clearing'),
                                                   tr(
                                                       'Do you wish to spend ' .. activeSlot[3] ..
                                                           ' gold coins to clear the imbuement "' ..
                                                           activeSlot[1]['name'] .. '" from your item?'), {
                {
                    text = tr('Yes'),
                    callback = yesCallback
                },
                {
                    text = tr('No'),
                    callback = noCallback
                },
                anchor = AnchorHorizontalCenter
            }, yesCallback, noCallback)
        end

        clearImbue:setVisible(true)
    else
        emptyImbue:setVisible(true)
        clearImbue:setVisible(false)

        local yesCallback = function()
            g_game.applyImbuement(slotId, selectedImbue['id'], protection)
            if clearConfirmWindow then
                clearConfirmWindow:destroy()
                clearConfirmWindow = nil
            end
            widget:setText(selectedImbue['name'])
            imbuingWindow:show()
            imbuingWindow:raise()
        end
        local noCallback = function()
            imbuingWindow:show()
            imbuingWindow:raise()
            if clearConfirmWindow then
                clearConfirmWindow:destroy()
                clearConfirmWindow = nil
            end
        end

        emptyImbue.imbue.onClick = function()
            imbuingWindow:hide()
            local cost = selectedImbue['cost']
            local successRate = selectedImbue['successRate']
            if protection then
                cost = cost + selectedImbue['protectionCost']
                successRate = '100'
            end
            local sourceText = usingGoldTokens and (currentTokenNeeded .. ' Gold Tokens') or 'the required astral sources'
            clearConfirmWindow = displayGeneralBox(tr('Confirm Imbuing Attempt'),
                                                   'You are about to imbue your item with "' .. selectedImbue['name'] ..
                                                       '".\nYour chance to succeed is ' .. successRate ..
                                                       '%. It will consume ' .. sourceText .. ' and ' .. cost ..
                                                       ' gold coins.\nDo you wish to proceed?', {
                {
                    text = tr('Yes'),
                    callback = yesCallback
                },
                {
                    text = tr('No'),
                    callback = noCallback
                },
                anchor = AnchorHorizontalCenter
            }, yesCallback, noCallback)
        end
    end
end

function Imbuing.onImbuementWindow(itemId, slots, activeSlots, imbuements, needItems)
    if not itemId then
        return
    end
    resetSlots()
    imbueItems = table.copy(needItems)
    imbuingWindow.itemInfo.item:setItemId(itemId)

    for i = 1, slots do
        local slot = imbuingWindow.itemInfo.slots:getChildByIndex(i)
        slot.onClick = function(widget)
            selectSlot(widget, i - 1)
        end
        slot:setTooltip(
            'Use this slot to imbue your item. Depending on the item you can have up to three different imbuements.')
        slot:setEnabled(true)

        if slot:getId() == 'slot0' then
            selectSlot(slot, i - 1)
        end
    end

    for i, slot in pairs(activeSlots) do
        local activeSlotBtn = imbuingWindow.itemInfo.slots:getChildById('slot' .. i)
        activeSlotBtn.onClick = function(widget)
            selectSlot(widget, i, slot)
        end
        if activeSlotBtn:getId() == 'slot0' then
            selectSlot(activeSlotBtn, i, slot)
        end
    end

    if imbuements ~= nil then
        groupsCombo:clearOptions()
        imbueLevelsCombo:clearOptions()
        itemImbuements = table.copy(imbuements)
        for _, imbuement in ipairs(itemImbuements) do
            if not groupsCombo:isOption(imbuement['group']) then
                groupsCombo:addOption(imbuement['group'])
            end
        end
    end
    show()
end

function Imbuing.onResourcesBalanceChange(balance, oldBalance, type)
    if type == ResourceTypes.BANK_BALANCE then
        bankGold = balance
    elseif type == ResourceTypes.GOLD_EQUIPPED then
        inventoryGold = balance
    end
    local player = g_game.getLocalPlayer()
    if player then
        if type == ResourceTypes.BANK_BALANCE or type == ResourceTypes.GOLD_EQUIPPED then
            imbuingWindow.balance:setText(tr('Balance') .. ':\n' .. (player:getTotalMoney()))
            updateImbueButtonState()
        end
    end
end

function Imbuing.onCloseImbuementWindow()
    resetSlots()
end

function hide()
    g_game.closeImbuingWindow()
    imbuingWindow:hide()
end

function show()
    imbuingWindow:show()
    imbuingWindow:raise()
end

function toggle()
    if imbuingWindow:isVisible() then
        return hide()
    end
    show()
end
