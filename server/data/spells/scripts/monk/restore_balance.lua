local pendingByCid = {}
local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SPIRIT_MEND or 232)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, 0)
combat:setParameter(COMBAT_PARAM_DISPEL, CONDITION_PARALYZE)

function onGetFormulaValues(player, level, maglevel)
	local mods = MonkSystem.getVirtueModifiers(player)
	local used = pendingByCid[player:getId()] or 0
	local hMult = 1.0 + (used * 0.08)
	local min = ((level / 3.8) + (maglevel * 4.8) + 90) * mods.healMult * hMult
	local max = ((level / 3.4) + (maglevel * 6.0) + 135) * mods.healMult * hMult
	return min, max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	local cid = player:getId()
	local used = MonkSystem.getHarmony(player)
	pendingByCid[cid] = used
	local mods = MonkSystem.getVirtueModifiers(player)
	local ok = combat:execute(creature, variant)
	pendingByCid[cid] = nil
	if ok then
		if used > 0 then
			MonkSystem.consumeHarmony(player)
		end
		local party = player:getParty()
		if party then
			local lowest, lowPct = nil, 1.0
			local members = party:getMembers()
			table.insert(members, party:getLeader())
			local pPos = player:getPosition()
			for _, ally in ipairs(members) do
				if ally and ally ~= player and not ally:isRemoved() and ally:getHealth() > 0 then
					local aPos = ally:getPosition()
					if aPos.z == pPos.z and aPos:getDistance(pPos) <= 7 then
						local pct = ally:getHealth() / math.max(1, ally:getMaxHealth())
						if pct < lowPct then
							lowest, lowPct = ally, pct
						end
					end
				end
			end
			if lowest then
				local bonus = math.floor((140 + player:getLevel() * 0.35 + player:getMagicLevel() * 3.5 * (1 + used * 0.08)) * (mods.healMult or 1.0))
				lowest:addHealth(bonus)
				lowest:getPosition():sendMagicEffect(CONST_ME_SPIRIT_MEND or 232)
			end
		end
	end
	return ok
end
