local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local shopModule = ShopModule:new()
npcHandler:addModule(shopModule)

shopModule:addBuyableItem({'folded artefact carpet i'}, 36406, 10000, 1, 'folded artefact carpet i')
shopModule:addBuyableItem({'folded artefact carpet ii'}, 36407, 10000, 1, 'folded artefact carpet ii')
shopModule:addBuyableItem({'folded artefact carpet iii'}, 36408, 10000, 1, 'folded artefact carpet iii')
shopModule:addBuyableItem({'folded artefact carpet iv'}, 36409, 10000, 1, 'folded artefact carpet iv')
shopModule:addBuyableItem({'folded artefact carpet v'}, 36410, 10000, 1, 'folded artefact carpet v')
shopModule:addBuyableItem({'folded artefact carpet vi'}, 36411, 10000, 1, 'folded artefact carpet vi')

npcHandler:addModule(FocusModule:new())
