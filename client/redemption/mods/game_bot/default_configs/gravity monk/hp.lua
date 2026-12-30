-- GRAVITY_MONK_HP_V2
setDefaultTab("HP")

-- Gravity Monk: Cura, Debuffs, Potions & Auto Equip (Monk / Exalted / Storm / Jade)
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
local healGroupCdUntil = 0
local healPendingUntil = 0
local lastPotAt = 0
local lastSovereignAt = 0
local spellCdUntil = {}
local spellPendingUntil = {}
local potBlockedUntil = {}
local blockedVocSpells = {}

-- Cache de disponibilidade de itens (evita varrer bags abertas/fechadas repetidamente em todo tick)
local itemAvailCache = {}
local cacheInvalidatedAt = 0

local function invalidateItemCache(itemId)
  if itemId then
    itemAvailCache[itemId] = nil
  else
    cacheInvalidatedAt = now
  end
end

if onAddItem then onAddItem(function() invalidateItemCache() end) end
if onRemoveItem then onRemoveItem(function() invalidateItemCache() end) end
if onPlayerInventoryChange then onPlayerInventoryChange(function() invalidateItemCache() end) end

local HEAL_SPELL_BY_ID = {
  [1]   = { w = "exura",               cd = 1000,  gcd = 1000 },
  [259] = { w = "exura monk",          cd = 1000,  gcd = 1000 },
  [265] = { w = "exura gran mas monk", cd = 2000,  gcd = 2000 },
  [274] = { w = "exura balance",       cd = 4000,  gcd = 1000 },
  [294] = { w = "exura gran mas jade", cd = 14000, gcd = 2000 },
  [29]  = { w = "exana pox",           cd = 6000,  gcd = 1000 },
  [144] = { w = "exana kor",           cd = 6000,  gcd = 1000 },
}

local HEAL_SPELL_BY_WORDS = {}
for _, info in pairs(HEAL_SPELL_BY_ID) do
  HEAL_SPELL_BY_WORDS[info.w] = info
end

local function getSpellsLib()
  if Spells and Spells.getEffectivePrimaryVocationId then return Spells end
  if modules and modules.gamelib and modules.gamelib.Spells then return modules.gamelib.Spells end
  return nil
end

local function getMonkVocId()
  local spLib = getSpellsLib()
  if spLib and spLib.getEffectivePrimaryVocationId then
    local eff = tonumber(spLib.getEffectivePrimaryVocationId(player)) or 0
    if eff >= 20 then return eff end
  end
  if player and player.getSuperVocationId then
    local sid = tonumber(player:getSuperVocationId()) or 0
    if sid >= 20 then return sid end
  end
  if player and player.getSuperVocationName then
    local sname = tostring(player:getSuperVocationName() or ""):lower()
    if sname:find("storm") then return 22 end
    if sname:find("jade") then return 23 end
    if sname:find("exalted") then return 21 end
  end
  if detectedSuperVoc >= 20 then
    return detectedSuperVoc
  end
  local rawVoc = (player and player.getVocation) and (tonumber(player:getVocation()) or 0) or 0
  if rawVoc >= 20 then return rawVoc end
  return 20
end

local function hasAvailableItem(itemId)
  if type(itemId) ~= "number" or itemId < 100 then return false end
  local entry = itemAvailCache[itemId]
  if entry and entry.at >= cacheInvalidatedAt and (now - entry.at) < 1800 then
    return entry.ok
  end

  local found = false
  if G and G._getClosedBagsItemCount then
    if findItem and findItem(itemId) ~= nil then
      found = true
    elseif (G._getClosedBagsItemCount(itemId, -1) or 0) > 0 then
      found = true
    end
  elseif findItem and findItem(itemId) ~= nil then
    found = true
  elseif player and player.getItemsCount and player:getItemsCount(itemId) > 0 then
    found = true
  elseif itemAmount and itemAmount(itemId) > 0 then
    found = true
  end

  itemAvailCache[itemId] = { ok = found, at = now }
  return found
end

