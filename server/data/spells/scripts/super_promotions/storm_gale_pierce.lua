local spentByCid = {}
local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_STORM_PALM or 235)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_BEAM7))

function onGetFormulaValues(player, skill, attack, factor)
	local used = spentByCid[player:getId()] or 0
	local chiBonus = SuperPromotions and SuperPromotions.getClassResource(player, "storm_chi") or 0
	return MonkSystem.calcFistFormula(player, skill, attack, 0.155, 0.198, 56, 90, { levelDiv = 3.7, mlCoeff = 2.8, harmonyUsed = math.min(7, used + math.floor(chiBonus / 2)) })
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	local cid = player:getId()
	spentByCid[cid] = MonkSystem.consumeHarmony(player)
	local chi = SuperPromotions and SuperPromotions.consumeClassResource(player, "storm_chi") or 0
	local ok = combat:execute(creature, variant)
	if ok and chi > 0 then
		player:addMana(math.min(180, chi * 32))
	end
	spentByCid[cid] = nil
	return ok
end
