local DISPEL_TYPES = {
	CONDITION_POISON,
	CONDITION_FIRE,
	CONDITION_ENERGY,
	CONDITION_BLEEDING,
	CONDITION_CURSED,
	CONDITION_PARALYZE
}

local regen = Condition(CONDITION_REGENERATION)
regen:setParameter(CONDITION_PARAM_SUBID, 503)
regen:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
regen:setParameter(CONDITION_PARAM_TICKS, 6000)
regen:setParameter(CONDITION_PARAM_HEALTHGAIN, 90)
regen:setParameter(CONDITION_PARAM_HEALTHTICKS, 1000)

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target then
		return false
	end

	local master = target:getMaster()
	if target:isMonster() and (not master or master:isMonster()) then
		return true
	end

	local min = (player:getLevel() / 5) + (player:getMagicLevel() * 7.5) + 180
	local max = (player:getLevel() / 5) + (player:getMagicLevel() * 12.0) + 260
	if SuperPromotions and SuperPromotions.getHealingBonusPct then
		local bonusPct = SuperPromotions.getHealingBonusPct(player)
		if bonusPct > 0 then
			local mult = 1 + (bonusPct / 100)
			min = math.floor(min * mult)
			max = math.floor(max * mult)
		end
	end
	doTargetCombatHealth(0, target, COMBAT_HEALING, min, max, CONST_ME_MAGIC_GREEN)

	if target:isPlayer() then
		for i = 1, #DISPEL_TYPES do
			target:removeCondition(DISPEL_TYPES[i])
		end
		target:addCondition(regen)
	end
	return true
end

local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_BLUE)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, 0)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
