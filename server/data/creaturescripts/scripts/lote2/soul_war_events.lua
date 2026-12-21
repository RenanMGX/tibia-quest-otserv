-- Lote 2: Soul War Creature Events

local _ambushCooldown = {}

function onLogin(player)
	SoulWar.checkTaintReset(player, false)
	player:registerEvent("SoulWarTaintKill")
	player:registerEvent("SoulWarTaintHealth")
	return true
end

function onKill(creature, target)
	local player = creature:getPlayer()
	if not player or not target or not target:isMonster() then
		return true
	end
	local tname = target:getName()
	local tpos = target:getPosition()

	-- Drop Pulsating Energy in Furious Crater
	if tname == "Cloak of Terror" or tname == "Vibrant Phantom" or tname == "Courage Leech" then
		Game.createItem(SoulWar.ID.PULSATING_ENERGY, 1, tpos)
	end

	-- Taint #2: 0.5% chance on kill inside Soul War zones to summon extra creature
	local taints = SoulWar.getTaintCount(player)
	if taints >= 2 then
		local pid = player:getId()
		if (not _ambushCooldown[pid] or os.time() > _ambushCooldown[pid]) and math.random(200) == 1 then
			local zdef = SoulWar.isInHuntZone(tpos)
			if zdef then
				_ambushCooldown[pid] = os.time() + 30
				local spawnName = zdef.monsters[math.random(#zdef.monsters)]
				local ppos = player:getPosition()
				ppos:sendMagicEffect(CONST_ME_TELEPORT)
				addEvent(function(mn, pos)
					Game.createMonster(mn, pos, true, true)
					pos:sendMagicEffect(CONST_ME_TELEPORT)
				end, 2500, spawnName, ppos)
			end
		end
	end
	return true
end

function onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	if not creature then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	-- Player taking damage under Taint #3 (+15% from Soul War zone monsters)
	if creature:isPlayer() then
		if attacker and attacker:isMonster() and attacker:getName() == "Goshnar's Hatred" then
			-- handled below if monster is Hatred/Megalomania
		end
		local taints = SoulWar.getTaintCount(creature)
		if taints >= 3 and attacker and attacker:isMonster() and SoulWar.isInHuntZone(creature:getPosition()) then
			primaryDamage = primaryDamage + math.ceil(primaryDamage * 0.15)
			secondaryDamage = secondaryDamage + math.ceil(secondaryDamage * 0.15)
		end
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	if not attacker then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	local cname = creature:getName()
	local ap = attacker:getPlayer()

	-- Goshnar's Malice: reflects Physical and Death damage to attacker
	if cname == "Goshnar's Malice" and ap then
		if primaryDamage > 0 and (primaryType == COMBAT_PHYSICALDAMAGE or primaryType == COMBAT_DEATHDAMAGE) then
			ap:addHealth(-math.floor(primaryDamage * 0.5))
		end
		if secondaryDamage > 0 and (secondaryType == COMBAT_PHYSICALDAMAGE or secondaryType == COMBAT_DEATHDAMAGE) then
			ap:addHealth(-math.floor(secondaryDamage * 0.5))
		end
	-- Soul Cage: 10% reflection
	elseif cname == "Soul Cage" and ap then
		if primaryDamage > 0 then ap:addHealth(-math.floor(primaryDamage * 0.10)) end
		if secondaryDamage > 0 then ap:addHealth(-math.floor(secondaryDamage * 0.10)) end
	-- Cloak of Terror drops Blood of Cloak of Terror
	elseif cname == "Cloak of Terror" and ap and (primaryDamage > 0 or secondaryDamage > 0) then
		local pos = creature:getPosition()
		local tile = Tile(pos)
		if tile and not tile:getItemById(SoulWar.ID.BLOOD_CLOAK[1]) then
			Game.createItem(SoulWar.ID.BLOOD_CLOAK[1], 1, pos)
		end
	-- Goshnar's Cruelty defense drain mitigation
	elseif cname == "Goshnar's Cruelty" and ap then
		local drain = math.min(50, math.max(0, Game.getStorageValue(GlobalStorage.SoulWar.CrueltyDefenseDrain)))
		if drain > 0 then
			local mult = 1 + (drain / 100)
			return math.floor(primaryDamage * mult), primaryType, math.floor(secondaryDamage * mult), secondaryType
		end
	-- Goshnar's Megalomania phase transitions (Purple -> Blue -> Green)
	elseif cname == "Goshnar's Megalomania Purple" and primaryDamage > 0 then
		if creature:getHealth() - primaryDamage <= creature:getMaxHealth() * 0.66 then
			local pos = creature:getPosition()
			local hp = creature:getHealth() - primaryDamage
			creature:remove()
			local blue = Game.createMonster("Goshnar's Megalomania Blue", pos, true, true)
			if blue and hp > 0 and hp < blue:getMaxHealth() then
				blue:addHealth(-(blue:getMaxHealth() - hp))
			end
			pos:sendMagicEffect(CONST_ME_PURPLESMOKE)
			return 0, primaryType, 0, secondaryType
		end
	elseif cname == "Goshnar's Megalomania Blue" and primaryDamage > 0 then
		if creature:getHealth() - primaryDamage <= creature:getMaxHealth() * 0.33 then
			local pos = creature:getPosition()
			local hp = creature:getHealth() - primaryDamage
			creature:remove()
			local green = Game.createMonster("Goshnar's Megalomania Green", pos, true, true)
			if green and hp > 0 and hp < green:getMaxHealth() then
				green:addHealth(-(green:getMaxHealth() - hp))
			end
			pos:sendMagicEffect(CONST_ME_GREENSMOKE)
			return 0, primaryType, 0, secondaryType
		end
	end

	return primaryDamage, primaryType, secondaryDamage, secondaryType
end

function onPrepareDeath(creature, killer)
	if not creature or creature:isPlayer() then
		return true
	end
	local kPlayer = killer and killer:getPlayer()
	if not kPlayer then
		return true
	end
	-- Fourth Taint: 10% chance to heal a hunt monster on lethal blow
	if SoulWar.getTaintCount(kPlayer) >= 4 and SoulWar.isInHuntZone(creature:getPosition()) then
		if math.random(10) == 1 then
			creature:say("Health restored by the mystic powers of Zarganash!", TALKTYPE_MONSTER_SAY)
			creature:addHealth(creature:getMaxHealth())
			return false
		end
	end
	return true
end

function onThink(creature)
	if not creature or not creature:isMonster() then
		return true
	end
	local cname = creature:getName()
	if cname:find("Burning Hatred") then
		local t = Game.getStorageValue(GlobalStorage.SoulWar.BurningHatredTime)
		if t < 0 then t = 180 end
		t = t - 1
		Game.setStorageValue(GlobalStorage.SoulWar.BurningHatredTime, t)
		if t <= 0 then
			Game.setStorageValue(GlobalStorage.SoulWar.BurningHatredTime, 180)
			local pos = creature:getPosition()
			creature:say("The fire of hatred fuels Goshnar's Hatred!", TALKTYPE_MONSTER_SAY)
			pos:sendMagicEffect(CONST_ME_FIREAREA)
		end
	end
	return true
end

function onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	if not creature or creature:isPlayer() then
		return true
	end
	local cname = creature:getName()

	-- 1. 5 Mini-Bosses -> Quest Progress + Taint + Bag chance
	local mini = SoulWar.MINI_BOSSES[cname]
	if mini then
		for pid, _ in pairs(creature:getDamageMap()) do
			local p = Player(pid)
			if p then
				if p:getStorageValue(mini.storage) < 1 then
					p:setStorageValue(mini.storage, 1)
					SoulWar.addNextTaint(p)
				end
				SoulWar.awardBagChance(p, false)
			end
		end
		return true
	end

	-- 2. Goshnar's Megalomania (any final form killed)
	if cname:find("Goshnar's Megalomania") then
		for pid, _ in pairs(creature:getDamageMap()) do
			local p = Player(pid)
			if p then
				p:setStorageValue(Storage.SoulWar.MegalomaniaKilled, 1)
				local kc = math.max(0, p:getStorageValue(Storage.SoulWar.MegalomaniaKills)) + 1
				p:setStorageValue(Storage.SoulWar.MegalomaniaKills, kc)
				p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You defeated Goshnar's Megalomania! Visit the reward room north or report 'task' to Flickering Soul for the Revenant outfit.")
				SoulWar.awardBagChance(p, true)
			end
		end
		return true
	end

	-- 3. Hazardous Phantom kills (Spite access)
	if cname == "Hazardous Phantom" then
		for pid, _ in pairs(creature:getDamageMap()) do
			local p = Player(pid)
			if p then
				local c = math.max(0, p:getStorageValue(Storage.SoulWar.HazardousPhantomKills))
				if c < 20 then
					c = c + 1
					p:setStorageValue(Storage.SoulWar.HazardousPhantomKills, c)
					p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Hazardous Phantoms killed: %d/20.", c))
				end
			end
		end
		return true
	end

	-- 4. Mirrored Nightmare Apparition kills (Greed access)
	for _, ap in ipairs(SoulWar.APPARITIONS) do
		if cname == ap.name then
			for pid, _ in pairs(creature:getDamageMap()) do
				local p = Player(pid)
				if p then
					local c = math.max(0, p:getStorageValue(ap.storage))
					if c < 25 then
						c = c + 1
						p:setStorageValue(ap.storage, c)
						if c == 25 then
							p:sendTextMessage(MESSAGE_EVENT_ADVANCE, ap.name .. ": 25/25 kills completed!")
						end
					end
				end
			end
			return true
		end
	end

	-- 5. Greed monster respawn loop
	if SoulWar.GREED_POSITIONS[cname] then
		local pos = SoulWar.GREED_POSITIONS[cname]
		addEvent(function(mn, p)
			if Creature("Goshnar's Greed") then
				Game.createMonster(mn, p, true, true)
			end
		end, 6000, cname, pos)
		return true
	end

	-- 6. Soul Cage respawn (Malice)
	if cname == "Soul Cage" then
		addEvent(SoulWar.spawnSoulCage, 23000)
		return true
	end

	-- 7. Aspect of Power respawn (Megalomania)
	if cname == "Aspect of Power" then
		addEvent(function()
			local boss = Creature("Goshnar's Megalomania Purple") or Creature("Goshnar's Megalomania Blue") or Creature("Goshnar's Megalomania Green")
			if boss then
				local asp = Game.createMonster("Aspect of Power", boss:getPosition(), true, true)
				if asp then
					local out = asp:getOutfit()
					local lts = { 1143, 1144, 1145, 1146, 1147 }; out.lookType = lts[math.random(#lts)]
					asp:setOutfit(out)
				end
			end
		end, 5000)
		return true
	end

	return true
end
