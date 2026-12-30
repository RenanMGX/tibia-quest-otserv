local OPCODE_REWARD_CONFIRM = 56

local rewardWindow = nil
local topMenuButton = nil
local tickEvent = nil
local submitGuardEvent = nil

local currentEntry = nil
local selectedCode = nil
local pendingCount = 0
local deadlineMs = 0
local totalDurationMs = 0
local isSubmitting = false

local function formatRemaining(seconds)
  seconds = math.max(0, math.floor(tonumber(seconds) or 0))
  local m = math.floor(seconds / 60)
  local s = seconds % 60
  return string.format('%02d:%02d', m, s)
end

local function clearSubmitGuard()
  if submitGuardEvent then
    removeEvent(submitGuardEvent)
    submitGuardEvent = nil
  end
end

local function stopTicker()
  if tickEvent then
    removeEvent(tickEvent)
    tickEvent = nil
  end
end

local function updateTopButton()
  if not topMenuButton then
    return
  end
  if pendingCount > 0 and g_game and g_game.isOnline() then
    topMenuButton:show()
    topMenuButton:setOn(rewardWindow and rewardWindow:isVisible() or false)
  else
    topMenuButton:setOn(false)
    topMenuButton:hide()
  end
  if modules and modules.game_mainpanel and modules.game_mainpanel.refreshButtonsLayout then
    pcall(modules.game_mainpanel.refreshButtonsLayout)
  end
end

local function setFeedback(text, color)
  if not rewardWindow then
    return
  end
  local lbl = rewardWindow:getChildById('feedbackLabel')
  if lbl then
    lbl:setText(tostring(text or ''))
    lbl:setColor(color or '#93c5fd')
  end
end

local function updateButtonsState()
  if not rewardWindow then
    return
  end
  local optionsPanel = rewardWindow:getChildById('optionsPanel')
  if optionsPanel then
    for i = 1, 4 do
      local btn = optionsPanel:getChildById('optBtn' .. i)
      if btn then
        local hasCode = (btn.codeValue ~= nil and btn.codeValue ~= '')
        btn:setVisible(hasCode)
        btn:setEnabled(hasCode and not isSubmitting)
        btn:setOn(hasCode and selectedCode ~= nil and btn.codeValue == selectedCode)
      end
    end
  end

  local bottomBar = rewardWindow:getChildById('bottomBar')
  if bottomBar then
    local confirmBtn = bottomBar:getChildById('confirmBtn')
    local laterBtn = bottomBar:getChildById('laterBtn')
    if confirmBtn then
      confirmBtn:setEnabled(not isSubmitting)
    end
    if laterBtn then
      laterBtn:setEnabled(not isSubmitting)
    end
  end
end

local function updateTimerDisplay()
  if not rewardWindow or not currentEntry then
    return
  end

  local timerBox = rewardWindow:getChildById('timerBox')
  if not timerBox then
    return
  end
  local timerLabel = timerBox:getChildById('timerLabel')
  local timerTrack = timerBox:getChildById('timerTrack')
  local timerFill = timerTrack and timerTrack:getChildById('timerFill')

  if deadlineMs <= 0 then
    if timerLabel then
      timerLabel:setText('Sem limite de tempo')
      timerLabel:setColor('#93c5fd')
    end
    if timerTrack and timerFill then
      local w = timerTrack:getWidth() - 2
      if w < 10 then w = 366 end
      timerFill:setWidth(w)
      timerFill:setBackgroundColor('#3b82f6')
    end
    return
  end

  local remMs = math.max(0, deadlineMs - g_clock.millis())
  local remSec = math.ceil(remMs / 1000)

  local color = '#34d399'
  if remSec <= 20 then
    color = '#f87171'
  elseif remSec <= 60 then
    color = '#fbbf24'
  end

  if timerLabel then
    timerLabel:setText('Tempo restante: ' .. formatRemaining(remSec))
    timerLabel:setColor(color)
  end

  if timerTrack and timerFill then
    local trackW = timerTrack:getWidth() - 2
    if trackW < 10 then trackW = 366 end
    local ratio = totalDurationMs > 0 and math.max(0, math.min(1, remMs / totalDurationMs)) or 0
    local fillW = remMs > 0 and math.max(2, math.floor(trackW * ratio)) or 0
    timerFill:setWidth(fillW)
    timerFill:setBackgroundColor(color)
  end
end

local function hideWindow(clearEntry)
  stopTicker()
  clearSubmitGuard()
  isSubmitting = false
  if rewardWindow then
    rewardWindow:hide()
  end
  if clearEntry then
    currentEntry = nil
    selectedCode = nil
    deadlineMs = 0
    totalDurationMs = 0
  end
  updateTopButton()
end

