local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_IRON_AEGIS)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

local pulseCombat = Combat()
pulseCombat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
pulseCombat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
pulseCombat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYAREA)
pulseCombat:setArea(createCombatArea(AREA_CIRCLE2X2))

local slow = Condition(CONDITION_PARALYZE)
slow:setParameter(CONDITION_PARAM_TICKS, 3500)
slow:setFormula(-0.30, 0, -0.30, 0)

function onGetFormulaValues(player, level, maglevel)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local melee = math.max(player:getEffectiveSkillLevel(SKILL_SWORD), player:getEffectiveSkillLevel(SKILL_AXE), player:getEffectiveSkillLevel(SKILL_CLUB))
	local atk = (SuperPromotions and SuperPromotions.getEquippedWeaponAttack) and SuperPromotions.getEquippedWeaponAttack(player) or 40
	local skillTotal = melee * atk
	local min = (level / 4) + (skillTotal * 0.108) + (shieldSkill * 2.6) + 70
	local max = (level / 4) + (skillTotal * 0.138) + (shieldSkill * 3.3) + 115
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onGetPulseValues(player, level, maglevel)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local melee = math.max(player:getEffectiveSkillLevel(SKILL_SWORD), player:getEffectiveSkillLevel(SKILL_AXE), player:getEffectiveSkillLevel(SKILL_CLUB))
	local atk = (SuperPromotions and SuperPromotions.getEquippedWeaponAttack) and SuperPromotions.getEquippedWeaponAttack(player) or 40
	local skillTotal = melee * atk
	local min = (level / 5) + (skillTotal * 0.045) + (shieldSkill * 1.1) + 40
	local max = (level / 5) + (skillTotal * 0.060) + (shieldSkill * 1.5) + 65
	return -min, -max
end
pulseCombat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetPulseValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target:isMonster() and not target:getMaster() then
		doChallengeCreature(player, target)
		target:addCondition(slow)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

local function runSanctifiedPulse(playerId, var)
	local player = Player(playerId)
	if player then
		pulseCombat:execute(player, var)
	end
end

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650013, os.time() + 5)
		if SuperPromotions then
			if SuperPromotions.pulseTemplarAura then
				SuperPromotions.pulseTemplarAura(player, 3, 5, 160)
			end
			if SuperPromotions.addClassResource then
				SuperPromotions.addClassResource(player, "fervor", 1, 5, 16000, "Fervor Templário", "holy")
			end
			if SuperPromotions.sendClassBuffHud then
				SuperPromotions.sendClassBuffHud(player)
			end
		end
		addEvent(runSanctifiedPulse, 240, player:getId(), var)
	end
	return true
end
