setDefaultTab("HP")

UI.Label("Eatable items:")
if type(storage.foodItems) ~= "table" then
  storage.foodItems = {3582, 3577}
end

local foodContainer = UI.Container(function(widget, items)
  storage.foodItems = items
end, true)
foodContainer:setHeight(35)
foodContainer:setItems(storage.foodItems)


macro(500, "Eat Food", function()
  if player:getRegenerationTime() > 400 or not storage.foodItems[1] then return end
  -- search for food in open containers
  for _, container in pairs(g_game.getContainers()) do
    for __, item in ipairs(container:getItems()) do
      for i, foodItem in ipairs(storage.foodItems) do
        if item:getId() == foodItem.id then
          return g_game.use(item)
        end
      end
    end
  end
  -- fallback: eat food inside closed bags natively via protocol >= 780
  if g_game.getClientVersion() >= 780 then
    local toEat = storage.foodItems[math.random(1, #storage.foodItems)]
    if toEat and toEat.id and toEat.id >= 100 then
      return g_game.useInventoryItem(toEat.id)
    end
  else
    for _, foodItem in ipairs(storage.foodItems) do
      if foodItem.id and foodItem.id >= 100 and ((hasItem and hasItem(foodItem.id)) or false) then
        return use(foodItem.id)
      end
    end
  end
end)
UI.Separator()