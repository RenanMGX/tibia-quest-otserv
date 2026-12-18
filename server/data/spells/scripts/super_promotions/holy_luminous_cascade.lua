local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYAREA)
combat:setArea(createCombatArea(AREA_WAVE4))

function onGetFormulaValues(player, level, maglevel)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local min = (level / 5) + (maglevel * 5.8) + (distSkill * 1.4) + 50
	local max = (level / 5) + (maglevel * 8.2) + (distSkill * 1.8) + 85
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		local heal = math.floor(110 + (player:getMagicLevel() * 3.5))
		player:addHealth(heal)
	end
	return true
end
