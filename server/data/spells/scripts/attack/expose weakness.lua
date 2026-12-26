local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_PURPLEENERGY)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

function onTargetCreature(creature, target)
	if target and target:isMonster() and not target:getMaster() then
		if ClassicDebuffs and ClassicDebuffs.setExposeWeakness then
			ClassicDebuffs.setExposeWeakness(target:getId(), 8000)
		end
	end
	return true
end

combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, var)
	return combat:execute(creature, var)
end
