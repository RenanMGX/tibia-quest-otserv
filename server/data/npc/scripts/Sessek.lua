local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local shopModule = ShopModule:new()
npcHandler:addModule(shopModule)

shopModule:addBuyableItem({'banana'}, 2676, 6, 1, 'banana')
shopModule:addBuyableItem({'coconut'}, 2678, 8, 1, 'coconut')
shopModule:addBuyableItem({'cookie'}, 2687, 2, 1, 'cookie')
shopModule:addBuyableItem({'fish'}, 2667, 5, 1, 'fish')
shopModule:addBuyableItem({'jalapeno pepper'}, 8844, 4, 1, 'jalapeno pepper')
shopModule:addBuyableItem({'mango'}, 5097, 10, 1, 'mango')
shopModule:addBuyableItem({'melon'}, 2682, 12, 1, 'melon')
shopModule:addBuyableItem({'orange'}, 2675, 5, 1, 'orange')
shopModule:addBuyableItem({'peas'}, 12639, 3, 1, 'peas')
shopModule:addBuyableItem({'pineapple'}, 12415, 14, 1, 'pineapple')
shopModule:addBuyableItem({'roll'}, 2690, 2, 1, 'roll')
shopModule:addBuyableItem({'vial of coconut milk'}, 2006, 6, 1, 'vial of coconut milk')
shopModule:addBuyableItem({'vial of fruit juice'}, 2006, 6, 1, 'vial of fruit juice')
shopModule:addBuyableItem({'vial of tea'}, 2006, 6, 1, 'vial of tea')
shopModule:addBuyableItem({'vial of water'}, 2006, 6, 1, 'vial of water')
shopModule:addBuyableItem({'vial of wine'}, 2006, 6, 1, 'vial of wine')

npcHandler:addModule(FocusModule:new())
