-- Hunt Vaults & End-Game Quests: instala NPCs, alavancas e portais no startup

function onStartup()
	if HuntVaults and HuntVaults.installAll then
		HuntVaults.installAll()
	end
	return true
end
