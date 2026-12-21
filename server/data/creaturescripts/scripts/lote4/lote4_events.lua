-- Lote 4: Rotten Blood & Primal Ordeal Boss Events

local RB_TWINS = {
	["Murcion"] = Storage.RottenBlood.MurcionKilled,
	["Chagorz"] = Storage.RottenBlood.ChagorzKilled,
	["Ichgahal"] = Storage.RottenBlood.IchgahalKilled,
	["Vemiath"] = Storage.RottenBlood.VemiathKilled,
}

function onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	if not creature or creature:isPlayer() then
		return true
	end
	local cname = creature:getName()

	-- 4 Rotten Blood Twins
	if RB_TWINS[cname] then
		local st = RB_TWINS[cname]
		for pid, _ in pairs(creature:getDamageMap()) do
			local p = Player(pid)
			if p then
				p:setStorageValue(Storage.RottenBlood.Questline, 1)
				if p:getStorageValue(st) < 1 then
					p:setStorageValue(st, 1)
					local t = math.max(0, p:getStorageValue(Storage.RottenBlood.Taints))
					if t < 4 then
						p:setStorageValue(Storage.RottenBlood.Taints, t + 1)
						p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You defeated %s and gained a Rotten Blood taint (%d/4)!", cname, t + 1))
					end
				else
					p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You defeated " .. cname .. "!")
				end
			end
		end
		return true
	end

	-- Bakragore
	if cname == "Bakragore" then
		for pid, _ in pairs(creature:getDamageMap()) do
			local p = Player(pid)
			if p then
				p:setStorageValue(Storage.RottenBlood.Questline, 1)
				p:setStorageValue(Storage.RottenBlood.BakragoreKilled, 1)
				local t = math.max(0, p:getStorageValue(Storage.RottenBlood.Taints))
				if not p:hasOutfit(1219, 3) then
					p:addOutfitAddon(1219, 3)
					p:addOutfitAddon(1220, 3)
					p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Congratulations! You defeated Bakragore and unlocked the Decaying Defender Outfit!")
				end
				if t >= 4 then
					p:setStorageValue(Storage.RottenBlood.Taints, 0)
					p:setStorageValue(Storage.RottenBlood.MurcionKilled, 0)
					p:setStorageValue(Storage.RottenBlood.ChagorzKilled, 0)
					p:setStorageValue(Storage.RottenBlood.IchgahalKilled, 0)
					p:setStorageValue(Storage.RottenBlood.VemiathKilled, 0)
					if math.random(100) <= 35 then
						p:addItem(Lote4.BAG_YOU_COVET, 1, true)
						p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Your 4 taints forged a bonus Bag You Covet!")
					end
				end
			end
		end
		return true
	end

	-- Magma Bubble
	if cname == "Magma Bubble" then
		for pid, _ in pairs(creature:getDamageMap()) do
			local p = Player(pid)
			if p then
				p:setStorageValue(Storage.PrimalOrdeal.Questline, 1)
				p:setStorageValue(Storage.PrimalOrdeal.MagmaBubbleKilled, 1)
				if not p:hasOutfit(1198, 3) then
					p:addOutfitAddon(1198, 3)
					p:addOutfitAddon(1199, 3)
					p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Congratulations! You defeated Magma Bubble and unlocked the Fire-Fighter Outfit!")
				end
			end
		end
		return true
	end

	-- The Primal Menace
	if cname == "The Primal Menace" then
		for pid, _ in pairs(creature:getDamageMap()) do
			local p = Player(pid)
			if p then
				p:setStorageValue(Storage.PrimalOrdeal.Questline, 1)
				p:setStorageValue(Storage.PrimalOrdeal.PrimalMenaceKilled, 1)
				if math.random(100) <= 25 then
					p:addItem(Lote4.PRIMAL_BAG, 1, true)
					p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You defeated The Primal Menace and won a bonus Primal Bag!")
				else
					p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You defeated The Primal Menace! Speak with Gnomadness in Gnomprona for your reward.")
				end
			end
		end
		return true
	end
	return true
end
