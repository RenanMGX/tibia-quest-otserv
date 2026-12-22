-- /addml jogador, qtd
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
	if targetName == "" then
		player:sendCancelMessage("Uso: /addml jogador, quantidade (1 a 100).")
		return false
	end

	local amount = split[2] and tonumber(split[2]:trim()) or 1
	if not amount or amount < 1 or amount > 100 then
		player:sendCancelMessage("Quantidade inválida. Informe um número entre 1 e 100.")
		return false
	end
	amount = math.floor(amount)

	local target = Player(targetName)
	if not target then
		player:sendCancelMessage("Jogador não encontrado ou offline.")
		return false
	end

	local prevMult = APPLY_SKILL_MULTIPLIER
	APPLY_SKILL_MULTIPLIER = false
	local voc = target:getVocation()
	for _ = 1, amount do
		local nextMl = target:getBaseMagicLevel() + 1
		local reqMana = voc:getRequiredManaSpent(nextMl)
		local curMana = target:getManaSpent()
		if reqMana <= curMana then
			break
		end
		target:addManaSpent(reqMana - curMana)
	end
	APPLY_SKILL_MULTIPLIER = prevMult

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Adicionado +%d de Magic Level para %s (base atual: %d).", amount, target:getName(), target:getBaseMagicLevel()))
	return false
end
