dofile('data/lib/miscellaneous/warPrivate_lib.lua')
function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	if player:getStorageValue(warPrivate_UE) > 0 then
		player:sendCancelMessage("Avatar of Balance está restrito neste War Anti-Entrosa.")
		return false
	end
	MonkSystem.activateAvatar(player, 15)
	MonkSystem.addHarmony(player, 5, true)
	return true
end
