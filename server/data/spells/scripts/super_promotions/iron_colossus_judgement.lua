local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_IRON_AEGIS)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

local slow = Condition(CONDITION_PARALYZE)
slow:setParameter(CONDITION_PARAM_TICKS, 3500)
slow:setFormula(-0.35, 0, -0.35, 0)

function onGetFormulaValues(player, level, maglevel)
	local bSkill = (SuperPromotions and SuperPromotions.getIronBastionSkill) and SuperPromotions.getIronBastionSkill(player) or player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local min = (level / 4) + (bSkill * 3.3) + (distSkill * 1.5) + (maglevel * 5.0) + 110
	local max = (level / 4) + (bSkill * 4.2) + (distSkill * 2.0) + (maglevel * 7.2) + 160
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	if target and target:isMonster() and not target:getMaster() then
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
		player:setStorageValue(650012, os.time() + 5)
		if SuperPromotions then
			if SuperPromotions.grantBarrier then
				SuperPromotions.grantBarrier(player, math.floor(player:getMaxHealth() * 0.09), 5000)
			end
			if SuperPromotions.addClassResource then
				SuperPromotions.addClassResource(player, "bastion", 1, 4, 15000, "Carga de Bastião", "charge")
			end
			if SuperPromotions.sendClassBuffHud then
				SuperPromotions.sendClassBuffHud(player)
			end
		end
	end
	return true
end
