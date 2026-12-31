-- Sistema Oficial do Monge: Harmonia (0-5), Serenidade e Virtudes Sagradas
-- Codificação obrigatória: ISO-8859-1

CONST_ME_BLOW_WHITE = CONST_ME_BLOW_WHITE or 227
CONST_ME_CLAW_WHITE = CONST_ME_CLAW_WHITE or 228
CONST_ME_WHIRLWIND_BLOW_WHITE = CONST_ME_WHIRLWIND_BLOW_WHITE or 229
CONST_ME_WHITE_ENERGY_SPARK = CONST_ME_WHITE_ENERGY_SPARK or 230
CONST_ME_AVATAR_APPEAR = CONST_ME_AVATAR_APPEAR or 231
CONST_ME_SPIRIT_MEND = CONST_ME_SPIRIT_MEND or 232

MonkSystem = MonkSystem or {}

MonkSystem.STORAGES = (Storage and Storage.Monk) or {
	Harmony = 63450,
	HarmonyUntil = 63451,
	SerenityUntil = 63452,
	Virtue = 63453,
	AvatarUntil = 63454,
	MentorTarget = 63455,
	MentorUntil = 63456,
	BrawlUntil = 63457,
	SustainIcd = 63458
}

MonkSystem.SUBIDS = {
	AVATAR_CRIT = 589,
	JUSTICE_CRIT = 590,
	AVATAR_HASTE = 591
}

MonkSystem.VIRTUES = {
	HARMONY = 1,
	JUSTICE = 2,
	SUSTAIN = 3
}

MonkSystem.VIRTUE_NAMES = {
	[1] = "Virtude da Harmonia",
	[2] = "Virtude da Justiça",
	[3] = "Virtude da Sustentação"
}

MonkSystem.sustainIcdByCid = MonkSystem.sustainIcdByCid or {}
MonkSystem.harmonyHoldBonus = MonkSystem.harmonyHoldBonus or {}
MonkSystem.lastHudCache = MonkSystem.lastHudCache or {}

local justiceCritCond = Condition(CONDITION_ATTRIBUTES)
justiceCritCond:setParameter(CONDITION_PARAM_SUBID, MonkSystem.SUBIDS.JUSTICE_CRIT)
justiceCritCond:setParameter(CONDITION_PARAM_TICKS, -1)
justiceCritCond:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_CHANCE, 6)

function MonkSystem.isMonkVoc(vocId)
	return vocId == 20 or vocId == 21 or vocId == 22 or vocId == 23 or vocId == 24
end

function MonkSystem.isMonk(player)
	if not player then return false end
	return MonkSystem.isMonkVoc(player:getVocation():getId())
end

function MonkSystem.getHarmony(player)
	if not player then return 0 end
	local st = MonkSystem.STORAGES
	local exp = player:getStorageValue(st.HarmonyUntil)
	if exp > 0 and os.time() > exp then
		player:setStorageValue(st.Harmony, 0)
		return 0
	end
	return math.max(0, math.min(5, player:getStorageValue(st.Harmony)))
end

function MonkSystem.isSerene(player)
	if not player then return false end
	local exp = player:getStorageValue(MonkSystem.STORAGES.SerenityUntil)
	return exp > os.time()
end

function MonkSystem.getVirtue(player)
	if not player then return 0 end
	local v = player:getStorageValue(MonkSystem.STORAGES.Virtue)
	if v >= 1 and v <= 3 then
		return v
	end
	return 0
end

function MonkSystem.syncVirtueConditions(player)
	if not player then return end
	local activeJustice = MonkSystem.isMonk(player) and MonkSystem.getVirtue(player) == MonkSystem.VIRTUES.JUSTICE
	if activeJustice then
		if not player:getCondition(CONDITION_ATTRIBUTES, CONDITIONID_COMBAT, MonkSystem.SUBIDS.JUSTICE_CRIT) then
			player:addCondition(justiceCritCond)
		end
	else
		player:removeCondition(CONDITION_ATTRIBUTES, CONDITIONID_COMBAT, MonkSystem.SUBIDS.JUSTICE_CRIT)
		player:removeCondition(CONDITION_ATTRIBUTES, CONDITIONID_DEFAULT, MonkSystem.SUBIDS.JUSTICE_CRIT)
	end
