if g_game and not g_game.equipItemId and g_game.equipItem and Item and Item.create then
  g_game.equipItemId = function(itemId, subType)
    local item = Item.create(itemId, subType or 0)
    if not item then return false end
    return g_game.equipItem(item)
  end
end

local context = G.botContext
if not context then
  return
end

-- Migrate untouched legacy vBot tool defaults (9596 = Squeezing Gear Client ID)
-- to standard basic tools (Rope 3003, Shovel 3457, Machete 3308, Scythe 3453).
if type(context.storage) == "table" and not context.storage._otToolsMigratedV1 then
  if type(context.storage.extras) == "table" then
    local ex = context.storage.extras
    local hasUniversalTool = g_game and g_game.findItemInContainers and g_game.findItemInContainers(9596, -1) ~= nil
    if not hasUniversalTool and ex.rope == 9596 and ex.shovel == 9596 and ex.machete == 9596 and ex.scythe == 9596 then
      ex.rope = 3003
      ex.shovel = 3457
      ex.machete = 3308
      ex.scythe = 3453
      if context.saveConfig then
        pcall(context.saveConfig)
      end
    end
    context.storage._otToolsMigratedV1 = true
  end
end

if not G._closedBagsUserConfigsMigratedV2 and g_resources and g_resources.fileExists and g_resources.readFileContents and g_resources.writeFileContents then
  G._closedBagsUserConfigsMigratedV2 = true

  local vbotPatches = {
    ["vBot/HealBot.lua"] = {
      {
        old = "  for _, entry in pairs(currentSettings.itemTable) do\n    local item = findItem(entry.item)\n    if (not currentSettings.Visible or item) and entry.enabled then",
        new = "  for _, entry in pairs(currentSettings.itemTable) do\n    local item = findItem(entry.item)\n    local available = item or (hasItem and hasItem(entry.item))\n    if (not currentSettings.Visible or available) and entry.enabled then"
      },
      {
        old = "        if entry.sign == \"=\" and hp() == tonumberentry.value then",
        new = "        if entry.sign == \"=\" and hp() == tonumber(entry.value) then"
      }
    },
    ["vBot/AttackBot.lua"] = {
      {
        old = "or (entry.itemId > 100 and (not currentSettings.Visible or findItem(entry.itemId))) then",
        new = "or (entry.itemId > 100 and (not currentSettings.Visible or (hasItem and hasItem(entry.itemId)) or findItem(entry.itemId))) then"
      }
    },
    ["vBot/new_healer.lua"] = {
      {
        old = "if action.mana and findItem(manaItem) and mana <= normalHeal and dist <= itemRange and now - lastItemUse > 1000 then",
        new = "if action.mana and ((hasItem and hasItem(manaItem)) or findItem(manaItem)) and mana <= normalHeal and dist <= itemRange and now - lastItemUse > 1000 then"
      },
      {
        old = "if action.health and findItem(healItem) and health <= normalHeal and dist <= itemRange and now - lastItemUse > 1000 then",
        new = "if action.health and ((hasItem and hasItem(healItem)) or findItem(healItem)) and health <= normalHeal and dist <= itemRange and now - lastItemUse > 1000 then"
      }
    },
    ["vBot/Sio.lua"] = {
      {
        old = "elseif findItem(config.id) and distanceFromPlayer(spec:getPosition()) <= config.distance then",
        new = "elseif ((hasItem and hasItem(config.id)) or findItem(config.id)) and distanceFromPlayer(spec:getPosition()) <= config.distance then"
      }
    },
    ["vBot/combo.lua"] = {
      {
        old = "if config.attackItemEnabled and config.item and config.item > 100 and findItem(config.item) then",
        new = "if config.attackItemEnabled and config.item and config.item > 100 and ((hasItem and hasItem(config.item)) or findItem(config.item)) then"
      },
      {
        old = "if config.serverTriggers and name:lower() ~= player:getName():lower() and name:lower() == config.serverLeader:lower() and config.attackItemEnabled and config.item and findItem(config.item) then",
        new = "if config.serverTriggers and name:lower() ~= player:getName():lower() and name:lower() == config.serverLeader:lower() and config.attackItemEnabled and config.item and ((hasItem and hasItem(config.item)) or findItem(config.item)) then"
      }
    },
    ["vBot/extras.lua"] = {
      {
        old = "if chosen and chosen >= 100 and findItem(chosen) then",
        new = "if chosen and chosen >= 100 and ((hasItem and hasItem(chosen)) or findItem(chosen)) then"
      },
      {
        old = "if fallbackId ~= chosen and findItem(fallbackId) then",
        new = "if fallbackId ~= chosen and ((hasItem and hasItem(fallbackId)) or findItem(fallbackId)) then"
      },
      {
        old = "if table.find(knifeBodies, item:getId()) and findItem(5908) then",
        new = "if table.find(knifeBodies, item:getId()) and ((hasItem and hasItem(5908)) or findItem(5908)) then"
      },
      {
        old = "if table.find(stakeBodies, item:getId()) and findItem(5942) then",
        new = "if table.find(stakeBodies, item:getId()) and ((hasItem and hasItem(5942)) or findItem(5942)) then"
      },
      {
        old = "if table.find(fishingBodies, item:getId()) and findItem(3483) then",
        new = "if table.find(fishingBodies, item:getId()) and ((hasItem and hasItem(3483)) or findItem(3483)) then"
      }
    },
    ["vBot/Equipper.lua"] = {
      {
        old = "    if g_game.getClientVersion() >= 910 then\n        -- new tibia\n        return g_game.equipItemId(id)\n    else\n        -- old tibia\n        local item = findItem(id)\n        return moveToSlot(item, slot)\n    end",
        new = "    if moveToSlot then\n        local item = findItem(id)\n        if item then\n            return moveToSlot(item, slot)\n        elseif hasItem and hasItem(id) then\n            return moveToSlot(id, slot)\n        end\n    end\n    if g_game.getClientVersion() >= 910 and g_game.equipItemId then\n        return g_game.equipItemId(id)\n    end\n    local item = findItem(id)\n    return item and moveToSlot(item, slot) or false"
      },
      {
        old = "                            if rule.visible then\n                                if findItem(item) then",
        new = "                            if rule.visible then\n                                if (hasItem and hasItem(item)) or findItem(item) then"
      }
    },
    ["vBot/equip.lua"] = {
      {
        old = "macro(250, function()\n  local containers = g_game.getContainers()\n  for index, autoEquip in ipairs(storage.autoEquip) do\n    if autoEquip.on then\n      local slotItem = getSlot(autoEquip.slot)\n      if not slotItem or (slotItem:getId() ~= autoEquip.item1 and slotItem:getId() ~= autoEquip.item2) then\n        for _, container in pairs(containers) do\n          for __, item in ipairs(container:getItems()) do\n            if item:getId() == autoEquip.item1 or item:getId() == autoEquip.item2 then\n              g_game.move(item, {x=65535, y=autoEquip.slot, z=0}, item:getCount())\n              delay(1000) -- don't call it too often      \n              return\n            end\n          end\n        end\n      end\n    end\n  end\nend)",
        new = "macro(250, function()\n  for index, autoEquip in ipairs(storage.autoEquip) do\n    if autoEquip.on and autoEquip.slot and autoEquip.slot > 0 then\n      local slotItem = getSlot(autoEquip.slot)\n      local slotId = slotItem and slotItem:getId() or 0\n      if slotId ~= autoEquip.item1 and slotId ~= autoEquip.item2 then\n        local item1 = tonumber(autoEquip.item1) or 0\n        local item2 = tonumber(autoEquip.item2) or 0\n        if item1 >= 100 and (findItem(item1) or (hasItem and hasItem(item1))) then\n          moveToSlot(item1, autoEquip.slot)\n          delay(1200)\n          return\n        elseif item2 >= 100 and (findItem(item2) or (hasItem and hasItem(item2))) then\n          moveToSlot(item2, autoEquip.slot)\n          delay(1200)\n          return\n        end\n      end\n    end\n  end\nend)"
      }
    },
    ["vBot/eat_food.lua"] = {
      {
        old = "macro(500, \"Eat Food\", function()\n  if player:getRegenerationTime() > 400 or not storage.foodItems[1] then return end\n  -- search for food in containers\n  for _, container in pairs(g_game.getContainers()) do\n    for __, item in ipairs(container:getItems()) do\n      for i, foodItem in ipairs(storage.foodItems) do\n        if item:getId() == foodItem.id then\n          return g_game.use(item)\n        end\n      end\n    end\n  end\nend)",
        new = "macro(500, \"Eat Food\", function()\n  if player:getRegenerationTime() > 400 or not storage.foodItems[1] then return end\n  -- search for food in open containers\n  for _, container in pairs(g_game.getContainers()) do\n    for __, item in ipairs(container:getItems()) do\n      for i, foodItem in ipairs(storage.foodItems) do\n        if item:getId() == foodItem.id then\n          return g_game.use(item)\n        end\n      end\n    end\n  end\n  -- fallback: eat food inside closed bags via hotkey / closed_bags\n  for _, foodItem in ipairs(storage.foodItems) do\n    if foodItem.id and foodItem.id >= 100 and ((hasItem and hasItem(foodItem.id)) or false) then\n      return use(foodItem.id)\n    end\n  end\nend)"
      }
    },
    ["vBot/vlib.lua"] = {
      {
        old = "function dropItem(idOrObject)\n    if type(idOrObject) == \"number\" then\n        idOrObject = findItem(idOrObject)\n    end\n\n    g_game.move(idOrObject, pos(), idOrObject:getCount())\nend",
        new = "function dropItem(idOrObject)\n    if type(idOrObject) == \"number\" then\n        idOrObject = findItem(idOrObject)\n    end\n    if not idOrObject then return end\n\n    g_game.move(idOrObject, pos(), idOrObject:getCount())\nend"
      },
      {
        old = "function itemAmount(id)\n    return player:getItemsCount(id)\nend",
        new = "function itemAmount(id, subType)\n    if type(id) ~= \"number\" or id < 100 or not g_game.isOnline() then\n        return 0\n    end\n    return player:getItemsCount(id, subType)\nend"
      }
    }
  }

  local cavebotPatches = {
    ["hp.lua"] = {
      {
        old = "  -- can't find any food, try to eat random item using hotkey\n  if g_game.getClientVersion() < 780 then return end -- hotkey's dont work on old tibia",
        new = "  -- can't find in open containers, try closed bags safely\n  for _, foodItem in ipairs(storage.foodItems) do\n    if foodItem.id and foodItem.id >= 100 and hasItem and hasItem(foodItem.id) then\n      return use(foodItem.id)\n    end\n  end\n  if g_game.getClientVersion() < 780 then return end -- hotkey's dont work on old tibia"
      },
      {
        old = "macro(250, function()\n  local containers = g_game.getContainers()\n  for index, autoEquip in ipairs(storage.autoEquip) do\n    if autoEquip.on then\n      local slotItem = getSlot(autoEquip.slot)\n      if not slotItem or (slotItem:getId() ~= autoEquip.item1 and slotItem:getId() ~= autoEquip.item2) then\n        for _, container in pairs(containers) do\n          for __, item in ipairs(container:getItems()) do\n            if item:getId() == autoEquip.item1 or item:getId() == autoEquip.item2 then\n              g_game.move(item, {x=65535, y=autoEquip.slot, z=0}, item:getCount())\n              delay(1000) -- don't call it too often      \n              return\n            end\n          end\n        end\n      end\n    end\n  end\nend)",
        new = "macro(250, function()\n  for index, autoEquip in ipairs(storage.autoEquip) do\n    if autoEquip.on and autoEquip.slot and autoEquip.slot > 0 then\n      local slotItem = getSlot(autoEquip.slot)\n      local slotId = slotItem and slotItem:getId() or 0\n      if slotId ~= autoEquip.item1 and slotId ~= autoEquip.item2 then\n        local item1 = tonumber(autoEquip.item1) or 0\n        local item2 = tonumber(autoEquip.item2) or 0\n        if item1 >= 100 and (findItem(item1) or (hasItem and hasItem(item1))) then\n          moveToSlot(item1, autoEquip.slot)\n          delay(1200)\n          return\n        elseif item2 >= 100 and (findItem(item2) or (hasItem and hasItem(item2))) then\n          moveToSlot(item2, autoEquip.slot)\n          delay(1200)\n          return\n        end\n      end\n    end\n  end\nend)"
      }
    }
  }

  local function applyPatches(configName, patchMap)
    if not g_resources.directoryExists("/bot/" .. configName) then
      return
    end
    for relPath, rules in pairs(patchMap) do
      local fullPath = "/bot/" .. configName .. "/" .. relPath
      if g_resources.fileExists(fullPath) then
        local okRead, content = pcall(g_resources.readFileContents, fullPath)
        if okRead and type(content) == "string" and #content > 0 then
          local useCRLF = content:find("\r\n", 1, true) ~= nil
          local norm = useCRLF and content:gsub("\r\n", "\n") or content
          local changed = false
          for _, rule in ipairs(rules) do
            local searchFrom = 1
            while true do
              local s, e = norm:find(rule.old, searchFrom, true)
              if not s then
                break
              end
              norm = norm:sub(1, s - 1) .. rule.new .. norm:sub(e + 1)
              searchFrom = s + #rule.new
              changed = true
            end
          end
          if changed then
            local out = useCRLF and norm:gsub("\n", "\r\n") or norm
            pcall(g_resources.writeFileContents, fullPath, out)
          end
        end
      end
    end
  end

  pcall(applyPatches, "vBot_4.8", vbotPatches)
  pcall(applyPatches, "vBot_4.7", vbotPatches)
  pcall(applyPatches, "cavebot_1.3", cavebotPatches)
