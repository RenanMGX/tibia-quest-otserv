Updater = {}

Updater.maxRetries = 5

local function normalizeCrc(crc)
  if type(crc) ~= "string" then
    crc = tostring(crc or "")
  end
  crc = crc:lower():gsub("%s+", "")
  if crc ~= "" and #crc < 8 and crc:match("^[0-9a-f]+$") then
    crc = string.rep("0", 8 - #crc) .. crc
  end
  return crc
end

local function encodeUrlPath(filePath)
  local clean = tostring(filePath or ""):gsub("^/+", "")
  return (clean:gsub("([^A-Za-z0-9_./~-])", function(ch)
    return string.format("%%%02X", string.byte(ch))
  end))
end

local function joinUrl(baseUrl, filePath)
  local b = tostring(baseUrl or ""):gsub("/+$", "")
  local f = encodeUrlPath(filePath)
  return b .. "/" .. f
end

local function isWebClient()
  return g_app.getOs() == "wasm" or g_resources.fileExists('/web_config.json')
end

local function extractOriginUrl(url)
  if type(url) ~= "string" then return nil end
  local origin = url:match("^(https?://[^/]+)")
  return origin
end

local function isLocalUrlHost(url)
  if type(url) ~= "string" then return true end
  local host = url:match("^https?://([^/:]+)")
  if not host then return true end
  host = host:lower()
  return host == "127.0.0.1" or host == "localhost" or host == "::1"
end

local function upgradeHttpToHttps(url)
  if type(url) ~= "string" then return url end
  if url:lower():sub(1, 7) == "http://" and not isLocalUrlHost(url) then
    return "https://" .. url:sub(8)
  end
  return url
end

local function applyHttpsNormalization(data, usedHttps)
  if type(data) ~= "table" or not usedHttps then return end
  if type(data.url) == "string" then
    data.url = upgradeHttpToHttps(data.url)
  end
  if type(data.downloadUrl) == "string" then
    data.downloadUrl = upgradeHttpToHttps(data.downloadUrl)
  end
end

local updaterWindow
local loadModulesFunction
local scheduledEvent
local httpOperationId = 0
local silentCheckOperationId = 0
local lastCheckAt = 0
local lastDownloadUrl = nil
local activeCheckOpts = nil
local fallbackBox = nil
local applyLogActive = false
local applyLogError = nil
local initialBootFinished = false

local function onLog(level, message, time)
  if applyLogActive then
    if level == LogError or level == LogFatal then
      if not applyLogError then
        applyLogError = tostring(message or "Erro de escrita durante a atualização.")
      end
    end
    return
  end
  if level == LogError then
    g_logger.setOnLog(nil)
    Updater.error(message)
  end
end

local function loadModules()
  if loadModulesFunction then
    local tmpLoadFunc = loadModulesFunction
    loadModulesFunction = nil
    tmpLoadFunc()
  end
end

function Updater.getDownloadUrl(overrideUrl)
  if type(overrideUrl) == "string" and #overrideUrl > 4 then
    return overrideUrl
  end
  if type(lastDownloadUrl) == "string" and #lastDownloadUrl > 4 then
    return lastDownloadUrl
  end
  if Services then
    local origin = extractOriginUrl(Services.website)
      or extractOriginUrl(Services.websites)
      or extractOriginUrl(Services.updater)
      or extractOriginUrl(Services.status)
    if origin then
      return origin .. "/?subtopic=downloads"
    end
  end
  if isWebClient() then
    return "/?subtopic=downloads"
  end
  return "http://localhost/?subtopic=downloads"
end

function Updater.openDownloadSite(overrideUrl)
  if g_platform and g_platform.openUrl then
    return g_platform.openUrl(Updater.getDownloadUrl(overrideUrl))
  end
  return false
end

function Updater.getLastCheckAt()
  return lastCheckAt
end

function Updater.isBusy()
  return updaterWindow ~= nil or fallbackBox ~= nil
end

local function closeUpdaterUiOnly()
  applyLogActive = false
  g_logger.setOnLog(nil)
  if httpOperationId ~= 0 then
    HTTP.cancel(httpOperationId)
    httpOperationId = 0
  end
  if scheduledEvent then
    removeEvent(scheduledEvent)
    scheduledEvent = nil
  end
  if updaterWindow then
    updaterWindow:destroy()
    updaterWindow = nil
  end
end

local function computeUpdatePlan(data, keepCurrentFiles)
  if type(data) ~= "table" then
    return nil, "Invalid data from updater api (not table)"
  end
  if type(data.downloadUrl) == "string" and #data.downloadUrl > 4 then
    lastDownloadUrl = data.downloadUrl
  end
  if type(data.error) == 'string' and data.error:len() > 0 then
    return nil, data.error
  end
  if not data.files or type(data.url) ~= 'string' or data.url:len() < 4 then
    return nil, "Invalid data from updater api: " .. json.encode(data, 2)
  end

  if data.keepFiles then
    keepCurrentFiles = true
  end

  local newFiles = false
  local finalFiles = {}
  local localFilesRaw = g_resources.filesChecksums()
  local localFiles = {}
  for k, v in pairs(localFilesRaw) do
    localFiles[k] = normalizeCrc(v)
  end

  local toUpdate = {}
  local toUpdateFiles = {}
  for file, _ in pairs(localFiles) do
    if keepCurrentFiles or string.find(file, "data/things") then
      table.insert(finalFiles, file)
    end
  end

  for file, rawChecksum in pairs(data.files) do
    local checksum = normalizeCrc(rawChecksum)
    table.insert(finalFiles, file)
    if not localFiles[file] or localFiles[file] ~= checksum then
      table.insert(toUpdate, { file, checksum })
      table.insert(toUpdateFiles, file)
      newFiles = true
    end
  end

  local binary = nil
  if type(data.binary) == "table" and type(data.binary.file) == "string" and data.binary.file:len() > 1 then
    local selfChecksum = normalizeCrc(g_resources.selfChecksum())
    local remoteBinChecksum = normalizeCrc(data.binary.checksum)
    if selfChecksum:len() > 0 and remoteBinChecksum:len() > 0 and selfChecksum ~= remoteBinChecksum then
      binary = data.binary.file
      table.insert(toUpdate, { binary, remoteBinChecksum })
    end
  end

  return {
    toUpdate = toUpdate,
    toUpdateFiles = toUpdateFiles,
    finalFiles = finalFiles,
    newFiles = newFiles,
    binary = binary
  }, nil
end

local function downloadFiles(url, files, index, retries, doneCallback)
  if not updaterWindow then return end
  local entry = files[index]
  if not entry then
    return doneCallback()
  end
  local file = entry[1]
  local file_checksum = normalizeCrc(entry[2])

  if retries > 0 then
    updaterWindow.downloadStatus:setText(tr("Downloading (%i retry):\n%s", retries, file))
  else
    updaterWindow.downloadStatus:setText(tr("Downloading:\n%s", file))
  end
  updaterWindow.downloadProgress:setPercent(0)
  updaterWindow.mainProgress:setPercent(math.floor(100 * index / #files))

  httpOperationId = HTTP.download(joinUrl(url, file), file,
    function(file, checksum, err)
      local gotChecksum = normalizeCrc(checksum)
      if not err and gotChecksum ~= file_checksum then
        err = "Invalid checksum of: " .. file .. ".\nShould be " .. file_checksum .. ", is: " .. gotChecksum
      end
      if err then
        if retries >= Updater.maxRetries then
          Updater.error("Can't download file: " .. file .. ".\nError: " .. err)
        else
          scheduledEvent = scheduleEvent(function()
            downloadFiles(url, files, index, retries + 1, doneCallback)
          end, 250)
        end
        return
      end
      downloadFiles(url, files, index + 1, 0, doneCallback)
    end,
    function(progress, speed)
      updaterWindow.downloadProgress:setPercent(progress)
      updaterWindow.downloadProgress:setText(speed .. " kbps")
    end)
end

local function finishUpToDate()
  local opts = activeCheckOpts
  activeCheckOpts = nil
  Updater.abort()
  if opts and type(opts.onUpToDate) == "function" then
    opts.onUpToDate()
  end
end

local function updateFiles(data, keepCurrentFiles)
  if not updaterWindow then return end

  local plan, planErr = computeUpdatePlan(data, keepCurrentFiles)
  if not plan then
    return Updater.error(planErr)
  end

  local toUpdate = plan.toUpdate
  local toUpdateFiles = plan.toUpdateFiles
  local newFiles = plan.newFiles
  local binary = plan.binary

  if #toUpdate == 0 then
    updaterWindow.mainProgress:setPercent(100)
    scheduledEvent = scheduleEvent(finishUpToDate, 20)
    return
  end

  local forceRestart = false
  local reloadModules = false
  local forceRestartPattern = { "init.lua", "corelib", "gamelib", "updater", "otmod" }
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

  updaterWindow.status:setText(tr("Updating %i files", #toUpdate))
  updaterWindow.mainProgress:setPercent(0)
  updaterWindow.downloadProgress:setPercent(0)
  updaterWindow.downloadProgress:show()
  updaterWindow.downloadStatus:show()
  updaterWindow.changeUrlButton:hide()

  downloadFiles(data["url"], toUpdate, 1, 0, function()
    updaterWindow.status:setText(tr("Updating client (may take few seconds)"))
    updaterWindow.mainProgress:setPercent(100)
    updaterWindow.downloadProgress:hide()
    updaterWindow.downloadStatus:hide()
    scheduledEvent = scheduleEvent(function()
      local restart = binary or initialBootFinished or (not loadModulesFunction and reloadModules) or forceRestart
      applyLogError = nil
      applyLogActive = true
      g_logger.setOnLog(onLog)

      if newFiles then
        local okFiles, errFiles = pcall(g_resources.updateFiles, toUpdateFiles, not restart)
        if not okFiles and not applyLogError then
          applyLogError = tostring(errFiles or "Falha ao gravar arquivos atualizados.")
        end
      end

      if not applyLogError and binary then
        local okBin, errBin = pcall(g_resources.updateExecutable, binary)
        if not okBin and not applyLogError then
          applyLogError = tostring(errBin or "Falha ao gravar o executável atualizado.")
        end
      end

      applyLogActive = false
      g_logger.setOnLog(nil)

      if applyLogError then
        Updater.error(applyLogError)
        return
      end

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
function Updater.init(loadModulesFunc)
  if isWebClient() then
    initialBootFinished = true
    if loadModulesFunc then
      loadModulesFunc()
    end
    return
  end
  loadModulesFunction = loadModulesFunc
  Updater.check()
end

function Updater.terminate()
  loadModulesFunction = nil
  activeCheckOpts = nil
  if silentCheckOperationId ~= 0 then
    HTTP.cancel(silentCheckOperationId)
    silentCheckOperationId = 0
  end
  if fallbackBox then
    fallbackBox:destroy()
    fallbackBox = nil
  end
  Updater.abort(true)
end

function Updater.abort(terminate)
  closeUpdaterUiOnly()
  loadModules()
  if not terminate and not initialBootFinished then
    initialBootFinished = true
    signalcall(g_app.onUpdateFinished, g_app)
  end
end

function Updater.check(args, opts)
  if updaterWindow then return false end
  if fallbackBox then
    fallbackBox:destroy()
    fallbackBox = nil
  end

  if isWebClient() then
    if opts and type(opts.onFailed) == "function" then
      opts.onFailed("O cliente Web requer recarregamento pelo navegador.", Updater.getDownloadUrl())
      return true
    end
    Updater.abort()
    return false
  end

  if not Services or type(Services.updater) ~= "string" or #Services.updater < 4 then
    if opts and type(opts.onFailed) == "function" then
      opts.onFailed("Serviço de atualização não configurado.", Updater.getDownloadUrl())
      return true
    end
    Updater.abort()
    return false
  end

  lastCheckAt = os.time()
  activeCheckOpts = opts
  g_logger.setOnLog(onLog)

  updaterWindow = g_ui.displayUI('updater')
  updaterWindow:show()
  updaterWindow:focus()
  updaterWindow:raise()

  local updateData = nil
  local function progressUpdater(value)
    removeEvent(scheduledEvent)
    scheduledEvent = nil
    if value == 100 then
      return Updater.error("Tempo limite excedido ao verificar atualizações.")
    end
    if updateData and (value > 60 or (not g_platform.isMobile() or not ALLOW_CUSTOM_SERVERS or not loadModulesFunction)) then
      return updateFiles(updateData)
    end
    scheduledEvent = scheduleEvent(function() progressUpdater(value + 1) end, 150)
    updaterWindow.mainProgress:setPercent(value)
  end
  progressUpdater(0)

  local triedHttpsFallback = false
  local function sendUpdaterCheck(reqUrl)
    local usedHttps = (reqUrl:lower():sub(1, 8) == "https://")
    httpOperationId = HTTP.postJSON(reqUrl, {
      engine = "redemption",
      version = APP_VERSION,
      build = g_app.getVersion(),
      os = g_app.getOs(),
      platform = g_window.getPlatformType(),
      args = args or {}
    }, function(data, err)
      if err then
        if not triedHttpsFallback and not usedHttps and not isLocalUrlHost(reqUrl) then
          triedHttpsFallback = true
          local httpsUrl = upgradeHttpToHttps(reqUrl)
          Services.updater = httpsUrl
          if Services.website then Services.website = upgradeHttpToHttps(Services.website) end
          if Services.websites then Services.websites = upgradeHttpToHttps(Services.websites) end
          sendUpdaterCheck(httpsUrl)
          return
        end
        return Updater.error(err)
      end
      applyHttpsNormalization(data, usedHttps)
      updateData = data
    end)
  end
  sendUpdaterCheck(Services.updater)
  return true
end

function Updater.checkUpdate(opts)
  return Updater.check(nil, opts)
end

function Updater.checkSilentIfNeeded(minIntervalSec)
  if isWebClient() or not g_app.hasUpdater() then return false end
  if updaterWindow or fallbackBox or silentCheckOperationId ~= 0 then return false end
  if g_game and g_game.isOnline and g_game.isOnline() then return false end
  if not Services or type(Services.updater) ~= "string" or #Services.updater < 4 then return false end

  local interval = tonumber(minIntervalSec) or 60
  if (os.time() - lastCheckAt) < interval then
    return false
  end

  lastCheckAt = os.time()
  local triedSilentHttps = false
  local function sendSilentCheck(reqUrl)
    local usedHttps = (reqUrl:lower():sub(1, 8) == "https://")
    silentCheckOperationId = HTTP.postJSON(reqUrl, {
      engine = "redemption",
      version = APP_VERSION,
      build = g_app.getVersion(),
      os = g_app.getOs(),
      platform = g_window.getPlatformType(),
      args = {}
    }, function(data, err)
      silentCheckOperationId = 0
      if err then
        if not triedSilentHttps and not usedHttps and not isLocalUrlHost(reqUrl) and not updaterWindow and not fallbackBox then
          triedSilentHttps = true
          local httpsUrl = upgradeHttpToHttps(reqUrl)
          Services.updater = httpsUrl
          if Services.website then Services.website = upgradeHttpToHttps(Services.website) end
          if Services.websites then Services.websites = upgradeHttpToHttps(Services.websites) end
          sendSilentCheck(httpsUrl)
        end
        return
      end
      if type(data) ~= "table" then
        return
      end
      applyHttpsNormalization(data, usedHttps)
      if type(data.downloadUrl) == "string" and #data.downloadUrl > 4 then
        lastDownloadUrl = data.downloadUrl
      end
      if updaterWindow or fallbackBox then return end
      if g_game and g_game.isOnline and g_game.isOnline() then return end
      if type(data.error) == "string" and #data.error > 0 then
        return
      end
      local plan = computeUpdatePlan(data)
      if plan and #plan.toUpdate > 0 then
        Updater.checkUpdate()
      end
    end)
  end
  sendSilentCheck(Services.updater)
  return true
end

function Updater.error(message)
  local opts = activeCheckOpts
  activeCheckOpts = nil
  if not updaterWindow then return end
  closeUpdaterUiOnly()

  if opts and type(opts.onFailed) == "function" then
    opts.onFailed(message, Updater.getDownloadUrl())
    return
  end

  local detail = tostring(message or "Erro desconhecido.")
  if #detail > 220 then
    detail = detail:sub(1, 217) .. "..."
  end

  local body = "Não foi possível concluir a atualização automática do cliente.\n\n"
    .. "Feche todas as janelas abertas do cliente e tente novamente,\n"
    .. "ou baixe a versão mais recente diretamente pelo site.\n\n"
    .. "Detalhes: " .. detail

  local function closeFallback()
    if fallbackBox then
      fallbackBox:destroy()
      fallbackBox = nil
    end
  end

  local buttons = {
    {
      text = "Fechar Cliente",
      callback = function()
        closeFallback()
        g_app.exit()
      end
    },
    {
      text = "Baixar no Site",
      callback = function()
        Updater.openDownloadSite()
      end
    },
    {
      text = "Tentar Novamente",
      callback = function()
        closeFallback()
        Updater.check()
      end
    }
  }

  if not initialBootFinished then
    table.insert(buttons, {
      text = "Continuar",
      callback = function()
        closeFallback()
        Updater.abort()
      end
    })
  end

  fallbackBox = displayGeneralBox("Atualização Automática", body, buttons, nil, function()
    closeFallback()
    Updater.abort()
  end)
end
