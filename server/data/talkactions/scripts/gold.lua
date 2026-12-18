local function formatNumber(n)
	local str = tostring(math.floor(n))
	local formatted = str:reverse():gsub("(%d%d%d)", "%1."):reverse()
	if formatted:sub(1, 1) == "." then
		formatted = formatted:sub(2)
	end
	return formatted
end

function onSay(player, words, param)
	local carried = player:getMoney()
	player:sendTextMessage(MESSAGE_INFO_DESCR, "Você está carregando " .. formatNumber(carried) .. " gp.")
	return false
end
