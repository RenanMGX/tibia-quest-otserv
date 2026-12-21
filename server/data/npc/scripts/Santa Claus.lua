local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local bundles = {
	["blue christmas bundle"] = { tokenId = 6527, tokenCount = 10, rewardId = 6508, rewardCount = 1 },
	["green christmas bundle"] = { tokenId = 6527, tokenCount = 10, rewardId = 6509, rewardCount = 1 },
	["red christmas bundle"] = { tokenId = 6527, tokenCount = 10, rewardId = 6507, rewardCount = 1 }
}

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
		return true
	elseif msgcontains(lowerMsg, "bonus") or msgcontains(lowerMsg, "bônus") or msgcontains(lowerMsg, "xp") then
		npcHandler:say("Durante o Evento de Natal, todos os jogadores do servidor ganham +25% de Experiência extra!", cid)
		return true
	end

	for keyword, info in pairs(bundles) do
		if msgcontains(lowerMsg, keyword) then
			if player:getItemCount(info.tokenId) >= info.tokenCount then
				if player:removeItem(info.tokenId, info.tokenCount) then
					player:addItem(info.rewardId, info.rewardCount)
					local tokenName = ItemType(info.tokenId):getName()
					local rewardName = ItemType(info.rewardId):getName()
					npcHandler:say(string.format("Você trocou %dx %s por %dx %s!", info.tokenCount, tokenName, info.rewardCount, rewardName), cid)
				end
			else
				local tokenName = ItemType(info.tokenId):getName()
				npcHandler:say(string.format("Você precisa de %dx %s para fazer esta troca.", info.tokenCount, tokenName), cid)
			end
			return true
		end
	end

	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
