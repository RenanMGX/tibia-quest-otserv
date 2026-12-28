local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_CRYSTAL_SHATTER)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 6.8) + 75
	local max = (level / 5) + (maglevel * 10.2) + 120
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local shatterArea = createCombatArea(AREA_CIRCLE2X2)
local shattersByCid = {}

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	local cid = player and player:getId() or 0
	local count = shattersByCid[cid] or 0
	if player and target and target ~= player and count < 4 and SuperPromotions and SuperPromotions.detonateCrystal then
		local stacks = SuperPromotions.detonateCrystal(player, target)
		if stacks > 0 then
			shattersByCid[cid] = count + 1
			local sMin = math.floor((player:getMagicLevel() * (1.8 + 0.6 * stacks)) + 45)
			local sMax = math.floor((player:getMagicLevel() * (2.3 + 0.7 * stacks)) + 65)
			if target:isPlayer() then
				sMin = math.max(1, math.floor(sMin * 0.5))
				sMax = math.max(1, math.floor(sMax * 0.5))
			end
			local prevProc = SuperPromotions.procGuard
			local prevReflect = SuperPromotions.reflectGuard
			SuperPromotions.procGuard = true
			SuperPromotions.reflectGuard = true
			doAreaCombatHealth(cid, COMBAT_ICEDAMAGE, target:getPosition(), shatterArea, -sMin, -sMax, CONST_ME_FROST_NOVA or CONST_ME_ICEATTACK, ORIGIN_SPELL, true)
			SuperPromotions.procGuard = prevProc
			SuperPromotions.reflectGuard = prevReflect
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	local cid = player and player:getId() or 0
	shattersByCid[cid] = 0
	local ok = combat:execute(creature, var)
	local fired = shattersByCid[cid] or 0
	shattersByCid[cid] = nil
	if ok and player and fired > 0 then
		player:addMana(math.min(140, fired * 35))
	end
	return ok
end
