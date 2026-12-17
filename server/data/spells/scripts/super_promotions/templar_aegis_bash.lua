local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_BLOCKHIT)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)

function onGetFormulaValues(player, skill, attack, factor)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local skillTotal = skill * attack
	local levelTotal = player:getLevel() / 4
	local min = (skillTotal * 0.115) + (shieldSkill * 2.0) + levelTotal + 35
	local max = (skillTotal * 0.150) + (shieldSkill * 2.7) + levelTotal + 60
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	if target:isMonster() and not target:getMaster() then
		doChallengeCreature(player, target)
	end
	local hMin = math.floor(110 + (player:getEffectiveSkillLevel(SKILL_SHIELD) * 1.2))
	local hMax = math.floor(165 + (player:getEffectiveSkillLevel(SKILL_SHIELD) * 1.6))
	if target:isPlayer() then
		hMin = math.max(1, math.floor(hMin * 0.5))
		hMax = math.max(1, math.floor(hMax * 0.5))
	end
	local prevGuard = SuperPromotions and SuperPromotions.procGuard
	if SuperPromotions then SuperPromotions.procGuard = true end
	doTargetCombatHealth(player:getId(), target, COMBAT_HOLYDAMAGE, -hMin, -hMax, CONST_ME_HOLYDAMAGE)
	if SuperPromotions then SuperPromotions.procGuard = prevGuard end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
