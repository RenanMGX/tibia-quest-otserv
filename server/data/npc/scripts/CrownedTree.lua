local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid)			npcHandler:onCreatureAppear(cid)			end
function onCreatureDisappear(cid)		npcHandler:onCreatureDisappear(cid)			end
function onCreatureSay(cid, type, msg)		npcHandler:onCreatureSay(cid, type, msg)		end
function onThink()				npcHandler:onThink()				end

local function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then
		return false
	end

	local topic = npcHandler.topic[cid] or 0
	if msgcontains(msg, "yes") then
		if topic == 0 then
			npcHandler:say("A spark stirs beneath the frozen bark. Do you truly seek warmth in this bastion?", cid)
			npcHandler.topic[cid] = 1
		elseif topic == 1 then
			npcHandler:say("Then speak of {warmth}, and the frost shall yield.", cid)
			npcHandler.topic[cid] = 2
		end
	elseif msgcontains(msg, "warmth") then
		if topic >= 2 then
			local player = Player(cid)
			if player then
				player:setStorageValue(Storage.TheOrderOfTheFalcon.CrownedTreeWarmth, 1)
			end
			npcHandler:say("So be it. Seek the frozen dragon behind the cracked wall.", cid)
			npcHandler.topic[cid] = 0
		end
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
