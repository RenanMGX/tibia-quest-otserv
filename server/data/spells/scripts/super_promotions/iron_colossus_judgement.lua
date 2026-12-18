local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_IRON_AEGIS)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

local slow = Condition(CONDITION_PARALYZE)
slow:setParameter(CONDITION_PARAM_TICKS, 3500)
slow:setFormula(-0.35, 0, -0.35, 0)

function onGetFormulaValues(player, level, maglevel)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local min = (level / 4) + (distSkill * 2.4) + (shieldSkill * 2.2) + 80
	local max = (level / 4) + (distSkill * 3.2) + (shieldSkill * 3.0) + 130
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	if target and target:isMonster() and not target:getMaster() then
		target:addCondition(slow)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650012, os.time() + 4)
		if SuperPromotions and SuperPromotions.grantBarrier then
			SuperPromotions.grantBarrier(player, math.floor(player:getMaxHealth() * 0.08), 4500)
		end
	end
	return true
end
