local hitByCid = {}
local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_WHITE_ENERGY_SPARK or 230)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_CIRCLE2X2))

local slow = Condition(CONDITION_PARALYZE)
slow:setParameter(CONDITION_PARAM_TICKS, 2200)
slow:setFormula(-0.22, 0, -0.22, 0)

function onGetFormulaValues(player, skill, attack, factor)
	return MonkSystem.calcFistFormula(player, skill, attack, 0.076, 0.098, 20, 32, { levelDiv = 5, mlCoeff = 1.8 })
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		hitByCid[player:getId()] = true
		if target:isMonster() and not target:getMaster() then
			target:addCondition(slow)
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	local cid = player and player:getId() or 0
	hitByCid[cid] = nil
	local ok = combat:execute(creature, variant)
	local didHit = hitByCid[cid] == true
	hitByCid[cid] = nil
	if ok and didHit and player then
		MonkSystem.addHarmony(player, 1)
	end
	return ok
end
