-- Character Mastery (!points)
-- Balanced for base vocations, promotions and Super Promotions (Level 400+)
-- Codificacao: ISO-8859-1

SkillMastery = SkillMastery or {
	opcode = 58,
	clientUsers = {}
}
SkillMastery.opcode = 58
SkillMastery.clientUsers = SkillMastery.clientUsers or {}

local skillStorage = 62490
local skillPointsAdvanceStorage = 62491 -- highest level that awarded points (anti-exploit on death)
local modalId = 4869
local TextModalId = 4870 -- so player may return to skill window
local skillPointsPerLevel = 3 -- points per level
local maxSkillPointsLevel = 400 -- players only earn mastery points up to level 400
local skillPointsTalkaction = "!points"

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

local attributeRulesByVoc = {
	[0] = {
		[1] = {gain = 15, baseCost = 10, costStep = 1, maxUpgrades = 20},
		[2] = {gain = 15, baseCost = 10, costStep = 1, maxUpgrades = 20},
		[3] = {gain = 20, baseCost = 6, costStep = 1, maxUpgrades = 20},
		[10] = {gain = 1, baseCost = 15, costStep = 3, maxUpgrades = 10},
		[11] = {gain = 1, baseCost = 5, costStep = 0, maxUpgrades = 30}
	},
	[1] = {
		[1] = {gain = 25, baseCost = 10, costStep = 1, maxUpgrades = 25},
		[2] = {gain = 60, baseCost = 10, costStep = 1, maxUpgrades = 25},
		[3] = {gain = 30, baseCost = 6, costStep = 1, maxUpgrades = 20},
		[4] = {gain = 1, baseCost = 20, costStep = 4, maxUpgrades = 15},
		[10] = {gain = 1, baseCost = 15, costStep = 3, maxUpgrades = 10},
		[11] = {gain = 1, baseCost = 5, costStep = 0, maxUpgrades = 30}
	},
	[2] = {
		[1] = {gain = 25, baseCost = 10, costStep = 1, maxUpgrades = 25},
		[2] = {gain = 60, baseCost = 10, costStep = 1, maxUpgrades = 25},
		[3] = {gain = 30, baseCost = 6, costStep = 1, maxUpgrades = 20},
		[4] = {gain = 1, baseCost = 20, costStep = 4, maxUpgrades = 15},
		[10] = {gain = 1, baseCost = 15, costStep = 3, maxUpgrades = 10},
		[11] = {gain = 1, baseCost = 5, costStep = 0, maxUpgrades = 30}
	},
	[3] = {
		[1] = {gain = 35, baseCost = 10, costStep = 1, maxUpgrades = 25},
		[2] = {gain = 40, baseCost = 10, costStep = 1, maxUpgrades = 25},
		[3] = {gain = 40, baseCost = 6, costStep = 1, maxUpgrades = 20},
		[4] = {gain = 1, baseCost = 25, costStep = 5, maxUpgrades = 10},
		[9] = {gain = 1, baseCost = 20, costStep = 4, maxUpgrades = 15},
		[10] = {gain = 1, baseCost = 15, costStep = 3, maxUpgrades = 15},
		[11] = {gain = 1, baseCost = 5, costStep = 0, maxUpgrades = 30}
	},
	[4] = {
		[1] = {gain = 50, baseCost = 10, costStep = 1, maxUpgrades = 25},
		[2] = {gain = 25, baseCost = 10, costStep = 1, maxUpgrades = 25},
		[3] = {gain = 50, baseCost = 6, costStep = 1, maxUpgrades = 20},
		[4] = {gain = 1, baseCost = 30, costStep = 6, maxUpgrades = 8},
		[5] = {gain = 1, baseCost = 20, costStep = 4, maxUpgrades = 15},
		[6] = {gain = 1, baseCost = 20, costStep = 4, maxUpgrades = 15},
		[7] = {gain = 1, baseCost = 20, costStep = 4, maxUpgrades = 15},
		[8] = {gain = 1, baseCost = 20, costStep = 4, maxUpgrades = 15},
		[10] = {gain = 1, baseCost = 15, costStep = 3, maxUpgrades = 15},
		[11] = {gain = 1, baseCost = 5, costStep = 0, maxUpgrades = 30}
	},
	[20] = {
		[1] = {gain = 40, baseCost = 10, costStep = 1, maxUpgrades = 25},
		[2] = {gain = 40, baseCost = 10, costStep = 1, maxUpgrades = 25},
		[3] = {gain = 45, baseCost = 6, costStep = 1, maxUpgrades = 20},
		[4] = {gain = 1, baseCost = 22, costStep = 4, maxUpgrades = 12},
		[5] = {gain = 1, baseCost = 18, costStep = 4, maxUpgrades = 15},
		[10] = {gain = 1, baseCost = 15, costStep = 3, maxUpgrades = 15},
		[11] = {gain = 1, baseCost = 5, costStep = 0, maxUpgrades = 30}
	}
}

