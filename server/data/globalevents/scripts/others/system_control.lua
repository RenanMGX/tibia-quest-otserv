function onStartup()
	if StaffRoles then
		StaffRoles.ensureAlignedDatabase()
	end
	if SystemToggles then
		SystemToggles.ensureSchema()
		SystemToggles.reload()
	end
	if Progression then
		Progression.ensureSchema()
	end
	if SeasonalEvents then
		SeasonalEvents.ensureSchema()
		SeasonalEvents.poll()
	end
	if TrainerPortals then
		TrainerPortals.setup()
	end
	if MapTeleportFixes then
		MapTeleportFixes.apply()
	end
	return true
end

function onThink(interval, lastExecution)
	if SystemToggles then
		SystemToggles.pollControl()
	end
	if SeasonalEvents then
		SeasonalEvents.poll()
	end
	return true
end
