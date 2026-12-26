local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_AEGIS_RETRIBUTION or CONST_ME_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SMALLHOLY)

function onGetFormulaValues(player, level, maglevel)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local min = (level / 5) + (shieldSkill * 1.4) + 25
	local max = (level / 5) + (shieldSkill * 1.9) + 42
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		if target:isMonster() and not target:getMaster() then
			doChallengeCreature(player, target)
		end
		local tickDmg = target:isPlayer() and -25 or -50
		local cond = Condition(CONDITION_DAZZLED)
		cond:setParameter(CONDITION_PARAM_DELAYED, true)
		cond:setParameter(CONDITION_PARAM_OWNER, player:getId())
		cond:addDamage(12, 2000, tickDmg)
		target:addCondition(cond)
		if SuperPromotions and SuperPromotions.addClassResource then
			SuperPromotions.addClassResource(player, "fervor", 1, 5, 16000, "Fervor Templário", "holy")
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
