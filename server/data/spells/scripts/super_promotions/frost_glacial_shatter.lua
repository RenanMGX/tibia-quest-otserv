local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_CRYSTAL_SHATTER)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 6.8) + 75
	local max = (level / 5) + (maglevel * 10.2) + 120
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local shatterArea = createCombatArea(AREA_CIRCLE2X2)
local shattersFired = 0

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and shattersFired < 3 and SuperPromotions and SuperPromotions.activeMarks then
		local tid = target:getId()
		local m = SuperPromotions.activeMarks[tid]
		if m and m.kind == "crystal" and m.untilTs >= os.time() then
			SuperPromotions.activeMarks[tid] = nil
			shattersFired = shattersFired + 1
			local sMin = math.floor((player:getMagicLevel() * 2.2) + 40)
			local sMax = math.floor((player:getMagicLevel() * 2.7) + 60)
			if target:isPlayer() then
				sMin = math.max(1, math.floor(sMin * 0.5))
				sMax = math.max(1, math.floor(sMax * 0.5))
			end
			local prevGuard = SuperPromotions.procGuard
			SuperPromotions.procGuard = true
			doAreaCombatHealth(player:getId(), COMBAT_ICEDAMAGE, target:getPosition(), shatterArea, -sMin, -sMax, CONST_ME_ICEATTACK)
			SuperPromotions.procGuard = prevGuard
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	shattersFired = 0
	local ok = combat:execute(creature, var)
	shattersFired = 0
	return ok
end
