-- NPC exclusivo da sala isolada de Trainers de Rookgaard
-- Codificação obrigatória: ISO-8859-1

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid)
	npcHandler:onCreatureAppear(cid)
end

function onCreatureDisappear(cid)
	npcHandler:onCreatureDisappear(cid)
end

function onCreatureSay(cid, type, msg)
	npcHandler:onCreatureSay(cid, type, msg)
end

function onThink()
	npcHandler:onThink()
end

keywordHandler:addKeyword({'training'}, StdModule.say, {
	npcHandler = npcHandler,
	text = "Vendo armas de treinamento básicas (25.000 gold cada, 3.600 cargas / 1h ativa) e comida para seu treino. Diga {trade} para conferir."
})
keywordHandler:addAliasKeyword({'treino'})
keywordHandler:addAliasKeyword({'armas'})

npcHandler:setMessage(MESSAGE_GREET, "Bem-vindo aos Trainers exclusivos de Rookgaard, |PLAYERNAME|! Diga {trade} para comprar armas de {training} básicas ou comida.")
npcHandler:setMessage(MESSAGE_FAREWELL, "Bom treino, |PLAYERNAME|!")
npcHandler:setMessage(MESSAGE_SENDTRADE, "Aqui estão as armas de treinamento básicas (somente Training Monk) e alimentos.")
npcHandler:addModule(FocusModule:new())
