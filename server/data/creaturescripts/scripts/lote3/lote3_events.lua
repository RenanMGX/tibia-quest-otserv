-- Lote 3: Brainstealer & Timira CreatureEvents

function onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	if not creature or creature:isPlayer() then
		return true
	end
	local cname = creature:getName()
	if cname == "The Brainstealer" then
		for pid, _ in pairs(creature:getDamageMap()) do
			local p = Player(pid)
			if p then
				p:setStorageValue(Storage.TooHotToHandle.Questline, 1)
				p:setStorageValue(Storage.TooHotToHandle.BrainstealerKilled, 1)
				if math.random(100) <= 25 then
					p:addItem(Lote3.ELDRITCH_CASKET, 1, true)
					p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You defeated The Brainstealer and received a bonus Eldritch Casket!")
				else
					p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You defeated The Brainstealer!")
				end
			end
		end
	elseif cname == "Timira the Many-Headed" then
		for pid, _ in pairs(creature:getDamageMap()) do
			local p = Player(pid)
			if p then
				p:setStorageValue(Storage.Marapur.Questline, 1)
				p:setStorageValue(Storage.Marapur.TimiraKilled, 1)
				if math.random(100) <= 20 then
					local rw = Lote3.NAGA_ITEMS[math.random(#Lote3.NAGA_ITEMS)]
					p:addItem(rw.id, 1, true)
					p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You defeated Timira the Many-Headed and won a bonus " .. rw.name .. "!")
				else
					p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You defeated Timira the Many-Headed!")
				end
			end
		end
	end
	return true
end
