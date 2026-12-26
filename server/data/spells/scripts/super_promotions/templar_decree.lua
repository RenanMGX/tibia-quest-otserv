local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYAREA)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

local slow = Condition(CONDITION_PARALYZE)
slow:setParameter(CONDITION_PARAM_TICKS, 3000)
slow:setFormula(-0.30, 0, -0.30, 0)

function onGetFormulaValues(player, level, maglevel)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local melee = math.max(player:getEffectiveSkillLevel(SKILL_SWORD), player:getEffectiveSkillLevel(SKILL_AXE), player:getEffectiveSkillLevel(SKILL_CLUB))
	local atk = (SuperPromotions and SuperPromotions.getEquippedWeaponAttack) and SuperPromotions.getEquippedWeaponAttack(player) or 40
	local skillTotal = melee * atk
	local min = (level / 4) + (skillTotal * 0.095) + (shieldSkill * 2.4) + 55
	local max = (level / 4) + (skillTotal * 0.122) + (shieldSkill * 3.1) + 85
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target:isMonster() and not target:getMaster() then
		doChallengeCreature(player, target)
		target:addCondition(slow)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player and SuperPromotions and SuperPromotions.pullMonstersToPlayer then
		SuperPromotions.pullMonstersToPlayer(player, 4, 3)
	end
	if not combat:execute(creature, var) then
		return false
	end
	if player and SuperPromotions and SuperPromotions.addClassResource then
		SuperPromotions.addClassResource(player, "fervor", 1, 5, 16000, "Fervor Templário", "holy")
	end
	return true
end
