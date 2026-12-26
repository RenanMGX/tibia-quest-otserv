dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_EARTHDAMAGE)
combat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GAIA_BLOOM)
combat:setArea(createCombatArea(AREA_CROSS5X5))

function onGetFormulaValues(player, level, maglevel)
	local min = (level / 5) + (maglevel * 5.6) + 70
	local max = (level / 5) + (maglevel * 8.4) + 110
	return -min, -max
end
combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	if not combat:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		local pos = player:getPosition()
		local ml = player:getMagicLevel()
		local lvl = player:getLevel()
		local hMin = math.floor((lvl / 5) + (ml * 6.5) + 180)
		local hMax = math.floor((lvl / 5) + (ml * 9.5) + 270)
		if SuperPromotions and SuperPromotions.getHealingBonusPct then
			local bonus = SuperPromotions.getHealingBonusPct(player)
			if bonus > 0 then
				local mult = 1 + (bonus / 100)
				hMin = math.floor(hMin * mult)
				hMax = math.floor(hMax * mult)
			end
		end
		local specs = Game.getSpectators(pos, false, true, 5, 5, 5, 5)
		if specs then
			local party = player:getParty()
			for i = 1, #specs do
				local ally = specs[i]
				if ally and ally:isPlayer() and (ally == player or (party and ally:getParty() == party)) then
					doTargetCombatHealth(0, ally, COMBAT_HEALING, hMin, hMax, CONST_ME_MAGIC_GREEN)
				end
			end
		end
		local sapStor = (SuperPromotions and SuperPromotions.config and SuperPromotions.config.storages and SuperPromotions.config.storages.terraSapShield) or 650033
		player:setStorageValue(sapStor, os.time() + 6)
		if SuperPromotions and SuperPromotions.grantBarrier then
			SuperPromotions.grantBarrier(player, math.min(480, math.max(120, math.floor(110 + ml * 1.9))), 6000)
		end
		if SuperPromotions and SuperPromotions.sendClassBuffHud then
			SuperPromotions.sendClassBuffHud(player, {
				k = "cls:terra_sap",
				name = "Simbiose de Espinhos",
				info = "Égide & Espinhos (6s)",
				dur = 6000,
				cat = "def"
			})
		end
	end
	return true
end
