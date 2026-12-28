local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_STORM_VORTEX or CONST_ME_ENERGYAREA)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 501)
attrs:setParameter(CONDITION_PARAM_TICKS, 12000)
attrs:setParameter(CONDITION_PARAM_STAT_MAGICPOINTS, 7)
attrs:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_CHANCE, 7)
attrs:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_DAMAGE, 10)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

local haste = Condition(CONDITION_HASTE)
haste:setParameter(CONDITION_PARAM_SUBID, 501)
haste:setParameter(CONDITION_PARAM_TICKS, 12000)
haste:setParameter(CONDITION_PARAM_SPEED, 40)
combat:setCondition(haste)

function onCastSpell(creature, var)
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		local st = SuperPromotions and SuperPromotions.config and SuperPromotions.config.storages
		player:setStorageValue((st and st.tempestSurgeUntil) or 650031, os.time() + 12)
		if SuperPromotions then
			if SuperPromotions.grantBarrier then
				local barrierAmt = math.min(620, math.max(140, math.floor(player:getMaxMana() * 0.07)))
				SuperPromotions.grantBarrier(player, barrierAmt, 5500)
			end
			if SuperPromotions.addClassResource then
				SuperPromotions.addClassResource(player, "volt", 1, 5, 16000, "Carga Voltaica", "charge")
			end
			if SuperPromotions.sendClassBuffHud then
				SuperPromotions.sendClassBuffHud(player, {
					k = "cls:tempest_surge",
					name = "Barreira Estática",
					info = "+7 ML / +10% Energia",
					dur = 12000,
					cat = "stance"
				})
			end
		end
	end
	return true
end
