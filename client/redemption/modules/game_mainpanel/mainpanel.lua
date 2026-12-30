local standModeBox
local chaseModeBox
local optionsAmount = 0
local specialsAmount = 0
local storeAmount = 0
local createOrderCounter = 0

local chaseModeRadioGroup

local function calculatePanelHeightFromPanel(panel, icon_height, cell_spacing, max_icons_per_row)
    if not panel then
        return 0
    end
    local icon_count = 0
    for _, icon in ipairs(panel:getChildren()) do
        if icon:isVisible() then
            icon_count = icon_count + 1
        end
    end
    if icon_count <= 0 then
        return 0
    end

    local rows = math.ceil(icon_count / max_icons_per_row)
    return (rows * icon_height) + ((rows - 1) * cell_spacing)
end

function reloadMainPanelSizes()
    local main = modules.game_interface.getMainRightPanel()
    local rightPanel = modules.game_interface.getRightPanel()

    if not main or not rightPanel then
        return
    end

    local height = 1

    for _, panel in ipairs(main:getChildren()) do
        if panel.panelHeight ~= nil then
            if panel:isVisible() then
                if panel:getId() == 'mainoptionspanel' and panel:isOn() then
                    local store_panel = panel.onPanel and panel.onPanel.store
                    local store_height = math.max(20, calculatePanelHeightFromPanel(store_panel, 20, 2, 1))
                    if store_panel then
                        store_panel:setHeight(store_height)
                    end

                    local options_panel = optionsController.ui.onPanel.options
                    local options_height = calculatePanelHeightFromPanel(options_panel, 20, 2, 5)

                    local specials_panel = optionsController.ui.onPanel.specials
                    local specials_height = calculatePanelHeightFromPanel(specials_panel, 20, 2, 2)

                    local max_panel_height = math.max(options_height, specials_height)
                    -- onPanel top margin (8) + store + options top margin (6) + grid + bottom pad (4)
                    local total_panel_height = 8 + store_height + (max_panel_height > 0 and (6 + max_panel_height) or 0) + 4
                    panel:setHeight(total_panel_height)
                    height = height + total_panel_height
                else
                    panel:setHeight(panel.panelHeight)
                    height = height + panel.panelHeight
                end
            else
                panel:setHeight(0)
            end
        end
    end

    main:setHeight(height)
    rightPanel:fitAll()
end

-- @ Options
local optionsShrink = false
local function refreshOptionsSizes()
    if not optionsController or not optionsController.ui then
        return
    end
    if optionsShrink then
        optionsController.ui:setOn(false)
        optionsController.ui.onPanel:hide()
        optionsController.ui.offPanel:show()
    else
        optionsController.ui:setOn(true)
        optionsController.ui.onPanel:show()
        optionsController.ui.offPanel:hide()
    end
    reloadMainPanelSizes()
end

local function sortPanelChildren(panel)
    if not panel then
        return
    end
    local children = panel:getChildren()
    table.sort(children, function(a, b)
        local ia = a.index or 1000
        local ib = b.index or 1000
        if ia ~= ib then
            return ia < ib
        end
        return (a._createOrder or 0) < (b._createOrder or 0)
    end)
    panel:reorderChildren(children)
end

function refreshButtonsLayout()
    if not optionsController or not optionsController.ui or not optionsController.ui.onPanel then
        return
    end
    sortPanelChildren(optionsController.ui.onPanel.options)
    sortPanelChildren(optionsController.ui.onPanel.specials)
    refreshOptionsSizes()
end

local function createButton_large(id, description, image, callback, special, front)
    -- fast version
    local panel = optionsController.ui.onPanel.store

    storeAmount = storeAmount + 1

    local button = panel:getChildById(id)
    if not button then
        button = g_ui.createWidget('largeToggleButton')
        if front then
            panel:insertChild(1, button)
        else
            panel:addChild(button)
        end
    end
    button:setId(id)
    button:setTooltip(description)
    button:setImageSource(image)
    button:setImageClip('0 0 108 20')
    button.onMouseRelease = function(widget, mousePos, mouseButton)
        if widget:containsPoint(mousePos) and mouseButton ~= MouseMidButton then
            callback()
            return true
        end
    end

    return button
end

local function createButton(id, description, image, callback, special, front, index)
    local panel
    if special then
        panel = optionsController.ui.onPanel.specials
        specialsAmount = specialsAmount + 1
    else
        panel = optionsController.ui.onPanel.options
        optionsAmount = optionsAmount + 1
    end

    local button = panel:getChildById(id)
    if not button then
        button = g_ui.createWidget('MainToggleButton')
        if front then
            panel:insertChild(1, button)
        else
            panel:addChild(button)
        end
    end

    button:setId(id)
    button:setTooltip(description)
    button:setSize('20 20')
    button:setImageSource(image)
    button:setImageClip('0 0 20 20')
    button.onMouseRelease = function(widget, mousePos, mouseButton)
        if widget:containsPoint(mousePos) and mouseButton ~= MouseMidButton then
            callback()
            return true
        end
    end
    if not button._createOrder then
        createOrderCounter = createOrderCounter + 1
        button._createOrder = createOrderCounter
    end
    if type(index) == 'number' then
        button.index = index
    elseif not button.index then
        button.index = 1000
    end

    refreshButtonsLayout()
    return button
end

optionsController = Controller:new()
optionsController:setUI('mainoptionspanel', modules.game_interface.getMainRightPanel())

function optionsController:onInit()
    createButton_large('Store shop', tr('Store shop'), '/images/options/store_large', toggleStore,
    false, 8)

end

function toggleStore()
    if  g_game.getFeature(GameIngameStore) then
        modules.game_store.toggle() -- cipsoft packets
    else
        modules.game_shop.toggle() -- custom from v8
    end
end

function optionsController:onTerminate()
end

function optionsController:onGameStart()
    optionsShrink = g_settings.getBoolean('mainpanel_shrink_options')
    modules.game_interface.setupOptionsMainButton()
    modules.client_options.setupOptionsMainButton()
    refreshButtonsLayout()
    scheduleEvent(refreshButtonsLayout, 50)
end

function optionsController:onGameEnd()
end

function changeOptionsSize()
    optionsShrink = not optionsShrink
    g_settings.set('mainpanel_shrink_options', optionsShrink)
    refreshOptionsSizes()
end

function addToggleButton(id, description, image, callback, front, index)
    return createButton(id, description, image, callback, false, front, index)
end

function addSpecialToggleButton(id, description, image, callback, front, index)
    return createButton(id, description, image, callback, true, front, index)
end

function addStoreButton(id, description, image, callback, front)
    return createButton_large(id, description, image, callback, true, front)
end
-- @ End of Options

