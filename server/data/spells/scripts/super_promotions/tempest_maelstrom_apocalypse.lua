dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local maelstrom = Combat()
maelstrom:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
maelstrom:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
maelstrom:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_STORM_VORTEX or CONST_ME_BIGCLOUDS)
maelstrom:setArea(createCombatArea(AREA_CROSS5X5))

local slowMob = Condition(CONDITION_PARALYZE)
slowMob:setParameter(CONDITION_PARAM_TICKS, 3800)
slowMob:setFormula(-0.35, 0, -0.35, 0)

local slowPvp = Condition(CONDITION_PARALYZE)
slowPvp:setParameter(CONDITION_PARAM_TICKS, 2200)
slowPvp:setFormula(-0.24, 0, -0.24, 0)

local voltByCid = {}

function onGetFormulaMaelstrom(player, level, maglevel)
	local stacks = math.min(5, voltByCid[player:getId()] or 0)
	local mult = 1 + (stacks * 0.05)
	local min = ((level / 5) + (maglevel * 6.9) + 75) * mult
	local max = ((level / 5) + (maglevel * 10.3) + 125) * mult
	return -min, -max
end
maelstrom:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaMaelstrom")

function onTargetMaelstrom(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		if target:isMonster() and not target:getMaster() then
			target:addCondition(slowMob)
		elseif target:isPlayer() then
			target:addCondition(slowPvp)
		end
		if SuperPromotions and SuperPromotions.activeMarks then
			SuperPromotions.activeMarks[target:getId()] = { kind = "volt", pct = 8, untilTs = os.time() + 6 }
		end
	end
	return true
end
maelstrom:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetMaelstrom")

local aftershock = Combat()
aftershock:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
aftershock:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
aftershock:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYAREA)
aftershock:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaAftershock(player, level, maglevel)
	local min = (level / 5) + (maglevel * 3.7) + 42
	local max = (level / 5) + (maglevel * 5.5) + 68
	return -min, -max
end
aftershock:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaAftershock")

local function runAftershock(playerId, var)
	local player = Player(playerId)
	if player and not player:isRemoved() then
		aftershock:execute(player, var)
	end
end

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	local player = creature:getPlayer()
	local cid = player and player:getId() or 0
	local stacks = (player and SuperPromotions and SuperPromotions.consumeClassResource)
		and SuperPromotions.consumeClassResource(player, "volt") or 0
	voltByCid[cid] = stacks
	local ok = maelstrom:execute(creature, var)
	voltByCid[cid] = nil
	if not ok then
		return false
	end
	if player then
		addEvent(runAftershock, 300, cid, var)
	end
	return true
end
