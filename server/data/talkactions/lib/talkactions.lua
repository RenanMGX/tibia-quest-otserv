local logFormat = "[%s] %s %s"

BACK_POS_STORAGE_X = 79095
BACK_POS_STORAGE_Y = 79096
BACK_POS_STORAGE_Z = 79097

function saveBackPosition(player, pos)
	if not player then
		return
	end
	local p = pos or player:getPosition()
	if p and p.x > 0 and p.y > 0 then
		player:setStorageValue(BACK_POS_STORAGE_X, p.x)
		player:setStorageValue(BACK_POS_STORAGE_Y, p.y)
		player:setStorageValue(BACK_POS_STORAGE_Z, p.z)
	end
end

function logCommand(player, words, param)
	local file = io.open("data/logs/" .. player:getName() .. " commands.log", "a")
	if not file then
		return
	end

	io.output(file)
	io.write(logFormat:format(os.date("%d/%m/%Y %H:%M"), words, param):trim() .. "\n")
	io.close(file)
end