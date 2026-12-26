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

function onTargetCarnage(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player then
		local cid = player:getId()
		local healed = totalHealedByCid[cid] or 0
		if healed < 420 then
			local perHit = math.min(420 - healed, math.floor(55 + (player:getLevel() * 0.10)))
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
	if player then
		slam:execute(player, var)
	end
end

function onCastSpell(creature, var)
	local player = creature:getPlayer()
	local cid = player and player:getId() or 0
	totalHealedByCid[cid] = 0
	local ok = carnage:execute(creature, var)
	totalHealedByCid[cid] = nil
	if not ok then
		return false
	end
	if player then
		if SuperPromotions and SuperPromotions.consumeHpSacrifice then
			SuperPromotions.consumeHpSacrifice(player, 7, 25)
		end
		addEvent(runSlam, 260, cid, var)
	end
	return true
end
