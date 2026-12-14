local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_FLASHARROW)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)

function onGetFormulaValues(player, skill, attack, factor)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local lvl = player:getLevel() / 4
	local min = (distSkill * 1.65) + (attack * 0.85) + lvl + 40
	local max = (distSkill * 2.15) + (attack * 1.10) + lvl + 65
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	local holyMin = math.floor((player:getLevel() / 6) + (player:getMagicLevel() * 3.6) + 45)
	local holyMax = math.floor((player:getLevel() / 6) + (player:getMagicLevel() * 5.0) + 75)
	doTargetCombatHealth(player:getId(), target, COMBAT_HOLYDAMAGE, -holyMin, -holyMax, CONST_ME_HOLYDAMAGE)
	if SuperPromotions and SuperPromotions.activeMarks then
		SuperPromotions.activeMarks[target:getId()] = { kind = "holy", untilTs = os.time() + 5 }
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
