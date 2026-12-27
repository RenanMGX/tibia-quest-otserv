local spentByCid = {}
local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_WHIRLWIND_BLOW_WHITE or 229)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaValues(player, skill, attack, factor)
	local used = spentByCid[player:getId()] or 0
	return MonkSystem.calcFistFormula(player, skill, attack, 0.092, 0.118, 28, 44, { levelDiv = 4.5, mlCoeff = 1.6, harmonyUsed = used })
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	local cid = player and player:getId() or 0
	spentByCid[cid] = player and MonkSystem.consumeHarmony(player) or 0
	local ok = combat:execute(creature, variant)
	spentByCid[cid] = nil
	return ok
end
