local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_EARTHDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_VERDANT_BLOOM or CONST_ME_SMALLPLANTS)
combat:setArea(createCombatArea(AREA_SHORTWAVE3))

local slowMob = Condition(CONDITION_PARALYZE)
slowMob:setParameter(CONDITION_PARAM_TICKS, 3200)
slowMob:setFormula(-0.30, 0, -0.30, 0)

local slowPvp = Condition(CONDITION_PARALYZE)
slowPvp:setParameter(CONDITION_PARAM_TICKS, 2000)
slowPvp:setFormula(-0.22, 0, -0.22, 0)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 4.2) + 22
	local max = (level / 5) + (maglevel * 6.8) + 44
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		if target:isMonster() and not target:getMaster() then
			target:addCondition(slowMob)
		elseif target:isPlayer() then
			target:addCondition(slowPvp)
		end
		if SuperPromotions and SuperPromotions.activeMarks then
			SuperPromotions.activeMarks[target:getId()] = { kind = "spores", pct = 8, untilTs = os.time() + 6 }
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
