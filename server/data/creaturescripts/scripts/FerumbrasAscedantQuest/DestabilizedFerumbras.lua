function onKill(creature, target)
	local targetMonster = target:getMonster()
	if not targetMonster or targetMonster:getName():lower() ~= "destabilized ferumbras" then
		return true
	end

	local monster = Game.createMonster("ferumbras mortal shell", Position(33392, 31473, 14), false, true)
	if monster then
		monster:setReward(true)
	end
	return true
end
