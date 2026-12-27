local spentByCid = {}
local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SPIRIT_MEND or 232)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, 0)
combat:setParameter(COMBAT_PARAM_DISPEL, CONDITION_PARALYZE)

function onGetFormulaValues(player, level, maglevel)
	local mods = MonkSystem.getVirtueModifiers(player)
	local used = spentByCid[player:getId()] or 0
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
	local used = MonkSystem.consumeHarmony(player)
	spentByCid[cid] = used
	local ok = combat:execute(creature, variant)
	if ok then
		local party = player:getParty()
		if party then
			local lowest, lowPct = nil, 1.01
			local members = party:getMembers()
			table.insert(members, party:getLeader())
			local pPos = player:getPosition()
			for _, ally in ipairs(members) do
				if ally and ally ~= player and ally:getPosition():getDistance(pPos) <= 7 then
					local pct = ally:getHealth() / math.max(1, ally:getMaxHealth())
					if pct < lowPct then
						lowest, lowPct = ally, pct
					end
				end
			end
			if lowest then
				local bonus = math.floor(140 + player:getLevel() * 0.35 + player:getMagicLevel() * 3.5 * (1 + used * 0.08))
				lowest:addHealth(bonus)
				lowest:getPosition():sendMagicEffect(CONST_ME_SPIRIT_MEND or 232)
			end
		end
	end
	spentByCid[cid] = nil
	return ok
end
