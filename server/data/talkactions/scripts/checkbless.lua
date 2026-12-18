local blessings = {
	{id = 1, name = "Twist of Fate (PvP)"},
	{id = 2, name = "The Wisdom of Solitude"},
	{id = 3, name = "The Spark of the Phoenix"},
	{id = 4, name = "The Fire of the Suns"},
	{id = 5, name = "The Spiritual Shielding"},
	{id = 6, name = "The Embrace of Tibia"},
	{id = 7, name = "Blood of the Mountain"},
	{id = 8, name = "Heart of the Mountain"}
}

local freeBlessMaxLevel = tonumber(os.getenv("GAME_FREE_BLESS_LEVEL")) or 150

function onSay(cid, words, param)
	local player = Player(cid)
	if not player then
		return false
	end

	local lines = {"[Status das Blessings]"}
	local activeCount = 0
	for i = 1, #blessings do
		local b = blessings[i]
		local has = player:hasBlessing(b.id)
		if has then
			activeCount = activeCount + 1
		end
		table.insert(lines, string.format("- %s: %s", b.name, has and "Ativa" or "Inativa"))
	end

	local normalCount = player:getBlessings()
	local lossPercent = player:getLossPercent()
	table.insert(lines, "")
	table.insert(lines, string.format("Total: %d/8 blessings | Proteção de itens: %d/5 (risco de drop: %d%%)", activeCount, normalCount, lossPercent))

	if player:getLevel() <= freeBlessMaxLevel then
		table.insert(lines, string.format("Bless gratuita automática ativa até o nível %d.", freeBlessMaxLevel))
	elseif activeCount < #blessings then
		table.insert(lines, "Use !bless para comprar as blessings normais e !pvpbless para Twist of Fate.")
	end

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, table.concat(lines, "\n"))
	return false
end
