function onStartup()
	if PerfDiag then
		PerfDiag.onStartup()
	end
	return true
end

function onThink(interval)
	if PerfDiag then
		return PerfDiag.onGlobalTick()
	end
	return true
end
