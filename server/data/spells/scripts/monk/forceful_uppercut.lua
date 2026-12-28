local hitByCid = {}
local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_BLOW_WHITE or 227)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)

function onGetFormulaValues(player, skill, attack, factor)
	return MonkSystem.calcFistFormula(player, skill, attack, 0.112, 0.142, 28, 44, { levelDiv = 4.5, mlCoeff = 1.6 })
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		hitByCid[player:getId()] = true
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