end

function MonkSystem.setVirtue(player, virtueId)
	if not player then return false end
	local current = MonkSystem.getVirtue(player)
	if current == virtueId then
		player:setStorageValue(MonkSystem.STORAGES.Virtue, 0)
		MonkSystem.syncVirtueConditions(player)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Monge] Postura de Virtude desativada.")
		MonkSystem.syncHud(player)
		return true
	end
	player:setStorageValue(MonkSystem.STORAGES.Virtue, virtueId)
	MonkSystem.syncVirtueConditions(player)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Monge] %s ativada!", MonkSystem.VIRTUE_NAMES[virtueId] or "Virtude"))
	MonkSystem.syncHud(player)
	return true
end

function MonkSystem.isAvatar(player)
	if not player then return false end
	return player:getStorageValue(MonkSystem.STORAGES.AvatarUntil) > os.time()
end

function MonkSystem.activateSerenity(player, seconds)
	if not player then return false end
	-- Storage é int32: gravar em segundos (os.time). os.mtime() estoura o limite e a Serenidade nunca ativaria.
	local sec = math.max(1, seconds or 8)
	player:setStorageValue(MonkSystem.STORAGES.SerenityUntil, os.time() + sec)
	player:getPosition():sendMagicEffect(CONST_ME_SPIRIT_MEND)
	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, string.format("[Serenidade] Chi desperto por %ds (+6%% Dano/Cura e sustento espiritual por golpe).", seconds or 8))
	MonkSystem.syncHud(player)
	return true
end

function MonkSystem.onBuilderHitSustain(player)
	if not player or not MonkSystem.isSerene(player) then
		return
	end
	local cid = player:getId()
	local now = os.mtime()
	if (MonkSystem.sustainIcdByCid[cid] or 0) > now then
		return
	end
	MonkSystem.sustainIcdByCid[cid] = now + 600
	local healHp = 22 + math.floor(player:getLevel() * 0.08)
	local healMp = 18 + math.floor(player:getLevel() * 0.06)
	local mult = (MonkSystem.getVirtue(player) == MonkSystem.VIRTUES.SUSTAIN) and 1.15 or 1.0
	player:addHealth(math.floor(healHp * mult))
	player:addMana(math.floor(healMp * mult))
end

function MonkSystem.addHarmony(player, amount, silent)
	if not player or not MonkSystem.isMonk(player) then return 0 end
	local st = MonkSystem.STORAGES
	local cur = MonkSystem.getHarmony(player)
	local nextH = math.max(0, math.min(5, cur + (amount or 1)))
	player:setStorageValue(st.Harmony, nextH)
	player:setStorageValue(st.HarmonyUntil, os.time() + 25)
	MonkSystem.onBuilderHitSustain(player)
	if not silent and nextH == 5 and cur < 5 then
		player:getPosition():sendMagicEffect(CONST_ME_WHITE_ENERGY_SPARK)
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Harmonia máxima (5/5)!")
	end
	MonkSystem.syncHud(player)
	return nextH
end

function MonkSystem.consumeHarmony(player, autoTriggerSerenity)
	if not player then return 0 end
	local cur = MonkSystem.getHarmony(player)
	if cur <= 0 then return 0 end
	player:setStorageValue(MonkSystem.STORAGES.Harmony, 0)
	player:setStorageValue(MonkSystem.STORAGES.HarmonyUntil, 0)
	if cur == 5 and autoTriggerSerenity ~= false and not MonkSystem.isSerene(player) then
		MonkSystem.activateSerenity(player, 8)
	else
		MonkSystem.syncHud(player)
	end
	return cur
end