local function isHealSpellReady(words, reqLvl, reqMana, curLvl, curMana)
  if curLvl < reqLvl or curMana < reqMana then return false end
  if blockedVocSpells[words] then return false end
  if (spellCdUntil[words] or 0) > now then return false end
  if (spellPendingUntil[words] or 0) > now then return false end
  return true
end

local function castHealSpell(words)
  healPendingUntil = now + 150
  spellPendingUntil[words] = now + 180
  say(words)
end

local function useSelfPotion(itemId)
  invalidateItemCache(itemId)
  if TargetBot and TargetBot.useItem then
    TargetBot.useItem(itemId, 0, player)
  else
    g_game.useInventoryItemWith(itemId, player, 0)
  end
end

if onGroupSpellCooldown then
  onGroupSpellCooldown(function(groupId, duration)
    if groupId == 2 and duration and duration > 0 then
      healGroupCdUntil = now + duration
      healPendingUntil = 0
    end
  end)
end

if onSpellCooldown then
  onSpellCooldown(function(iconId, duration)
    local info = HEAL_SPELL_BY_ID[iconId]
    if info and duration and duration > 0 then
      spellCdUntil[info.w] = now + duration
      spellPendingUntil[info.w] = 0
    end
  end)
end

onTalk(function(name, level, mode, text)
  if not player or name ~= player:getName() then return end
  local w = tostring(text or ""):lower()
  local info = HEAL_SPELL_BY_WORDS[w]
  if info then
    spellCdUntil[w] = math.max(spellCdUntil[w] or 0, now + info.cd)
    healGroupCdUntil = math.max(healGroupCdUntil, now + info.gcd)
    healPendingUntil = 0
    spellPendingUntil[w] = 0
    if w == "exura gran mas jade" then detectedSuperVoc = 23 end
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
    blockedVocSpells = {}
  elseif tx:find("Jade Monk") then
    detectedSuperVoc = 23
    blockedVocSpells = {}
  elseif tx:find("Exalted Monk") then
    if detectedSuperVoc < 21 then detectedSuperVoc = 21 end
    blockedVocSpells = {}
  elseif tx:find("War Anti%-Entrosa") then
    potBlockedUntil[31229] = now + 60000
    potBlockedUntil[31230] = now + 60000
    potBlockedUntil[23374] = now + 60000
  elseif tx:find("You are exhausted") then
    healPendingUntil = 0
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
    if lvl >= p.lvl and (vocId == 24 or vocId >= p.minVoc) and (potBlockedUntil[p.id] or 0) <= now then
      if hasAvailableItem(p.id) then
        return p.id
      end
    end
  end
  return nil
end

macro(80, function()
  if not storage.gmAutoHealOn or not player then return end
  local healReady = (now >= healGroupCdUntil and now >= healPendingUntil)
  local potReady = (now - lastPotAt >= 1000)
  if not healReady and not potReady then return end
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

  -- 1) Curas e remocao de debuffs (Group Healing independente do Attack)
  -- Prioriza curas que NAO consomem Harmonia em dano moderado para preservar stacks do combo
  if healReady then
    local canJadeSanc = (vocId == 23 or vocId == 24)
    local canExaltedHeal = (vocId >= 21 or vocId == 20)
    local lowHpThreshold = math.max(35, healSpellPct - 18)

    if canJadeSanc and isHealSpellReady("exura gran mas jade", 545, 540, lvl, curMana) and (hp <= math.min(healSpellPct, 82) or (hp <= healSpellPct and (poisoned or bleeding or paralyzed))) then
      castHealSpell("exura gran mas jade")
      return
    end

    if hp <= healSpellPct then
      if canExaltedHeal and hp > lowHpThreshold and isHealSpellReady("exura gran mas monk", 85, 190, lvl, curMana) then
        castHealSpell("exura gran mas monk")
        return
      elseif canExaltedHeal and hp <= lowHpThreshold and isHealSpellReady("exura balance", 130, 220, lvl, curMana) then
        castHealSpell("exura balance")
        return
      elseif canExaltedHeal and isHealSpellReady("exura gran mas monk", 85, 190, lvl, curMana) then
        castHealSpell("exura gran mas monk")
        return
      elseif canExaltedHeal and isHealSpellReady("exura balance", 130, 220, lvl, curMana) then
        castHealSpell("exura balance")
        return
      elseif isHealSpellReady("exura monk", 18, 45, lvl, curMana) then
        castHealSpell("exura monk")
        return
      elseif isHealSpellReady("exura", 8, 20, lvl, curMana) then
        castHealSpell("exura")
        return
      end
    end

    if paralyzed then
      if canExaltedHeal and isHealSpellReady("exura balance", 130, 220, lvl, curMana) then
        castHealSpell("exura balance")
        return
      elseif isHealSpellReady("exura monk", 18, 45, lvl, curMana) then
        castHealSpell("exura monk")
        return
      elseif isHealSpellReady("exura", 8, 20, lvl, curMana) then
        castHealSpell("exura")
        return
      end
    end

    if bleeding and isHealSpellReady("exana kor", 45, 30, lvl, curMana) then
      castHealSpell("exana kor")
      return
    end

    if poisoned and isHealSpellReady("exana pox", 10, 30, lvl, curMana) then
      castHealSpell("exana pox")
      return
    end
  end

  -- 2) Potions dinamicas de HP/MP do Monk (Exhaust = 1000ms)
  if potReady then
    if hp <= math.max(15, healPotPct - 25) and (vocId >= 22) and lvl >= 450 and (now - lastSovereignAt >= 12000) and (potBlockedUntil[31230] or 0) <= now and hasAvailableItem(31230) then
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
  if (vocId == 22 or vocId == 24) and lvl >= 420 and curMana >= 260 and spell:lower() == "utani hur" then
    spell = "utani storm"
  end
  if TargetBot and TargetBot.saySpell then
    TargetBot.saySpell(spell)
  else
    say(spell)
  end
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
    if foodItem.id and foodItem.id >= 100 and hasAvailableItem(foodItem.id) then
      if use then return use(foodItem.id) end
    end
  end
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

