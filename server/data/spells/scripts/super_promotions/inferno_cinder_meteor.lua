dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local impact = Combat()
impact:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
impact:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_EXPLOSIONHIT)
impact:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_FIRE)
impact:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 5.2) + 55
	local max = (level / 5) + (maglevel * 7.8) + 90
	return -min, -max
end
impact:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local aftershock = Combat()
aftershock:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
aftershock:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_FIREAREA)
aftershock:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetAftershockValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 3.8) + 40
	local max = (level / 5) + (maglevel * 5.6) + 65
	return -min, -max
end
aftershock:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetAftershockValues")

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	local t = Creature(var:getNumber())
	local cpos = t and t:getPosition() or creature:getPosition()
	if not impact:execute(creature, var) then
		return false
	end
	addEvent(function(cid, px, py, pz)
		local p = Player(cid)
		if p and not p:isRemoved() then
			aftershock:execute(p, Variant(Position(px, py, pz)))
		end
	end, 320, creature:getId(), cpos.x, cpos.y, cpos.z)
	return true
end
