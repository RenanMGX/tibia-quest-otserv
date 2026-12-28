local pulseArea = createCombatArea(AREA_CIRCLE2X2)
local slowMob = Condition(CONDITION_PARALYZE)
slowMob:setParameter(CONDITION_PARAM_TICKS, 3000)
slowMob:setFormula(-0.28, 0, -0.28, 0)

local slowPvp = Condition(CONDITION_PARALYZE)
slowPvp:setParameter(CONDITION_PARAM_TICKS, 1800)
slowPvp:setFormula(-0.20, 0, -0.20, 0)

local speedCond = Condition(CONDITION_HASTE)
speedCond:setParameter(CONDITION_PARAM_SUBID, 502)
speedCond:setParameter(CONDITION_PARAM_TICKS, 3500)
speedCond:setParameter(CONDITION_PARAM_SPEED, 55)

local function isSafeStepTile(player, pos)
	local tile = Tile(pos)
	if not tile or not tile:getGround() then
		return false
	end
	if tile:hasFlag(TILESTATE_BLOCKSOLID) or tile:hasFlag(TILESTATE_PROTECTIONZONE) or tile:hasFlag(TILESTATE_FLOORCHANGE) then
		return false
	end
	if tile:getHouse() or tile:getTopCreature() then
		return false
	end
	if tile:queryAdd(player) ~= RETURNVALUE_NOERROR then
		return false
	end
	return player:getPosition():isSightClear(pos, true)
end

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	if not player then
		return false
	end
	local originPos = player:getPosition()
	local originTile = Tile(originPos)
	if originTile and originTile:hasFlag(TILESTATE_PROTECTIONZONE) then
		player:sendCancelMessage("Você não pode usar Passo de Vendaval em Protection Zone.")
		originPos:sendMagicEffect(CONST_ME_POFF)
		return false
	end

	local dir = player:getDirection()
	local bestPos = nil
	for step = 3, 1, -1 do
		local cand = Position(originPos)
		cand:getNextPosition(dir, step)
		if isSafeStepTile(player, cand) then
			bestPos = cand
			break
		end
	end

	originPos:sendMagicEffect(CONST_ME_STORM_VORTEX or CONST_ME_ENERGYAREA)
	if bestPos then
		player:teleportTo(bestPos, false)
		bestPos:sendMagicEffect(CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT)
	end
	player:addCondition(speedCond)

	local ml = player:getMagicLevel()
	local lvl = player:getLevel()
	local dmgMin = math.floor((lvl / 5) + (ml * 3.5) + 42)
	local dmgMax = math.floor((lvl / 5) + (ml * 5.0) + 65)
	doAreaCombatHealth(player:getId(), COMBAT_ENERGYDAMAGE, originPos, pulseArea, -dmgMin, -dmgMax, CONST_ME_VOLT_CHAIN or CONST_ME_ENERGYHIT, ORIGIN_SPELL, true)

	local specs = Game.getSpectators(originPos, false, false, 2, 2, 2, 2)
	if specs then
		for i = 1, #specs do
			local target = specs[i]
			if target and target ~= player then
				if target:isMonster() and not target:getMaster() then
					target:addCondition(slowMob)
					if SuperPromotions and SuperPromotions.activeMarks then
						SuperPromotions.activeMarks[target:getId()] = { kind = "volt", pct = 8, untilTs = os.time() + 6 }
					end
				elseif target:isPlayer() then
					target:addCondition(slowPvp)
				end
			end
		end
	end
	if SuperPromotions and SuperPromotions.addClassResource then
		SuperPromotions.addClassResource(player, "volt", 1, 5, 16000, "Carga Voltaica", "charge")
	end
	return true
end