local skillForVoc = {
	[0] = {1, 2, 3, 10, 11},
	[1] = {1, 2, 3, 4, 10, 11},
	[2] = {1, 2, 3, 4, 10, 11},
	[3] = {1, 2, 3, 4, 9, 10, 11},
	[4] = {1, 2, 3, 4, 5, 6, 7, 8, 10, 11},
	[20] = {1, 2, 3, 4, 5, 10, 11}
}

local skills = {
	[1] = {
		name = "Vida Máxima", unit = "HP",
		get = function(player) return player:getMaxHealth() end,
		apply = function(player, gain)
			player:setMaxHealth(player:getMaxHealth() + gain)
			return true
		end
	},
	[2] = {
		name = "Mana Máxima", unit = "Mana",
		get = function(player) return player:getMaxMana() end,
		apply = function(player, gain)
			player:setMaxMana(player:getMaxMana() + gain)
			return true
		end
	},
	[3] = {
		name = "Capacidade", unit = "Cap",
		get = function(player) return math.floor(player:getCapacity() / 100) end,
		apply = function(player, gain)
			player:setCapacity(player:getCapacity() + (gain * 100))
			return true
		end
	},
	[4] = {
		name = "Magic Level", unit = "ML",
		get = function(player) return player:getBaseMagicLevel() end,
		apply = function(player, gain)
			return player:addSkillLevels(SKILL_MAGLEVEL, gain)
		end
	},
	[5] = {
		name = "Fist Fighting", unit = "Skill",
		get = function(player) return player:getSkillLevel(SKILL_FIST) end,
		apply = function(player, gain)
			return player:addSkillLevels(SKILL_FIST, gain)
		end
	},
	[6] = {
		name = "Club Fighting", unit = "Skill",
		get = function(player) return player:getSkillLevel(SKILL_CLUB) end,
		apply = function(player, gain)
			return player:addSkillLevels(SKILL_CLUB, gain)
		end
	},
	[7] = {
		name = "Sword Fighting", unit = "Skill",
		get = function(player) return player:getSkillLevel(SKILL_SWORD) end,
		apply = function(player, gain)
			return player:addSkillLevels(SKILL_SWORD, gain)
		end
	},
	[8] = {
		name = "Axe Fighting", unit = "Skill",
		get = function(player) return player:getSkillLevel(SKILL_AXE) end,
		apply = function(player, gain)
			return player:addSkillLevels(SKILL_AXE, gain)
		end
	},
	[9] = {
		name = "Distance Fighting", unit = "Skill",
		get = function(player) return player:getSkillLevel(SKILL_DISTANCE) end,
		apply = function(player, gain)
			return player:addSkillLevels(SKILL_DISTANCE, gain)
		end
	},
	[10] = {
		name = "Shielding", unit = "Skill",
		get = function(player) return player:getSkillLevel(SKILL_SHIELD) end,
		apply = function(player, gain)
			return player:addSkillLevels(SKILL_SHIELD, gain)
		end
	},
	[11] = {
		name = "Fishing", unit = "Skill",
		get = function(player) return player:getSkillLevel(SKILL_FISHING) end,
		apply = function(player, gain)
			return player:addSkillLevels(SKILL_FISHING, gain)
		end
	}
}

local function getDirectLuaGainMultiplier(player)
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

	return math.max(1, legacyMultiplier)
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
	return math.max(0, player:getStorageValue(storage))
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

