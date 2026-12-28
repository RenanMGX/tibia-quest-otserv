-- The Order of the Falcon (Falcon Bastion & Grand Master Oberon)
-- Real OTServBR map coordinates & mechanics aligned strictly with TibiaWiki BR (11.80)

FalconBastion = FalconBastion or {}

FalconBastion.AID = {
	EDRON_PAGE_CHEST = 63100,
	EDRON_CHALK = 63101,
	EDRON_RITUAL = 63102,
	BASTION_RETURN_PORTAL = 63103,
	ZAO_BOAT_TO_BASTION = 63104,
	BASTION_BOAT_TO_ZAO = 63105,
	BRASS_SHOD_CHEST = 63106,
	FORGE_ANVIL = 63107,
	FIRE_BARRIER = 63108,
	OBERON_LOBBY_TP = 63110,
	BOOK_START = 63111,
	BOOK_END = 63119,
	CRACKED_WALL = 63120,
	SPARKS_EXIT = 63161,
	BASTION_NORTH_BOAT = 63162,
	DOMINUS_BOAT = 63163,
	FROZEN_DRAGON = 63164,
	OBERON_LEVER = 57605
}

FalconBastion.ITEMS = {
	BUCKET = 2005,
	CHALK_FLOOR = 22459,
	PAGE_MYSTIC_BOOK = 33249,
	BUCKET_CHALK = 33256,
	PATCH_FINE_CLOTH = 32518,
	GRANT_OF_ARMS = 32521,
	FALCON_SHIELD = 32421,
	FALCON_ESCUTCHEON = 32422
}

FalconBastion.POS = {
	EDRON_OUTPOST_ENTER = Position(33200, 31763, 1),
	BASTION_ENTRANCE = Position(33357, 31308, 4),
	ZAO_DOCK_ARRIVAL = Position(33326, 31351, 7),
	BASTION_SW_DOCK_ARRIVAL = Position(33346, 31348, 7),
	BASTION_NORTH_DOCK_ARRIVAL = Position(33374, 31310, 7),
	DOMINUS_ISLAND_ARRIVAL = Position(33382, 31292, 7),
	UNDERGROUND_EXIT_Z8 = Position(33308, 31325, 8),
	OBERON_CAVE_Z9 = Position(33329, 31332, 9),
	THAWING_DRAGON_CHAMBER = Position(33361, 31314, 5),
	THAWING_DRAGON_SPAWN = Position(33361, 31315, 5),
	OBERON_ANTEROOM_ENTER = Position(33363, 31342, 9),
	OBERON_ANCHOR = Position(33364, 31317, 9),
	OBERON_ARENA_ENTER = Position(33364, 31322, 9),
	OBERON_EXIT = Position(33297, 31285, 9),
	OBERON_ROOM_CENTER = Position(33364, 31318, 9)
}

FalconBastion.WAITING_POSITIONS = {
	Position(33362, 31344, 9),
	Position(33363, 31344, 9),
	Position(33364, 31344, 9),
	Position(33365, 31344, 9),
	Position(33366, 31344, 9)
}

FalconBastion.DEBATE_PAIRS = {
	{
		prompt = "The world will suffer for its iddle laziness!",
		answers = {
			["are you ever going to fight or do you prefer talking?"] = true,
			["are you ever going to fight or do you prefer talking!"] = true
		}
	},
	{
		prompt = "You appear like a worm among men!",
		answers = {
			["how appropriate, you look like something worms already got the better of!"] = true
		}
	},
	{
		prompt = "People fall at my feet when they see me coming!",
		answers = {
			["even before they smell your breath?"] = true
		}
	},
	{
		prompt = "This will be the end of mortal man!",
		answers = {
			["then let me show you the concept of mortality before it!"] = true
		}
	},
	{
		prompt = "I will remove you from this plane of existence!",
		answers = {
			["too bad you barely exist at all!"] = true,
			["too bad you barely exist at all?"] = true
		}
	},
	{
		prompt = "Dragons will soon rule this world, I am their herald!",
		answers = {
			["excuse me but i still do not get the message!"] = true
		}
	},
	{
		prompt = "The true virtue of chivalry are my belief!",
		answers = {
			["dare strike up a minnesang and you will receive your last accolade!"] = true
		}
	},
	{
		prompt = "I lead the most honourable and formidable following of knights!",
		answers = {
			["then why are we fighting alone right now?"] = true
		}
	},
	{
		prompt = "ULTAH SALID'AR, ESDO LO!",
		answers = {
			["sehwo asimo, tolido esd!"] = true
		}
	}
}

