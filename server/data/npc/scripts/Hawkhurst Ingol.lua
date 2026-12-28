local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local function addSail(kw, dest, desc)
	local n = keywordHandler:addKeyword({kw}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Ye want passage to " .. desc .. "?"})
	n:addChildKeyword({"yes"}, StdModule.teleport, {npcHandler = npcHandler, destination = dest, cost = 0})
	n:addChildKeyword({"no"}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Stay sharp on Ingol then.", reset = true})
end
addSail("passage", Position(33356, 31983, 7), "Cormaya")
addSail("cormaya", Position(33356, 31983, 7), "Cormaya")
addSail("nexus", Position(24785, 2245, 7), "the Expedition Nexus Hall")
npcHandler:addModule(FocusModule:new())
