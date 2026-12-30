local function computeBarWidth(totalWidth, currentValue, maxValue)
    if maxValue <= 0 then
        return totalWidth
    end
    local ratio = math.max(0, math.min(1, currentValue / maxValue))
    return math.min(totalWidth, math.max(12, math.ceil(totalWidth * ratio)))
end

-- @ Health/Mana
local function healthManaEvent()
    local player = g_game.getLocalPlayer()
    if not player then
        return
    end

    healthManaController.ui.health.text:setText(player:getHealth())
    healthManaController.ui.health.current:setWidth(computeBarWidth(
        healthManaController.ui.health.total:getWidth(), player:getHealth(), player:getMaxHealth()))

    healthManaController.ui.mana.text:setText(player:getMana())
    healthManaController.ui.mana.current:setWidth(computeBarWidth(
        healthManaController.ui.mana.total:getWidth(), player:getMana(), player:getMaxMana()))
end

healthManaController = Controller:new()
healthManaController:setUI('healthinfo', modules.game_interface.getMainRightPanel())

function healthManaController:onInit()
end

function healthManaController:onTerminate()
end

function healthManaController:onGameStart()
    healthManaController:registerEvents(LocalPlayer, {
        onHealthChange = healthManaEvent,
        onManaChange = healthManaEvent
    }):execute()
end

-- @ End of Health/Mana