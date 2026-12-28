local config = {
	-- strong health potion
	[7588] = {health = {min = 250, max = 350}, vocations = {3, 4, 15, 16, 17, 18, 20, 22, 23}, text = 'paladins, knights and monks', level = 50, emptyId = 7634},
	-- strong mana potion
	[7589] = {mana = {min = 135, max = 210}, vocations = {1, 2, 3, 4, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 22, 23}, text = 'sorcerers, druids, paladins, knights and monks', level = 50, emptyId = 7634},
	-- great mana potion
	[7590] = {mana = {min = 150, max = 240}, vocations = {1, 2, 11, 12, 13, 14, 19}, text = 'sorcerers and druids', level = 80, emptyId = 7635},
	-- great health potion
	[7591] = {health = {min = 425, max = 575}, vocations = {4, 17, 18}, text = 'knights', level = 80, emptyId = 7635},
	-- health potion
	[7618] = {health = {min = 130, max = 200}, emptyId = 7636},
	-- mana potion
	[7620] = {mana = {min = 75, max = 135}, emptyId = 7636},
	-- great spirit potion
	[8472] = {health = {min = 250, max = 350}, mana = {min = 100, max = 200}, vocations = {3, 15, 16, 20, 22, 23}, text = 'paladins and monks', level = 80, emptyId = 7635},
	-- ultimate health potion
	[8473] = {health = {min = 650, max = 780}, vocations = {4, 17, 18}, text = 'knights', level = 130, emptyId = 7635},

	-- POT NOVOS

	-- ultimate mana potion 26029
	[26029] = {mana = {min = 430, max = 550}, vocations = {1, 2, 11, 12, 13, 14, 19}, text = 'sorcerers and druids', level = 130, emptyId = 7635},

	-- Supreme Health Potion 26031
	[26031] = {health = {min = 850, max = 1050}, vocations = {4, 17, 18}, text = 'knights', level = 200, emptyId = 7635},

	-- Ultimate Spirit Potion 26030
	[26030] = {health = {min = 400, max = 550}, mana = {min = 140, max = 250}, vocations = {3, 15, 16, 20, 22, 23}, text = 'paladins and monks', level = 130, emptyId = 7635},

	-- POÇÕES EXCLUSIVAS DE SUPER PROMOÇÃO (LVL 400+)
	-- Ascended Crimson Elixir 36060 (Super Knights)
	[36060] = {
		health = {min = 1250, max = 1550},
		mana = {min = 200, max = 260},
		superVocations = {17, 18},
		text = 'Super Knights',
		level = 400,
		effect = CONST_ME_MAGIC_RED,
		emptyId = 7635
	},
	-- Ascended Arcane Phial 36061 (Super Sorcerers e Super Druids)
	[36061] = {
		mana = {min = 680, max = 840},
		superVocations = {11, 12, 13, 14, 19},
		text = 'Super Sorcerers e Super Druids',
		level = 400,
		effect = CONST_ME_MAGIC_BLUE,
		emptyId = 7635
	},
	-- Ascended Spirit Draught 36062 (Super Paladins)
	[36062] = {
		health = {min = 620, max = 780},
		mana = {min = 260, max = 360},
		superVocations = {15, 16, 22, 23},
		text = 'Super Paladins e Super Monks',
		level = 400,
		effect = CONST_ME_MAGIC_GREEN,
		emptyId = 7635
	},
	-- Sovereign Rejuvenation Elixir 36063 (Todas as Super Classes, Lvl 450+, dispel + regen 6s, CD 12s)
	[36063] = {
		health = {min = 1050, max = 1300},
		mana = {min = 550, max = 700},
		superVocations = {11, 12, 13, 14, 15, 16, 17, 18, 19, 22, 23},
		text = 'classes com Super Promoção',
		level = 450,
		cdStorage = 650020,
		cdSeconds = 12,
		dispel = {CONDITION_POISON, CONDITION_FIRE, CONDITION_ENERGY, CONDITION_BLEEDING, CONDITION_CURSED},
		regenBuff = true,
		effect = CONST_ME_HOLYAREA,
		emptyId = 7635
	},

	-- antidote potion
	[8474] = {antidote = true, emptyId = 7636},
	-- small health potion
	[8704] = {health = {min = 60, max = 85}, emptyId = 7636}
}

local antidote = Combat()
antidote:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
antidote:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_BLUE)
antidote:setParameter(COMBAT_PARAM_TARGETCASTERORTOPMOST, true)
antidote:setParameter(COMBAT_PARAM_AGGRESSIVE, false)
antidote:setParameter(COMBAT_PARAM_DISPEL, CONDITION_POISON)

local exhaust = Condition(CONDITION_EXHAUST_HEAL)
exhaust:setParameter(CONDITION_PARAM_TICKS, (configManager.getNumber(configKeys.EX_ACTIONS_DELAY_INTERVAL) - 1000))
-- 1000 - 100 due to exact condition timing. -100 doesn't hurt us, and players don't have reminding ~50ms exhaustion.

