local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local shopModule = ShopModule:new()
npcHandler:addModule(shopModule)

shopModule:addBuyableItem({'arrow'}, 2544, 3, 1, 'arrow')
shopModule:addBuyableItem({'bolt'}, 2543, 4, 1, 'bolt')
shopModule:addBuyableItem({'bow'}, 2456, 400, 1, 'bow')
shopModule:addBuyableItem({'crossbow'}, 2455, 500, 1, 'crossbow')
shopModule:addBuyableItem({'crystalline arrow'}, 18304, 20, 1, 'crystalline arrow')
shopModule:addBuyableItem({'dragon tapestry'}, 26379, 80, 1, 'dragon tapestry')
shopModule:addBuyableItem({'drill bolt'}, 18436, 12, 1, 'drill bolt')
shopModule:addBuyableItem({'earth arrow'}, 7850, 5, 1, 'earth arrow')
shopModule:addBuyableItem({'envenomed arrow'}, 18437, 12, 1, 'envenomed arrow')
shopModule:addBuyableItem({'flaming arrow'}, 7840, 5, 1, 'flaming arrow')
shopModule:addBuyableItem({'flash arrow'}, 7838, 5, 1, 'flash arrow')
shopModule:addBuyableItem({'onyx arrow'}, 7365, 7, 1, 'onyx arrow')
shopModule:addBuyableItem({'piercing bolt'}, 7363, 5, 1, 'piercing bolt')
shopModule:addBuyableItem({'power bolt'}, 2547, 7, 1, 'power bolt')
shopModule:addBuyableItem({'prismatic bolt'}, 18435, 20, 1, 'prismatic bolt')
shopModule:addBuyableItem({'royal spear'}, 7378, 15, 1, 'royal spear')
shopModule:addBuyableItem({'shiver arrow'}, 7839, 5, 1, 'shiver arrow')
shopModule:addBuyableItem({'sniper arrow'}, 7364, 5, 1, 'sniper arrow')
shopModule:addBuyableItem({'spear'}, 2389, 9, 1, 'spear')
shopModule:addBuyableItem({'tarsal arrow'}, 15648, 6, 1, 'tarsal arrow')
shopModule:addBuyableItem({'throwing star'}, 2399, 42, 1, 'throwing star')
shopModule:addBuyableItem({'vortex bolt'}, 15649, 6, 1, 'vortex bolt')
shopModule:addSellableItem({'bow'}, 2456, 100, 'bow')
shopModule:addSellableItem({'crossbow'}, 2455, 120, 'crossbow')
shopModule:addSellableItem({'skull fetish'}, 24847, 250, 'skull fetish')
shopModule:addSellableItem({'spear'}, 2389, 3, 'spear')

npcHandler:addModule(FocusModule:new())
