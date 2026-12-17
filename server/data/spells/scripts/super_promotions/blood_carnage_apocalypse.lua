local carnage = Combat()
carnage:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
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

local totalHealed = 0

function onTargetCarnage(creature, target)
	local player = creature:getPlayer()
	if player and target and target ~= player and totalHealed < 450 then
		local perHit = math.min(450 - totalHealed, math.floor(60 + (player:getLevel() * 0.10)))
		if perHit > 0 then
			player:addHealth(perHit)
			totalHealed = totalHealed + perHit
		end
	end
	return true
end
carnage:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onTargetCarnage")

local slam = Combat()
slam:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
slam:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_GROUNDSHAKER)
slam:setParameter(COMBAT_PARAM_BLOCKARMOR, 1)
slam:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetFormulaSlam(player, skill, attack, factor)
	local skillTotal = skill * attack
	local levelTotal = player:getLevel() / 4
	return -(((skillTotal * 0.085) + 25) + levelTotal), -(((skillTotal * 0.115) + 45) + levelTotal)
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
	if player and SuperPromotions and SuperPromotions.consumeHpSacrifice then
		SuperPromotions.consumeHpSacrifice(player, 8, 25)
	end
	totalHealed = 0
	if not carnage:execute(creature, var) then
		totalHealed = 0
		return false
	end
	totalHealed = 0
	if player then
		addEvent(runSlam, 260, player:getId(), var)
	end
	return true
end
