local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYAREA)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_WAVE4))

function onGetFormulaValues(player, skill, attack, factor)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local skillTotal = skill * attack
	local levelTotal = player:getLevel() / 4
	local min = (skillTotal * 0.125) + (shieldSkill * 2.0) + levelTotal + 45
	local max = (skillTotal * 0.160) + (shieldSkill * 2.6) + levelTotal + 75
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		local specs = Game.getSpectators(player:getPosition(), false, true, 3, 3, 3, 3)
		local healAmt = math.floor(140 + (player:getLevel() * 0.20))
		local party = player:getParty()
		for _, ally in ipairs(specs) do
			if ally and ally:isPlayer() and (ally == player or (party and ally:getParty() == party)) then
				ally:addHealth(healAmt)
				ally:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
			end
		end
	end
	return true
end
