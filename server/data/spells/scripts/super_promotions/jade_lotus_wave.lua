local pendingByCid = {}
local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_EARTHDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_LOTUS_WAVE or 243)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_WAVE4))

function onGetFormulaValues(player, skill, attack, factor)
	local used = pendingByCid[player:getId()] or 0
	return MonkSystem.calcFistFormula(player, skill, attack, 0.136, 0.172, 48, 76, { levelDiv = 3.9, mlCoeff = 2.6, harmonyUsed = used })
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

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
		local hBonus = math.floor((140 + player:getMagicLevel() * 4.2 + player:getLevel() * 0.28) * mods.healMult * (1 + used * 0.06))
		player:addHealth(hBonus)
		local specs = Game.getSpectators(player:getPosition(), false, true, 3, 3, 3, 3)
		local party = player:getParty()
		if specs and party then
			for _, ally in ipairs(specs) do
				if ally ~= player and not ally:isRemoved() and ally:getHealth() > 0 and ally:getParty() == party then
					ally:addHealth(math.floor(hBonus * 0.7))
					ally:getPosition():sendMagicEffect(CONST_ME_SPIRIT_MEND or 232)
				end
			end
		end
	end
	return ok
end
