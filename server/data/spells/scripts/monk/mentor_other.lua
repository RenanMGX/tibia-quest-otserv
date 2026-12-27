local buff = Condition(CONDITION_ATTRIBUTES)
buff:setParameter(CONDITION_PARAM_SUBID, 594)
buff:setParameter(CONDITION_PARAM_TICKS, 30000)
buff:setParameter(CONDITION_PARAM_SKILL_FIST, 2)
buff:setParameter(CONDITION_PARAM_SKILL_MELEE, 2)
buff:setParameter(CONDITION_PARAM_SKILL_DISTANCE, 2)
buff:setParameter(CONDITION_PARAM_STAT_MAGICPOINTS, 2)

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	local targetName = variant:getString()
	local target = (targetName ~= "" and Player(targetName)) or player:getTarget()
	if not target or not target:isPlayer() or target:getPosition():getDistance(player:getPosition()) > 7 then
		player:sendCancelMessage("Informe ou selecione um jogador aliado próximo.")
		return false
	end
	target:addCondition(buff)
	player:setStorageValue(MonkSystem.STORAGES.MentorTarget, target:getGuid())
	player:setStorageValue(MonkSystem.STORAGES.MentorUntil, os.time() + 30)
	target:getPosition():sendMagicEffect(CONST_ME_SPIRIT_MEND or 232)
	target:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("[Mentor] %s canalizou maestria espiritual em você por 30s.", player:getName()))
	return true
end