local function onTick()
  if not g_game or not g_game.isOnline() then
    hideWindow(true)
    return
  end

  if not currentEntry or deadlineMs <= 0 then
    return
  end

  local remMs = deadlineMs - g_clock.millis()
  if remMs <= 0 then
    local wasVisible = rewardWindow and rewardWindow:isVisible()
    pendingCount = math.max(0, pendingCount - 1)
    hideWindow(true)
    if wasVisible and modules and modules.game_textmessage and modules.game_textmessage.displayFailureMessage then
      pcall(modules.game_textmessage.displayFailureMessage, 'Tempo esgotado! A janela de confirmacao anti-AFK foi fechada.')
    end
    return
  end

  if rewardWindow and rewardWindow:isVisible() then
    updateTimerDisplay()
  end
end

local function ensureTicker()
  if not tickEvent and deadlineMs > 0 then
    tickEvent = cycleEvent(onTick, 250)
  end
end

local function sendPayload(tbl)
  if not g_game or not g_game.isOnline() then
    return false
  end
  local protocolGame = g_game.getProtocolGame()
  if not protocolGame or not protocolGame.sendExtendedOpcode then
    return false
  end
  protocolGame:sendExtendedOpcode(OPCODE_REWARD_CONFIRM, json.encode(tbl))
  return true
end

local function ensureWindowCreated()
  if rewardWindow then
    return true
  end

  local okImport = pcall(function()
    g_ui.importStyle('rewardconfirm')
  end)
  if not okImport then
    pcall(function()
      g_ui.importStyle('/modules/game_rewardconfirm/rewardconfirm')
    end)
  end

  local parent = rootWidget or g_ui.getRootWidget()
  local okCreate, winOrErr = pcall(function()
    return g_ui.createWidget('RewardConfirmWindow', parent)
  end)
  if okCreate and winOrErr then
    rewardWindow = winOrErr
    rewardWindow:hide()
    return true
  end

  local okDisp, dispOrErr = pcall(function()
    return g_ui.displayUI('rewardconfirm')
  end)
  if not okDisp or not dispOrErr then
    okDisp, dispOrErr = pcall(function()
      return g_ui.displayUI('/modules/game_rewardconfirm/rewardconfirm')
    end)
  end
  if okDisp and dispOrErr then
    rewardWindow = dispOrErr
    rewardWindow:hide()
    return true
  end

  rewardWindow = nil
  return false
end

local function renderEntry(entry, feedbackText, feedbackColor)
  if not ensureWindowCreated() or type(entry) ~= 'table' then
    return
  end

  clearSubmitGuard()
  isSubmitting = false
  currentEntry = entry
  selectedCode = nil

  local remSec = tonumber(entry.remainingSeconds) or 0
  local ttlSec = tonumber(entry.ttlSeconds) or 0
  if remSec > 0 then
    deadlineMs = g_clock.millis() + (remSec * 1000)
    totalDurationMs = math.max(remSec * 1000, (ttlSec > 0 and ttlSec * 1000 or remSec * 1000))
  else
    deadlineMs = 0
    totalDurationMs = 0
  end

  local headerBox = rewardWindow:getChildById('headerBox')
  if headerBox then
    local titleLbl = headerBox:getChildById('rewardTitleLabel')
    local descLbl = headerBox:getChildById('rewardDescLabel')
    if titleLbl then
      titleLbl:setText(tostring(entry.title or 'Recompensa Disponivel'))
    end
    if descLbl then
      descLbl:setText(tostring(entry.desc or ''))
    end
  end

  local codeBadgeBox = rewardWindow:getChildById('codeBadgeBox')
  if codeBadgeBox then
    local targetLbl = codeBadgeBox:getChildById('targetCodeLabel')
    if targetLbl then
      targetLbl:setText('[ ' .. tostring(entry.code or '----') .. ' ]')
    end
  end

  local optionsPanel = rewardWindow:getChildById('optionsPanel')
  local options = type(entry.options) == 'table' and entry.options or {}
  if optionsPanel then
    for i = 1, 4 do
      local btn = optionsPanel:getChildById('optBtn' .. i)
      if btn then
        local codeVal = options[i] and tostring(options[i]) or ''
        btn.codeValue = codeVal
        btn:setText(codeVal ~= '' and ('Codigo de confirmacao: ' .. codeVal) or '')
        btn:setOn(false)
      end
    end
  end

  local bottomBar = rewardWindow:getChildById('bottomBar')
  if bottomBar then
    local pendingLbl = bottomBar:getChildById('pendingLabel')
    if pendingLbl then
      pendingLbl:setText(pendingCount > 1 and (pendingCount .. ' pendencias') or '1 pendencia')
    end
  end

  setFeedback(feedbackText or 'Clique no codigo acima e depois em Confirmar.', feedbackColor or '#93c5fd')
  updateButtonsState()

  rewardWindow:show()
  rewardWindow:raise()
  updateTimerDisplay()
  stopTicker()
  ensureTicker()
  updateTopButton()
end