FalconBastion.BOOKS = {
	[1] = {
		title = "The Grand Master of Verbal Debate I",
		text = "The Grand Master of Verbal Debate I\n\nFacing villainy of the utmost caliber, your riposte: \"Are you ever going to fight or do you prefer talking?\""
	},
	[2] = {
		title = "The Grand Master of Verbal Debate II",
		text = "The Grand Master of Verbal Debate II\n\nEnduring a great deal of hubris, your riposte: \"Even before they smell your breath?\""
	},
	[3] = {
		title = "The Grand Master of Verbal Debate III",
		text = "The Grand Master of Verbal Debate III\n\nHaving to endure a great threat, your riposte: \"Too bad you barely exist at all!\""
	},
	[4] = {
		title = "The Grand Master of Verbal Debate IV",
		text = "The Grand Master of Verbal Debate IV\n\nFacing villainy of the utmost caliber, your riposte: \"Are you ever going to fight or do you prefer talking!\""
	},
	[5] = {
		title = "The Grand Master of Verbal Debate V",
		text = "The Grand Master of Verbal Debate V\n\nDealing with a forboding warning, your riposte: \"Excuse me but I still do not get the message!\""
	},
	[6] = {
		title = "The Grand Master of Verbal Debate VI",
		text = "The Grand Master of Verbal Debate VI\n\nBoasting with strong words, your riposte: \"Then why are we fighting alone right now?\""
	},
	[7] = {
		title = "The Grand Master of Verbal Debate VII",
		text = "The Grand Master of Verbal Debate VII\n\nBeing confronted with vile accusations, your riposte: \"How appropriate, you look like something worms already got the better of!\""
	},
	[8] = {
		title = "The Grand Master of Verbal Debate VIII",
		text = "The Grand Master of Verbal Debate VIII\n\nFacing a profound threat, your riposte: \"Then let me show you the concept of mortality before it!\""
	},
	[9] = {
		title = "The Grand Master of Verbal Debate IX",
		text = "The Grand Master of Verbal Debate IX\n\nReceiving a doubtful word of wisdom, your riposte: \"Dare strike up a Minnesang and you will receive your last accolade!\""
	}
}

FalconBastion.CHEST_POSITIONS = {
	{x = 33377, y = 31321, z = 1, idx = 1},
	{x = 33374, y = 31340, z = 4, idx = 2},
	{x = 33366, y = 31323, z = 5, idx = 3},
	{x = 33352, y = 31318, z = 7, idx = 4},
	{x = 33384, y = 31285, z = 7, idx = 5},
	{x = 33324, y = 31268, z = 8, idx = 6},
	{x = 33308, y = 31304, z = 9, idx = 7}
}

FalconBastion.oberonState = FalconBastion.oberonState or nil
FalconBastion.oberonTimeoutEvent = FalconBastion.oberonTimeoutEvent or nil
FalconBastion.thawingCooldown = FalconBastion.thawingCooldown or 0

function FalconBastion.isGameNight()
	local worldTime = getWorldTime()
	local hours = math.floor(worldTime / 60)
	return hours >= 18 or hours < 6
end

function FalconBastion.hasNewFrontier(player)
	if StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(player) then
		return true
	end
	return player:getLevel() >= 250
		or player:getStorageValue(Storage.TheNewFrontier.Questline) >= 28
		or player:getStorageValue(Storage.TheOrderOfTheFalcon.Mission10) >= 1
end

function FalconBastion.isInOberonRoom(pos)
	return pos.z == 9 and pos.x >= 33356 and pos.x <= 33373 and pos.y >= 31312 and pos.y <= 31326
end

