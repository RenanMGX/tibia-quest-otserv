-- @docclass Creature
-- @docconsts @{
NpcIconNone = 0
NpcIconChat = 1
NpcIconTrade = 2
NpcIconQuest = 3
NpcIconTradeQuest = 4

CreatureTypePlayer = 0
CreatureTypeMonster = 1
CreatureTypeNpc = 2
CreatureTypeSummonOwn = 3
CreatureTypeSummonOther = 4
CreatureTypeHidden = 5

-- @}

function getNextSkullId(skullId)
    if skullId == SkullRed or skullId == SkullBlack then
        return SkullBlack
    end
    return SkullRed
end

function getSkullImagePath(skullId)
    local path
    if skullId == SkullYellow then
        path = '/images/game/skulls/skull_yellow'
    elseif skullId == SkullGreen then
        path = '/images/game/skulls/skull_green'
    elseif skullId == SkullWhite then
        path = '/images/game/skulls/skull_white'
    elseif skullId == SkullRed then
        path = '/images/game/skulls/skull_red'
    elseif skullId == SkullBlack then
        path = '/images/game/skulls/skull_black'
    elseif skullId == SkullOrange then
        path = '/images/game/skulls/skull_orange'
    end
    return path
end

function getShieldImagePathAndBlink(shieldId)
    local path, blink
    if shieldId == ShieldWhiteYellow then
        path, blink = '/images/game/shields/shield_yellow_white', false
    elseif shieldId == ShieldWhiteBlue then
        path, blink = '/images/game/shields/shield_blue_white', false
    elseif shieldId == ShieldBlue then
        path, blink = '/images/game/shields/shield_blue', false
    elseif shieldId == ShieldYellow then
        path, blink = '/images/game/shields/shield_yellow', false
    elseif shieldId == ShieldBlueSharedExp then
        path, blink = '/images/game/shields/shield_blue_shared', false
    elseif shieldId == ShieldYellowSharedExp then
        path, blink = '/images/game/shields/shield_yellow_shared', false
    elseif shieldId == ShieldBlueNoSharedExpBlink then
        path, blink = '/images/game/shields/shield_blue_not_shared', true
    elseif shieldId == ShieldYellowNoSharedExpBlink then
        path, blink = '/images/game/shields/shield_yellow_not_shared', true
    elseif shieldId == ShieldBlueNoSharedExp then
        path, blink = '/images/game/shields/shield_blue_not_shared', false
    elseif shieldId == ShieldYellowNoSharedExp then
        path, blink = '/images/game/shields/shield_yellow_not_shared', false
    elseif shieldId == ShieldGray then
        path, blink = '/images/game/shields/shield_gray', false
    end
    return path, blink
end

function getEmblemImagePath(emblemId)
    local path
    if emblemId == EmblemGreen then
        path = '/images/game/emblems/emblem_green'
    elseif emblemId == EmblemRed then
        path = '/images/game/emblems/emblem_red'
    elseif emblemId == EmblemBlue then
        path = '/images/game/emblems/emblem_blue'
    elseif emblemId == EmblemMember then
        path = '/images/game/emblems/emblem_member'
    elseif emblemId == EmblemOther then
        path = '/images/game/emblems/emblem_other'
    end
    return path
end

function getTypeImagePath(creatureType)
    local path
    if creatureType == CreatureTypeSummonOwn then
        path = '/images/game/creaturetype/summon_own'
    elseif creatureType == CreatureTypeSummonOther then
        path = '/images/game/creaturetype/summon_other'
    end
    return path
end

function getIconImagePath(iconId)
    local path
    if iconId == NpcIconChat then
        path = '/images/game/npcicons/icon_chat'
    elseif iconId == NpcIconTrade then
        path = '/images/game/npcicons/icon_trade'
    elseif iconId == NpcIconQuest then
        path = '/images/game/npcicons/icon_quest'
    elseif iconId == NpcIconTradeQuest then
        path = '/images/game/npcicons/icon_tradequest'
    end
    return path
end

