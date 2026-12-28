dofile('data/lib/miscellaneous/warPrivate_lib.lua')

local nova = Combat()
nova:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
nova:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
nova:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SOLAR_SUPERNOVA)
nova:setArea(createCombatArea(AREA_CROSS5X5))

function onGetFormulaNova(player, level, maglevel)
	local min = (level / 5) + (maglevel * 7.0) + 75
	local max = (level / 5) + (maglevel * 10.4) + 125
	return -min, -max
end
nova:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaNova")

local flare = Combat()
flare:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
flare:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
flare:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SOLAR_FLARE or CONST_ME_EMBER_VORTEX)
flare:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaFlare(player, level, maglevel)
	local min = (level / 5) + (maglevel * 3.6) + 40
	local max = (level / 5) + (maglevel * 5.4) + 70
	return -min, -max
end
flare:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaFlare")

local function runFlare(playerId, var)
	local player = Player(playerId)
	if player and not player:isRemoved() then
		flare:execute(player, var)
	end
end

function onCastSpell(creature, var)
	if creature:getStorageValue(warPrivate_UE) > 0 then
		return false
	end
	if not nova:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		if SuperPromotions and SuperPromotions.addClassResource then
			local gain = (player:getStorageValue(650021) >= os.time()) and 2 or 1
			SuperPromotions.addClassResource(player, "heat", gain, 5, 14000, "Calor Arcano", "charge")
		end
		addEvent(runFlare, 300, player:getId(), var)
	end
	return true
end
