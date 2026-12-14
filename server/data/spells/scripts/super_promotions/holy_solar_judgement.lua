dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local barrage = Combat()
barrage:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
barrage:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYAREA)
barrage:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaValues(player, level, maglevel)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local min = (level / 5) + (maglevel * 5.8) + (distSkill * 1.6) + 60
	local max = (level / 5) + (maglevel * 8.2) + (distSkill * 2.1) + 95
	return -min, -max
end
barrage:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local burst = Combat()
burst:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
burst:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYDAMAGE)
burst:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetBurstValues(player, level, maglevel)
	local distSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local min = (level / 5) + (maglevel * 3.2) + (distSkill * 0.9) + 35
	local max = (level / 5) + (maglevel * 4.8) + (distSkill * 1.3) + 55
	return -min, -max
end
burst:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetBurstValues")

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	local pos = creature:getPosition()
	if not barrage:execute(creature, var) then
		return false
	end
	addEvent(function(cid, px, py, pz)
		local p = Player(cid)
		if p and not p:isRemoved() then
			burst:execute(p, Variant(Position(px, py, pz)))
		end
	end, 280, creature:getId(), pos.x, pos.y, pos.z)
	return true
end
