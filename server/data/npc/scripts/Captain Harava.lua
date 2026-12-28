local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local function addSail(kw, dest, desc)
	local n = keywordHandler:addKeyword({kw}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Do you seek a passage to " .. desc .. "?"})
	n:addChildKeyword({"yes"}, StdModule.teleport, {npcHandler = npcHandler, destination = dest, cost = 0})
	n:addChildKeyword({"no"}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Safe winds to you.", reset = true})
end
addSail("darashia", Position(33289, 32481, 6), "Darashia")
addSail("venore", Position(32954, 32022, 6), "Venore")
addSail("oramond", Position(33479, 31985, 7), "Oramond")
addSail("krailos", Position(33492, 31712, 6), "Krailos")
addSail("rascacoon", Position(33789, 31386, 7), "Rascacoon (Pirats Island)")
npcHandler:addModule(FocusModule:new())
