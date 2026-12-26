local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_DRAWBLOOD)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)

function onGetFormulaValues(player, skill, attack, factor)
	local skillTotal = skill * attack
	local levelTotal = player:getLevel() / 4
	return -(((skillTotal * 0.158) + 40) + levelTotal), -(((skillTotal * 0.198) + 65) + levelTotal)
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		local melee = math.max(player:getEffectiveSkillLevel(SKILL_SWORD), player:getEffectiveSkillLevel(SKILL_AXE), player:getEffectiveSkillLevel(SKILL_CLUB))
		local tickDmg = math.floor(70 + (player:getLevel() / 9) + (melee * 0.45))
		if target:isPlayer() then
			tickDmg = math.max(1, math.floor(tickDmg * 0.5))
		end
		local bleed = Condition(CONDITION_BLEEDING)
		bleed:setParameter(CONDITION_PARAM_DELAYED, true)
		bleed:setParameter(CONDITION_PARAM_OWNER, player:getId())
		bleed:addDamage(4, 1500, -tickDmg)
		target:addCondition(bleed)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
