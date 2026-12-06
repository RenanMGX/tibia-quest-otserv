function onLogout(player)
	if PartyFinder then
		local guid = player:getGuid()
		PartyFinder.removeListing(player, true)
		PartyFinder.viewerFilters[guid] = nil
		PartyFinder.viewerChoices[guid] = nil
	end
	return true
end

function onModalWindow(player, modalWindowId, buttonId, choiceId)
	if not PartyFinder then
		return true
	end

	local guid = player:getGuid()

	if modalWindowId == PartyFinder.config.mainModalId then
		local btns = PartyFinder.config.buttons
		if buttonId == btns.close then
			return true
		end

		if buttonId == btns.filter then
			local current = PartyFinder.viewerFilters[guid] or "ALL"
			PartyFinder.viewerFilters[guid] = (current == "ME") and "ALL" or "ME"
			PartyFinder.openMainWindow(player)
			return true
		end

		if buttonId == btns.announce then
			if PartyFinder.listings[guid] then
				PartyFinder.removeListing(player, false)
				PartyFinder.openMainWindow(player)
			else
				PartyFinder.openCreateWindow(player)
			end
			return true
		end

		if buttonId == btns.join then
			local choiceMap = PartyFinder.viewerChoices[guid] or {}
			local targetGuid = choiceMap[choiceId]
			if targetGuid then
				PartyFinder.requestJoin(player, targetGuid)
			end
		end
		return true
	end

	if modalWindowId == PartyFinder.config.createModalId then
		local btns = PartyFinder.config.createButtons
		if buttonId == btns.back then
			PartyFinder.openMainWindow(player)
			return true
		end

		if buttonId == btns.confirm then
			local preset = PartyFinder.config.presets[choiceId]
			if preset then
				PartyFinder.createListing(player, preset.activity, preset.wanted, preset.note, preset.shareXp)
			end
		end
		return true
	end

	return true
end
