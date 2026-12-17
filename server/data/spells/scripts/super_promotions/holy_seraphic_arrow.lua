local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SERAPH_BOLT)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)

function onGetFormulaValues(player, skill, attack, factor)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local lvl = player:getLevel() / 4
	local min = (distSkill * 1.55) + (attack * 0.80) + lvl + 35
	local max = (distSkill * 2.05) + (attack * 1.05) + lvl + 60
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	local holyMin = math.floor((player:getLevel() / 6) + (player:getMagicLevel() * 2.8) + 35)
	local holyMax = math.floor((player:getLevel() / 6) + (player:getMagicLevel() * 4.0) + 60)
	if target:isPlayer() then
		holyMin = math.max(1, math.floor(holyMin * 0.5))
		holyMax = math.max(1, math.floor(holyMax * 0.5))
	end
	local prevGuard = SuperPromotions and SuperPromotions.procGuard
	if SuperPromotions then SuperPromotions.procGuard = true end
	doTargetCombatHealth(player:getId(), target, COMBAT_HOLYDAMAGE, -holyMin, -holyMax, CONST_ME_HOLYDAMAGE)
	if SuperPromotions then SuperPromotions.procGuard = prevGuard end
	if SuperPromotions and SuperPromotions.addSeraphSeal then
		SuperPromotions.addSeraphSeal(player, target, 6)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
