function onTime(interval)
	-- Somente Fins de Semana: Sabado (7) e Domingo (1) as 18:00
	local wday = os.date("*t").wday
	if wday ~= 7 and wday ~= 1 then
		return true
	end

	if LastManStanding then
		LastManStanding.openEvent()
	end
	return true
end
