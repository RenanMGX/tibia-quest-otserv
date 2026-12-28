setDefaultTab("HP")

-- Gravity Monk: Cura, Debuffs & Potions (Monk / Exalted / Storm / Jade)
UI.Label("Gravity Monk - Cura & Potions")

if type(storage.gmAutoHealOn) ~= "boolean" then
  storage.gmAutoHealOn = true
end
if tostring(storage.gmHealSpellPct or ""):match("^%d+$") == nil then
  storage.gmHealSpellPct = "85"
end
if tostring(storage.gmHealPotPct or ""):match("^%d+$") == nil then
  storage.gmHealPotPct = "65"
end
if tostring(storage.gmManaPotPct or ""):match("^%d+$") == nil then
  storage.gmManaPotPct = "60"
end

local function clampPct(val, fallback)
  local n = tonumber(tostring(val or ""):match("%d+"))
  if not n then return fallback end
  if n < 1 then return 1 end
  if n > 100 then return 100 end
  return math.floor(n)
end

local healToggleBtn = UI.Button(storage.gmAutoHealOn and "Auto Heal/Pot: ON" or "Auto Heal/Pot: OFF", function(widget)
  storage.gmAutoHealOn = not storage.gmAutoHealOn
  widget:setText(storage.gmAutoHealOn and "Auto Heal/Pot: ON" or "Auto Heal/Pot: OFF")
  widget:setColor(storage.gmAutoHealOn and "#34d399" or "#f87171")
end)
healToggleBtn:setColor(storage.gmAutoHealOn and "#34d399" or "#f87171")

UI.Label("Heal Magia HP%:")
UI.TextEdit(tostring(storage.gmHealSpellPct), function(widget, newText)
  local clean = tostring(newText or ""):match("%d+")
  if clean then
    storage.gmHealSpellPct = tostring(clampPct(clean, 85))
  end
end)

UI.Label("Heal Potion HP%:")
UI.TextEdit(tostring(storage.gmHealPotPct), function(widget, newText)
  local clean = tostring(newText or ""):match("%d+")
  if clean then
    storage.gmHealPotPct = tostring(clampPct(clean, 65))
  end
end)

UI.Label("Mana Potion MP%:")
UI.TextEdit(tostring(storage.gmManaPotPct), function(widget, newText)
  local clean = tostring(newText or ""):match("%d+")
  if clean then
    storage.gmManaPotPct = tostring(clampPct(clean, 60))
  end
end)

local detectedSuperVoc = 0
local lastHealGroupAt = 0
local lastPotAt = 0
local lastSovereignAt = 0
local spellCdUntil = {}
local potBlockedUntil = {}

local function getMonkVocId()
  if player and player.getSuperVocationId then
    local sid = tonumber(player:getSuperVocationId()) or 0
    if sid >= 20 then return sid end
  end
  if player and player.getSuperVocationName then
    local sname = tostring(player:getSuperVocationName() or ""):lower()
    if sname:find("storm") then return 22 end
    if sname:find("jade") then return 23 end
  end
  if detectedSuperVoc >= 20 then
    return detectedSuperVoc
  end
  return 20
end

local function hasAvailableItem(itemId)
  if findItem and findItem(itemId) then return true end
  if itemAmount and itemAmount(itemId) > 0 then return true end
  if player and player.getItemsCount and player:getItemsCount(itemId) > 0 then return true end
  if G and G._getClosedBagsItemCount and (G._getClosedBagsItemCount(itemId, 0) or 0) > 0 then return true end
  return false
end

local function castHealSpell(words)
  if TargetBot and TargetBot.saySpell then
    TargetBot.saySpell(words)
  else
    say(words)
  end
end

local function useSelfPotion(itemId)
  if TargetBot and TargetBot.useItem then
    TargetBot.useItem(itemId, 0, player)
  else
    g_game.useInventoryItemWith(itemId, player, 0)
  end
end

onTalk(function(name, level, mode, text)
  if not player or name ~= player:getName() then return end
  local w = tostring(text or ""):lower()
  if w == "exura monk" then
    spellCdUntil[w] = now + 1000
    lastHealGroupAt = now
  elseif w == "exura balance" then
    spellCdUntil[w] = now + 4000
    lastHealGroupAt = now
  elseif w == "exura gran mas monk" then
    spellCdUntil[w] = now + 2000
    lastHealGroupAt = now + 1000
  elseif w == "exura gran mas jade" then
    spellCdUntil[w] = now + 14000
    lastHealGroupAt = now + 1000
    detectedSuperVoc = 23
  elseif w == "exana pox" then
    spellCdUntil[w] = now + 6000
    lastHealGroupAt = now
  elseif w == "exana kor" then
    spellCdUntil[w] = now + 6000
    lastHealGroupAt = now
  elseif w == "exura" or w == "exura infir" then
    spellCdUntil[w] = now + 1000
    lastHealGroupAt = now
  elseif w:find("storm") then
    detectedSuperVoc = 22
  elseif w:find("jade") then
    detectedSuperVoc = 23
  end
end)

