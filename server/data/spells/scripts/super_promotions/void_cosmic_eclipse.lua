dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local eclipse = Combat()
eclipse:setParameter(COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
eclipse:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
eclipse:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_VOID_SINGULARITY)
eclipse:setArea(createCombatArea(AREA_CROSS5X5))

local slowMob = Condition(CONDITION_PARALYZE)
slowMob:setParameter(CONDITION_PARAM_TICKS, 4000)
slowMob:setFormula(-0.35, 0, -0.35, 0)

local slowPvp = Condition(CONDITION_PARALYZE)
slowPvp:setParameter(CONDITION_PARAM_TICKS, 2500)
slowPvp:setFormula(-0.25, 0, -0.25, 0)

function onGetFormulaEclipse(player, level, maglevel)
	local min = (level / 5) + (maglevel * 6.8) + 75
	local max = (level / 5) + (maglevel * 10.2) + 120
	return -min, -max
end
eclipse:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaEclipse")

function onTargetEclipse(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		if target:isMonster() and not target:getMaster() then
			target:addCondition(slowMob)
		elseif target:isPlayer() then
			target:addCondition(slowPvp)
		end
		if SuperPromotions and SuperPromotions.activeMarks then
			SuperPromotions.activeMarks[target:getId()] = { kind = "entropy", pct = 8, untilTs = os.time() + 6 }
		end
	end
	return true
end
eclipse:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetEclipse")

local shockwave = Combat()
shockwave:setParameter(COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
shockwave:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
shockwave:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_VOID_SLICE or CONST_ME_MORTAREA)
shockwave:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaShock(player, level, maglevel)
	local min = (level / 5) + (maglevel * 3.6) + 40
	local max = (level / 5) + (maglevel * 5.4) + 65
	return -min, -max
end
shockwave:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaShock")

local function runShockwave(playerId, var)
	local player = Player(playerId)
	if player and not player:isRemoved() then
		shockwave:execute(player, var)
	end
end

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	if not eclipse:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		if SuperPromotions and SuperPromotions.addClassResource then
			SuperPromotions.addClassResource(player, "entropy", 1, 4, 15000, "Entropia Abissal", "charge")
		end
		addEvent(runShockwave, 300, player:getId(), var)
	end
	return true
end
