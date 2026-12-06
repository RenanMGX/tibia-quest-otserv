-- Onslaught (Fatal) em armas forjadas quando o jogador ataca monstros
function onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	if not ForgeSystem or not ForgeSystem.isEnabled() then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	if not creature or not attacker or not attacker:isPlayer() then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	if primaryType == COMBAT_HEALING then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	local fatalChance = ForgeSystem.getPlayerFatalChance(attacker)
	if fatalChance > 0 and (math.random(1, 1000) <= math.floor(fatalChance * 10)) then
		local mult = ForgeSystem.config.fatalDamageMultiplier
		creature:getPosition():sendMagicEffect(CONST_ME_DRAWBLOOD)
		creature:say("FATAL!", TALKTYPE_MONSTER_SAY)
		return math.floor(primaryDamage * mult), primaryType, math.floor(secondaryDamage * mult), secondaryType
	end

	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
