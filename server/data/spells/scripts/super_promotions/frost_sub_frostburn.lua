local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_ICEATTACK)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SMALLICE)

local slowPvp = Condition(CONDITION_PARALYZE)
slowPvp:setParameter(CONDITION_PARAM_TICKS, 2000)
slowPvp:setFormula(-0.22, 0, -0.22, 0)

local slowMob = Condition(CONDITION_PARALYZE)
slowMob:setParameter(CONDITION_PARAM_TICKS, 3000)
slowMob:setFormula(-0.30, 0, -0.30, 0)

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		local tickDmg = target:isPlayer() and -22 or -45
		local cond = Condition(CONDITION_BLEEDING)
		cond:setParameter(CONDITION_PARAM_DELAYED, true)
		cond:setParameter(CONDITION_PARAM_OWNER, player:getId())
		cond:addDamage(18, 2500, tickDmg)
		target:addCondition(cond)
		if target:isMonster() and not target:getMaster() then
			target:addCondition(slowMob)
		elseif target:isPlayer() then
			target:addCondition(slowPvp)
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
