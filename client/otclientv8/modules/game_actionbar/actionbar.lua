local actionBars = {}
local settings = {}
local settingsFile = ""
local cachedSettings = nil
local window = nil
local mouseGrabberWidget = nil
local countRefreshEvent = nil

local function sanitizeCharKey(name)
  local clean = tostring(name or ""):trim():lower():gsub("[^%w_%-]+", "_")
  clean = clean:gsub("^_+", ""):gsub("_+$", "")
  if clean == "" then
    clean = "default"
  end
  return clean
end

local function getActionBarSettingsFile()
  local charName = g_game.getCharacterName and g_game.getCharacterName() or ""
  if charName == "" then
    return modules.client_profiles.getSettingsFilePath("actionbar_v2.json")
  end
  if not g_resources.directoryExists("/settings/") then
    g_resources.makeDir("/settings/")
  end
  local charsBase = "/settings/chars"
  if not g_resources.directoryExists(charsBase) then
    g_resources.makeDir(charsBase)
  end
  local charDir = charsBase .. "/" .. sanitizeCharKey(charName)
  if not g_resources.directoryExists(charDir) then
    g_resources.makeDir(charDir)
  end
  return charDir .. "/actionbar_v2.json"
end

local function formatSlotCount(n)
  n = math.max(0, math.floor(tonumber(n) or 0))
  if n >= 10000 then
    return math.floor(n / 1000) .. "k"
  end
  return tostring(n)
end

local function countPlayerItemTotal(itemId)
  if not itemId or itemId <= 100 or not g_game.isOnline() then
    return 0
  end
  local total = 0
  local openIds = {}
  for cid, cont in pairs(g_game.getContainers()) do
    openIds[cid] = true
    if cont and cont.getItems then
      for _, it in ipairs(cont:getItems()) do
        if it and it:getId() == itemId then
          total = total + (it:getCount() or 1)
        end
      end
    end
  end

  local player = g_game.getLocalPlayer()
  if player and player.getInventoryItem then
    local lastSlot = InventorySlotLast or InventorySlotAmmo or 10
    for slot = 1, lastSlot do
      local eq = player:getInventoryItem(slot)
      if eq and eq:getId() == itemId then
        total = total + (eq:getCount() or 1)
      end
    end
  end

  -- Soma cache de bags fechadas do bot quando habilitado
  local gbot = _G.botContext or (modules.game_bot and modules.game_bot.context)
  local sharedG = rawget(_G, "G") or G
  local store = (gbot and gbot._closedBagsStore) or (sharedG and sharedG._closedBagsStore)
  local enabledMap = sharedG and sharedG._closedBagsEnabled
  local charName = g_game.getCharacterName and g_game.getCharacterName() or ""
  local cbActive = true
  if modules.game_bot and modules.game_bot.isClosedBagsEnabled then
    cbActive = modules.game_bot.isClosedBagsEnabled() == true
  elseif type(enabledMap) == "table" and charName ~= "" and enabledMap[charName] ~= nil then
    cbActive = enabledMap[charName] == true
  end
  if cbActive and type(store) == "table" and charName ~= "" then
    local charCache = store[charName]
    if charCache and type(charCache.containers) == "table" then
      local openKeySet = {}
      for openCid, key in pairs(charCache.openPaths or {}) do
        if openIds[openCid] then
          openKeySet[key] = true
        end
      end
      for key, entry in pairs(charCache.containers) do
        if not openKeySet[key] and type(entry.items) == "table" then
          for _, entryItem in ipairs(entry.items) do
            if entryItem.id == itemId then
              total = total + (entryItem.count or 1)
            end
          end
        end
      end
    end
  end
  return total
end

local function updateSlotItemCount(widget)
  if not widget or widget:isDestroyed() or not widget.countLabel then
    return
  end
  if widget.type ~= 3 then
    widget.countLabel:setText("")
    widget.countLabel:hide()
    if widget.item then widget.item:setOpacity(1.0) end
    return
  end
  local itemId = widget.item and widget.item:getItemId() or 0
  if itemId <= 100 then
    widget.countLabel:setText("")
    widget.countLabel:hide()
    return
  end
  local total = countPlayerItemTotal(itemId)
  widget.countLabel:setText(formatSlotCount(total))
  widget.countLabel:show()
  if total <= 0 then
    widget.countLabel:setColor("#f87171")
    if widget.item then widget.item:setOpacity(0.55) end
  else
    widget.countLabel:setColor("#f8fafc")
    if widget.item then widget.item:setOpacity(1.0) end
  end
end

local function refreshAllSlotCounts()
  countRefreshEvent = nil
  if not g_game.isOnline() then return end
  for _, actionbar in ipairs(actionBars) do
    if actionbar and not actionbar:isDestroyed() and actionbar:isVisible() and actionbar.tabBar then
      for _, btn in ipairs(actionbar.tabBar:getChildren()) do
        if btn.type == 3 then
          updateSlotItemCount(btn)
        end
      end
    end
  end
end

local function scheduleItemCountRefresh()
  if not g_game.isOnline() then return end
  if countRefreshEvent then
    removeEvent(countRefreshEvent)
  end
  countRefreshEvent = scheduleEvent(refreshAllSlotCounts, 80)
end

function refreshItemCounts()
  scheduleItemCountRefresh()
end

local function flashActionSlot(widget)
  if not widget or widget:isDestroyed() or not widget.item then return end
  widget.item:setBorderColor("#fbbf24")
  scheduleEvent(function()
    if widget and not widget:isDestroyed() and widget.item then
      widget.item:setBorderColor("#00000000")
    end
  end, 160)
end

local TYPE = {
  BLANK = 0,
  TEXT = 1,
  SPELL = 2,
  ITEM = 3
}

local ACTION = {
  BLANK = 0,
  EQUIP = 1,
  USE = 2,
  USE_SELF = 3,
  USE_TARGET = 4,
  USE_CROSS = 5
}

-- servers may have different id's, change if not working properly (only for protocols 910+)
local function translateVocation(id) 
  if id == 1 or id == 11 then
    return 8 -- ek
  elseif id == 2 or id == 12 then
    return 7 -- rp
  elseif id == 3 or id == 13 then
    return 5 -- ms
  elseif id == 4 or id == 14 then
    return 6 -- ed
  elseif id == 5 or id == 15 then
    return 20 -- monk
  end
end

local HEALTH_POTION_CLIENT_ID = 266
local STRONG_HEALTH_POTION_CLIENT_ID = 236
local GREAT_HEALTH_POTION_CLIENT_ID = 239
local ULTIMATE_HEALTH_POTION_CLIENT_ID = 7643
local SUPREME_HEALTH_POTION_CLIENT_ID = 23375

local MANA_POTION_CLIENT_ID = 268
local STRONG_MANA_POTION_CLIENT_ID = 237
local GREAT_MANA_POTION_CLIENT_ID = 238
local ULTIMATE_MANA_POTION_CLIENT_ID = 23373

local GREAT_SPIRIT_POTION_CLIENT_ID = 7642
local ULTIMATE_SPIRIT_POTION_CLIENT_ID = 23374

local SUPER_CRIMSON_POTION_CLIENT_ID = 31227 -- server 36060
local SUPER_ARCANE_POTION_CLIENT_ID = 31228  -- server 36061
local SUPER_SPIRIT_POTION_CLIENT_ID = 31229  -- server 36062
local SUPER_SOVEREIGN_POTION_CLIENT_ID = 31230 -- server 36063
local ANTIDOTE_POTION_CLIENT_ID = 7644 -- server 8474

local KNOWN_AUTO_POTIONS = {
  [266] = true, [236] = true, [239] = true, [7643] = true, [23375] = true,
  [268] = true, [237] = true, [238] = true, [23373] = true,
  [7642] = true, [23374] = true,
  [12850] = true, [12878] = true, [12879] = true, -- legacy wrong ids so existing slots auto-heal
  [31227] = true, [31228] = true, [31229] = true, [31230] = true,
  [7644] = true
}

local function isSuperVocationId(vocId)
  return vocId and (((vocId >= 11 and vocId <= 19) or vocId == 22 or vocId == 23 or vocId == 24))
