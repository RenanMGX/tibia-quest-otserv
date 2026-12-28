local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

local pendingAddon = {}

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local SILVER_TOKEN = 25172
local ADDON_COST = 100

local ARMOR_SWAPS = {
	["earthheart cuirass"] = { cost = 100, itemId = 25177 },
	["earthheart platemail"] = { cost = 100, itemId = 25179 },
	["earthmind raiment"] = { cost = 100, itemId = 25191 },
	["earthsoul tabard"] = { cost = 100, itemId = 25187 },
	["fireheart cuirass"] = { cost = 100, itemId = 25174 },
	["fireheart hauberk"] = { cost = 100, itemId = 25175 },
	["fireheart platemail"] = { cost = 100, itemId = 25176 },
	["firemind raiment"] = { cost = 100, itemId = 25190 },
	["firesoul tabard"] = { cost = 100, itemId = 25186 },
	["frostheart cuirass"] = { cost = 100, itemId = 25183 },
	["frostheart hauberk"] = { cost = 100, itemId = 25184 },
	["frostheart platemail"] = { cost = 100, itemId = 25185 },
	["frostsoul tabard"] = { cost = 100, itemId = 25189 },
	["thundersoul tabard"] = { cost = 100, itemId = 25188 },
	["thundermind raiment"] = { cost = 100, itemId = 25192 },
	["thunderheart platemail"] = { cost = 100, itemId = 25182 },
	["thunderheart hauberk"] = { cost = 100, itemId = 25181 },
	["thunderheart cuirass"] = { cost = 100, itemId = 25180 },
	["frostmind raiment"] = { cost = 100, itemId = 25193 },
	["energy robe"] = { cost = 100, itemId = 40170 },
	["ice robe"] = { cost = 100, itemId = 40175 },
	["leaf robe"] = { cost = 100, itemId = 40176 },
	["magma robe"] = { cost = 100, itemId = 40177 }
}

local AMULET_ENCHANTS = {
	["flamingo amulet of valor"] = { baseId = 40417, resultId = 40418, cost = 5 },
	["flamingo amulet of precision"] = { baseId = 40419, resultId = 40420, cost = 5 },
	["flamingo amulet of destruction"] = { baseId = 40421, resultId = 40422, cost = 5 },
	["flamingo amulet of nature"] = { baseId = 40423, resultId = 40424, cost = 5 },
	["swan amulet of balance"] = { baseId = 40425, resultId = 40426, cost = 5 },
	["valor"] = { baseId = 40417, resultId = 40418, cost = 5 },
	["precision"] = { baseId = 40419, resultId = 40420, cost = 5 },
	["destruction"] = { baseId = 40421, resultId = 40422, cost = 5 },
	["nature"] = { baseId = 40423, resultId = 40424, cost = 5 },
	["balance"] = { baseId = 40425, resultId = 40426, cost = 5 }
}

local function greetCallback(cid)
	pendingAddon[cid] = nil
	npcHandler.topic[cid] = 0
	return true
end

local function releaseCallback(cid)
	pendingAddon[cid] = nil
	npcHandler.topic[cid] = 0
	return true
end

local function grantRiftWarriorAddon(player, addon)
	if player:hasOutfit(845, addon) and player:hasOutfit(846, addon) then
		return "You already possess this Rift Warrior addon."
	end
	if player:getItemCount(SILVER_TOKEN) < ADDON_COST then
		return "You need " .. ADDON_COST .. " silver tokens for this addon."
	end
	if not player:removeItem(SILVER_TOKEN, ADDON_COST) then
		return "You need " .. ADDON_COST .. " silver tokens for this addon."
	end

	player:addOutfitAddon(845, addon)
	player:addOutfitAddon(846, addon)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	if not player:hasOutfit(845, 0) and not player:hasOutfit(846, 0) then
		return "Here is your Rift Warrior addon! Defeat Ferumbras and claim his reward chest to wear the base outfit."
	end
	return "You just swapped " .. ADDON_COST .. " silver tokens for the Rift Warrior addon."
end

local function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then
		return false
	end

	local player = Player(cid)
	if not player then
		return false
	end

	local lower = msg:lower()

	if npcHandler.topic[cid] == 3 and pendingAddon[cid] then
		if msgcontains(lower, "yes") then
			npcHandler:say(grantRiftWarriorAddon(player, pendingAddon[cid]), cid)
			pendingAddon[cid] = nil
			npcHandler.topic[cid] = 0
			return true
		elseif msgcontains(lower, "no") then
			npcHandler:say("Alright then.", cid)
			pendingAddon[cid] = nil
			npcHandler.topic[cid] = 0
			return true
		end
	end

	if msgcontains(lower, "token") then
		npcHandler:say("I accept {silver} tokens for enchanted armors or Rift Warrior {addons}.", cid)
		npcHandler.topic[cid] = 1
		return true
	elseif msgcontains(lower, "silver") then
		npcHandler:say("For 100 Silver Tokens each, I offer the Rift Warrior {addons} or the elemental cuirasses, hauberks, platemails, raiments and tabards.", cid)
		npcHandler.topic[cid] = 2
		return true
	elseif msgcontains(lower, "addon") then
		npcHandler:say("I can unlock the {first} or {second} Rift Warrior addon for 100 silver tokens each.", cid)
		npcHandler.topic[cid] = 2
		return true
	elseif msgcontains(lower, "first") then
		pendingAddon[cid] = 1
		npcHandler.topic[cid] = 3
		npcHandler:say("Do you want to trade 100 silver tokens for the first Rift Warrior addon? {Yes} or {no}?", cid)
		return true
	elseif msgcontains(lower, "second") then
		pendingAddon[cid] = 2
		npcHandler.topic[cid] = 3
		npcHandler:say("Do you want to trade 100 silver tokens for the second Rift Warrior addon? {Yes} or {no}?", cid)
		return true
	end

	for name, enc in pairs(AMULET_ENCHANTS) do
		if msgcontains(lower, name) then
			pendingAddon[cid] = nil
			npcHandler.topic[cid] = 0
			if player:getItemCount(enc.baseId) < 1 then
				npcHandler:say("You need a " .. getItemName(enc.baseId) .. " and " .. enc.cost .. " silver tokens.", cid)
				return true
			end
			if player:getItemCount(SILVER_TOKEN) < enc.cost then
				npcHandler:say("You need " .. enc.cost .. " silver tokens to enchant that amulet.", cid)
				return true
			end
			player:removeItem(enc.baseId, 1)
			player:removeItem(SILVER_TOKEN, enc.cost)
			player:addItem(enc.resultId, 1)
			player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
			npcHandler:say("Here is your " .. getItemName(enc.resultId) .. " (180 minutes duration).", cid)
			return true
		end
	end

	for name, offer in pairs(ARMOR_SWAPS) do
		if msgcontains(lower, name) then
			pendingAddon[cid] = nil
			npcHandler.topic[cid] = 0
			if player:getItemCount(SILVER_TOKEN) >= offer.cost and player:removeItem(SILVER_TOKEN, offer.cost) then
				player:addItem(offer.itemId, 1)
				npcHandler:say("You just swap " .. offer.cost .. " " .. getItemName(SILVER_TOKEN) .. " for 1 " .. getItemName(offer.itemId) .. ".", cid)
			else
				npcHandler:say("You need " .. offer.cost .. " " .. getItemName(SILVER_TOKEN) .. ".", cid)
			end
			return true
		end
	end

	return true
end

npcHandler:setCallback(CALLBACK_GREET, greetCallback)
npcHandler:setCallback(CALLBACK_ONRELEASEFOCUS, releaseCallback)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