local SUPER_BASE_MAP = {
	[11] = 1, [12] = 1, [19] = 1,
	[13] = 2, [14] = 2,
	[15] = 3, [16] = 3,
	[17] = 4, [18] = 4,
	[20] = 20, [21] = 20, [22] = 20, [23] = 20
}

function Player:getBaseVocId()
	local voc = self:getVocation()
	if not voc then
		return 0
	end
	local vid = voc:getId()
	if SUPER_BASE_MAP[vid] then
		return SUPER_BASE_MAP[vid]
	end
	local base = voc:getBase()
	if base then
		local bid = base:getId()
		return SUPER_BASE_MAP[bid] or bid
	end
	return vid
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
		local mult = getDirectLuaGainMultiplier(self)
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
		local mult = getDirectLuaGainMultiplier(self)
		for i = 1, count do
			local beforeMl = self:getBaseMagicLevel()
			local req = voc:getRequiredManaSpent(beforeMl + 1)
			if req <= 0 then
				return false
			end
			local xp = math.max(1, math.ceil(req / mult))
			self:addManaSpent(xp)
			if self:getBaseMagicLevel() == beforeMl then
				local rem = math.max(0, req - self:getManaSpent())
				self:addManaSpent(math.max(1024, math.ceil(rem / mult)) + 1024)
			end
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

function SkillMastery.applyUpgrade(player, attrId)
	local skill = skills[attrId]
	local vocChoices = skillForVoc[player:getBaseVocId()] or skillForVoc[0]
	local rule = getAttributeRule(player, attrId)
	if not skill or not rule or not isInArray(vocChoices, attrId) then
		return false, "Atributo inválido para sua vocação."
	end

	local bought = getUpgradeCount(player, attrId)
	if bought >= rule.maxUpgrades then
		return false, string.format("%s já atingiu o limite máximo (%d/%d).", skill.name, bought, rule.maxUpgrades)
	end

	local pts = math.max(0, player:getStorageValue(skillStorage))
	if player:getStorageValue(skillStorage) < 0 then
		player:setStorageValue(skillStorage, 0)
	end

	local cost = getUpgradeCost(rule, bought)
	if pts < cost then
		return false, string.format("Pontos insuficientes. Necessário: %d, disponível: %d.", cost, pts)
	end

	if not skill.apply(player, rule.gain) then
		return false, "Não foi possível evoluir este atributo agora."
	end

	player:setStorageValue(skillStorage, pts - cost)
	player:setStorageValue(upgradeStorages[attrId], bought + 1)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	return true, string.format("%s +%d (%d/%d) aplicado! Custo: %d pts.", skill.name, rule.gain, bought + 1, rule.maxUpgrades, cost)
end

function SkillMastery.buildClientPayload(player, feedbackMsg, okFlag)
	local pts = player:getStorageValue(skillStorage)
	if pts < 0 then
		player:setStorageValue(skillStorage, 0)
		pts = 0
	end

	local vocChoices = skillForVoc[player:getBaseVocId()] or skillForVoc[0]
	local attrs = {}
	local totalSpent = 0
	local totalUpgrades = 0

	for i = 1, #skills do
		if isInArray(vocChoices, i) then
			local rule = getAttributeRule(player, i)
			if rule then
				local bought = getUpgradeCount(player, i)
				local cost = (bought >= rule.maxUpgrades) and 0 or getUpgradeCost(rule, bought)
				totalUpgrades = totalUpgrades + bought
				for u = 0, bought - 1 do
					totalSpent = totalSpent + getUpgradeCost(rule, u)
				end
				attrs[#attrs + 1] = {
					id = i,
					name = skills[i].name,
					unit = skills[i].unit,
					currentVal = skills[i].get(player),
					gain = rule.gain,
					bought = bought,
					maxUpgrades = rule.maxUpgrades,
					cost = cost,
					isMax = (bought >= rule.maxUpgrades),
					canAfford = (bought < rule.maxUpgrades) and (pts >= cost),
					totalBonus = bought * rule.gain
				}
			end
		end
	end

	return {
		action = "state",
		ok = okFlag ~= false,
		feedback = feedbackMsg or "",
		points = pts,
		level = player:getLevel(),
		maxLevel = maxSkillPointsLevel,
		pointsPerLevel = skillPointsPerLevel,
		vocationName = player:getVocation():getName(),
		totalUpgrades = totalUpgrades,
		totalSpent = totalSpent,
		attributes = attrs
	}
