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
			local ok, resultMsg = SeasonalEvents.claimDailyGift(player, "christmas")
			if ok then
				npcHandler:say("Ho Ho Ho! Entreguei seu presente diário de Natal: " .. resultMsg .. "!", cid)
			else
				npcHandler:say(resultMsg, cid)
			end
		else
			npcHandler:say("O sistema de eventos sazonais não está disponível no momento.", cid)
		end
	elseif msgcontains(lowerMsg, "bonus") or msgcontains(lowerMsg, "bônus") or msgcontains(lowerMsg, "xp") then
		npcHandler:say("Durante o Evento de Natal, todos os jogadores do servidor ganham +25% de Experiência extra!", cid)
	end

	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
