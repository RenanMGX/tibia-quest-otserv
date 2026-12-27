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
			"Abaixo estão o Terraço de {Archon}, o Salão dos Guardiões e a Sala de Estudos. Aqui catalogamos os Tomos da Ressonância. Acima ficam a Câmara Cristalina, o Sanctum Real e o {Observatório} Celeste.",
			cid
		)
		return true
	elseif msgcontains(m, "archon") then
		npcHandler:say(
			"Archon Aurelius ergueu esta torre em Thais para abrigar quem ousa transcender as quatro vocações clássicas em nove linhagens supremas.",
			cid
		)
		return true
	elseif msgcontains(m, "classes") or msgcontains(m, "linhagens") or msgcontains(m, "super") then
		npcHandler:say(
			"Stormcaster e Pyromancer nascem dos Sorcerers; Archdruid e Plagueweaver dos Druids; Shadow Marksman e Tempest Ranger dos Paladins; Templar, Berserker e Aegis Guard dos Knights.",
			cid
		)
		return true
	elseif msgcontains(m, "poderes") or msgcontains(m, "ocultos") or msgcontains(m, "despertar") or msgcontains(m, "primordial") then
		npcHandler:say(
			"Ao ascender à Super Classe, relíquias comuns despertam em sintonização inicial. Já os equipamentos lendários de Nível 300+ exigem Nível 800+ e a prova do {Despertar Primordial} junto a Archon Aurelius!",
			cid
		)
		return true
	elseif msgcontains(m, "observatorio") or msgcontains(m, "centelha") then
		npcHandler:say(
			"No topo a céu aberto fica o grande telescópio de latão e uma inofensiva {Centelha Astral} que contempla as estrelas sobre Thais.",
			cid
		)
		return true
	end
	return true
end

npcHandler:setMessage(MESSAGE_GREET, "Silêncio e sabedoria, |PLAYERNAME|. Sou Lyra, cronista da {torre}. Deseja saber sobre os {andares}, as {linhagens} ou o {Despertar Primordial}?")
npcHandler:setMessage(MESSAGE_FAREWELL, "Que cada página lida ilumine seu caminho.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Os tomos continuam abertos quando quiser voltar.")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
