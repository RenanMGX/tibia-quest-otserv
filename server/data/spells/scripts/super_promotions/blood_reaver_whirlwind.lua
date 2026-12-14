local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HITAREA)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetFormulaValues(player, skill, attack, factor)
	local skillTotal = skill * attack
	local levelTotal = player:getLevel() / 4
	return -(((skillTotal * 0.175) + 40) + levelTotal), -(((skillTotal * 0.225) + 70) + levelTotal)
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and target:getHealth() <= math.floor(target:getMaxHealth() * 0.40) then
		local exMin = math.floor((player:getLevel() / 4) + 120)
		local exMax = math.floor((player:getLevel() / 4) + 210)
		doTargetCombatHealth(player:getId(), target, COMBAT_PHYSICALDAMAGE, -exMin, -exMax, CONST_ME_DRAWBLOOD)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
