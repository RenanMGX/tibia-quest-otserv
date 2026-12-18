-- Character Mastery (!points)
-- Balanced for base vocations, promotions and Super Promotions (Level 400+)
-- Codificacao: ASCII / ISO-8859-1

local skillStorage = 62490
local skillPointsAdvanceStorage = 62491 -- highest level that awarded points (anti-exploit on death)
local modalId = 4869
local TextModalId = 4870 -- so player may return to skill window
local skillPointsPerLevel = 3 -- points per level
local maxSkillPointsLevel = 400 -- players only earn mastery points up to level 400
local skillPointsTalkaction = "!points"

-- Per-attribute upgrade count storages (62492..62502)
local upgradeStorages = {
    [1] = 62492, -- Health
    [2] = 62493, -- Mana
    [3] = 62494, -- Capacity
    [4] = 62495, -- Magic
    [5] = 62496, -- Fist
    [6] = 62497, -- Club
    [7] = 62498, -- Sword
    [8] = 62499, -- Axe
    [9] = 62500, -- Distance
    [10] = 62501, -- Shielding
    [11] = 62502 -- Fishing
}

-- Per-base-vocation rules: { gain, baseCost, costStep, maxUpgrades }
-- Total points from level 1..400 = ~1,176 to 1,197 points.
-- Progressive costs + hard caps keep Magic Level and combat skills impactful without breaking Super Promotions.
local attributeRulesByVoc = {
    [0] = { -- None / Rookgaard
        [1] = {gain = 15, baseCost = 10, costStep = 1, maxUpgrades = 20},
        [2] = {gain = 15, baseCost = 10, costStep = 1, maxUpgrades = 20},
        [3] = {gain = 20, baseCost = 6, costStep = 1, maxUpgrades = 20},
        [10] = {gain = 1, baseCost = 15, costStep = 3, maxUpgrades = 10},
        [11] = {gain = 1, baseCost = 5, costStep = 0, maxUpgrades = 30}
    },
    [1] = { -- Sorcerer / Master Sorcerer / Inferno Sorcerer / Void Sorcerer
        [1] = {gain = 25, baseCost = 10, costStep = 1, maxUpgrades = 25}, -- +625 HP max (550 pts)
        [2] = {gain = 60, baseCost = 10, costStep = 1, maxUpgrades = 25}, -- +1500 Mana max (550 pts)
        [3] = {gain = 30, baseCost = 6, costStep = 1, maxUpgrades = 20}, -- +600 Cap max (310 pts)
        [4] = {gain = 1, baseCost = 20, costStep = 4, maxUpgrades = 15}, -- +15 ML max (720 pts)
        [10] = {gain = 1, baseCost = 15, costStep = 3, maxUpgrades = 10}, -- +10 Shield max (285 pts)
        [11] = {gain = 1, baseCost = 5, costStep = 0, maxUpgrades = 30}
    },
    [2] = { -- Druid / Elder Druid / Terra Druid / Frost Druid
        [1] = {gain = 25, baseCost = 10, costStep = 1, maxUpgrades = 25}, -- +625 HP max (550 pts)
        [2] = {gain = 60, baseCost = 10, costStep = 1, maxUpgrades = 25}, -- +1500 Mana max (550 pts)
        [3] = {gain = 30, baseCost = 6, costStep = 1, maxUpgrades = 20}, -- +600 Cap max (310 pts)
        [4] = {gain = 1, baseCost = 20, costStep = 4, maxUpgrades = 15}, -- +15 ML max (720 pts)
        [10] = {gain = 1, baseCost = 15, costStep = 3, maxUpgrades = 10}, -- +10 Shield max (285 pts)
        [11] = {gain = 1, baseCost = 5, costStep = 0, maxUpgrades = 30}
    },
    [3] = { -- Paladin / Royal Paladin / Holy Paladin / Iron Paladin
        [1] = {gain = 35, baseCost = 10, costStep = 1, maxUpgrades = 25}, -- +875 HP max (550 pts)
        [2] = {gain = 40, baseCost = 10, costStep = 1, maxUpgrades = 25}, -- +1000 Mana max (550 pts)
        [3] = {gain = 40, baseCost = 6, costStep = 1, maxUpgrades = 20}, -- +800 Cap max (310 pts)
        [4] = {gain = 1, baseCost = 25, costStep = 5, maxUpgrades = 10}, -- +10 ML max (475 pts)
        [9] = {gain = 1, baseCost = 20, costStep = 4, maxUpgrades = 15}, -- +15 Dist max (720 pts)
        [10] = {gain = 1, baseCost = 15, costStep = 3, maxUpgrades = 15}, -- +15 Shield max (540 pts)
        [11] = {gain = 1, baseCost = 5, costStep = 0, maxUpgrades = 30}
    },
    [4] = { -- Knight / Elite Knight / Blood Knight / Templar Knight
        [1] = {gain = 50, baseCost = 10, costStep = 1, maxUpgrades = 25}, -- +1250 HP max (550 pts)
        [2] = {gain = 25, baseCost = 10, costStep = 1, maxUpgrades = 25}, -- +625 Mana max (550 pts)
        [3] = {gain = 50, baseCost = 6, costStep = 1, maxUpgrades = 20}, -- +1000 Cap max (310 pts)
        [4] = {gain = 1, baseCost = 30, costStep = 6, maxUpgrades = 8}, -- +8 ML max (408 pts)
        [5] = {gain = 1, baseCost = 20, costStep = 4, maxUpgrades = 15}, -- +15 Fist max (720 pts)
        [6] = {gain = 1, baseCost = 20, costStep = 4, maxUpgrades = 15}, -- +15 Club max (720 pts)
        [7] = {gain = 1, baseCost = 20, costStep = 4, maxUpgrades = 15}, -- +15 Sword max (720 pts)
        [8] = {gain = 1, baseCost = 20, costStep = 4, maxUpgrades = 15}, -- +15 Axe max (720 pts)
        [10] = {gain = 1, baseCost = 15, costStep = 3, maxUpgrades = 15}, -- +15 Shield max (540 pts)
        [11] = {gain = 1, baseCost = 5, costStep = 0, maxUpgrades = 30}
    }
}