onTextMessage(function(mode, text)
  local tx = tostring(text or "")
  if tx:find("Storm Monk") then
    detectedSuperVoc = 22
  elseif tx:find("Jade Monk") then
    detectedSuperVoc = 23
  elseif tx:find("War Anti%-Entrosa") then
    potBlockedUntil[31229] = now + 60000
    potBlockedUntil[31230] = now + 60000
    potBlockedUntil[23374] = now + 60000
  end
end)

local HP_POTIONS = {
  { id = 31229, lvl = 400, minVoc = 22 }, -- Ascended Spirit Draught (Server 36062)
  { id = 23374, lvl = 130, minVoc = 20 }, -- Ultimate Spirit Potion (Server 26030)
  { id = 7642,  lvl = 80,  minVoc = 20 }, -- Great Spirit Potion (Server 8472)
  { id = 236,   lvl = 50,  minVoc = 20 }, -- Strong Health Potion (Server 7588)
  { id = 266,   lvl = 1,   minVoc = 20 }, -- Health Potion (Server 7618)
  { id = 7876,  lvl = 1,   minVoc = 20 }  -- Small Health Potion (Server 8704)
}

local MP_POTIONS = {
  { id = 31229, lvl = 400, minVoc = 22 }, -- Ascended Spirit Draught
  { id = 23374, lvl = 130, minVoc = 20 }, -- Ultimate Spirit Potion
  { id = 237,   lvl = 50,  minVoc = 20 }, -- Strong Mana Potion (Server 7589)
  { id = 7642,  lvl = 80,  minVoc = 20 }, -- Great Spirit Potion
  { id = 268,   lvl = 1,   minVoc = 20 }  -- Mana Potion (Server 7620)
}

local function pickMonkPotion(list, lvl, vocId)
  for _, p in ipairs(list) do
    if lvl >= p.lvl and vocId >= p.minVoc and (potBlockedUntil[p.id] or 0) <= now then
      if hasAvailableItem(p.id) then
        return p.id
      end
    end
  end
  return nil
end

macro(80, function()
  if not storage.gmAutoHealOn or not player then return end
  if isInPz and isInPz() then return end

  local lvl = player:getLevel()
  local curMana = mana and mana() or player:getMana()
  local maxMana = math.max(1, player:getMaxMana())
  local hp = player:getHealthPercent()
  local mp = math.min(100, math.floor(100 * (curMana / maxMana)))
  local vocId = getMonkVocId()

  local healSpellPct = clampPct(storage.gmHealSpellPct, 85)
  local healPotPct = clampPct(storage.gmHealPotPct, 65)
  local manaPotPct = clampPct(storage.gmManaPotPct, 60)

  local poisoned = (isPoisioned and isPoisioned()) or (isPoisoned and isPoisoned())
  local bleeding = isBleeding and isBleeding()
  local paralyzed = isParalyzed and isParalyzed()

  -- 1) Curas e remocao de debuffs (Group Healing CD = 1000ms)
  if now - lastHealGroupAt >= 1000 then
    if vocId == 23 and lvl >= 545 and curMana >= 540 and (spellCdUntil["exura gran mas jade"] or 0) <= now and (hp <= math.min(healSpellPct, 75) or (hp <= healSpellPct and (poisoned or bleeding or paralyzed))) then
      castHealSpell("exura gran mas jade")
      lastHealGroupAt = now
      return
    end

    if hp <= healSpellPct then
      if lvl >= 130 and curMana >= 220 and (spellCdUntil["exura balance"] or 0) <= now then
        castHealSpell("exura balance")
        lastHealGroupAt = now
        return
      elseif lvl >= 85 and curMana >= 190 and (spellCdUntil["exura gran mas monk"] or 0) <= now and hp <= math.max(20, healSpellPct - 15) then
        castHealSpell("exura gran mas monk")
        lastHealGroupAt = now
        return
      elseif lvl >= 18 and curMana >= 45 and (spellCdUntil["exura monk"] or 0) <= now then
        castHealSpell("exura monk")
        lastHealGroupAt = now
        return
      elseif lvl >= 8 and curMana >= 20 and (spellCdUntil["exura"] or 0) <= now then
        castHealSpell("exura")
        lastHealGroupAt = now
        return
      end
    end

    if paralyzed then
      if lvl >= 130 and curMana >= 220 and (spellCdUntil["exura balance"] or 0) <= now then
        castHealSpell("exura balance")
        lastHealGroupAt = now
        return
      elseif lvl >= 18 and curMana >= 45 and (spellCdUntil["exura monk"] or 0) <= now then
        castHealSpell("exura monk")
        lastHealGroupAt = now
        return
      end
    end

    if bleeding and lvl >= 45 and curMana >= 30 and (spellCdUntil["exana kor"] or 0) <= now then
      castHealSpell("exana kor")
      lastHealGroupAt = now
      return
    end

    if poisoned and lvl >= 10 and curMana >= 30 and (spellCdUntil["exana pox"] or 0) <= now then
      castHealSpell("exana pox")
      lastHealGroupAt = now
      return
    end
  end

  -- 2) Potions dinamicas de HP/MP do Monk (Exhaust = 1000ms)
  if now - lastPotAt >= 1000 then
    if hp <= math.max(15, healPotPct - 25) and vocId >= 22 and lvl >= 450 and (now - lastSovereignAt >= 12000) and (potBlockedUntil[31230] or 0) <= now and hasAvailableItem(31230) then
      useSelfPotion(31230)
      lastPotAt = now
      lastSovereignAt = now
      return
    end

    if hp <= healPotPct then
      local potId = pickMonkPotion(HP_POTIONS, lvl, vocId)
      if potId then
        useSelfPotion(potId)
        lastPotAt = now
        return
      end
    end

    if mp <= manaPotPct then
      local potId = pickMonkPotion(MP_POTIONS, lvl, vocId)
      if potId then
        useSelfPotion(potId)
        lastPotAt = now
        return
      end
    end

    if poisoned and curMana < 30 and hasAvailableItem(7644) then
      useSelfPotion(7644)
      lastPotAt = now
      return
    end
  end
