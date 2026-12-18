local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SOLAR_SUPERNOVA)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 4.2) + 40
	local max = (level / 5) + (maglevel * 6.0) + 70
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local currentStacks = 0

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	if target:hasCondition(CONDITION_FIRE) and currentStacks > 0 then
		local ml = player:getMagicLevel()
		local bonus = math.floor((ml * (1.0 + (0.7 * currentStacks))) + 35)
		if target:isPlayer() then
			bonus = math.max(1, math.floor(bonus * 0.5))
		end
		target:removeCondition(CONDITION_FIRE)
		local prevGuard = SuperPromotions and SuperPromotions.procGuard
		if SuperPromotions then SuperPromotions.procGuard = true end
		doTargetCombatHealth(player:getId(), target, COMBAT_FIREDAMAGE, -bonus, -math.floor(bonus * 1.15), CONST_ME_EXPLOSIONHIT)
		if SuperPromotions then SuperPromotions.procGuard = prevGuard end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	currentStacks = (player and SuperPromotions and SuperPromotions.consumeClassResource)
		and SuperPromotions.consumeClassResource(player, "heat") or 0
	local ok = combat:execute(creature, var)
	currentStacks = 0
	return ok
end