local skillForVoc = {
    [0] = {1, 2, 3, 10, 11}, -- none (Rookgaard)
    [1] = {1, 2, 3, 4, 10, 11}, -- sorcerer
    [2] = {1, 2, 3, 4, 10, 11}, -- druid
    [3] = {1, 2, 3, 4, 9, 10, 11}, -- paladin
    [4] = {1, 2, 3, 4, 5, 6, 7, 8, 10, 11} -- knight (includes balanced Magic Level)
}

local skills = {
    [1] = {
        name = "Health",
        get = function(player) return player:getMaxHealth() end,
        apply = function(player, gain)
            player:setMaxHealth(player:getMaxHealth() + gain)
            return true
        end
    },
    [2] = {
        name = "Mana",
        get = function(player) return player:getMaxMana() end,
        apply = function(player, gain)
            player:setMaxMana(player:getMaxMana() + gain)
            return true
        end
    },
    [3] = {
        name = "Capacity",
        get = function(player) return math.floor(player:getCapacity() / 100) end,
        apply = function(player, gain)
            player:setCapacity(player:getCapacity() + (gain * 100))
            return true
        end
    },
    [4] = {
        name = "Magic",
        get = function(player) return player:getBaseMagicLevel() end,
        apply = function(player, gain)
            return player:addSkillLevels(SKILL_MAGLEVEL, gain)
        end
    },
    [5] = {
        name = "Fist",
        get = function(player) return player:getSkillLevel(SKILL_FIST) end,
        apply = function(player, gain)
            return player:addSkillLevels(SKILL_FIST, gain)
        end
    },
    [6] = {
        name = "Club",
        get = function(player) return player:getSkillLevel(SKILL_CLUB) end,
        apply = function(player, gain)
            return player:addSkillLevels(SKILL_CLUB, gain)
        end
    },
    [7] = {
        name = "Sword",
        get = function(player) return player:getSkillLevel(SKILL_SWORD) end,
        apply = function(player, gain)
            return player:addSkillLevels(SKILL_SWORD, gain)
        end
    },
    [8] = {
        name = "Axe",
        get = function(player) return player:getSkillLevel(SKILL_AXE) end,
        apply = function(player, gain)
            return player:addSkillLevels(SKILL_AXE, gain)
        end
    },
    [9] = {
        name = "Distance",
        get = function(player) return player:getSkillLevel(SKILL_DISTANCE) end,
        apply = function(player, gain)
            return player:addSkillLevels(SKILL_DISTANCE, gain)
        end
    },
    [10] = {
        name = "Shielding",
        get = function(player) return player:getSkillLevel(SKILL_SHIELD) end,
        apply = function(player, gain)
            return player:addSkillLevels(SKILL_SHIELD, gain)
        end
    },
    [11] = {
        name = "Fishing",
        get = function(player) return player:getSkillLevel(SKILL_FISHING) end,
        apply = function(player, gain)
            return player:addSkillLevels(SKILL_FISHING, gain)
        end
    }
}

