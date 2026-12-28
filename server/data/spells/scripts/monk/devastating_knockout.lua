local pendingByCid = {}
local hitByCid = {}
local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_CLAW_WHITE or 228)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)

function onGetFormulaValues(player, skill, attack, factor)
	local used = pendingByCid[player:getId()] or 0
	return MonkSystem.calcFistFormula(player, skill, attack, 0.125, 0.158, 38, 60, { levelDiv = 4.2, mlCoeff = 1.8, harmonyUsed = used })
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
	if not player then return false end
	local cid = player:getId()
	pendingByCid[cid] = MonkSystem.getHarmony(player)
	hitByCid[cid] = nil
	local ok = combat:execute(creature, variant)
	local used = pendingByCid[cid] or 0
	local didHit = hitByCid[cid] == true
	pendingByCid[cid] = nil
	hitByCid[cid] = nil
	if ok and didHit and used > 0 then
		MonkSystem.consumeHarmony(player)
	end
	return ok
end
