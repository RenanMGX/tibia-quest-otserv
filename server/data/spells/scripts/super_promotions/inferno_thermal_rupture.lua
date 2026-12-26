local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SOLAR_SUPERNOVA)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 4.4) + 45
	local max = (level / 5) + (maglevel * 6.2) + 75
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local currentStacks = 0

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	local tid = target:getId()
	local hasMark = SuperPromotions and SuperPromotions.activeMarks and SuperPromotions.activeMarks[tid]
		and SuperPromotions.activeMarks[tid].kind == "scald" and (SuperPromotions.activeMarks[tid].untilTs or 0) >= os.time()
	if (target:hasCondition(CONDITION_FIRE) or hasMark) and currentStacks > 0 then
		local ml = player:getMagicLevel()
		local bonus = math.floor((ml * (1.1 + (0.7 * currentStacks))) + 40)
		target:removeCondition(CONDITION_FIRE)
		if hasMark then
			SuperPromotions.activeMarks[tid] = nil
		end
		if SuperPromotions and SuperPromotions.safeSecondaryCombat then
			SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_FIREDAMAGE, bonus, math.floor(bonus * 1.15), CONST_ME_EXPLOSIONHIT, true)
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	currentStacks = (player and SuperPromotions and SuperPromotions.consumeClassResource)
		and SuperPromotions.consumeClassResource(player, "heat") or 0
	local consumed = currentStacks
	local ok = combat:execute(creature, var)
	currentStacks = 0
	if ok and player and consumed > 0 then
		local refund = math.min(300, consumed * 60)
		player:addMana(refund)
		if SuperPromotions and SuperPromotions.sendClassBuffHud then
			SuperPromotions.sendClassBuffHud(player, {
				k = "cls:thermal_ref",
				name = "Ruptura Térmica",
				info = "+" .. refund .. " MP",
				dur = 2500,
				cat = "util"
			})
		end
	end
	return ok
end