local function getSkillGainMultiplier(player, skill)
    local legacyMultiplier = 1
    if DailyReward and DailyReward.getSkillMultiplier then
        local dailySkillMult = DailyReward.getSkillMultiplier(player)
        if dailySkillMult > 1 then
            legacyMultiplier = legacyMultiplier * dailySkillMult
        end
    end

    local voc = player:getVocation()
    if voc and voc:getId() == VOCATION_NONE and player:getLevel() >= 8 then
        return 1
    end

    if APPLY_SKILL_MULTIPLIER == false then
        return legacyMultiplier
    end

    if skill == SKILL_MAGLEVEL then
        return math.max(1, configManager.getNumber(configKeys.RATE_MAGIC) * legacyMultiplier)
    end
    return math.max(1, configManager.getNumber(configKeys.RATE_SKILL) * legacyMultiplier)
end

local function getAttributeRule(player, choiceId)
    local baseVoc = player:getBaseVocId()
    local vocRules = attributeRulesByVoc[baseVoc] or attributeRulesByVoc[0]
    return vocRules[choiceId]
end

local function getUpgradeCount(player, choiceId)
    local storage = upgradeStorages[choiceId]
    if not storage then
        return 0
    end
    local count = player:getStorageValue(storage)
    if count < 0 then
        return 0
    end
    return count
end

local function getUpgradeCost(rule, bought)
    return rule.baseCost + (rule.costStep * bought)
end

local function showResultModal(player, title, message)
    local textWindow = ModalWindow(TextModalId, title, message)
    textWindow:addButton(1, "Ok")
    textWindow:setDefaultEnterButton(1)
    textWindow:setDefaultEscapeButton(1)
    textWindow:sendToPlayer(player)
    return true
end

function Player:getBaseVocId()
    local voc = self:getVocation()
    if not voc then
        return 0
    end
    local base = voc:getBase()
    if base then
        return base:getId()
    end
    return voc:getId()
end

function getExpForLevel(level)
    level = level - 1
    return ((50 * level * level * level) - (150 * level * level) + (400 * level)) / 3
end

function Player:addSkillLevels(skill, count)
    count = math.max(1, count or 1)
    local voc = self:getVocation()
    if not voc then
        return false
    end

    if isInArray({SKILL_FIST, SKILL_CLUB, SKILL_SWORD, SKILL_AXE, SKILL_DISTANCE, SKILL_SHIELD, SKILL_FISHING}, skill) then
        local mult = getSkillGainMultiplier(self, skill)
        for i = 1, count do
            local req = voc:getRequiredSkillTries(skill, self:getSkillLevel(skill) + 1)
            if req <= 0 then
                return false
            end
            local xp = math.max(1, math.ceil(req / mult))
            self:addSkillTries(skill, xp)
        end
        return true
    end

    if skill == SKILL_MAGLEVEL then
        local mult = getSkillGainMultiplier(self, SKILL_MAGLEVEL)
        for i = 1, count do
            local req = voc:getRequiredManaSpent(self:getBaseMagicLevel() + 1)
            if req <= 0 then
                return false
            end
            local xp = math.max(1, math.ceil(req / mult))
            self:addManaSpent(xp)
        end
        return true
    end

    if skill == SKILL_LEVEL then
        for i = 1, count do
            local lv = self:getLevel()
            local xp = getExpForLevel(lv + 1) - getExpForLevel(lv)
            self:addExperience(xp, false)
        end
        return true
    end
    return false
end