end

function SkillMastery.sendClientState(player, feedbackMsg, okFlag)
	if not OpcodeJson or not player then
		return false
	end
	return OpcodeJson.send(player, SkillMastery.opcode, SkillMastery.buildClientPayload(player, feedbackMsg, okFlag))
end

function SkillMastery.openUI(player)
	if not player then
		return false
	end
	if SkillMastery.clientUsers[player:getId()] and OpcodeJson then
		local payload = SkillMastery.buildClientPayload(player, "", true)
		payload.action = "open"
		return OpcodeJson.send(player, SkillMastery.opcode, payload)
	end
	return player:sendSkillPointsModal()
end

function SkillMastery.handleExtendedOpcode(player, opcode, buffer)
	if opcode ~= SkillMastery.opcode then
		return false
	end
	SkillMastery.clientUsers[player:getId()] = true
	local req = OpcodeJson and OpcodeJson.decodeFlat(buffer) or {}
	local action = tostring(req.action or "")

	if action == "hello" then
		return true
	end

	if action == "open" or action == "refresh" then
		SkillMastery.sendClientState(player, "", true)
		return true
	end

	if action == "upgrade" then
		local attrId = tonumber(req.attrId) or 0
		local ok, msg = SkillMastery.applyUpgrade(player, attrId)
		SkillMastery.sendClientState(player, msg, ok)
		return true
	end

	return true
end

function SkillMastery.onLogout(player)
	if player then
		SkillMastery.clientUsers[player:getId()] = nil
	end
	return true
end

function Player:sendSkillPointsModal()
	local pts = self:getStorageValue(skillStorage)
	if pts < 0 then
		self:setStorageValue(skillStorage, 0)
		pts = 0
	end

	local header = string.format("Pontos disponíveis: [%d] | Nível máximo para ganhar pontos: %d", pts, maxSkillPointsLevel)
	local window = ModalWindow(modalId, "Character Mastery", header)
	window:addButton(1, "Evoluir")
	window:addButton(2, "Fechar")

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
					window:addChoice(i, string.format("%s: [%d] (+%d) [%d/%d] [custo: %d]", skills[i].name, currentVal, rule.gain, bought, rule.maxUpgrades, cost))
				end
			end
		end
	end

	window:setDefaultEnterButton(1)
	window:setDefaultEscapeButton(2)
	window:sendToPlayer(self)
	return true
end

function Player:sendSkillPointsWindow()
	return SkillMastery.openUI(self)
end

function Player:skillWindowChoice(windowId, buttonId, choiceId)
	if windowId == modalId then
		if buttonId == 1 then
			local ok, msg = SkillMastery.applyUpgrade(self, choiceId)
			return showResultModal(self, ok and "Atributo evoluído" or "Aviso", msg)
		end
		return false
	end

	if windowId ~= TextModalId then
		return false
	end

	self:sendSkillPointsModal()
	return false
end

function Player:addSkillPoints(count)
	count = math.max(1, count or 1)
	local pts = math.max(0, self:getStorageValue(skillStorage))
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

	local prevAwarded = math.max(0, self:getStorageValue(skillPointsAdvanceStorage))
	local startLevel = math.max(oldLevel, prevAwarded)
	local targetLevel = math.min(newLevel, maxSkillPointsLevel)
	local levelsGained = targetLevel - startLevel

	if levelsGained > 0 then
		self:addSkillPoints(levelsGained * skillPointsPerLevel)
		self:setStorageValue(skillPointsAdvanceStorage, targetLevel)
		if targetLevel >= maxSkillPointsLevel then
			self:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, "Novos pontos de maestria disponíveis (limite nível " .. maxSkillPointsLevel .. " atingido). Digite " .. skillPointsTalkaction .. " para distribuir.")
		else
			self:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, "Novos pontos de maestria disponíveis. Digite " .. skillPointsTalkaction .. " para abrir o painel Character Mastery.")
		end
	end
	return true
end
