local pulseArea = createCombatArea(AREA_CIRCLE2X2)
local slowCond = Condition(CONDITION_PARALYZE)
slowCond:setParameter(CONDITION_PARAM_TICKS, 3000)
slowCond:setFormula(-0.30, 0, -0.30, 0)

local speedCond = Condition(CONDITION_HASTE)
speedCond:setParameter(CONDITION_PARAM_SUBID, 502)
speedCond:setParameter(CONDITION_PARAM_TICKS, 2500)
speedCond:setParameter(CONDITION_PARAM_SPEED, 35)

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
		player:sendCancelMessage("Você não pode usar Salto Dimensional em Protection Zone.")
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

	originPos:sendMagicEffect((CONST_ME_VOID_RIFT or 213))
	if bestPos then
		player:teleportTo(bestPos, false)
		bestPos:sendMagicEffect((CONST_ME_VOID_RIFT or 213))
	end
	player:addCondition(speedCond)

	local ml = player:getMagicLevel()
	local lvl = player:getLevel()
	local dmgMin = math.floor((lvl / 5) + (ml * 3.6) + 40)
	local dmgMax = math.floor((lvl / 5) + (ml * 5.2) + 65)
	doAreaCombatHealth(player:getId(), COMBAT_DEATHDAMAGE, originPos, pulseArea, -dmgMin, -dmgMax, CONST_ME_VOID_SLICE or CONST_ME_MORTAREA, ORIGIN_SPELL, true)

	local specs = Game.getSpectators(originPos, false, false, 2, 2, 2, 2)
	if specs then
		for i = 1, #specs do
			local target = specs[i]
			if target and target ~= player and target:isMonster() and not target:getMaster() then
				target:addCondition(slowCond)
				if SuperPromotions and SuperPromotions.activeMarks then
					SuperPromotions.activeMarks[target:getId()] = {
						kind = "entropy",
						pct = 8,
						untilTs = os.time() + 6
					}
				end
			end
		end
	end
	if SuperPromotions and SuperPromotions.addClassResource then
		SuperPromotions.addClassResource(player, "entropy", 1, 4, 15000, "Entropia Abissal", "charge")
	end
	return true
end
