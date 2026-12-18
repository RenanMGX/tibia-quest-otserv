local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_VOID_SINGULARITY)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_VOID_ORB)
combat:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.2) + 75
	local max = (level / 5) + (maglevel * 10.8) + 125
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local hitCount = 0
local manaRecovered = 0
local hpRecovered = 0

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and hitCount < 5 then
		hitCount = hitCount + 1
		local mp = math.min(300 - manaRecovered, math.max(25, math.floor(player:getMaxMana() * 0.015)))
		local hp = math.min(240 - hpRecovered, math.max(20, math.floor(player:getMaxHealth() * 0.015)))
		if mp > 0 then
			player:addMana(mp)
			manaRecovered = manaRecovered + mp
		end
		if hp > 0 then
			player:addHealth(hp)
			hpRecovered = hpRecovered + hp
		end
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	hitCount = 0
	manaRecovered = 0
	hpRecovered = 0
	local ok = combat:execute(creature, var)
	hitCount = 0
	return ok
end
