-- Sistema de Armas de Treinamento Consumíveis (Gold & Loja Premium Coins)
-- Codificação obrigatória: ISO-8859-1

TrainingWeapons = TrainingWeapons or {}

TrainingWeapons.TARGET_NAME = "training monk"

TrainingWeapons.ITEMS = {
	-- Tier 1: Básica (Loja In-Game por Gold - 1.200 cargas, 1.6x velocidade)
	[32124] = {
		skill = SKILL_SWORD,
		skillName = "Sword Fighting",
		tier = 1,
		tierName = "Básica",
		mult = 1.6,
		multText = "1.6x",
		baseTries = 1,
		maxCharges = 1200,
		combatKind = "melee",
		goldPrice = 15000
	},
	[32125] = {
		skill = SKILL_AXE,
		skillName = "Axe Fighting",
		tier = 1,
		tierName = "Básica",
		mult = 1.6,
		multText = "1.6x",
		baseTries = 1,
		maxCharges = 1200,
		combatKind = "melee",
		goldPrice = 15000
	},
	[32126] = {
		skill = SKILL_CLUB,
		skillName = "Club Fighting",
		tier = 1,
		tierName = "Básica",
		mult = 1.6,
		multText = "1.6x",
		baseTries = 1,
		maxCharges = 1200,
		combatKind = "melee",
		goldPrice = 15000
	},
	[32127] = {
		skill = SKILL_DISTANCE,
		skillName = "Distance Fighting",
		tier = 1,
		tierName = "Básica",
		mult = 1.6,
		multText = "1.6x",
		baseTries = 2,
		maxCharges = 1200,
		combatKind = "distance",
		goldPrice = 15000
	},
	[32129] = {
		skill = SKILL_MAGLEVEL,
		skillName = "Magic Level",
		tier = 1,
		tierName = "Básica",
		manaPerHit = 45,
		multText = "~1.75x (c/ regen)",
		maxCharges = 1200,
		combatKind = "wand",
		goldPrice = 15000
	},
	[36064] = {
		skill = SKILL_FIST,
		skillName = "Fist Fighting",
		tier = 1,
		tierName = "Básica",
		mult = 1.6,
		multText = "1.6x",
		baseTries = 1,
		maxCharges = 1200,
		combatKind = "melee",
		goldPrice = 15000
	},

	-- Tier 2: Durável (Exclusiva Loja do Site - 7.200 cargas, 2.2x velocidade)
	[32384] = {
		skill = SKILL_SWORD,
		skillName = "Sword Fighting",
		tier = 2,
		tierName = "Durável",
		mult = 2.2,
		multText = "2.2x",
		baseTries = 1,
		maxCharges = 7200,
		combatKind = "melee"
	},
	[32385] = {
		skill = SKILL_AXE,
		skillName = "Axe Fighting",
		tier = 2,
		tierName = "Durável",
		mult = 2.2,
		multText = "2.2x",
		baseTries = 1,
		maxCharges = 7200,
		combatKind = "melee"
	},
	[32386] = {
		skill = SKILL_CLUB,
		skillName = "Club Fighting",
		tier = 2,
		tierName = "Durável",
		mult = 2.2,
		multText = "2.2x",
		baseTries = 1,
		maxCharges = 7200,
		combatKind = "melee"
	},
	[32387] = {
		skill = SKILL_DISTANCE,
		skillName = "Distance Fighting",
		tier = 2,
		tierName = "Durável",
		mult = 2.2,
		multText = "2.2x",
		baseTries = 2,
		maxCharges = 7200,
		combatKind = "distance"
	},
	[32388] = {
		skill = SKILL_MAGLEVEL,
		skillName = "Magic Level",
		tier = 2,
		tierName = "Durável",
		manaPerHit = 85,
		multText = "~2.4x (c/ regen)",
		maxCharges = 7200,
		combatKind = "wand"
	},
	[36065] = {
		skill = SKILL_FIST,
		skillName = "Fist Fighting",
		tier = 2,
		tierName = "Durável",
		mult = 2.2,
		multText = "2.2x",
		baseTries = 1,
		maxCharges = 7200,
		combatKind = "melee"
	},

	-- Tier 3: Épica (Exclusiva Loja do Site - 19.200 cargas, 2.8x velocidade)
	[36066] = {
		skill = SKILL_SWORD,
		skillName = "Sword Fighting",
		tier = 3,
		tierName = "Épica",
		mult = 2.8,
		multText = "2.8x",
		baseTries = 1,
		maxCharges = 19200,
		combatKind = "melee"
	},
	[36067] = {
		skill = SKILL_AXE,
		skillName = "Axe Fighting",
		tier = 3,
		tierName = "Épica",
		mult = 2.8,
		multText = "2.8x",
		baseTries = 1,
		maxCharges = 19200,
		combatKind = "melee"
	},
	[36068] = {
		skill = SKILL_CLUB,
		skillName = "Club Fighting",
		tier = 3,
		tierName = "Épica",
		mult = 2.8,
		multText = "2.8x",
		baseTries = 1,
		maxCharges = 19200,
		combatKind = "melee"
	},
	[36069] = {
		skill = SKILL_DISTANCE,
		skillName = "Distance Fighting",
		tier = 3,
		tierName = "Épica",
		mult = 2.8,
		multText = "2.8x",
		baseTries = 2,
		maxCharges = 19200,
		combatKind = "distance"
	},
	[36070] = {
		skill = SKILL_MAGLEVEL,
		skillName = "Magic Level",
		tier = 3,
		tierName = "Épica",
		manaPerHit = 130,
		multText = "~3.1x (c/ regen)",
		maxCharges = 19200,
		combatKind = "wand"
	},
	[36071] = {
		skill = SKILL_FIST,
		skillName = "Fist Fighting",
		tier = 3,
		tierName = "Épica",
		mult = 2.8,
		multText = "2.8x",
		baseTries = 1,
		maxCharges = 19200,
		combatKind = "melee"
	}
}

