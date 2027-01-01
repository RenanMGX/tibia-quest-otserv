-- Sistema de Armas de Treinamento Consumíveis (Gold & Loja Premium Coins)
-- Codificação obrigatória: ISO-8859-1

TrainingWeapons = TrainingWeapons or {}

TrainingWeapons.TARGET_NAME = "training monk"
TrainingWeapons.SHIELD_TICK_MS = 1000
TrainingWeapons.SHIELD_BASE_TRIES_PER_SEC = 1.0 / 1.5 -- simétrico ao ritmo 1.5s das armas corpo a corpo

-- Durações baseadas em 1h de uso ativo na versão Básica:
-- Básica (Gold):  3.600 cargas (1h ativa)
-- Durável (Loja): 21.600 cargas (6h ativas, 6x Básica)
-- Épica (Loja):   57.600 cargas (16h ativas, 16x Básica)
TrainingWeapons.ITEMS = {
	-- Tier 1: Básica (Loja In-Game por Gold - 3.600 cargas = 1h ativa, 1.6x velocidade)
	[32124] = {
		skill = SKILL_SWORD,
		skillName = "Sword Fighting",
		tier = 1,
		tierName = "Básica",
		durationText = "1h",
		mult = 1.6,
		multText = "1.6x",
		baseTries = 1,
		maxCharges = 3600,
		combatKind = "melee",
		fallbackWeaponType = WEAPON_SWORD,
		goldPrice = 25000
	},
	[32125] = {
		skill = SKILL_AXE,
		skillName = "Axe Fighting",
		tier = 1,
		tierName = "Básica",
		durationText = "1h",
		mult = 1.6,
		multText = "1.6x",
		baseTries = 1,
		maxCharges = 3600,
		combatKind = "melee",
		fallbackWeaponType = WEAPON_AXE,
		goldPrice = 25000
	},
	[32126] = {
		skill = SKILL_CLUB,
		skillName = "Club Fighting",
		tier = 1,
		tierName = "Básica",
		durationText = "1h",
		mult = 1.6,
		multText = "1.6x",
		baseTries = 1,
		maxCharges = 3600,
		combatKind = "melee",
		fallbackWeaponType = WEAPON_CLUB,
		goldPrice = 25000
	},
	[32127] = {
		skill = SKILL_DISTANCE,
		skillName = "Distance Fighting",
		tier = 1,
		tierName = "Básica",
		durationText = "1h",
		mult = 1.6,
		multText = "1.6x",
		baseTries = 2,
		maxCharges = 3600,
		combatKind = "distance",
		fallbackWeaponType = WEAPON_DISTANCE,
		goldPrice = 25000
	},
	[32129] = {
		skill = SKILL_MAGLEVEL,
		skillName = "Magic Level",
		tier = 1,
		tierName = "Básica",
		durationText = "1h",
		manaPerHit = 45,
		multText = "~1.75x (c/ regen)",
		maxCharges = 3600,
		combatKind = "wand",
		fallbackWeaponType = WEAPON_WAND,
		goldPrice = 25000
	},
	[32128] = {
		skill = SKILL_MAGLEVEL,
		skillName = "Magic Level",
		tier = 1,
		tierName = "Basica",
		durationText = "1h",
		manaPerHit = 45,
		multText = "~1.75x (c/ regen)",
		maxCharges = 3600,
		combatKind = "wand",
		fallbackWeaponType = WEAPON_WAND,
		goldPrice = 25000
	},
	[36064] = {
		skill = SKILL_FIST,
		skillName = "Fist Fighting",
		tier = 1,
		tierName = "Básica",
		durationText = "1h",
		mult = 1.6,
		multText = "1.6x",
		baseTries = 1,
		maxCharges = 3600,
		combatKind = "melee",
		fallbackWeaponType = WEAPON_FIST,
		goldPrice = 25000
	},
	[36072] = {
		skill = SKILL_SHIELD,
		skillName = "Shielding",
		tier = 1,
		tierName = "Básica",
		durationText = "1h",
		mult = 1.6,
		multText = "1.6x",
		baseTries = 1,
		maxCharges = 3600,
		combatKind = "shield",
		fallbackWeaponType = WEAPON_SHIELD,
		goldPrice = 25000
	},
	[36075] = {
		skill = SKILL_FISHING,
		skillName = "Fishing",
		tier = 1,
		tierName = "Básica",
		durationText = "1h",
		mult = 1.6,
		multText = "1.6x",
		baseTries = 1,
		maxCharges = 3600,
		combatKind = "fishing",
		fallbackWeaponType = nil,
		goldPrice = 25000
	},

	-- Tier 2: Durável (Exclusiva Loja do Site - 21.600 cargas = 6h ativas, 2.2x velocidade)
	[32384] = {
		skill = SKILL_SWORD,
		skillName = "Sword Fighting",
		tier = 2,
		tierName = "Durável",
		durationText = "6h",
		mult = 2.2,
		multText = "2.2x",
		baseTries = 1,
		maxCharges = 21600,
		combatKind = "melee",
		fallbackWeaponType = WEAPON_SWORD
	},
	[32385] = {
		skill = SKILL_AXE,
		skillName = "Axe Fighting",
		tier = 2,
		tierName = "Durável",
		durationText = "6h",
		mult = 2.2,
		multText = "2.2x",
		baseTries = 1,
		maxCharges = 21600,
		combatKind = "melee",
		fallbackWeaponType = WEAPON_AXE
	},
	[32386] = {
		skill = SKILL_CLUB,
		skillName = "Club Fighting",
		tier = 2,
		tierName = "Durável",
		durationText = "6h",
		mult = 2.2,
		multText = "2.2x",
		baseTries = 1,
		maxCharges = 21600,
		combatKind = "melee",
		fallbackWeaponType = WEAPON_CLUB
	},
	[32387] = {
		skill = SKILL_DISTANCE,
		skillName = "Distance Fighting",
		tier = 2,
		tierName = "Durável",
		durationText = "6h",
		mult = 2.2,
		multText = "2.2x",
		baseTries = 2,
		maxCharges = 21600,
		combatKind = "distance",
		fallbackWeaponType = WEAPON_DISTANCE
	},
	[32388] = {
		skill = SKILL_MAGLEVEL,
		skillName = "Magic Level",
		tier = 2,
		tierName = "Durável",
		durationText = "6h",
		manaPerHit = 85,
		multText = "~2.4x (c/ regen)",
		maxCharges = 21600,
		combatKind = "wand",
		fallbackWeaponType = WEAPON_WAND
	},
	[36065] = {
		skill = SKILL_FIST,
		skillName = "Fist Fighting",
		tier = 2,
		tierName = "Durável",
		durationText = "6h",
		mult = 2.2,
		multText = "2.2x",
		baseTries = 1,
		maxCharges = 21600,
		combatKind = "melee",
		fallbackWeaponType = WEAPON_FIST
	},
	[36073] = {
		skill = SKILL_SHIELD,
		skillName = "Shielding",
		tier = 2,
		tierName = "Durável",
		durationText = "6h",
		mult = 2.2,
		multText = "2.2x",
		baseTries = 1,
		maxCharges = 21600,
		combatKind = "shield",
		fallbackWeaponType = WEAPON_SHIELD
	},
	[36076] = {
		skill = SKILL_FISHING,
		skillName = "Fishing",
		tier = 2,
		tierName = "Durável",
		durationText = "6h",
		mult = 2.2,
		multText = "2.2x",
		baseTries = 1,
		maxCharges = 21600,
		combatKind = "fishing",
		fallbackWeaponType = nil
	},

	-- Tier 3: Épica (Exclusiva Loja do Site - 57.600 cargas = 16h ativas, 2.8x velocidade)
	[36066] = {
		skill = SKILL_SWORD,
		skillName = "Sword Fighting",
		tier = 3,
		tierName = "Épica",
		durationText = "16h",
		mult = 2.8,
		multText = "2.8x",
		baseTries = 1,
		maxCharges = 57600,
		combatKind = "melee",
		fallbackWeaponType = WEAPON_SWORD
	},
	[36067] = {
		skill = SKILL_AXE,
		skillName = "Axe Fighting",
		tier = 3,
		tierName = "Épica",
		durationText = "16h",
		mult = 2.8,
		multText = "2.8x",
		baseTries = 1,
		maxCharges = 57600,
		combatKind = "melee",
		fallbackWeaponType = WEAPON_AXE
	},
	[36068] = {
		skill = SKILL_CLUB,
		skillName = "Club Fighting",
		tier = 3,
		tierName = "Épica",
		durationText = "16h",
		mult = 2.8,
		multText = "2.8x",
		baseTries = 1,
		maxCharges = 57600,
		combatKind = "melee",
		fallbackWeaponType = WEAPON_CLUB
	},
	[36069] = {
		skill = SKILL_DISTANCE,
		skillName = "Distance Fighting",
		tier = 3,
		tierName = "Épica",
		durationText = "16h",
		mult = 2.8,
		multText = "2.8x",
		baseTries = 2,
		maxCharges = 57600,
		combatKind = "distance",
		fallbackWeaponType = WEAPON_DISTANCE
	},
	[36070] = {
		skill = SKILL_MAGLEVEL,
		skillName = "Magic Level",
		tier = 3,
		tierName = "Épica",
		durationText = "16h",
		manaPerHit = 130,
		multText = "~3.1x (c/ regen)",
		maxCharges = 57600,
		combatKind = "wand",
		fallbackWeaponType = WEAPON_WAND
	},
	[36071] = {
		skill = SKILL_FIST,
		skillName = "Fist Fighting",
		tier = 3,
		tierName = "Épica",
		durationText = "16h",
		mult = 2.8,
		multText = "2.8x",
		baseTries = 1,
		maxCharges = 57600,
		combatKind = "melee",
		fallbackWeaponType = WEAPON_FIST
	},
	[36074] = {
		skill = SKILL_SHIELD,
		skillName = "Shielding",
		tier = 3,
		tierName = "Épica",
		durationText = "16h",
		mult = 2.8,
		multText = "2.8x",
		baseTries = 1,
		maxCharges = 57600,
		combatKind = "shield",
		fallbackWeaponType = WEAPON_SHIELD
	},
	[36077] = {
		skill = SKILL_FISHING,
		skillName = "Fishing",
		tier = 3,
		tierName = "Épica",
		durationText = "16h",
		mult = 2.8,
		multText = "2.8x",
		baseTries = 1,
		maxCharges = 57600,
		combatKind = "fishing",
		fallbackWeaponType = nil
	}
}

