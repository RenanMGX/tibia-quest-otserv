dofile('data/lib/miscellaneous/warPrivate_lib.lua')
local pendingByCid = {}
local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_CATACLYSM_TEMPEST or 240)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)
combat:setArea(createCombatArea(AREA_CROSS5X5))

function onGetFormulaValues(player, skill, attack, factor)
	local used = pendingByCid[player:getId()] or 0
	return MonkSystem.calcFistFormula(player, skill, attack, 0.185, 0.232, 85, 130, { levelDiv = 3.5, mlCoeff = 3.4, harmonyUsed = used })
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and SuperPromotions and SuperPromotions.safeSecondaryCombat then
		local physBurst = math.floor(75 + player:getEffectiveSkillLevel(SKILL_FIST) * 1.55)
		SuperPromotions.safeSecondaryCombat(player:getId(), target, COMBAT_PHYSICALDAMAGE, physBurst, math.floor(physBurst * 1.2), CONST_ME_THUNDER_KICK or 237, true)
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
	if ok and used > 0 then
		MonkSystem.consumeHarmony(player)
	end
	return ok
end
