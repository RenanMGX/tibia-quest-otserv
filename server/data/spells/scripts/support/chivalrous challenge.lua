local combat = Combat()
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_BLUE)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, 0)
combat:setArea(createCombatArea(AREA_CIRCLE3X3))

local function pullTowardsCaster(casterPos, target)
	if not target or not target:isMonster() or target:getMaster() then
		return
	end
	local mType = target:getType()
	if not mType or mType:isRewardBoss() or mType:getTargetDistance() <= 1 then
		return
	end
	local tPos = target:getPosition()
	local dist = math.max(math.abs(tPos.x - casterPos.x), math.abs(tPos.y - casterPos.y))
	if dist <= 1 or tPos.z ~= casterPos.z then
		return
	end
	local dx = (casterPos.x > tPos.x and 1) or (casterPos.x < tPos.x and -1) or 0
	local dy = (casterPos.y > tPos.y and 1) or (casterPos.y < tPos.y and -1) or 0
	local dest = Position(tPos.x + dx, tPos.y + dy, tPos.z)
	local tile = Tile(dest)
	if tile and tile:getGround() and not tile:hasFlag(TILESTATE_BLOCKSOLID) and not tile:hasFlag(TILESTATE_PROTECTIONZONE) and not tile:hasFlag(TILESTATE_FLOORCHANGE) and tile:queryAdd(target) == RETURNVALUE_NOERROR and not tile:getTopCreature() then
		target:teleportTo(dest, true)
		dest:sendMagicEffect(CONST_ME_POFF)
	end
end

function onTargetCreature(creature, target)
	if target and target:isMonster() then
		doChallengeCreature(creature, target)
		pullTowardsCaster(creature:getPosition(), target)
	end
	return true
end

combat:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature")

function onCastSpell(creature, variant)
	return combat:execute(creature, variant)
end
