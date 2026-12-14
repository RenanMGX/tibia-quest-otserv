local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_CRITICAL_DAMAGE)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)

function onGetFormulaValues(player, skill, attack, factor)
	local skillTotal = skill * attack
	local levelTotal = player:getLevel() / 4
	return -(((skillTotal * 0.195) + 55) + levelTotal), -(((skillTotal * 0.245) + 90) + levelTotal)
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	local maxHp = math.max(1, target:getMaxHealth())
	local missingRatio = math.max(0, (maxHp - target:getHealth()) / maxHp)
	if missingRatio >= 0.25 then
		local bonus = math.floor((140 + (player:getLevel() * 0.45)) * missingRatio)
		doTargetCombatHealth(player:getId(), target, COMBAT_PHYSICALDAMAGE, -bonus, -math.floor(bonus * 1.25), CONST_ME_DRAWBLOOD)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
