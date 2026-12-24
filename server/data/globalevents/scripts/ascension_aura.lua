-- Aura Visual Leve das 8 Vocacoes Ascendidas (Lv 400+)
local AURA_EFFECTS = {
	[11] = CONST_ME_HITBYFIRE,      -- Inferno Sorcerer
	[12] = CONST_ME_PURPLEENERGY,   -- Void Sorcerer
	[13] = CONST_ME_SMALLPLANTS,    -- Terra Druid
	[14] = CONST_ME_ICEATTACK,      -- Frost Druid
	[15] = CONST_ME_HOLYDAMAGE,     -- Holy Paladin
	[16] = CONST_ME_MAGIC_BLUE,     -- Iron Paladin
	[17] = CONST_ME_DRAWBLOOD,      -- Blood Knight
	[18] = CONST_ME_YELLOWENERGY,   -- Templar Knight
}

function onThink(interval)
	local players = Game.getPlayers()
	for i = 1, #players do
		local player = players[i]
		if not player:isInGhostMode() then
			local effect = AURA_EFFECTS[player:getVocation():getId()]
			if effect then
				player:getPosition():sendMagicEffect(effect)
			end
		end
	end
	return true
end
