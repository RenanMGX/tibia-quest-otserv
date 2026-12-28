local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_EARTHDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_VERDANT_BLOOM or CONST_ME_SMALLPLANTS)
combat:setArea(createCombatArea(AREA_WAVE4, AREADIAGONAL_WAVE4))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 1.3) + 8
	local max = (level / 5) + (maglevel * 2.2) + 14
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	local ok = combat:execute(creature, var)
	local player = creature:getPlayer()
	if ok and player then
		local heal = math.min(180, math.floor(50 + (player:getMagicLevel() * 0.6)))
		doTargetCombatHealth(0, player, COMBAT_HEALING, heal, heal, CONST_ME_MAGIC_GREEN)
	end
	return ok
end
