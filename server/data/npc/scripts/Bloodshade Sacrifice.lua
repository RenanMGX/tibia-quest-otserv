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
	local access = player:getStorageValue(Storage.RottenBlood.Access)
	if access >= 4 then
		npcHandler:say("You already have access to enter the Rotten Blood realm.", cid)
		npcHandler.topic[cid] = 0
		return true
	end
	if msgcontains(msg, "quest") then
		npcHandler:say({
			"To enter the realm of the sanguine master and destroy its spawn, a sufficient sacrifice is imperative.",
			"Slay the keeper of blooded tears and offer his nectar on the sacrificial plate inside - or take a faster {detour} for gold."
		}, cid)
		npcHandler.topic[cid] = 1
	elseif msgcontains(msg, "detour") and npcHandler.topic[cid] == 1 then
		npcHandler:say("Five million gold pieces (5,000,000 gp) will please the blood god. Are you prepared to pay?", cid)
		npcHandler.topic[cid] = 2
	elseif msgcontains(msg, "yes") and npcHandler.topic[cid] == 2 then
		npcHandler:say("Spend 5,000,000 gold pieces right now? There is no turning back. Say {yes} to confirm.", cid)
		npcHandler.topic[cid] = 3
	elseif msgcontains(msg, "yes") and npcHandler.topic[cid] == 3 then
		if not player:removeMoneyNpc(5000000) then
			npcHandler:say("Sorry, you don't have enough gold (5,000,000 gp required).", cid)
			npcHandler.topic[cid] = 0
			return true
		end
		player:setStorageValue(Storage.RottenBlood.Access, 4)
		npcHandler:say("The bargain has been made. Step into the blood behind me to enter Rotten Blood.", cid)
		npcHandler.topic[cid] = 0
	elseif msgcontains(msg, "no") then
		npcHandler.topic[cid] = 0
		npcHandler:say("Ok then not.", cid)
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