function MonkSystem.getVirtueModifiers(player)
	local v = MonkSystem.getVirtue(player)
	local serene = MonkSystem.isSerene(player)
	local avatar = MonkSystem.isAvatar(player)
	local brawl = player and (player:getStorageValue(MonkSystem.STORAGES.BrawlUntil) >= os.time()) or false
	return {
		virtue = v,
		serene = serene,
		avatar = avatar,
		brawl = brawl,
		spenderPerCharge = (v == MonkSystem.VIRTUES.HARMONY) and 0.10 or 0.08,
		dmgMult = (serene and 1.06 or 1.0) * (v == MonkSystem.VIRTUES.JUSTICE and 1.08 or 1.0) * (avatar and 1.10 or 1.0),
		healMult = (serene and 1.06 or 1.0) * (v == MonkSystem.VIRTUES.SUSTAIN and 1.12 or 1.0),
		critBonus = (v == MonkSystem.VIRTUES.JUSTICE and 6 or 0) + (avatar and 10 or 0),
		mitigationBonus = (v == MonkSystem.VIRTUES.SUSTAIN and 8 or 0) + (avatar and 10 or 0) + (brawl and 4 or 0)
	}
end

-- Aplica mitigação de Virtude da Sustentação / Avatar / Balanced Brawl para Monks base (20) e Exalted Monk (21).
-- Super Monks (22/23) já recebem essa mitigação consolidada em SuperPromotions.onDrainHealth.
function MonkSystem.applyDefensiveMitigation(target, attacker, typePrimary, damagePrimary, typeSecondary, damageSecondary)
	if not target or not target:isPlayer() or typePrimary == COMBAT_HEALING or target == attacker then
		return damagePrimary, damageSecondary
	end
	if not MonkSystem.isMonk(target) then
		return damagePrimary, damageSecondary
	end
	if SuperPromotions and SuperPromotions.isSuperPromoted and SuperPromotions.isSuperPromoted(target) then
		return damagePrimary, damageSecondary
	end
	local mods = MonkSystem.getVirtueModifiers(target)
	local mitPct = math.min(18, math.max(0, mods and mods.mitigationBonus or 0))
	if mitPct <= 0 then
		return damagePrimary, damageSecondary
	end
	local factor = 1 - (mitPct / 100)
	if damagePrimary > 0 then
		damagePrimary = math.max(1, math.floor(damagePrimary * factor))
	end
	if damageSecondary > 0 then
		damageSecondary = math.max(1, math.floor(damageSecondary * factor))
	end
	return damagePrimary, damageSecondary
end

function MonkSystem.getFistWeaponAttack(player, rawAttack)
	local atk = tonumber(rawAttack) or 7
	for _, slot in ipairs({CONST_SLOT_LEFT, CONST_SLOT_RIGHT}) do
		local item = player:getSlotItem(slot)
		if item then
			local it = ItemType(item:getId())
			if it and it:getWeaponType() == WEAPON_FIST then
				atk = math.max(atk, it:getAttack() or 0)
				if it.getElementType and it:getElementType() ~= COMBAT_NONE then
					-- elemental fist weapons already include elemAttack via ValueCallback; fallback adds full power cleanly
					atk = math.max(atk, (it:getAttack() or 0) + (it.getElementDamageValue and it:getElementDamageValue() or 0))
				end
			end
		end
	end
	return math.max(14, atk)
end

