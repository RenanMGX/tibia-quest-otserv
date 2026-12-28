local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_JADE_PALM or 241)
combat:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
combat:setParameter(COMBAT_PARAM_USECHARGES, 1)

function onGetFormulaValues(player, skill, attack, factor)
	return MonkSystem.calcFistFormula(player, skill, attack, 0.145, 0.182, 46, 72, { levelDiv = 3.9, mlCoeff = 2.2 })
end
combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

local healTriggerByCid = {}
function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		local cid = player:getId()
		if not healTriggerByCid[cid] then
			healTriggerByCid[cid] = true
			local mods = MonkSystem.getVirtueModifiers(player)
			local rawHeal = math.floor((player:getMaxHealth() * 0.03 + player:getMagicLevel() * 1.8) * (mods.healMult or 1.0))
			local healAmt = math.min(580, math.max(90, rawHeal))
			player:addHealth(healAmt)
			player:getPosition():sendMagicEffect(CONST_ME_SERENITY_BLOOM or 245)
		end
		MonkSystem.addHarmony(player, 1)
	end
	return true
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, variant)
	local cid = creature:getId()
	healTriggerByCid[cid] = nil
	local ok = combat:execute(creature, variant)
	healTriggerByCid[cid] = nil
	return ok
end
