local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_BASTION_WAVE or CONST_ME_IRON_AEGIS)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)
combat:setParameter(COMBAT_PARAM_DISPEL, CONDITION_PARALYZE)

local condition = Condition(CONDITION_HASTE)
condition:setParameter(CONDITION_PARAM_SUBID, 6)
condition:setParameter(CONDITION_PARAM_TICKS, 15000)
condition:setFormula(0.6, -40, 0.6, -40)
combat:setCondition(condition)

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player and SuperPromotions and SuperPromotions.addClassResource then
		SuperPromotions.addClassResource(player, "bastion", 1, 4, 15000, "Carga de Bastião", "charge")
	end
	return true
end
