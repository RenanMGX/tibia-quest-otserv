local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local function addDest(kw, pos, desc)
	local node = keywordHandler:addKeyword({kw}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Do you wish to sail to " .. desc .. "?"})
	node:addChildKeyword({'yes'}, StdModule.teleport, {npcHandler = npcHandler, destination = pos, cost = 0})
	node:addChildKeyword({'no'}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Safe travels, friend.", reset = true})
end

addDest("blue valley", Position(24872, 2274, 7), "Blue Valley, sanctuary of the Monks and Three-Fold Path")
addDest("expeditions", Position(24785, 2245, 7), "the Expedition Nexus Gateway")
addDest("azzilon", Position(33920, 32360, 10), "Azzilon Castle (Lv 250+)")
addDest("podzilla", Position(25055, 2275, 7), "Podzilla & Cradle of Monsters (Lv 250+)")
addDest("candia", Position(25235, 2275, 7), "Candia & Sugar Citadel (Lv 150+)")
addDest("ada", Position(25880, 2275, 7), "Isle of Ada & Roost of the Graveborn")
addDest("moonsilver", Position(26100, 2275, 7), "the Moonsilver Sanctum (Lv 400+)")
addDest("thalassara", Position(34018, 32468, 7), "Salgadora Harbor on Thalassara (Lv 400+)")
addDest("salgadora", Position(34018, 32468, 7), "Salgadora Harbor, gateway to Moonstone Crater & Radiant Skyhold")
addDest("radiant", Position(34018, 32468, 7), "Salgadora Harbor on Thalassara (Lv 400+)")
addDest("thais", Position(32369, 32241, 7), "Thais Temple")

npcHandler:addModule(FocusModule:new())
