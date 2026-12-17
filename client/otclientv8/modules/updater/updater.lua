Updater = { }

Updater.maxRetries = 5

local updaterWindow
local loadModulesFunction
local scheduledEvent
local httpOperationId = 0
local prevHttpTimeout = nil
local pendingRemoteVersion = nil
local pendingDownloadUrl = nil
local updateNeeded = false
local checkCompleted = false
local abortCallback = nil

local function getCurrentVersionStr()
  if type(APP_VERSION_STR) == 'string' and APP_VERSION_STR:len() > 0 then
    return APP_VERSION_STR
  end
  return tostring(APP_VERSION or '1.0.0')
end

local function getDownloadSiteUrl(overrideUrl)
  if type(overrideUrl) == 'string' and overrideUrl:len() > 4 then
    return overrideUrl
  end
  if type(pendingDownloadUrl) == 'string' and pendingDownloadUrl:len() > 4 then
    return pendingDownloadUrl
  end
  if Services and type(Services.website) == 'string' and Services.website:len() > 4 then
    return Services.website
  end
  return ''
end

local function normalizePath(path)
  if type(path) ~= "string" then return "" end
  if path:sub(1, 1) ~= "/" then
    return "/" .. path
  end
  return path
end

local function restoreHttpTimeout()
  if prevHttpTimeout ~= nil and HTTP then
    HTTP.timeout = prevHttpTimeout
    prevHttpTimeout = nil
  end
end

local function clearUpdateRequired()
  if G then
    G.clientUpdateRequired = false
    G.clientRequiredVersion = nil
    G.clientDownloadUrl = nil
  end
end

local function markUpdateRequired()
  if not updateNeeded then return end
  G = G or {}
  G.clientUpdateRequired = true
  G.clientRequiredVersion = pendingRemoteVersion
  G.clientDownloadUrl = getDownloadSiteUrl()
end

