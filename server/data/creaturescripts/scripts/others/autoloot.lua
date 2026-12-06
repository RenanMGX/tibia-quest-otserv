function onKill(player, target)
	if not target or not target:isMonster() then
		return true
	end

	if target:getMaster() then
		return true
	end

	if not AutoLoot or (SystemToggles and not SystemToggles.isEnabled("autoloot")) or not AutoLoot.isEnabled(player) then
		return true
	end

	local hasGold = AutoLoot.isGoldEnabled(player)
	local hasItems = #AutoLoot.getList(player) > 0
	if not hasGold and not hasItems then
		return true
	end

	local monsterType = target:getType()
	if monsterType and monsterType:isRewardBoss() then
		return true
	end
	local corpseId = monsterType and monsterType:getCorpseId() or 0
	addEvent(AutoLoot.scanCorpse, AutoLoot.config.scanDelayMs, player:getId(), target:getPosition(), corpseId, target:getName())
	return true
end

function onModalWindow(player, modalWindowId, buttonId, choiceId)
	if not AutoLoot then
		return true
	end

	AutoLoot.handleModal(player, modalWindowId, buttonId, choiceId)
	return true
end
