local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_IRON_AEGIS)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

local slow = Condition(CONDITION_PARALYZE)
slow:setParameter(CONDITION_PARAM_TICKS, 3000)
slow:setFormula(-0.30, 0, -0.30, 0)

function onGetFormulaValues(player, level, maglevel)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local melee = math.max(player:getEffectiveSkillLevel(SKILL_SWORD), player:getEffectiveSkillLevel(SKILL_AXE), player:getEffectiveSkillLevel(SKILL_CLUB))
	local weap = player:getSlotItem(CONST_SLOT_LEFT)
	local atk = (weap and weap:getType():getAttack() > 0) and weap:getType():getAttack() or 40
	local skillTotal = melee * atk
	local min = (level / 4) + (skillTotal * 0.115) + (shieldSkill * 2.8) + 75
	local max = (level / 4) + (skillTotal * 0.150) + (shieldSkill * 3.6) + 120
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
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650013, os.time() + 5)
		if SuperPromotions and SuperPromotions.pulseTemplarAura then
			SuperPromotions.pulseTemplarAura(player, 3, 4, 140)
		end
	end
	return true
end
