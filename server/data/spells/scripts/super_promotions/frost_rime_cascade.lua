local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GIANTICE)
combat:setArea(createCombatArea(AREA_BEAM7))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 8.4) + 90
	local max = (level / 5) + (maglevel * 12.6) + 145
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and target:hasCondition(CONDITION_PARALYZE) then
		local sMin = math.floor((player:getLevel() / 8) + (player:getMagicLevel() * 1.4) + 25)
		local sMax = math.floor((player:getLevel() / 8) + (player:getMagicLevel() * 2.1) + 45)
		doTargetCombatHealth(player:getId(), target, COMBAT_ICEDAMAGE, -sMin, -sMax, CONST_ME_ICEATTACK)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
