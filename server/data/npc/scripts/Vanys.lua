local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then
		return false
	end
	local player = Player(cid)
	if not player then
		return false
	end

	local mask = math.max(0, player:getStorageValue(Storage.TheDreamCourts.WardStonesMask))
	local wards = HuntVaults and HuntVaults.countChargedWards(mask) or 0
	local kills = math.max(0, player:getStorageValue(Storage.TheDreamCourts.DreamKills))
	local goal = (HuntVaults and HuntVaults.DREAM_KILL_GOAL) or 50

	if msgcontains(msg, "mission") or msgcontains(msg, "missao") or msgcontains(msg, "quest") or msgcontains(msg, "ward") or msgcontains(msg, "help") or msgcontains(msg, "reward") or msgcontains(msg, "recompensa") then
		if player:getStorageValue(Storage.TheDreamCourts.RewardClaimed) >= 1 then
			npcHandler:say("You have already restored the Summer Court wards and received Lady Alivar's blessing and the Dream Warrior outfit. Thank you, champion!", cid)
			return true
		end

		if player:getStorageValue(Storage.TheDreamCourts.Questline) < 2 then
			player:setStorageValue(Storage.TheDreamCourts.Questline, 2)
		end
		if player:getStorageValue(Storage.TheDreamCourts.SummerCourtAccess) < 1 then
			player:setStorageValue(Storage.TheDreamCourts.SummerCourtAccess, 1)
		end

		if wards >= 3 and kills >= goal then
			local pool = HuntVaults.DREAM_REWARDS
			local rw = pool[math.random(#pool)]
			player:setStorageValue(Storage.TheDreamCourts.RewardClaimed, 1)
			player:setStorageValue(Storage.TheDreamCourts.Questline, 3)
			player:addOutfit(1146, 3)
			player:addOutfit(1147, 3)
			player:addItem(rw.id, 1, true)
			player:addItem(34633, 1, true)
			player:addItem(2152, 50, true)
			player:getPosition():sendMagicEffect(CONST_ME_GIFT_WRAPS)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Congratulations! You completed The Dream Courts (Summer Court), unlocked the full Dream Warrior outfit and received a " .. rw.name .. "!")
			npcHandler:say("Splendid work! The three Ward Stones shine anew and the nightmare vanguard is broken. Accept the full Dream Warrior outfit, a sun fruit, 50 platinum coins and a " .. rw.name .. " in Lady Alivar's name!", cid)
		else
			npcHandler:say({
				"The Nightmare Beast's corruption twists our court! Use your {talisman} on the three Ward Stones (North, East and South of this sanctuary) and slay 50 nightmare invaders here in the Summer Court.",
				string.format("Current progress: Ward Stones charged: %d/3 | Summer Court invaders slain: %d/%d. Return and say {reward} once finished!", wards, math.min(kills, goal), goal)
			}, cid)
		end
	elseif msgcontains(msg, "talisman") then
		if player:getItemCount(34770) >= 1 then
			npcHandler:say("You already have your Dream Talisman. Use it on the North, East and South Ward Stones!", cid)
		else
			player:addItem(34770, 1)
			npcHandler:say("Take this Dream Talisman and channel its light into the three Ward Stones around the Summer Court.", cid)
		end
	elseif msgcontains(msg, "job") or msgcontains(msg, "alivar") then
		npcHandler:say("I am Vanys, herald of Lady Alivar in the Summer Court. Ask me about your {mission} to defend our realm!", cid)
	end
	return true
end

npcHandler:setMessage(MESSAGE_GREET, "Welcome to the Summer Court, |PLAYERNAME|! Myzzi sent word of your arrival. Ask me about your {mission} to restore our Ward Stones!")
npcHandler:setMessage(MESSAGE_FAREWELL, "May the eternal sun watch over you!")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Stay vigilant against the nightmares!")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
