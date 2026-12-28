local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_THUNDER_KICK or 237)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)

local stagger = Condition(CONDITION_PARALYZE)
stagger:setParameter(CONDITION_PARAM_TICKS, 2200)
stagger:setFormula(-0.28, 0, -0.28, 0)

function onGetFormulaValues(player, skill, attack, factor)
	return MonkSystem.calcFistFormula(player, skill, attack, 0.172, 0.215, 65, 98, { levelDiv = 3.6, mlCoeff = 2.8 })
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		MonkSystem.addHarmony(player, 2)
		if target:isMonster() and not target:getMaster() then
			target:addCondition(stagger)
		end
		if SuperPromotions and SuperPromotions.safeSecondaryCombat then
			local bonus = math.floor(60 + player:getEffectiveSkillLevel(SKILL_FIST) * 1.45 + player:getMagicLevel() * 1.2)
			SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_ENERGYDAMAGE, bonus, math.floor(bonus * 1.2), CONST_ME_STORM_PALM or 235, true)
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, variant)
	return combat:execute(creature, variant)
end