end

local function getDefaultPotionLoadout(vocId, playerLevel)
  local lvl = tonumber(playerLevel) or 0
  local hpId = HEALTH_POTION_CLIENT_ID
  local mpId = MANA_POTION_CLIENT_ID
  local backupHpId = nil
  local sovereignId = nil

  -- The Others (Staff wildcard class)
  if vocId == 24 then
    return { SUPER_CRIMSON_POTION_CLIENT_ID, SUPER_ARCANE_POTION_CLIENT_ID, SUPER_SPIRIT_POTION_CLIENT_ID, SUPER_SOVEREIGN_POTION_CLIENT_ID }, SUPER_CRIMSON_POTION_CLIENT_ID, SUPER_ARCANE_POTION_CLIENT_ID
  end

  -- Knights (4, 8, 17, 18)
  if vocId == 4 or vocId == 8 or vocId == 17 or vocId == 18 then
    if (vocId == 17 or vocId == 18) and lvl >= 400 then
      hpId = SUPER_CRIMSON_POTION_CLIENT_ID
      backupHpId = SUPREME_HEALTH_POTION_CLIENT_ID
    elseif lvl >= 200 then
      hpId = SUPREME_HEALTH_POTION_CLIENT_ID
      backupHpId = ULTIMATE_HEALTH_POTION_CLIENT_ID
    elseif lvl >= 130 then
      hpId = ULTIMATE_HEALTH_POTION_CLIENT_ID
      backupHpId = GREAT_HEALTH_POTION_CLIENT_ID
    elseif lvl >= 80 then
      hpId = GREAT_HEALTH_POTION_CLIENT_ID
      backupHpId = STRONG_HEALTH_POTION_CLIENT_ID
    elseif lvl >= 50 then
      hpId = STRONG_HEALTH_POTION_CLIENT_ID
      backupHpId = HEALTH_POTION_CLIENT_ID
    end
    if lvl >= 50 then
      mpId = STRONG_MANA_POTION_CLIENT_ID
    end
  -- Paladins (3, 7, 15, 16)
  elseif vocId == 3 or vocId == 7 or vocId == 15 or vocId == 16 then
    if (vocId == 15 or vocId == 16) and lvl >= 400 then
      hpId = SUPER_SPIRIT_POTION_CLIENT_ID
      backupHpId = ULTIMATE_SPIRIT_POTION_CLIENT_ID
    elseif lvl >= 130 then
      hpId = ULTIMATE_SPIRIT_POTION_CLIENT_ID
      backupHpId = GREAT_SPIRIT_POTION_CLIENT_ID
    elseif lvl >= 80 then
      hpId = GREAT_SPIRIT_POTION_CLIENT_ID
      backupHpId = STRONG_HEALTH_POTION_CLIENT_ID
    elseif lvl >= 50 then
      hpId = STRONG_HEALTH_POTION_CLIENT_ID
      backupHpId = HEALTH_POTION_CLIENT_ID
    end
    if lvl >= 50 then
      mpId = STRONG_MANA_POTION_CLIENT_ID
    end
  -- Monks (20, 21, 22, 23)
  elseif vocId == 20 or vocId == 21 or vocId == 22 or vocId == 23 then
    if (vocId == 22 or vocId == 23) and lvl >= 400 then
      hpId = SUPER_SPIRIT_POTION_CLIENT_ID
      backupHpId = ULTIMATE_SPIRIT_POTION_CLIENT_ID
    elseif lvl >= 130 then
      hpId = ULTIMATE_SPIRIT_POTION_CLIENT_ID
      backupHpId = GREAT_SPIRIT_POTION_CLIENT_ID
    elseif lvl >= 80 then
      hpId = GREAT_SPIRIT_POTION_CLIENT_ID
      backupHpId = STRONG_HEALTH_POTION_CLIENT_ID
    elseif lvl >= 50 then
      hpId = STRONG_HEALTH_POTION_CLIENT_ID
      backupHpId = HEALTH_POTION_CLIENT_ID
    end
    if lvl >= 50 then
      mpId = STRONG_MANA_POTION_CLIENT_ID
    end
  -- Mages (1, 2, 5, 6, 11, 12, 13, 14, 19)
  -- Mages can only use Health Potion (266) for pure HP + their tier Mana/Arcane potion
  elseif vocId == 1 or vocId == 2 or vocId == 5 or vocId == 6 or (vocId and ((vocId >= 11 and vocId <= 14) or vocId == 19)) then
    hpId = HEALTH_POTION_CLIENT_ID
    if isSuperVocationId(vocId) and lvl >= 400 then
      mpId = SUPER_ARCANE_POTION_CLIENT_ID
      backupHpId = ULTIMATE_MANA_POTION_CLIENT_ID
    elseif lvl >= 130 then
      mpId = ULTIMATE_MANA_POTION_CLIENT_ID
      backupHpId = GREAT_MANA_POTION_CLIENT_ID
    elseif lvl >= 80 then
      mpId = GREAT_MANA_POTION_CLIENT_ID
      backupHpId = STRONG_MANA_POTION_CLIENT_ID
    elseif lvl >= 50 then
      mpId = STRONG_MANA_POTION_CLIENT_ID
      backupHpId = MANA_POTION_CLIENT_ID
    end
  end

  if isSuperVocationId(vocId) and lvl >= 450 then
    sovereignId = SUPER_SOVEREIGN_POTION_CLIENT_ID
  end

  local bar1Pots = { hpId, mpId }
  if sovereignId then
    table.insert(bar1Pots, sovereignId)
  end

  local bar2Pots = { hpId, mpId }
  if sovereignId then
    table.insert(bar2Pots, sovereignId)
  end
  if backupHpId and backupHpId ~= hpId and backupHpId ~= mpId then
    table.insert(bar2Pots, backupHpId)
  end
  table.insert(bar2Pots, ANTIDOTE_POTION_CLIENT_ID)

  return bar1Pots, hpId, mpId, bar2Pots
end

local function buildSpellHotkeyList()
  local list = {}
  for i = 1, 12 do
    table.insert(list, "F" .. i)
  end
  local prefixes = { "Shift+F", "Ctrl+F", "Alt+F", "Ctrl+Shift+F", "Alt+Shift+F" }
  for _, prefix in ipairs(prefixes) do
    for i = 1, 12 do
      table.insert(list, prefix .. i)
    end
  end
  return list
end

local ALL_FUNCTION_HOTKEYS = buildSpellHotkeyList()

local function getVocationSpellsSortedByLevel(vocOrList, maxLevel, includeAll)
  local spellInfoRoot = SpellInfo or (modules.gamelib and modules.gamelib.SpellInfo)
  local defaultSpells = spellInfoRoot and spellInfoRoot['Default']
  if not defaultSpells then
    return {}
  end

  local vocList = type(vocOrList) == "table" and vocOrList or (vocOrList and { vocOrList } or {})
  if not includeAll and #vocList == 0 then
    return {}
  end

  local limitLevel = tonumber(maxLevel) or 0
  local list = {}
  for spellName, info in pairs(defaultSpells) do
    local matched = includeAll == true
    if not matched and info.vocations then
      for _, v in ipairs(vocList) do
        if table.find(info.vocations, v) then
          matched = true
          break
        end
      end
    end
    if matched then
      local reqLevel = tonumber(info.level) or 0
      if includeAll or limitLevel <= 0 or reqLevel <= limitLevel then
        table.insert(list, {
          name = spellName,
          level = reqLevel
        })
      end
    end
  end

  table.sort(list, function(a, b)
    if a.level ~= b.level then
      return a.level < b.level
    end
    return a.name < b.name
  end)

  return list
end

