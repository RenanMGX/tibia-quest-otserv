local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local function addSail(kw, dest, desc)
	local n = keywordHandler:addKeyword({kw}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Set sail for " .. desc .. "?"})
	n:addChildKeyword({"yes"}, StdModule.teleport, {npcHandler = npcHandler, destination = dest, cost = 0})
	n:addChildKeyword({"no"}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Keep your powder dry.", reset = true})
end
addSail("sail", Position(33901, 31471, 6), "Issavi harbor")
addSail("issavi", Position(33901, 31471, 6), "Issavi harbor")
addSail("thais", Position(32369, 32241, 7), "Thais Temple")
addSail("nexus", Position(24785, 2245, 7), "the Expedition Nexus Hall")
npcHandler:addModule(FocusModule:new())
