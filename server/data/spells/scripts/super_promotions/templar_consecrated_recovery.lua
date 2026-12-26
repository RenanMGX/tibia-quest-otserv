local DISPEL_TYPES = {
	CONDITION_BLEEDING, CONDITION_POISON, CONDITION_PARALYZE, CONDITION_CURSED
}

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_BLUE)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

function onGetFormulaValues(player, level, maglevel)
	local hpScale = math.min(math.floor(player:getMaxHealth() * 0.08), 950)
	local min = hpScale + (level * 0.45) + (maglevel * 12) + 220
	local max = math.floor(hpScale * 1.18) + (level * 0.58) + (maglevel * 16) + 310
	return min, max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		for i = 1, #DISPEL_TYPES do
			player:removeCondition(DISPEL_TYPES[i])
		end
		player:getPosition():sendMagicEffect(CONST_ME_IRON_AEGIS)
	end
	return true
end
