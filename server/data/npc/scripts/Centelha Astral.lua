local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end

local ACCENT_MAP = {
	["\225"] = "a", ["\224"] = "a", ["\226"] = "a", ["\227"] = "a",
	["\233"] = "e", ["\234"] = "e", ["\237"] = "i", ["\243"] = "o",
	["\244"] = "o", ["\245"] = "o", ["\250"] = "u", ["\231"] = "c",
	["\193"] = "a", ["\192"] = "a", ["\194"] = "a", ["\195"] = "a",
	["\201"] = "e", ["\202"] = "e", ["\205"] = "i", ["\211"] = "o",
	["\212"] = "o", ["\213"] = "o", ["\218"] = "u", ["\199"] = "c"
}

local function normalizeMsg(msg)
	local s = string.lower(tostring(msg or ""))
	return (s:gsub("[\192-\255]", function(ch)
		return ACCENT_MAP[ch] or ch
	end))
end
local lastSpark = 0
function onThink()
	npcHandler:onThink()
	local now = os.time()
	if now - lastSpark >= 8 then
		lastSpark = now
		local npc = Npc()
		if npc then
			npc:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
		end
	end
end

local function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then
		return false
	end
	local m = normalizeMsg(msg)
	if msgcontains(m, "estrelas") or msgcontains(m, "ceu") or msgcontains(m, "telescopio") then
		npcHandler:say(
			"~* O telescópio aponta para a constelação dos Nove Guardiões. Mesmo as estrelas mais distantes respondem ao Despertar Primordial. *~",
			cid
		)
		return true
	elseif msgcontains(m, "primordial") or msgcontains(m, "despertar") or msgcontains(m, "archon") then
		npcHandler:say(
			"~* Apenas quem sustenta o corpo no Nível 800+ e vence o próprio reflexo no Santuário de Archon ouve o canto das relíquias 300+. *~",
			cid
		)
		return true
	end
	npcHandler:say("~* A brisa estelar de Thais brilha em paz neste observatório. *~", cid)
	return true
end

npcHandler:setMessage(MESSAGE_GREET, "~* Uma luz azulada vibra suavemente ao redor do telescópio, |PLAYERNAME|. Deseja contemplar as {estrelas} ou o {Despertar} Primordial? *~")
npcHandler:setMessage(MESSAGE_FAREWELL, "~* Que a luz das alturas guie seus passos. *~")
npcHandler:setMessage(MESSAGE_WALKAWAY, "~* A centelha retorna ao silêncio estelar. *~")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
