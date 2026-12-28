local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

keywordHandler:addKeyword({"settlement"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "Salgadora. Or what remains of it, at least. Most of our people {fled} when the creatures came. Fisherfolk, families... gone. I stayed. Someone had to." })
keywordHandler:addKeyword({"fled"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "What you see now is no longer truly ours. The {newcomers} have taken over much of it. Researchers, mercenaries, opportunists." })
keywordHandler:addKeyword({"newcomers"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "They tolerate each other. Barely. At least the fight against the {creatures} unites us all." })
keywordHandler:addKeyword({"creatures"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "We call them moonspawn. They come in waves. Relentless. Mindless. If we falter even once, this place will be {overrun}." })
keywordHandler:addKeyword({"overrun"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "If you intend to involve yourself here, then head to the {south} or the Radiant Skyhold only well prepared." })
keywordHandler:addKeyword({"south"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "The south is where the {fragment} lies. Where the land itself changed. People who go there unprepared rarely return." })
keywordHandler:addKeyword({"fragment"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "That is the largest fragment said to have fallen from the moon. All of the factions here {covet} it." })
keywordHandler:addKeyword({"covet"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "Yet the moonspawn, and the constant distrust and sabotage among the factions, prevent any serious exploration." })
keywordHandler:addKeyword({"name"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "Pocaro. Mayor of Salgadora, for whatever that is still worth." })
keywordHandler:addKeyword({"job"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "I am the mayor of Salgadora. Still in service of our {kingdom}, I guess, and for what that is worth." })
keywordHandler:addKeyword({"kingdom"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = { "This land was known as the Coral Kingdom of Thalassara.", "The capital, Coralmar, stood behind reefs unreachable from the sea until that rock broke off from the moon." } })
keywordHandler:addKeyword({"king", "marinho"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "King Marinho remained in Coralmar. Since the wall was sealed, no word has reached us." })
keywordHandler:addKeyword({"salgadora"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "Six generations of fishermen, and now we are a mining camp with a moon problem." })
keywordHandler:addKeyword({"thalassara"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "The island was quiet before the sky broke. Now everyone with a ship and a shovel calls it theirs." })
keywordHandler:addKeyword({"moonsilver"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "It pays better than fish and it kills faster than the sea. That is all I need to know about it." })
keywordHandler:addKeyword({"moonspawn", "moonspawns"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "Then came the fall. A fragment of the moon struck the south. And with it, the first of the moonspawn appeared." })
keywordHandler:addKeyword({"recifar"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "When that rock fell from the sky, it disrupted the Rionda River. Recifar sank into swamp and was overrun by moonspawn." })
keywordHandler:addKeyword({"marrow"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "The doctor? He came, he took, he vanished. If the cult has him, he earned it." })
npcHandler:addModule(FocusModule:new())