-- Aliases para itens que mudam de ID quando equipados (ex: Prismatic Ring 16114 -> 16264, Soft Boots 2640/6529 -> 3549)
local EQUIP_ACTIVE_ALIASES = {
  [16114] = 16264,
  [16264] = 16114,
  [2640]  = 3549,
  [6529]  = 3549,
  [3549]  = 6529,
}

local function isSlotMatchingEquip(slotId, targetId)
  if slotId <= 0 or targetId <= 0 then return false end
  if slotId == targetId then return true end
  return EQUIP_ACTIVE_ALIASES[targetId] == slotId
end

local lastAutoEquipAttempt = 0
local equipSlotBackoff = {}

macro(450, function()
  if not player or (now - lastAutoEquipAttempt) < 900 then return end
  for index, autoEquip in ipairs(storage.autoEquip) do
    if autoEquip.on and autoEquip.slot and autoEquip.slot > 0 and (equipSlotBackoff[index] or 0) <= now then
      local slotItem = getSlot(autoEquip.slot)
      local slotId = slotItem and slotItem:getId() or 0
      local item1 = tonumber(autoEquip.item1) or 0
      local item2 = tonumber(autoEquip.item2) or 0
      if not isSlotMatchingEquip(slotId, item1) and not isSlotMatchingEquip(slotId, item2) then
        local equipTarget = nil
        if item1 >= 100 and hasAvailableItem(item1) then
          equipTarget = item1
        elseif item2 >= 100 and hasAvailableItem(item2) then
          equipTarget = item2
        elseif item2 == 2640 and hasAvailableItem(6529) then
          equipTarget = 6529
        elseif item1 == 2640 and hasAvailableItem(6529) then
          equipTarget = 6529
        end

        if equipTarget then
          lastAutoEquipAttempt = now
          invalidateItemCache(equipTarget)
          if moveToSlot then
            moveToSlot(equipTarget, autoEquip.slot)
          elseif g_game.getClientVersion() >= 910 and g_game.equipItemId then
            g_game.equipItemId(equipTarget)
          end
          return
        else
          equipSlotBackoff[index] = now + 2000
        end
      end
    end
  end
end)
