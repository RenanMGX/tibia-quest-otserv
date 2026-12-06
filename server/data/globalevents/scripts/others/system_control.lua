function onStartup()
	if SystemToggles then
		SystemToggles.ensureSchema()
		SystemToggles.reload()
	end
	return true
end

function onThink(interval, lastExecution)
	if SystemToggles then
		SystemToggles.pollControl()
	end
	return true
end