function FalconBastion.formatDuration(seconds)
	if seconds <= 0 then
		return "now"
	end
	local h = math.floor(seconds / 3600)
	local m = math.floor((seconds % 3600) / 60)
	return string.format("%dh %dm", h, m)
end

function FalconBastion.countReadBooks(player)
	local count = 0
	for i = 1, 9 do
		if player:getStorageValue(Storage.TheOrderOfTheFalcon.BookBitBase + i) > 0 then
			count = count + 1
		end
	end
	return count
end

function FalconBastion.handleChalkBucket(player, bucketItem, targetPos)
	if not bucketItem or bucketItem:getId() ~= FalconBastion.ITEMS.BUCKET then
		return false
	end
	if bucketItem:getType() ~= 0 then
		player:sendCancelMessage("You need an empty bucket to scoop the fine chalk.")
		return true
	end
	bucketItem:transform(FalconBastion.ITEMS.BUCKET_CHALK)
	targetPos:sendMagicEffect(CONST_ME_POFF)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You fill the empty bucket with the fine chalk scattered on the floor.")
	return true
end

function FalconBastion.initOberon(boss)
	if not boss then
		return
	end
	FalconBastion.oberonState = {
		bossId = boss:getId(),
		healsLeft = 3,
		immune = false,
		activePromptIdx = nil,
		lastRemindAt = 0
	}
end

function FalconBastion.clearOberonRoom(kickPlayers)
	if FalconBastion.oberonTimeoutEvent then
		stopEvent(FalconBastion.oberonTimeoutEvent)
		FalconBastion.oberonTimeoutEvent = nil
	end
	local specs = Game.getSpectators(FalconBastion.POS.OBERON_ROOM_CENTER, false, false, 10, 10, 8, 8)
	for i = 1, #specs do
		local spec = specs[i]
		if spec:isMonster() then
			if globalBosses then
				globalBosses[spec:getId()] = nil
			end
			spec:remove()
		elseif kickPlayers and spec:isPlayer() then
			spec:teleportTo(FalconBastion.POS.OBERON_EXIT)
			FalconBastion.POS.OBERON_EXIT:sendMagicEffect(CONST_ME_TELEPORT)
			spec:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Time has run out. You were transported out of Grand Master Oberon's sanctum.")
		end
	end
	FalconBastion.oberonState = nil
end

function FalconBastion.triggerOberonPhase(boss)
	local state = FalconBastion.oberonState
	if not state or state.bossId ~= boss:getId() or state.healsLeft <= 0 or state.immune then
		return
	end
	state.healsLeft = state.healsLeft - 1
	state.immune = true
	state.lastRemindAt = os.time()
	local idx = math.random(1, #FalconBastion.DEBATE_PAIRS)
	state.activePromptIdx = idx

	local bossPos = boss:getPosition()
	boss:addHealth(boss:getMaxHealth())
	bossPos:sendMagicEffect(CONST_ME_MAGIC_BLUE)
	bossPos:sendMagicEffect(CONST_ME_HOLYAREA)

	local summonName = math.random(1, 2) == 1 and "Falcon Knight" or "Falcon Paladin"
	Game.createMonster(summonName, bossPos, true, false)

	boss:say(FalconBastion.DEBATE_PAIRS[idx].prompt, TALKTYPE_MONSTER_SAY)
end

function FalconBastion.tryDebateAnswer(player, spokenText)
	if not player or not spokenText then
		return false
	end
	if not FalconBastion.isInOberonRoom(player:getPosition()) then
		return false
	end
	local state = FalconBastion.oberonState
	if not state or not state.immune or not state.activePromptIdx then
		return false
	end
	local boss = Monster(state.bossId)
	if not boss then
		return false
	end

	local normalized = spokenText:lower():gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s+", " ")
	local pair = FalconBastion.DEBATE_PAIRS[state.activePromptIdx]
	if pair and pair.answers[normalized] then
		state.immune = false
		state.activePromptIdx = nil
		boss:getPosition():sendMagicEffect(CONST_ME_POFF)
		boss:getPosition():sendMagicEffect(CONST_ME_BLOCKHIT)
		return true
	end
	return false
end
