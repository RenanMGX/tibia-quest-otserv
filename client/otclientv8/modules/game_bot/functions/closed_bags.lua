-- Autonomia nativa do Bot para Bags Fechadas (indexacao silenciosa, contagem, uso e stacking)
-- 100% Lua dentro do contexto do game_bot (sem alteracoes em C++)

local context = G.botContext
if not context then
  return
end

local SCAN_STEP_DELAY = 220
local ACTION_STEP_DELAY = 180
local MAX_SCAN_DEPTH = 4
local USE_COOLDOWN_MS = 700
local STACK_INTERVAL_MS = 4500

local INVENTORY_CONTAINER_SLOTS = {
  InventorySlotBack,
  InventorySlotPurse,
  InventorySlotLeft,
  InventorySlotRight,
  InventorySlotAmmo,
}

G._closedBagsStore = G._closedBagsStore or {}
G._closedBagsEnabled = G._closedBagsEnabled or {}

local busyWorker = false
local tempOpenedIds = {}   -- [containerId] = true (apenas containers abertos pelo bot)
local pendingSilentOpen = nil -- { itemId, rootSlot, path, onOpened }
local lastItemActionTime = {}

local function notifyActionbarCountSync()
  pcall(function()
    if modules.game_actionbar and modules.game_actionbar.refreshItemCounts then
      modules.game_actionbar.refreshItemCounts()
    end
  end)
end

local function getCharCache()
  local name = g_game.getCharacterName()
  if not name or #name == 0 then
    name = '_default'
  end
  if not G._closedBagsStore[name] then
    G._closedBagsStore[name] = {
      containers = {}, -- [pathKey] = { rootSlot, path, itemId, items = {}, updatedAt }
      openPaths = {},  -- [containerId] = pathKey
      scannedOnce = false,
    }
  end
  return G._closedBagsStore[name]
end

local function isEnabled()
  if modules.game_bot and modules.game_bot.isClosedBagsEnabled then
    return modules.game_bot.isClosedBagsEnabled()
  end
  return true
end

local function clonePath(path)
  local out = {}
  if type(path) == 'table' then
    for i = 1, #path do
      out[i] = { slot = path[i].slot, itemId = path[i].itemId }
    end
  end
  return out
end

