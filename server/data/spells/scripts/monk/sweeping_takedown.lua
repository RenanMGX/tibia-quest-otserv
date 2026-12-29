local pendingByCid = {}
local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_WHIRLWIND_BLOW_WHITE or 229)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaValues(player, skill, attack, factor)
	local used = pendingByCid[player:getId()] or 0
	return MonkSystem.calcFistFormula(player, skill, attack, 0.092, 0.118, 28, 44, { levelDiv = 4.5, mlCoeff = 1.6, harmonyUsed = used })
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	local cid = player:getId()
	pendingByCid[cid] = MonkSystem.getHarmony(player)
	local ok = combat:execute(creature, variant)
	local used = pendingByCid[cid] or 0
	pendingByCid[cid] = nil
	if ok and used > 0 then
		MonkSystem.consumeHarmony(player)
	end
	return ok
end
