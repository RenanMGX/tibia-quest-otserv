local BOSS_STORAGES = {
	["Arbaziloth"] = Storage.Expansions.ArbazilothKilled,
	["The Rootkraken"] = Storage.Expansions.RootkrakenKilled,
	["Sugar Daddy"] = Storage.Expansions.SugarTwinsKilled,
	["Sugar Mommy"] = Storage.Expansions.SugarTwinsKilled,
	["Mitmah Vanguard"] = Storage.Expansions.MitmahKilled,
	["Ahau"] = Storage.Expansions.AhauKilled,
	["The Monster"] = Storage.Expansions.TheMonsterKilled,
	["Urmahlullu the Immaculate"] = Storage.Expansions.UrmahlulluKilled,
	["The Pale Worm"] = Storage.Expansions.FeasterKilled,
	["Ratmiral Blackwhiskers"] = Storage.Expansions.RatmiralKilled,
	["Vladrukh"] = Storage.Expansions.VladrukhKilled,
	["Sir Leonard"] = Storage.Expansions.SirLeonardKilled,
	["The Greedking"] = Storage.Expansions.GreedkingKilled,
	["Maior Domus"] = Storage.Expansions.MoonsilverCouncilKilled,
	["Mimar Haffar"] = Storage.Expansions.MoonsilverCouncilKilled,
	["Phosphorus"] = Storage.Expansions.PhosphorusKilled,
	["Banner's Nemesis"] = Storage.Expansions.BannersNemesisKilled,
}

function onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	if not creature or creature:isPlayer() then return true end
	local st = BOSS_STORAGES[creature:getName()]
	if st then
		for pid, _ in pairs(creature:getDamageMap()) do
			local p = Player(pid)
			if p then
				p:setStorageValue(Storage.Expansions.Questline, 1)
				if p:getStorageValue(st) < 1 then
					p:setStorageValue(st, 1)
					p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Congratulations! You defeated " .. creature:getName() .. " and recorded the triumph in your Quest Log!")
				end
			end
		end
	end
	return true
end
