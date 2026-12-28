local VOCATION_ALIASES = {
	["none"] = 0, ["rook"] = 0, ["sem vocacao"] = 0,
	["s"] = 1, ["sorc"] = 1, ["sorcerer"] = 1,
	["d"] = 2, ["druid"] = 2,
	["p"] = 3, ["pally"] = 3, ["paladin"] = 3,
	["k"] = 4, ["kina"] = 4, ["knight"] = 4,
	["ms"] = 5, ["master sorcerer"] = 5,
	["ed"] = 6, ["elder druid"] = 6,
	["rp"] = 7, ["royal paladin"] = 7,
	["ek"] = 8, ["elite knight"] = 8,
	["inferno"] = 11, ["inferno sorcerer"] = 11,
	["void"] = 12, ["void sorcerer"] = 12,
	["terra"] = 13, ["terra druid"] = 13,
	["frost"] = 14, ["frost druid"] = 14,
	["holy"] = 15, ["holy paladin"] = 15,
	["iron"] = 16, ["iron paladin"] = 16,
	["blood"] = 17, ["blood knight"] = 17,
	["templar"] = 18, ["templar knight"] = 18,
	["tempest"] = 19, ["tempest sorcerer"] = 19,
	["m"] = 20, ["monk"] = 20, ["monge"] = 20,
	["em"] = 21, ["exalted"] = 21, ["exalted monk"] = 21,
	["sm"] = 22, ["storm"] = 22, ["storm monk"] = 22,
	["jm"] = 23, ["jade"] = 23, ["jade monk"] = 23,
	["others"] = 24, ["theothers"] = 24, ["the others"] = 24
}

local function splitComma(str)
	local out = {}
	for part in tostring(str or ""):gmatch("([^,]+)") do
		out[#out + 1] = string.trim(part)
	end
	return out
end

local function resolveVocation(rawArg)
	local trimmed = string.trim(tostring(rawArg or ""))
	if trimmed == "" then
		return nil
	end
	local asNum = tonumber(trimmed)
	if asNum then
		local voc = Vocation(asNum)
		if voc and voc:getName() ~= "" then
			return voc
		end
		return nil
	end
	local lower = trimmed:lower()
	if VOCATION_ALIASES[lower] ~= nil then
		local voc = Vocation(VOCATION_ALIASES[lower])
		if voc and voc:getName() ~= "" then
			return voc
		end
	end
	local voc = Vocation(trimmed)
	if voc and voc:getName() ~= "" then
		return voc
	end
	for id = 0, 24 do
		local candidate = Vocation(id)
		if candidate and candidate:getName() ~= "" and candidate:getName():lower():find(lower, 1, true) then
			return candidate
		end
	end
	return nil
end


function onSay(player, words, param)
	if not StaffRoles or not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) or not player:getGroup():getAccess() then
		return true
	end

	local parts = splitComma(param)
	if #parts == 0 then
		player:sendCancelMessage("Uso: /setvocation <jogador>, <vocação ou ID> (ou apenas <vocação/ID> para si mesmo)")
		return false
	end

	local target = player
	local vocRaw = parts[1]
	if #parts >= 2 then
		target = Player(parts[1])
		if not target then
			player:sendCancelMessage("Jogador '" .. parts[1] .. "' não encontrado ou offline.")
			return false
		end
		vocRaw = parts[2]
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("Você não tem permissão para alterar a classe deste jogador.")
		return false
	end

	local voc = resolveVocation(vocRaw)
	if not voc or voc:getName() == "" then
		player:sendCancelMessage("Vocação '" .. tostring(vocRaw) .. "' inválida.")
		return false
	end

	local newVocId = voc:getId()
	if newVocId == 24 then
		local tGrp = target:getGroup()
		if not tGrp or not tGrp:getAccess() or tGrp:getId() < 4 then
			player:sendCancelMessage("[Segurança] A classe exclusiva 'The Others' é restrita à Staff (GM/Admin).")
			return false
		end
	end

	local oldVocId = target:getVocation():getId()
	if logCommand then
		logCommand(player, words, param)
	end

	if not target:setVocation(voc, true) then
		player:sendCancelMessage("Não foi possível aplicar a vocação selecionada.")
		return false
	end

	StaffRoles.syncVocationChange(target, oldVocId, newVocId)
	target:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Staff] Classe de %s alterada em tempo real para %s (ID %d).", target:getName(), voc:getName(), newVocId))
	if target ~= player then
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Staff] Sua classe foi alterada em tempo real para %s.", voc:getName()))
	end
	return false
end
