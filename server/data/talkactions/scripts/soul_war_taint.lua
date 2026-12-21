function onSay(player, words, param)
	SoulWar.checkTaintReset(player, false)
	local taints = SoulWar.getTaintCount(player)
	local lines = { string.format("Soul War Taints: %d/5.", taints) }
	for _, info in pairs(SoulWar.MINI_BOSSES) do
		local st = player:getStorageValue(info.storage) >= 1 and "Defeated" or "Alive"
		table.insert(lines, info.label .. ": " .. st)
	end
	if player:getStorageValue(Storage.SoulWar.MegalomaniaKilled) >= 1 then
		table.insert(lines, "Goshnar's Megalomania: Defeated")
	else
		table.insert(lines, "Goshnar's Megalomania: Alive")
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, table.concat(lines, " | "))
	return false
end
