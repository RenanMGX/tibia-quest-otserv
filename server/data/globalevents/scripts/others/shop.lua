-- ### CONFIG ###
-- message to player "type", if delivery of item debugs client, it can be because of undefinied type (type that does not exist in your server LUA)
SHOP_MSG_TYPE = MESSAGE_EVENT_ADVANCE
-- ### END OF CONFIG ###
MESSAGE_ERROR_CONTACT = "[ERRO] Shop Donate. Contate o Administrador! Erro disponível no Console."

local MountsShop = {
    -- VIP Mounts (legado)
    [80099] = 104,
    -- Normal Mounts (legado)
    [80032] = 33,
    [80040] = 41,
    [80022] = 23,
    [80008] = 9,
    [80030] = 37,
    [80033] = 34,
    [80035] = 36,
    [80043] = 45,
    [80044] = 46,
    [80045] = 47,
    [80046] = 48,
    [80047] = 49,
    [80048] = 50,
    [80049] = 51,
    [80050] = 52,
    [80051] = 53,
    [80052] = 54,
    [80053] = 55,
    [80054] = 56,
    [80055] = 57,
    [80056] = 58,
    [80057] = 59,
    [80058] = 60,
    [80060] = 62,
    [80062] = 64,
    [80063] = 65,
    [80064] = 66,
    [80065] = 67,
    [80067] = 69,
    [80068] = 70,
    [80069] = 71,
    [80071] = 73,
    [80072] = 74,
    [80073] = 75,
    [80080] = 82,
    [80081] = 83,
    [80082] = 84,
    [80087] = 89,
    [80088] = 90,
    [80089] = 91
}

local AddonsShop = {
    -- Legado
    [28452] = {f = 632, m = 633},
    [28453] = {f = 635, m = 634},
    [28454] = {f = 636, m = 637},
    [28455] = {f = 664, m = 665},
    [28457] = {f = 683, m = 684},
    [28458] = {f = 694, m = 695},
    [28456] = {f = 666, m = 667},
    [28461] = {f = 724, m = 725},
    [28462] = {f = 732, m = 733},
    [28464] = {f = 749, m = 750},
    [28465] = {f = 759, m = 760}
}

local function markTransactionRealized(transactionId)
    db.asyncQuery("DELETE FROM `z_ots_comunication` WHERE `id` = " .. transactionId)
    db.asyncQuery("UPDATE `z_shop_history_item` SET `trans_state`= 'realized', `trans_real`=" .. os.time() .. " WHERE `id` = " .. transactionId)
end

local function deliverItemToInbox(player, itemId, itemCount)
    local itemType = ItemType(itemId)
    if not itemType or itemType:getId() == 0 then
        return false, "Item ID invalido: " .. tostring(itemId)
    end

    local targetInbox = player:getInbox()
    if not targetInbox then
        return false, "Depot Inbox nao encontrado"
    end

    local count = math.max(1, itemCount or 1)
    if itemType:isStackable() then
        local remaining = count
        while remaining > 0 do
            local stack = math.min(remaining, 100)
            local added = targetInbox:addItem(itemId, stack, INDEX_WHEREEVER, FLAG_NOLIMIT)
            if not added then
                return false, "Falha ao adicionar item empilhavel no Inbox"
            end
            remaining = remaining - stack
        end
        return true
    end

    local defaultCharges = itemType:getCharges()
    local subType = (defaultCharges and defaultCharges > 0) and defaultCharges or 1

    if count == 1 then
        local added = targetInbox:addItem(itemId, subType, INDEX_WHEREEVER, FLAG_NOLIMIT)
        if not added then
            return false, "Falha ao adicionar item no Inbox"
        end
        return true
    end

    local container = targetInbox:addItem(11119, 1, INDEX_WHEREEVER, FLAG_NOLIMIT)
    if not container then
        return false, "Falha ao criar container no Inbox"
    end

    local shopContainer = Container(container:getUniqueId())
    if not shopContainer then
        return false, "Container criado nao e valido"
    end

    for i = 1, count do
        local added = shopContainer:addItem(itemId, subType, INDEX_WHEREEVER, FLAG_NOLIMIT)
        if not added then
            return false, "Falha ao adicionar item no container do Inbox"
        end
        if i % 19 == 0 and i < count then
            local nextContainer = shopContainer:addItem(11119, 1, INDEX_WHEREEVER, FLAG_NOLIMIT)
            if not nextContainer then
                return false, "Falha ao criar subcontainer no Inbox"
            end
            shopContainer = Container(nextContainer:getUniqueId())
            if not shopContainer then
                return false, "Subcontainer criado nao e valido"
            end
        end
    end

    return true