TrainingWeapons.accumulators = TrainingWeapons.accumulators or {}
TrainingWeapons.chargeAccumulators = TrainingWeapons.chargeAccumulators or {}
TrainingWeapons.inLuaGrant = TrainingWeapons.inLuaGrant or {}
TrainingWeapons.shieldEvents = TrainingWeapons.shieldEvents or {}
TrainingWeapons.equipRestrictions = TrainingWeapons.equipRestrictions or nil

local function parseXmlAttr(attrStr, key)
	return attrStr:match(key .. '%s*=%s*"([^"]+)"') or attrStr:match(key .. "%s*=%s*'([^']+)'")
end

local function loadEquipRestrictions()
	if TrainingWeapons.equipRestrictions then
		return TrainingWeapons.equipRestrictions
	end

	local rules = {}

	local function ensureRule(itemId)
		local r = rules[itemId]
		if not r then
			r = { level = 0, magLevel = 0, premium = false, vocations = nil }
			rules[itemId] = r
		end
		return r
	end

	local function addVocationName(vocSet, vocName)
		if not vocName or vocName == "" or not Vocation then
			return
		end
		local voc = Vocation(vocName)
		if voc and voc:getId() >= 0 then
			vocSet[voc:getId()] = true
			local promo = voc:getPromotion()
			if promo and promo:getId() > 0 then
				vocSet[promo:getId()] = true
			end
		end
	end

	local function applyRuleAttrs(r, attrs, body)
		local lvl = tonumber(parseXmlAttr(attrs, "level") or "")
		if lvl and lvl > r.level then r.level = lvl end
		local ml = tonumber(parseXmlAttr(attrs, "maglv") or parseXmlAttr(attrs, "maglevel") or "")
		if ml and ml > r.magLevel then r.magLevel = ml end
		local prem = parseXmlAttr(attrs, "prem")
		if prem == "1" or prem == "true" then r.premium = true end
		if body and body ~= "" then
			for vAttrs in body:gmatch("<vocation%s+([^>]-)/?>") do
				local vName = parseXmlAttr(vAttrs, "name")
				if vName then
					r.vocations = r.vocations or {}
					addVocationName(r.vocations, vName)
				end
			end
		end
	end

	local function iterXmlTags(content, tagSet, callback)
		local clean = content:gsub("<!%-%-.-%-%->", "")
		local pos = 1
		while true do
			local s, e, tag, attrs = clean:find("<([%a_][%w_]*)%s+([^>]*)>", pos)
			if not s then
				break
			end
			if tagSet[tag] then
				local selfClosing = attrs:match("/%s*$") ~= nil
				local cleanAttrs = selfClosing and attrs:gsub("/%s*$", "") or attrs
				local body = ""
				pos = e + 1
				if not selfClosing then
					local closeS, closeE = clean:find("</" .. tag .. ">", pos, true)
					if closeS then
						body = clean:sub(pos, closeS - 1)
						pos = closeE + 1
					end
				end
				callback(tag, cleanAttrs, body)
			else
				pos = e + 1
			end
		end
	end

	local function parseWeaponsXml(path)
		local f = io.open(path, "r")
		if not f then
			return
		end
		local content = f:read("*a")
		f:close()

		iterXmlTags(content, { melee = true, distance = true, wand = true }, function(_, attrs, body)
			local id = tonumber(parseXmlAttr(attrs, "id") or "")
			if id then
				applyRuleAttrs(ensureRule(id), attrs, body)
			end
		end)
	end

	local function parseMovementsXml(path)
		local f = io.open(path, "r")
		if not f then
			return
		end
		local content = f:read("*a")
		f:close()

		iterXmlTags(content, { movevent = true }, function(_, attrs, body)
			if parseXmlAttr(attrs, "event") ~= "Equip" then
				return
			end
			local idList = {}
			local itemIdAttr = parseXmlAttr(attrs, "itemid")
			if itemIdAttr then
				for numStr in itemIdAttr:gmatch("%d+") do
					idList[#idList + 1] = tonumber(numStr)
				end
			else
				local fromId = tonumber(parseXmlAttr(attrs, "fromid") or "")
				local toId = tonumber(parseXmlAttr(attrs, "toid") or "")
				if fromId and toId then
					for x = fromId, toId do
						idList[#idList + 1] = x
					end
				end
			end
			for _, curId in ipairs(idList) do
				applyRuleAttrs(ensureRule(curId), attrs, body)
			end
		end)
	end

	parseWeaponsXml("data/weapons/weapons.xml")
	parseMovementsXml("data/movements/movements.xml")
	TrainingWeapons.equipRestrictions = rules
	return rules
end

function TrainingWeapons.getConfig(itemId)
	return TrainingWeapons.ITEMS[itemId]
end

function TrainingWeapons.isTrainingWeapon(item)
	if not item then
		return false
	end
	return TrainingWeapons.ITEMS[item:getId()] ~= nil
end

function TrainingWeapons.getEquippedWeapon(player)
	if not player then
		return nil, nil, nil
	end
	local left = player:getSlotItem(CONST_SLOT_LEFT)
	if left then
		local cfg = TrainingWeapons.ITEMS[left:getId()]
		if cfg and cfg.combatKind ~= "shield" then
			return left, cfg, CONST_SLOT_LEFT
		end
	end
	local right = player:getSlotItem(CONST_SLOT_RIGHT)
	if right then
		local cfg = TrainingWeapons.ITEMS[right:getId()]
		if cfg and cfg.combatKind ~= "shield" then
			return right, cfg, CONST_SLOT_RIGHT
		end
	end
	return nil, nil, nil
end

function TrainingWeapons.getEquippedShield(player)
	if not player then
		return nil, nil, nil
	end
	local right = player:getSlotItem(CONST_SLOT_RIGHT)
	if right then
		local cfg = TrainingWeapons.ITEMS[right:getId()]
		if cfg and cfg.combatKind == "shield" then
			return right, cfg, CONST_SLOT_RIGHT
		end
	end
	local left = player:getSlotItem(CONST_SLOT_LEFT)
	if left then
		local cfg = TrainingWeapons.ITEMS[left:getId()]
		if cfg and cfg.combatKind == "shield" then
			return left, cfg, CONST_SLOT_LEFT
		end
	end
	return nil, nil, nil
end

function TrainingWeapons.getEquipped(player)
	local item, cfg, slot = TrainingWeapons.getEquippedWeapon(player)
	if item then
		return item, cfg, slot
	end
	return TrainingWeapons.getEquippedShield(player)
end

function TrainingWeapons.hasAnyEquipped(player)
	local w = TrainingWeapons.getEquippedWeapon(player)
	if w then
		return true
	end
	local s = TrainingWeapons.getEquippedShield(player)
	return s ~= nil
end

function TrainingWeapons.isTrainingMonk(creature)
	if not creature or not creature:isMonster() then
		return false
	end
	return creature:getName():lower() == TrainingWeapons.TARGET_NAME
end

function TrainingWeapons.warnOnlyMonk(player)
	if not player then
		return
	end
	player:sendCancelMessage("Itens de treinamento só funcionam em Training Monks.")
end

function TrainingWeapons.shouldAllowCombat(player, target)
	if not player or not player:isPlayer() then
		return true
	end
	if not TrainingWeapons.hasAnyEquipped(player) then
		return true
	end
	if TrainingWeapons.isTrainingMonk(target) then
		TrainingWeapons.onTargetMonk(player, target)
		return true
	end
	TrainingWeapons.warnOnlyMonk(player)
	return false
end

function TrainingWeapons.shouldFilterSkillGain(player, skill)
	if not player then
		return false
	end
	local pid = player:getId()
	if TrainingWeapons.inLuaGrant[pid] then
		return false
	end

	local _, wCfg = TrainingWeapons.getEquippedWeapon(player)
	local _, sCfg = TrainingWeapons.getEquippedShield(player)
	if not wCfg and not sCfg then
		return false
	end

	local target = player:getTarget()
	if not TrainingWeapons.isTrainingMonk(target) then
		return true
	end

	-- Se usa Training Shield, garante ticker ativo e bloqueia ganho nativo C++ (sem duplicar)
	if sCfg then
		TrainingWeapons.ensureShieldTicker(player)
		if skill == SKILL_SHIELD then
			return true
		end
	end

	-- Se usa arma/vara de treinamento, bloqueia tries nativos de ataque (ganho exato controlado em Lua)
	if wCfg and (skill == SKILL_SWORD or skill == SKILL_AXE or skill == SKILL_CLUB
		or skill == SKILL_DISTANCE or skill == SKILL_FIST or skill == SKILL_FISHING) then
		return true
	end

	return false
end

function TrainingWeapons.grantSkill(player, cfg, overrideTries)
	local pid = player:getId()
	if cfg.skill == SKILL_MAGLEVEL then
		TrainingWeapons.inLuaGrant[pid] = true
		local ok, err = pcall(function()
			player:addManaSpent(cfg.manaPerHit)
		end)
		TrainingWeapons.inLuaGrant[pid] = nil
		if not ok then
			print("[TrainingWeapons] Erro ao conceder manaSpent: " .. tostring(err))
		end
		return
	end

	local accMap = TrainingWeapons.accumulators[pid]
	if not accMap then
		accMap = {}
		TrainingWeapons.accumulators[pid] = accMap
	end

	local rawAmount = overrideTries or (cfg.baseTries * cfg.mult)
	local total = (accMap[cfg.skill] or 0) + rawAmount
	local whole = math.floor(total + 1e-9)
	accMap[cfg.skill] = total - whole

	if whole > 0 then
		TrainingWeapons.inLuaGrant[pid] = true
		local ok, err = pcall(function()
			player:addSkillTries(cfg.skill, whole)
		end)
		TrainingWeapons.inLuaGrant[pid] = nil
		if not ok then
			print("[TrainingWeapons] Erro ao conceder skillTries: " .. tostring(err))
		end
	end
end

local function collectInventoryItemsRecursive(container, outItems, visited, depth)
	if not container or not container:isContainer() or depth > 16 then
		return
	end
	local uid = container:getUniqueId()
	if visited[uid] then
		return
	end
	visited[uid] = true

	local size = container:getSize()
	for i = 0, size - 1 do
		local item = container:getItem(i)
		if item then
			outItems[#outItems + 1] = item
			if item:isContainer() then
				collectInventoryItemsRecursive(item, outItems, visited, depth + 1)
			end
		end
	end
end

local function meetsEquipRequirements(player, item, targetSlot, otherItem, rules)
	if not player or not item then
		return false
	end

	local itemId = item:getId()
	local it = ItemType(itemId)
	if not it or it:getId() == 0 or not it:isPickupable() then
		return false
	end

	local slotPos = it:getSlotPosition()
	local isTwoHand = bit.band(slotPos, SLOTP_TWO_HAND) ~= 0
	if isTwoHand and otherItem ~= nil then
		return false
	end

	if otherItem then
		local otherSlotPos = ItemType(otherItem:getId()):getSlotPosition()
		if bit.band(otherSlotPos, SLOTP_TWO_HAND) ~= 0 then
			return false
		end
	end

	if not it:usesSlot(targetSlot) then
		return false
	end

	local classicSlots = configManager and configKeys and configKeys.CLASSIC_EQUIPMENT_SLOTS
		and configManager.getBoolean(configKeys.CLASSIC_EQUIPMENT_SLOTS) or false
	local wType = it:getWeaponType()
	if not classicSlots then
		if targetSlot == CONST_SLOT_RIGHT and wType ~= WEAPON_SHIELD then
			return false
		end
		if targetSlot == CONST_SLOT_LEFT and (wType == WEAPON_NONE or wType == WEAPON_SHIELD) then
			return false
		end
	elseif otherItem then
		local otherWType = ItemType(otherItem:getId()):getWeaponType()
		if wType == WEAPON_SHIELD and otherWType == WEAPON_SHIELD then
			return false
		end
		local isWeapon = (wType ~= WEAPON_NONE and wType ~= WEAPON_SHIELD and wType ~= WEAPON_AMMO)
		local otherIsWeapon = (otherWType ~= WEAPON_NONE and otherWType ~= WEAPON_SHIELD and otherWType ~= WEAPON_AMMO)
		if isWeapon and otherIsWeapon then
			return false
		end
	end

	local reqLevel = it:getRequiredLevel() or 0
	local rule = rules and rules[itemId] or nil
	if rule then
		if rule.level and rule.level > reqLevel then
			reqLevel = rule.level
		end
		if rule.magLevel and rule.magLevel > player:getMagicLevel() then
			return false
		end
		if rule.premium and not player:isPremium() then
			return false
		end
		if rule.vocations then
			local vocId = player:getVocation():getId()
			if vocId ~= 24 and not rule.vocations[vocId] then
				return false
			end
		end
	end

	if player:getLevel() < reqLevel then
		return false
	end

	return true
end

local function tryEquipCandidate(player, candItem, targetSlot)
	if not player or not candItem or (not candItem:getParent()) then
		return false
	end
	if player:getSlotItem(targetSlot) ~= nil then
		return false
	end
	local ok, moved = pcall(function()
		return candItem:moveToSlot(player, targetSlot)
	end)
	if not ok or not moved then
		return false
	end
	return player:getSlotItem(targetSlot) ~= nil
end

function TrainingWeapons.autoEquipReplacement(player, brokenId, cfg, brokenName, targetSlot)
	if not player or not targetSlot then
		return false
	end

	local backpack = player:getSlotItem(CONST_SLOT_BACKPACK)
	if not backpack or not backpack:isContainer() then
		player:sendTextMessage(MESSAGE_STATUS_SMALL,
			string.format("Nenhum item compatível encontrado na mochila; o slot de %s ficou vazio.", brokenName))
		return false
	end

	local allItems = {}
	collectInventoryItemsRecursive(backpack, allItems, {}, 1)

	local otherSlot = (targetSlot == CONST_SLOT_LEFT) and CONST_SLOT_RIGHT or CONST_SLOT_LEFT
	local otherItem = player:getSlotItem(otherSlot)
	local rules = loadEquipRestrictions()

	-- Prioridade 1a: Outro item de treinamento exatamente igual (mesmo ID)
	for i = 1, #allItems do
		local cand = allItems[i]
		if not (not cand:getParent()) and cand:getId() == brokenId then
			if meetsEquipRequirements(player, cand, targetSlot, otherItem, rules) then
				if tryEquipCandidate(player, cand, targetSlot) then
					local equippedCfg = TrainingWeapons.ITEMS[cand:getId()]
					if equippedCfg and equippedCfg.combatKind == "shield" then
						TrainingWeapons.ensureShieldTicker(player)
					end
					player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
						string.format("Auto-equip: outro(a) %s foi equipado(a) automaticamente.", cand:getName()))
					return true
				end
			end
		end
	end

	-- Prioridade 1b: Outro item de treinamento do mesmo skill (tier diferente)
	local sameSkillTrain = {}
	for i = 1, #allItems do
		local cand = allItems[i]
		local cCfg = not (not cand:getParent()) and TrainingWeapons.ITEMS[cand:getId()] or nil
		if cCfg and cCfg.skill == cfg.skill and cand:getId() ~= brokenId then
			if meetsEquipRequirements(player, cand, targetSlot, otherItem, rules) then
				sameSkillTrain[#sameSkillTrain + 1] = { item = cand, tier = cCfg.tier or 1 }
			end
		end
	end
	if #sameSkillTrain > 0 then
		table.sort(sameSkillTrain, function(a, b) return a.tier > b.tier end)
		for i = 1, #sameSkillTrain do
			local cand = sameSkillTrain[i].item
			if tryEquipCandidate(player, cand, targetSlot) then
				local equippedCfg = TrainingWeapons.ITEMS[cand:getId()]
				if equippedCfg and equippedCfg.combatKind == "shield" then
					TrainingWeapons.ensureShieldTicker(player)
				end
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
					string.format("Auto-equip: %s foi equipado(a) automaticamente para continuar o treino.", cand:getName()))
				return true
			end
		end
	end

	-- Prioridade 2: Fallback para equipamento comum compatível do mesmo tipo/slot
	if cfg.fallbackWeaponType then
		local candidates = {}
		for i = 1, #allItems do
			local cand = allItems[i]
			if not (not cand:getParent()) and not TrainingWeapons.ITEMS[cand:getId()] then
				local it = ItemType(cand:getId())
				if it and it:getWeaponType() == cfg.fallbackWeaponType then
					if meetsEquipRequirements(player, cand, targetSlot, otherItem, rules) then
						local score = (cfg.fallbackWeaponType == WEAPON_SHIELD)
							and (it:getDefense() or 0)
							or ((it:getAttack() or 0) * 10 + (it:getDefense() or 0))
						candidates[#candidates + 1] = { item = cand, score = score }
					end
				end
			end
		end

		table.sort(candidates, function(a, b) return a.score > b.score end)
		for i = 1, #candidates do
			local cand = candidates[i].item
			if tryEquipCandidate(player, cand, targetSlot) then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
					string.format("Auto-equip: %s equipado(a) no lugar de %s.", cand:getName(), brokenName))
				return true
			end
		end
	end

	-- Fallback final: slot vazio sem erros e aviso discreto
	player:sendTextMessage(MESSAGE_STATUS_SMALL,
		string.format("Nenhum equipamento compatível encontrado na mochila para substituir %s; o slot permaneceu vazio.", brokenName))
	return false
end

function TrainingWeapons.consumeChargesExact(player, weaponItem, cfg, amount, slotHint)
	if not player or not weaponItem or (not weaponItem:getParent()) then
		return
	end
	local deduct = math.max(0, math.floor(amount or 0))
	if deduct <= 0 then
		return
	end

	local charges = weaponItem:getCharges()
	if charges <= 0 then
		charges = cfg.maxCharges
	end

	local nextCharges = charges - deduct
	local brokenId = weaponItem:getId()
	local name = weaponItem:getName()
	local slot = slotHint
	if not slot then
		if player:getSlotItem(CONST_SLOT_LEFT) == weaponItem then
			slot = CONST_SLOT_LEFT
		elseif player:getSlotItem(CONST_SLOT_RIGHT) == weaponItem then
			slot = CONST_SLOT_RIGHT
		end
	end

	if nextCharges <= 0 then
		local pid = player:getId()
		if TrainingWeapons.chargeAccumulators[pid] and slot then
			TrainingWeapons.chargeAccumulators[pid][slot] = nil
		end
		if cfg.combatKind == "shield" then
			TrainingWeapons.stopShieldTicker(pid)
		end

		weaponItem:remove(1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
			string.format("Seu item de treinamento (%s) se desgastou completamente e desapareceu.", name))
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		if slot then
			TrainingWeapons.autoEquipReplacement(player, brokenId, cfg, name, slot)
		end
	else
		if PerfDiag then
			PerfDiag.inc(cfg.combatKind == "shield" and "twShieldChg" or "twHit")
		end
		weaponItem:transform(brokenId, nextCharges)
		if (charges > 300 and nextCharges <= 300) or (charges > 60 and nextCharges <= 60) then
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE,
				string.format("[%s] Restam apenas %d cargas de treinamento (~%s).",
					name, nextCharges, TrainingWeapons.formatDuration(nextCharges)))
		end
	end
end

function TrainingWeapons.consumeCharge(player, weaponItem, cfg, activeSeconds, slotHint)
	if not player or not weaponItem then
		return
	end
	local pid = player:getId()
	local slot = slotHint
	if not slot then
		if player:getSlotItem(CONST_SLOT_LEFT) == weaponItem then
			slot = CONST_SLOT_LEFT
		elseif player:getSlotItem(CONST_SLOT_RIGHT) == weaponItem then
			slot = CONST_SLOT_RIGHT
		else
			slot = 0
		end
	end

	local sec = activeSeconds
	if not sec or sec <= 0 then
		local voc = player:getVocation()
		local atkSpeed = voc and voc:getAttackSpeed() or 1500
		sec = math.max(0.5, atkSpeed / 1000.0)
	end

	local accTbl = TrainingWeapons.chargeAccumulators[pid]
	if not accTbl then
		accTbl = {}
		TrainingWeapons.chargeAccumulators[pid] = accTbl
	end

	local total = (accTbl[slot] or 0) + sec
	local deduct = math.floor(total + 1e-9)
	accTbl[slot] = total - deduct

	if deduct > 0 then
		TrainingWeapons.consumeChargesExact(player, weaponItem, cfg, deduct, slot)
	end
end

local function isShieldTrainingActive(player)
	if not player then
		return false, nil, nil, nil
	end
	local shieldItem, cfg, slot = TrainingWeapons.getEquippedShield(player)
	if not shieldItem or not cfg then
		return false, nil, nil, nil
	end
	local target = player:getTarget()
	if not TrainingWeapons.isTrainingMonk(target) then
		return false, nil, nil, nil
	end
	local pPos = player:getPosition()
	local tPos = target:getPosition()
	if pPos.z ~= tPos.z or pPos:getDistance(tPos) > 1 then
		return false, nil, nil, nil
	end
	if player:hasCondition(CONDITION_PACIFIED) then
		return false, nil, nil, nil
	end
	if not pPos:isSightClear(tPos, true) then
		return false, nil, nil, nil
	end
	local tile = Tile(pPos)
	if tile and tile:hasFlag(TILESTATE_PROTECTIONZONE) then
		return false, nil, nil, nil
	end
	return true, shieldItem, cfg, slot
end

local function shieldTick(pid, tickCount)
	TrainingWeapons.shieldEvents[pid] = nil
	local _pdT0 = PerfDiag and os.mtime() or 0
	local player = Player(pid)
	if not player then
		return
	end

	local active, shieldItem, cfg, slot = isShieldTrainingActive(player)
	if not active then
		return
	end

	TrainingWeapons.grantSkill(player, cfg, TrainingWeapons.SHIELD_BASE_TRIES_PER_SEC * cfg.mult)
	if tickCount % 2 == 0 then
		player:getPosition():sendMagicEffect(CONST_ME_BLOCKHIT)
	end
	TrainingWeapons.consumeChargesExact(player, shieldItem, cfg, 1, slot)

	-- Revalida se o jogador ainda tem escudo de treino equipado (pode ter acabado e feito auto-equip)
	local refreshed = Player(pid)
	if refreshed and not TrainingWeapons.shieldEvents[pid] and isShieldTrainingActive(refreshed) then
		TrainingWeapons.shieldEvents[pid] = addEvent(shieldTick, TrainingWeapons.SHIELD_TICK_MS, pid, tickCount + 1)
	end
	if PerfDiag then
		PerfDiag.addElapsed("twShieldTick", _pdT0)
	end
end

function TrainingWeapons.stopShieldTicker(pid)
	if not pid then
		return
	end
	local ev = TrainingWeapons.shieldEvents[pid]
	if ev then
		stopEvent(ev)
		TrainingWeapons.shieldEvents[pid] = nil
	end
end

function TrainingWeapons.ensureShieldTicker(player)
	if not player then
		return
	end
	local pid = player:getId()
	if TrainingWeapons.shieldEvents[pid] then
		return
	end
	local active = isShieldTrainingActive(player)
	if not active then
		return
	end
	TrainingWeapons.shieldEvents[pid] = addEvent(shieldTick, TrainingWeapons.SHIELD_TICK_MS, pid, 1)
end

function TrainingWeapons.isInLuaGrant(player)
	if not player then
		return false
	end
	return TrainingWeapons.inLuaGrant[player:getId()] == true
end

local function retryShieldTicker(playerId, attemptsLeft)
	local p = Player(playerId)
	if not p then
		return
	end
	local pid = p:getId()
	if TrainingWeapons.shieldEvents[pid] then
		return
	end
	local shieldItem = TrainingWeapons.getEquippedShield(p)
	if not shieldItem then
		return
	end
	local curTarget = p:getTarget()
	if not TrainingWeapons.isTrainingMonk(curTarget) then
		return
	end
	TrainingWeapons.ensureShieldTicker(p)
	if not TrainingWeapons.shieldEvents[pid] and attemptsLeft > 0 then
		addEvent(retryShieldTicker, 500, playerId, attemptsLeft - 1)
	end
end

function TrainingWeapons.onTargetMonk(player, target)
	if not player or not TrainingWeapons.isTrainingMonk(target) then
		return
	end
	local shieldItem = TrainingWeapons.getEquippedShield(player)
	if shieldItem then
		local pid = player:getId()
		if not TrainingWeapons.shieldEvents[pid] then
			addEvent(retryShieldTicker, 50, pid, 10)
		end
	end
end

function TrainingWeapons.onEquipShield(player, item, slot)
	if not player then
		return
	end
	local pid = player:getId()
	addEvent(function(playerId)
		local p = Player(playerId)
		if p then
			TrainingWeapons.ensureShieldTicker(p)
		end
	end, 50, pid)
end

function TrainingWeapons.formatDuration(seconds)
	local sec = math.max(0, math.floor(seconds or 0))
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	local s = sec % 60
	if h > 0 then
		return string.format("%dh %02dm", h, m)
	elseif m > 0 then
		return string.format("%dm %02ds", m, s)
	end
	return string.format("%ds", s)
end

function TrainingWeapons.getLookText(item)
	if not item then
		return nil
	end
	local cfg = TrainingWeapons.ITEMS[item:getId()]
	if not cfg then
		return nil
	end
	local charges = item:getCharges()
	if charges <= 0 then
		charges = cfg.maxCharges
	end
	return string.format(
		"\n[Item de Treinamento] Skill: %s | Tier: %s (%s) | Cargas: %d/%d (~%s ativo)\nConsome cargas somente treinando em Training Monks (bloqueado em caça e PvP).",
		cfg.skillName, cfg.tierName, cfg.multText, charges, cfg.maxCharges, TrainingWeapons.formatDuration(charges)
	)
end

function TrainingWeapons.onUseItem(player, item, target)
	if not player or not item then
		return false
	end
	local itemId = item:getId()
	local cfg = TrainingWeapons.ITEMS[itemId]
	if not cfg then
		return false
	end

	if item:getTopParent() ~= player then
		player:sendCancelMessage("Coloque este item de treinamento na sua mochila antes de equipá-lo.")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return true
	end

	local leftItem = player:getSlotItem(CONST_SLOT_LEFT)
	local rightItem = player:getSlotItem(CONST_SLOT_RIGHT)
	if leftItem == item or rightItem == item then
		if TrainingWeapons.isTrainingMonk(target) then
			player:sendTextMessage(MESSAGE_STATUS_SMALL,
				string.format("Item já equipado! Selecione Attack no Training Monk para treinar %s.", cfg.skillName))
		elseif cfg.combatKind == "fishing" then
			player:sendCancelMessage("Esta vara de treinamento só funciona equipada contra Training Monks (não pesca peixes).")
			player:getPosition():sendMagicEffect(CONST_ME_POFF)
		else
			player:sendTextMessage(MESSAGE_STATUS_SMALL,
				string.format("Equipe e ataque um Training Monk para treinar %s.", cfg.skillName))
		end
		return true
	end

	if cfg.combatKind == "fishing" and target and target ~= item and target ~= player and not TrainingWeapons.isTrainingMonk(target) then
		player:sendCancelMessage("Esta vara de treinamento só funciona equipada contra Training Monks (não pesca peixes).")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return true
	end

	local targetSlot = (cfg.combatKind == "shield") and CONST_SLOT_RIGHT or CONST_SLOT_LEFT
	local otherSlot = (targetSlot == CONST_SLOT_LEFT) and CONST_SLOT_RIGHT or CONST_SLOT_LEFT
	local rules = loadEquipRestrictions()
	local otherItem = player:getSlotItem(otherSlot)
	if player:getSlotItem(targetSlot) == nil and meetsEquipRequirements(player, item, targetSlot, otherItem, rules) then
		if tryEquipCandidate(player, item, targetSlot) then
			if cfg.combatKind == "shield" then
				TrainingWeapons.ensureShieldTicker(player)
			end
			player:sendTextMessage(MESSAGE_STATUS_SMALL,
				string.format("%s equipado(a)! Ataque um Training Monk para treinar %s.", item:getName(), cfg.skillName))
			return true
		end
	end

	if cfg.combatKind == "fishing" then
		player:sendCancelMessage("Esta vara de treinamento só funciona equipada contra Training Monks (não pesca peixes).")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return true
	end

	player:sendTextMessage(MESSAGE_STATUS_SMALL,
		string.format("Equipe %s na mão apropriada e ataque um Training Monk para treinar %s.", item:getName(), cfg.skillName))
	return true
end

function TrainingWeapons.onLogout(player)
	if not player then
		return
	end
	local pid = player:getId()
	TrainingWeapons.stopShieldTicker(pid)
	TrainingWeapons.accumulators[pid] = nil
	TrainingWeapons.chargeAccumulators[pid] = nil
	TrainingWeapons.inLuaGrant[pid] = nil
end
