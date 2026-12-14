dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local carnage = Combat()
carnage:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
carnage:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_DRAWBLOOD)
carnage:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
carnage:setParameter(COMBAT_PARAM_USECHARGES, 1)
carnage:setArea(createCombatArea(AREA_CIRCLE3X3))

local drainCounter = {}

function onGetFormulaValues(player, skill, attack, factor)
	local skillTotal = skill * attack
	local levelTotal = player:getLevel() / 4
	return -(((skillTotal * 0.175) + 45) + levelTotal), -(((skillTotal * 0.22) + 75) + levelTotal)
end
carnage:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	local pid = player:getId()
	local cnt = drainCounter[pid] or 0
	if cnt < 6 then
		drainCounter[pid] = cnt + 1
		player:addHealth(math.floor(75 + (player:getLevel() * 0.15)))
	end
	return true
end
carnage:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

local slam = Combat()
slam:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
slam:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GROUNDSHAKER)
slam:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
slam:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetSlamValues(player, skill, attack, factor)
	local skillTotal = skill * attack
	local levelTotal = player:getLevel() / 4
	return -(((skillTotal * 0.095) + 30) + levelTotal), -(((skillTotal * 0.125) + 50) + levelTotal)
end
slam:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetSlamValues")

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	local pid = creature:getId()
	local pos = creature:getPosition()
	drainCounter[pid] = 0
	local ok = carnage:execute(creature, var)
	drainCounter[pid] = nil
	if not ok then
		return false
	end
	addEvent(function(cid, px, py, pz)
		local p = Player(cid)
		if p and not p:isRemoved() then
			slam:execute(p, Variant(Position(px, py, pz)))
		end
	end, 300, pid, pos.x, pos.y, pos.z)
	return true
end
