local hitByCid = {}
local arrivalCombat = Combat()
arrivalCombat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
arrivalCombat:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
arrivalCombat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_TEMPEST_CYCLONE or 236)
arrivalCombat:setArea(createCombatArea(AREA_SQUARE1X1))

function onGetFormulaValues(player, skill, attack, factor)
	return MonkSystem.calcFistFormula(player, skill, attack, 0.105, 0.135, 32, 52, { levelDiv = 4.2, mlCoeff = 2.0 })
end
arrivalCombat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")

function onTargetCreature(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		hitByCid[player:getId()] = true
	end
	return true
end
arrivalCombat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

local stepHaste = Condition(CONDITION_HASTE)
stepHaste:setParameter(CONDITION_PARAM_SUBID, 595)
stepHaste:setParameter(CONDITION_PARAM_TICKS, 3500)
stepHaste:setParameter(CONDITION_PARAM_SPEED, 55)

local function isSafeTile(player, pos)
	local tile = Tile(pos)
	if not tile or not tile:getGround() then return false end
	if tile:hasFlag(TILESTATE_BLOCKSOLID) or tile:hasFlag(TILESTATE_PROTECTIONZONE) or tile:hasFlag(TILESTATE_FLOORCHANGE) then return false end
	if tile:getHouse() or tile:getTopCreature() then return false end
	if tile:queryAdd(player) ~= RETURNVALUE_NOERROR then return false end
	return player:getPosition():isSightClear(pos, true)
end

function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	local orig = player:getPosition()
	local origTile = Tile(orig)
	if origTile and origTile:hasFlag(TILESTATE_PROTECTIONZONE) then
		player:sendCancelMessage("Você não pode usar Storm Step dentro de Protection Zone.")
		return false
	end
	local dir = player:getDirection()
	local dest = nil
	for step = 3, 1, -1 do
		local cand = Position(orig.x, orig.y, orig.z)
		cand:getNextPosition(dir, step)
		if isSafeTile(player, cand) then
			dest = cand
			break
		end
	end
	if dest then
		orig:sendMagicEffect(CONST_ME_TELEPORT)
		player:teleportTo(dest, false)
		dest:sendMagicEffect(CONST_ME_STORM_PALM or 235)
	end
	player:addCondition(stepHaste)
	local cid = player:getId()
	hitByCid[cid] = nil
	arrivalCombat:execute(player, Variant(player:getPosition()))
	local didHit = hitByCid[cid] == true
	hitByCid[cid] = nil
	if dest ~= nil or didHit then
		MonkSystem.addHarmony(player, 1)
	end
	return true
end
