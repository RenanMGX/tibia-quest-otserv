-- HP tab (Utilitarios complementares; cura e potions rodam no Auto: Classe & Rotacao)
setDefaultTab("HP")

UI.Label("Cura & Potions automaticas ativas na aba Main.")
UI.Separator()

UI.Label("Haste (fora de PZ):")
UI.TextEdit(storage.acHasteSpell or "", function(widget, newText)
  storage.acHasteSpell = newText
end)

local function resolveClassHaste()
  local custom = tostring(storage.acHasteSpell or ""):trim()
  if custom:len() > 0 then return custom, 14, 60 end
  local raw = (player and player.getVocation) and (tonumber(player:getVocation()) or 0) or 0
  local lvl = (player and player.getLevel) and player:getLevel() or 1
  if (raw == 3 or raw == 4 or raw == 5) and lvl >= 20 then
    return "utani gran hur", 20, 100
  elseif raw >= 1 and lvl >= 14 then
    return "utani hur", 14, 60
  end
  return nil, 999, 0
end

macro(600, "Auto Haste (Utani)", function()
  if not player or (isInPz and isInPz()) or (hasHaste and hasHaste()) then return end
  local spell, reqLvl, reqMp = resolveClassHaste()
  if not spell then return end
  local curMana = mana and mana() or player:getMana()
  local maxMana = math.max(1, player:getMaxMana())
  if player:getLevel() < reqLvl or curMana < reqMp or (curMana / maxMana) < 0.45 then return end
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
    if foodItem.id and foodItem.id >= 100 and hasItem and hasItem(foodItem.id) then
      if use then return use(foodItem.id) end
    end
  end
end)

UI.Separator()
UI.Label("Auto equip:")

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
        if item1 >= 100 and (findItem(item1) or (hasItem and hasItem(item1))) then
          equipTarget = item1
        elseif item2 >= 100 and (findItem(item2) or (hasItem and hasItem(item2))) then
          equipTarget = item2
        elseif item2 == 2640 and (findItem(6529) or (hasItem and hasItem(6529))) then
          equipTarget = 6529
        elseif item1 == 2640 and (findItem(6529) or (hasItem and hasItem(6529))) then
          equipTarget = 6529
        end
        if equipTarget then
          lastAutoEquipAttempt = now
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
