-- /addskill jogador, skill, [qtd]  ou atalhos /addfist, /addclub, /addsword, /addaxe, /adddist, /addshield, /addfish
local SKILL_ALIASES = {
	fist = { id = SKILL_FIST, label = "Fist Fighting" },
	club = { id = SKILL_CLUB, label = "Club Fighting" },
	sword = { id = SKILL_SWORD, label = "Sword Fighting" },
	axe = { id = SKILL_AXE, label = "Axe Fighting" },
	dist = { id = SKILL_DISTANCE, label = "Distance Fighting" },
	distance = { id = SKILL_DISTANCE, label = "Distance Fighting" },
	shield = { id = SKILL_SHIELD, label = "Shielding" },
	shielding = { id = SKILL_SHIELD, label = "Shielding" },
	fish = { id = SKILL_FISHING, label = "Fishing" },
	fishing = { id = SKILL_FISHING, label = "Fishing" },
}

local WORD_TO_SKILL = {
	["/addfist"] = "fist",
	["/addclub"] = "club",
	["/addsword"] = "sword",
	["/addaxe"] = "axe",
	["/adddist"] = "distance",
	["/addshield"] = "shielding",
	["/addfish"] = "fishing",
}

local function getExpForLevel(level)
	level = level - 1
	return ((50 * level * level * level) - (150 * level * level) + (400 * level)) / 3
end

function onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end

	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return false
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local split = param:split(",")
	local targetName = split[1] and split[1]:trim() or ""
	local shortcutSkill = WORD_TO_SKILL[words:lower()]
	local skillName, count

	if shortcutSkill then
		if targetName == "" then
			player:sendCancelMessage("Uso: " .. words .. " jogador, quantidade (1 a 200).")
			return false
		end
		skillName = shortcutSkill
		count = split[2] and tonumber(split[2]:trim()) or 1
	else
		skillName = split[2] and split[2]:trim():lower() or ""
		if targetName == "" or skillName == "" then
			player:sendCancelMessage("Uso: /addskill jogador, skill (fist/club/sword/axe/dist/shield/fish/ml/level), [qtd].")
			return false
		end
		count = split[3] and tonumber(split[3]:trim()) or 1
	end

	if not count or count < 1 or count > 200 then
		player:sendCancelMessage("Quantidade inválida. Informe um número entre 1 e 200.")
		return false
	end
	count = math.floor(count)

	local target = Player(targetName)
	if not target then
		player:sendCancelMessage("Jogador não encontrado ou offline.")
		return false
	end

	local prevMult = APPLY_SKILL_MULTIPLIER
	APPLY_SKILL_MULTIPLIER = false
	local voc = target:getVocation()

	if skillName == "level" or skillName == "lvl" or skillName == "exp" then
		for _ = 1, count do
			target:addExperience(getExpForLevel(target:getLevel() + 1) - target:getExperience(), false)
		end
		APPLY_SKILL_MULTIPLIER = prevMult
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Adicionado +%d Level para %s (atual: %d).", count, target:getName(), target:getLevel()))
		return false
	end

	if skillName == "magic" or skillName == "ml" or skillName == "magiclevel" then
		for _ = 1, count do
			local reqMana = voc:getRequiredManaSpent(target:getBaseMagicLevel() + 1)
			local curMana = target:getManaSpent()
			if reqMana <= curMana then
				break
			end
			target:addManaSpent(reqMana - curMana)
		end
		APPLY_SKILL_MULTIPLIER = prevMult
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Adicionado +%d Magic Level para %s (base atual: %d).", count, target:getName(), target:getBaseMagicLevel()))
		return false
	end

	local info = SKILL_ALIASES[skillName]
	if not info then
		APPLY_SKILL_MULTIPLIER = prevMult
		player:sendCancelMessage("Skill inválida. Use: fist, club, sword, axe, dist, shield, fish, ml ou level.")
		return false
	end

	local skillId = info.id
	for _ = 1, count do
		local nextLvl = target:getSkillLevel(skillId) + 1
		local reqTries = voc:getRequiredSkillTries(skillId, nextLvl)
		local curTries = target:getSkillTries(skillId)
		if reqTries <= curTries then
			break
		end
		target:addSkillTries(skillId, reqTries - curTries)
	end
	APPLY_SKILL_MULTIPLIER = prevMult

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Adicionado +%d de %s para %s (base atual: %d).", count, info.label, target:getName(), target:getSkillLevel(skillId)))
	return false
end
