-- The Dream Courts: contagem de kills na Summer Court (clássico onKill)

function onKill(creature, target)
	local player = creature:getPlayer()
	if not player or not target or not target:isMonster() or target:getMaster() then
		return true
	end
	if not HuntVaults or not HuntVaults.DREAM_CREATURES[target:getName():lower()] then
		return true
	end
	if player:getStorageValue(Storage.TheDreamCourts.SummerCourtAccess) < 1 then
		return true
	end
	if player:getStorageValue(Storage.TheDreamCourts.RewardClaimed) >= 1 then
		return true
	end

	local goal = HuntVaults.DREAM_KILL_GOAL or 50
	local cur = math.max(0, player:getStorageValue(Storage.TheDreamCourts.DreamKills))
	if cur >= goal then
		return true
	end

	cur = cur + 1
	player:setStorageValue(Storage.TheDreamCourts.DreamKills, cur)
	if cur == 1 or cur == 10 or cur == 25 or cur == 40 or cur == goal then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[The Dream Courts] Invasores derrotados na Summer Court: %d/%d.", cur, goal))
	end
	return true
end
