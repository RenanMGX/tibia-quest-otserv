local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_EARTHDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_BIGPLANTS)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.0) + 75
	local max = (level / 5) + (maglevel * 10.4) + 120
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and target:hasCondition(CONDITION_POISON) then
		local bonus = math.floor((player:getMagicLevel() * 1.8) + 35)
		if target:isPlayer() then
			bonus = math.max(1, math.floor(bonus * 0.5))
		end
		target:removeCondition(CONDITION_POISON)
		local prevGuard = SuperPromotions and SuperPromotions.procGuard
		if SuperPromotions then SuperPromotions.procGuard = true end
		doTargetCombatHealth(player:getId(), target, COMBAT_EARTHDAMAGE, -bonus, -math.floor(bonus * 1.15), CONST_ME_CARNIPHILA)
		if SuperPromotions then SuperPromotions.procGuard = prevGuard end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		player:addHealth(math.max(180, math.floor(player:getMaxHealth() * 0.08)))
		player:getPosition():sendMagicEffect(CONST_ME_GAIA_BLOOM)
	end
	return true
end
