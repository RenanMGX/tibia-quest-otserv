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
	if msgcontains(msg, "pilgrimage") or msgcontains(msg, "shrine") or msgcontains(msg, "quest") then
		local done = math.max(0, player:getStorageValue(63401))
		if done >= 10 then
			npcHandler:say("You have honoured all ten shrines of the Three-Fold Path! Harmony walks beside you.", cid)
		else
			npcHandler:say(string.format("You have honoured %d of 10 Merudri Shrines along Blue Valley's Courtyard. Touch each glowing shrine in order as your level rises!", done), cid)
		end
	elseif msgcontains(msg, "heal") or msgcontains(msg, "blessing") then
		if player:getHealth() < player:getMaxHealth() then
			player:addHealth(player:getMaxHealth() - player:getHealth())
		end
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
		npcHandler:say("Be restored in body and serenity, pilgrim.", cid)
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
