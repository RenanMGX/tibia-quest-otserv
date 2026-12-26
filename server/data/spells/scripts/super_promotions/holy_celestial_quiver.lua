local ARROW_DIAMOND = 29057
local BOLT_SPECTRAL = 29058
local STAR_ROYAL = 29059

local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, (CONST_ME_CELESTIAL_QUIVER or 215))
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local critCond = Condition(CONDITION_ATTRIBUTES)
critCond:setParameter(CONDITION_PARAM_SUBID, 515)
critCond:setParameter(CONDITION_PARAM_TICKS, 12000)
critCond:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_CHANCE, 6)
critCond:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(critCond)

local function detectAmmoTarget(player)
	local ammo = player:getSlotItem(CONST_SLOT_AMMO)
	if ammo then
		local aid = ammo:getId()
		if aid == BOLT_SPECTRAL or aid == 25758 or aid == 18435 or aid == 6529 then
			return BOLT_SPECTRAL, 100, 150, "Spectral Bolts"
		elseif aid == STAR_ROYAL or aid == 7368 then
			return STAR_ROYAL, 30, 50, "Royal Stars"
		end
	end
	for _, slot in ipairs({CONST_SLOT_LEFT, CONST_SLOT_RIGHT}) do
		local w = player:getSlotItem(slot)
		if w then
			local wname = (w:getName() or ""):lower()
			if wname:find("crossbow", 1, true) or wname:find("arbalest", 1, true) or wname:find("spitter", 1, true) or wname:find("devileye", 1, true) or wname:find("destruct", 1, true) then
				return BOLT_SPECTRAL, 100, 150, "Spectral Bolts"
			elseif wname:find("bow", 1, true) then
				return ARROW_DIAMOND, 100, 150, "Diamond Arrows"
			end
		end
	end
	if player:getItemCount(BOLT_SPECTRAL) > player:getItemCount(ARROW_DIAMOND) then
		return BOLT_SPECTRAL, 100, 150, "Spectral Bolts"
	end
	return ARROW_DIAMOND, 100, 150, "Diamond Arrows"
end

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if not player then
		return true
	end
	local stor = (SuperPromotions and SuperPromotions.config and SuperPromotions.config.storages and SuperPromotions.config.storages.holyQuiverUntil) or 650030
	player:setStorageValue(stor, os.time() + 12)
	if SuperPromotions and SuperPromotions.syncAffinity then
		SuperPromotions.syncAffinity(player)
	end
	local itemId, grantCount, threshold, label = detectAmmoTarget(player)
	if player:getItemCount(itemId) < threshold then
		player:addItem(itemId, grantCount)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Aljava Celestial: +" .. grantCount .. " " .. label .. " e +8% Penetração/Crit (12s).")
	else
		player:addMana(75)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Aljava Celestial: +75 Mana e +8% Penetração de Armadura (12s).")
	end
	if SuperPromotions and SuperPromotions.sendClassBuffHud then
		SuperPromotions.sendClassBuffHud(player)
	end
	return true
end
