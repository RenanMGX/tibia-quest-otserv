local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HITAREA)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_ROYALSPEAR)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)

function onGetFormulaValues(player, skill, attack, factor)
	local bSkill = (SuperPromotions and SuperPromotions.getIronBastionSkill) and SuperPromotions.getIronBastionSkill(player) or player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local weapAtk = (SuperPromotions and SuperPromotions.getEquippedWeaponAttack) and SuperPromotions.getEquippedWeaponAttack(player) or math.max(35, attack or 0)
	local levelTotal = player:getLevel() / 4
	local min = (bSkill * 2.20) + (weapAtk * 1.40) + levelTotal + 50
	local max = (bSkill * 2.90) + (weapAtk * 1.90) + levelTotal + 80
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	local holyMin = math.floor((player:getLevel() / 5) + (player:getMagicLevel() * 6.5) + 120)
	local holyMax = math.floor((player:getLevel() / 5) + (player:getMagicLevel() * 9.0) + 180)
	if SuperPromotions and SuperPromotions.safeSecondaryCombat then
		SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_HOLYDAMAGE, holyMin, holyMax, CONST_ME_HOLYDAMAGE, true)
	end
	player:addHealth(math.floor(105 + (player:getMagicLevel() * 2.5)))
	if SuperPromotions and SuperPromotions.addClassResource then
		SuperPromotions.addClassResource(player, "bastion", 1, 4, 15000, "Carga de Bastião", "charge")
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
