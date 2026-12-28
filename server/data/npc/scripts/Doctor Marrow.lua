local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

keywordHandler:addKeyword({"capable"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "Now that you have arrived: Welcome to my rather opulent {prison}, my reluctant allies. You may wonder what all of this is about." })
keywordHandler:addKeyword({"prison"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "I suppose I cannot deny that I had a hand in the mess we are currently facing. Let me {explain}." })
keywordHandler:addKeyword({"explain"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "Before that delightful chunk of moonrock graced Thalassara, I acquired {samples} of moonsilver." })
keywordHandler:addKeyword({"samples"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "The properties of moonsilver are extensive. One aspect stood out above all: its {interaction} with the mind." })
keywordHandler:addKeyword({"interaction"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "Moonsilver requires focus and purity of purpose. I found it in the minds of devoted {believers}." })
keywordHandler:addKeyword({"believers"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "So I located a convenient cult, infiltrated it, and became its prophet to guide it toward a useful {purpose}." })
keywordHandler:addKeyword({"purpose"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "When the larger fragment fell upon Thalassara, I led my followers there to harvest moonsilver. What followed was {creation}!" })
keywordHandler:addKeyword({"creation"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "This palace of air, moonsilver and belief you see around you was merely the beginning, until {failure} struck." })
keywordHandler:addKeyword({"failure"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "I miscalculated the devotion of my followers. Their blind certainty gave form to their very own {god}." })
keywordHandler:addKeyword({"god"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "An actual manifestation convinced that all of Tibia belongs to it. Its ambitions are {unpleasant} at best." })
keywordHandler:addKeyword({"unpleasant"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "It has imprisoned me here. If this entity is not stopped, its influence will spread beyond Thalassara. It must be {stopped}." })
keywordHandler:addKeyword({"stopped"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "Confront its most devoted servant, the majordomo Maior Domus, Mimar Haffar, and Phosphorus in the deepest sanctum portals!" })
keywordHandler:addKeyword({"name"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "Doctor Marrow. The name tends to precede me, usually accompanied by unflattering adjectives." })
keywordHandler:addKeyword({"job"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "Science. Unfettered, unapologetic science." })
keywordHandler:addKeyword({"wayland"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "My assistant. A nervous little man with an admirable talent for finding capable people." })
keywordHandler:addKeyword({"moonsilver"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "The most promising material I have ever held, and the single worst decision I have ever made." })
npcHandler:addModule(FocusModule:new())
