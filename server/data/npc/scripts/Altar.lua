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
	if msgcontains(msg, "kneel") then
		npcHandler:say("Prepare your offer and cling to the sanctity of this place.", cid)
		npcHandler.topic[cid] = 1
	elseif msgcontains(msg, "offer") and npcHandler.topic[cid] == 1 then
		npcHandler:say("Five tainted hearts and five darklight hearts drowned in 50,000,000 gold pieces for a Bag You Covet. Are you prepared?", cid)
		npcHandler.topic[cid] = 2
	elseif msgcontains(msg, "yes") and npcHandler.topic[cid] == 2 then
		npcHandler.topic[cid] = 0
		if player:getItemCount(39144) < 5 or player:getItemCount(39143) < 5 then
			npcHandler:say("Sorry, you need 5 tainted hearts and 5 darklight hearts.", cid)
			return true
		end
		if not player:removeMoneyNpc(50000000) then
			npcHandler:say("Sorry, you don't have 50,000,000 gold pieces.", cid)
			return true
		end
		if player:removeItem(39144, 5) and player:removeItem(39143, 5) then
			player:addItem(39170, 1)
			npcHandler:say("Your sacrifice has been accepted, mortal. Embrace your Bag You Covet!", cid)
		end
	elseif msgcontains(msg, "no") then
		npcHandler.topic[cid] = 0
		npcHandler:say("Ok then not.", cid)
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
