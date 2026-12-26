local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_VOID_SINGULARITY)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_VOID_ORB)
combat:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.0) + 75
	local max = (level / 5) + (maglevel * 10.4) + 125
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local hitCount = 0

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and hitCount < 5 then
		hitCount = hitCount + 1
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	hitCount = 0
	local ok = combat:execute(creature, var)
	local player = creature:getPlayer()
	if ok and player and hitCount > 0 then
		local hpGain = math.min(550, hitCount * 105)
		local mpGain = math.min(450, hitCount * 80)
		player:addHealth(hpGain)
		player:addMana(mpGain)
	end
	hitCount = 0
	return ok
end
