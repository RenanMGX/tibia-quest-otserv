dofile('data/lib/miscellaneous/warPrivate_lib.lua')
local pendingByCid = {}
local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_EARTHDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_EMERALD_CATACLYSM or 246)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_CROSS5X5))

function onGetFormulaValues(player, skill, attack, factor)
	local used = pendingByCid[player:getId()] or 0
	return MonkSystem.calcFistFormula(player, skill, attack, 0.168, 0.212, 78, 120, { levelDiv = 3.6, mlCoeff = 3.2, harmonyUsed = used })
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and SuperPromotions and SuperPromotions.safeSecondaryCombat then
		local physCrush = math.floor(70 + player:getEffectiveSkillLevel(SKILL_FIST) * 1.45)
		SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_PHYSICALDAMAGE, physCrush, math.floor(physCrush * 1.2), CONST_ME_JADE_PALM or 241, true)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	if player:getStorageValue(warPrivate_UE) > 0 then
		player:sendCancelMessage("Esta ultimate está bloqueada neste War Anti-Entrosa.")
		return false
	end
	local cid = player:getId()
	pendingByCid[cid] = MonkSystem.getHarmony(player)
	local ok = combat:execute(creature, variant)
	local used = pendingByCid[cid] or 0
	pendingByCid[cid] = nil
	if ok then
		if used > 0 then
			MonkSystem.consumeHarmony(player)
		end
		if SuperPromotions and SuperPromotions.grantBarrier then
			local amt = math.min(SuperPromotions.CAPS.barrierHardCap, math.max(220, math.floor(player:getMaxHealth() * 0.10)))
			SuperPromotions.grantBarrier(player, amt, 6000)
		end
	end
	return ok
end
