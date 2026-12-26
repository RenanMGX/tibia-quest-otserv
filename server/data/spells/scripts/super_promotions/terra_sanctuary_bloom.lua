local bloomArea = createCombatArea(AREA_CIRCLE3X3)

local hotCond = Condition(CONDITION_REGENERATION)
hotCond:setParameter(CONDITION_PARAM_SUBID, 502)
hotCond:setParameter(CONDITION_PARAM_TICKS, 6000)
hotCond:setParameter(CONDITION_PARAM_HEALTHGAIN, 90)
hotCond:setParameter(CONDITION_PARAM_HEALTHTICKS, 1000)
hotCond:setParameter(CONDITION_PARAM_BUFF_SPELL, true)

local DISPEL_CONDS = {
	CONDITION_PARALYZE,
	CONDITION_POISON,
	CONDITION_FIRE,
	CONDITION_ENERGY,
	CONDITION_BLEEDING,
	CONDITION_CURSED
}

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if not player or not target or not target:isPlayer() then
		return true
	end
	local party = player:getParty()
	if target ~= player and (not party or target:getParty() ~= party) then
		return true
	end

	local lvl = player:getLevel()
	local ml = player:getMagicLevel()
	local minH = (lvl / 5) + (ml * 7.2) + 170
	local maxH = (lvl / 5) + (ml * 11.0) + 250
	if SuperPromotions and SuperPromotions.getHealingBonusPct then
		local bonus = SuperPromotions.getHealingBonusPct(player)
		if bonus > 0 then
			local mult = 1 + (bonus / 100)
			minH = math.floor(minH * mult)
			maxH = math.floor(maxH * mult)
		end
	end
	for i = 1, #DISPEL_CONDS do
		target:removeCondition(DISPEL_CONDS[i])
	end
	target:addCondition(hotCond)
	doTargetCombatHealth(0, target, COMBAT_HEALING, minH, maxH, CONST_ME_GAIA_BLOOM)
	return true
end

local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GAIA_BLOOM)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, 0)
combat:setArea(bloomArea)
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
