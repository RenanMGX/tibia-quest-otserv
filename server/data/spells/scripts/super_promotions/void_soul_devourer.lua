dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_BLACKSMOKE)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_DEATH)
combat:setArea(createCombatArea(AREA_CIRCLE2X2))

local drainTracker = {}

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 8.4) + 90
	local max = (level / 5) + (maglevel * 12.6) + 145
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	local pid = player:getId()
	local c = drainTracker[pid] or 0
	if c < 5 then
		drainTracker[pid] = c + 1
		local restore = math.max(50, math.floor(player:getMaxMana() * 0.02))
		player:addMana(restore)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	local pid = creature:getId()
	drainTracker[pid] = 0
	local ok = combat:execute(creature, var)
	drainTracker[pid] = nil
	return ok
end
