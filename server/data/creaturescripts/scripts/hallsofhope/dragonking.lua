function onKill(creature, target)
	local monster = target:getMonster()
	if not monster then
		return true
	end

	if monster:getName():lower() == "dragonking zyrtarch" then
		local soul = Game.createMonster("Soul of Dragonking Zyrtarch", Position(33359, 31180, 10), false, true)
		if soul then
			soul:setReward(true)
		end
	end
	return true
end
