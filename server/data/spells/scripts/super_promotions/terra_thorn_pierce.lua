local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_EARTHDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_CARNIPHILA)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SMALLEARTH)

local poison = Condition(CONDITION_POISON)
poison:setParameter(CONDITION_PARAM_DELAYED, true)
poison:addDamage(4, 1500, -85)
combat:setCondition(poison)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 5.2) + 50
	local max = (level / 5) + (maglevel * 7.2) + 80
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		local heal = math.floor(140 + (player:getMagicLevel() * 1.4))
		player:addHealth(heal)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
