function onThink(interval, lastExecution)
	if SeasonalEvents then
		SeasonalEvents.runAtmosphereTick()
	end
	return true
end
