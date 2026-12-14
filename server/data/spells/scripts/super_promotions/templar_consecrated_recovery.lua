local DISPEL_TYPES = {
	CONDITION_BLEEDING, CONDITION_POISON, CONDITION_PARALYZE, CONDITION_CURSED
}

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_BLUE)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

function onGetFormulaValues(player, level, maglevel)
	local hpScale = player:getMaxHealth() * 0.14
	local min = hpScale + (level * 0.35) + (maglevel * 12) + 180
	local max = (hpScale * 1.25) + (level * 0.50) + (maglevel * 16) + 280
	return min, max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		for i = 1, #DISPEL_TYPES do
			player:removeCondition(DISPEL_TYPES[i])
		end
		player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
	end
	return combat:execute(creature, var)
end