-- Calcula dano de magias de punho/onda escalando com Fist, Attack da Arma, Level, Magic Level, Harmonia e Serenidade
function MonkSystem.calcFistFormula(player, skill, rawAttack, minCoeff, maxCoeff, baseMin, baseMax, opts)
	opts = opts or {}
	local effectiveSkill = math.max(skill or 10, player:getEffectiveSkillLevel(SKILL_FIST))
	local effectiveAtk = MonkSystem.getFistWeaponAttack(player, rawAttack)
	local level = player:getLevel()
	local ml = player:getMagicLevel()
	local mods = MonkSystem.getVirtueModifiers(player)
	local skillProd = effectiveSkill * effectiveAtk
	local lvlFactor = level / (opts.levelDiv or 4.5)
	local mlBonus = ml * (opts.mlCoeff or 1.4)

	local harmonyMult = 1.0
	if opts.harmonyUsed and opts.harmonyUsed > 0 then
		harmonyMult = 1.0 + (opts.harmonyUsed * mods.spenderPerCharge)
	end

	local minVal = ((skillProd * minCoeff) + (baseMin or 14) + lvlFactor + mlBonus) * mods.dmgMult * harmonyMult
	local maxVal = ((skillProd * maxCoeff) + (baseMax or 24) + lvlFactor + mlBonus * 1.25) * mods.dmgMult * harmonyMult
	return -math.max(1, math.floor(minVal)), -math.max(2, math.floor(maxVal))
end

function MonkSystem.activateAvatar(player, durationSec)
	if not player then return false end
	local sec = durationSec or 15
	local outfit = player:getOutfit()
	outfit.lookType = 1255
	local outfitCond = Condition(CONDITION_OUTFIT)
	outfitCond:setParameter(CONDITION_PARAM_TICKS, sec * 1000)
	outfitCond:setOutfit(outfit)
	player:addCondition(outfitCond)

	local hasteCond = Condition(CONDITION_HASTE)
	hasteCond:setParameter(CONDITION_PARAM_SUBID, MonkSystem.SUBIDS.AVATAR_HASTE)
	hasteCond:setParameter(CONDITION_PARAM_TICKS, sec * 1000)
	hasteCond:setParameter(CONDITION_PARAM_SPEED, 40)
	player:addCondition(hasteCond)

	local critCond = Condition(CONDITION_ATTRIBUTES)
	critCond:setParameter(CONDITION_PARAM_SUBID, MonkSystem.SUBIDS.AVATAR_CRIT)
	critCond:setParameter(CONDITION_PARAM_TICKS, sec * 1000)
	critCond:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_CHANCE, 10)
	player:addCondition(critCond)

	player:setStorageValue(MonkSystem.STORAGES.AvatarUntil, os.time() + sec)
	player:getPosition():sendMagicEffect(CONST_ME_AVATAR_APPEAR)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Avatar do Equilíbrio] Forma suprema ativa por %ds (+10%% Crítico, +10%% Mitigação, +10%% Dano)!", sec))
	MonkSystem.syncHud(player)
	return true
end

