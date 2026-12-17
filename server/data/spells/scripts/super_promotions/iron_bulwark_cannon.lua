local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYAREA)
combat:setArea(createCombatArea(AREA_BEAM5))

local activeCharges = 0

function onGetFormulaValues(player, level, maglevel)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local mult = 1 + (math.min(3, activeCharges) * 0.10)
	local min = ((level / 4) + (distSkill * 2.2) + (shieldSkill * 2.0) + 60) * mult
	local max = ((level / 4) + (distSkill * 2.9) + (shieldSkill * 2.7) + 100) * mult
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	activeCharges = (player and SuperPromotions and SuperPromotions.consumeClassResource)
		and SuperPromotions.consumeClassResource(player, "bastion") or 0
	local ok = combat:execute(creature, var)
	activeCharges = 0
	return ok
end
