if not Battlefield then
	Battlefield = {
		open = false,
		closing = false,

		wall = {
			id = 6406,

			top = Position(31419, 32508, 7),
			bottom = Position(31419, 32511, 7)
		},

		rewards = {
			-- {itemid, quantity}
			{21399, 1}, -- Golden Raid Token
		},

		minLevel = 150,

		exit = Position(32369, 32237, 7),

		teams = {
			[1] = {
				name = 'Purple',

				outfit = {
					lookType = 138,
					lookAddons = 0,
					lookHead = 109,
					lookLegs = 109,
					lookBody = 109,
					lookFeet = 109,
				},

				position = Position(31402, 32504, 7),

				players = {},
				kills = 0,
				size = 0,
			},

			[2] = {
				name = 'Green',

				outfit = {
					lookType = 138,
					lookAddons = 0,
					lookHead = 82,
					lookLegs = 82,
					lookBody = 82,
					lookFeet = 82,
				},

				position = Position(31436, 32504, 7),

				players = {},
				kills = 0,
				size = 0,
			},
		}
	}

	function Battlefield:Open()
		if self.open then return false end

		if self.teams[1].size == 0 or self.teams[2].size == 0 then
			Game.broadcastMessage("[BattleField] Evento cancelado por falta de participantes nos dois times.")
			self.closing = true
			for _, team in ipairs(self.teams) do
				local names = {}
				for name in pairs(team.players) do
					names[#names + 1] = name
				end
				for i = 1, #names do
					local player = Player(names[i])
					if player then
						self:onLeave(player)
					end
				end
			end
			self.closing = false
			self.teams[1].players, self.teams[1].size, self.teams[1].kills = {}, 0, 0
			self.teams[2].players, self.teams[2].size, self.teams[2].kills = {}, 0, 0
			return false
		end

		for y = self.wall.top.y, self.wall.bottom.y do
			local tile = Tile({x = self.wall.top.x, y = y, z = self.wall.top.z})
			if tile then
				local wall = tile:getItemById(self.wall.id)
				if wall then
					wall:remove()
				end
			end
		end
		self.open = true
		Game.broadcastMessage("[BattleField] As barreiras foram removidas! Que vença o melhor time!")
		return true
	end

	function Battlefield:Close(winner)
		if not self.open then return false end
		self.open = false
		self.closing = true

		for y = self.wall.top.y, self.wall.bottom.y do
			local tile = Tile(Position(self.wall.top.x, y, self.wall.top.z))
			if tile and not tile:getItemById(self.wall.id) then
				Game.createItem(self.wall.id, 1, Position(self.wall.top.x, y, self.wall.top.z))
			end
		end

		if not winner then
			if self.teams[1].kills > self.teams[2].kills then
				winner = 1
			elseif self.teams[1].kills < self.teams[2].kills then
				winner = 2
			end
		end

		if winner then
			Game.broadcastMessage(string.format("[BattleField] Time %s venceu o BattleField Event!", self.teams[winner].name))
		else
			Game.broadcastMessage("[BattleField] Empate! Nenhum time recebeu a recompensa.")
		end

		for teamId, team in ipairs(self.teams) do
			local names = {}
			for name in pairs(team.players) do
				names[#names + 1] = name
			end
			for i = 1, #names do
				local player = Player(names[i])
				if player then
					self:onLeave(player)
					if teamId == winner then
						for _, item in ipairs(self.rewards) do
							player:addItem(item[1], item[2])
						end
					end
				end
			end
		end

		self.closing = false
		self.teams[1].players, self.teams[1].size, self.teams[1].kills = {}, 0, 0
		self.teams[2].players, self.teams[2].size, self.teams[2].kills = {}, 0, 0
		return true
	end

	function Battlefield:findPlayer(player)
		if not player or not player:isPlayer() then
			return nil
		end
		local name = player:getName()
		return self.teams[1].players[name] or self.teams[2].players[name]
	end

	function Battlefield:onJoin(player)
		if not player or not player:isPlayer() then
			return false
		end
		if player:getLevel() < self.minLevel then
			return false
		end
		if self:findPlayer(player) then
			return false
		end

		local team
		if self.teams[1].size == self.teams[2].size then
			team = math.random(1, 2)
		elseif self.teams[1].size > self.teams[2].size then
			team = 2
		else
			team = 1
		end

		local originalOutfit = player:getOutfit()
		player:setOutfit(self.teams[team].outfit)
		player:teleportTo(self.teams[team].position)

		local info = {name = player:getName(), team = team, originalOutfit = originalOutfit}
		self.teams[team].size = self.teams[team].size + 1
		self.teams[team].players[player:getName()] = info

		Game.broadcastMessage(string.format("%s entrou no BattleField Event (Time %s)!", info.name, self.teams[team].name))

		player:registerEvent("BFPrepareDeath")
		player:registerEvent("BFHealthChange")
		player:registerEvent("BFManaChange")
		player:registerEvent("BFLogout")

		return true
	end

	function Battlefield:onLeave(player)
		local info = self:findPlayer(player)
		if not info then return false end
		player:unregisterEvent("BFHealthChange")
		player:unregisterEvent("BFPrepareDeath")
		player:unregisterEvent("BFManaChange")
		player:unregisterEvent("BFLogout")

		if info.originalOutfit then
			player:setOutfit(info.originalOutfit)
		end

		Game.broadcastMessage(string.format("%s saiu do BattleField Event!", info.name))

		player:teleportTo(self.exit)
		self.teams[info.team].size = math.max(0, self.teams[info.team].size - 1)
		self.teams[info.team].players[info.name] = nil

		player:addHealth(player:getMaxHealth())
		player:addMana(player:getMaxMana())
		player:removeCondition(CONDITION_INFIGHT)

		if not self.closing and self.open and self.teams[info.team].size == 0 then
			self:Close(info.team == 1 and 2 or 1)
		end
		return true
	end

	function Battlefield:onDeath(player, killer)
		local info = self:findPlayer(player)
		if not info then return false end
		if killer and killer:isPlayer() then
			local killerInfo = self:findPlayer(killer)
			if killerInfo and killerInfo.team ~= info.team then
				local killerTeam = self.teams[killerInfo.team]
				killerTeam.kills = killerTeam.kills + 1
			end
		end
		self:onLeave(player)
		return true
	end
end
