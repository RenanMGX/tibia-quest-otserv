local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_RED)
combat:setArea(createCombatArea(AREA_SQUARE1X1))

function onTargetCreature(creature, target)
	return doChallengeCreature(creature, target)
end
combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

local brawlBuff = Condition(CONDITION_ATTRIBUTES)
brawlBuff:setParameter(CONDITION_PARAM_SUBID, 592)
brawlBuff:setParameter(CONDITION_PARAM_TICKS, 6000)
brawlBuff:setParameter(CONDITION_PARAM_SKILL_FISTPERCENT, 108)
brawlBuff:setParameter(CONDITION_PARAM_SKILL_SHIELDPERCENT, 112)

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	local ok = combat:execute(creature, variant)
	if ok then
		player:addCondition(brawlBuff)
		player:setStorageValue(MonkSystem.STORAGES.BrawlUntil, os.time() + 6)
		MonkSystem.syncHud(player)
	end
	return ok
end
