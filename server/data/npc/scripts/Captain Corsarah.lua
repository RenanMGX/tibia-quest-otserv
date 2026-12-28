local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local function addTravel(kw, pos, cost, label)
	local node = keywordHandler:addKeyword({kw}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Do you seek a passage to " .. label .. " for " .. cost .. " gold?"})
	node:addChildKeyword({"yes"}, StdModule.travel, {npcHandler = npcHandler, premium = false, level = 0, cost = cost, destination = pos})
	node:addChildKeyword({"no"}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "The island keeps you a while longer, then.", reset = true})
end

addTravel("venore", Position(32954, 32022, 6), 200, "Venore")
addTravel("thais", Position(32369, 32241, 7), 200, "Thais")
keywordHandler:addKeyword({"sail", "passage"}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Do you seek a passage to {Venore} or {Thais}?"})
keywordHandler:addKeyword({"name"}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "My name is Captain Corsarah."})
keywordHandler:addKeyword({"job"}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "I'm the captain of this sailing ship."})
keywordHandler:addKeyword({"ship", "route"}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "The ship connects Thalassara and Venore."})
npcHandler:addModule(FocusModule:new())
