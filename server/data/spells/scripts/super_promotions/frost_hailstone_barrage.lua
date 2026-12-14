dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local hail = Combat()
hail:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
hail:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_ICETORNADO)
hail:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SMALLICE)
hail:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 5.0) + 55
	local max = (level / 5) + (maglevel * 7.6) + 85
	return -min, -max
end
hail:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local shard = Combat()
shard:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
shard:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GIANTICE)
shard:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetShardValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 3.8) + 40
	local max = (level / 5) + (maglevel * 5.6) + 65
	return -min, -max
end
shard:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetShardValues")

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	local t = Creature(var:getNumber())
	local cpos = t and t:getPosition() or creature:getPosition()
	if not hail:execute(creature, var) then
		return false
	end
	addEvent(function(cid, px, py, pz)
		local p = Player(cid)
		if p and not p:isRemoved() then
			shard:execute(p, Variant(Position(px, py, pz)))
		end
	end, 300, creature:getId(), cpos.x, cpos.y, cpos.z)
	return true
end
