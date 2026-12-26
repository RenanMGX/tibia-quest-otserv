local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, (CONST_ME_BLOOD_CHAINS or 216))
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetFormulaValues(player, skill, attack, factor)
	local skillTotal = skill * attack
	local levelTotal = player:getLevel() / 4
	return -(((skillTotal * 0.115) + 35) + levelTotal), -(((skillTotal * 0.148) + 55) + levelTotal)
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	if target:isMonster() and not target:getMaster() then
		doChallengeCreature(player, target)
	end
	local tickDmg = math.floor(65 + (player:getLevel() / 10))
	if target:isPlayer() then
		tickDmg = math.max(1, math.floor(tickDmg * 0.5))
	end
	local bleed = Condition(CONDITION_BLEEDING)
	bleed:setParameter(CONDITION_PARAM_DELAYED, true)
	bleed:setParameter(CONDITION_PARAM_OWNER, player:getId())
	bleed:addDamage(3, 1500, -tickDmg)
	target:addCondition(bleed)
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player and SuperPromotions and SuperPromotions.pullMonstersToPlayer then
		SuperPromotions.pullMonstersToPlayer(player, 4, 4)
	end
	return combat:execute(creature, var)
end
