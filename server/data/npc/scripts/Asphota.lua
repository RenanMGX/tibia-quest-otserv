local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local shopModule = ShopModule:new()
npcHandler:addModule(shopModule)

shopModule:addBuyableItem({'basket'}, 1989, 6, 1, 'basket')
shopModule:addBuyableItem({'bottle'}, 2007, 3, 1, 'bottle')
shopModule:addBuyableItem({'bucket'}, 2005, 4, 1, 'bucket')
shopModule:addBuyableItem({'candelabrum'}, 2041, 8, 1, 'candelabrum')
shopModule:addBuyableItem({'candlestick'}, 2047, 2, 1, 'candlestick')
shopModule:addBuyableItem({'closed trap'}, 2578, 280, 1, 'closed trap')
shopModule:addBuyableItem({'crowbar'}, 2416, 260, 1, 'crowbar')
shopModule:addBuyableItem({'fishing rod'}, 2580, 150, 1, 'fishing rod')
shopModule:addBuyableItem({'hand auger'}, 36102, 25, 1, 'hand auger')
shopModule:addBuyableItem({'machete'}, 2420, 35, 1, 'machete')
shopModule:addBuyableItem({'pick'}, 4856, 50, 1, 'pick')
shopModule:addBuyableItem({'rope'}, 2120, 50, 1, 'rope')
shopModule:addBuyableItem({'scroll'}, 1949, 5, 1, 'scroll')
shopModule:addBuyableItem({'scythe'}, 2550, 50, 1, 'scythe')
shopModule:addBuyableItem({'shovel'}, 2554, 50, 1, 'shovel')
shopModule:addBuyableItem({'telescope kit'}, 2582, 70, 1, 'telescope kit')
shopModule:addBuyableItem({'torch'}, 2050, 2, 1, 'torch')
shopModule:addBuyableItem({'watch'}, 2036, 20, 1, 'watch')
shopModule:addBuyableItem({'worm'}, 3976, 1, 1, 'worm')
shopModule:addSellableItem({'closed trap'}, 2578, 75, 'closed trap')
shopModule:addSellableItem({'crowbar'}, 2416, 50, 'crowbar')
shopModule:addSellableItem({'fishing rod'}, 2580, 40, 'fishing rod')
shopModule:addSellableItem({'inkwell'}, 2600, 8, 'inkwell')
shopModule:addSellableItem({'machete'}, 2420, 6, 'machete')
shopModule:addSellableItem({'pick'}, 4856, 15, 'pick')
shopModule:addSellableItem({'rope'}, 2120, 15, 'rope')
shopModule:addSellableItem({'scythe'}, 2550, 10, 'scythe')
shopModule:addSellableItem({'shovel'}, 2554, 8, 'shovel')
shopModule:addSellableItem({'watch'}, 2036, 6, 'watch')
shopModule:addSellableItem({'wooden hammer'}, 2556, 15, 'wooden hammer')

npcHandler:addModule(FocusModule:new())
