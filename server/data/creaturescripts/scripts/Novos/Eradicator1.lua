function onKill(creature, target)
	local targetMonster = target:getMonster()
	if not targetMonster then
		return true
	end

	if targetMonster:getName():lower() == "eradicator" then
		local monster = Game.createMonster("Eradicatorr", targetMonster:getPosition(), false, true)
		if monster then
			monster:setReward(true)
		end
	end
	return true
end