end

if not G._closedBagsUserConfigsMigratedV3 and g_resources and g_resources.fileExists and g_resources.readFileContents and g_resources.writeFileContents then
  G._closedBagsUserConfigsMigratedV3 = true

  local v3Patches = {
    ["vBot/new_healer.lua"] = {
      {
        old = "if action.mana and ((hasItem and hasItem(manaItem)) or findItem(manaItem)) and mana <= normalHeal and dist <= itemRange and now - lastItemUse > 1000 then",
        new = "if action.mana and manaItem and manaItem >= 100 and (g_game.getClientVersion() >= 780 or (hasItem and hasItem(manaItem)) or findItem(manaItem)) and mana <= normalHeal and dist <= itemRange and now - lastItemUse > 1000 then"
      },
      {
        old = "if action.health and ((hasItem and hasItem(healItem)) or findItem(healItem)) and health <= normalHeal and dist <= itemRange and now - lastItemUse > 1000 then",
        new = "if action.health and healItem and healItem >= 100 and (g_game.getClientVersion() >= 780 or (hasItem and hasItem(healItem)) or findItem(healItem)) and health <= normalHeal and dist <= itemRange and now - lastItemUse > 1000 then"
      }
    },
    ["vBot/Sio.lua"] = {
      {
        old = "elseif ((hasItem and hasItem(config.id)) or findItem(config.id)) and distanceFromPlayer(spec:getPosition()) <= config.distance then",
        new = "elseif config.id and config.id >= 100 and (g_game.getClientVersion() >= 780 or (hasItem and hasItem(config.id)) or findItem(config.id)) and distanceFromPlayer(spec:getPosition()) <= config.distance then"
      }
    },
    ["vBot/combo.lua"] = {
      {
        old = "if config.attackItemEnabled and config.item and config.item > 100 and ((hasItem and hasItem(config.item)) or findItem(config.item)) then",
        new = "if config.attackItemEnabled and config.item and config.item > 100 and (g_game.getClientVersion() >= 780 or (hasItem and hasItem(config.item)) or findItem(config.item)) then"
      },
      {
        old = "if config.serverTriggers and name:lower() ~= player:getName():lower() and name:lower() == config.serverLeader:lower() and config.attackItemEnabled and config.item and ((hasItem and hasItem(config.item)) or findItem(config.item)) then",
        new = "if config.serverTriggers and name:lower() ~= player:getName():lower() and name:lower() == config.serverLeader:lower() and config.attackItemEnabled and config.item and config.item > 100 and (g_game.getClientVersion() >= 780 or (hasItem and hasItem(config.item)) or findItem(config.item)) then"
      }
    },
    ["vBot/Equipper.lua"] = {
      {
        old = "    if moveToSlot then\n        local item = findItem(id)\n        if item then\n            return moveToSlot(item, slot)\n        elseif hasItem and hasItem(id) then\n            return moveToSlot(id, slot)\n        end\n    end\n    if g_game.getClientVersion() >= 910 and g_game.equipItemId then\n        return g_game.equipItemId(id)\n    end\n    local item = findItem(id)\n    return item and moveToSlot(item, slot) or false",
        new = "    local item = findItem(id)\n    if item and moveToSlot then\n        return moveToSlot(item, slot)\n    end\n    if g_game.getClientVersion() >= 910 and g_game.equipItemId then\n        return g_game.equipItemId(id)\n    end\n    if moveToSlot and hasItem and hasItem(id) then\n        return moveToSlot(id, slot)\n    end\n    return false"
      }
    },
    ["vBot/Containers.lua"] = {
      {
        old = "onContainerOpen(function(container, previousContainer)\n    if not container.window then return end\n    local containerWindow = container.window\n    if not previousContainer then\n        containerWindow:setContentHeight(34)\n    end",
        new = "onContainerOpen(function(container, previousContainer)\n    if not container or not container.window then return end\n    if G and G._closedBagsTempIds and G._closedBagsTempIds[container:getId()] then return end\n    local containerWindow = container.window"
      }
    }
  }

  local function applyV3(configName)
    if not g_resources.directoryExists("/bot/" .. configName) then
      return
    end
    for relPath, rules in pairs(v3Patches) do
      local fullPath = "/bot/" .. configName .. "/" .. relPath
      if g_resources.fileExists(fullPath) then
        local okRead, content = pcall(g_resources.readFileContents, fullPath)
        if okRead and type(content) == "string" and #content > 0 then
          local useCRLF = content:find("\r\n", 1, true) ~= nil
          local norm = useCRLF and content:gsub("\r\n", "\n") or content
          local changed = false
          for _, rule in ipairs(rules) do
            local searchFrom = 1
            while true do
              local s, e = norm:find(rule.old, searchFrom, true)
              if not s then break end
              norm = norm:sub(1, s - 1) .. rule.new .. norm:sub(e + 1)
              searchFrom = s + #rule.new
              changed = true
            end
          end
          if changed then
            local out = useCRLF and norm:gsub("\n", "\r\n") or norm
            pcall(g_resources.writeFileContents, fullPath, out)
          end
        end
      end
    end
  end

  pcall(applyV3, "vBot_4.8")
  pcall(applyV3, "vBot_4.7")
