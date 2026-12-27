-- Aura Exclusiva Animada das 11 Super Classes (Sprites Customizadas 204..211)
local AURA_EFFECTS = {
	[11] = CONST_ME_AURA_INFERNO or 204, -- Inferno Sorcerer
	[12] = CONST_ME_AURA_VOID    or 205, -- Void Sorcerer
	[13] = CONST_ME_AURA_TERRA   or 206, -- Terra Druid
	[14] = CONST_ME_AURA_FROST   or 207, -- Frost Druid
	[15] = CONST_ME_AURA_HOLY    or 208, -- Holy Paladin
	[16] = CONST_ME_AURA_IRON    or 209, -- Iron Paladin
	[17] = CONST_ME_AURA_BLOOD   or 210, -- Blood Knight
	[18] = CONST_ME_AURA_TEMPLAR or 211, -- Templar Knight
	[19] = CONST_ME_AURA_TEMPEST or 217, -- Tempest Sorcerer
	[22] = CONST_ME_AURA_STORM_MONK or 233, -- Storm Monk
	[23] = CONST_ME_AURA_JADE_MONK or 234, -- Jade Monk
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
