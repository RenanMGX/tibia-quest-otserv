-- Closed bags & nested sub-bags integration for game_bot.
-- Designed to work identically on OTClientV8 Desktop and OTClient Web (WASM)
-- without disturbing manually opened player containers or triggering bot spam.

local context = G.botContext
if type(context) ~= "table" then
  return
end

G._closedBagsStore = G._closedBagsStore or {}
G._closedBagsEnabled = G._closedBagsEnabled or {}
G._closedBagsTempIds = G._closedBagsTempIds or {}
G._closedBagsPlayerIds = G._closedBagsPlayerIds or {}

local INV_CONTAINER_SLOTS = {}
do
  local seen = {}
  local candidates = {
    InventorySlotBackpack or 3,
    InventorySlotAmmo or 10
  }
  for _, slot in ipairs(candidates) do
    if type(slot) == "number" and slot >= 1 and not seen[slot] then
      seen[slot] = true
      table.insert(INV_CONTAINER_SLOTS, slot)
    end
  end
end

local EXCLUDED_NAME_PATTERNS = {
  "browse field",
  "depot",
  "locker",
  "inbox",
  "reward",
  "dead ",
  "slain ",
  "remains",
  "corpse",
  "skeleton",
  "grave",
  "tomb",
  "urn"
}

local MAX_OPEN_CONTAINERS = 13 -- Server allows 0..15 (16 max); keep 3 slots headroom for manual opens.
local MAX_SCAN_DEPTH = 6
local MAX_SCAN_JOBS = 120
local MAX_QUEUE_SIZE = 24
local OPEN_TIMEOUT_MS = 1200
local STEP_DELAY_MS = 250 -- Must stay above the server action delay (200ms) so opening bags never replaces a queued potion/rune.
local ACTION_DELAY_MS = 90
local CLOSE_DELAY_MS = 60
local WORKER_WATCHDOG_MS = 10000
local STACK_COOLDOWN_MS = 15000
local CONSUMED_REFRESH_COOLDOWN_MS = 15000
local SCAN_COOLDOWN_MS = 10000
local KNOWN_BAG_RESCAN_MS = 60000
local BACKGROUND_TICK_MS = 500
local PLAYER_BUSY_MS = 2000 -- Player counts as busy for this long after walking or using an item.
local USE_QUIET_MS = 1000
local ACTION_GAP_MS = 300
local MAX_BUSY_DEFER_MS = 60000 -- Upper bound for how long background work waits for a calm moment.

local sessionGen = 1
local busyWorker = false
local busyStartedAt = 0
local workerQueue = {}
local pendingMoves = {}
local failedStackUntil = {}
local lastConsumedRefresh = {}
local lastStackRun = 0
local lastUseAt = 0
local lastWalkAt = 0
local backgroundActive = false
local scanRequest = nil
local dirtyEntries = {}
local marketNames = {}

local function currentTime()
  if g_clock and g_clock.millis then
    return g_clock.millis()
  end
  return (context.now or 0)
end

local function isOnline()
  return g_game and g_game.isOnline and g_game.isOnline() == true
end

local function getCharName()
  if not g_game or not g_game.getCharacterName then
    return ""
  end
  return g_game.getCharacterName() or ""
end

local function isLayoutRestoring()
  return modules and modules.game_layout_saver and modules.game_layout_saver.isRestoring and modules.game_layout_saver.isRestoring() == true
end

local function getNextFreeCid()
  if not g_game or not g_game.getContainers then
    return nil
  end
  local live = g_game.getContainers()
  for cid = 0, 15 do
    if not live[cid] then
      return cid
    end
  end
  return nil
end

local function isEnabled()
  if modules and modules.game_bot and modules.game_bot.isClosedBagsEnabled then
    return modules.game_bot.isClosedBagsEnabled() == true
  end
  local name = getCharName()
  if name ~= "" and G._closedBagsEnabled[name] ~= nil then
    return G._closedBagsEnabled[name] == true
  end
  if G._closedBagsEnabled._default ~= nil then
    return G._closedBagsEnabled._default == true
  end
  return true
end

local function getCharCache()
  local name = getCharName()
  if name == "" then
    return nil
  end
  local store = G._closedBagsStore
  if not store[name] then
    store[name] = {
      containers = {},
      openPaths = {},
      lastFullScan = 0,
      scanning = false
    }
  end
  local cache = store[name]
  cache.containers = cache.containers or {}
  cache.openPaths = cache.openPaths or {}
  return cache
end

-- Opening a bag is a server action: it stops the walk and replaces any queued potion/rune.
local function isPlayerBusy()
  local nowMs = currentTime()
  if nowMs - lastUseAt < PLAYER_BUSY_MS or nowMs - lastWalkAt < PLAYER_BUSY_MS then
    return true
  end
  if g_game.isAttacking and g_game.isAttacking() then
    return true
  end
  local player = g_game.getLocalPlayer()
  if not player then
    return false
  end
  return (player.isWalking and player:isWalking() == true)
    or (player.isAutoWalking and player:isAutoWalking() == true)
    or (player.isServerWalking and player:isServerWalking() == true)
    or false
end

local function safeSchedule(delayMs, fn)
  local gen = sessionGen
  local ms = math.max(10, delayMs or 10)
  local wrapped = function()
    if gen ~= sessionGen then
      return
    end
    local ok, err = pcall(fn)
    if not ok and context.error then
      context.error("Closed bags: callback error: " .. tostring(err))
    end
  end
  if type(context.schedule) == "function" then
    return context.schedule(ms, wrapped)
  elseif type(scheduleEvent) == "function" then
    return scheduleEvent(wrapped, ms)
  end
end

local function refreshActionBarCounts()
  pcall(function()
    if modules and modules.game_actionbar and modules.game_actionbar.refreshItemCounts then
      modules.game_actionbar.refreshItemCounts()
    end
  end)
end

local function clonePath(path)
  local out = {}
  if type(path) ~= "table" then
    return out
  end
  for i = 1, #path do
    local s = path[i]
    out[i] = {
      type = s.type,
      slot = s.slot,
      id = s.id
    }
  end
  return out
end

