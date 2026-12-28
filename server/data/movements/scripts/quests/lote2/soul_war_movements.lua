-- Lote 2: Soul War Movements

local function samePos(a, b)
	return a.x == b.x and a.y == b.y and a.z == b.z
end

function onStepIn(creature, item, position, fromPosition)
	local iid = item:getId()
	local aid = item:getActionId()

	-- Monster/Player interactions on pools / corpses / remains
	if creature:isMonster() then
		local cname = creature:getName()
		-- Cloak of Terror heals on Blood of Cloak of Terror
		for _, bid in ipairs(SoulWar.ID.BLOOD_CLOAK) do
			if iid == bid and cname == "Cloak of Terror" then
				creature:addHealth(math.random(1500, 2000))
				item:remove()
				return true
			end
		end
		-- Greed Vortex recycles Weak/Strong/Powerful Soul & Greedbeast
		if (iid == SoulWar.ID.VORTEX_INACTIVE or iid == SoulWar.ID.VORTEX_ACTIVE) and SoulWar.GREED_POSITIONS[cname] then
			if cname == "Greedbeast" then
				return true
			end
			if iid == SoulWar.ID.VORTEX_ACTIVE then
				local dest = SoulWar.GREED_POSITIONS[cname]
				creature:remove()
				item:transform(SoulWar.ID.VORTEX_INACTIVE)
				position:sendMagicEffect(CONST_ME_MORTAREA)
				Game.createMonster(cname, dest, true, true)
			end
			return true
		end
		return true
	end

	local player = creature:getPlayer()
	if not player then
		return true
	end
	local godBypass = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(player)

	-- 1. 5 Soul War Hunt Portals (aid 59701)
	if aid == 59701 then
		if not godBypass and player:getLevel() < 250 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need level 250 to enter Soul War.")
			player:teleportTo(fromPosition, true)
			return false
		end
		if not godBypass and player:getStorageValue(Storage.SoulWar.TeleportAccess) < 1 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Talk to Flickering Soul ('task' -> 'yes') before entering the Soul War hunting grounds.")
			player:teleportTo(fromPosition, true)
			return false
		end
		for _, p in ipairs(SoulWar.HUNT_PORTALS) do
			if samePos(position, p.from) then
				fromPosition:sendMagicEffect(CONST_ME_TELEPORT)
				player:teleportTo(p.to)
				p.to:sendMagicEffect(CONST_ME_TELEPORT)
				return true
			end
		end
		return true
	end

	-- 2. Goshnar's Megalomania Portal (aid 59702)
	if aid == 59702 then
		if not godBypass and player:getLevel() < 250 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need level 250 to enter.")
			player:teleportTo(fromPosition, true)
			return false
		end
		local missing = {}
		for _, info in pairs(SoulWar.MINI_BOSSES) do
			if player:getStorageValue(info.storage) < 1 then
				table.insert(missing, info.label)
			end
		end
		if not godBypass and #missing > 0 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You still need to defeat: " .. table.concat(missing, ", ") .. ".")
			player:teleportTo(fromPosition, true)
			return false
		end
		local dest = Position(33683, 31634, 14)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- 3. Reward Room Portal (aid 59703)
	if aid == 59703 then
		if not godBypass and player:getStorageValue(Storage.SoulWar.MegalomaniaKilled) < 1 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Only warriors who defeated Goshnar's Megalomania can access the reward room.")
			player:teleportTo(fromPosition, true)
			return false
		end
		local dest = Position(33621, 31411, 10)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- 4. Malice Boss Access (aid 59705)
	if aid == 59705 then
		local dest = Position(33685, 31599, 14)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- 5. Spite Boss Access (aid 59706)
	if aid == 59706 then
		local kills = math.max(0, player:getStorageValue(Storage.SoulWar.HazardousPhantomKills))
		if not godBypass and kills < 20 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You have killed %d/20 Hazardous Phantoms needed to challenge Goshnar's Spite.", kills))
			player:teleportTo(fromPosition, true)
			return false
		end
		local dest = Position(33780, 31634, 14)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- 6. Greed Boss Access (aid 59707)
	if aid == 59707 then
		local msg = {}
		local ok = true
		for _, ap in ipairs(SoulWar.APPARITIONS) do
			local c = math.max(0, player:getStorageValue(ap.storage))
			if c < 25 then
				ok = false
			end
			table.insert(msg, string.format("%s: %d/25", ap.name, math.min(25, c)))
		end
		if not godBypass and not ok then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Mirrored Nightmare progress - " .. table.concat(msg, " | "))
			player:teleportTo(fromPosition, true)
			return false
		end
		local dest = Position(33782, 31665, 14)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- 7. Cruelty 3-Floor Access Portals (aid 59710)
	if aid == 59710 then
		for _, cp in ipairs(SoulWar.CRUELTY_PORTALS) do
			if samePos(position, cp.from) then
				local access = math.max(0, player:getStorageValue(Storage.SoulWar.CrueltyFloorAccess))
				local eng = math.max(0, player:getStorageValue(Storage.SoulWar.PulsatingEnergyCount))
				if not godBypass and access < cp.req then
					player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You need more Pulsating Energies for the %s (%d/%d).", cp.name, eng, cp.needed))
					player:teleportTo(fromPosition, true)
					return false
				end
				player:teleportTo(cp.to)
				cp.to:sendMagicEffect(CONST_ME_TELEPORT)
				return true
			end
		end
		return true
	end

	-- 8. Claustrophobic Inferno Sand Timer Raids (aid 59711)
	if aid == 59711 then
		for idx, r in ipairs(SoulWar.RAIDS) do
			if position.z == r.z and position.y == r.yTrigger and position.x >= r.xMin and position.x <= r.xMax then
				if fromPosition.y ~= (idx % 2 ~= 0 and position.y + 1 or position.y - 1) then
					if Game.getStorageValue(r.global) <= os.time() then
						Game.setStorageValue(r.global, os.time() + 120)
						player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The Claustrophobic Inferno ambush begins! Survive the Brachiodemons!")
						for _, sp in ipairs(r.spawns) do
							Game.createMonster("Brachiodemon", sp, true, true)
						end
					end
				end
				return true
			end
		end
		return true
	end

	-- 9. Ebb and Flow 173 Boat Crossing Tiles (aid 59712)
	if aid == 59712 then
		for _, entry in ipairs(SoulWar.BOAT_TELEPORTS) do
			local reg, dest = entry[1], entry[2]
			if position.x == reg[1] and position.y == reg[2] and position.z == reg[3] then
				local toPos = Position(dest[1], dest[2], dest[3])
				player:teleportTo(toPos)
				toPos:sendMagicEffect(CONST_ME_TELEPORT)
				return true
			end
		end
		return true
	end

	-- 10. Pulsating Energy (37013)
	if iid == SoulWar.ID.PULSATING_ENERGY then
		local eng = math.max(0, player:getStorageValue(Storage.SoulWar.PulsatingEnergyCount)) + 1
		local acc = math.max(0, player:getStorageValue(Storage.SoulWar.CrueltyFloorAccess))
		player:setStorageValue(Storage.SoulWar.PulsatingEnergyCount, eng)
		if acc == 0 and eng >= 40 then
			player:setStorageValue(Storage.SoulWar.CrueltyFloorAccess, 1)
			player:setStorageValue(Storage.SoulWar.PulsatingEnergyCount, 0)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You unlocked the first floor of Furious Crater!")
		elseif acc == 1 and eng >= 55 then
			player:setStorageValue(Storage.SoulWar.CrueltyFloorAccess, 2)
			player:setStorageValue(Storage.SoulWar.PulsatingEnergyCount, 0)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You unlocked the second floor of Furious Crater!")
		elseif acc == 2 and eng >= 70 then
			player:setStorageValue(Storage.SoulWar.CrueltyFloorAccess, 3)
			player:setStorageValue(Storage.SoulWar.PulsatingEnergyCount, 0)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You unlocked Goshnar's Cruelty Sanctum!")
		end
		item:remove()
		position:sendMagicEffect(CONST_ME_ENERGYHIT)
		return true
	end

	-- 11. Blood of Cloak of Terror (36924, 37014, 37015)
	for idx, bid in ipairs(SoulWar.ID.BLOOD_CLOAK) do
		if iid == bid then
			local pct = (idx == 1 and 0.10) or (idx == 2 and 0.25) or 0.50
			local dmg = math.floor(player:getMaxHealth() * pct)
			doTargetCombatHealth(0, player, COMBAT_ENERGYDAMAGE, -dmg, -dmg, CONST_ME_ENERGYAREA)
			item:remove()
			return true
		end
	end

	-- 12. Dead Weeping Soul Corpse (36945)
	if iid == SoulWar.ID.WEEPING_SOUL_CORPSE then
		local spite = Creature("Goshnar's Spite")
		if spite and math.random(100) <= 25 then
			spite:addHealth(math.floor(spite:getMaxHealth() * 0.05))
		end
		local cond = Condition(CONDITION_OUTFIT)
		cond:setOutfit({ lookType = 286 })
		cond:setTicks(14000)
		player:addCondition(cond)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You are soaked by tears of the weeping soul!")
		item:remove()
		return true
	end

	-- 13. Searing Fire (36946)
	if iid == SoulWar.ID.SEARING_FIRE then
		local cd = player:getStorageValue(Storage.SoulWar.SpiteFireCooldown)
		if cd > os.time() then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Your soul needs %d more seconds to recover before stomping fire again.", cd - os.time()))
			return true
		end
		player:setStorageValue(Storage.SoulWar.SpiteFireCooldown, os.time() + 45)
		item:remove()
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You stomped out the Searing Fire in time!")
		position:sendMagicEffect(CONST_ME_POFF)
		return true
	end

	-- 14. Condensed Remorse (36886) & Necromantic Remains (36999)
	if iid == SoulWar.ID.CONDENSED_REMORSE or iid == SoulWar.ID.NECROMANTIC_REMAINS then
		item:remove()
		position:sendMagicEffect(CONST_ME_HOLYAREA)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The dread calms around you.")
		return true
	end

	-- 15. Dead Aspect of Power (36994)
	if iid == SoulWar.ID.DEAD_ASPECT then
		item:transform(SoulWar.ID.CLEANSED_SANITY)
		position:sendMagicEffect(CONST_ME_HOLYAREA)
		return true
	end

	return true
end
