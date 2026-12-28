local hitByCid = {}
local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_CLAW_WHITE or 228)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)

function onGetFormulaValues(player, skill, attack, factor)
	return MonkSystem.calcFistFormula(player, skill, attack, 0.088, 0.112, 18, 28, { levelDiv = 5, mlCoeff = 1.3 })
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
