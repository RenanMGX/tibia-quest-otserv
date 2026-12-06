function onThink(interval, lastExecution)
	if WorldEvents then
		WorldEvents.runLottery()
	end
	return true
end
