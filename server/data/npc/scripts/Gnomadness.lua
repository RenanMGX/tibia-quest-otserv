local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then return false end
	local player = Player(cid)
	if msgcontains(msg, "hazard") then
		npcHandler:say("Gnomprona's volcanic hazard grows fiercer the deeper you venture! Defeat Magma Bubble and The Primal Menace to claim your {reward}.", cid)
	elseif msgcontains(msg, "reward") then
		if player:getStorageValue(Storage.PrimalOrdeal.PrimalRewardClaimed) == 1 then
			npcHandler:say("You have already claimed your Noxious Ripptor mount and Primal Bag.", cid)
			return true
		end
		if player:getStorageValue(Storage.PrimalOrdeal.PrimalMenaceKilled) >= 1 then
			player:setStorageValue(Storage.PrimalOrdeal.PrimalRewardClaimed, 1)
			player:addMount(139)
			player:addItem(38768, 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Congratulations! You received the Noxious Ripptor mount and a Primal Bag!")
			npcHandler:say("You conquered The Primal Menace! Take this Noxious Ripptor mount and Primal Bag as our gratitude.", cid)
		else
			npcHandler:say("Defeat The Primal Menace in northern Gnomprona first, then return for your Primal Bag!", cid)
		end
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
