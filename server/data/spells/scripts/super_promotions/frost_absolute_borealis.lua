dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local borealis = Combat()
borealis:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
borealis:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_ICETORNADO)
borealis:setArea(createCombatArea(AREA_CROSS5X5))

local deepChill = Condition(CONDITION_PARALYZE)
deepChill:setParameter(CONDITION_PARAM_TICKS, 4000)
deepChill:setFormula(-0.50, 0, -0.50, 0)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.6) + 85
	local max = (level / 5) + (maglevel * 11.4) + 130
	return -min, -max
end
borealis:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	if target and target:isMonster() and not target:getMaster() then
		target:addCondition(deepChill)
	end
	return true
end
borealis:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

local shatter = Combat()
shatter:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
shatter:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GIANTICE)
shatter:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetShatterValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 4.2) + 45
	local max = (level / 5) + (maglevel * 6.4) + 75
	return -min, -max
end
shatter:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetShatterValues")

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	local pos = creature:getPosition()
	if not borealis:execute(creature, var) then
		return false
	end
	addEvent(function(cid, px, py, pz)
		local p = Player(cid)
		if p and not p:isRemoved() then
			shatter:execute(p, Variant(Position(px, py, pz)))
		end
	end, 350, creature:getId(), pos.x, pos.y, pos.z)
	return true
end