end

if not G._closedBagsUserConfigsMigratedV4 and g_resources and g_resources.fileExists and g_resources.readFileContents and g_resources.writeFileContents then
  G._closedBagsUserConfigsMigratedV4 = true

  local v4OpenNextNew = [[                if entry.openNext then
                    local parentCid = container:getId()
                    for i, item in ipairs(container:getItems()) do
                        if item:getId() == entry.item then
                            local slot0 = i - 1
                            local d = openDelay
                            openDelay = openDelay + 250
                            schedule(d, function()
                                if not g_game.isOnline() then return end
                                local liveParent = g_game.getContainer(parentCid)
                                if not liveParent then return end
                                local targetItem = liveParent:getItem(slot0)
                                if not targetItem or targetItem:getId() ~= entry.item or not targetItem:isContainer() then return end
                                if G and G._closedBagsStore then
                                    local charName = g_game.getCharacterName and g_game.getCharacterName() or ""
                                    local cache = charName ~= "" and G._closedBagsStore[charName] or nil
                                    local parentKey = cache and cache.openPaths and cache.openPaths[parentCid] or nil
                                    if parentKey then
                                        local childKey = parentKey .. "/" .. tostring(slot0)
                                        for ocid, mappedKey in pairs(cache.openPaths) do
                                            if mappedKey == childKey and g_game.getContainer(ocid) then
                                                return
                                            end
                                        end
                                    end
                                end
                                g_game.open(targetItem)
                            end)
                        end
                    end
                end]]

  local v4Patches = {
    ["vBot/Containers.lua"] = {
      {
        old = "onContainerOpen(function(container, previousContainer)\n    if not container.window then return end\n    local containerWindow = container.window",
        new = "onContainerOpen(function(container, previousContainer)\n    if not container or not container.window then return end\n    if G and G._closedBagsTempIds and G._closedBagsTempIds[container:getId()] then return end\n    local containerWindow = container.window"
      },
      {
        old = "                if entry.openNext then\n                    for i, item in ipairs(container:getItems()) do\n                        if item:getId() == entry.item then\n                            local scheduledItem = item\n                            local d = openDelay\n                            openDelay = openDelay + 250\n                            schedule(d, function()\n                                if scheduledItem and g_game.isOnline() then\n                                    g_game.open(scheduledItem)\n                                end\n                            end)\n                        end\n                    end\n                end",
        new = v4OpenNextNew
      }
    },
    ["targetbot/looting.lua"] = {
      {
        old = "  container.lootContainer = false\n  g_game.close(container)",
        new = "  local wasLoot = container.lootContainer == true\n  container.lootContainer = false\n  if wasLoot and not (G and G._closedBagsPlayerIds and G._closedBagsPlayerIds[container:getId()]) then\n    g_game.close(container)\n  end"
      }
    }
  }

  local function applyV4(configName)
    if not g_resources.directoryExists("/bot/" .. configName) then
      return
    end
    for relPath, rules in pairs(v4Patches) do
      local fullPath = "/bot/" .. configName .. "/" .. relPath
      if g_resources.fileExists(fullPath) then
        local okRead, content = pcall(g_resources.readFileContents, fullPath)
        if okRead and type(content) == "string" and #content > 0 then
          local useCRLF = content:find("\r\n", 1, true) ~= nil
          local norm = useCRLF and content:gsub("\r\n", "\n") or content
          local changed = false
          for _, rule in ipairs(rules) do
            local searchFrom = 1
            while true do
              local s, e = norm:find(rule.old, searchFrom, true)
              if not s then break end
              norm = norm:sub(1, s - 1) .. rule.new .. norm:sub(e + 1)
              searchFrom = s + #rule.new
              changed = true
            end
          end
          if changed then
            local out = useCRLF and norm:gsub("\n", "\r\n") or norm
            pcall(g_resources.writeFileContents, fullPath, out)
          end
        end
      end
    end
  end

  pcall(applyV4, "vBot_4.8")
  pcall(applyV4, "vBot_4.7")
  pcall(applyV4, "cavebot_1.3")
end
