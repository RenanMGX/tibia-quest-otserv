local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

keywordHandler:addKeyword({"name"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "Omar." })
keywordHandler:addKeyword({"job"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "I came for the moonsilver like everyone else. I am still here, which is more than most can say." })
keywordHandler:addKeyword({"salgadora"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "What is left of it. The mayor holds it together, more or less." })
keywordHandler:addKeyword({"moonspawn", "moonspawns"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "They come from the wastes east of here. They were not there before the sky broke." })
keywordHandler:addKeyword({"moonsilver"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "Everyone wants it. Nobody agrees on who it belongs to." })
npcHandler:addModule(FocusModule:new())
