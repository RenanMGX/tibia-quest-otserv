local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then
		return false
	end
	local player = Player(cid)
	if not player then
		return false
	end
	local lower = msg:lower()

	if lower == "task" or lower == "missao" or lower == "soul" then
		if player:getStorageValue(Storage.SoulWar.MegalomaniaKilled) >= 1 and player:getStorageValue(Storage.SoulWar.RevenantOutfit) < 1 then
			npcHandler:say("You have conquered Goshnar's Megalomania! Take the Revenant outfit as my gratitude. Your taints are cleansed.", cid)
			player:addOutfit(SoulWar.REVENANT_OUTFITS[0], 0)
			player:addOutfit(SoulWar.REVENANT_OUTFITS[1], 0)
			player:setStorageValue(Storage.SoulWar.RevenantOutfit, 1)
			SoulWar.checkTaintReset(player, true)
			npcHandler.topic[cid] = 0
		elseif player:getStorageValue(Storage.SoulWar.TeleportAccess) < 1 then
			npcHandler:say("To purge this place you must hunt through five nightmares and defeat Goshnar's five manifestations before facing Megalomania. Will you accept this {yes}?", cid)
			npcHandler.topic[cid] = 1
		else
			local taints = SoulWar.getTaintCount(player)
			npcHandler:say(string.format("You already have access to the five portals south of me. You currently bear %d/5 Goshnar's taints.", taints), cid)
			npcHandler.topic[cid] = 0
		end
		return true
	elseif (lower == "yes" or lower == "sim") and npcHandler.topic[cid] == 1 then
		player:setStorageValue(Storage.SoulWar.Questline, 1)
		player:setStorageValue(Storage.SoulWar.TeleportAccess, 1)
		npcHandler:say("Then your soul resonates with the portals south of here. Step carefully, and beware Goshnar's taints!", cid)
		npcHandler.topic[cid] = 0
		return true
	elseif lower == "taint" or lower == "taints" then
		SoulWar.checkTaintReset(player, false)
		local taints = SoulWar.getTaintCount(player)
		npcHandler:say(string.format("You currently bear %d/5 Goshnar's taints. Use !checktaint anytime to track which manifestations remain.", taints), cid)
		return true
	elseif lower == "no" or lower == "nao" then
		npcHandler:say("Perhaps another time, wanderer.", cid)
		npcHandler.topic[cid] = 0
		return true
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
