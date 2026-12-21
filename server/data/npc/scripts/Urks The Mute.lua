local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local function addTravelKeyword(keyword, cost, destination)
	local tk = keywordHandler:addKeyword({keyword}, StdModule.say, {npcHandler = npcHandler, text = '<the dwarf shows a paper with |TRAVELCOST|> Travel to ' .. keyword:titleCase() .. '?', cost = cost, discount = 'postman'})
	tk:addChildKeyword({'yes'}, StdModule.travel, {npcHandler = npcHandler, premium = false, text = '<the dwarf nods>', cost = cost, discount = 'postman', destination = destination})
	tk:addChildKeyword({'no'}, StdModule.say, {npcHandler = npcHandler, text = '<the dwarf shrugs>', reset = true})
end

addTravelKeyword('kazordoon', 200, Position(32660, 31957, 15))
addTravelKeyword('cormaya', 200, Position(33311, 31989, 15))
keywordHandler:addKeyword({'passage'}, StdModule.say, {npcHandler = npcHandler, text = 'The dwarf only sails to {Kazordoon} or {Cormaya}.'})
npcHandler:addModule(FocusModule:new())
