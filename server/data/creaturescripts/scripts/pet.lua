--By Igor Labanca
--Fixes by Leu (jlcvp)

local petNames = {
	[1] = 'thundergiant',
	[2] = 'grovebeast',
	[3] = 'emberwing',
	[4] = 'skullfrost',
	[5] = 'omniphant',
	[6] = 'moonhunter'
}

local vocationPetMap = {
	[5] = 'thundergiant', [11] = 'thundergiant', [12] = 'thundergiant', [19] = 'thundergiant',
	[6] = 'grovebeast', [13] = 'grovebeast', [14] = 'grovebeast',
	[7] = 'emberwing', [15] = 'emberwing', [16] = 'emberwing',
	[8] = 'skullfrost', [17] = 'skullfrost', [18] = 'skullfrost',
	[22] = 'moonhunter',
	[21] = 'omniphant', [23] = 'omniphant', [24] = 'omniphant'
}

local STORAGE_PET = Storage.PetSummon

function onLogin(cid)
	local player = Player(cid)
	if not player then
		return true
	end

	local vocationId = player:getVocation():getId()
	local savedExpiry = player:getStorageValue(STORAGE_PET) or 0
	local lastLogout = player:getLastLogout() or 0
	local petTimeLeft = savedExpiry - lastLogout

	if savedExpiry > 0 and petTimeLeft > 0 then
		local pet = vocationPetMap[vocationId]
		if pet then
			local position = player:getPosition()
			local summonpet = Game.createMonster(pet, position, true, true)
			if summonpet then
				player:addSummon(summonpet)
				local deltaSpeed = math.max(player:getBaseSpeed() - summonpet:getBaseSpeed(), 0)
				if deltaSpeed > 0 then
					summonpet:changeSpeed(deltaSpeed)
				end
				player:setStorageValue(STORAGE_PET, os.time() + petTimeLeft)
				summonpet:registerEvent('petdeath')
				position:sendMagicEffect(CONST_ME_MAGIC_BLUE)
			end
		else
			player:setStorageValue(STORAGE_PET, 0)
		end
	elseif savedExpiry > 0 then
		player:setStorageValue(STORAGE_PET, 0)
	end
	return true
end

function onThink(cid, interval, item, position, lastPosition, fromPosition, toPosition)
	local player = Player(cid)
	if not player then
		return true
	end

	local expiry = player:getStorageValue(STORAGE_PET) or 0
	if expiry > 0 and expiry <= os.time() then
		local summons = player:getSummons()
		if summons then
			for _, summon in ipairs(summons) do
				local mType = summon:getType()
				if (mType and mType:isPet()) or table.contains(petNames, summon:getName():lower()) then
					summon:getPosition():sendMagicEffect(CONST_ME_POFF)
					summon:remove()
				end
			end
		end
		player:setStorageValue(STORAGE_PET, 0)
	end
	return true
end

function onDeath(creature, corpse, lasthitkiller, mostdamagekiller, lasthitunjustified, mostdamageunjustified)
	local player = creature:getMaster()
	if not player or not player:isPlayer() then
		return true
	end

	local mType = creature:getType()
	if (mType and mType:isPet()) or table.contains(petNames, creature:getName():lower()) then
		player:setStorageValue(STORAGE_PET, 0)
	end

	return true
end
