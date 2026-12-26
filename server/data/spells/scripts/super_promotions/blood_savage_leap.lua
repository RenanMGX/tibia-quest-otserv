local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GROUNDSHAKER)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_SHORTWAVE3))

local rushHaste = Condition(CONDITION_HASTE)
rushHaste:setParameter(CONDITION_PARAM_SUBID, 517)
rushHaste:setParameter(CONDITION_PARAM_TICKS, 3500)
rushHaste:setParameter(CONDITION_PARAM_SPEED, 55)
rushHaste:setParameter(CONDITION_PARAM_BUFF_SPELL, true)

function onGetFormulaValues(player, skill, attack, factor)
	local skillTotal = skill * attack
	local levelTotal = player:getLevel() / 4
	return -(((skillTotal * 0.162) + 45) + levelTotal), -(((skillTotal * 0.205) + 75) + levelTotal)
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		player:addCondition(rushHaste)
	end
	return true
end