local sovereignRegen = Condition(CONDITION_REGENERATION)
sovereignRegen:setParameter(CONDITION_PARAM_SUBID, 550)
sovereignRegen:setParameter(CONDITION_PARAM_TICKS, 6000)
sovereignRegen:setParameter(CONDITION_PARAM_HEALTHGAIN, 25)
sovereignRegen:setParameter(CONDITION_PARAM_HEALTHTICKS, 1000)
sovereignRegen:setParameter(CONDITION_PARAM_MANAGAIN, 20)
sovereignRegen:setParameter(CONDITION_PARAM_MANATICKS, 1000)

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local potion = config[item.itemid]
	if not potion then
		return true
	end

	if target.itemid ~= 1 or target.type ~= THING_TYPE_PLAYER then
		return false
	end

	local itemId = item:getId()
	if (((itemId >= 26029 and itemId <= 26031) or (itemId >= 36060 and itemId <= 36063)) and player:getStorageValue(warPrivate_storage) > 0) then
		player:say("This potion can't be used in War Anti-Entrosa!", TALKTYPE_MONSTER_SAY)
		return false
	end

	local isTheOthers = (player:getVocation():getId() == 24)
	if potion.superVocations and not player:getGroup():getAccess() and not isTheOthers then
		local playerVocId = player:getVocation():getId()
		local targetVocId = target:getVocation():getId()
		if playerVocId < 11 or targetVocId < 11 then
			local msg = string.format('Poção exclusiva de Super Promoção (%s, nível %d+).', potion.text, potion.level or 400)
			player:say(msg, TALKTYPE_MONSTER_SAY)
			player:sendCancelMessage(msg)
			return true
		end
		if not isInArray(potion.superVocations, playerVocId) or not isInArray(potion.superVocations, targetVocId) or (potion.level and player:getLevel() < potion.level) then
			local msg = string.format('Esta poção só pode ser consumida por %s de nível %d ou superior.', potion.text, potion.level or 400)
			player:say(msg, TALKTYPE_MONSTER_SAY)
			player:sendCancelMessage(msg)
			return true
		end
	elseif ((potion.level and player:getLevel() < potion.level)
			or (type(potion.vocations) == 'table' and not isInArray(potion.vocations, player:getVocation():getBase():getId())))
			and not player:getGroup():getAccess() and not isTheOthers then
		player:say(string.format('This potion can only be consumed by %s of level %d or higher.', potion.text, potion.level), TALKTYPE_MONSTER_SAY)
		return true
	end

	if potion.cdStorage then
		local now = os.time()
		local nextUse = player:getStorageValue(potion.cdStorage)
		if nextUse > now then
			player:sendCancelMessage(string.format('Aguarde %ds para usar outro Sovereign Rejuvenation Elixir.', nextUse - now))
			return true
		end
	end

	if player:getCondition(CONDITION_EXHAUST_HEAL) then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, Game.getReturnMessage(RETURNVALUE_YOUAREEXHAUSTED))
		return true
	end

	if potion.antidote and not antidote:execute(target, Variant(target.uid)) then
		return false
	end

	local ampPct = 0
	if SuperPromotions and SuperPromotions.getPlayerPotionAmpPct then
		ampPct = tonumber(SuperPromotions.getPlayerPotionAmpPct(player)) or 0
	end
	local mult = (ampPct > 0) and (1 + ampPct / 100) or 1
	local fx = potion.effect or CONST_ME_MAGIC_BLUE

	if type(potion.health) == 'table' then
		local minH = math.floor(potion.health.min * mult)
		local maxH = math.floor(potion.health.max * mult)
		if not doTargetCombatHealth(0, target, COMBAT_HEALING, minH, maxH, fx) then
			return false
		end
	end

	if type(potion.mana) == 'table' then
		local minM = math.floor(potion.mana.min * mult)
		local maxM = math.floor(potion.mana.max * mult)
		if not doTargetCombatMana(0, target, minM, maxM, fx) then
			return false
		end
	end

	if type(potion.dispel) == 'table' then
		for _, condType in ipairs(potion.dispel) do
			target:removeCondition(condType)
		end
	end

	if potion.regenBuff then
		target:addCondition(sovereignRegen)
	end

	if SuperPromotions and SuperPromotions.onUsePotion then
		SuperPromotions.onUsePotion(player, itemId, potion)
	end

	if potion.cdStorage and potion.cdSeconds then
		player:setStorageValue(potion.cdStorage, os.time() + potion.cdSeconds)
	end

	player:addAchievementProgress('Potion Addict', 100000)

	player:addCondition(exhaust)

	player:setStorageValue(38412, player:getStorageValue(38412) + 1)
	doCreatureSayWithRadius(target, 'Aaaah...', TALKTYPE_MONSTER_SAY, 2, 2)

	local usedPotionId = item:getId()
	item:remove(1)
	if HuntAnalyser then
		HuntAnalyser.recordSupply(player, usedPotionId, 1)
	end

	return true
end
