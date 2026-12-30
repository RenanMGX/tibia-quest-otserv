local OPCODE_MASTERY = 58

local masteryWindow = nil
local topMenuButton = nil
local currentState = nil
local currentTab = 'attrs'
local chunkBuffers = {}
local isSubmitting = false
local submitGuard = nil

local function utf8ToLatin1(str)
  if type(str) ~= 'string' or #str == 0 then
    return ''
  end
  local out = {}
  local i = 1
  local n = #str
  while i <= n do
    local b1 = str:byte(i)
    if (b1 == 0xC2 or b1 == 0xC3) and i < n then
      local b2 = str:byte(i + 1)
      if b2 >= 0x80 and b2 <= 0xBF then
        local cp = (b1 - 0xC0) * 64 + (b2 - 0x80)
        if cp <= 255 then
          out[#out + 1] = string.char(cp)
          i = i + 2
        else
          out[#out + 1] = string.char(b1)
          i = i + 1
        end
      else
        out[#out + 1] = string.char(b1)
        i = i + 1
      end
    else
      out[#out + 1] = string.char(b1)
      i = i + 1
    end
  end
  return table.concat(out)
end

local function decodeLatin1(val)
  local t = type(val)
  if t == 'string' then
    return utf8ToLatin1(val)
  elseif t == 'table' then
    for k, v in pairs(val) do
      val[k] = decodeLatin1(v)
    end
  end
  return val
end

local function clearGuard()
  if submitGuard then
    removeEvent(submitGuard)
    submitGuard = nil
  end
  isSubmitting = false
end

local function armGuard()
  clearGuard()
  isSubmitting = true
  submitGuard = scheduleEvent(function()
    submitGuard = nil
    isSubmitting = false
  end, 1200)
end

local function sendPayload(tbl)
  if not g_game or not g_game.isOnline() then return false end
  local pg = g_game.getProtocolGame()
  if pg and pg.sendExtendedOpcode then
    pg:sendExtendedOpcode(OPCODE_MASTERY, json.encode(tbl))
    return true
  end
  return false
end

local function reassembleChunk(buffer)
  if type(buffer) ~= 'string' or buffer:sub(1, 2) ~= 'C|' then
    return buffer
  end
  local seqStr, idxStr, totalStr, part = buffer:match('^C|(%d+)|(%d+)|(%d+)|(.*)$')
  local seq, idx, total = tonumber(seqStr), tonumber(idxStr), tonumber(totalStr)
  if not seq or not idx or not total or total < 1 or idx < 1 or idx > total then
    return nil
  end
  local entry = chunkBuffers[seq]
  if not entry then
    chunkBuffers[seq] = { total = total, received = 0, parts = {} }
    entry = chunkBuffers[seq]
  end
  if entry.parts[idx] == nil then
    entry.parts[idx] = part
    entry.received = entry.received + 1
  end
  if entry.received >= entry.total then
    chunkBuffers[seq] = nil
    return table.concat(entry.parts, '')
  end
  return nil
end

local function ensureWindow()
  if masteryWindow then return true end
  pcall(function() g_ui.importStyle('mastery') end)
  local parent = rootWidget or g_ui.getRootWidget()
  local existing = parent and parent:getChildById('masteryWindow')
  if existing then
    pcall(function() existing:destroy() end)
  end
  local ok, win = pcall(function() return g_ui.createWidget('MasteryWindow', parent) end)
  if ok and win then
    masteryWindow = win
    masteryWindow:hide()
    return true
  end
  local orphan = parent and parent:getChildById('masteryWindow')
  if orphan then
    pcall(function() orphan:destroy() end)
  end
  return false
end

local function preserveScrollDuring(scrollPanel, scrollBar, rebuildFn)
  if not scrollPanel or scrollPanel:isDestroyed() then
    rebuildFn()
    return
  end
  local sb = scrollBar or scrollPanel.verticalScrollBar
  if not sb and scrollPanel.getParent then
    local p = scrollPanel:getParent()
    if p then
      for _, child in ipairs(p:getChildren() or {}) do
        if child.getClassName and child:getClassName() == 'UIScrollBar' then
          sb = child
          break
        end
      end
    end
  end
  local savedVal = (sb and not sb:isDestroyed()) and (tonumber(sb:getValue()) or 0) or 0
  rebuildFn()
  if not scrollPanel or scrollPanel:isDestroyed() then return end
  local layout = scrollPanel.getLayout and scrollPanel:getLayout() or nil
  if layout and layout.update then
    pcall(function() layout:update() end)
  end
  if scrollPanel.updateScrollBars then
    pcall(function() scrollPanel:updateScrollBars() end)
  end
  if sb and not sb:isDestroyed() and savedVal > 0 then
    local minV = tonumber(sb:getMinimum()) or 0
    local maxV = tonumber(sb:getMaximum()) or 0
    sb:setValue(math.max(minV, math.min(savedVal, maxV)))
    local gen = (scrollPanel._scrollPreserveGen or 0) + 1
    scrollPanel._scrollPreserveGen = gen
    scheduleEvent(function()
      if scrollPanel and not scrollPanel:isDestroyed()
        and scrollPanel._scrollPreserveGen == gen
        and sb and not sb:isDestroyed() then
        if scrollPanel.updateScrollBars then
          pcall(function() scrollPanel:updateScrollBars() end)
        end
        local min2 = tonumber(sb:getMinimum()) or 0
        local max2 = tonumber(sb:getMaximum()) or 0
        sb:setValue(math.max(min2, math.min(savedVal, max2)))
      end
    end, 1)
  end
end

local lastRenderedTab = nil

local function renderList(forceReset)
  if not masteryWindow then return end
  local tabBar = masteryWindow:getChildById('tabBar')
  tabBar:getChildById('tabAttrsBtn'):setOn(currentTab == 'attrs')
  tabBar:getChildById('tabSummaryBtn'):setOn(currentTab == 'summary')

  local scroll = masteryWindow:getChildById('attrScroll')
  local scrollBar = masteryWindow:getChildById('attrScrollBar')
  local sameTab = (not forceReset) and (lastRenderedTab == currentTab)
  lastRenderedTab = currentTab

  local function rebuild()
    scroll:destroyChildren()

  if not currentState then
    local lbl = g_ui.createWidget('Label', scroll)
    lbl:setText('Carregando Character Mastery...')
    lbl:setColor('#93c5fd')
    return
  end

  if currentTab == 'summary' then
    local intro = g_ui.createWidget('Label', scroll)
    intro:setText(string.format('Resumo de Maestria (%s - Lv %d):\nTotal gasto: %d pontos em %d melhorias aplicadas.',
      tostring(currentState.vocationName or ''), tonumber(currentState.level) or 1,
      tonumber(currentState.totalSpent) or 0, tonumber(currentState.totalUpgrades) or 0))
    intro:setColor('#93c5fd')
    intro:setTextWrap(true)
    intro:setTextAutoResize(true)
    intro:setMarginBottom(8)

    for _, attr in ipairs(currentState.attributes or {}) do
      local row = g_ui.createWidget('Panel', scroll)
      row:setHeight(28)
      row:setBackgroundColor('#1c1e22')
      row:setBorderWidth(1)
      row:setBorderColor((tonumber(attr.bought) or 0) > 0 and '#334155' or '#2d3138')
      row:setMarginBottom(4)
      row:setPadding(5)
      row:setFocusable(false)

      local lbl = g_ui.createWidget('Label', row)
      lbl:setText(string.format('%s: +%d %s acumulado (%d/%d melhorias) | Atual: %d',
        attr.name, tonumber(attr.totalBonus) or 0, attr.unit or '', tonumber(attr.bought) or 0, tonumber(attr.maxUpgrades) or 0, tonumber(attr.currentVal) or 0))
      lbl:setColor((tonumber(attr.bought) or 0) > 0 and '#6ee7b7' or '#9aa4b2')
      lbl:setFont('verdana-11px-rounded')
      lbl:setFocusable(false)
      lbl:addAnchor(AnchorLeft, 'parent', AnchorLeft)
      lbl:addAnchor(AnchorVerticalCenter, 'parent', AnchorVerticalCenter)
    end
    return
  end

  for _, attr in ipairs(currentState.attributes or {}) do
    local row = g_ui.createWidget('MasteryAttrRow', scroll)
    local nameLbl = row:getChildById('attrName')
    local subLbl = row:getChildById('attrSub')
    local btn = row:getChildById('upgradeBtn')

    nameLbl:setText(string.format('%s: %d (Bônus atual: +%d %s)',
      attr.name, tonumber(attr.currentVal) or 0, tonumber(attr.totalBonus) or 0, attr.unit or ''))

    if attr.isMax then
      subLbl:setText(string.format('Limite máximo atingido (%d/%d)', tonumber(attr.bought) or 0, tonumber(attr.maxUpgrades) or 0))
      subLbl:setColor('#fbbf24')
      btn:setText('MÁXIMO')
      btn:setColor('#fbbf24')
      btn:setEnabled(false)
      row:setBorderColor('#fbbf24')
    else
      subLbl:setText(string.format('Próximo: +%d %s | Aplicado: %d/%d | Custo: %d pts',
        tonumber(attr.gain) or 1, attr.unit or '', tonumber(attr.bought) or 0, tonumber(attr.maxUpgrades) or 0, tonumber(attr.cost) or 0))
      subLbl:setColor(attr.canAfford and '#6ee7b7' or '#9aa4b2')
      btn:setText(string.format('+ Evoluir (%d pts)', tonumber(attr.cost) or 0))
      btn:setColor(attr.canAfford and '#6ee7b7' or '#fca5a5')
      btn:setEnabled(attr.canAfford == true)
      btn.onClick = function()
        if isSubmitting then return end
        armGuard()
        sendPayload({ action = 'upgrade', attrId = attr.id })
      end
    end
  end
  end

  if sameTab then
    preserveScrollDuring(scroll, scrollBar, rebuild)
  else
    rebuild()
    if scrollBar and not scrollBar:isDestroyed() then scrollBar:setValue(0) end
  end
end

local function renderAll(forceReset)
  if not masteryWindow then return end
  if currentState then
    local topBar = masteryWindow:getChildById('topInfoBar')
    topBar:getChildById('pointsLabel'):setText('Pontos Disponíveis: ' .. tostring(tonumber(currentState.points) or 0))
    topBar:getChildById('vocLabel'):setText(string.format('%s | Lv %d (Limite: Lv %d)',
      tostring(currentState.vocationName or ''), tonumber(currentState.level) or 1, tonumber(currentState.maxLevel) or 400))

    local fb = masteryWindow:getChildById('feedbackLabel')
    if currentState.feedback and currentState.feedback ~= '' then
      fb:setText(currentState.feedback)
      fb:setColor(currentState.ok == false and '#fca5a5' or '#6ee7b7')
    else
      fb:setText('Clique em + Evoluir para aplicar pontos instantaneamente sem fechar a janela.')
      fb:setColor('#93c5fd')
    end
  end
  renderList(forceReset)
end

local function onExtendedOpcode(protocol, opcode, buffer)
  if opcode ~= OPCODE_MASTERY then return end
  local full = reassembleChunk(buffer)
  if not full then return end
  local ok, data = pcall(json.decode, full)
  if not ok or type(data) ~= 'table' then return end
  data = decodeLatin1(data)

  clearGuard()
  currentState = data
  if data.action == 'open' then
    show(true)
  else
    renderAll()
  end
end

local function onGameStart()
  chunkBuffers = {}
  clearGuard()
  ensureWindow()
  sendPayload({ action = 'hello' })
end

local function onGameEnd()
  hide()
  currentState = nil
  chunkBuffers = {}
  clearGuard()
end

function init()
  ensureWindow()
  ProtocolGame.registerExtendedOpcode(OPCODE_MASTERY, onExtendedOpcode)
  connect(g_game, { onGameStart = onGameStart, onGameEnd = onGameEnd })

  if modules.client_topmenu and modules.client_topmenu.addRightGameToggleButton then
    local ok, btn = pcall(modules.client_topmenu.addRightGameToggleButton, 'masteryButton', tr('Character Mastery (!points)'), '/images/options/button_mastery', toggle, false, 10)
    if ok and btn then
      topMenuButton = btn
      topMenuButton:setOn(false)
    end
  end
  if g_game and g_game.isOnline() then
    onGameStart()
  end
end

function terminate()
  clearGuard()
  disconnect(g_game, { onGameStart = onGameStart, onGameEnd = onGameEnd })
  pcall(ProtocolGame.unregisterExtendedOpcode, OPCODE_MASTERY)
  if topMenuButton then topMenuButton:destroy(); topMenuButton = nil end
  if masteryWindow then masteryWindow:destroy(); masteryWindow = nil end
end

function show(skipRequest)
  if not ensureWindow() then return end
  masteryWindow:show()
  masteryWindow:raise()
  if topMenuButton then topMenuButton:setOn(true) end
  if not skipRequest then
    sendPayload({ action = 'open' })
  end
  renderAll()
end

function hide()
  if masteryWindow then masteryWindow:hide() end
  if topMenuButton then topMenuButton:setOn(false) end
end

function toggle()
  if masteryWindow and masteryWindow:isVisible() then
    hide()
  else
    show(false)
  end
end

function selectTab(tab)
  currentTab = tab or 'attrs'
  renderAll(true)
end

function refresh()
  sendPayload({ action = 'refresh' })
end
