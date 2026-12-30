local activeWindow
local idMapLoaded = false
local s2cMap = {}
local c2sMap = {}
local nameBySid = {}

local function ensureIdMapLoaded()
  if idMapLoaded then
    return
  end
  idMapLoaded = true

  local candidates = {
    'items_id_map.tsv',
    '/modules/game_itemselector/items_id_map.tsv',
    '/mods/game_itemselector/items_id_map.tsv'
  }
  local content = nil
  for _, path in ipairs(candidates) do
    if g_resources.fileExists(path) then
      local ok, data = pcall(g_resources.readFileContents, path)
      if ok and type(data) == 'string' and #data > 0 then
        content = data
        break
      end
    end
  end
  if not content then
    return
  end

  for line in content:gmatch('[^\r\n]+') do
    local sidStr, cidStr, itemName = line:match('^(%d+)\t(%d+)\t(.*)$')
    if sidStr and cidStr then
      local sid = tonumber(sidStr)
      local cid = tonumber(cidStr)
      if sid and cid and sid > 0 and cid > 0 then
        s2cMap[sid] = cid
        if itemName and itemName ~= '' then
          nameBySid[sid] = itemName
        end
        if not c2sMap[cid] then
          c2sMap[cid] = sid
        end
      end
    end
  end
end

local function updateInfoLabel(window, cid, sid, missingServerId)
  local lbl = window and window.infoLabel
  if not lbl then return end

  if missingServerId and missingServerId > 0 then
    lbl:setText(string.format('Server ID %d nao encontrado no mapa', missingServerId))
    lbl:setColor('#fbbf24')
    return
  end

  if (not cid or cid <= 0) and (not sid or sid <= 0) then
    lbl:setText(tr('Digite Client ID (Bot) ou Server ID (Site)'))
    lbl:setColor('#93c5fd')
    return
  end

  local name = (sid and nameBySid[sid]) or ''
  local prefix = name ~= '' and (name .. ' | ') or ''
  if sid and sid > 0 and cid and cid > 0 then
    if sid == cid then
      lbl:setText(string.format('%sID: %d (Client = Server)', prefix, cid))
    else
      lbl:setText(string.format('%sClient: %d <-> Server: %d', prefix, cid, sid))
    end
    lbl:setColor('#6ee7b7')
  elseif cid and cid > 0 then
    lbl:setText(string.format('Client ID: %d (sem Server ID mapeado)', cid))
    lbl:setColor('#cbd5e1')
  end
end

function init()
  g_ui.importStyle('itemselector')

  connect(g_game, { onGameEnd = destroyWindow })
end

function terminate()
  disconnect(g_game, { onGameEnd = destroyWindow })

  destroyWindow()
end

function destroyWindow()
  if activeWindow then
    activeWindow:destroy()
    activeWindow = nil
  end
end

function show(itemWidget)
  if not itemWidget then
    return
  end
  ensureIdMapLoaded()
  if activeWindow then
    destroyWindow()
  end
  local window = g_ui.createWidget('ItemSelectorWindow', rootWidget)
  local updating = false

  local destroy = function()
    window:destroy()
    if window == activeWindow then
      activeWindow = nil
    end
  end
  local doneFunc = function()
    itemWidget:setItem(Item.create(window.item:getItemId(), window.item:getItemCount()))
    destroy()
  end
  local clearFunc = function()
    updating = true
    window.item:setItemId(0)
    window.item:setItemCount(0)
    window.itemId:setValue(0)
    if window.serverId then
      window.serverId:setValue(0)
    end
    updating = false
    doneFunc()
  end

  window.clearButton.onClick = clearFunc
  window.okButton.onClick = doneFunc
  window.cancelButton.onClick = destroy
  window.onEnter = doneFunc
  window.onEscape = destroy

  local initialCid = tonumber(itemWidget:getItemId()) or 0
  local initialSid = c2sMap[initialCid] or 0

  updating = true
  window.item:setItem(Item.create(initialCid, itemWidget:getItemCount()))
  window.itemId:setValue(initialCid)
  if window.serverId then
    window.serverId:setValue(initialSid)
  end
  if itemWidget:getItemCount() > 1 then
    window.itemCount:setValue(itemWidget:getItemCount())
  end
  updating = false
  updateInfoLabel(window, initialCid, initialSid)

  window.itemId.onValueChange = function(widget, value)
    if updating then return end
    updating = true
    local cid = tonumber(value) or 0
    window.item:setItemId(cid)
    local sid = c2sMap[cid] or 0
    if window.serverId then
      window.serverId:setValue(sid)
    end
    updateInfoLabel(window, cid, sid)
    updating = false
  end

  if window.serverId then
    window.serverId.onValueChange = function(widget, value)
      if updating then return end
      updating = true
      local sid = tonumber(value) or 0
      local cid = s2cMap[sid]
      if cid and cid > 0 then
        window.itemId:setValue(cid)
        window.item:setItemId(cid)
        updateInfoLabel(window, cid, sid)
      else
        updateInfoLabel(window, window.item:getItemId(), 0, sid)
      end
      updating = false
    end
  end

  window.itemCount.onValueChange = function(widget, value)
    window.item:setItemCount(value)
  end

  activeWindow = window
  activeWindow:raise()
  activeWindow:focus()
end

function hide()
  destroyWindow()
end
