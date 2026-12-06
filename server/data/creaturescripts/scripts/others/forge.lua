function onModalWindow(player, modalWindowId, buttonId, choiceId)
	if not ForgeSystem or modalWindowId ~= ForgeSystem.config.modalId then
		return true
	end

	local btns = ForgeSystem.config.buttons
	if buttonId == btns.close or not choiceId or choiceId <= 0 then
		return true
	end

	local slotMap = ForgeSystem.viewerSlots[player:getGuid()] or {}
	local slotConst = slotMap[choiceId]
	if not slotConst then
		return true
	end

	local useFusion = (buttonId == btns.upgradeFusion)
	local ok, err = ForgeSystem.attemptUpgrade(player, slotConst, useFusion)
	if not ok and err then
		player:sendCancelMessage(err)
	end
	return true
end

-- Ruse (Dodge) em armaduras/escudos forjados quando o jogador recebe dano de monstros
function onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	if not ForgeSystem or not ForgeSystem.isEnabled() then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	if not creature or not creature:isPlayer() or not attacker or not attacker:isMonster() then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	if primaryType == COMBAT_HEALING then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	local dodgeChance = ForgeSystem.getPlayerDodgeChance(creature)
	if dodgeChance > 0 and (math.random(1, 1000) <= math.floor(dodgeChance * 10)) then
		creature:getPosition():sendMagicEffect(CONST_ME_BLOCKHIT)
		creature:say("DODGE!", TALKTYPE_MONSTER_SAY)
		return 0, primaryType, 0, secondaryType
	end

	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
