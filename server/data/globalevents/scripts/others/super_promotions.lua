function onStartup()
	if SuperPromotions then
		SuperPromotions.onStartup()
	end
	return true
end

function onThink(interval)
	if SuperPromotions then
		SuperPromotions.onGlobalTick()
	end
	return true
end