end

function onThink(interval)
    local resultId = db.storeQuery("SELECT * FROM z_ots_comunication")
    if resultId ~= false then
        repeat
            local transactionId = tonumber(result.getDataInt(resultId, "id"))
            local player = Player(result.getDataString(resultId, "name"))

            if player and transactionId then
                local itemId = result.getDataInt(resultId, "param1")
                local itemCount = result.getDataInt(resultId, "param2")
                local containerId = tonumber(result.getDataString(resultId, "param3")) or 0
                local containerItemsInsideCount = tonumber(result.getDataString(resultId, "param4")) or 0
                local shopOfferType = result.getDataString(resultId, "param5")
                local shopOfferName = result.getDataString(resultId, "param6")

                if shopOfferType == "item" or shopOfferType == "itemvip" then
                    local ok, err = deliverItemToInbox(player, itemId, itemCount)
                    if ok then
                        player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
                        player:sendTextMessage(SHOP_MSG_TYPE, "Você recebeu " .. shopOfferName .. " do Store. O item foi enviado para o seu Depot (Your Inbox).")
                        markTransactionRealized(transactionId)
                    else
                        player:sendTextMessage(SHOP_MSG_TYPE, MESSAGE_ERROR_CONTACT)
                        print("[ERRO] Shop Donate (" .. player:getName() .. ") - " .. tostring(err) .. " - ITEM ID: " .. tostring(itemId) .. ", ITEM COUNT: " .. tostring(itemCount))
                    end

                elseif shopOfferType == "vipdays" then
                    local now = os.time()
                    local currentVip = player:getStorageValue(51049)
                    local newVip = (currentVip < now and now or currentVip) + (itemCount * 86400)
                    player:setStorageValue(51049, newVip)
                    local vipDays = math.ceil((newVip - now) / 86400)
                    player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
                    player:sendTextMessage(SHOP_MSG_TYPE, "Você recebeu " .. shopOfferName .. " do Store. Agora você tem " .. vipDays .. " dias!")
                    markTransactionRealized(transactionId)

                elseif shopOfferType == "pacc" then
                    local days = math.max(1, itemCount or 1)
                    player:addPremiumDays(days)
                    player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
                    player:sendTextMessage(SHOP_MSG_TYPE, "Você recebeu " .. shopOfferName .. " (" .. days .. " dias de Premium Account) do Store!")
                    markTransactionRealized(transactionId)

                elseif shopOfferType == "bless" then
                    for b = 1, 8 do
                        if not player:hasBlessing(b) then
                            player:addBlessing(b, 1)
                        end
                    end
                    player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
                    player:sendTextMessage(SHOP_MSG_TYPE, "Você recebeu " .. shopOfferName .. " do Store!")
                    markTransactionRealized(transactionId)

                elseif shopOfferType == "container" then
                    local newContainerUID = doCreateItemEx(containerId, 1)
                    local newContainer = newContainerUID and Container(newContainerUID) or nil
                    if not newContainer then
                        player:sendTextMessage(SHOP_MSG_TYPE, MESSAGE_ERROR_CONTACT)
                        print("[ERRO] Shop Donate (" .. player:getName() .. ") - não pode criar Container - ID inválido - CONTAINER ID:" .. tostring(containerId))
                    else
                        local buildOk = true
                        for i = 1, containerItemsInsideCount do
                            local newItemUID = doCreateItemEx(itemId, itemCount)
                            local newItem = newItemUID and Item(newItemUID) or nil
                            if not newItem then
                                buildOk = false
                                print("[ERRO] Shop Donate (" .. player:getName() .. ") - não pode criar Item - ITEM ID: " .. tostring(itemId) .. ", ITEM COUNT: " .. tostring(itemCount))
                                break
                            end
                            local addRes = newContainer:addItemEx(newItem)
                            if type(addRes) ~= "number" or addRes ~= RETURNVALUE_NOERROR then
                                buildOk = false
                                print("[ERRO] Shop Donate (" .. player:getName() .. ") - não pode adicionar item no Container - ITEM ID: " .. tostring(itemId))
                                break
                            end
                        end

                        local targetInbox = player:getInbox()
                        if buildOk and targetInbox then
                            local receivedItemStatus = targetInbox:addItemEx(newContainer, INDEX_WHEREEVER, FLAG_NOLIMIT)
                            if type(receivedItemStatus) == "number" and receivedItemStatus == RETURNVALUE_NOERROR then
                                player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
                                player:sendTextMessage(SHOP_MSG_TYPE, "Você recebeu " .. shopOfferName .. " do Store. O item foi enviado para o seu Depot (Your Inbox).")
                                markTransactionRealized(transactionId)
                            else
                                player:sendTextMessage(SHOP_MSG_TYPE, MESSAGE_ERROR_CONTACT)
                                print("[ERRO] Shop Donate (" .. player:getName() .. ") - não pode adicionar Container no Depot Inbox - CONTAINER ID:" .. tostring(containerId))
                            end
                        else
                            player:sendTextMessage(SHOP_MSG_TYPE, MESSAGE_ERROR_CONTACT)
                        end
                    end

                elseif shopOfferType == "mount" then
                    local mountId = MountsShop[itemId] or itemId
                    if mountId and mountId > 0 and player:addMount(mountId) then
                        if MountsShop[itemId] then
                            player:setStorageValue(itemId, 1)
                        end
                        player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
                        player:sendTextMessage(SHOP_MSG_TYPE, "Você recebeu " .. shopOfferName .. " do Shop Donate!")
                        markTransactionRealized(transactionId)
                    else
                        print("[ERRO] Shop Donate - Mount ID invalido em z_ots_comunication: " .. tostring(itemId))
                        db.asyncQuery("DELETE FROM `z_ots_comunication` WHERE `id` = " .. transactionId)
                    end

                elseif shopOfferType == "addon" then
                    local maleLook, femaleLook
                    if AddonsShop[itemId] then
                        maleLook = AddonsShop[itemId].m
                        femaleLook = AddonsShop[itemId].f
                    else
                        maleLook = itemId
                        femaleLook = itemCount
                    end

                    if (maleLook and maleLook > 0) or (femaleLook and femaleLook > 0) then
                        if maleLook and maleLook > 0 then
                            player:addOutfit(maleLook)
                            player:addOutfitAddon(maleLook, 3)
                        end
                        if femaleLook and femaleLook > 0 then
                            player:addOutfit(femaleLook)
                            player:addOutfitAddon(femaleLook, 3)
                        end
                        if AddonsShop[itemId] then
                            player:setStorageValue(itemId, 1)
                        end
                        player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
                        player:sendTextMessage(SHOP_MSG_TYPE, "Você recebeu " .. shopOfferName .. " do Shop Donate!")
                        markTransactionRealized(transactionId)
                    else
                        print("[ERRO] Shop Donate - Addon ID invalido em z_ots_comunication: " .. tostring(itemId))
                        db.asyncQuery("DELETE FROM `z_ots_comunication` WHERE `id` = " .. transactionId)
                    end
                end
            end
        until not result.next(resultId)
        result.free(resultId)
    end

    return true
end
