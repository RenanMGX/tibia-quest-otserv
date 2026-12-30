local OPCODE_LEVER_CONFIRM = 63

local leverWindow = nil
local currentToken = nil
local isSubmitting = false
local submitGuardEvent = nil

local function utf8ToLatin1(val)
  if type(val) == 'table' then
    local out = {}
    for k, v in pairs(val) do
      out[utf8ToLatin1(k)] = utf8ToLatin1(v)
    end
    return out
  elseif type(val) ~= 'string' or #val == 0 then
    return val
  end
  local out = {}
  local i = 1
  local n = #val
  while i <= n do
    local b1 = val:byte(i)
    if (b1 == 0xC2 or b1 == 0xC3) and i < n then
      local b2 = val:byte(i + 1)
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

local function clearSubmitGuard()
  if submitGuardEvent then
    removeEvent(submitGuardEvent)
    submitGuardEvent = nil
  end
end

local function sendPayload(tbl)
  if not g_game or not g_game.isOnline() then
    return false
  end
  local pg = g_game.getProtocolGame()
  if not pg or not pg.sendExtendedOpcode then
    return false
  end
  pg:sendExtendedOpcode(OPCODE_LEVER_CONFIRM, json.encode(tbl))
  return true
end

local function hideWindow(clearToken)
  clearSubmitGuard()
  isSubmitting = false
  if leverWindow then
    leverWindow:hide()
  end
  if clearToken then
    currentToken = nil
  end
end

local function updateButtonsState()
  if not leverWindow then return end
  local bottomBar = leverWindow:getChildById('bottomBar')
  if bottomBar then
    local confirmBtn = bottomBar:getChildById('confirmBtn')
    local cancelBtn = bottomBar:getChildById('cancelBtn')
    if confirmBtn then confirmBtn:setEnabled(not isSubmitting and currentToken ~= nil) end
    if cancelBtn then cancelBtn:setEnabled(not isSubmitting) end
  end
end

local function ensureWindowCreated()
  if leverWindow then
    return true
  end

  local okImport = pcall(function() g_ui.importStyle('leverconfirm') end)
  if not okImport then
    pcall(function() g_ui.importStyle('/modules/game_leverconfirm/leverconfirm') end)
  end

  local parent = rootWidget or g_ui.getRootWidget()
  local okCreate, win = pcall(function() return g_ui.createWidget('LeverConfirmWindow', parent) end)
  if not okCreate or not win then
    local okDisp, dwin = pcall(function() return g_ui.displayUI('leverconfirm') end)
    if okDisp and dwin then
      win = dwin
    end
  end

  if not win then
    return false
  end

  leverWindow = win
  leverWindow:setFocusable(false)
  if leverWindow.setAutoFocus then
    pcall(function() leverWindow:setAutoFocus(AutoFocusNone) end)
  end
  leverWindow.onEscape = function()
    cancel()
    return true
  end
  leverWindow:hide()
  return true
end

local function openWithPayload(data)
  if not ensureWindowCreated() or type(data) ~= 'table' then
    return
  end
  clearSubmitGuard()
  isSubmitting = false
  currentToken = tonumber(data.token)

  local cur = tonumber(data.currentCount) or 1
  local rec = tonumber(data.recommendedCount) or 5
  local qName = tostring(data.questName or 'Desafio Multiplayer')
  local boss = tostring(data.bossOrGoal or '')

  local headerBox = leverWindow:getChildById('headerBox')
  if headerBox then
    local badge = headerBox:getChildById('alertBadgeLabel')
    local titleLbl = headerBox:getChildById('questTitleLabel')
    local partyLbl = headerBox:getChildById('partyCountLabel')
    if badge then
      badge:setText(cur == 1 and 'ENTRADA SOLO - AVISO DE RISCO' or 'GRUPO INCOMPLETO - AVISO DE RISCO')
    end
    if titleLbl then
      titleLbl:setText(qName .. ((boss ~= '' and boss ~= qName) and (' (' .. boss .. ')') or ''))
    end
    if partyLbl then
      partyLbl:setText(string.format('Jogadores na alavanca: %d de %d recomendados', cur, rec))
    end
  end

  local riskBox = leverWindow:getChildById('riskBox')
  if riskBox then
    local bodyLbl = riskBox:getChildById('riskBodyLabel')
    if bodyLbl then
      local msg = tostring(data.message or '')
      if msg == '' then
        msg = string.format(
          'Esta quest/boss foi projetada para %d jogadores.\nEntrar com %d jogador(es) é por SUA CONTA E RISCO.\n\nDeseja confirmar a entrada agora?',
          rec, cur
        )
      end
      bodyLbl:setText(msg)
    end
  end

  local fb = leverWindow:getChildById('feedbackLabel')
  if fb then
    fb:setText('Dica: mantenha-se próximo à alavanca até confirmar.')
    fb:setColor('#93c5fd')
  end

  updateButtonsState()
  leverWindow:show()
  leverWindow:raise()
  if leverWindow.centerIn and g_ui.getRootWidget then
    pcall(function() leverWindow:centerIn('parent') end)
  end
end

function confirm()
  if isSubmitting or currentToken == nil then
    return
  end
  isSubmitting = true
  updateButtonsState()
  local fb = leverWindow and leverWindow:getChildById('feedbackLabel')
  if fb then
    fb:setText('Enviando confirmação de entrada...')
    fb:setColor('#fbbf24')
  end

  sendPayload({ action = 'confirm', token = currentToken })
  submitGuardEvent = scheduleEvent(function()
    submitGuardEvent = nil
    hideWindow(true)
  end, 150)
end

function cancel()
  if isSubmitting then
    return
  end
  if currentToken ~= nil then
    sendPayload({ action = 'cancel', token = currentToken })
  end
  hideWindow(true)
end

local function onExtendedOpcode(protocol, opcode, buffer)
  if opcode ~= OPCODE_LEVER_CONFIRM or type(buffer) ~= 'string' or buffer == '' then
    return
  end
  local ok, data = pcall(json.decode, buffer)
  if not ok or type(data) ~= 'table' then
    return
  end
  data = utf8ToLatin1(data)
  if data.action == 'open' then
    openWithPayload(data)
  elseif data.action == 'close' then
    hideWindow(true)
  end
end

local function onGameStart()
  hideWindow(true)
  ensureWindowCreated()
  sendPayload({ action = 'hello' })
end

local function onGameEnd()
  hideWindow(true)
end

function init()
  ProtocolGame.registerExtendedOpcode(OPCODE_LEVER_CONFIRM, onExtendedOpcode)
  connect(g_game, { onGameStart = onGameStart, onGameEnd = onGameEnd })
  ensureWindowCreated()
  if g_game and g_game.isOnline() then
    onGameStart()
  end
end

function terminate()
  hideWindow(true)
  disconnect(g_game, { onGameStart = onGameStart, onGameEnd = onGameEnd })
  pcall(ProtocolGame.unregisterExtendedOpcode, OPCODE_LEVER_CONFIRM)
  if leverWindow then
    leverWindow:destroy()
    leverWindow = nil
  end
end
