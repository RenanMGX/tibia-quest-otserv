function onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if player:getStorageValue(configExf.stats) == 1 then
		local destination = configExf.randpos[math.random(#configExf.randpos)]
		player:teleportTo(destination)
		destination:sendMagicEffect(CONST_ME_TELEPORT)
	end

	return true
end