local function handlePayload(data)
  if type(data) ~= 'table' then
    return
  end

  if data.pendingCount ~= nil then
    pendingCount = math.max(0, tonumber(data.pendingCount) or 0)
  end

  local action = tostring(data.action or '')
  if action == 'open' and type(data.entry) == 'table' then
    if pendingCount < 1 then
      pendingCount = 1
    end
    renderEntry(data.entry, 'Clique no codigo correspondente e confirme.', '#93c5fd')
  elseif action == 'retry' and type(data.entry) == 'table' then
    if pendingCount < 1 then
      pendingCount = 1
    end
    renderEntry(data.entry, data.error or 'Codigo incorreto! Tente novamente.', '#f87171')
  elseif action == 'close' then
    if not data.id or not currentEntry or tonumber(data.id) == tonumber(currentEntry.id) then
      hideWindow(true)
    else
      updateTopButton()
    end
  elseif action == 'sync' then
    if pendingCount <= 0 then
      hideWindow(true)
    else
      updateTopButton()
    end
  end
end

local function onExtendedOpcode(protocol, opcode, buffer)
  if opcode ~= OPCODE_REWARD_CONFIRM then
    return
  end
  local ok, data = pcall(json.decode, buffer)
  if not ok or type(data) ~= 'table' then
    return
  end
  handlePayload(utf8ToLatin1(data))
end

local function onGameStart()
  pendingCount = 0
  hideWindow(true)
  ensureWindowCreated()
  sendPayload({ action = 'hello' })
end

local function onGameEnd()
  pendingCount = 0
  hideWindow(true)
end

function selectOption(index)
  if not rewardWindow or isSubmitting then
    return
  end
  local optionsPanel = rewardWindow:getChildById('optionsPanel')
  local btn = optionsPanel and optionsPanel:getChildById('optBtn' .. tostring(index))
  if not btn or not btn.codeValue or btn.codeValue == '' then
    return
  end
  selectedCode = btn.codeValue
  setFeedback('Codigo [' .. selectedCode .. '] selecionado. Clique em Confirmar.', '#6ee7b7')
  updateButtonsState()
end

function confirmOption(index)
  selectOption(index)
  if selectedCode then
    confirmSelected()
  end
end

function confirmSelected()
  if not currentEntry or isSubmitting then
    return
  end
  if not selectedCode or selectedCode == '' then
    setFeedback('Selecione um dos codigos acima antes de confirmar.', '#fbbf24')
    return
  end

  isSubmitting = true
  updateButtonsState()
  setFeedback('Enviando confirmacao...', '#93c5fd')

  clearSubmitGuard()
  submitGuardEvent = scheduleEvent(function()
    submitGuardEvent = nil
    if isSubmitting then
      isSubmitting = false
      updateButtonsState()
    end
  end, 2000)

  if not sendPayload({ action = 'confirm', id = currentEntry.id, code = selectedCode }) then
    clearSubmitGuard()
    isSubmitting = false
    updateButtonsState()
    setFeedback('Sem conexao com o servidor. Tente novamente.', '#f87171')
  end
end

function dismiss()
  if currentEntry then
    sendPayload({ action = 'dismiss', id = currentEntry.id })
  end
  if rewardWindow then
    rewardWindow:hide()
  end
  updateTopButton()
end

function onTopButtonClick()
  if rewardWindow and rewardWindow:isVisible() then
    dismiss()
  else
    sendPayload({ action = 'open' })
  end
end

function init()
  ensureWindowCreated()
  ProtocolGame.registerExtendedOpcode(OPCODE_REWARD_CONFIRM, onExtendedOpcode)
  connect(g_game, {
    onGameStart = onGameStart,
    onGameEnd = onGameEnd
  })

  if modules and modules.client_topmenu and modules.client_topmenu.addRightGameToggleButton then
    local ok, btn = pcall(
      modules.client_topmenu.addRightGameToggleButton,
      'rewardConfirmButton',
      tr('Confirmacao Anti-AFK'),
      '/images/options/button_rewardconfirm',
      onTopButtonClick,
      false,
      13
    )
    if ok and btn then
      topMenuButton = btn
      topMenuButton:setOn(false)
      topMenuButton:hide()
    end
  end

  if g_game and g_game.isOnline() then
    onGameStart()
  end
end

function terminate()
  stopTicker()
  clearSubmitGuard()
  disconnect(g_game, {
    onGameStart = onGameStart,
    onGameEnd = onGameEnd
  })
  pcall(ProtocolGame.unregisterExtendedOpcode, OPCODE_REWARD_CONFIRM)

  if topMenuButton then
    topMenuButton:destroy()
    topMenuButton = nil
  end
  if rewardWindow then
    rewardWindow:destroy()
    rewardWindow = nil
  end
  currentEntry = nil
  selectedCode = nil
  pendingCount = 0
  deadlineMs = 0
  totalDurationMs = 0
  isSubmitting = false
end
