dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local eclipse = Combat()
eclipse:setParameter(COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
eclipse:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_VOID_SINGULARITY)
eclipse:setArea(createCombatArea(AREA_CROSS5X5))

local slow = Condition(CONDITION_PARALYZE)
slow:setParameter(CONDITION_PARAM_TICKS, 3500)
slow:setFormula(-0.35, 0, -0.35, 0)

function onGetFormulaEclipse(player, level, maglevel)
	local min = (level / 5) + (maglevel * 6.8) + 75
	local max = (level / 5) + (maglevel * 10.2) + 120
	return -min, -max
end
eclipse:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaEclipse")

function onTargetEclipse(creature, target)
	if target and target:isMonster() and not target:getMaster() then
		target:addCondition(slow)
	end
	return true
end
eclipse:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetEclipse")

local shockwave = Combat()
shockwave:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
shockwave:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_PURPLEENERGY)
shockwave:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaShock(player, level, maglevel)
	local min = (level / 5) + (maglevel * 3.5) + 40
	local max = (level / 5) + (maglevel * 5.2) + 65
	return -min, -max
end
shockwave:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaShock")

local function runShockwave(playerId, var)
	local player = Player(playerId)
	if player then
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
		addEvent(runShockwave, 350, player:getId(), var)
	end
	return true
end
