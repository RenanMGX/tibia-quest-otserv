dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local collapse = Combat()
collapse:setParameter(COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
collapse:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MORTAREA)
collapse:setArea(createCombatArea(AREA_CROSS5X5))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.4) + 80
	local max = (level / 5) + (maglevel * 11.2) + 125
	return -min, -max
end
collapse:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local shock = Combat()
shock:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
shock:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_PURPLEENERGY)
shock:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetShockValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 4.2) + 45
	local max = (level / 5) + (maglevel * 6.4) + 75
	return -min, -max
end
shock:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetShockValues")

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	local pos = creature:getPosition()
	if not collapse:execute(creature, var) then
		return false
	end
	addEvent(function(cid, px, py, pz)
		local p = Player(cid)
		if p and not p:isRemoved() then
			shock:execute(p, Variant(Position(px, py, pz)))
		end
	end, 350, creature:getId(), pos.x, pos.y, pos.z)
	return true
end
