local totemArea = createCombatArea(AREA_CIRCLE3X3)

local function pulseGroveTotem(playerId, totemPos, pulsesLeft)
	local player = Player(playerId)
	if not player or player:isRemoved() then
		return
	end
	local tile = Tile(totemPos)
	if not tile or tile:hasFlag(TILESTATE_PROTECTIONZONE) then
		return
	end
	totemPos:sendMagicEffect(CONST_ME_GAIA_BLOOM)

	local ml = player:getMagicLevel()
	local lvl = player:getLevel()
	local healMin = math.floor((lvl / 5) + (ml * 3.2) + 85)
	local healMax = math.floor((lvl / 5) + (ml * 4.2) + 120)
	if SuperPromotions and SuperPromotions.getHealingBonusPct then
		local bonus = SuperPromotions.getHealingBonusPct(player)
		if bonus > 0 then
			local mult = 1 + (bonus / 100)
			healMin = math.floor(healMin * mult)
			healMax = math.floor(healMax * mult)
		end
	end

	local specs = Game.getSpectators(totemPos, false, true, 3, 3, 3, 3)
	if specs then
		local party = player:getParty()
		for i = 1, #specs do
			local ally = specs[i]
			if ally and ally:isPlayer() and (ally == player or (party and ally:getParty() == party)) then
				doTargetCombatHealth(0, ally, COMBAT_HEALING, healMin, healMax, CONST_ME_MAGIC_GREEN)
			end
		end
	end

	local dmgMin = math.floor((lvl / 5) + (ml * 2.8) + 45)
	local dmgMax = math.floor((lvl / 5) + (ml * 3.8) + 70)
	local prevGuard = SuperPromotions and SuperPromotions.procGuard
	if SuperPromotions then SuperPromotions.procGuard = true end
	doAreaCombatHealth(playerId, COMBAT_EARTHDAMAGE, totemPos, totemArea, -dmgMin, -dmgMax, CONST_ME_SMALLPLANTS)
	if SuperPromotions then SuperPromotions.procGuard = prevGuard end

	if pulsesLeft > 1 then
		addEvent(pulseGroveTotem, 1500, playerId, totemPos, pulsesLeft - 1)
	end
end

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if not player then
		return false
	end
	local pos = player:getPosition()
	local tile = Tile(pos)
	if not tile or tile:hasFlag(TILESTATE_PROTECTIONZONE) then
		player:sendCancelMessage("Voce nao pode invocar o Broto de Gaia dentro de Protection Zone.")
		pos:sendMagicEffect(CONST_ME_POFF)
		return false
	end
	if SuperPromotions and SuperPromotions.sendClassBuffHud then
		SuperPromotions.sendClassBuffHud(player, {
			k = "cls:totem",
			name = "Broto de Gaia",
			info = "Totem Ativo (6s)",
			dur = 6000,
			cat = "heal"
		})
	end
	pulseGroveTotem(player:getId(), pos, 4)
	return true
end
