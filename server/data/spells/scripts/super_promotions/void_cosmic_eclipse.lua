dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local eclipse = Combat()
eclipse:setParameter(COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
eclipse:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
eclipse:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_VOID_SINGULARITY)
eclipse:setArea(createCombatArea(AREA_CROSS5X5))

local slow = Condition(CONDITION_PARALYZE)
slow:setParameter(CONDITION_PARAM_TICKS, 4000)
slow:setFormula(-0.35, 0, -0.35, 0)
eclipse:setCondition(slow)

function onGetFormulaEclipse(player, level, maglevel)
	local min = (level / 5) + (maglevel * 6.8) + 75
	local max = (level / 5) + (maglevel * 10.2) + 120
	return -min, -max
end
eclipse:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaEclipse")

local shockwave = Combat()
shockwave:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
shockwave:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
shockwave:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_PURPLEENERGY)
shockwave:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaShock(player, level, maglevel)
	local min = (level / 5) + (maglevel * 3.6) + 40
	local max = (level / 5) + (maglevel * 5.4) + 65
	return -min, -max
end
shockwave:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaShock")

local function runShockwave(playerId, var)
	local player = Player(playerId)
	if player and not player:isRemoved() then
		shockwave:execute(player, var)
	end
end

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	if not eclipse:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		addEvent(runShockwave, 300, player:getId(), var)
	end
	return true
end
