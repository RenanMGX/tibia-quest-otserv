local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_VOID_SINGULARITY)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

local attrs = Condition(CONDITION_ATTRIBUTES)
attrs:setParameter(CONDITION_PARAM_SUBID, 501)
attrs:setParameter(CONDITION_PARAM_TICKS, 12000)
attrs:setParameter(CONDITION_PARAM_SKILL_MANA_LEECH_CHANCE, 100)
attrs:setParameter(CONDITION_PARAM_SKILL_MANA_LEECH_AMOUNT, 6)
attrs:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
combat:setCondition(attrs)

local haste = Condition(CONDITION_HASTE)
haste:setParameter(CONDITION_PARAM_SUBID, 501)
haste:setParameter(CONDITION_PARAM_TICKS, 12000)
haste:setParameter(CONDITION_PARAM_SPEED, 25)
combat:setCondition(haste)

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if player then
		player:setStorageValue(650011, os.time() + 12)
		if SuperPromotions and SuperPromotions.grantBarrier then
			local barrierAmt = math.min(650, math.floor(player:getMaxMana() * 0.08))
			SuperPromotions.grantBarrier(player, barrierAmt, 5000)
		end
		if SuperPromotions and SuperPromotions.sendClassBuffHud then
			SuperPromotions.sendClassBuffHud(player, {
				k = "cls:void_aegis",
				name = "Égide do Vazio",
				info = "-15% Dano / +6% Sifão",
				dur = 12000,
				cat = "stance"
			})
		end
	end
	return combat:execute(creature, var)
end