local function pathToKey(rootSlot, path)
  local parts = { tostring(rootSlot or 0) }
  if type(path) == 'table' then
    for i = 1, #path do
      parts[#parts + 1] = tostring(path[i].slot) .. ':' .. tostring(path[i].itemId)
    end
  end
  return table.concat(parts, '/')
end

local function resolveContainerPath(cont)
  local cid = cont:getId()
  if modules.game_layout_saver and modules.game_layout_saver.getContainerPath then
    local info = modules.game_layout_saver.getContainerPath(cid)
    if info then
      return info.rootSlot, clonePath(info.path), info.itemId
    end
  end

  local cache = getCharCache()
  local cItem = cont:getContainerItem()
  local itemId = cItem and cItem:getId() or 0
  local player = g_game.getLocalPlayer()
  if not player or itemId == 0 then
    return nil
  end

  if not cont:hasParent() then
    for i = 1, #INVENTORY_CONTAINER_SLOTS do
      local slot = INVENTORY_CONTAINER_SLOTS[i]
      local invItem = player:getInventoryItem(slot)
      if invItem and invItem:isContainer() and invItem:getId() == itemId then
        return slot, {}, itemId
      end
    end
  end

  for parentId, parentKey in pairs(cache.openPaths) do
    if parentId ~= cid then
      local parentCont = g_game.getContainer(parentId)
      local parentEntry = cache.containers[parentKey]
      if parentCont and parentEntry then
        local items = parentCont:getItems()
        for idx, it in ipairs(items) do
          if it and it:isContainer() and it:getId() == itemId then
            local p = clonePath(parentEntry.path)
            p[#p + 1] = { slot = idx - 1, itemId = itemId }
            return parentEntry.rootSlot, p, itemId
          end
        end
      end
    end
  end

  for i = 1, #INVENTORY_CONTAINER_SLOTS do
    local slot = INVENTORY_CONTAINER_SLOTS[i]
    local invItem = player:getInventoryItem(slot)
    if invItem and invItem:isContainer() and invItem:getId() == itemId then
      return slot, {}, itemId
    end
  end
  return nil
end

local function indexOpenContainer(cont, forcedRootSlot, forcedPath)
  if not cont then return nil end
  local cid = cont:getId()
  local rootSlot, path, cItemId
  if forcedRootSlot ~= nil then
    rootSlot = forcedRootSlot
    path = clonePath(forcedPath or {})
    local ci = cont:getContainerItem()
    cItemId = ci and ci:getId() or 0
  else
    rootSlot, path, cItemId = resolveContainerPath(cont)
  end
  if not rootSlot then
    return nil
  end

  local key = pathToKey(rootSlot, path)
  local itemsData = {}
  local items = cont:getItems()
  for idx, it in ipairs(items) do
    if it then
      itemsData[#itemsData + 1] = {
        slot = idx - 1,
        id = it:getId(),
        count = it:getCount(),
        subType = it:getSubType(),
        isContainer = it:isContainer(),
        isStackable = it:isStackable(),
      }
    end
  end

  local cache = getCharCache()
  if not tempOpenedIds[cid] then
    cache.openPaths[cid] = key
  end
  cache.containers[key] = {
    rootSlot = rootSlot,
    path = path,
    itemId = cItemId,
    items = itemsData,
    updatedAt = g_clock.millis(),
  }
  G._closedBagsEnabled[g_game.getCharacterName() or '_default'] = isEnabled()
  notifyActionbarCountSync()
  return key
end

local function getOpenPathKeySet()
  local cache = getCharCache()
  local openSet = {}
  for cid, cont in pairs(g_game.getContainers()) do
    local key = cache.openPaths[cid]
    if not key then
      key = indexOpenContainer(cont)
    end
    if key then
      openSet[key] = cid
    end
  end
  return openSet
end

-- =========================================================================
-- FILA DE OPERACOES SILENCIOSAS (SCANNER, USO E STACKING)
-- =========================================================================

local function closeTempContainers(list, idx, onDone)
  if not list or idx > #list then
    if onDone then pcall(onDone) end
    return
  end
  local cid = list[idx]
  local cont = g_game.getContainer(cid)
  local isUserVisible = modules.game_layout_saver and modules.game_layout_saver.getUserVisibleContainers and modules.game_layout_saver.getUserVisibleContainers()[cid]
  if cont and tempOpenedIds[cid] and not isUserVisible then
    tempOpenedIds[cid] = nil
    if modules.game_layout_saver and modules.game_layout_saver.markContainerSilent then
      modules.game_layout_saver.markContainerSilent(cid, false)
    end
    g_game.close(cont)
    context.schedule(140, function()
      closeTempContainers(list, idx + 1, onDone)
    end)
  else
    tempOpenedIds[cid] = nil
    closeTempContainers(list, idx + 1, onDone)
  end
end

local function findOpenContainerForPath(rootSlot, path)
  local openSet = getOpenPathKeySet()
  local key = pathToKey(rootSlot, path)
  local cid = openSet[key]
  if cid then
    return g_game.getContainer(cid)
  end
  return nil
end

-- Abre sequencialmente o caminho de bags ate um destino e chama onReady(container, openedByUs)
local function openPathSilently(rootSlot, path, onReady)
  local openedByUs = {}
  local totalSteps = #path

  local function stepOpen(stepIdx)
    if not g_game.isOnline() then
      closeTempContainers(openedByUs, 1, function()
        if onReady then onReady(nil, {}) end
      end)
      return
    end

    local subPath = {}
    for i = 1, stepIdx do
      subPath[i] = path[i]
    end

    local already = findOpenContainerForPath(rootSlot, subPath)
    if already then
      if stepIdx >= totalSteps then
        if onReady then onReady(already, openedByUs) end
      else
        stepOpen(stepIdx + 1)
      end
      return
    end

    local itemToOpen = nil
    if stepIdx == 0 then
      local player = g_game.getLocalPlayer()
      local inv = player and player:getInventoryItem(rootSlot) or nil
      if inv and inv:isContainer() then
        itemToOpen = inv
      end
    else
      local parentPath = {}
      for i = 1, stepIdx - 1 do
        parentPath[i] = path[i]
      end
      local parentCont = findOpenContainerForPath(rootSlot, parentPath)
      local step = path[stepIdx]
      if parentCont and step then
        local cand = parentCont:getItem(step.slot)
        if cand and cand:isContainer() and cand:getId() == step.itemId then
          itemToOpen = cand
        else
          for _, it in ipairs(parentCont:getItems()) do
            if it and it:isContainer() and it:getId() == step.itemId then
              itemToOpen = it
              break
            end
          end
        end
      end
    end

    if not itemToOpen then
      closeTempContainers(openedByUs, 1, function()
        if onReady then onReady(nil, {}) end
      end)
      return
    end

    local openItemId = itemToOpen:getId()
    if modules.game_layout_saver and modules.game_layout_saver.registerSilentOpen then
      modules.game_layout_saver.registerSilentOpen(openItemId, 3000)
    end

    local handled = false
    pendingSilentOpen = {
      itemId = openItemId,
      rootSlot = rootSlot,
      path = subPath,
      onOpened = function(cont)
        if handled then return end
        handled = true
        pendingSilentOpen = nil
        local cid = cont:getId()
        tempOpenedIds[cid] = true
        openedByUs[#openedByUs + 1] = cid
        if modules.game_layout_saver and modules.game_layout_saver.markContainerSilent then
          modules.game_layout_saver.markContainerSilent(cid, true)
        end
        if cont.window then
          pcall(function() cont.window:hide() end)
        end
        indexOpenContainer(cont, rootSlot, subPath)
        if stepIdx >= totalSteps then
          context.schedule(60, function()
            if onReady then onReady(cont, openedByUs) end
          end)
        else
          context.schedule(ACTION_STEP_DELAY, function()
            stepOpen(stepIdx + 1)
          end)
        end
      end,
    }

    g_game.open(itemToOpen)

    -- Timeout de seguranca caso o servidor nao responda
    context.schedule(1400, function()
      if not handled and pendingSilentOpen and pendingSilentOpen.itemId == openItemId then
        handled = true
        pendingSilentOpen = nil
        closeTempContainers(openedByUs, 1, function()
          if onReady then onReady(nil, {}) end
        end)
      end
    end)
  end

  stepOpen(0)
end

-- Varredura silenciosa de sub-bags fechadas
function context.scanClosedContainers(force)
  if not isEnabled() or busyWorker or not g_game.isOnline() then
    return false
  end
  if modules.game_layout_saver and modules.game_layout_saver.isRestoring and modules.game_layout_saver.isRestoring() then
    return false
  end

  local cache = getCharCache()
  if cache.scannedOnce and not force then
    return false
  end

  -- Indexa primeiro tudo que ja esta aberto
  local openSet = getOpenPathKeySet()
  local queue = {}
  local queuedKeys = {}

  local function enqueueSubBagsFrom(rootSlot, basePath, itemsList)
    if #basePath >= MAX_SCAN_DEPTH then return end
    for i = 1, #itemsList do
      local it = itemsList[i]
      if it.isContainer then
        local np = clonePath(basePath)
        np[#np + 1] = { slot = it.slot, itemId = it.id }
        local nk = pathToKey(rootSlot, np)
        if not openSet[nk] and not queuedKeys[nk] and (force or not cache.containers[nk]) then
          queuedKeys[nk] = true
          queue[#queue + 1] = { rootSlot = rootSlot, path = np, key = nk }
        end
      end
    end
  end

  -- Se a backpack principal estiver fechada, enfileira a raiz
  local player = g_game.getLocalPlayer()
  if player then
    local back = player:getInventoryItem(InventorySlotBack)
    if back and back:isContainer() then
      local rootKey = pathToKey(InventorySlotBack, {})
      if not openSet[rootKey] and not queuedKeys[rootKey] then
        queuedKeys[rootKey] = true
        queue[#queue + 1] = { rootSlot = InventorySlotBack, path = {}, key = rootKey }
      end
    end
  end

  for key, entry in pairs(cache.containers) do
    enqueueSubBagsFrom(entry.rootSlot, entry.path, entry.items)
  end

  if #queue == 0 then
    cache.scannedOnce = true
    return false
  end

  busyWorker = true
  local function processQueue(idx)
    if not g_game.isOnline() or not isEnabled() or idx > #queue then
      cache.scannedOnce = true
      busyWorker = false
      return
    end

    local job = queue[idx]
    openPathSilently(job.rootSlot, job.path, function(cont, openedByUs)
      if cont then
        local entry = cache.containers[job.key]
        if entry then
          enqueueSubBagsFrom(entry.rootSlot, entry.path, entry.items)
        end
      end
      -- Fecha em ordem reversa (internas -> externas) apenas o que o scanner abriu
      local rev = {}
      for i = #openedByUs, 1, -1 do
        rev[#rev + 1] = openedByUs[i]
      end
      closeTempContainers(rev, 1, function()
        context.schedule(SCAN_STEP_DELAY, function()
          processQueue(idx + 1)
        end)
      end)
    end)
  end

  processQueue(1)
  return true
end

-- Localiza um item no cache de bags fechadas
local function findInClosedCache(itemId, subType)
  local cache = getCharCache()
  local openSet = getOpenPathKeySet()
  for key, entry in pairs(cache.containers) do
    if not openSet[key] then
      for i = 1, #entry.items do
        local it = entry.items[i]
        if it.id == itemId and (not subType or subType == -1 or it.subType == subType) then
          return entry, it
        end
      end
    end
  end
  return nil, nil
end

-- Conta itens em bags fechadas (sem duplicar bags abertas)
local function countInClosedCache(itemId, subType)
  local cache = getCharCache()
  local openSet = getOpenPathKeySet()
  local total = 0
  for key, entry in pairs(cache.containers) do
    if not openSet[key] then
      for i = 1, #entry.items do
        local it = entry.items[i]
        if it.id == itemId and (not subType or subType == -1 or it.subType == subType) then
          total = total + (it.count > 0 and it.count or 1)
        end
      end
    end
  end
  return total
end

-- Usa um item (ou useWith) localizado em uma bag fechada e restaura o layout limpo
local function useFromClosedBag(itemId, target, subtype)
  if not isEnabled() or busyWorker or not g_game.isOnline() then
    return false
  end
  local now = g_clock.millis()
  if (lastItemActionTime[itemId] or 0) + USE_COOLDOWN_MS > now then
    return false
  end
  lastItemActionTime[itemId] = now

  local entry, cachedItem = findInClosedCache(itemId, subtype)
  if not entry or not cachedItem then
    return false
  end

  busyWorker = true
  openPathSilently(entry.rootSlot, entry.path, function(cont, openedByUs)
    if cont then
      local found = nil
      local cand = cont:getItem(cachedItem.slot)
      if cand and cand:getId() == itemId then
        found = cand
      else
        for _, it in ipairs(cont:getItems()) do
          if it and it:getId() == itemId and (not subtype or subtype == -1 or it:getSubType() == subtype) then
            found = it
            break
          end
        end
      end

      if found then
        if target ~= nil then
          g_game.useWith(found, target)
        else
          g_game.use(found)
        end
        -- Re-indexa apos o uso
        context.schedule(140, function()
          local cNow = g_game.getContainer(cont:getId())
          if cNow then
            indexOpenContainer(cNow, entry.rootSlot, entry.path)
          end
          local rev = {}
          for i = #openedByUs, 1, -1 do
            rev[#rev + 1] = openedByUs[i]
          end
          closeTempContainers(rev, 1, function()
            busyWorker = false
          end)
        end)
        return
      end
    end

    local rev = {}
    for i = #openedByUs, 1, -1 do
      rev[#rev + 1] = openedByUs[i]
    end
    closeTempContainers(rev, 1, function()
      busyWorker = false
    end)
  end)

  return true
end

-- Agrupamento automatico (Stacking) entre bags abertas e bags fechadas (completa stacks de 100)
function context.autoStackClosedBags()
  if not isEnabled() or busyWorker or not g_game.isOnline() then
    return false
  end

  local cache = getCharCache()
  local openSet = getOpenPathKeySet()

  -- 1. Procura pilhas incompletas (< 100) em bags abertas
  local openPartial = {} -- [itemId] = { cont, slot, item, count }
  for cid, cont in pairs(g_game.getContainers()) do
    if not tempOpenedIds[cid] then
      local items = cont:getItems()
      for idx, it in ipairs(items) do
        if it and it:isStackable() and it:getCount() < 100 then
          local iid = it:getId()
          if openPartial[iid] then
            -- Dois stacks incompletos ja abertos: agrupa direto!
            local dst = openPartial[iid]
            local need = 100 - dst.count
            local moveCount = math.min(it:getCount(), need)
            if moveCount > 0 then
              g_game.move(it, dst.cont:getSlotPosition(dst.slot), moveCount)
              return true
            end
          else
            openPartial[iid] = { cont = cont, slot = idx - 1, item = it, count = it:getCount() }
          end
        end
      end
    end
  end

  -- 2. Procura se alguma bag fechada tem pilha incompleta do mesmo itemId de uma bag aberta
  for key, entry in pairs(cache.containers) do
    if not openSet[key] then
      for i = 1, #entry.items do
        local it = entry.items[i]
        if it.isStackable and it.count < 100 and openPartial[it.id] then
          local dst = openPartial[it.id]
          busyWorker = true
          openPathSilently(entry.rootSlot, entry.path, function(cont, openedByUs)
            if cont then
              local srcItem = cont:getItem(it.slot)
              if not srcItem or srcItem:getId() ~= it.id then
                srcItem = nil
                for _, cand in ipairs(cont:getItems()) do
                  if cand and cand:getId() == it.id and cand:getCount() < 100 then
                    srcItem = cand
                    break
                  end
                end
              end
              if srcItem and dst.cont and g_game.getContainer(dst.cont:getId()) then
                local dstNow = dst.cont:getItem(dst.slot)
                local curDstCount = (dstNow and dstNow:getId() == it.id) and dstNow:getCount() or dst.count
                local moveCount = math.min(srcItem:getCount(), math.max(0, 100 - curDstCount))
                if moveCount > 0 then
                  g_game.move(srcItem, dst.cont:getSlotPosition(dst.slot), moveCount)
                end
              end
            end
            context.schedule(180, function()
              if cont and g_game.getContainer(cont:getId()) then
                indexOpenContainer(cont, entry.rootSlot, entry.path)
              end
              local rev = {}
              for k = #openedByUs, 1, -1 do
                rev[#rev + 1] = openedByUs[k]
              end
              closeTempContainers(rev, 1, function()
                busyWorker = false
              end)
            end)
          end)
          return true
        end
      end
    end
  end

  return false
end

-- =========================================================================
-- CALLBACKS DO BOT PARA MANTER O CACHE SEMPRE ATUALIZADO
-- =========================================================================
context.onContainerOpen(function(container, previousContainer)
  if not container then return end
  local cItem = container:getContainerItem()
  local itemId = cItem and cItem:getId() or 0

  -- A container opened from an existing parent window is a manual sub-bag open.
  -- Never let a pending silent-open request claim it as a bot-owned container.
  if pendingSilentOpen and pendingSilentOpen.itemId == itemId and not previousContainer then
    pendingSilentOpen.onOpened(container)
    return
  end

  indexOpenContainer(container)
end)

context.onContainerClose(function(container)
  if not container then return end
  local cid = container:getId()
  local cache = getCharCache()
  -- Mantem cache.containers[key] preservado para consultas enquanto fechada!
  cache.openPaths[cid] = nil
  tempOpenedIds[cid] = nil
end)

context.onAddItem(function(container, slot, item)
  if container and not tempOpenedIds[container:getId()] then
    indexOpenContainer(container)
  end
end)

context.onRemoveItem(function(container, slot, item)
  if container and not tempOpenedIds[container:getId()] then
    indexOpenContainer(container)
  end
end)

-- =========================================================================
-- INSTALACAO DOS HOOKS NAS FUNCOES NATIVAS (APOS CARREGAR SCRIPTS DO CONFIG)
-- =========================================================================
function context._installClosedBagsHooks()
  local origFindItem = context.findItem
  local origUse = context.use
  local origUseWith = context.useWith or context.usewith
  local origItemAmount = context.itemAmount

  context.itemAmount = function(id, subType)
    local baseCount = 0
    if type(origItemAmount) == 'function' then
      baseCount = origItemAmount(id, subType) or 0
    elseif context.player and context.player.getItemsCount then
      baseCount = context.player:getItemsCount(id) or 0
    end
    if not isEnabled() then
      return baseCount
    end
    return baseCount + countInClosedCache(id, subType)
  end

  context.findItem = function(itemId, subType)
    local found = origFindItem and origFindItem(itemId, subType) or g_game.findItemInContainers(itemId, subType or -1)
    if found then
      return found
    end
    if isEnabled() and type(itemId) == 'number' then
      local entry = findInClosedCache(itemId, subType)
      if entry and not busyWorker then
        local now = g_clock.millis()
        if (lastItemActionTime[itemId] or 0) + USE_COOLDOWN_MS <= now then
          lastItemActionTime[itemId] = now
          -- Deixa o caminho pronto em background se algum script buscar o item repetidamente
          busyWorker = true
          openPathSilently(entry.rootSlot, entry.path, function(_, openedByUs)
            context.schedule(900, function()
              local rev = {}
              for i = #openedByUs, 1, -1 do
                rev[#rev + 1] = openedByUs[i]
              end
              closeTempContainers(rev, 1, function()
                busyWorker = false
              end)
            end)
          end)
        end
      end
    end
    return nil
  end

  context.use = function(thing, subtype)
    if type(thing) == 'number' and isEnabled() then
      local visible = g_game.findItemInContainers(thing, subtype or -1)
      if not visible then
        if useFromClosedBag(thing, nil, subtype) then
          return true
        end
      end
    end
    return origUse(thing, subtype)
  end

  context.useWith = function(thing, target, subtype)
    if type(thing) == 'number' and isEnabled() then
      local visible = g_game.findItemInContainers(thing, subtype or -1)
      if not visible then
        if useFromClosedBag(thing, target, subtype) then
          return true
        end
      end
    end
    return origUseWith(thing, target, subtype)
  end
  context.usewith = context.useWith

  -- Agenda varredura inicial silenciosa apos restauracao do layout
  local function tryInitialScan()
    if not g_game.isOnline() then return end
    if modules.game_layout_saver and modules.game_layout_saver.isRestoring and modules.game_layout_saver.isRestoring() then
      context.schedule(600, tryInitialScan)
      return
    end
    if isEnabled() then
      context.scanClosedContainers(false)
    end
  end
  context.schedule(2400, tryInitialScan)

  -- Rotina leve periodica de empilhamento (auto-stack em bags abertas e fechadas)
  local function stackLoop()
    if not g_game.isOnline() then
      busyWorker = false
      pendingSilentOpen = nil
      tempOpenedIds = {}
    elseif isEnabled() and not busyWorker then
      pcall(context.autoStackClosedBags)
    end
    context.schedule(STACK_INTERVAL_MS, stackLoop)
  end
  context.schedule(6000, stackLoop)
end
