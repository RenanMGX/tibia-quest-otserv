local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SOLAR_SUPERNOVA)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local condition = Condition(CONDITION_ATTRIBUTES)
condition:setParameter(CONDITION_PARAM_SUBID, 501)
condition:setParameter(CONDITION_PARAM_TICKS, 12000)
condition:setParameter(CONDITION_PARAM_STAT_MAGICPOINTS, 8)
condition:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_CHANCE, 7)
condition:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_DAMAGE, 12)
condition:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(condition)

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650021, os.time() + 12)
		if SuperPromotions and SuperPromotions.addClassResource then
			SuperPromotions.addClassResource(player, "heat", 1, 5, 14000, "Calor Arcano", "charge")
		end
		if SuperPromotions and SuperPromotions.sendClassBuffHud then
			SuperPromotions.sendClassBuffHud(player, {
				k = "cls:solar_od",
				name = "Overdrive Solar",
				info = "+8 ML / 2x Calor",
				dur = 12000,
				cat = "stance"
			})
		end
	end
	return combat:execute(creature, var)
end
