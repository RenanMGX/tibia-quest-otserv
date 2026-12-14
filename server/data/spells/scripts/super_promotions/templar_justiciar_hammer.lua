local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYAREA)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_SQUAREWAVE5))

function onGetFormulaValues(player, skill, attack, factor)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local skillTotal = skill * attack
	local levelTotal = player:getLevel() / 4
	local min = (skillTotal * 0.155) + (shieldSkill * 2.5) + levelTotal + 50
	local max = (skillTotal * 0.20) + (shieldSkill * 3.4) + levelTotal + 85
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		local specs = Game.getSpectators(player:getPosition(), false, true, 2, 2, 2, 2)
		local hMin = math.floor(180 + (player:getEffectiveSkillLevel(SKILL_SHIELD) * 1.5))
		local hMax = math.floor(260 + (player:getEffectiveSkillLevel(SKILL_SHIELD) * 2.2))
		for _, ally in ipairs(specs) do
			if ally and ally:isPlayer() then
				doTargetCombatHealth(0, ally, COMBAT_HEALING, hMin, hMax, CONST_ME_MAGIC_GREEN)
			end
		end
	end
	return true
end
