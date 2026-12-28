local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

keywordHandler:addKeyword({"danger", "marrow"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "Doctor {Marrow} is held captive inside this palace. Venture to the sanctum depths and stop the entity behind the moonsilver." })
keywordHandler:addKeyword({"moonsilver", "thalassara"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "A fragment of the moon fell upon Thalassara. Its moonsilver feeds an entity born from blind devotion." })
keywordHandler:addKeyword({"forge", "craft"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "Carry any Moonsilver weapon with 3 Moonsilver Ingots or 1 Auric Moon Sigil to the Stellar Moonsilver Altar inside the Sanctum Boss Hub to ascend it!" })
keywordHandler:addKeyword({"outfit"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "If you have collected Scraps of a Radiant Attire, say {basic} (2500 scraps), {insignia} (1250 scraps), or {halo} (1250 scraps) to forge the Illuminated Warrior outfit!" })
keywordHandler:addKeyword({"name"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "Wayland Smythers, in service of science." })
keywordHandler:addKeyword({"job"}, StdModule.say, { npcHandler = npcHandler, onlyFocus = true, text = "I am Doctor Marrow's assistant and chronicler of this moonsilver expedition." })

local function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then
		return false
	end
	local player = Player(cid)
	if not player then
		return false
	end
	local scraps = player:getItemCount(40429)
	if msgcontains(msg, "basic") or msgcontains(msg, "illuminated") then
		if player:hasOutfit(1320, 0) or player:hasOutfit(1321, 0) then
			npcHandler:say("You already wear the Illuminated Warrior attire. Ask for the {insignia} or {halo} addon when you have 1250 more scraps!", cid)
			return true
		end
		if scraps < 2500 then
			npcHandler:say(string.format("You need 2500 Scraps of a Radiant Attire for the base Illuminated Warrior outfit (you carry %d).", scraps), cid)
			return true
		end
		player:removeItem(40429, 2500)
		player:addOutfit(1320)
		player:addOutfit(1321)
		if Storage and Storage.MakeBelieve and Storage.MakeBelieve.IlluminatedOutfit then
			player:setStorageValue(Storage.MakeBelieve.IlluminatedOutfit, 1)
		end
		player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
		npcHandler:say("Splendid! I have tailored your Illuminated Warrior outfit!", cid)
		return true
	elseif msgcontains(msg, "insignia") then
		if player:hasOutfit(1320, 1) and player:hasOutfit(1321, 1) then
			npcHandler:say("You already unlocked the Insignia (Addon 1).", cid)
			return true
		end
		if not (player:hasOutfit(1320, 0) or player:hasOutfit(1321, 0)) then
			npcHandler:say("Unlock the {basic} outfit first with 2500 scraps!", cid)
			return true
		end
		if scraps < 1250 then
			npcHandler:say(string.format("You need 1250 Scraps of a Radiant Attire for the Insignia addon (you carry %d).", scraps), cid)
			return true
		end
		player:removeItem(40429, 1250)
		player:addOutfitAddon(1320, 1)
		player:addOutfitAddon(1321, 1)
		if Storage and Storage.MakeBelieve and Storage.MakeBelieve.IlluminatedAddon1 then
			player:setStorageValue(Storage.MakeBelieve.IlluminatedAddon1, 1)
		end
		player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
		npcHandler:say("The Insignia (Addon 1) is now fastened to your Illuminated Warrior attire!", cid)
		return true
	elseif msgcontains(msg, "halo") then
		if player:hasOutfit(1320, 2) and player:hasOutfit(1321, 2) then
			npcHandler:say("You already unlocked the Halo (Addon 2).", cid)
			return true
		end
		if not (player:hasOutfit(1320, 0) or player:hasOutfit(1321, 0)) then
			npcHandler:say("Unlock the {basic} outfit first with 2500 scraps!", cid)
			return true
		end
		if scraps < 1250 then
			npcHandler:say(string.format("You need 1250 Scraps of a Radiant Attire for the Halo addon (you carry %d).", scraps), cid)
			return true
		end
		player:removeItem(40429, 1250)
		player:addOutfitAddon(1320, 2)
		player:addOutfitAddon(1321, 2)
		if Storage and Storage.MakeBelieve and Storage.MakeBelieve.IlluminatedAddon2 then
			player:setStorageValue(Storage.MakeBelieve.IlluminatedAddon2, 1)
		end
		player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
		npcHandler:say("The radiant Halo (Addon 2) now crowns your Illuminated Warrior attire!", cid)
		return true
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
