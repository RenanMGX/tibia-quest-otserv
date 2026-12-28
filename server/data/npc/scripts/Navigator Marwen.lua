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

addDest("blue valley", Position(33614, 31494, 7), "Blue Valley, sanctuary of the Monks and Three-Fold Path")
addDest("expeditions", Position(24785, 2245, 7), "the Expedition Nexus Hall")
addDest("azzilon", Position(33885, 32328, 10), "Azzilon Castle & Doomforge (Lv 250+)")
addDest("podzilla", Position(33815, 31995, 7), "Podzilla & The Rootkraken (Lv 250+)")
addDest("candia", Position(28338, 30127, 7), "Candia & Sugar Citadel (Lv 150+)")
addDest("iksupan", Position(33960, 31495, 7), "Iksupan: Mitmah & Ahau (Lv 180+)")
addDest("ingol", Position(33746, 32570, 7), "Ingol: Cradle of Monsters (Lv 200+)")
addDest("nimmersatt", Position(33231, 31072, 13), "Nimmersatt's Breeding Ground (Lv 200+)")
addDest("pirats", Position(33791, 31386, 7), "Rascacoon & Ratmiral Blackwhiskers (Lv 180+)")
addDest("rascacoon", Position(33791, 31386, 7), "Rascacoon & Ratmiral Blackwhiskers (Lv 180+)")
addDest("kilmaresh", Position(33919, 31618, 8), "Kilmaresh & Urmahlullu Sanctum")
addDest("feaster", Position(33772, 31507, 14), "Feaster of Souls: Pale Worm (Lv 250+)")
addDest("ada", Position(33875, 32249, 7), "Isle of Ada & Stag Bastion (Lv 200+)")
addDest("tusks", Position(28901, 30481, 7), "Bloody Tusks & Norcferatu Bastion (Lv 300+)")
addDest("graveborn", Position(28812, 30972, 11), "Graveborn Crypts")
addDest("moonsilver", Position(33805, 32686, 15), "Moonsilver Sanctum & Mimar Haffar (Lv 400+)")
addDest("thalassara", Position(34011, 32476, 6), "Salgadora Harbor on Thalassara (Lv 400+)")
addDest("salgadora", Position(34011, 32476, 6), "Salgadora Harbor, gateway to Moonstone Crater & Radiant Skyhold")
addDest("radiant", Position(34011, 32476, 6), "Salgadora Harbor on Thalassara (Lv 400+)")
addDest("thais", Position(32369, 32241, 7), "Thais Temple")

npcHandler:addModule(FocusModule:new())