local function buildDefaultSpellData(spellName)
  local spellInfoRoot = SpellInfo or (modules.gamelib and modules.gamelib.SpellInfo)
  local spellIconsRoot = SpellIcons or (modules.gamelib and modules.gamelib.SpellIcons)
  local spellSettingsRoot = SpelllistSettings or (modules.gamelib and modules.gamelib.SpelllistSettings)
  local spellsLib = Spells or (modules.gamelib and modules.gamelib.Spells)

  local info = spellInfoRoot and spellInfoRoot['Default'] and spellInfoRoot['Default'][spellName]
  if not info or not spellsLib then
    return nil
  end

  local groupList = {}
  if info.group then
    for groupId, _ in pairs(info.group) do
      table.insert(groupList, groupId)
    end
  end

  local iconEntry = spellIconsRoot and spellIconsRoot[info.icon]
  local iconId = iconEntry and iconEntry[1] or 1
  local source = spellSettingsRoot and spellSettingsRoot['Default'] and spellSettingsRoot['Default'].iconFile or ''

  return {
    words = info.words,
    cd = (info.exhaustion or 0) / 1000,
    mana = info.mana,
    source = source,
    clip = spellsLib.getImageClip(iconId, 'Default'),
    name = spellName,
    param = "",
    group = groupList,
    id = info.id
  }
end

local function getBottomBarMaxSlots()
  local maxSlots = 50
  for key, _ in pairs(settings) do
    if type(key) == "string" then
      local idx = key:match("^1%.(%d+)$")
      if idx then
        local num = tonumber(idx)
        if num and num > maxSlots then
          maxSlots = num
        end
      end
    end
  end
  return maxSlots
end