local function evaluateUpdateData(data, keepCurrentFiles)
  if type(data) ~= "table" then
    return nil, "Resposta invalida do servidor de atualizacao."
  end
  if type(data["error"]) == 'string' and data["error"]:len() > 0 then
    return nil, data["error"]
  end
  if type(data["files"]) ~= "table" or type(data["url"]) ~= 'string' or data["url"]:len() < 4 then
    return nil, "Dados incompletos do servidor de atualizacao."
  end
  if data["keepFiles"] then
    keepCurrentFiles = true
  end

  local remoteVersion = nil
  if type(data["appVersion"]) == "string" and data["appVersion"]:len() > 0 then
    remoteVersion = data["appVersion"]
  end

  local downloadUrl = nil
  if type(data["downloadUrl"]) == "string" and data["downloadUrl"]:len() > 4 then
    downloadUrl = data["downloadUrl"]
  end

  local remoteCode = tonumber(data["appVersionCode"]) or 0
  local localCode = tonumber(APP_VERSION) or 0
  local versionOutdated = remoteCode > localCode

  local isArchive = g_resources and g_resources.isLoadedFromArchive and g_resources.isLoadedFromArchive()
  local toUpdate = {}
  local finalFiles = {}
  local finalFilesSet = {}
  local newFiles = false
  local binary = nil

  if isArchive then
    local function addFinalFile(path)
      if not finalFilesSet[path] then
        finalFilesSet[path] = true
        table.insert(finalFiles, path)
      end
    end

    local localFilesRaw = g_resources.filesChecksums()
    local localFiles = {}
    for file, checksum in pairs(localFilesRaw) do
      localFiles[normalizePath(file)] = tostring(checksum or ''):lower()
    end

    -- keep all files or files from data/things
    for file, _ in pairs(localFiles) do
      if keepCurrentFiles or string.find(file, "data/things") then
        addFinalFile(file)
      end
    end

    -- update files
    for file, checksum in pairs(data["files"]) do
      local normFile = normalizePath(file)
      local remoteChecksum = tostring(checksum or ''):lower()
      addFinalFile(normFile)
      if not localFiles[normFile] or localFiles[normFile] ~= remoteChecksum then
        table.insert(toUpdate, {normFile, remoteChecksum})
        newFiles = true
      end
    end

    -- update binary
    if type(data["binary"]) == "table" and type(data["binary"]["file"]) == "string" and data["binary"]["file"]:len() > 1 then
      local selfChecksum = tostring(g_resources.selfChecksum() or ''):lower()
      local remoteBinChecksum = tostring(data["binary"]["checksum"] or ''):lower()
      if selfChecksum:len() > 0 and remoteBinChecksum:len() > 0 and selfChecksum ~= remoteBinChecksum then
        binary = normalizePath(data["binary"]["file"])
        table.insert(toUpdate, {binary, remoteBinChecksum})
      end
    end
  end

  return {
    data = data,
    remoteVersion = remoteVersion,
    remoteCode = remoteCode,
    downloadUrl = downloadUrl,
    versionOutdated = versionOutdated,
    isArchive = isArchive,
    toUpdate = toUpdate,
    finalFiles = finalFiles,
    newFiles = newFiles,
    binary = binary,
    needsUpdate = versionOutdated or (#toUpdate > 0)
  }, nil
end

local function onLog(level, message, time)
  if level == LogError then
    Updater.error(message)
    g_logger.setOnLog(nil)
  end
end

local function initAppWindow()
  if g_resources.getLayout() == "mobile" then
    g_window.setMinimumSize({ width = 640, height = 360 })
  else
    g_window.setMinimumSize({ width = 800, height = 640 })
  end

  -- window size
  local size = { width = 1024, height = 600 }
  size = g_settings.getSize('window-size', size)
  g_window.resize(size)

  -- window position, default is the screen center
  local displaySize = g_window.getDisplaySize()
  local defaultPos = { x = (displaySize.width - size.width)/2,
                       y = (displaySize.height - size.height)/2 }
  local pos = g_settings.getPoint('window-pos', defaultPos)
  pos.x = math.max(pos.x, 0)
  pos.y = math.max(pos.y, 0)
  g_window.move(pos)

  -- window maximized?
  local maximized = g_settings.getBoolean('window-maximized', false)
  if maximized then g_window.maximize() end

  local title = g_app.getName()
  local gameVer = type(GAME_VERSION_STR) == 'string' and GAME_VERSION_STR:len() > 0 and GAME_VERSION_STR or ''
  local appVer = getCurrentVersionStr()
  if gameVer:len() > 0 then
    title = title .. ' (Tibia ' .. gameVer .. ' | Cliente v' .. appVer .. ')'
  else
    title = title .. ' (Cliente v' .. appVer .. ')'
  end
  g_window.setTitle(title)
  g_window.setIcon('/images/clienticon')

  if g_app.isMobile() then
    scheduleEvent(function()
      g_app.scale(5.0)
    end, 10)
  end
end

local function loadModules()
  restoreHttpTimeout()
  if loadModulesFunction then
    local tmpLoadFunc = loadModulesFunction
    loadModulesFunction = nil
    tmpLoadFunc()
  end
end

local function downloadFiles(url, files, index, retries, doneCallback)
  if not updaterWindow then return end
  local entry = files[index]
  if not entry then -- finished
    return doneCallback()
  end
  local file = entry[1]
  local file_checksum = tostring(entry[2] or ''):lower()

  if retries > 0 then
    updaterWindow.downloadStatus:setText(string.format("Baixando (tentativa %i):\n%s", retries, file))
  else
    updaterWindow.downloadStatus:setText(string.format("Baixando:\n%s", file))
  end
  updaterWindow.downloadProgress:setPercent(0)
  updaterWindow.mainProgress:setPercent(math.floor(100 * (index - 1) / #files))

  local downloadUrl = url
  if downloadUrl:sub(-1) == "/" and file:sub(1, 1) == "/" then
    downloadUrl = downloadUrl:sub(1, -2) .. file
  elseif downloadUrl:sub(-1) ~= "/" and file:sub(1, 1) ~= "/" then
    downloadUrl = downloadUrl .. "/" .. file
  else
    downloadUrl = downloadUrl .. file
  end

  httpOperationId = HTTP.download(downloadUrl, file,
    function (downloadedFile, checksum, err)
      local gotChecksum = tostring(checksum or ''):lower()
      if not err and gotChecksum ~= file_checksum then
        err = "Checksum invalido em: " .. file .. " (esperado " .. file_checksum .. ", recebido " .. gotChecksum .. ")"
      end
      if err then
        if retries >= Updater.maxRetries then
          Updater.error("Nao foi possivel baixar o arquivo: " .. file .. ".\nErro: " .. tostring(err))
        else
          scheduledEvent = scheduleEvent(function()
            downloadFiles(url, files, index, retries + 1, doneCallback)
          end, 400)
        end
        return
      end
      downloadFiles(url, files, index + 1, 0, doneCallback)
    end,
    function (progress, speed)
      if updaterWindow then
        updaterWindow.downloadProgress:setPercent(progress)
        updaterWindow.downloadProgress:setText(tostring(speed) .. " kbps")
      end
    end)
end

local function openUpdaterWindow()
  updaterWindow = g_ui.displayUI('updater')
  updaterWindow:show()
  updaterWindow:focus()
  updaterWindow:raise()

  local versionLabel = updaterWindow:getChildById('versionLabel')
  if versionLabel then
    local gameVer = type(GAME_VERSION_STR) == 'string' and GAME_VERSION_STR:len() > 0 and GAME_VERSION_STR or '11.71'
    versionLabel:setText('Jogo ' .. gameVer .. ' | Cliente v' .. getCurrentVersionStr())
  end
end

local function updateFiles(data, keepCurrentFiles)
  if not updaterWindow then return end

  local plan, evalErr = evaluateUpdateData(data, keepCurrentFiles)
  if not plan then
    return Updater.error(evalErr)
  end

  checkCompleted = true
  if plan.remoteVersion then
    pendingRemoteVersion = plan.remoteVersion
  end
  if plan.downloadUrl then
    pendingDownloadUrl = plan.downloadUrl
  end
  if plan.versionOutdated then
    updateNeeded = true
  end

  local toUpdate = plan.toUpdate
  if #toUpdate == 0 then -- nothing to update
    if plan.versionOutdated then
      updateNeeded = true
      return Updater.error("Nova versao obrigatoria disponivel (v" .. tostring(plan.remoteVersion or plan.remoteCode) .. "), mas nenhum arquivo de atualizacao foi encontrado.")
    end
    updateNeeded = false
    clearUpdateRequired()
    updaterWindow.status:setText("Cliente atualizado (v" .. getCurrentVersionStr() .. ")")
    updaterWindow.mainProgress:setPercent(100)
    scheduledEvent = scheduleEvent(Updater.abort, 150)
    return
  end

  updateNeeded = true

  -- update of some files require full client restart
  local forceRestart = false
  local reloadModules = false
  local forceRestartPattern = {"init.lua", "corelib", "updater", "otmod"}
  for _, file in ipairs(toUpdate) do
    for __, pattern in ipairs(forceRestartPattern) do
      if string.find(file[1], pattern) then
        forceRestart = true
      end
      if not string.find(file[1], "data/things") then
        reloadModules = true
      end
    end
  end

  local statusMsg
  if pendingRemoteVersion and pendingRemoteVersion ~= getCurrentVersionStr() then
    statusMsg = string.format("Atualizando v%s -> v%s (%i arquivos)", getCurrentVersionStr(), pendingRemoteVersion, #toUpdate)
  else
    statusMsg = string.format("Atualizando %i arquivos...", #toUpdate)
  end
  updaterWindow.status:setText(statusMsg)
  updaterWindow.mainProgress:setPercent(0)
  updaterWindow.downloadProgress:setPercent(0)
  updaterWindow.downloadProgress:show()
  updaterWindow.downloadStatus:show()
  updaterWindow.changeUrlButton:hide()

  if HTTP and prevHttpTimeout == nil then
    prevHttpTimeout = HTTP.timeout
    HTTP.timeout = 30
  end

  downloadFiles(data["url"], toUpdate, 1, 0, function()
    updaterWindow.status:setText("Aplicando atualizacao (pode levar alguns segundos)...")
    updaterWindow.mainProgress:setPercent(100)
    updaterWindow.downloadProgress:hide()
    updaterWindow.downloadStatus:hide()
    scheduledEvent = scheduleEvent(function()
      local restart = plan.binary or (not loadModulesFunction) or forceRestart
      if plan.newFiles then
        g_resources.updateData(plan.finalFiles, not restart)
      end
      if plan.binary then
        g_resources.updateExecutable(plan.binary)
      end
      updateNeeded = false
      clearUpdateRequired()
      restoreHttpTimeout()
      if restart then
        g_app.restart()
      else
        if reloadModules then
          g_modules.reloadModules()
        end
        Updater.abort()
      end
    end, 100)
  end)
end

-- public functions
function Updater.isEnabled()
  return Services and type(Services.updater) == 'string' and Services.updater:len() > 4
end

function Updater.buildOutdatedMessage(requiredVersion, downloadUrl)
  local reqVer = (type(requiredVersion) == 'string' and requiredVersion:len() > 0) and ('v' .. requiredVersion) or 'mais recente'
  local siteUrl = getDownloadSiteUrl(downloadUrl)
  local msg = 'Seu cliente esta desatualizado e nao e possivel logar sem atualizar.\n\n'
    .. 'Versao obrigatoria do cliente: ' .. reqVer .. '\n'
    .. 'Versao atual instalada: v' .. getCurrentVersionStr() .. '\n\n'
    .. 'Por favor, baixe a nova versao no site'
  if siteUrl:len() > 0 then
    msg = msg .. ':\n' .. siteUrl
  else
    msg = msg .. '.'
  end
  return msg
end

function Updater.verifyVersion(args, callback)
  if type(callback) ~= 'function' then
    return nil
  end
  if not Updater.isEnabled() then
    local ev = scheduleEvent(function()
      callback({ status = 'ok' })
    end, 0)
    return function()
      removeEvent(ev)
    end
  end

  local cancelled = false
  local opId = 0
  local failEvent = nil
  local retryEvent = nil
  local maxAttempts = 3

  local payload = {
    version = APP_VERSION,
    versionStr = getCurrentVersionStr(),
    build = g_app.getVersion(),
    os = g_app.getOs(),
    platform = g_window.getPlatformType(),
    args = args or {}
  }

  local function sendAttempt(attempt)
    if cancelled then
      return
    end

    local oldTimeout = HTTP and HTTP.timeout or nil
    if HTTP then
      HTTP.timeout = 8
    end
    local ok, postResult = pcall(HTTP.postJSON, Services.updater, payload, function(data, err)
      opId = 0
      if cancelled then
        return
      end

      local errMsg = nil
      if err then
        errMsg = "Nao foi possivel verificar se o cliente esta atualizado.\n\nErro: " .. tostring(err)
      else
        local plan, evalErr = evaluateUpdateData(data)
        if not plan then
          errMsg = evalErr
        else
          if plan.needsUpdate then
            G = G or {}
            G.clientUpdateRequired = true
            G.clientRequiredVersion = plan.remoteVersion
            G.clientDownloadUrl = getDownloadSiteUrl(plan.downloadUrl)
            return callback({
              status = 'outdated',
              data = data,
              plan = plan
            })
          end

          clearUpdateRequired()
          return callback({
            status = 'ok',
            data = data,
            plan = plan
          })
        end
      end

      if attempt < maxAttempts then
        retryEvent = scheduleEvent(function()
          retryEvent = nil
          sendAttempt(attempt + 1)
        end, 800)
        return
      end

      return callback({
        status = 'error',
        transient = true,
        error = errMsg
      })
    end)
    if HTTP and oldTimeout ~= nil then
      HTTP.timeout = oldTimeout
    end

    if ok then
      opId = postResult
    else
      if attempt < maxAttempts then
        retryEvent = scheduleEvent(function()
          retryEvent = nil
          sendAttempt(attempt + 1)
        end, 800)
        return
      end
      failEvent = scheduleEvent(function()
        if not cancelled then
          callback({
            status = 'error',
            transient = true,
            error = "Nao foi possivel verificar a versao do cliente: " .. tostring(postResult)
          })
        end
      end, 0)
    end
  end

  sendAttempt(1)

  return function()
    cancelled = true
    if failEvent then
      removeEvent(failEvent)
      failEvent = nil
    end
    if retryEvent then
      removeEvent(retryEvent)
      retryEvent = nil
    end
    if opId and opId ~= 0 and HTTP then
      HTTP.cancel(opId)
      opId = 0
    end
  end
end

function Updater.startUpdate(prefetchedData, onAbortCallback)
  if type(prefetchedData) ~= "table" then
    return Updater.check(nil, onAbortCallback)
  end
  if updaterWindow then
    if onAbortCallback then
      abortCallback = onAbortCallback
    end
    updaterWindow:show()
    updaterWindow:focus()
    updaterWindow:raise()
    return
  end

  abortCallback = onAbortCallback
  updateNeeded = false
  checkCompleted = false
  pendingRemoteVersion = nil
  pendingDownloadUrl = nil

  openUpdaterWindow()
  updateFiles(prefetchedData)
end

function Updater.init(loadModulesFunc)
  g_logger.setOnLog(onLog)
  loadModulesFunction = loadModulesFunc
  initAppWindow()
  Updater.check()
end

function Updater.terminate()
  loadModulesFunction = nil
  abortCallback = nil
  Updater.abort()
end

function Updater.onCancelClick()
  markUpdateRequired()
  Updater.abort()
end

function Updater.abort()
  g_logger.setOnLog(nil)
  if httpOperationId and httpOperationId ~= 0 then
    HTTP.cancel(httpOperationId)
    httpOperationId = 0
  end
  removeEvent(scheduledEvent)
  scheduledEvent = nil
  updateNeeded = false
  checkCompleted = false
  pendingRemoteVersion = nil
  pendingDownloadUrl = nil
  restoreHttpTimeout()
  if updaterWindow then
    updaterWindow:destroy()
    updaterWindow = nil
  end
  local cb = abortCallback
  abortCallback = nil
  loadModules()
  if cb then
    cb()
  end
end

function Updater.check(args, onAbortCallback)
  if updaterWindow then
    if onAbortCallback then
      abortCallback = onAbortCallback
    end
    updaterWindow:show()
    updaterWindow:focus()
    updaterWindow:raise()
    return
  end

  abortCallback = onAbortCallback
  updateNeeded = false
  checkCompleted = false
  pendingRemoteVersion = nil
  pendingDownloadUrl = nil

  openUpdaterWindow()

  local updateData = nil
  local function progressUpdater(value)
    removeEvent(scheduledEvent)
    if not updaterWindow then return end
    if value == 100 then
      return Updater.error("Tempo limite esgotado ao verificar atualizacoes.")
    end
    if updateData and (value > 60 or (not g_app.isMobile() or not ALLOW_CUSTOM_SERVERS or not loadModulesFunction)) then
      return updateFiles(updateData)
    end
    scheduledEvent = scheduleEvent(function() progressUpdater(value + 1) end, 160)
    updaterWindow.mainProgress:setPercent(value)
  end
  progressUpdater(0)

  if HTTP and prevHttpTimeout == nil then
    prevHttpTimeout = HTTP.timeout
    HTTP.timeout = 12
  end

  local function sendCheck(attempt)
    if not updaterWindow then return end
    httpOperationId = HTTP.postJSON(Services.updater, {
      version = APP_VERSION,
      versionStr = getCurrentVersionStr(),
      build = g_app.getVersion(),
      os = g_app.getOs(),
      platform = g_window.getPlatformType(),
      args = args or {}
    }, function(data, err)
      httpOperationId = 0
      if not updaterWindow then return end
      if err then
        if attempt < 2 then
          scheduleEvent(function()
            sendCheck(attempt + 1)
          end, 800)
          return
        end
        return Updater.error("Falha ao conectar no servidor de atualizacao: " .. tostring(err))
      end
      updateData = data
    end)
  end
  sendCheck(1)
end

function Updater.error(message)
  removeEvent(scheduledEvent)
  scheduledEvent = nil
  if httpOperationId and httpOperationId ~= 0 and HTTP then
    HTTP.cancel(httpOperationId)
    httpOperationId = 0
  end
  restoreHttpTimeout()
  if updateNeeded then
    markUpdateRequired()
  end
  if not updaterWindow then return end

  local isConfirmedUpdate = updateNeeded
  local siteUrl = getDownloadSiteUrl()
  local fullMsg = "Nao foi possivel atualizar o cliente automaticamente.\n\n"
    .. tostring(message) .. "\n\n"
    .. "Se houver uma nova versao obrigatoria, baixe o cliente atualizado no site"
  if siteUrl:len() > 0 then
    fullMsg = fullMsg .. ":\n" .. siteUrl
  else
    fullMsg = fullMsg .. "."
  end

  local errBox = displayErrorBox("Erro na Atualizacao", fullMsg)
  errBox.onOk = function()
    if isConfirmedUpdate and siteUrl:len() > 0 and g_platform and g_platform.openUrl then
      g_platform.openUrl(siteUrl)
    end
    Updater.abort()
  end
end

function Updater.changeUrl()
  removeEvent(scheduledEvent)
  modules.client_textedit.edit(Services.updater, {title="URL do Atualizador", width=300}, function(newUrl)
    if updaterWindow and newUrl:len() > 4 then
      Services.updater = newUrl
    end
    if updaterWindow then
      updaterWindow:destroy()
      updaterWindow = nil
    end
    Updater.check(nil, abortCallback)
  end)
end
