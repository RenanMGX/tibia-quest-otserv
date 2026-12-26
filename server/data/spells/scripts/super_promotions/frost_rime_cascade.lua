local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_ICEATTACK)
combat:setArea(createCombatArea(AREA_BEAM7))

local slow = Condition(CONDITION_PARALYZE)
slow:setParameter(CONDITION_PARAM_TICKS, 3500)
slow:setFormula(-0.35, 0, -0.35, 0)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.4) + 80
	local max = (level / 5) + (maglevel * 11.0) + 130
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		if target:isMonster() and not target:getMaster() then
			target:addCondition(slow)
		end
		if SuperPromotions and SuperPromotions.addCrystalStack then
			SuperPromotions.addCrystalStack(player, target, 2, 6)
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
