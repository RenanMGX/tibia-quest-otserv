local impact = Combat()
impact:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
impact:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
impact:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_EXPLOSIONHIT)
impact:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SOLAR_LANCE)
impact:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetFormulaImpact(player, level, maglevel)
	local min = (level / 5) + (maglevel * 5.4) + 55
	local max = (level / 5) + (maglevel * 7.8) + 90
	return -min, -max
end
impact:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaImpact")

function onTargetImpact(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and SuperPromotions and SuperPromotions.activeMarks then
		SuperPromotions.activeMarks[target:getId()] = { kind = "scald", pct = 8, untilTs = os.time() + 5 }
	end
	return true
end
impact:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetImpact")

local emberArea = createCombatArea(AREA_CIRCLE2X2)
local function pulseEmberField(playerId, centerPos)
	local player = Player(playerId)
	if not player or player:isRemoved() then
		return
	end
	local tile = Tile(centerPos)
	if not tile or tile:hasFlag(TILESTATE_PROTECTIONZONE) then
		return
	end
	centerPos:sendMagicEffect(CONST_ME_EMBER_VORTEX)
	local dmgMin = math.floor((player:getLevel() / 10) + (player:getMagicLevel() * 1.4) + 25)
	local dmgMax = math.floor((player:getLevel() / 10) + (player:getMagicLevel() * 2.0) + 40)
	local prevGuard = SuperPromotions and SuperPromotions.procGuard
	if SuperPromotions then SuperPromotions.procGuard = true end
	doAreaCombatHealth(playerId, COMBAT_FIREDAMAGE, centerPos, emberArea, -dmgMin, -dmgMax, CONST_ME_HITBYFIRE, ORIGIN_SPELL, true)
	if SuperPromotions then SuperPromotions.procGuard = prevGuard end
end

function onCastSpell(creature, var)
	if not impact:execute(creature, var) then
		return false
	end
	local player = creature:getPlayer()
	if player then
		local centerPos = var:getPosition()
		if centerPos.x == 0 then
			local t = Creature(var:getNumber())
			if t then centerPos = t:getPosition() end
		end
		if centerPos.x > 0 then
			for tick = 1, 3 do
				addEvent(pulseEmberField, tick * 1000, player:getId(), centerPos)
			end
		end
		if SuperPromotions and SuperPromotions.addClassResource then
			local gain = (player:getStorageValue(650021) >= os.time()) and 2 or 1
			SuperPromotions.addClassResource(player, "heat", gain, 5, 14000, "Calor Arcano", "charge")
		end
	end
	return true
end
