dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local nova = Combat()
nova:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
nova:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_FIREAREA)
nova:setArea(createCombatArea(AREA_CROSS5X5))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.6) + 80
	local max = (level / 5) + (maglevel * 11.4) + 130
	return -min, -max
end
nova:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local flare = Combat()
flare:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
flare:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_EXPLOSIONAREA)
flare:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFlareValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 4.2) + 45
	local max = (level / 5) + (maglevel * 6.4) + 75
	return -min, -max
end
flare:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFlareValues")

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	local pos = creature:getPosition()
	if not nova:execute(creature, var) then
		return false
	end
	addEvent(function(cid, px, py, pz)
		local p = Player(cid)
		if p and not p:isRemoved() then
			flare:execute(p, Variant(Position(px, py, pz)))
		end
	end, 350, creature:getId(), pos.x, pos.y, pos.z)
	return true
end
