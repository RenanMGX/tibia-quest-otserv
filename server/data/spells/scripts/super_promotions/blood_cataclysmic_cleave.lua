local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_CRIMSON_REND)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetFormulaValues(player, skill, attack, factor)
	local skillTotal = skill * attack
	local levelTotal = player:getLevel() / 4
	return -(((skillTotal * 0.165) + 45) + levelTotal), -(((skillTotal * 0.210) + 75) + levelTotal)
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	local isLow = (target:getHealth() / math.max(1, target:getMaxHealth())) <= 0.40
	if target:hasCondition(CONDITION_BLEEDING) or isLow then
		local melee = math.max(player:getEffectiveSkillLevel(SKILL_SWORD), player:getEffectiveSkillLevel(SKILL_AXE), player:getEffectiveSkillLevel(SKILL_CLUB))
		local burst = math.floor((melee * 2.1) + 55)
		if SuperPromotions and SuperPromotions.safeSecondaryCombat then
			SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_PHYSICALDAMAGE, burst, math.floor(burst * 1.18), CONST_ME_DRAWBLOOD, true)
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if not combat:execute(creature, var) then
		return false
	end
	if player and SuperPromotions and SuperPromotions.consumeHpSacrifice then
		SuperPromotions.consumeHpSacrifice(player, 4, 25)
	end
	return true
end
