local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_IRON_AEGIS)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetFormulaValues(player, skill, attack, factor)
	local bSkill = (SuperPromotions and SuperPromotions.getIronBastionSkill) and SuperPromotions.getIronBastionSkill(player) or player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local lvl = player:getLevel() / 4
	local min = (bSkill * 2.90) + lvl + 65
	local max = (bSkill * 3.80) + lvl + 100
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target:isMonster() and not target:getMaster() then
		doChallengeCreature(player, target)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player and SuperPromotions and SuperPromotions.pullMonstersToPlayer then
		SuperPromotions.pullMonstersToPlayer(player, 4, 4)
	end
	if not combat:execute(creature, var) then
		return false
	end
	if player then
		player:addMana(140)
		if SuperPromotions and SuperPromotions.addClassResource then
			SuperPromotions.addClassResource(player, "bastion", 1, 4, 15000, "Carga de Bastião", "charge")
		end
	end
	return true
end