function MonkSystem.syncHud(player, force)
	if not player or not OpcodeJson or not player:isUsingOtClient() then
		return
	end
	if not MonkSystem.isMonk(player) then
		return
	end
	local cid = player:getId()
	local st = MonkSystem.STORAGES
	local now = os.time()
	local nowMs = os.mtime()
	local h = MonkSystem.getHarmony(player)
	local hEnd = (h > 0) and player:getStorageValue(st.HarmonyUntil) or 0
	local hRemMs = (h > 0) and math.max(1000, (hEnd - now) * 1000) or 0
	local serEnd = player:getStorageValue(st.SerenityUntil)
	local ser = (serEnd > now) and (serEnd - now) or 0
	local vir = MonkSystem.getVirtue(player)
	local avaEnd = player:getStorageValue(st.AvatarUntil)
	local ava = (avaEnd > now) and (avaEnd - now) or 0
	local brawlEnd = player:getStorageValue(st.BrawlUntil)
	local brawl = (brawlEnd > now) and (brawlEnd - now) or 0

	local prev = MonkSystem.lastHudCache[cid]
	if not prev then
		prev = {}
		MonkSystem.lastHudCache[cid] = prev
		force = true
	end

	if force or prev.h ~= h or (h > 0 and (nowMs - (prev.hSentMs or 0)) >= 4000) then
		prev.h = h
		prev.hSentMs = nowMs
		if h > 0 then
			OpcodeJson.send(player, 54, { action = "classBuff", id = "monk_harmony", category = "stack", name = "Harmonia", stacks = h, max = 5, remainingMs = hRemMs })
		else
			OpcodeJson.send(player, 54, { action = "classBuff", id = "monk_harmony", category = "stack", name = "Harmonia", stacks = 0, max = 5, remainingMs = 0 })
		end
	end

	local serActive = (ser > 0)
	if force or prev.serActive ~= serActive or (serActive and serEnd > (prev.serEnd or 0)) then
		prev.serActive = serActive
		prev.serEnd = serActive and serEnd or 0
		if serActive then
			OpcodeJson.send(player, 54, { action = "classBuff", id = "monk_serenity", category = "buff", name = "Serenidade", stacks = 1, max = 1, remainingMs = ser * 1000 })
		else
			OpcodeJson.send(player, 54, { action = "classBuff", id = "monk_serenity", category = "buff", name = "Serenidade", stacks = 0, max = 1, remainingMs = 0 })
		end
	end

	if force or prev.vir ~= vir then
		prev.vir = vir
		if vir > 0 then
			OpcodeJson.send(player, 54, { action = "classBuff", id = "monk_virtue", category = "stance", name = MonkSystem.VIRTUE_NAMES[vir], stacks = vir, max = 3, remainingMs = 600000 })
		else
			OpcodeJson.send(player, 54, { action = "classBuff", id = "monk_virtue", category = "stance", name = "Virtude", stacks = 0, max = 3, remainingMs = 0 })
		end
	end

	local avaActive = (ava > 0)
	if (force and avaActive) or prev.avaActive ~= avaActive or (avaActive and avaEnd > (prev.avaEnd or 0)) then
		prev.avaActive = avaActive
		prev.avaEnd = avaActive and avaEnd or 0
		if avaActive then
			OpcodeJson.send(player, 54, { action = "classBuff", id = "monk_avatar", category = "ult", name = "Avatar do Equilíbrio", stacks = 1, max = 1, remainingMs = ava * 1000 })
		elseif not force then
			OpcodeJson.send(player, 54, { action = "classBuff", id = "monk_avatar", category = "ult", name = "Avatar do Equilíbrio", stacks = 0, max = 1, remainingMs = 0 })
		end
	end

	local brawlActive = (brawl > 0)
	if (force and brawlActive) or prev.brawlActive ~= brawlActive or (brawlActive and brawlEnd > (prev.brawlEnd or 0)) then
		prev.brawlActive = brawlActive
		prev.brawlEnd = brawlActive and brawlEnd or 0
		if brawlActive then
			OpcodeJson.send(player, 54, { action = "classBuff", id = "monk_brawl", category = "def", name = "Briga Equilibrada", info = "+4% Mitig.", stacks = 1, max = 1, remainingMs = brawl * 1000 })
		elseif not force then
			OpcodeJson.send(player, 54, { action = "classBuff", id = "monk_brawl", category = "def", name = "Briga Equilibrada", info = "+4% Mitig.", stacks = 0, max = 1, remainingMs = 0 })
		end
	end
end

function MonkSystem.onLogout(player)
	if not player then return end
	local cid = player:getId()
	MonkSystem.lastHudCache[cid] = nil
	MonkSystem.sustainIcdByCid[cid] = nil
	MonkSystem.harmonyHoldBonus[cid] = nil
end

function MonkSystem.onLogin(player)
	if not player then return end
	MonkSystem.lastHudCache[player:getId()] = nil
	if not MonkSystem.isMonk(player) then
		MonkSystem.syncVirtueConditions(player)
		return
	end
	local st = MonkSystem.STORAGES
	if player:getStorageValue(st.Harmony) < 0 then player:setStorageValue(st.Harmony, 0) end
	if player:getStorageValue(st.Virtue) < 0 then player:setStorageValue(st.Virtue, 0) end
	MonkSystem.syncVirtueConditions(player)
	addEvent(function(cid)
		local p = Player(cid)
		if p then MonkSystem.syncHud(p, true) end
	end, 500, player:getId())
end
