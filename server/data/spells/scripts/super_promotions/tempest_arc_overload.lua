local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_STORM_VORTEX or CONST_ME_ENERGYAREA)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_VOLT_BOLT or CONST_ANI_ENERGY)
combat:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.0) + 75
	local max = (level / 5) + (maglevel * 10.4) + 125
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local hitCountByCid = {}
local hasPvpByCid = {}

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	local cid = player and player:getId() or 0
	if player and target and target ~= player then
		if target:isPlayer() then
			hasPvpByCid[cid] = true
		end
		local count = hitCountByCid[cid] or 0
		if count < 4 then
			hitCountByCid[cid] = count + 1
			if count == 0 and SuperPromotions and SuperPromotions.triggerVoltChain then
				local jumpDmg = math.floor((player:getMagicLevel() * 2.8) + 65)
				SuperPromotions.triggerVoltChain(player, target, jumpDmg)
			end
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	local cid = player and player:getId() or 0
	hitCountByCid[cid] = 0
	hasPvpByCid[cid] = false
	local ok = combat:execute(creature, var)
	local count = hitCountByCid[cid] or 0
	local isPvP = hasPvpByCid[cid] == true
	hitCountByCid[cid] = nil
	hasPvpByCid[cid] = nil
	if ok and player and count > 0 then
		local hpGain = math.min(isPvP and 260 or 440, count * (isPvP and 70 or 110))
		local mpGain = math.min(isPvP and 280 or 460, count * (isPvP and 75 or 115))
		player:addHealth(hpGain)
		player:addMana(mpGain)
		if SuperPromotions and SuperPromotions.addClassResource then
			SuperPromotions.addClassResource(player, "volt", 1, 5, 16000, "Carga Voltaica", "charge")
		end
	end
	return ok
end