end)

UI.Separator()

UI.Label("Haste / Anti-Paralyze:")
UI.TextEdit(storage.hasteSpell or "utani hur", function(widget, newText)
  storage.hasteSpell = newText
end)

macro(500, "haste", function()
  if not player or (hasHaste and hasHaste()) then return end
  local vocId = getMonkVocId()
  local lvl = player:getLevel()
  local curMana = mana and mana() or player:getMana()
  local spell = storage.hasteSpell or "utani hur"
  if vocId == 22 and lvl >= 420 and curMana >= 260 and spell:lower() == "utani hur" then
    spell = "utani storm"
  end
  castHealSpell(spell)
end)

UI.Separator()

UI.Label("Eatable items:")
if type(storage.foodItems) ~= "table" then
  storage.foodItems = {3582, 3577}
end

local foodContainer = UI.Container(function(widget, items)
  storage.foodItems = items
end, true)
foodContainer:setHeight(35)
foodContainer:setItems(storage.foodItems)

macro(10000, "eat food", function()
  if not storage.foodItems[1] then return end
  for _, container in pairs(g_game.getContainers()) do
    for __, item in ipairs(container:getItems()) do
      for _, foodItem in ipairs(storage.foodItems) do
        if item:getId() == foodItem.id then
          return g_game.use(item)
        end
      end
    end
  end
  for _, foodItem in ipairs(storage.foodItems) do
    if foodItem.id and foodItem.id >= 100 and hasItem and hasItem(foodItem.id) then
      return use(foodItem.id)
    end
  end
  if g_game.getClientVersion() < 780 then return end
  local toEat = storage.foodItems[math.random(1, #storage.foodItems)]
  if toEat then g_game.useInventoryItem(toEat.id) end
end)

UI.Separator()
UI.Label("Auto equip")

if type(storage.autoEquip) ~= "table" then
  storage.autoEquip = {}
end
for i = 1, 4 do
  if not storage.autoEquip[i] then
    storage.autoEquip[i] = {on=false, title="Auto Equip", item1=i == 1 and 3052 or 0, item2=i == 1 and 3089 or 0, slot=i == 1 and 9 or 0}
  end
  UI.TwoItemsAndSlotPanel(storage.autoEquip[i], function(widget, newParams)
    storage.autoEquip[i] = newParams
  end)
end
local fallbackEquipIdx = {}
macro(250, function()
  for index, autoEquip in ipairs(storage.autoEquip) do
    if autoEquip.on and autoEquip.slot and autoEquip.slot > 0 then
      local slotItem = getSlot(autoEquip.slot)
      local slotId = slotItem and slotItem:getId() or 0
      if slotId ~= autoEquip.item1 and slotId ~= autoEquip.item2 then
        local item1 = tonumber(autoEquip.item1) or 0
        local item2 = tonumber(autoEquip.item2) or 0
        if item1 >= 100 and (findItem(item1) or (hasItem and hasItem(item1))) then
          moveToSlot(item1, autoEquip.slot)
          delay(1200)
          return
        elseif item2 >= 100 and (findItem(item2) or (hasItem and hasItem(item2))) then
          moveToSlot(item2, autoEquip.slot)
          delay(1200)
          return
        elseif g_game.getClientVersion() >= 910 and g_game.equipItemId and autoEquip.slot ~= InventorySlotBack and autoEquip.slot ~= InventorySlotPurse then
          local targetId = nil
          if item1 >= 100 and item2 >= 100 then
            local idx = fallbackEquipIdx[index] or 1
            targetId = (idx == 1) and item1 or item2
            fallbackEquipIdx[index] = (idx == 1) and 2 or 1
          elseif item1 >= 100 then
            targetId = item1
          elseif item2 >= 100 then
            targetId = item2
          end
          if targetId then
            g_game.equipItemId(targetId)
            delay(1200)
            return
          end
        end
      end
    end
  end
end)
