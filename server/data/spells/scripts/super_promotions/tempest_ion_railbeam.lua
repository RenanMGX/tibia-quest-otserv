local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT)
combat:setArea(createCombatArea(AREA_BEAM7))

local mpGainByCid = {}

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 6.5) + 70
	local max = (level / 5) + (maglevel * 9.7) + 115
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and SuperPromotions and SuperPromotions.activeMarks then
		local cid = player:getId()
		local tid = target:getId()
		local m = SuperPromotions.activeMarks[tid]
		if m and m.kind == "volt" and m.untilTs >= os.time() then
			SuperPromotions.activeMarks[tid] = nil
			local burst = math.floor((player:getMagicLevel() * 2.5) + 48)
			if SuperPromotions.safeSecondaryCombat then
				SuperPromotions.safeSecondaryCombat(cid, target, COMBAT_ENERGYDAMAGE, burst, math.floor(burst * 1.15), CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT, true)
			end
			local curGain = mpGainByCid[cid] or 0
			if curGain < 255 then
				local gain = math.min(255 - curGain, 85)
				mpGainByCid[cid] = curGain + gain
				player:addMana(gain)
			end
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	local cid = player and player:getId() or 0
	mpGainByCid[cid] = 0
	local ok = combat:execute(creature, var)
	mpGainByCid[cid] = nil
	if ok and player and SuperPromotions and SuperPromotions.addClassResource then
		SuperPromotions.addClassResource(player, "volt", 1, 5, 16000, "Carga Voltaica", "charge")
	end
	return ok
end
