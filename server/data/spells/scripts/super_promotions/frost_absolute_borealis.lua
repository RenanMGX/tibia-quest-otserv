dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local borealis = Combat()
borealis:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
borealis:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_CRYSTAL_SHATTER)
borealis:setArea(createCombatArea(AREA_CROSS5X5))

local deepChill = Condition(CONDITION_PARALYZE)
deepChill:setParameter(CONDITION_PARAM_TICKS, 4000)
deepChill:setFormula(-0.50, 0, -0.50, 0)

function onGetFormulaBorealis(player, level, maglevel)
	local min = (level / 5) + (maglevel * 6.8) + 75
	local max = (level / 5) + (maglevel * 10.2) + 120
	return -min, -max
end
borealis:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaBorealis")

local shatterArea = createCombatArea(AREA_CIRCLE2X2)
local shattersFired = 0

function onTargetBorealis(creature, target)
	local player = creature:getPlayer()
	if target and target:isMonster() and not target:getMaster() then
		target:addCondition(deepChill)
	end
	if player and target and target ~= player and shattersFired < 4 and SuperPromotions and SuperPromotions.activeMarks then
		local tid = target:getId()
		local m = SuperPromotions.activeMarks[tid]
		if m and m.kind == "crystal" and m.untilTs >= os.time() then
			SuperPromotions.activeMarks[tid] = nil
			shattersFired = shattersFired + 1
			local bonus = math.floor((player:getMagicLevel() * 2.4) + 45)
			if target:isPlayer() then bonus = math.max(1, math.floor(bonus * 0.5)) end
			local prevGuard = SuperPromotions.procGuard
			SuperPromotions.procGuard = true
			doAreaCombatHealth(player:getId(), COMBAT_ICEDAMAGE, target:getPosition(), shatterArea, -bonus, -math.floor(bonus * 1.15), CONST_ME_ICEATTACK)
			SuperPromotions.procGuard = prevGuard
		end
	end
	return true
end
borealis:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetBorealis")

local shatter = Combat()
shatter:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
shatter:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GIANTICE)
shatter:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaShatter(player, level, maglevel)
	local min = (level / 5) + (maglevel * 3.6) + 40
	local max = (level / 5) + (maglevel * 5.4) + 70
	return -min, -max
end
shatter:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaShatter")

local function runShatter(playerId, var)
	local player = Player(playerId)
	if player then
		shatter:execute(player, var)
	end
end

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	shattersFired = 0
	if not borealis:execute(creature, var) then
		shattersFired = 0
		return false
	end
	shattersFired = 0
	local player = creature:getPlayer()
	if player then
		addEvent(runShatter, 350, player:getId(), var)
	end
	return true
end