function Player:sendSkillPointsWindow()
    local pts = self:getStorageValue(skillStorage)
    if pts < 0 then
        self:setStorageValue(skillStorage, 0)
        pts = 0
    end

    local header = string.format("Available points: [%d] | Max level for points: %d", pts, maxSkillPointsLevel)
    local window = ModalWindow(modalId, "Character Mastery", header)
    window:addButton(1, "Assign")
    window:addButton(2, "Exit")

    local vocChoices = skillForVoc[self:getBaseVocId()] or skillForVoc[0]
    for i = 1, #skills do
        if isInArray(vocChoices, i) then
            local rule = getAttributeRule(self, i)
            if rule then
                local currentVal = skills[i].get(self)
                local bought = getUpgradeCount(self, i)
                if bought >= rule.maxUpgrades then
                    window:addChoice(i, string.format("%s: [%d] [MAX %d/%d]", skills[i].name, currentVal, bought, rule.maxUpgrades))
                else
                    local cost = getUpgradeCost(rule, bought)
                    window:addChoice(i, string.format("%s: [%d] (+%d) [%d/%d] [cost: %d]", skills[i].name, currentVal, rule.gain, bought, rule.maxUpgrades, cost))
                end
            end
        end
    end

    window:setDefaultEnterButton(1)
    window:setDefaultEscapeButton(2)
    window:sendToPlayer(self)
    return true
end

function Player:skillWindowChoice(windowId, buttonId, choiceId)
    if windowId == modalId then
        if buttonId == 1 then
            local skill = skills[choiceId]
            local vocChoices = skillForVoc[self:getBaseVocId()] or skillForVoc[0]
            local rule = getAttributeRule(self, choiceId)
            if not skill or not rule or not isInArray(vocChoices, choiceId) then
                return showResultModal(self, "Error", "No valid skill selected.")
            end

            local bought = getUpgradeCount(self, choiceId)
            if bought >= rule.maxUpgrades then
                return showResultModal(self, "Limit reached", string.format("%s has already reached the maximum mastery limit (%d/%d).", skill.name, bought, rule.maxUpgrades))
            end

            local pts = self:getStorageValue(skillStorage)
            if pts < 0 then
                self:setStorageValue(skillStorage, 0)
                pts = 0
            end

            local cost = getUpgradeCost(rule, bought)
            if pts < cost then
                return showResultModal(self, "Error", string.format("Not enough points. Required: %d, available: %d.", cost, pts))
            end

            if not skill.apply(self, rule.gain) then
                return showResultModal(self, "Error", "Unable to upgrade this attribute right now.")
            end

            self:setStorageValue(skillStorage, pts - cost)
            self:setStorageValue(upgradeStorages[choiceId], bought + 1)
            return showResultModal(
                self,
                "Point assigned.",
                string.format("%s +%d (%d/%d) | Cost: %d pts", skill.name, rule.gain, bought + 1, rule.maxUpgrades, cost)
            )
        end
        return false
    end

    if windowId ~= TextModalId then
        return false
    end

    self:sendSkillPointsWindow()
    return false
end

function Player:addSkillPoints(count)
    count = math.max(1, count or 1)

    local pts = self:getStorageValue(skillStorage)
    if pts < 0 then
        self:setStorageValue(skillStorage, 0)
        pts = 0
    end

    return self:setStorageValue(skillStorage, pts + count)
end

function Player:skillPointsAdvance(oldLevel, newLevel)
    if not newLevel then
        newLevel = oldLevel
        oldLevel = math.max(1, (newLevel or 1) - 1)
    end
    if not newLevel or oldLevel >= maxSkillPointsLevel then
        return true
    end

    local prevAwarded = self:getStorageValue(skillPointsAdvanceStorage)
    if prevAwarded < 0 then
        prevAwarded = 0
    end

    local startLevel = math.max(oldLevel, prevAwarded)
    local targetLevel = math.min(newLevel, maxSkillPointsLevel)
    local levelsGained = targetLevel - startLevel

    if levelsGained > 0 then
        self:addSkillPoints(levelsGained * skillPointsPerLevel)
        self:setStorageValue(skillPointsAdvanceStorage, targetLevel)
        if targetLevel >= maxSkillPointsLevel then
            self:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, "New skill points available (level " .. maxSkillPointsLevel .. " mastery limit reached). Type " .. skillPointsTalkaction .. " to open character mastery window.")
        else
            self:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, "New skill points available. Type " .. skillPointsTalkaction .. " to open character mastery window.")
        end
    end
    return true
end