function Creature:onSkullChange(skullId)
    local imagePath = getSkullImagePath(skullId)
    if imagePath then
        self:setSkullTexture(imagePath)
    end
end

function Creature:onShieldChange(shieldId)
    local imagePath, blink = getShieldImagePathAndBlink(shieldId)
    if imagePath then
        self:setShieldTexture(imagePath, blink)
    end
end

function Creature:onEmblemChange(emblemId)
    local imagePath = getEmblemImagePath(emblemId)
    if imagePath then
        self:setEmblemTexture(imagePath)
    end
end

function Creature:onTypeChange(typeId)
    local imagePath = getTypeImagePath(typeId)
    if imagePath then
        self:setTypeTexture(imagePath)
    end
end

function Creature:onIconChange(iconId)
    local imagePath = getIconImagePath(iconId)
    if imagePath then
        self:setIconTexture(imagePath)
    end
end

local FAMILIAR_NAMES = {
    ['thundergiant'] = true,
    ['grovebeast'] = true,
    ['emberwing'] = true,
    ['skullfrost'] = true,
    ['omniphant'] = true,
    ['moonhunter'] = true,
    ['monk familiar'] = true
}

local SummonMetadata = {}

function Creature.registerSummonMetadata(list)
    if type(list) ~= 'table' then return end
    for _, entry in ipairs(list) do
        local cid = tonumber(entry.id)
        if cid then
            SummonMetadata[cid] = {
                masterId = tonumber(entry.masterId) or 0,
                pet = entry.pet == true,
                ally = entry.ally == true
            }
        end
    end
end

function Creature.clearSummonMetadata()
    SummonMetadata = {}
end

function Creature:getSummonMeta()
    return SummonMetadata[self:getId()]
end

function Creature:isFamiliarName()
    if self.isPlayer and self:isPlayer() then
        return false
    end
    local name = self:getName()
    return name ~= nil and FAMILIAR_NAMES[name:lower()] == true
end

function Creature:isFamiliar()
    local meta = SummonMetadata[self:getId()]
    if meta and meta.pet then
        return true
    end
    return self:isFamiliarName()
end

function Creature:isOwnSummon()
    local t = self.getType and self:getType() or nil
    if t == CreatureTypeSummonOwn or t == 3 then
        return true
    end
    local lp = g_game.getLocalPlayer()
    local meta = SummonMetadata[self:getId()]
    if lp and meta and meta.masterId == lp:getId() then
        return true
    end
    return false
end

function Creature:isOwnFamiliar()
    if not self:isOwnSummon() then
        return false
    end
    local meta = SummonMetadata[self:getId()]
    if meta and meta.pet then
        return true
    end
    return self:isFamiliarName()
end

function Creature:isFamiliarOrSummon()
    local t = self.getType and self:getType() or nil
    if t == CreatureTypeSummonOwn or t == CreatureTypeSummonOther or t == 3 or t == 4 then
        return true
    end
    if SummonMetadata[self:getId()] ~= nil then
        return true
    end
    if self:isFamiliarName() then
        return true
    end
    return false
end

function Creature:isAlly()
    return self:isFriendlySummon()
end

function Creature:isFriendlySummon()
    if self:isOwnSummon() then
        return true
    end
    local lp = g_game.getLocalPlayer()
    local meta = SummonMetadata[self:getId()]
    if meta then
        if meta.ally then
            return true
        end
        if meta.masterId and meta.masterId > 0 then
            if lp and meta.masterId == lp:getId() then
                return true
            end
            local master = g_map.getCreatureById(meta.masterId)
            if master then
                if master:isLocalPlayer() then
                    return true
                end
                if master:getShield() > ShieldWhiteBlue then
                    return true
                end
                if (not g_game.isSafeFight or g_game.isSafeFight()) and master:getSkull() == SkullNone then
                    return true
                end
            end
        end
    end
    if self:isFamiliarName() then
        if not g_game.isSafeFight or g_game.isSafeFight() then
            return true
        end
    end
    return false
end

function Creature:onDisappear()
    SummonMetadata[self:getId()] = nil
end