local function buildPathKey(path)
  if type(path) ~= "table" or #path == 0 then
    return nil
  end
  local first = path[1]
  if not first or first.type ~= "inv" then
    return nil
  end
  local parts = { "inv:" .. tostring(first.slot) }
  for i = 2, #path do
    parts[#parts + 1] = tostring(path[i].slot)
  end
  return table.concat(parts, "/")
end

local function parentKeyOf(key)
  if type(key) ~= "string" then
    return nil
  end
  return key:match("^(.*)/%d+$")
end

local function isExcludedContainer(cont)
  if not cont or not cont.getName or not cont.getContainerItem then
    return true
  end
  local cItem = cont:getContainerItem()
  if not cItem then
    return true
  end
  local lowerName = (cont:getName() or ""):lower()
  if lowerName == "" then
    return true
  end
  for _, pat in ipairs(EXCLUDED_NAME_PATTERNS) do
    if lowerName:find(pat, 1, true) then
      return true
    end
  end
  if cont.isLootContainer and cont:isLootContainer() then
    return true
  end
  if cont.hasPages and cont:hasPages() then
    return true
  end
  if cont.isUnlocked and cont:isUnlocked() == false then
    return true
  end
  return false
end

local function isQuiverContainer(cont)
  if not cont or not cont.getName then
    return false
  end
  local lowerName = (cont:getName() or ""):lower()
  return lowerName:find("quiver", 1, true) ~= nil
end

local function getOpenContainerCount()
  local count = 0
  if not g_game or not g_game.getContainers then
    return 0
  end
  for _, cont in pairs(g_game.getContainers()) do
    if cont then
      count = count + 1
    end
  end
  return count
end

local function getSortedOpenContainers()
  local list = {}
  if not g_game or not g_game.getContainers then
    return list
  end
  for cid, cont in pairs(g_game.getContainers()) do
    if cont then
      table.insert(list, { cid = cid, cont = cont })
    end
  end
  table.sort(list, function(a, b)
    return a.cid < b.cid
  end)
  return list
end

local function destroySilentWindow(cont)
  if not cont then
    return
  end
  pcall(function()
    if cont.window then
      if not cont.window.isDestroyed or not cont.window:isDestroyed() then
        cont.window:hide()
        cont.window:destroy()
      end
      cont.window = nil
      cont.itemsPanel = nil
    end
  end)
end

local function isPlayerProtectedContainer(cid)
  return type(cid) == "number" and G._closedBagsPlayerIds[cid] == true
end

local function markPlayerContainer(cid)
  if type(cid) ~= "number" then
    return
  end
  G._closedBagsPlayerIds[cid] = true
  G._closedBagsTempIds[cid] = nil
  pcall(function()
    if modules and modules.game_layout_saver and modules.game_layout_saver.markContainerSilent then
      modules.game_layout_saver.markContainerSilent(cid, false)
    end
  end)
end

local function markTempContainer(cid, active)
  if type(cid) ~= "number" then
    return false
  end
  if active then
    if G._closedBagsPlayerIds[cid] then
      return false
    end
    G._closedBagsTempIds[cid] = true
    pcall(function()
      if modules and modules.game_layout_saver and modules.game_layout_saver.markContainerSilent then
        modules.game_layout_saver.markContainerSilent(cid, true)
      end
    end)
    return true
  else
    G._closedBagsTempIds[cid] = nil
    pcall(function()
      if modules and modules.game_layout_saver and modules.game_layout_saver.markContainerSilent then
        modules.game_layout_saver.markContainerSilent(cid, false)
      end
    end)
    return true
  end
end

local function clearPendingOpen(expectedRec)
  if not expectedRec or G._closedBagsPendingOpen == expectedRec then
    G._closedBagsPendingOpen = nil
  end
end

local function pruneSubtree(cache, prefixKey)
  if not cache or type(prefixKey) ~= "string" then
    return
  end
  cache.containers[prefixKey] = nil
  local childPrefix = prefixKey .. "/"
  local prefixLen = #childPrefix
  for k in pairs(cache.containers) do
    if k:sub(1, prefixLen) == childPrefix then
      cache.containers[k] = nil
    end
  end
  for cid, mappedKey in pairs(cache.openPaths) do
    if mappedKey == prefixKey or mappedKey:sub(1, prefixLen) == childPrefix then
      cache.openPaths[cid] = nil
    end
  end
end

local function makeContainerFingerprint(cont)
  if not cont or not cont.getItems then
    return ""
  end
  local items = cont:getItems()
  if type(items) ~= "table" or #items == 0 then
    return "empty"
  end
  local parts = {}
  local limit = math.min(#items, 12)
  for i = 1, limit do
    local it = items[i]
    if it then
      parts[#parts + 1] = tostring(it:getId()) .. "x" .. tostring(it:getCount() or 1)
    end
  end
  return table.concat(parts, ",")
end

local function entryFingerprint(entry)
  if not entry or type(entry.items) ~= "table" or #entry.items == 0 then
    return "empty"
  end
  local parts = {}
  local limit = math.min(#entry.items, 12)
  for i = 1, limit do
    local it = entry.items[i]
    parts[#parts + 1] = tostring(it.id) .. "x" .. tostring(it.count or 1)
  end
  return table.concat(parts, ",")
end

local function getClaimedKeys(cache, excludeCid)
  local claimed = {}
  if not cache or not g_game or not g_game.getContainers then
    return claimed
  end
  local live = g_game.getContainers()
  for cid, key in pairs(cache.openPaths) do
    if cid ~= excludeCid and live[cid] then
      claimed[key] = cid
    elseif not live[cid] then
      cache.openPaths[cid] = nil
    end
  end
  return claimed
end

local function isValidInventoryContainerSlot(slot)
  for _, allowed in ipairs(INV_CONTAINER_SLOTS) do
    if allowed == slot then
      return true
    end
  end
  return false
end

local function layoutPathMatchesInv(layoutPath)
  if type(layoutPath) ~= "table" or #layoutPath == 0 then
    return nil
  end
  if layoutPath[1].type ~= "inv" or not isValidInventoryContainerSlot(layoutPath[1].slot) then
    return nil
  end
  local path = {}
  for i = 1, #layoutPath do
    local s = layoutPath[i]
    if i == 1 then
      path[i] = { type = "inv", slot = s.slot, id = s.id }
    else
      path[i] = { type = "slot", slot = s.slot, id = s.id }
    end
  end
  return path, buildPathKey(path)
end

local function resolveTopLevelContainer(cont, cache, claimedKeys)
  local cItem = cont:getContainerItem()
  local cId = cItem:getId()
  local cid = cont:getId()
  local player = g_game.getLocalPlayer()
  if not player then
    return nil, nil
  end

  if modules and modules.game_layout_saver and modules.game_layout_saver.getContainerPath then
    local ok, lPath = pcall(modules.game_layout_saver.getContainerPath, cid)
    if ok and type(lPath) == "table" and #lPath == 1 then
      local path, key = layoutPathMatchesInv(lPath)
      if path and key and not claimedKeys[key] then
        local invItem = player:getInventoryItem(path[1].slot)
        if invItem and invItem:getId() == cId then
          path[1].id = cId
          return path, key
        end
      end
    end
  end

  local liveSig = makeContainerFingerprint(cont)
  local candidates = {}
  for _, slot in ipairs(INV_CONTAINER_SLOTS) do
    local invItem = player:getInventoryItem(slot)
    if invItem and invItem:getId() == cId and invItem:isContainer() then
      local key = "inv:" .. tostring(slot)
      if not claimedKeys[key] then
        table.insert(candidates, {
          slot = slot,
          key = key,
          path = { { type = "inv", slot = slot, id = cId } }
        })
      end
    end
  end

  if #candidates == 0 then
    return nil, nil
  end
  if #candidates == 1 then
    local cand = candidates[1]
    return cand.path, cand.key
  end

  for _, cand in ipairs(candidates) do
    local entry = cache.containers[cand.key]
    if entry and entry.itemId == cId and entryFingerprint(entry) == liveSig then
      return cand.path, cand.key
    end
  end
  local first = candidates[1]
  return first.path, first.key
end

local function resolveChildContainer(cont, cache, claimedKeys)
  local cItem = cont:getContainerItem()
  local cId = cItem:getId()
  local cid = cont:getId()

  if modules and modules.game_layout_saver and modules.game_layout_saver.getContainerPath then
    local ok, lPath = pcall(modules.game_layout_saver.getContainerPath, cid)
    if ok and type(lPath) == "table" and #lPath >= 2 then
      local path, key = layoutPathMatchesInv(lPath)
      if path and key and not claimedKeys[key] then
        local pKey = parentKeyOf(key)
        local pEntry = pKey and cache.containers[pKey]
        if pEntry and pEntry.itemId == path[#path - 1].id then
          local lastStep = path[#path]
          if lastStep.id == cId then
            return path, key
          end
        end
      end
    end
  end

  local liveSig = makeContainerFingerprint(cont)
  local candidates = {}
  local openList = getSortedOpenContainers()

  for _, item in ipairs(openList) do
    local pCid = item.cid
    local pCont = item.cont
    if pCid ~= cid and not isExcludedContainer(pCont) then
      local pKey = cache.openPaths[pCid]
      local pEntry = pKey and cache.containers[pKey]
      if pKey and pEntry and type(pEntry.path) == "table" then
        local pItems = pCont:getItems()
        if type(pItems) == "table" then
          for slotIdx, slotItem in ipairs(pItems) do
            if slotItem and slotItem:isContainer() and slotItem:getId() == cId then
              local childPath = clonePath(pEntry.path)
              table.insert(childPath, {
                type = "slot",
                slot = slotIdx - 1,
                id = cId
              })
              local key = buildPathKey(childPath)
              if key and not claimedKeys[key] then
                table.insert(candidates, {
                  key = key,
                  path = childPath
                })
              end
            end
          end
        end
      end
    end
  end

  if #candidates == 0 then
    return nil, nil
  end
  if #candidates == 1 then
    return candidates[1].path, candidates[1].key
  end

  for _, cand in ipairs(candidates) do
    local entry = cache.containers[cand.key]
    if entry and entry.itemId == cId and entryFingerprint(entry) == liveSig then
      return cand.path, cand.key
    end
  end
  return candidates[1].path, candidates[1].key
end

local function snapshotContainer(cont, forcedPath, forcedKey)
  if not isOnline() or not cont or isExcludedContainer(cont) then
    return nil, nil
  end
  local cache = getCharCache()
  if not cache then
    return nil, nil
  end
  local cItem = cont:getContainerItem()
  if not cItem then
    return nil, nil
  end

  local cid = cont:getId()
  local cId = cItem:getId()
  local claimed = getClaimedKeys(cache, cid)
  local path = nil
  local key = nil

  if forcedPath and forcedKey and not claimed[forcedKey] then
    path = clonePath(forcedPath)
    key = forcedKey
  else
    local existingKey = cache.openPaths[cid]
    if existingKey and not claimed[existingKey] then
      local existingEntry = cache.containers[existingKey]
      if existingEntry and existingEntry.itemId == cId and type(existingEntry.path) == "table" then
        path = existingEntry.path
        key = existingKey
      else
        cache.openPaths[cid] = nil
      end
    end
  end

  if not key then
    if cont:hasParent() then
      path, key = resolveChildContainer(cont, cache, claimed)
    else
      path, key = resolveTopLevelContainer(cont, cache, claimed)
    end
  end

  if not path or not key then
    return nil, nil
  end

  -- Prune stale subtree if this slot previously held a different bag ID.
  local prevEntry = cache.containers[key]
  if prevEntry and prevEntry.itemId ~= cId then
    pruneSubtree(cache, key)
  end

  local itemsSnap = {}
  local childSlots = {}
  local liveItems = cont:getItems() or {}
  for slotIdx, item in ipairs(liveItems) do
    if item then
      local id = item:getId()
      local cnt = item:getCount() or 1
      local sub = item:getSubType() or 0
      local stackable = item:isStackable() == true
      local isCont = item:isContainer() == true
      table.insert(itemsSnap, {
        slot = slotIdx - 1,
        id = id,
        count = cnt,
        subType = sub,
        stackable = stackable,
        isContainer = isCont
      })
      if isCont then
        childSlots[slotIdx - 1] = id
      end
    end
  end

  -- Prune direct child entries whose bag moved away or changed ID.
  local directPrefix = key .. "/"
  local prefixLen = #directPrefix
  for k, entry in pairs(cache.containers) do
    if k:sub(1, prefixLen) == directPrefix then
      local rest = k:sub(prefixLen + 1)
      local childSlotStr = rest:match("^(%d+)")
      local childSlotNum = childSlotStr and tonumber(childSlotStr) or nil
      if childSlotNum == nil then
        cache.containers[k] = nil
      else
        local expectedChildId = childSlots[childSlotNum]
        local directChildKey = directPrefix .. tostring(childSlotNum)
        local directChildEntry = cache.containers[directChildKey]
        if not expectedChildId then
          cache.containers[k] = nil
        elseif k == directChildKey and entry and entry.itemId ~= expectedChildId then
          cache.containers[k] = nil
        elseif directChildEntry and directChildEntry.itemId ~= expectedChildId then
          cache.containers[k] = nil
        end
      end
    end
  end

  cache.openPaths[cid] = key
  cache.containers[key] = {
    key = key,
    path = clonePath(path),
    itemId = cId,
    name = cont:getName() or "",
    lowerName = (cont:getName() or ""):lower(),
    capacity = cont:getCapacity() or 0,
    isQuiver = isQuiverContainer(cont),
    items = itemsSnap,
    updatedAt = currentTime()
  }

  return cache.containers[key], key
end

local function refreshAllOpenMappings()
  if not isOnline() then
    return
  end
  local cache = getCharCache()
  if not cache then
    return
  end
  local openList = getSortedOpenContainers()

  -- Prune dead container IDs from openPaths / player-protected IDs and tag live non-temp bags.
  local liveByCid = {}
  for _, item in ipairs(openList) do
    liveByCid[item.cid] = item.cont
    if not G._closedBagsTempIds[item.cid] and not isExcludedContainer(item.cont) then
      G._closedBagsPlayerIds[item.cid] = true
    end
  end
  for cid in pairs(G._closedBagsPlayerIds) do
    if not liveByCid[cid] then
      G._closedBagsPlayerIds[cid] = nil
    end
  end
  for cid in pairs(cache.openPaths) do
    if not liveByCid[cid] then
      cache.openPaths[cid] = nil
    end
  end

  -- Pass 1: top-level containers first.
  for _, item in ipairs(openList) do
    if not item.cont:hasParent() and not isExcludedContainer(item.cont) then
      snapshotContainer(item.cont)
    end
  end
  -- Pass 2+: nested containers level by level (up to depth limit).
  for _ = 1, MAX_SCAN_DEPTH + 1 do
    local progressed = false
    for _, item in ipairs(openList) do
      if item.cont:hasParent() and not isExcludedContainer(item.cont) and not cache.openPaths[item.cid] then
        local _, mappedKey = snapshotContainer(item.cont)
        if mappedKey then
          progressed = true
        end
      end
    end
    if not progressed then
      break
    end
  end
end

local function buildOpenKeySet(cache)
  local openKeySet = {}
  if not cache or not g_game or not g_game.getContainers then
    return openKeySet
  end
  for cid in pairs(g_game.getContainers()) do
    local k = cache.openPaths[cid]
    if k then
      openKeySet[k] = true
    end
  end
  return openKeySet
end

local function findOpenContainerByKey(targetKey)
  if not targetKey or not isOnline() then
    return nil
  end
  local cache = getCharCache()
  if not cache then
    return nil
  end
  for cid, mappedKey in pairs(cache.openPaths) do
    if mappedKey == targetKey then
      local cont = g_game.getContainer(cid)
      if cont then
        return cont
      end
      cache.openPaths[cid] = nil
    end
  end
  return nil
end

local function findItemInOpenContainer(cont, itemId, subType)
  if not cont or not cont.getItems then
    return nil, nil
  end
  for slotIdx, item in ipairs(cont:getItems()) do
    if item and item:getId() == itemId then
      if subType == nil or subType == -1 or item:getSubType() == subType then
        return item, slotIdx - 1
      end
    end
  end
  return nil, nil
end

local function findOpenItem(itemId, subType, skipTemp)
  if type(itemId) ~= "number" or itemId < 100 or not isOnline() then
    return nil, nil, nil
  end
  local list = getSortedOpenContainers()
  for _, entry in ipairs(list) do
    local cont = entry.cont
    if (not skipTemp or not G._closedBagsTempIds[entry.cid]) and not isExcludedContainer(cont) then
      local found, slot0 = findItemInOpenContainer(cont, itemId, subType)
      if found then
        return found, cont, slot0
      end
    end
  end
  return nil, nil, nil
end

local function countClosedCacheOnly(itemId, subType)
  if type(itemId) ~= "number" or itemId < 100 or not isEnabled() or not isOnline() then
    return 0
  end
  local cache = getCharCache()
  if not cache then
    return 0
  end
  local openKeySet = buildOpenKeySet(cache)
  local total = 0
  for key, entry in pairs(cache.containers) do
    if not openKeySet[key] and type(entry.items) == "table" then
      for _, it in ipairs(entry.items) do
        if it.id == itemId then
          if subType == nil or subType == -1 or it.subType == subType then
            total = total + (it.count or 1)
          end
        end
      end
    end
  end
  return total
end

local function getMarketName(itemId)
  local name = marketNames[itemId]
  if name == nil then
    local ok, res = pcall(function()
      return Item.create(itemId):getMarketData().name
    end)
    name = ok and type(res) == "string" and res:lower() or ""
    marketNames[itemId] = name
  end
  return name
end

local function countVisibleItems(itemId)
  local total = 0
  local player = g_game.getLocalPlayer()
  if player then
    for slot = InventorySlotFirst or 1, InventorySlotLast or InventorySlotAmmo or 10 do
      local eq = player:getInventoryItem(slot)
      if eq and eq:getId() == itemId then
        total = total + (eq:getCount() or 1)
      end
    end
  end
  for _, open in ipairs(getSortedOpenContainers()) do
    if not isExcludedContainer(open.cont) then
      for _, it in ipairs(open.cont:getItems() or {}) do
        if it and it:getId() == itemId then
          total = total + (it:getCount() or 1)
        end
      end
    end
  end
  return total
end

-- The server reports the carried total on every use ("Using one of 34 mana potions..."),
-- so closed bag counts stay right without opening any bag.
local function syncCountFromUseMessage(text)
  local amount, name = text:match("^using one of (%d+) (.+)%.%.%.$")
  if not amount then
    amount, name = 1, text:match("^using the last (.+)%.%.%.$")
  end
  if not name or not isEnabled() then
    return
  end
  local cache = getCharCache()
  if not cache then
    return
  end

  local openKeySet = buildOpenKeySet(cache)
  local itemId, stacks, cached = nil, {}, 0
  for key, entry in pairs(cache.containers) do
    if not openKeySet[key] and type(entry.items) == "table" then
      for _, it in ipairs(entry.items) do
        if it.stackable and not itemId then
          local marketName = getMarketName(it.id)
          if marketName ~= "" and (name == marketName or name == marketName .. "s") then
            itemId = it.id
          end
        end
        if itemId and it.id == itemId then
          table.insert(stacks, it)
          cached = cached + (it.count or 1)
        end
      end
    end
  end
  if not itemId then
    return
  end

  local visible = countVisibleItems(itemId)
  local expected = tonumber(amount) - visible
  if visible == 0 then
    expected = expected - 1 -- The message is sent before the item is consumed.
  end
  local diff = math.max(0, expected) - cached
  if diff == 0 then
    return
  end
  if diff > 0 then
    stacks[1].count = (stacks[1].count or 1) + diff
  else
    for _, it in ipairs(stacks) do
      local take = math.min(it.count or 1, -diff)
      it.count = (it.count or 1) - take
      diff = diff + take
      if diff == 0 then
        break
      end
    end
  end
  refreshActionBarCounts()
end

function G._getClosedBagsItemCount(itemId, subType)
  return countClosedCacheOnly(itemId, subType)
end

local function findCachedEntry(itemId, subType, preferClosed)
  if type(itemId) ~= "number" or itemId < 100 or not isOnline() then
    return nil, nil
  end
  local cache = getCharCache()
  if not cache then
    return nil, nil
  end
  local openKeySet = buildOpenKeySet(cache)
  local keys = {}
  for k in pairs(cache.containers) do
    table.insert(keys, k)
  end
  table.sort(keys)

  local fallbackEntry, fallbackSlot = nil, nil
  for _, key in ipairs(keys) do
    local entry = cache.containers[key]
    if entry and type(entry.path) == "table" and type(entry.items) == "table" then
      local isOpen = openKeySet[key] == true
      for _, it in ipairs(entry.items) do
        if it.id == itemId and (subType == nil or subType == -1 or it.subType == subType) then
          if not preferClosed or not isOpen then
            return entry, it.slot
          elseif not fallbackEntry then
            fallbackEntry = entry
            fallbackSlot = it.slot
          end
        end
      end
    end
  end
  return fallbackEntry, fallbackSlot
end

local function resolveStepTargetItem(path, stepIndex)
  local step = path[stepIndex]
  if not step then
    return nil
  end
  if step.type == "inv" then
    local player = g_game.getLocalPlayer()
    if not player then
      return nil
    end
    local invItem = player:getInventoryItem(step.slot)
    if invItem and invItem:getId() == step.id and invItem:isContainer() then
      return invItem
    end
    return nil
  end

  local prefixPath = {}
  for i = 1, stepIndex - 1 do
    prefixPath[i] = path[i]
  end
  local parentKey = buildPathKey(prefixPath)
  local parentCont = findOpenContainerByKey(parentKey)
  if not parentCont then
    return nil
  end
  local item = parentCont:getItem(step.slot)
  if item and item:getId() == step.id and item:isContainer() then
    return item
  end
  return nil
end

local pendingOpenResolver = nil

local function closeContainerIdsList(cidList, idx, onDone)
  if idx < 1 or not isOnline() then
    if onDone then
      onDone()
    end
    return
  end
  local cid = cidList[idx]
  if cid and G._closedBagsTempIds[cid] and not isPlayerProtectedContainer(cid) then
    local cont = g_game.getContainer(cid)
    markTempContainer(cid, false)
    if cont then
      destroySilentWindow(cont)
      local cache = getCharCache()
      if cache then
        cache.openPaths[cid] = nil
      end
      pcall(g_game.close, cont)
      safeSchedule(CLOSE_DELAY_MS, function()
        closeContainerIdsList(cidList, idx - 1, onDone)
      end)
      return
    end
  elseif cid then
    G._closedBagsTempIds[cid] = nil
  end
  closeContainerIdsList(cidList, idx - 1, onDone)
end

local function cleanupTempContainersNow()
  clearPendingOpen()
  pendingOpenResolver = nil
  local cids = {}
  for cid, isTemp in pairs(G._closedBagsTempIds) do
    if isTemp and not isPlayerProtectedContainer(cid) then
      table.insert(cids, cid)
    end
  end
  table.sort(cids)
  local cache = getCharCache()
  for i = #cids, 1, -1 do
    local cid = cids[i]
    markTempContainer(cid, false)
    if cache then
      cache.openPaths[cid] = nil
    end
    if isOnline() then
      local cont = g_game.getContainer(cid)
      if cont then
        destroySilentWindow(cont)
        pcall(g_game.close, cont)
      end
    end
  end
  G._closedBagsTempIds = {}
end

function G._closedBagsCleanup()
  sessionGen = sessionGen + 1
  busyWorker = false
  busyStartedAt = 0
  workerQueue = {}
  pendingMoves = {}
  backgroundActive = false
  scanRequest = nil
  dirtyEntries = {}
  cleanupTempContainersNow()
  G._closedBagsPlayerIds = {}
  local cache = getCharCache()
  if cache then
    cache.scanning = false
    cache.openPaths = {}
  end
  refreshActionBarCounts()
end

function G._closedBagsTriggerScan()
  safeSchedule(50, function()
    if isOnline() and isEnabled() then
      refreshAllOpenMappings()
      context.scanClosedContainers(true)
    end
  end)
end

local function openPathSilently(path, onDone)
  local openedByUs = {}
  if not isOnline() or isLayoutRestoring() or type(path) ~= "table" or #path == 0 then
    onDone(false, nil, openedByUs)
    return
  end

  refreshAllOpenMappings()

  local neededSteps = 0
  for i = 1, #path do
    local sub = {}
    for j = 1, i do
      sub[j] = path[j]
    end
    local subKey = buildPathKey(sub)
    if not findOpenContainerByKey(subKey) then
      neededSteps = neededSteps + 1
    end
  end

  if getOpenContainerCount() + neededSteps > MAX_OPEN_CONTAINERS then
    onDone(false, nil, openedByUs)
    return
  end

  local genAtStart = sessionGen

  local function step(idx)
    if genAtStart ~= sessionGen or not isOnline() then
      closeContainerIdsList(openedByUs, #openedByUs, function()
        onDone(false, nil, {})
      end)
      return
    end

    local sub = {}
    for j = 1, idx do
      sub[j] = path[j]
    end
    local subKey = buildPathKey(sub)
    local existing = findOpenContainerByKey(subKey)
    if existing then
      local cItem = existing:getContainerItem()
      if cItem and cItem:getId() == path[idx].id then
        snapshotContainer(existing, sub, subKey)
        if idx >= #path then
          onDone(true, existing, openedByUs)
        else
          step(idx + 1)
        end
        return
      end
    end

    if getOpenContainerCount() >= MAX_OPEN_CONTAINERS + 1 then
      closeContainerIdsList(openedByUs, #openedByUs, function()
        onDone(false, nil, {})
      end)
      return
    end

    local itemToOpen = resolveStepTargetItem(path, idx)
    if not itemToOpen then
      closeContainerIdsList(openedByUs, #openedByUs, function()
        onDone(false, nil, {})
      end)
      return
    end

    if isLayoutRestoring() then
      closeContainerIdsList(openedByUs, #openedByUs, function()
        onDone(false, nil, {})
      end)
      return
    end

    local expectedId = path[idx].id
    -- Safety guard: if ANY open container with this ID currently has an unmapped path
    -- (for instance when the player opened a sub-bag in the same window or closed its parent),
    -- refuse g_game.open() because actions.cpp toggles already-open containers closed!
    local liveCache = getCharCache()
    for openCid, openCont in pairs(g_game.getContainers()) do
      if openCont and (not liveCache or not liveCache.openPaths[openCid]) then
        local openItem = openCont:getContainerItem()
        if openItem and openItem:getId() == expectedId then
          closeContainerIdsList(openedByUs, #openedByUs, function()
            onDone(false, nil, {})
          end)
          return
        end
      end
    end

    local expectedCid = getNextFreeCid()
    local beforeCids = {}
    for cid in pairs(g_game.getContainers()) do
      beforeCids[cid] = true
    end

    local finishedStep = false
    local onOpenedCallback
    local pendingRec = {
      itemId = expectedId,
      expectedCid = expectedCid,
      targetKey = subKey,
      path = clonePath(sub),
      deadline = currentTime() + OPEN_TIMEOUT_MS,
      gen = genAtStart
    }
    G._closedBagsPendingOpen = pendingRec

    local function completeStep(ok, openedCont)
      if finishedStep then
        return
      end
      finishedStep = true
      clearPendingOpen(pendingRec)
      if onOpenedCallback and pendingOpenResolver == onOpenedCallback then
        pendingOpenResolver = nil
      end
      if not ok or not openedCont or genAtStart ~= sessionGen or not isOnline() then
        closeContainerIdsList(openedByUs, #openedByUs, function()
          onDone(false, nil, {})
        end)
        return
      end
      if idx >= #path then
        safeSchedule(ACTION_DELAY_MS, function()
          onDone(true, openedCont, openedByUs)
        end)
      else
        safeSchedule(STEP_DELAY_MS, function()
          step(idx + 1)
        end)
      end
    end

    onOpenedCallback = function(container, previousContainer)
      if finishedStep or previousContainer ~= nil then
        return false
      end
      if not container or isExcludedContainer(container) then
        return false
      end
      local cid = container:getId()
      if beforeCids[cid] then
        return false
      end
      if expectedCid ~= nil and cid ~= expectedCid then
        return false
      end
      local cItem = container:getContainerItem()
      if not cItem or cItem:getId() ~= expectedId then
        return false
      end
      markTempContainer(cid, true)
      destroySilentWindow(container)
      table.insert(openedByUs, cid)
      snapshotContainer(container, pendingRec.path, pendingRec.targetKey)
      completeStep(true, container)
      return true
    end

    pendingOpenResolver = onOpenedCallback

    -- CRITICAL: Pass nil as 2nd argument so server allocates a fresh free cid
    -- and NEVER overwrites an open container owned by the player.
    local openOk = pcall(g_game.open, itemToOpen)
    if not openOk then
      completeStep(false, nil)
      return
    end

    safeSchedule(OPEN_TIMEOUT_MS, function()
      if finishedStep then
        return
      end
      local fallbackCont = findOpenContainerByKey(subKey)
      if fallbackCont then
        local fCid = fallbackCont:getId()
        if not beforeCids[fCid] then
          markTempContainer(fCid, true)
          destroySilentWindow(fallbackCont)
          table.insert(openedByUs, fCid)
        end
        snapshotContainer(fallbackCont, sub, subKey)
        completeStep(true, fallbackCont)
        return
      end
      completeStep(false, nil)
    end)
  end

  step(1)
end

local function processWorkerQueue()
  if busyWorker then
    if currentTime() - busyStartedAt > WORKER_WATCHDOG_MS then
      if context.warn then
        context.warn("Closed bags: worker watchdog reset after timeout.")
      end
      cleanupTempContainersNow()
      busyWorker = false
      busyStartedAt = 0
    else
      return
    end
  end

  if #workerQueue == 0 or not isOnline() or not isEnabled() then
    return
  end

  local job = table.remove(workerQueue, 1)
  busyWorker = true
  busyStartedAt = currentTime()
  local genAtStart = sessionGen

  local function releaseWorker()
    if genAtStart == sessionGen then
      busyWorker = false
      busyStartedAt = 0
      safeSchedule(40, processWorkerQueue)
    end
  end

  local ok, err = pcall(job, releaseWorker)
  if not ok then
    if context.error then
      context.error("Closed bags: worker exception: " .. tostring(err))
    end
    cleanupTempContainersNow()
    releaseWorker()
  end
end

local function enqueueWorker(fn)
  if not isEnabled() or not isOnline() then
    return false
  end
  if busyWorker and currentTime() - busyStartedAt > WORKER_WATCHDOG_MS then
    cleanupTempContainersNow()
    busyWorker = false
    busyStartedAt = 0
  end
  if #workerQueue >= MAX_QUEUE_SIZE then
    return false
  end
  table.insert(workerQueue, fn)
  if not busyWorker then
    processWorkerQueue()
  end
  return true
end

local requestBackgroundScan

-- yieldToPlayer: stop as soon as the player walks, fights or uses an item, and resume later.
function context.scanClosedContainers(force, yieldToPlayer)
  if not isEnabled() or not isOnline() or isLayoutRestoring() then
    return false
  end
  local cache = getCharCache()
  if not cache then
    return false
  end
  if cache.scanning and not force then
    return false
  end
  local nowMs = currentTime()
  if not force and cache.lastFullScan > 0 and (nowMs - cache.lastFullScan) < SCAN_COOLDOWN_MS then
    return false
  end

  return enqueueWorker(function(releaseWorker)
    cache.scanning = true
    local genAtStart = sessionGen
    refreshAllOpenMappings()

    local queuedKeys = {}
    local dfsStack = {}

    local function pushNode(path, depth)
      if depth > MAX_SCAN_DEPTH or #dfsStack >= MAX_SCAN_JOBS then
        return
      end
      local key = buildPathKey(path)
      if key and not queuedKeys[key] then
        queuedKeys[key] = true
        table.insert(dfsStack, {
          path = path,
          key = key,
          depth = depth
        })
      end
    end

    -- Collect unopened children from currently open player containers (reverse order so DFS visits 0..N).
    local openList = getSortedOpenContainers()
    for _, item in ipairs(openList) do
      local mappedKey = cache.openPaths[item.cid]
      local entry = mappedKey and cache.containers[mappedKey]
      if entry and type(entry.items) == "table" and not isExcludedContainer(item.cont) then
        local baseDepth = math.max(0, #entry.path - 1)
        for i = #entry.items, 1, -1 do
          local it = entry.items[i]
          if it.isContainer then
            local childPath = clonePath(entry.path)
            table.insert(childPath, { type = "slot", slot = it.slot, id = it.id })
            local childKey = buildPathKey(childPath)
            if childKey and not findOpenContainerByKey(childKey) then
              pushNode(childPath, baseDepth + 1)
            end
          end
        end
      end
    end

    -- Collect unopened inventory backpack slots.
    local player = g_game.getLocalPlayer()
    if player then
      for i = #INV_CONTAINER_SLOTS, 1, -1 do
        local invSlot = INV_CONTAINER_SLOTS[i]
        local invItem = player:getInventoryItem(invSlot)
        if invItem and invItem:isContainer() then
          local invKey = "inv:" .. tostring(invSlot)
          if not findOpenContainerByKey(invKey) then
            pushNode({ { type = "inv", slot = invSlot, id = invItem:getId() } }, 0)
          else
            -- Prune if equipped container ID changed while closed? Already handled when open.
            local prev = cache.containers[invKey]
            if prev and prev.itemId ~= invItem:getId() then
              pruneSubtree(cache, invKey)
            end
          end
        else
          pruneSubtree(cache, "inv:" .. tostring(invSlot))
        end
      end
    end

    local activeTempStack = {} -- { { cid = number, key = string }, ... } ordered root -> leaf
    local scannedCount = 0

    local function closeUnneededPrefix(nextKey, onClosed)
      local neededPrefix = {}
      if type(nextKey) == "string" then
        local cur = nextKey
        while cur do
          neededPrefix[cur] = true
          cur = parentKeyOf(cur)
        end
      end

      local function popTop()
        if #activeTempStack == 0 or genAtStart ~= sessionGen or not isOnline() then
          onClosed()
          return
        end
        local top = activeTempStack[#activeTempStack]
        if neededPrefix[top.key] then
          onClosed()
          return
        end
        table.remove(activeTempStack)
        if G._closedBagsTempIds[top.cid] and not isPlayerProtectedContainer(top.cid) then
          local cont = g_game.getContainer(top.cid)
          markTempContainer(top.cid, false)
          if cont then
            destroySilentWindow(cont)
            cache.openPaths[top.cid] = nil
            pcall(g_game.close, cont)
            safeSchedule(CLOSE_DELAY_MS, popTop)
            return
          end
        end
        popTop()
      end

      popTop()
    end

    local function finishScan()
      closeUnneededPrefix(nil, function()
        cache.scanning = false
        cache.lastFullScan = currentTime()
        refreshActionBarCounts()
        releaseWorker()
      end)
    end

    local function stepScan()
      if genAtStart ~= sessionGen or not isOnline() or not isEnabled() then
        finishScan()
        return
      end
      if #dfsStack == 0 or scannedCount >= MAX_SCAN_JOBS then
        finishScan()
        return
      end
      busyStartedAt = currentTime() -- Long scans are progressing, not stuck: keep the watchdog away.
      if yieldToPlayer and isPlayerBusy() then
        finishScan()
        requestBackgroundScan(SCAN_COOLDOWN_MS, false)
        return
      end
      if currentTime() - lastUseAt < ACTION_GAP_MS then
        safeSchedule(100, stepScan)
        return
      end

      local node = table.remove(dfsStack)
      scannedCount = scannedCount + 1

      closeUnneededPrefix(node.key, function()
        if genAtStart ~= sessionGen or not isOnline() or not isEnabled() then
          finishScan()
          return
        end

        openPathSilently(node.path, function(ok, cont, newlyOpened)
          if type(newlyOpened) == "table" then
            for _, cid in ipairs(newlyOpened) do
              local cKey = cache.openPaths[cid]
              if cKey then
                table.insert(activeTempStack, { cid = cid, key = cKey })
              end
            end
          end

          if ok and cont then
            local entry = snapshotContainer(cont, node.path, node.key)
            if entry and type(entry.items) == "table" and node.depth < MAX_SCAN_DEPTH then
              for i = #entry.items, 1, -1 do
                local it = entry.items[i]
                if it.isContainer then
                  local childPath = clonePath(node.path)
                  table.insert(childPath, { type = "slot", slot = it.slot, id = it.id })
                  local childKey = buildPathKey(childPath)
                  if childKey and not findOpenContainerByKey(childKey) then
                    pushNode(childPath, node.depth + 1)
                  end
                end
              end
            end
          end

          safeSchedule(STEP_DELAY_MS, stepScan)
        end)
      end)
    end

    stepScan()
  end)
end

local function refreshClosedEntry(entry)
  lastConsumedRefresh[entry.key] = currentTime()

  enqueueWorker(function(releaseWorker)
    openPathSilently(entry.path, function(ok, cont, openedByUs)
      if ok and cont then
        snapshotContainer(cont, entry.path, entry.key)
        refreshActionBarCounts()
      end
      closeContainerIdsList(openedByUs, #openedByUs, releaseWorker)
    end)
  end)
end

local function runScanRequest(nowMs, calm, useQuiet)
  if not scanRequest or nowMs < scanRequest.notBefore then
    return false
  end
  local overdue = scanRequest.essential or nowMs - scanRequest.notBefore >= MAX_BUSY_DEFER_MS
  if not calm and not (overdue and useQuiet) then
    return false
  end
  scanRequest = nil
  dirtyEntries = {}
  context.scanClosedContainers(true, not overdue)
  return true
end

local function runDirtyRefresh(nowMs, calm, useQuiet)
  local cache = getCharCache()
  if not cache or getOpenContainerCount() >= MAX_OPEN_CONTAINERS - 1 then
    return
  end
  for key, since in pairs(dirtyEntries) do
    local entry = cache.containers[key]
    if not entry or findOpenContainerByKey(key) then
      dirtyEntries[key] = nil
    elseif nowMs - (lastConsumedRefresh[key] or 0) >= CONSUMED_REFRESH_COOLDOWN_MS
        and (calm or (useQuiet and nowMs - since >= MAX_BUSY_DEFER_MS)) then
      dirtyEntries[key] = nil
      refreshClosedEntry(entry)
      return
    end
  end
end

local function backgroundTick()
  if not isOnline() or not isEnabled() then
    scanRequest = nil
    dirtyEntries = {}
  end
  if not scanRequest and next(dirtyEntries) == nil then
    backgroundActive = false
    return
  end
  local nowMs = currentTime()
  local workerBusy = busyWorker and nowMs - busyStartedAt <= WORKER_WATCHDOG_MS
  if not workerBusy and not isLayoutRestoring() then
    local calm = not isPlayerBusy()
    local useQuiet = nowMs - lastUseAt >= USE_QUIET_MS
    if not runScanRequest(nowMs, calm, useQuiet) then
      runDirtyRefresh(nowMs, calm, useQuiet)
    end
  end
  safeSchedule(BACKGROUND_TICK_MS, backgroundTick)
end

local function ensureBackgroundLoop(delayMs)
  if backgroundActive then
    return
  end
  backgroundActive = true
  safeSchedule(math.min(delayMs, BACKGROUND_TICK_MS), backgroundTick)
end

-- essential: the bag content is still unknown, so do not wait for the fight/walk to end.
requestBackgroundScan = function(delayMs, essential)
  local notBefore = currentTime() + delayMs
  local cache = getCharCache()
  if cache and cache.lastFullScan > 0 then
    notBefore = math.max(notBefore, cache.lastFullScan + SCAN_COOLDOWN_MS)
  end
  if scanRequest then
    scanRequest.essential = scanRequest.essential or essential
    scanRequest.notBefore = math.min(scanRequest.notBefore, notBefore)
  else
    scanRequest = { notBefore = notBefore, essential = essential }
  end
  ensureBackgroundLoop(delayMs)
end

local function markConsumed(itemId)
  if not isEnabled() or not isOnline() or findOpenItem(itemId, nil, true) ~= nil then
    return
  end
  local entry = findCachedEntry(itemId, nil, true)
  if entry and entry.key and entry.path then
    dirtyEntries[entry.key] = dirtyEntries[entry.key] or currentTime()
    ensureBackgroundLoop(BACKGROUND_TICK_MS)
  end
end

local function validateUseTarget(target)
  if not target then
    return false
  end
  if type(target) == "table" then
    return target.x ~= nil and target.y ~= nil and target.z ~= nil
  end
  if target.isRemoved and target:isRemoved() then
    return false
  end
  if target.isCreature and target:isCreature() and target.isDead and target:isDead() then
    return false
  end
  return true
end

function context.autoStackClosedBags()
  if not isEnabled() or not isOnline() or busyWorker or isLayoutRestoring() then
    return false
  end
  local cache = getCharCache()
  if not cache then
    return false
  end
  local nowMs = currentTime()
  if nowMs - lastStackRun < STACK_COOLDOWN_MS then
    return false
  end
  lastStackRun = nowMs

  refreshAllOpenMappings()

  local openList = getSortedOpenContainers()
  for _, openItem in ipairs(openList) do
    local srcCid = openItem.cid
    local srcCont = openItem.cont
    local srcKey = cache.openPaths[srcCid]
    if srcKey and not G._closedBagsTempIds[srcCid] and not isExcludedContainer(srcCont) and not isQuiverContainer(srcCont) then
      local srcItems = srcCont:getItems() or {}
      for srcSlotIdx, srcIt in ipairs(srcItems) do
        if srcIt and srcIt:isStackable() then
          local iid = srcIt:getId()
          local srcCnt = srcIt:getCount() or 1
          if srcCnt > 0 and srcCnt < 100 then
            -- Stack strictly among verified open player containers (never open/close bags in background).
            for _, otherOpen in ipairs(openList) do
              local dstCid = otherOpen.cid
              local dstCont = otherOpen.cont
              local dstKey = cache.openPaths[dstCid]
              if dstKey and not G._closedBagsTempIds[dstCid] and not isExcludedContainer(dstCont) and not isQuiverContainer(dstCont) then
                local dstItems = dstCont:getItems() or {}
                for dstSlotIdx, dstIt in ipairs(dstItems) do
                  if dstIt and dstIt:getId() == iid and dstIt:isStackable() and not (dstCid == srcCid and dstSlotIdx <= srcSlotIdx) then
                    local dstCnt = dstIt:getCount() or 1
                    if dstCnt > 0 and dstCnt < 100 then
                      local space = 100 - dstCnt
                      local moveAmt = math.min(srcCnt, space)
                      if moveAmt > 0 then
                        local pairKey = srcKey .. ":" .. tostring(srcSlotIdx - 1) .. "|" .. dstKey .. ":" .. tostring(dstSlotIdx - 1)
                        if (failedStackUntil[pairKey] or 0) <= nowMs then
                          failedStackUntil[pairKey] = nowMs + STACK_COOLDOWN_MS
                          local moved = pcall(g_game.move, srcIt, dstCont:getSlotPosition(dstSlotIdx - 1), moveAmt)
                          return moved
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end
  return false
end

local hooksInstalled = false

local stackLoopStarted = false
local function runStackLoopTick()
  safeSchedule(STACK_COOLDOWN_MS, function()
    if isOnline() and isEnabled() then
      pcall(context.autoStackClosedBags)
    end
    runStackLoopTick()
  end)
end

local function scheduleStackLoop()
  if stackLoopStarted then
    return
  end
  stackLoopStarted = true
  runStackLoopTick()
end

local function installEventHooks()
  if type(context.onContainerOpen) == "function" then
    context.onContainerOpen(function(container, previousContainer)
      if not container then
        return
      end
      local cid = container:getId()
      if previousContainer == nil and pendingOpenResolver then
        local claimed = false
        local ok, res = pcall(pendingOpenResolver, container, previousContainer)
        if ok and res == true then
          claimed = true
        end
        if claimed then
          refreshActionBarCounts()
          return
        end
      end

      -- Clear any stale open mapping for this cid before resolving cleanly.
      local cache = getCharCache()
      if cache and not G._closedBagsTempIds[cid] then
        cache.openPaths[cid] = nil
      end
      if not G._closedBagsTempIds[cid] then
        markPlayerContainer(cid)
      end
      if not G._closedBagsTempIds[cid] and not isExcludedContainer(container) then
        local entry = snapshotContainer(container)
        refreshActionBarCounts()
        if entry and type(entry.items) == "table" and isEnabled() then
          local charCache = getCharCache()
          if charCache then
            for _, it in ipairs(entry.items) do
              if it.isContainer then
                local childKey = entry.key .. "/" .. tostring(it.slot)
                if not charCache.containers[childKey] then
                  requestBackgroundScan(450, false)
                  break
                end
              end
            end
          end
        end
      end
    end)
  end

  if type(context.onContainerClose) == "function" then
    context.onContainerClose(function(container)
      if not container then
        return
      end
      local cid = container:getId()
      G._closedBagsPlayerIds[cid] = nil
      markTempContainer(cid, false)
      local cache = getCharCache()
      if cache then
        cache.openPaths[cid] = nil
      end
      refreshActionBarCounts()
    end)
  end

  local dirtyOpenContainerIds = {}
  local openMutateFlushScheduled = false

  local function flushOpenContainerMutations()
    openMutateFlushScheduled = false
    if not isOnline() then
      dirtyOpenContainerIds = {}
      return
    end
    local live = g_game and g_game.getContainers and g_game.getContainers() or {}
    local hadDirty = false
    for cid in pairs(dirtyOpenContainerIds) do
      dirtyOpenContainerIds[cid] = nil
      local container = live[cid]
      if container and not isExcludedContainer(container) and not G._closedBagsTempIds[cid] then
        snapshotContainer(container)
        hadDirty = true
      end
    end
    if hadDirty then
      refreshActionBarCounts()
    end
  end

  local function onOpenContainerMutated(container)
    if not container or isExcludedContainer(container) then
      return
    end
    local cid = container:getId()
    if G._closedBagsTempIds[cid] then
      return
    end
    dirtyOpenContainerIds[cid] = true
    if not openMutateFlushScheduled then
      openMutateFlushScheduled = true
      safeSchedule(80, flushOpenContainerMutations)
    end
  end

  if type(context.onAddItem) == "function" then
    context.onAddItem(function(container)
      onOpenContainerMutated(container)
    end)
  end

  if type(context.onRemoveItem) == "function" then
    context.onRemoveItem(function(container)
      onOpenContainerMutated(container)
    end)
  end

  if type(context.onContainerUpdateItem) == "function" then
    context.onContainerUpdateItem(function(container)
      onOpenContainerMutated(container)
    end)
  end

  if type(context.onPlayerInventoryChange) == "function" then
    context.onPlayerInventoryChange(function(slot, item)
      if not isValidInventoryContainerSlot(slot) then
        return
      end
      local cache = getCharCache()
      if not cache then
        return
      end
      local key = "inv:" .. tostring(slot)
      local prev = cache.containers[key]
      local unknownBag = not prev or (item and prev.itemId ~= item:getId())
      if not item or not item:isContainer() then
        pruneSubtree(cache, key)
        refreshActionBarCounts()
        return
      end
      if prev and prev.itemId ~= item:getId() then
        pruneSubtree(cache, key)
        refreshActionBarCounts()
      end
      if isEnabled() and not findOpenContainerByKey(key) then
        requestBackgroundScan(unknownBag and 250 or KNOWN_BAG_RESCAN_MS, unknownBag)
      end
    end)
  end

  if type(context.onPlayerPositionChange) == "function" then
    context.onPlayerPositionChange(function()
      lastWalkAt = currentTime()
    end)
  end

  if type(context.onTextMessage) == "function" then
    context.onTextMessage(function(_, text)
      local lowerText = type(text) == "string" and text:lower() or ""
      if lowerText:sub(1, 6) == "using " then
        lastUseAt = currentTime()
        syncCountFromUseMessage(lowerText)
      end
    end)
  end
end

function context._installClosedBagsHooks()
  if hooksInstalled then
    return
  end
  hooksInstalled = true

  local origFindItem = context.findItem
  local origHasItem = context.hasItem
  local origUse = context.use
  local origUseWith = context.useWith or context.usewith
  local origItemAmount = context.itemAmount
  local origMoveToSlot = context.moveToSlot

  context.findItem = function(itemId, subType)
    if type(itemId) ~= "number" or itemId < 100 or not isOnline() then
      return nil
    end
    local found = findOpenItem(itemId, subType, true)
    if found then
      return found
    end
    if origFindItem then
      local ok, res = pcall(origFindItem, itemId, subType)
      if ok and res then
        return res
      end
    end
    return nil
  end

  context.hasItem = function(itemId, subType)
    if type(itemId) ~= "number" or itemId < 100 or not isOnline() then
      return false
    end
    if context.findItem(itemId, subType) ~= nil then
      return true
    end
    if isEnabled() and countClosedCacheOnly(itemId, subType) > 0 then
      return true
    end
    if origHasItem then
      local ok, res = pcall(origHasItem, itemId, subType)
      if ok then
        return res == true
      end
    end
    return false
  end

  context.itemAmount = function(itemId, subType)
    if type(itemId) ~= "number" or itemId < 100 or not isOnline() then
      return 0
    end
    local total = 0
    local player = g_game.getLocalPlayer()
    if player then
      local firstSlot = InventorySlotFirst or 1
      local lastSlot = InventorySlotLast or InventorySlotAmmo or 10
      for slot = firstSlot, lastSlot do
        local eq = player:getInventoryItem(slot)
        if eq and eq:getId() == itemId and (subType == nil or subType == -1 or eq:getSubType() == subType) then
          total = total + (eq:getCount() or 1)
        end
      end
    end
    for _, entry in ipairs(getSortedOpenContainers()) do
      if not isExcludedContainer(entry.cont) then
        local items = entry.cont:getItems() or {}
        for _, it in ipairs(items) do
          if it and it:getId() == itemId and (subType == nil or subType == -1 or it:getSubType() == subType) then
            total = total + (it:getCount() or 1)
          end
        end
      end
    end
    if total == 0 and origItemAmount and not isEnabled() then
      local ok, res = pcall(origItemAmount, itemId, subType)
      if ok and type(res) == "number" then
        total = res
      end
    end
    if isEnabled() then
      total = total + countClosedCacheOnly(itemId, subType)
    end
    return total
  end

  context.use = function(thing, subtype)
    if not thing or not isOnline() then
      return false
    end
    lastUseAt = currentTime()
    if type(thing) ~= "number" then
      if origUse then
        local ok, res = pcall(origUse, thing, subtype)
        if ok then return res end
        return false
      end
      return pcall(g_game.use, thing)
    end
    if thing < 100 then
      return false
    end

    local openItem = findOpenItem(thing, subtype, true)
    if openItem then
      if origUse then
        local ok, res = pcall(origUse, thing, subtype)
        if ok then return res end
        return false
      end
      return pcall(g_game.useInventoryItem, thing, subtype)
    end

    -- OTX 3.7 / protocol >= 780 natively searches all closed sub-bags in C++ in 0ms.
    local ver = g_game.getClientVersion and g_game.getClientVersion() or 1098
    if ver >= 780 then
      local ok = pcall(g_game.useInventoryItem, thing, subtype)
      if ok then
        markConsumed(thing)
      end
      return ok
    end

    if not isEnabled() then
      if origUse then
        local ok, res = pcall(origUse, thing, subtype)
        if ok then return res end
      end
      return false
    end

    local entry = findCachedEntry(thing, subtype, true)
    if not entry then
      return false
    end
    return enqueueWorker(function(releaseWorker)
      openPathSilently(entry.path, function(ok, cont, openedByUs)
        if ok and cont and isOnline() then
          local found = findItemInOpenContainer(cont, thing, subtype)
          if found then
            pcall(g_game.use, found)
            snapshotContainer(cont, entry.path, entry.key)
          end
        end
        closeContainerIdsList(openedByUs, #openedByUs, function()
          refreshActionBarCounts()
          releaseWorker()
        end)
      end)
    end)
  end

  context.useWith = function(thing, target, subtype)
    if not thing or not isOnline() or not validateUseTarget(target) then
      return false
    end
    lastUseAt = currentTime()
    if type(thing) ~= "number" then
      if origUseWith then
        local ok, res = pcall(origUseWith, thing, target, subtype)
        if ok then return res end
        return false
      end
      return pcall(g_game.useWith, thing, target, subtype)
    end
    if thing < 100 then
      return false
    end

    local openItem = findOpenItem(thing, subtype, true)
    if openItem then
      if origUseWith then
        local ok, res = pcall(origUseWith, thing, target, subtype)
        if ok then return res end
        return false
      end
      return pcall(g_game.useInventoryItemWith, thing, target, subtype)
    end

    -- OTX 3.7 / protocol >= 780 natively searches all closed sub-bags in C++ in 0ms.
    local ver = g_game.getClientVersion and g_game.getClientVersion() or 1098
    if ver >= 780 then
      local ok = pcall(g_game.useInventoryItemWith, thing, target, subtype)
      if ok then
        markConsumed(thing)
      end
      return ok
    end

    if not isEnabled() then
      if origUseWith then
        local ok, res = pcall(origUseWith, thing, target, subtype)
        if ok then return res end
      end
      return false
    end

    local entry = findCachedEntry(thing, subtype, true)
    if not entry then
      return false
    end
    return enqueueWorker(function(releaseWorker)
      openPathSilently(entry.path, function(ok, cont, openedByUs)
        if ok and cont and isOnline() and validateUseTarget(target) then
          local found = findItemInOpenContainer(cont, thing, subtype)
          if found then
            pcall(g_game.useWith, found, target, subtype)
            snapshotContainer(cont, entry.path, entry.key)
          end
        end
        closeContainerIdsList(openedByUs, #openedByUs, function()
          refreshActionBarCounts()
          releaseWorker()
        end)
      end)
    end)
  end
  context.usewith = context.useWith

  context.moveToSlot = function(itemOrId, slot, count)
    if not itemOrId or not slot or not isOnline() then
      return false
    end
    if type(itemOrId) ~= "number" then
      if origMoveToSlot then
        local ok, res = pcall(origMoveToSlot, itemOrId, slot, count)
        return ok and res
      end
      local mvCount = count or (itemOrId.getCount and itemOrId:getCount() or 1)
      return pcall(g_game.move, itemOrId, { x = 65535, y = slot, z = 0 }, mvCount)
    end

    local itemId = itemOrId
    if itemId < 100 then
      return false
    end

    local player = g_game.getLocalPlayer()
    local existingSlotItem = player and player:getInventoryItem(slot)
    if existingSlotItem and existingSlotItem:getId() == itemId and not existingSlotItem:isStackable() then
      return false
    end

    local openItem = findOpenItem(itemId, nil, true)
    if openItem then
      local mvCount = count or (openItem:getCount() or 1)
      return pcall(g_game.move, openItem, { x = 65535, y = slot, z = 0 }, mvCount)
    end

    -- Equip natively via protocol 0x77 (no need to open/close backpacks)
    local isContainerSlot = (slot == (InventorySlotBack or 3)) or (slot == (InventorySlotPurse or 11))
    local ver = g_game.getClientVersion and g_game.getClientVersion() or 1098
    if not isContainerSlot and ver >= 910 and g_game.equipItemId then
      lastUseAt = currentTime()
      return pcall(g_game.equipItemId, itemId)
    end

    if not isEnabled() then
      if origMoveToSlot then
        local ok, res = pcall(origMoveToSlot, itemId, slot, count)
        return ok and res
      end
      return false
    end

    local moveKey = tostring(itemId) .. ":" .. tostring(slot)
    local nowMs = currentTime()
    if (pendingMoves[moveKey] or 0) > nowMs then
      return false
    end

    local entry = findCachedEntry(itemId, nil, true)
    if not entry then
      return false
    end

    pendingMoves[moveKey] = nowMs + 1500
    return enqueueWorker(function(releaseWorker)
      openPathSilently(entry.path, function(ok, cont, openedByUs)
        if ok and cont and isOnline() then
          local livePlayer = g_game.getLocalPlayer()
          local curSlotItem = livePlayer and livePlayer:getInventoryItem(slot)
          local targetItem = findItemInOpenContainer(cont, itemId)
          if targetItem then
            local alreadyEquipped = curSlotItem and curSlotItem:getId() == itemId and not targetItem:isStackable()
            if not alreadyEquipped then
              local mvCount = count or (targetItem:getCount() or 1)
              pcall(g_game.move, targetItem, { x = 65535, y = slot, z = 0 }, mvCount)
              snapshotContainer(cont, entry.path, entry.key)
            end
          end
        end
        pendingMoves[moveKey] = nil
        closeContainerIdsList(openedByUs, #openedByUs, function()
          refreshActionBarCounts()
          releaseWorker()
        end)
      end)
    end)
  end

  installEventHooks()

  local initKey = getCharName()
  if initKey == "" then
    initKey = "_default"
  end
  if G._closedBagsEnabled[initKey] == nil then
    G._closedBagsEnabled[initKey] = isEnabled()
  end

  local function scheduleInitialScan()
    if not isOnline() or not isEnabled() then
      return
    end
    if isLayoutRestoring() then
      safeSchedule(450, scheduleInitialScan)
      return
    end
    refreshAllOpenMappings()
    local cache = getCharCache()
    if not cache or scanRequest or cache.scanning then
      return
    end
    local neverScanned = cache.lastFullScan == 0
    if neverScanned or currentTime() - cache.lastFullScan >= SCAN_COOLDOWN_MS then
      requestBackgroundScan(10, neverScanned)
    end
  end

  if modules and modules.game_layout_saver and modules.game_layout_saver.onRestoreFinished then
    pcall(modules.game_layout_saver.onRestoreFinished, function()
      safeSchedule(250, scheduleInitialScan)
    end)
  end
  safeSchedule(900, scheduleInitialScan)

  scheduleStackLoop()
end
