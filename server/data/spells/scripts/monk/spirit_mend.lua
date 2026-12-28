local pendingByCid = {}
local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SPIRIT_MEND or 232)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, 0)
combat:setParameter(COMBAT_PARAM_DISPEL, CONDITION_PARALYZE)

function onGetFormulaValues(player, level, maglevel)
	local mods = MonkSystem.getVirtueModifiers(player)
	local used = pendingByCid[player:getId()] or 0
	local hMult = 1.0 + (used * 0.06)
	local min = ((level / 4.2) + (maglevel * 2.4) + 32) * mods.healMult * hMult
	local max = ((level / 3.8) + (maglevel * 3.1) + 48) * mods.healMult * hMult
	return min, max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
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
