local carnage = Combat()
carnage:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
carnage:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
carnage:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_CRIMSON_REND)
carnage:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
carnage:setParameter(COMBAT_PARAM_USECHARGES, 1)
carnage:setArea(createCombatArea(AREA_CIRCLE3X3))

function onGetFormulaCarnage(player, skill, attack, factor)
	local skillTotal = skill * attack
	local levelTotal = player:getLevel() / 4
	return -(((skillTotal * 0.155) + 40) + levelTotal), -(((skillTotal * 0.195) + 70) + levelTotal)
end
carnage:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaCarnage")

local totalHealedByCid = {}
local hasPvpTargetByCid = {}

function onTargetCarnage(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		local cid = player:getId()
		if target:isPlayer() then
			hasPvpTargetByCid[cid] = true
		end
		local healCap = hasPvpTargetByCid[cid] and 450 or 1100
		local healed = totalHealedByCid[cid] or 0
		if healed < healCap then
			local perHit = math.min(healCap - healed, math.floor(110 + (player:getLevel() * 0.22)))
			if perHit > 0 then
				player:addHealth(perHit)
				totalHealedByCid[cid] = healed + perHit
			end
		end
	end
	return true
end
carnage:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCarnage")

local slam = Combat()
slam:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
slam:setParameter(COMBAT_PARAM_SUPER_IMMUNITY_CONVERSION, 1)
slam:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GROUNDSHAKER)
slam:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
slam:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetFormulaSlam(player, skill, attack, factor)
	local skillTotal = skill * attack
	local levelTotal = player:getLevel() / 4
	return -(((skillTotal * 0.088) + 30) + levelTotal), -(((skillTotal * 0.118) + 50) + levelTotal)
end
slam:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaSlam")

local function runSlam(playerId, var)
	local player = Player(playerId)
	if player and not player:isRemoved() then
		slam:execute(player, var)
	end
end

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	local cid = player and player:getId() or 0
	totalHealedByCid[cid] = 0
	hasPvpTargetByCid[cid] = false
	local ok = carnage:execute(creature, var)
	totalHealedByCid[cid] = nil
	hasPvpTargetByCid[cid] = nil
	if not ok then
		return false
	end
	if player then
		local sacrificed = 0
		if SuperPromotions and SuperPromotions.consumeHpSacrifice then
			sacrificed = SuperPromotions.consumeHpSacrifice(player, 5, 25)
		end
		if SuperPromotions and SuperPromotions.grantBarrier then
			local barrierAmt = math.min(480, math.max(280, math.floor(sacrificed * 0.45)))
			SuperPromotions.grantBarrier(player, barrierAmt, 4500)
		end
		addEvent(runSlam, 260, cid, var)
	end
	return true
end
