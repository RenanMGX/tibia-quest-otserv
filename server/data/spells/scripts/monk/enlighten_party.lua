local condition = Condition(CONDITION_ATTRIBUTES)
condition:setParameter(CONDITION_PARAM_SUBID, 593)
condition:setParameter(CONDITION_PARAM_TICKS, 2 * 60 * 1000)
condition:setParameter(CONDITION_PARAM_SKILL_FIST, 2)
condition:setParameter(CONDITION_PARAM_STAT_MAGICPOINTS, 1)

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	local pPos = player:getPosition()
	pPos:sendMagicEffect(CONST_ME_SPIRIT_MEND or 232)
	player:addCondition(condition)
	local party = player:getParty()
	if party then
		local members = party:getMembers()
		table.insert(members, party:getLeader())
		for _, ally in ipairs(members) do
			if ally and ally ~= player and not ally:isRemoved() and ally:getHealth() > 0 then
				local aPos = ally:getPosition()
				if aPos.z == pPos.z and aPos:getDistance(pPos) <= 7 then
					ally:addCondition(condition)
					aPos:sendMagicEffect(CONST_ME_SPIRIT_MEND or 232)
				end
			end
		end
	end
	return true
end
