local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MORTAREA)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SUDDENDEATH)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 4.5) + 45
	local max = (level / 5) + (maglevel * 6.4) + 70
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	player:addMana(45)
	local eMin = math.floor((player:getLevel() / 8) + (player:getMagicLevel() * 1.4) + 20)
	local eMax = math.floor((player:getLevel() / 8) + (player:getMagicLevel() * 2.1) + 35)
	doTargetCombatHealth(player:getId(), target, COMBAT_ENERGYDAMAGE, -eMin, -eMax, CONST_ME_PURPLEENERGY)
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
