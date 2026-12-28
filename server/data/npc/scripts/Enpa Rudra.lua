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
	if not player then return false end
	if msgcontains(msg, "pilgrimage") or msgcontains(msg, "shrine") or msgcontains(msg, "path") then
		local done = math.max(0, player:getStorageValue(63401))
		npcHandler:say(string.format("Ten ancient Merudri Shrines rest along this Blue Valley sanctuary. Honour each one in order (%d/10 completed) as your wisdom grows.", done), cid)
	elseif msgcontains(msg, "heal") or msgcontains(msg, "healing") or msgcontains(msg, "serenity") then
		if player:getHealth() < player:getMaxHealth() then
			player:addHealth(player:getMaxHealth() - player:getHealth())
		end
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
		npcHandler:say("May discipline restore your strength.", cid)
	elseif msgcontains(msg, "expedition") or msgcontains(msg, "thais") then
		npcHandler:say("Step into the sanctuary return portal or speak with Navigator Marwen whenever you wish to depart Blue Valley.", cid)
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
