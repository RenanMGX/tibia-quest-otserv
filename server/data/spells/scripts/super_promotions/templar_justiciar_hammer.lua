local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYAREA)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_WAVE4))

local slow = Condition(CONDITION_PARALYZE)
slow:setParameter(CONDITION_PARAM_TICKS, 3000)
slow:setFormula(-0.35, 0, -0.35, 0)

local fervorByCid = {}

function onGetFormulaValues(player, skill, attack, factor)
	local shieldSkill = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local weapAtk = (SuperPromotions and SuperPromotions.getEquippedWeaponAttack) and SuperPromotions.getEquippedWeaponAttack(player) or math.max(35, attack or 0)
	local skillTotal = skill * weapAtk
	local levelTotal = player:getLevel() / 4
	local min = (skillTotal * 0.118) + (shieldSkill * 2.2) + levelTotal + 60
	local max = (skillTotal * 0.148) + (shieldSkill * 2.8) + levelTotal + 95
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or target == player then
		return true
	end
	if target:isMonster() and not target:getMaster() then
		target:addCondition(slow)
	end
	local stacks = math.min(5, fervorByCid[player:getId()] or 0)
	if stacks > 0 and SuperPromotions and SuperPromotions.safeSecondaryCombat then
		local bonusMin = math.floor(((player:getLevel() * 0.14) + (player:getEffectiveSkillLevel(SKILL_SHIELD) * 0.55)) * stacks)
		local bonusMax = math.floor(bonusMin * 1.25)
		SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_HOLYDAMAGE, bonusMin, bonusMax, CONST_ME_HOLYDAMAGE, true)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	local cid = player and player:getId() or 0
	local stacks = (player and SuperPromotions and SuperPromotions.consumeClassResource)
		and SuperPromotions.consumeClassResource(player, "fervor") or 0
	fervorByCid[cid] = stacks
	local ok = combat:execute(creature, var)
	fervorByCid[cid] = nil
	if not ok then
		return false
	end
	if player then
		local specs = Game.getSpectators(player:getPosition(), false, true, 3, 3, 3, 3)
		local healAmt = math.floor(150 + (player:getLevel() * 0.18) + (stacks * 35))
		local party = player:getParty()
		for _, ally in ipairs(specs) do
			if ally and ally:isPlayer() and (ally == player or (party and ally:getParty() == party)) then
				ally:addHealth(healAmt)
				ally:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
			end
		end
	end
	return true
end
