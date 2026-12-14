local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_DRAWBLOOD)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)

local bleed = Condition(CONDITION_BLEEDING)
bleed:setParameter(CONDITION_PARAM_DELAYED, true)
bleed:addDamage(4, 1500, -110)
combat:setCondition(bleed)

function onGetFormulaValues(player, skill, attack, factor)
	local skillTotal = skill * attack
	local levelTotal = player:getLevel() / 4
	return -(((skillTotal * 0.165) + 38) + levelTotal), -(((skillTotal * 0.21) + 65) + levelTotal)
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		local heal = math.floor(90 + (player:getLevel() * 0.22))
		player:addHealth(heal)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
