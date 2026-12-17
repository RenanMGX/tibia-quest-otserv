local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_ICEAREA)
combat:setArea(createCombatArea(AREA_WAVE4))

local chill = Condition(CONDITION_PARALYZE)
chill:setParameter(CONDITION_PARAM_TICKS, 4000)
chill:setFormula(-0.45, 0, -0.45, 0)

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 6.4) + 70
	local max = (level / 5) + (maglevel * 9.6) + 115
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		if target:isMonster() and not target:getMaster() then
			target:addCondition(chill)
		end
		if SuperPromotions and SuperPromotions.activeMarks then
			SuperPromotions.activeMarks[target:getId()] = { kind = "crystal", pct = 7, untilTs = os.time() + 5 }
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
