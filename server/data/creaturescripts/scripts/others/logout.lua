local GHOST_MODE_STORAGE = 79098

function onLogout(player)
    local playerId = player:getId()
    if nextUseStaminaTime[playerId] ~= nil then
        nextUseStaminaTime[playerId] = nil
    end

    if player:getGroup():getAccess() or player:getGroup():getId() >= 4 then
        player:setStorageValue(GHOST_MODE_STORAGE, player:isInGhostMode() and 1 or 0)
    end

    if TrainingWeapons and TrainingWeapons.onLogout then
        TrainingWeapons.onLogout(player)
    end

    if MonkSystem and MonkSystem.onLogout then
        MonkSystem.onLogout(player)
    end

    player:saveSpecialStorage()
	
 	local stats = player:inBossFight()
 	if stats then
 		local boss = Monster(stats.bossId)
 		-- Player logged out (or died) in the middle of a boss fight, store his damageOut and stamina
 		if boss then
 			local dmgOut = boss:getDamageMap()[playerId]
 			if dmgOut then
 				stats.damageOut = (stats.damageOut or 0) + dmgOut.total
 			end
 			stats.stamina = player:getStamina()
 		end
 	end
     return true
end