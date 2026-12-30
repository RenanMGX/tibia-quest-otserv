setDefaultTab("Tools")
g_game.cancelAttackAndFollow()

local frags = 0
local unequip = false
local m = macro(50, "AntiRS & Msg", function() end)

function safeExit()
    CaveBot.setOff()
    TargetBot.setOff()
    g_game.cancelAttackAndFollow()
    g_game.cancelAttackAndFollow()
    g_game.cancelAttackAndFollow()
    modules.game_interface.forceExit()
end

onTextMessage(function(mode, text)
    if not m.isOn() then return end
    if not text:find("Warning! The murder of") then return end
    frags = frags + 1
    if killsToRs() < 6 or frags > 1 then
        EquipManager.setOff()
        schedule(100, function()
            local id = getLeft() and getLeft():getId()

            if id and not unequip then
                unequip = true
                local leftItem = getLeft()
                local moved = false
                if leftItem then
                    for cid, container in pairs(g_game.getContainers()) do
                        local tempSkip = G and G._closedBagsTempIds and G._closedBagsTempIds[cid]
                        local cname = (container:getName() or ""):lower()
                        if not tempSkip and not containerIsFull(container) and not (container.isLootContainer and container:isLootContainer()) and not cname:find("loot") and not cname:find("quiver") then
                            g_game.move(leftItem, container:getSlotPosition(container:getItemsCount()), leftItem:getCount())
                            moved = true
                            break
                        end
                    end
                end
                if not moved and g_game.equipItemId then
                    g_game.equipItemId(id)
                end
            end
            safeExit()
        end)
    end
end)