TrainingWeapons.accumulators = TrainingWeapons.accumulators or {}
TrainingWeapons.inLuaGrant = TrainingWeapons.inLuaGrant or {}

function TrainingWeapons.getConfig(itemId)
	return TrainingWeapons.ITEMS[itemId]
end

function TrainingWeapons.isTrainingWeapon(item)
	if not item then
		return false
	end
	return TrainingWeapons.ITEMS[item:getId()] ~= nil
end

function TrainingWeapons.getEquipped(player)
	if not player then
		return nil, nil
	end
	local left = player:getSlotItem(CONST_SLOT_LEFT)
	if left and TrainingWeapons.ITEMS[left:getId()] then
		return left, TrainingWeapons.ITEMS[left:getId()]
	end
	local right = player:getSlotItem(CONST_SLOT_RIGHT)
	if right and TrainingWeapons.ITEMS[right:getId()] then
		return right, TrainingWeapons.ITEMS[right:getId()]
	end
	return nil, nil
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
	player:sendCancelMessage("Armas de treinamento só funcionam em Training Monks.")
end

function TrainingWeapons.shouldAllowCombat(player, target)
	if not player or not player:isPlayer() then
		return true
	end
	local _, cfg = TrainingWeapons.getEquipped(player)
	if not cfg then
		return true
	end
	if TrainingWeapons.isTrainingMonk(target) then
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
	local _, cfg = TrainingWeapons.getEquipped(player)
	if not cfg then
		return false
	end
	-- Permite Shielding e Magic Level (de magias/runas) normalmente desde que o alvo atual seja Training Monk
	local target = player:getTarget()
	if not TrainingWeapons.isTrainingMonk(target) then
		return true
	end
	-- Bloqueia tries nativos de ataque da engine C++ (Sword/Axe/Club/Distance) porque o ganho exato vem de Lua
	if skill == SKILL_SWORD or skill == SKILL_AXE or skill == SKILL_CLUB or skill == SKILL_DISTANCE or skill == SKILL_FIST then
		return true
	end
	return false
end

function TrainingWeapons.grantSkill(player, cfg)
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

	local rawPerHit = cfg.baseTries * cfg.mult
	local total = (accMap[cfg.skill] or 0) + rawPerHit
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

function TrainingWeapons.consumeCharge(player, weaponItem, cfg)
	local charges = weaponItem:getCharges()
	if charges <= 0 then
		charges = cfg.maxCharges
	end
	local nextCharges = charges - 1
	local name = weaponItem:getName()
	if nextCharges <= 0 then
		weaponItem:remove(1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
			string.format("Sua arma de treinamento (%s) se desgastou completamente e desapareceu.", name))
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
	else
		weaponItem:transform(weaponItem:getId(), nextCharges)
		if nextCharges == 100 or nextCharges == 25 then
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE,
				string.format("[%s] Restam apenas %d cargas de treinamento.", name, nextCharges))
		end
	end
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
		"\n[Arma de Treinamento] Skill: %s | Tier: %s (%s) | Cargas: %d/%d\nUso exclusivo em Training Monks (bloqueada para caça e PvP).",
		cfg.skillName, cfg.tierName, cfg.multText, charges, cfg.maxCharges
	)
end

function TrainingWeapons.onLogout(player)
	if not player then
		return
	end
	local pid = player:getId()
	TrainingWeapons.accumulators[pid] = nil
	TrainingWeapons.inLuaGrant[pid] = nil
end
