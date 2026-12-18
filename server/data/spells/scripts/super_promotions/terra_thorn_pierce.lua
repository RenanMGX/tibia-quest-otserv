local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_EARTHDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_CARNIPHILA)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SMALLEARTH)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 4.6) + 45
	local max = (level / 5) + (maglevel * 6.5) + 75
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		local tickDmg = math.floor(30 + (player:getMagicLevel() * 0.8))
		if target:isPlayer() then
			tickDmg = math.max(1, math.floor(tickDmg * 0.5))
		end
		local poison = Condition(CONDITION_POISON)
		poison:setParameter(CONDITION_PARAM_DELAYED, true)
		poison:setParameter(CONDITION_PARAM_OWNER, player:getId())
		poison:addDamage(4, 1500, -tickDmg)
		target:addCondition(poison)

		local heal = math.floor(90 + (player:getMagicLevel() * 0.9))
		player:addHealth(heal)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
