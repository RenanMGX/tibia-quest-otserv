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