local function hasConfiguredBarSlots(barIndex, startSlot)
  local prefix = tostring(barIndex) .. "."
  for key, entry in pairs(settings) do
    if type(key) == "string" and key:sub(1, #prefix) == prefix then
      local slotNum = tonumber(key:sub(#prefix + 1))
      if slotNum and slotNum >= startSlot and entry and entry.type and entry.type > TYPE.BLANK then
        return true
      end
    end
  end
  return false
end

local function clearAllActionSlots()
  for key, _ in pairs(settings) do
    if type(key) == "string" and key:match("^%d+%.%d+$") then
      settings[key] = nil
    end
  end
  settings._defaultSpellsVocation = nil
  settings._defaultSpellsLevel = nil
end

local function isAutoReplaceablePotionSlot(entry)
  if not entry or not entry.type or entry.type == TYPE.BLANK then
    return true
  end
  return entry.type == TYPE.ITEM and KNOWN_AUTO_POTIONS[tonumber(entry.itemId) or 0] == true
end

local function applyDefaultActionBar(force)
  local changed = false
  local player = g_game.getLocalPlayer()
  local charName = g_game.getCharacterName and g_game.getCharacterName() or ""
  if charName ~= "" then
    settings._ownerChar = charName
  end

  if force then
    clearAllActionSlots()
    changed = true
  end

  local playerLevel = player and (tonumber(player:getLevel()) or 0) or 0
  local spellsLib = Spells or (modules.gamelib and modules.gamelib.Spells)
  local rawVoc = player and player:getVocation() or 0
  local vocId = (spellsLib and spellsLib.getEffectivePrimaryVocationId) and spellsLib.getEffectivePrimaryVocationId(player) or translateVocation(rawVoc) or 0
  local bar1Pots, _, _, bar2Pots = getDefaultPotionLoadout(vocId, playerLevel)

  local prevDefaultVoc = tonumber(settings._defaultSpellsVocation)
  local prevDefaultLvl = tonumber(settings._defaultSpellsLevel)
  local vocChanged = (vocId ~= nil and prevDefaultVoc ~= nil and prevDefaultVoc ~= vocId)

  -- Fill Potion slots at the start of Bar 1 (F1, F2, ...)
  for idx, potId in ipairs(bar1Pots) do
    local key = "1." .. idx
    local existing = settings[key]
    if force or isAutoReplaceablePotionSlot(existing) then
      if not existing or existing.type ~= TYPE.ITEM or existing.itemId ~= potId or existing.action ~= ACTION.USE_SELF then
        settings[key] = {
          hotkey = (existing and existing.hotkey and existing.hotkey ~= "" and existing.hotkey) or ALL_FUNCTION_HOTKEYS[idx] or "",
          type = TYPE.ITEM,
          itemId = potId,
          action = ACTION.USE_SELF
        }
        changed = true
      end
    end
  end

  -- Fill secondary Potion Bar (Bar 2) if forced or empty/auto-potion
  if force or not hasConfiguredBarSlots(2, 1) or vocChanged then
    for idx, potId in ipairs(bar2Pots or {}) do
      local key = "2." .. idx
      local existing = settings[key]
      if force or isAutoReplaceablePotionSlot(existing) then
        if not existing or existing.type ~= TYPE.ITEM or existing.itemId ~= potId then
          settings[key] = {
            hotkey = existing and existing.hotkey or "",
            type = TYPE.ITEM,
            itemId = potId,
            action = ACTION.USE_SELF
          }
          changed = true
        end
      end
    end
  end

  if not force and playerLevel <= 0 then
    return changed
  end

  local isTheOthers = (vocId == 24)
  local allowedVocs = (not isTheOthers) and ((spellsLib and spellsLib.getPlayerAllowedVocations) and spellsLib.getPlayerAllowedVocations(player) or vocId) or {}
  local spells = (isTheOthers or (type(allowedVocs) == "table" and #allowedVocs > 0) or type(allowedVocs) == "number")
    and getVocationSpellsSortedByLevel(allowedVocs, playerLevel, isTheOthers) or {}

  local spellStartSlot = #bar1Pots + 1
  local shouldFillSpells = force
    or (not hasConfiguredBarSlots(1, spellStartSlot))
    or (vocId >= 0 and vocId <= 24 and prevDefaultVoc and prevDefaultVoc >= 0 and prevDefaultVoc <= 24 and prevDefaultVoc ~= vocId)

  if shouldFillSpells then
    local totalNeeded = math.max(12, #bar1Pots + #spells)
    local previousMax = getBottomBarMaxSlots()
    local clearUpTo = math.max(totalNeeded, previousMax)

    for slot = spellStartSlot, clearUpTo do
      local spellIndex = slot - #bar1Pots
      local spellEntry = spells[spellIndex]
      local defaultHotkey = ALL_FUNCTION_HOTKEYS[slot] or ""
      local existing = settings["1." .. slot]
      local keepHotkey = (existing and existing.hotkey and existing.hotkey ~= "") and existing.hotkey or defaultHotkey
      local spellData = spellEntry and buildDefaultSpellData(spellEntry.name) or nil

      if spellData then
        settings["1." .. slot] = {
          hotkey = keepHotkey,
          type = TYPE.SPELL,
          spellData = spellData
        }
        changed = true
      elseif slot <= 12 then
        settings["1." .. slot] = {
          hotkey = keepHotkey
        }
        changed = true
      elseif settings["1." .. slot] ~= nil then
        settings["1." .. slot] = nil
        changed = true
      end
    end

    settings._defaultSpellsVocation = vocId
    settings._defaultSpellsLevel = playerLevel
  elseif prevDefaultVoc == vocId and prevDefaultLvl ~= playerLevel then
    settings._defaultSpellsLevel = playerLevel
  end

  return changed
end

local function unbindActionBar(actionbar)
  if not actionbar or not actionbar.tabBar then
    return
  end
  local gameRootPanel = modules.game_interface.getRootPanel()
  for _, actionButton in ipairs(actionbar.tabBar:getChildren()) do
    if actionButton.cooldownEvent then
      removeEvent(actionButton.cooldownEvent)
      actionButton.cooldownEvent = nil
    end
    local callback = actionButton.callback
    local hotkey = actionButton.hotkey and actionButton.hotkey:len() > 0 and actionButton.hotkey or false
    if callback and hotkey then
      g_keyboard.unbindKeyPress(hotkey, callback, gameRootPanel)
    end
  end
end

function resetToClassDefault()
  if not g_game.isOnline() or not actionBars[1] then
    return false
  end
  for i = 1, #actionBars do
    unbindActionBar(actionBars[i])
  end
  applyDefaultActionBar(true)
  for i = 1, #actionBars do
    setupActionBar(i)
  end
  save()
  if modules.game_textmessage then
    modules.game_textmessage.displayStatusMessage("Hotbar resetada e preenchida para sua classe e level.")
  end
  return true
end

local consoleFilterRegistered = false
local function onConsoleMessageFilter(message)
  local cmd = message and message:lower():trim() or ""
  if cmd == "!hotbar" or cmd == "!resethotbar" then
    resetToClassDefault()
    return true
  end
  return false
end

local function registerConsoleFilter()
  if consoleFilterRegistered then
    return
  end
  if modules.game_console and modules.game_console.addFilter then
    modules.game_console.addFilter(onConsoleMessageFilter)
    consoleFilterRegistered = true
  end
end

local function unregisterConsoleFilter()
  if not consoleFilterRegistered then
    return
  end
  if modules.game_console and modules.game_console.removeFilter then
    modules.game_console.removeFilter(onConsoleMessageFilter)
  end
  consoleFilterRegistered = false
end

local function refreshDefaultActionBarIfNeeded()
  if not g_game.isOnline() or not actionBars[1] then
    return
  end
  if applyDefaultActionBar() then
    for i = 1, 2 do
      if actionBars[i] then
        unbindActionBar(actionBars[i])
        setupActionBar(i)
      end
    end
    save()
  end
end

function onServerVocationSync(data)
  refreshDefaultActionBarIfNeeded()
end

local function onLevelChange(player, level, levelPercent, oldLevel, oldLevelPercent)
  refreshDefaultActionBarIfNeeded()
end

local function onVocationChange(player, vocation, oldVocation)
  refreshDefaultActionBarIfNeeded()
end

local function isSpell(text) -- returns bool or table (spelldata, param text)
  text = text:lower():trim()

  for spellName, spellData in pairs(SpellInfo['Default']) do
    local words = spellData.words
    local param = spellData.parameter

    if not param then
      if words == text then
        return {data = spellData, spellName = spellName}
      end
    else
      if text:find(words, 1, true) then
        text = text:gsub(words, ""):trim()
        text = text:gsub('"', "")
        text = text:gsub("'", "")
        return {data = spellData, spellName = spellName, param = text}
      end
    end
  end

  return false
end

local function ensureMouseGrabber()
  if mouseGrabberWidget and not mouseGrabberWidget:isDestroyed() then
    return mouseGrabberWidget
  end
  mouseGrabberWidget = g_ui.createWidget('UIWidget')
  mouseGrabberWidget:setVisible(false)
  mouseGrabberWidget:setFocusable(false)
  mouseGrabberWidget.onMouseRelease = onDropActionButton
  return mouseGrabberWidget
end

function init()
  connect(g_game, {
    onGameStart = online,
    onGameEnd = offline,
    onSpellGroupCooldown = onSpellGroupCooldown,
    onSpellCooldown = onSpellCooldown
  })

  connect(LocalPlayer, {
    onVocationChange = onVocationChange,
    onLevelChange = onLevelChange,
    onInventoryChange = scheduleItemCountRefresh
  })

  connect(Container, {
    onOpen = scheduleItemCountRefresh,
    onClose = scheduleItemCountRefresh,
    onUpdateItem = scheduleItemCountRefresh,
    onSizeChange = scheduleItemCountRefresh
  })

  local spellsLib = Spells or (modules.gamelib and modules.gamelib.Spells)
  if spellsLib and spellsLib.registerSuperPromoListener then
    spellsLib.registerSuperPromoListener('game_actionbar', function()
      refreshDefaultActionBarIfNeeded()
    end)
  end

  registerConsoleFilter()
  ensureMouseGrabber()

  if g_game.isOnline() then
    online()
  end
end

function terminate()
  offline()
  unregisterConsoleFilter()

  if mouseGrabberWidget and not mouseGrabberWidget:isDestroyed() then
    mouseGrabberWidget:destroy()
  end
  mouseGrabberWidget = nil

  disconnect(g_game, {
    onGameStart = online,
    onGameEnd = offline,
    onSpellGroupCooldown = onSpellGroupCooldown,
    onSpellCooldown = onSpellCooldown
  })

  disconnect(LocalPlayer, {
    onVocationChange = onVocationChange,
    onLevelChange = onLevelChange,
    onInventoryChange = scheduleItemCountRefresh
  })

  disconnect(Container, {
    onOpen = scheduleItemCountRefresh,
    onClose = scheduleItemCountRefresh,
    onUpdateItem = scheduleItemCountRefresh,
    onSizeChange = scheduleItemCountRefresh
  })
end

function createActionBars()
  local bottomPanel = modules.game_interface.getBottomActionPanel()
  local leftPanel = modules.game_interface.getLeftActionPanel()
  local rightPanel = modules.game_interface.getRightActionPanel()

  -- 1-3: bottom
  -- 4-6: left
  -- 7-9: right
  for i=1,9 do
    local parent
    local index
    local layout

    if i <= 3 then
      parent = bottomPanel
      index = i
      layout = 'actionbar'
    elseif i <= 6 then
      parent = leftPanel
      index = i - 3
      layout = 'sideactionbar'
    else
      parent = rightPanel
      index = i - 6
      layout = 'sideactionbar'
    end

    actionBars[i] = g_ui.loadUI(layout, parent)
    actionBars[i]:setId("actionbar."..i)
    actionBars[i].n = i
    parent:moveChildToIndex(actionBars[i], index)
  end
end

local function destroyActionBars()
  for index, actionbar in ipairs(actionBars) do
    unbindActionBar(actionbar)
  end

  for i, panel in ipairs(actionBars) do
    if panel and not panel:isDestroyed() then
      panel:destroy()
    end
  end
  actionBars = {}
end

function offline()
  if countRefreshEvent then
    removeEvent(countRefreshEvent)
    countRefreshEvent = nil
  end

  -- save settings to json
  save()
  settingsFile = ""
  settings = {}

  -- destroy windows
  destroyAssignWindows()
  cachedSettings = nil
  if mouseGrabberWidget and not mouseGrabberWidget:isDestroyed() then
    if mouseGrabberWidget.isGrabbed then
      if mouseGrabberWidget:isGrabbed() then
        mouseGrabberWidget:ungrabMouse()
      end
    elseif g_ui and g_ui.isMouseGrabbed and g_ui.isMouseGrabbed() then
      mouseGrabberWidget:ungrabMouse()
    end
    mouseGrabberWidget:setVisible(false)
  end

  destroyActionBars()
end

function online()
  registerConsoleFilter()
  ensureMouseGrabber()
  settingsFile = getActionBarSettingsFile()
  -- load settings
  load()
  applyDefaultActionBar()

  -- onGameStart and module startup can both reach this function
  destroyActionBars()

  -- create actionbars
  createActionBars()

  -- show & setup actionbars
  show()

  destroyAssignWindows()
  scheduleEvent(refreshDefaultActionBarIfNeeded, 300)
  scheduleItemCountRefresh()
end

function show()
  for i=1,#actionBars do
    local actionbar = actionBars[i]
    local enabled = g_settings.getBoolean("actionbar"..i, false)

    actionbar:setOn(enabled)
    setupActionBar(i)
  end
end

function refresh()
  -- first save
  save()

  -- recheck file
  settingsFile = getActionBarSettingsFile()

  -- load settings
  load()
  applyDefaultActionBar()

  -- rebuild from scratch so profile changes never stack duplicate actionbars
  destroyActionBars()

  -- setup actionbars
  createActionBars()
  show()

  destroyAssignWindows()
  scheduleEvent(refreshDefaultActionBarIfNeeded, 300)
end

function translateHotkeyDesc(text)
  -- formatting similar to cip Tibia 12
  if not text then 
    return ""
  end

  local values = {
    {"Shift", "S"},
    {"Ctrl", "C"},
    {"+", ""},
    {"PageUp", "PgUp"},
    {"PageDown", "PgDown"},
    {"Enter", "Return"},
    {"Insert", "Ins"},
    {"Delete", "Del"},
    {"Escape", "Esc"}
  }

  for i, v in pairs(values) do
    text = text:gsub(v[1], v[2])
  end

  if text:len() > 6 then
    text = text:sub(text:len()-3,text:len())
    text = "..."..text
  end

  return text
end

function destroyAssignWindows()
  local windows = {
    'assignItemWindow',
    'assignSpellWindow',
    'assignTextWindow',
    'assignHotkeyWindow'
  }

  local rootWidget = g_ui.getRootWidget()
  for i, id in ipairs(windows) do
    local widget = rootWidget[id]

    if widget then
      widget:destroy()
    end
  end
end

function changeLockState(widget)
  local actionbar = widget:getParent():getParent()

  widget:setOn(not widget:isOn())
  widget.image:setOn(widget:isOn())
  actionbar.locked = not widget:isOn()

  settings[actionbar:getId()] = not widget:isOn() or nil
end

function moveActionButtons(widget)
  local dir = widget:getId()
  local actionBar = widget:getParent():getParent()
  local scroll = actionBar.actionScroll
  local buttons = {actionBar.prevPanel.prev, actionBar.prevPanel.first, actionBar.nextPanel.next, actionBar.nextPanel.last}

  if dir == "next" then
    scroll:increment(37)
  elseif dir == "last" then
    scroll:setValue(scroll:getMaximum())
  elseif dir == "prev" then
    scroll:decrement(37)
  else
    scroll:setValue(scroll:getMinimum())
  end

  local prevEnabled = scroll:getValue() > 0
  local nextEnabled = scroll:getValue() < scroll:getMaximum()
  
  buttons[1]:setOn(prevEnabled)
  buttons[2]:setOn(prevEnabled)
  buttons[3]:setOn(nextEnabled)
  buttons[4]:setOn(nextEnabled)
  buttons[1].image:setOn(prevEnabled)
  buttons[2].image:setOn(prevEnabled)
  buttons[3].image:setOn(nextEnabled)
  buttons[4].image:setOn(nextEnabled)
end

function onDropActionButton(self, mousePosition, mouseButton)
  if not g_ui.isMouseGrabbed() then return end

  local clickedWidget = modules.game_interface.getRootPanel():recursiveGetChildByPos(mousePosition, false)
  if clickedWidget and clickedWidget:getParent() and clickedWidget:getParent():getStyleName():find('ActionButton') then
    if cachedSettings then
      clickedWidget = clickedWidget:getParent()
      if clickedWidget ~= cachedSettings.widget then
        local clickedHotkey = clickedWidget.hotkey
        local cachedHotkey = cachedSettings.widget.hotkey

        settings[cachedSettings.id] = settings[clickedWidget:getId()]
        settings[clickedWidget:getId()] = cachedSettings.data
        
        local clickedTill = clickedWidget.cooldownTill or 0
        local clickedStart = clickedWidget.cooldownStart or 0
        local cachedTill = cachedSettings.widget.cooldownTill or 0
        local cachedStart = cachedSettings.widget.cooldownStart or 0

        cachedSettings.widget.cooldownTill = clickedTill
        cachedSettings.widget.cooldownStart = clickedStart
        clickedWidget.cooldownTill = cachedTill
        clickedWidget.cooldownStart = cachedStart

        -- hotkeys remain unchanged
        settings[cachedSettings.id] = settings[cachedSettings.id] or {}
        settings[cachedSettings.id].hotkey = cachedHotkey
        settings[clickedWidget:getId()] = settings[clickedWidget:getId()] or {}
        settings[clickedWidget:getId()].hotkey = clickedHotkey

        updateCooldown(clickedWidget)
        updateCooldown(cachedSettings.widget)
        setupButton(cachedSettings.widget)
        setupButton(clickedWidget)
      end
    end
  end

  if cachedSettings and cachedSettings.widget and not cachedSettings.widget:isDestroyed() and cachedSettings.widget.item then
    cachedSettings.widget.item:setBorderColor('#00000000')
  end
  cachedSettings = nil
  g_mouse.popCursor('target')
  self:ungrabMouse()
end

function setupActionBar(n)
  local actionbar = actionBars[n]
  local visible = actionbar:isVisible()
  locked = settings[actionbar:getId()]
  actionbar.tabBar.onMouseWheel = nil -- disable scroll wheel

  actionbar.locked = locked
  actionbar.nextPanel.lock:setOn(not locked)
  actionbar.nextPanel.lock.image:setOn(not locked)

  if not visible then
    return actionbar.tabBar:destroyChildren() -- will hopefully lower stress
  else
    actionbar.tabBar:destroyChildren()
    local maxSlots = (n == 1) and getBottomBarMaxSlots() or 50
    for i=1,maxSlots do
      local layout = n < 4 and 'ActionButton' or 'SideActionButton'
      local widget = g_ui.createWidget(layout, actionbar.tabBar)
      widget:setId(actionbar.n.."."..i)

      setupButton(widget)
    end
  end
end

function setupButton(widget)
  local id = widget:getId()
  local config = settings[id]
  local actionbar = widget:getParent():getParent()

  -- disable count
  widget.item:setShowCount(false)

  -- remove callback to avoid recurrency
  widget.item.onItemChange = nil

  -- clear settings
  widget.type = TYPE.BLANK
  widget.text:setText("")
  widget.parameterText:setText("")
  if widget.item:getItemId() ~= 0 then
    widget.item:setItemId(0)
  end
  widget.item:setOn(false)
  widget.autoSay = nil
  widget.action = ACTION.BLANK
  widget.spellData = nil
  widget.item:setItemVisible(true)
  widget.text:setImageSource('')
  widget.hotkey = config and config.hotkey or ""
  widget.callback = nil

  -- add new settings
  if config and config.type then
    widget.item:setOn(true)
    widget.type = config.type
    widget.text:setText(config.sayText or "")
    if widget.item:getItemId() ~= (config.itemId and config.itemId > 100 and config.itemId or 0) then
      widget.item:setItem(Item.create(config.itemId, 50))
    end
    widget.sayText = config.sayText
    widget.autoSay = config.autoSay
    widget.action = config.action
    widget.spellData = config.spellData
    if config.type ~= 0 and config.type ~= 3 then
      widget.item:setItemVisible(false)
    end
  end

  -- callback & real-time item count
  setupAction(widget)
  updateSlotItemCount(widget)

  --hotkey
  widget.hotkeyLabel:setText(translateHotkeyDesc(widget.hotkey))
  
  if widget.spellData then
    --image
    widget.text:setImageSource(widget.spellData.source)
    widget.text:setImageClip(widget.spellData.clip)

    --param
    local param = widget.spellData.param
    if param and param:len() > 6 then
      param = param:sub(1,5) .. "..."
    end
    widget.parameterText:setText(param or "")
  else
    widget.text:setImageSource('')
  end

  widget.item.onDragEnter = function(self)
    if g_ui.isMouseGrabbed() or actionbar.locked then return end
    local grabber = ensureMouseGrabber()
    grabber:grabMouse()
    g_mouse.pushCursor('target')

    self:setBorderColor('#FFFFFF')
    cachedSettings = {id=widget:getId(), data=settings[widget:getId()], widget=widget}
  end

  -- popupmenu & execute action
  widget.onMouseRelease = function(widget, mousePos, mouseButton)
    if mouseButton == MouseRightButton then 

      local menu = g_ui.createWidget('PopupMenu')
      menu:setGameMenu(true)
      menu:addOption(widget.spellData and tr('Edit Spell') or tr('Assign Spell'), function() assignSpell(widget) end)
      menu:addOption(widget.item:getItemId() > 100 and tr('Edit Object') or tr('Assign Object'), function() assignItem(widget) end)
      menu:addOption(widget.text:getText():len() > 0 and tr('Edit Text') or tr('Assign Text'), function() assignText(widget) end)
      menu:addOption(widget.hotkey and tr('Edit Hotkey') or tr('Assign Hotkey'), function() assignHotkey(widget) end)

      if widget.type > 0 then
        menu:addSeparator()
        menu:addOption(tr('Clear Action'), function() resetSlot(widget) end)
      end
      menu:display(mousePos)
    elseif mouseButton == MouseLeftButton and widget.callback then 
      widget.callback()
    end
  end

  widget.item.onItemChange = function(widget)
    widget:setOn(true)
    assignItem(widget:getParent())
  end

  -- tooltip
  local itemAction
  if widget.type == TYPE.ITEM then
    if widget.action == ACTION.EQUIP then
      itemAction = "Equip/Unequip this object"
    elseif widget.action == ACTION.USE then
      itemAction = "Use this object"
    elseif widget.action == ACTION.USE_SELF then
      itemAction = "Use this object on Yourself"
    elseif widget.action == ACTION.USE_TARGET then
      itemAction = "Use this object on Attack Target"
    elseif widget.action == ACTION.USE_CROSS then
      itemAction = "Use this object with Crosshair"
    end
  end

  local actionDesc
  local spellData = widget.spellData
  if widget.type == TYPE.BLANK then
    actionDesc = "None"
  elseif widget.type == TYPE.TEXT then
    actionDesc = 'Say: "'..widget.text:getText()..'"\n'
    actionDesc = actionDesc.. "Auto sent:  " .. (widget.autoSay and "Yes" or "No")
  elseif widget.type == TYPE.SPELL then
    local paramText 
    if spellData.param and spellData.param:len() > 0 then
      paramText = ' "'.. spellData.param ..'"' 
    else 
      paramText = ""
    end
    actionDesc = "Cast " .. spellData.name .."\n"
    actionDesc = actionDesc.. "Formula:  ".. spellData.words .. paramText.."\n"
    actionDesc = actionDesc.. "Cooldown:  "..spellData.cd.."s\n"
    actionDesc = actionDesc.. "Mana:  "..spellData.mana
  elseif widget.type == TYPE.ITEM then
    actionDesc = itemAction
  end

  local hotkeyDesc = widget.hotkey and widget.hotkey:len() > 0 and widget.hotkey or "None"
  local tooltip = "Action Button "..id
  tooltip = tooltip.."\n\n\tAction:  ".. actionDesc
  tooltip = tooltip.."\nHotkeys:  ".. hotkeyDesc

  widget.item:setTooltip(tooltip)
end

function resetSlot(widget)
  local hotkey = settings[widget:getId()] and settings[widget:getId()].hotkey or nil
  if hotkey and hotkey:len() > 0 and widget.callback then
    local gameRootPanel = modules.game_interface.getRootPanel()
    g_keyboard.unbindKeyPress(widget.hotkey, widget.callback, gameRootPanel)
  end
  
  if hotkey then
    settings[widget:getId()] = {hotkey=hotkey}
  else
    settings[widget:getId()] = nil
  end

  setupButton(widget)
end

function assignItem(widget)
  destroyAssignWindows()
  local radio = UIRadioGroup.create()
  local item = widget.item:getItem()
  local id = widget.item:getItemId()

  -- check if item wasn't cleared
  if id == 0 and widget.item:isOn() then
    return resetSlot(widget) 
  end

  -- create window
  window = g_ui.loadUI('object', g_ui.getRootWidget())
  window:show()
  window:raise()
  window:focus()

  -- basics
  window:setText("Assign Object to Action Button "..widget:getId())
  window:setId("assignItemWindow")

  -- select item
  window.select.onClick = function()
    modules.game_itemselector.show(widget.item)
  end

  -- checks
  window.item:setShowCount(false)
  window.item.onItemChange = function(widget)
    local item = window.item:getItem()

    if item then
      for i, child in ipairs(window.checks:getChildren()) do
        -- add to radio grouo
        radio:addWidget(child)

        -- enabled
        if item:getId() < 100 then
          child:setEnabled(false)
        elseif i < 4 then
          local check = item:isMultiUse()
          child:setEnabled(check)
          if check then
            radio:selectWidget(child)
          end
        elseif g_game.getClientVersion() >= 910 then
          if i == 4 then
  --           local check = item:getClothSlot() > 0
            local check = true -- unfortunately two handed weapons returns cloth 0, so we have to disable this check
            child:setEnabled(check)
            if check then
              radio:selectWidget(child)
            end
          else
            child:setEnabled(true)
            radio:selectWidget(child)
          end
        else
          child:setVisible(false)
        end
      end
    end

    -- validation
    window.buttonOk:setEnabled(item and item:getId() > 100)
    window.buttonApply:setEnabled(item and item:getId() > 100)
  end

  window.item:setItemId(id)

  -- select current action, if exists
  local actionType = widget.action or 0
  if actionType > ACTION.BLANK then
    local id
    if actionType == ACTION.USE_SELF then
      id = "useSelf"
    elseif actionType == ACTION.USE_TARGET then
      id = "useTarget"
    elseif actionType == ACTION.USE_CROSS then
      id = "useCross"
    elseif actionType == ACTION.EQUIP then
      id = "equip"
    elseif actionType == ACTION.USE then
      id = "use"
    end

    for i, child in ipairs(radio.widgets) do
      local childId = child:getId()
      if childId == id then
        radio:selectWidget(child)
        break
      end
    end
  end

  -- functions
  local okFunc = function(destroy)
    local hotkey = settings[widget:getId()] and settings[widget:getId()].hotkey
    if hotkey and hotkey:len() > 0 and widget.callback then
      local gameRootPanel = modules.game_interface.getRootPanel()
      g_keyboard.unbindKeyPress(widget.hotkey, widget.callback, gameRootPanel)
    end

    settings[widget:getId()] = {hotkey=hotkey}
    settings[widget:getId()].itemId = window.item:getItemId()
    settings[widget:getId()].type = TYPE.ITEM

    local selected = radio:getSelectedWidget():getId()
    if selected == "useSelf" then
      settings[widget:getId()].action = ACTION.USE_SELF
    elseif selected == "useTarget" then
      settings[widget:getId()].action = ACTION.USE_TARGET
    elseif selected == "useCross" then
      settings[widget:getId()].action = ACTION.USE_CROSS
    elseif selected == "equip" then
      settings[widget:getId()].action = ACTION.EQUIP
    else
      settings[widget:getId()].action = ACTION.USE
    end

    if destroy then
      window:destroy()
      radio:destroy()
    end
    setupButton(widget)
  end

  local cancelFunc = function()
    setupButton(widget)
    window:destroy()
    radio:destroy()
  end

  -- callbacks
  window.buttonOk.onClick = function() okFunc(true) end
  window.onEnter = function() okFunc(true) end
  window.buttonApply.onClick = function() okFunc(false) end
  window.buttonClose.onClick = cancelFunc
  window.onEscape = cancelFunc

  local actionbar = widget:getParent():getParent()
  if actionbar.locked then
    cancelFunc()
  end
end

function assignText(widget)
  destroyAssignWindows()

  -- create window
  window = g_ui.loadUI('text', g_ui.getRootWidget())
  window:show()
  window:raise()
  window:focus()

  window.text.onTextChange = function(self, text)
    window.buttonOk:setEnabled(text:len() > 0)
    window.buttonApply:setEnabled(text:len() > 0)
  end

  -- copy settings from current widget
  window.text:setText(widget.text:getText())
  if widget.type > 0 then
    window.checkPanel.tick:setChecked(widget.autoSay)
  end

  -- functions
  local okFunc = function(destroy) 
    local autoSay = window.checkPanel.tick:isChecked()
    local text = window.text:getText()

    local hotkey = settings[widget:getId()] and settings[widget:getId()].hotkey
    if hotkey and hotkey:len() > 0 and widget.callback then
      local gameRootPanel = modules.game_interface.getRootPanel()
      g_keyboard.unbindKeyPress(hotkey, widget.callback, gameRootPanel)
    end

    settings[widget:getId()] = {hotkey=hotkey}

    local spell = isSpell(text)
    if spell then -- entered text is spell
      local paramText = spell.param
      local spellData = spell.data
      local newGroup = {}
      if type(spellData.group) == "table" then
        for groupId, _ in pairs(spellData.group) do
          table.insert(newGroup, groupId)
        end
      end

      settings[widget:getId()].type = TYPE.SPELL
      settings[widget:getId()].spellData = {
        words = spellData.words,
        cd = spellData.exhaustion/1000,
        mana = spellData.mana,
        source = SpelllistSettings['Default'].iconFile,
        clip = Spells.getImageClip(SpellIcons[spellData.icon][1], 'Default'),
        name = spell.spellName,
        param = paramText,
        group = newGroup,
        id = spellData.id
      }
    else -- is just text
      settings[widget:getId()].sayText = text
      settings[widget:getId()].type = TYPE.TEXT
      settings[widget:getId()].autoSay = autoSay
    end
  
    if destroy then
      window:destroy()
    end
    setupButton(widget)
  end
  local cancelFunc = function()
    window:destroy()
    setupButton(widget)
  end

  -- buttons
  window.buttonOk.onClick = function() okFunc(true) end
  window.buttonApply.onClick = function() okFunc(false) end
  window.buttonClose.onClick = cancelFunc
  window.onEscape = cancelFunc
  window.onEnter = function() okFunc(true) end

  local actionbar = widget:getParent():getParent()
  if actionbar.locked then
    cancelFunc()
  end
end

function assignSpell(widget)
  destroyAssignWindows()
  local radio = UIRadioGroup.create()

  -- create window
  window = g_ui.loadUI('spell', g_ui.getRootWidget())
  window:show()
  window:raise()
  window:focus()

  window:setText("Assign Spell to Action Button "..widget:getId())

  -- old tibia does not send vocation
  if g_game.getClientVersion() < 910 then
    window.checkPanel:setVisible(false)
  end

  local spells = modules.gamelib.SpellInfo['Default']
  for spellName, spellData in pairs(spells) do
    local widget = g_ui.createWidget('SpellPreview', window.spellList)
    -- radio
    radio:addWidget(widget)
    local newGroup = {}
    if type(spellData.group) == "table" then
      for groupId, _ in pairs(spellData.group) do
        table.insert(newGroup, groupId)
      end
    end

    widget:setId(spellData.id)
    widget:setText(spellName.."\n"..spellData.words)
    widget.voc = spellData.vocations
    widget.param = spellData.parameter
    widget.source = SpelllistSettings['Default'].iconFile
    widget.clip = Spells.getImageClip(SpellIcons[spellData.icon][1], 'Default')
    widget.image:setImageSource(widget.source)
    widget.image:setImageClip(widget.clip)

    widget.spellData = {
      words = spellData.words,
      cd = spellData.exhaustion/1000,
      mana = spellData.mana,
      source = widget.source,
      clip = widget.clip,
      name = spellName,
      param = spellData.parameter,
      group = newGroup,
      id = spellData.id
    }
  end

  -- sort alphabetically
  local widgets = window.spellList:getChildren()
  table.sort(widgets, function(a, b) return a.spellData.name < b.spellData.name end)
  for i, widget in ipairs(widgets) do
    window.spellList:moveChildToIndex(widget, i)
  end

  local function filterByVocation(a, filter)
     -- disable callback
    window.spellList.onChildFocusChange = nil

    local widgets = window.spellList:getChildren()
    local localPlayer = g_game.getLocalPlayer()
    local vocation = translateVocation(localPlayer:getVocation())
    local spellsLib = Spells or (modules.gamelib and modules.gamelib.Spells)

    -- visible
    local fistVisible = nil
    for i, widget in ipairs(widgets) do
      local viable = not filter
      if filter then
        if spellsLib and spellsLib.isSpellAllowedForPlayer then
          viable = spellsLib.isSpellAllowedForPlayer(widget.voc, localPlayer)
        else
          viable = table.find(widget.voc, vocation) and true or false
        end
      end
      widget:setVisible(viable)
      if viable and not fistVisible then
        fistVisible = widget
        radio:selectWidget(fistVisible)
      end
    end

    -- select current one if exist
    local currentSpell = widget.spellData and widget.spellData.id or 0
    if currentSpell > 0 then
      for i, child in ipairs(radio.widgets) do
        local childId = child.spellData.id

        if childId == currentSpell then
          child:setVisible(true)
          window.spellList:ensureChildVisible(child)
          radio:selectWidget(child)
          break
        end
      end
    end
  end

  -- callback
  radio.onSelectionChange = function(widget, selected)
    if selected then
      local name = selected:getText()
      local source = selected.source
      local clip = selected.clip
      local param = selected.param

      -- preview
      window.preview:setText(name)
      window.preview.image:setImageSource(source)
      window.preview.image:setImageClip(clip)

      -- param
      window.paramLabel:setOn(param)
      window.paramText:setEnabled(param)
      window.spellList:ensureChildVisible(widget)
    end
  end

  window.checkPanel.tick.onCheckChange = filterByVocation
  filterByVocation(nil, true)

  local okFunc = function(destroy) 
    local selected = radio:getSelectedWidget()
    local paramWidgetText = window.paramText:getText()
    if not selected then return end

    selected.spellData.param = paramWidgetText

    local hotkey = settings[widget:getId()] and settings[widget:getId()].hotkey   
    if hotkey and hotkey:len() > 0 and widget.callback then
      local gameRootPanel = modules.game_interface.getRootPanel()
      g_keyboard.unbindKeyPress(widget.hotkey, widget.callback, gameRootPanel)
    end

    settings[widget:getId()] = {hotkey=hotkey}
    settings[widget:getId()].spellData = selected.spellData
    settings[widget:getId()].type = TYPE.SPELL
 
    if destroy then
      window:destroy()
    end
    setupButton(widget)
  end
  local cancelFunc = function() 
    window:destroy()
    setupButton(widget)
  end

  window.buttonOk.onClick = function() okFunc(true) end
  window.buttonApply.onClick = function() okFunc(false) end
  window.buttonClose.onClick = cancelFunc
  window.onEscape = cancelFunc
  window.onEnter = function() okFunc(true) end

  local actionbar = widget:getParent():getParent()
  if actionbar.locked then
    cancelFunc()
  end
end

function assignHotkey(widget)
  destroyAssignWindows()

  -- create window
  window = g_ui.loadUI('hotkey', g_ui.getRootWidget())
  window:show()
  window:raise()
  window:focus()

  local barN = widget:getParent():getParent().n
  local barDesc
  if barN < 4 then
    barDesc = "Bottom"
  elseif barN < 7 then
    barDesc = "Left"
  else
    barDesc = "Right"
  end

  -- things
  barDesc = barDesc.." Action Bar: Action Button "..widget:getId()
  window:setText('Edit Hotkey for "'..barDesc)
  window.desc:setText(window.desc:getText()..barDesc..'"')
  window.display:setText(widget.hotkey or "")
  
  -- hotkey
  window:grabKeyboard()
  window.onKeyDown = function(window, keyCode, keyboardModifiers)
    local keyCombo = determineKeyComboDesc(keyCode, keyboardModifiers)
    window.display:setText(keyCombo)
    return true
  end

  local okFunc = function() 
    local hotkey = window.display:getText()

    if settings[widget:getId()].hotkey and settings[widget:getId()].hotkey:len() > 0 and widget.callback then
      local gameRootPanel = modules.game_interface.getRootPanel()
      g_keyboard.unbindKeyPress(widget.hotkey, widget.callback, gameRootPanel)
    end
    settings[widget:getId()] = settings[widget:getId()] or {}
    settings[widget:getId()].hotkey = hotkey
  
    window:destroy()
    setupButton(widget)
  end
  local clearFunc = function() 
    window.display:setText('')
    local hotkey = window.display:getText()

    if settings[widget:getId()].hotkey and settings[widget:getId()].hotkey:len() > 0 and widget.callback then
      local gameRootPanel = modules.game_interface.getRootPanel()
      g_keyboard.unbindKeyPress(widget.hotkey, widget.callback, gameRootPanel)
    end
    settings[widget:getId()] = settings[widget:getId()] or {}
    settings[widget:getId()].hotkey = hotkey
  
    window:destroy()
    setupButton(widget)
  end
  local closeFunc = function() 
    window:destroy()
    setupButton(widget)
  end

  window.buttonOk.onClick = okFunc
  window.buttonClear.onClick = clearFunc
  window.buttonClose.onClick = closeFunc

  local actionbar = widget:getParent():getParent()
  if actionbar.locked then
    closeFunc()
  end
end

function setupAction(widget)
  if widget.type == TYPE.BLANK then 
    return
  end
  if widget.type == TYPE.TEXT then
    widget.callback = function()
      flashActionSlot(widget)
      if modules.game_interface.isChatVisible() then
        if widget.autoSay then
          modules.game_console.sendMessage(widget.sayText)
        else
          modules.game_console.setTextEditText(widget.sayText)
        end
      elseif widget.autoSay then
        g_game.talk(widget.sayText)
      end
    end
  elseif widget.type == TYPE.SPELL then
    widget.callback = function()
      flashActionSlot(widget)
      if g_app.isMobile() then -- turn to direction of targer
        local target = g_game.getAttackingCreature()
        if target then
          local pos = g_game.getLocalPlayer():getPosition()
          local tpos = target:getPosition()
          if pos and tpos then
            local offx = tpos.x - pos.x
            local offy = tpos.y - pos.y
            if offy < 0 and offx <= 0 and math.abs(offx) < math.abs(offy) then
              g_game.turn(Directions.North)
            elseif offy > 0 and offx >= 0 and math.abs(offx) < math.abs(offy) then
              g_game.turn(Directions.South)
            elseif offx < 0 and offy <= 0 and math.abs(offx) > math.abs(offy) then
              g_game.turn(Directions.West)
            elseif offx > 0 and offy >= 0 and math.abs(offx) > math.abs(offy) then
              g_game.turn(Directions.East)
            end
          end
        end
      end
      local paramText 
      if widget.spellData.param and widget.spellData.param:len() > 0 then
        paramText = ' "'.. widget.spellData.param ..'"' 
      else 
        paramText = ""
      end
      g_game.talk(widget.spellData.words..paramText)
    end
  elseif widget.type == TYPE.ITEM then
    widget.callback = function()
      flashActionSlot(widget)
      if widget.action == ACTION.BLANK then
        return
      elseif widget.action == ACTION.EQUIP then
        if g_game.getClientVersion() >= 910 then
          local item = Item.create(widget.item:getItemId())
          return g_game.equipItem(item)
        end
      elseif widget.action == ACTION.USE then
        if g_game.getClientVersion() < 780 then
          local item = g_game.findPlayerItem(widget.item:getItemId(), widget.item:getItemSubType() or -1)
          if item then
            g_game.use(item)
          end
        else
          g_game.useInventoryItem(widget.item:getItemId())
        end
      elseif widget.action == ACTION.USE_SELF then
        if g_game.getClientVersion() < 780 then
          local item = g_game.findPlayerItem(widget.item:getItemId(), widget.item:getItemSubType() or -1)
          if item then
            g_game.useWith(item, g_game.getLocalPlayer())
          end
        else
          g_game.useInventoryItemWith(widget.item:getItemId(), g_game.getLocalPlayer(), widget.item:getItemSubType() or -1)
        end
      elseif widget.action == ACTION.USE_TARGET then
        local attackingCreature = g_game.getAttackingCreature()
        if not attackingCreature then
          local item = Item.create(widget.item:getItemId())
          if g_game.getClientVersion() < 780 then
            local tmpItem = g_game.findPlayerItem(widget.item:getItemId(), widget.item:getItemSubType() or -1)
            if not tmpItem then return end
            item = tmpItem
          end
          modules.game_interface.startUseWith(item, widget.item:getItemSubType() or - 1)
          return
        end
        if not attackingCreature:getTile() then return end
        if g_game.getClientVersion() < 780 then
          local item = g_game.findPlayerItem(widget.item:getItemId(), widget.item:getItemSubType() or -1)
          if item then
            g_game.useWith(item, attackingCreature, widget.item:getItemSubType() or -1)
          end
        else
          g_game.useInventoryItemWith(widget.item:getItemId(), attackingCreature, widget.item:getItemSubType() or -1)
        end
      elseif widget.action == ACTION.USE_CROSS then
        local item = Item.create(widget.item:getItemId())
        if g_game.getClientVersion() < 780 then
          local tmpItem = g_game.findPlayerItem(widget.item:getItemId(), widget.item:getItemSubType() or -1)
          if not tmpItem then return true end
          item = tmpItem
        end
        modules.game_interface.startUseWith(item, widget.item:getItemSubType() or - 1)
      end
    end
  end

  if widget.hotkey and widget.hotkey:len() > 0 and widget.callback then
    local gameRootPanel = modules.game_interface.getRootPanel()
    g_keyboard.bindKeyPress(widget.hotkey, widget.callback, gameRootPanel)
  end
end

function onSpellCooldown(iconId, duration)
  for index, actionbar in ipairs(actionBars) do
    for i, child in ipairs(actionbar.tabBar:getChildren()) do
      if child.type == 2 and child.spellData.id == iconId then
        startCooldown(child, duration)
      end
    end
  end
end

function onSpellGroupCooldown(groupId, duration)
  for index, actionbar in ipairs(actionBars) do
    for i, child in ipairs(actionbar.tabBar:getChildren()) do
      if child.type == 2 and child.spellData.group then
        for i, group in ipairs(child.spellData.group) do
          if groupId == group then
            startCooldown(child, duration)
          end
        end
      end
    end
  end
end

function startCooldown(action, duration)
  if not action or action:isDestroyed() then return end
  if type(action.cooldownTill) == 'number' and action.cooldownTill > g_clock.millis() + duration then
    return -- already has cooldown with greater duration
  end
  if action.cooldownEvent then
    removeEvent(action.cooldownEvent)
    action.cooldownEvent = nil
  end
  action.cooldownStart = g_clock.millis()
  action.cooldownTill = g_clock.millis() + duration
  updateCooldown(action)
end

function updateCooldown(action)
  if not action or action:isDestroyed() or not action.cooldownTill then return end
  local timeleft = action.cooldownTill - g_clock.millis()
  if timeleft <= 50 then
    action.cooldown:setPercent(100)
    action.cooldownEvent = nil
    action.cooldown:setText("")
    return
  end
  local duration = math.max(1, (action.cooldownTill - (action.cooldownStart or action.cooldownTill)))
  local formattedText
  if timeleft > 60000 then
    formattedText = math.floor(timeleft / 60000) .. "m"
  else
    formattedText = timeleft/1000
    formattedText = math.floor(formattedText * 10) / 10
    formattedText = math.floor(formattedText) .. "." .. math.floor(formattedText * 10) % 10
  end

  local retry
  if timeleft > 60000 then
    retry = math.min(math.floor(timeleft * 0.1), 60 * 1000)
    retry = math.max(retry, 100)
  elseif timeleft > 1000 then
    retry = 100
  else
    retry = 30
  end
  action.cooldown:setText(formattedText) 
  action.cooldown:setPercent(100 - math.floor(100 * timeleft / duration))
  action.cooldownEvent = scheduleEvent(function() updateCooldown(action) end, retry)
end

function save()
  if type(settingsFile) ~= "string" or settingsFile == "" then
    return
  end

  local status, result = pcall(function() return json.encode(settings, 2) end)
  if not status then
      return g_logger.error(
                 "Error while saving top bar settings. Data won't be saved. Details: " ..
                     result)
  end

  if result:len() > 100 * 1024 * 1024 then
      return g_logger.error(
                 "Something went wrong, file is above 100MB, won't be saved")
  end

  g_resources.writeFileContents(settingsFile, result)
end

function load()
  if type(settingsFile) ~= "string" or settingsFile == "" then
    settings = {}
    return
  end

  if g_resources.fileExists(settingsFile) then
      local status, result = pcall(function()
          return json.decode(g_resources.readFileContents(settingsFile))
      end)
      if not status or type(result) ~= "table" then
          settings = {}
          return g_logger.error(
                     "Error while reading top bar settings file. Details: " ..
                         tostring(result))
      end
      local charName = g_game.getCharacterName and g_game.getCharacterName() or ""
      if charName ~= "" and result._ownerChar and result._ownerChar ~= charName then
          settings = {}
      else
          settings = result
      end
  else
      settings = {}
  end
end