local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local voices = {
	{ text = "Brave adventurers, please hear my plea! The Courts of Summer and Winter need your help!" }
}
npcHandler:addModule(VoiceModule:new(voices))

local function grantDreamAccess(player, cid)
	player:setStorageValue(Storage.TheDreamCourts.Questline, math.max(1, player:getStorageValue(Storage.TheDreamCourts.Questline)))
	player:setStorageValue(Storage.TheDreamCourts.SummerCourtAccess, 1)
	if player:getStorageValue(Storage.TheDreamCourts.TalismanReceived) < 1 or player:getItemCount(34770) < 1 then
		player:addItem(34770, 1)
		player:setStorageValue(Storage.TheDreamCourts.TalismanReceived, 1)
	end
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	npcHandler:say({
		"You are a true hero! Here, take my enchantment and this Dream Talisman so you will be able to pass the portals and charge the Ward Stones.",
		"Step into the shimmering fairy portal just northwest of me - or say {feyrist} - to reach the Summer Court portal in the meadows of Feyrist (Level 250+). Inside the Summer Court, speak with {Vanys}!"
	}, cid)
	npcHandler.topic[cid] = 0
end

local function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then
		return false
	end
	local player = Player(cid)
	if not player then
		return false
	end

	local hasAccess = player:getStorageValue(Storage.TheDreamCourts.SummerCourtAccess) >= 1

	if msgcontains(msg, "good") then
		npcHandler:say("I'm just a mere messenger and I'm here to find brave adventurers that might {help} my friends in this time of need.", cid)
		npcHandler.topic[cid] = 1
	elseif msgcontains(msg, "help") or msgcontains(msg, "ajuda") or msgcontains(msg, "quest") or msgcontains(msg, "mission") or msgcontains(msg, "missao") or msgcontains(msg, "dream") then
		if hasAccess then
			npcHandler:say("You already carry my enchantment! Use the fairy portal northwest of me (or say {feyrist}) to reach the Summer Court portal, and help {Vanys} inside. Say {talisman} if you lost your Dream Talisman.", cid)
			npcHandler.topic[cid] = 0
		else
			npcHandler:say("Lady Alivar of the Summer Court and Lord Cadion of the Winter Court are in need of brave adventurers to avert a great {threat} for the whole world. Will you promise to help us? Say {yes}!", cid)
			npcHandler.topic[cid] = 2
		end
	elseif msgcontains(msg, "threat") then
		npcHandler:say({
			"I know only little and I forget so much. So many things going around my mind!",
			"However, I can grant you access to the {Summer Court} (and tell you about the {entrances}) if you promise to help! Will you help us? Say {yes}!"
		}, cid)
		npcHandler.topic[cid] = 2
	elseif msgcontains(msg, "entrances") or msgcontains(msg, "entrance") or msgcontains(msg, "portal") or msgcontains(msg, "summer") or msgcontains(msg, "court") or msgcontains(msg, "access") or msgcontains(msg, "acesso") then
		if hasAccess then
			npcHandler:say("The portal to the Summer Court lies in the meadows of Feyrist (33449, 32241, 7). You can step into the fairy portal northwest of me or say {feyrist} and I will send you right next to it!", cid)
			npcHandler.topic[cid] = 0
		else
			npcHandler:say("There is an entrance to the hidden Summer Court in the meadows of Feyrist. Promise to help my friends ({yes}) and I will grant you my enchantment and a Dream Talisman to pass the portal!", cid)
			npcHandler.topic[cid] = 2
		end
	elseif (msgcontains(msg, "yes") or msgcontains(msg, "sim")) and npcHandler.topic[cid] == 2 then
		grantDreamAccess(player, cid)
	elseif msgcontains(msg, "feyrist") or msgcontains(msg, "travel") or msgcontains(msg, "passage") then
		if not hasAccess then
			npcHandler:say("First promise to {help} the Courts ({yes}) so I can bless you with my enchantment!", cid)
			npcHandler.topic[cid] = 2
			return true
		end
		npcHandler:say("Do you wish me to transport you to the Summer Court portal in the meadows of Feyrist?", cid)
		npcHandler.topic[cid] = 3
	elseif (msgcontains(msg, "yes") or msgcontains(msg, "sim")) and npcHandler.topic[cid] == 3 then
		npcHandler.topic[cid] = 0
		local dest = Position(33453, 32241, 7)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
	elseif msgcontains(msg, "talisman") then
		if not hasAccess then
			npcHandler:say("Ask me how to {help} first so I can entrust you with the Dream Talisman.", cid)
			return true
		end
		if player:getItemCount(34770) >= 1 then
			npcHandler:say("You already carry a Dream Talisman with you.", cid)
		else
			player:addItem(34770, 1)
			npcHandler:say("Here is a new Dream Talisman. Keep it safe and charge the three Ward Stones inside the Summer Court!", cid)
		end
	elseif msgcontains(msg, "vanys") then
		npcHandler:say("Vanys is the loyal servant of Lady Alivar inside the Summer Court. Speak with him after entering the portal in Feyrist!", cid)
	elseif msgcontains(msg, "no") or msgcontains(msg, "nao") then
		npcHandler:say("Oh, please reconsider soon! Our world's dreams are in peril.", cid)
		npcHandler.topic[cid] = 0
	end
	return true
end

npcHandler:setMessage(MESSAGE_GREET, "Hello adventurer |PLAYERNAME|. It is {good} to see you! Have you come to {help} the Dream Courts?")
npcHandler:setMessage(MESSAGE_FAREWELL, "May pleasant dreams guide your path, |PLAYERNAME|!")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Hurry back, my friends are waiting!")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
