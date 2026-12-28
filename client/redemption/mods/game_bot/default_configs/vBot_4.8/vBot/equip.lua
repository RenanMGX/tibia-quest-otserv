-- config
setDefaultTab("HP")
local scripts = 2 -- if you want more auto equip panels you can change 2 to higher value

-- script by kondrah, don't edit below unless you know what you are doing
UI.Label("Auto equip")
if type(storage.autoEquip) ~= "table" then
  storage.autoEquip = {}
end
for i=1,scripts do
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