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
	if access >= 5 then
		npcHandler:say("You already started the quest. Enter the four shrines to earn Bakragore's taints!", cid)
		return true
	end
	if msgcontains(msg, "quest") then
		npcHandler:say({
			"First you must fight the two pairs of evil twins (Murcion, Chagorz, Ichgahal and Vemiath) beyond the four blood shrines.",
			"Once victorious over all four, collect their four taints and the path to Bakragore will open!"
		}, cid)
		player:setStorageValue(Storage.RottenBlood.Access, 5)
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
