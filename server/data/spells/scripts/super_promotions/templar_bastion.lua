local selfCombat = Combat()
selfCombat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYAREA)
selfCombat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local shieldAttr = Condition(CONDITION_ATTRIBUTES)
shieldAttr:setParameter(CONDITION_PARAM_SUBID, 507)
shieldAttr:setParameter(CONDITION_PARAM_TICKS, 6000)
shieldAttr:setParameter(CONDITION_PARAM_SKILL_SHIELDPERCENT, 115)
shieldAttr:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
selfCombat:setCondition(shieldAttr)

local regen = Condition(CONDITION_REGENERATION)
regen:setParameter(CONDITION_PARAM_SUBID, 507)
regen:setParameter(CONDITION_PARAM_TICKS, 6000)
regen:setParameter(CONDITION_PARAM_HEALTHGAIN, 120)
regen:setParameter(CONDITION_PARAM_HEALTHTICKS, 1000)
regen:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
selfCombat:setCondition(regen)

local tauntCombat = Combat()
tauntCombat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_BLUE)
tauntCombat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)
tauntCombat:setArea(createCombatArea(AREA_CIRCLE2X2))

function onTargetCreature(creature, target)
	if target and target:isMonster() and not target:getMaster() then
		doChallengeCreature(creature, target)
	end
	return true
end

tauntCombat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650013, os.time() + 6)
	end
	selfCombat:execute(creature, var)
	return tauntCombat:execute(creature, var)
end
