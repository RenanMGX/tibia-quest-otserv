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
function onThink() npcHandler:onThink() end

local function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then
		return false
	end
	local m = normalizeMsg(msg)
	if msgcontains(m, "torre") or msgcontains(m, "andares") then
		npcHandler:say(
			"Subindo a escada de mármore está o Terraço de {Archon Aurelius}. Acima dele erguem-se cinco câmaras sagradas - das Linhagens ao Sanctum - culminando no Observatório Celeste no topo.",
			cid
		)
		return true
	elseif msgcontains(m, "archon") or msgcontains(m, "missao") or msgcontains(m, "ascensao") then
		npcHandler:say(
			"Archon Aurelius aguarda no 1º andar, logo após a porta dourada do terraço. Fale com ele se busca a {Super Promotion} ou o {Despertar Primordial}.",
			cid
		)
		return true
	elseif msgcontains(m, "guardiao") or msgcontains(m, "sentinela") or msgcontains(m, "marmore") then
		npcHandler:say(
			"Fui forjado em mármore arcano para zelar pela paz deste pórtico. Nenhuma hostilidade atravessa estes pilares.",
			cid
		)
		return true
	end
	return true
end

npcHandler:setMessage(MESSAGE_GREET, "Saudações, viajante |PLAYERNAME|. Bem-vindo à {Torre} da Ascensão. {Archon Aurelius} aguarda logo acima desta escadaria.")
npcHandler:setMessage(MESSAGE_FAREWELL, "Que sua jornada pelos 9 Caminhos seja firme.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Mantenha a serenidade nos degraus da Ascensão.")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
