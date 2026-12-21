local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then
		return false
	end

	local player = Player(cid)
	if not player then
		return false
	end

	local lowerMsg = string.lower(msg):gsub("Ô", "ô")
	if msgcontains(lowerMsg, "presente") or msgcontains(lowerMsg, "gift") or msgcontains(lowerMsg, "recompensa") then
		if SeasonalEvents then
			local ok, resultMsg = SeasonalEvents.claimDailyGift(player, "new_year")
			if ok then
				npcHandler:say("Feliz Ano Novo! Entreguei sua recompensa diária de Réveillon: " .. resultMsg .. "!", cid)
			else
				npcHandler:say(resultMsg, cid)
			end
		else
			npcHandler:say("O sistema de eventos sazonais não está disponível no momento.", cid)
		end
	elseif msgcontains(lowerMsg, "fogos") or msgcontains(lowerMsg, "fireworks") then
		player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
		player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_BLUE)
		npcHandler:say("Soltando fogos para celebrar! Você também pode comprar mais fogos e itens de festa comigo dizendo {trade}.", cid)
	elseif msgcontains(lowerMsg, "bonus") or msgcontains(lowerMsg, "bônus") or msgcontains(lowerMsg, "xp") then
		npcHandler:say("Durante o Evento de Ano Novo, todos os jogadores do servidor ganham +35% de Experiência extra!", cid)
	end

	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
