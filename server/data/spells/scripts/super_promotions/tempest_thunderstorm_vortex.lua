local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_STORM_VORTEX or CONST_ME_ENERGYAREA)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_VOLT_BOLT or CONST_ANI_ENERGYBALL)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 6.2) + 60
	local max = (level / 5) + (maglevel * 9.4) + 105
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		local dotDmg = target:isPlayer() and -38 or -75
		local shock = Condition(CONDITION_ENERGY)
		shock:setParameter(CONDITION_PARAM_DELAYED, true)
		shock:setParameter(CONDITION_PARAM_OWNER, player:getId())
		shock:addDamage(4, 1500, dotDmg)
		target:addCondition(shock)
		if SuperPromotions and SuperPromotions.activeMarks then
			SuperPromotions.activeMarks[target:getId()] = { kind = "volt", pct = 8, untilTs = os.time() + 6 }
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	local centerPos = var:getPosition()
	if centerPos.x == 0 then
		local t = Creature(var:getNumber())
		if t then centerPos = t:getPosition() end
	end
	if player and centerPos.x > 0 and SuperPromotions and SuperPromotions.pullMonstersToCenter then
		SuperPromotions.pullMonstersToCenter(player, centerPos, 2, 6)
	end
	local ok = combat:execute(creature, var)
	if ok and player and SuperPromotions and SuperPromotions.addClassResource then
		SuperPromotions.addClassResource(player, "volt", 1, 5, 16000, "Carga Voltaica", "charge")
	end
	return ok
end
