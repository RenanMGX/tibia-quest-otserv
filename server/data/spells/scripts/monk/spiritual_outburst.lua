dofile('data/lib/miscellaneous/warPrivate_lib.lua')
local spentByCid = {}
local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_WHITE_ENERGY_SPARK or 230)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_CROSS5X5))

function onGetFormulaValues(player, skill, attack, factor)
	local used = spentByCid[player:getId()] or 0
	return MonkSystem.calcFistFormula(player, skill, attack, 0.118, 0.150, 48, 76, { levelDiv = 4.2, mlCoeff = 2.4, harmonyUsed = used })
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	if player:getStorageValue(warPrivate_UE) > 0 then
		player:sendCancelMessage("Esta magia de área está bloqueada neste War Anti-Entrosa.")
		return false
	end
	local cid = player:getId()
	spentByCid[cid] = MonkSystem.consumeHarmony(player)
	local ok = combat:execute(creature, variant)
	spentByCid[cid] = nil
	return ok
end
