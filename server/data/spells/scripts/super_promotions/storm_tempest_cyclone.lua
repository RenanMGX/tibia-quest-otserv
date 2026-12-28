local spentByCid = {}
local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_TEMPEST_CYCLONE or 236)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetFormulaValues(player, skill, attack, factor)
	local used = spentByCid[player:getId()] or 0
	return MonkSystem.calcFistFormula(player, skill, attack, 0.148, 0.188, 52, 82, { levelDiv = 3.8, mlCoeff = 2.6, harmonyUsed = used })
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
