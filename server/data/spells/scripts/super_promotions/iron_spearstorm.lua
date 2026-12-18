local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HITAREA)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_ROYALSPEAR)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)

function onGetFormulaValues(player, skill, attack, factor)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local levelTotal = player:getLevel() / 4
	local min = (distSkill * 1.40) + (attack * 0.75) + levelTotal + 30
	local max = (distSkill * 1.85) + (attack * 1.00) + levelTotal + 55
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	local holyMin = math.floor((player:getLevel() / 6) + (player:getMagicLevel() * 2.6) + 30)
	local holyMax = math.floor((player:getLevel() / 6) + (player:getMagicLevel() * 3.8) + 55)
	if target:isPlayer() then
		holyMin = math.max(1, math.floor(holyMin * 0.5))
		holyMax = math.max(1, math.floor(holyMax * 0.5))
	end
	local prevGuard = SuperPromotions and SuperPromotions.procGuard
	if SuperPromotions then SuperPromotions.procGuard = true end
	doTargetCombatHealth(player:getId(), target, COMBAT_HOLYDAMAGE, -holyMin, -holyMax, CONST_ME_HOLYDAMAGE)
	if SuperPromotions then SuperPromotions.procGuard = prevGuard end
	player:addHealth(math.floor(85 + (player:getMagicLevel() * 2.2)))
	if SuperPromotions and SuperPromotions.addClassResource then
		SuperPromotions.addClassResource(player, "bastion", 1, 3, 14000, "Carga de Bastiao", "charge")
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
