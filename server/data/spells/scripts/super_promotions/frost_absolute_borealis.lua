dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local borealis = Combat()
borealis:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
borealis:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
borealis:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_FROST_NOVA or CONST_ME_ICETORNADO)
borealis:setArea(createCombatArea(AREA_CROSS5X5))

local slowMob = Condition(CONDITION_PARALYZE)
slowMob:setParameter(CONDITION_PARAM_TICKS, 4500)
slowMob:setFormula(-0.50, 0, -0.50, 0)

local slowPvp = Condition(CONDITION_PARALYZE)
slowPvp:setParameter(CONDITION_PARAM_TICKS, 2500)
slowPvp:setFormula(-0.25, 0, -0.25, 0)

function onGetFormulaBorealis(player, level, maglevel)
	local min = (level / 5) + (maglevel * 6.8) + 75
	local max = (level / 5) + (maglevel * 10.2) + 120
	return -min, -max
end
borealis:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaBorealis")

function onTargetBorealis(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		if target:isMonster() and not target:getMaster() then
			target:addCondition(slowMob)
		elseif target:isPlayer() then
			target:addCondition(slowPvp)
		end
		if SuperPromotions and SuperPromotions.detonateCrystal then
			local stacks = SuperPromotions.detonateCrystal(player, target)
			if stacks > 0 and SuperPromotions.safeSecondaryCombat then
				local bDmg = math.floor((player:getMagicLevel() * (1.8 + 0.6 * stacks)) + 45)
				SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_ICEDAMAGE, bDmg, math.floor(bDmg * 1.15), CONST_ME_CRYSTAL_SHATTER, true)
			end
		end
	end
	return true
end
borealis:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetBorealis")

local innerShatter = Combat()
innerShatter:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
innerShatter:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
innerShatter:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_CRYSTAL_SHATTER)
innerShatter:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaInner(player, level, maglevel)
	local min = (level / 5) + (maglevel * 3.6) + 40
	local max = (level / 5) + (maglevel * 5.4) + 70
	return -min, -max
end
innerShatter:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaInner")

local function runInner(playerId, var)
	local player = Player(playerId)
	if player and not player:isRemoved() then
		innerShatter:execute(player, var)
	end
end

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	if not borealis:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		addEvent(runInner, 300, player:getId(), var)
	end
	return true
end
