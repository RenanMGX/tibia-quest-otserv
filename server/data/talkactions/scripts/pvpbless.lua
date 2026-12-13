local freeBlessMaxLevel = tonumber(os.getenv("GAME_FREE_BLESS_LEVEL")) or 150

function getCost(level)
	if level <= 30 then
		return 2000
	elseif level >= 120 then
		return 10000
	else
		return (level - 20) * 200
	end
end

function onSay(cid, words, param)
	local p = Player(cid)
	if not p then
		return false
	end

	if p:getLevel() <= freeBlessMaxLevel then
		if not p:hasBlessing(1) then
			p:addBlessing(1, 1)
		end
		p:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
		p:sendTextMessage(19, string.format("Sua bless PvP já é gratuita e automática até o nível %d!", freeBlessMaxLevel))
		return false
	end

	local cost = getCost(p:getLevel())
	if not isPlayerPzLocked(cid) then
		if p:hasBlessing(1) then
			p:sendCancelMessage("You have already been blessed by the gods.")
			return false
		end
		if p:removeMoneyNpc(cost) then
			p:addBlessing(1, 1)
			p:getPosition():sendMagicEffect(50)
			p:sendTextMessage(19, "You have been blessed by the gods!")
		else
			p:sendCancelMessage("You need " .. cost .. " gold coins to buy all blessings.")
		end
	else
		p:sendCancelMessage("You can't buy bless, when you are in a battle.")
	end
	return false
end
