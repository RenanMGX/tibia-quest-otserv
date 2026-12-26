local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYAREA)
combat:setArea(createCombatArea(AREA_BEAM5))

local activeChargesByCid = {}

function onGetFormulaValues(player, level, maglevel)
	local bSkill = (SuperPromotions and SuperPromotions.getIronBastionSkill) and SuperPromotions.getIronBastionSkill(player) or player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local stacks = math.min(4, activeChargesByCid[player:getId()] or 0)
	local mult = 1 + (stacks * 0.12)
	local min = ((level / 4) + (bSkill * 3.1) + (distSkill * 1.4) + (maglevel * 4.5) + 95) * mult
	local max = ((level / 4) + (bSkill * 4.0) + (distSkill * 1.8) + (maglevel * 6.5) + 145) * mult
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	local cid = player and player:getId() or 0
	local stacks = (player and SuperPromotions and SuperPromotions.consumeClassResource)
		and SuperPromotions.consumeClassResource(player, "bastion") or 0
	activeChargesByCid[cid] = stacks
	local ok = combat:execute(creature, var)
	activeChargesByCid[cid] = nil
	return ok
end
