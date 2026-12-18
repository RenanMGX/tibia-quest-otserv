EnterGame = { }

-- private variables
local loadBox
local enterGame
local enterGameButton
local clientBox
local protocolLogin
local server = nil
local versionsFound = false

local customServerSelectorPanel
local serverSelectorPanel
local serverSelector
local clientVersionSelector
local serverHostTextEdit
local rememberPasswordBox
local protos = {"740", "760", "772", "792", "800", "810", "854", "860", "870", "910", "961", "1000", "1077", "1090", "1096", "1098", "1099", "1100", "1200", "1220"}

local checkedByUpdater = {}
local waitingForHttpResults = 0
local versionCheckCancel = nil

local function cancelPendingVersionCheck()
  if versionCheckCancel then
    local fn = versionCheckCancel
    versionCheckCancel = nil
    fn()
  end
end

-- private functions
local function onProtocolError(protocol, message, errorCode)
  if errorCode then
    return EnterGame.onError(message)
  end
  return EnterGame.onLoginError(message)
end

local function onSessionKey(protocol, sessionKey)
  G.sessionKey = sessionKey
end

local function onCharacterList(protocol, characters, account, otui)
  if rememberPasswordBox:isChecked() then
    local account = g_crypt.encrypt(G.account)
    local password = g_crypt.encrypt(G.password)

    g_settings.set('account', account)
    g_settings.set('password', password)
  else
    EnterGame.clearAccountFields()
  end

  for _, characterInfo in pairs(characters) do
    if characterInfo.previewState and characterInfo.previewState ~= PreviewState.Default then
      characterInfo.worldName = characterInfo.worldName .. ', Preview'
    end
  end

  if loadBox then
    loadBox:destroy()
    loadBox = nil
  end
    
  CharacterList.create(characters, account, otui)
  CharacterList.show()

  g_settings.save()
end

local function onUpdateNeeded(protocol, signature)
  return EnterGame.onError(tr('Your client needs updating, try redownloading it.'))
end

local function onProxyList(protocol, proxies)
  for _, proxy in ipairs(proxies) do
    g_proxy.addProxy(proxy["host"], proxy["port"], proxy["priority"])
  end
end

local function parseFeatures(features)
  for feature_id, value in pairs(features) do
      if value == "1" or value == "true" or value == true then
        g_game.enableFeature(feature_id)
      else
        g_game.disableFeature(feature_id)
      end
  end  
end

local function validateThings(things)
  local incorrectThings = ""
  local missingFiles = false
  local versionForMissingFiles = 0
  if things ~= nil then
    local thingsNode = {}
    for thingtype, thingdata in pairs(things) do
      thingsNode[thingtype] = thingdata[1]
      if not g_resources.fileExists("/things/" .. thingdata[1]) then
        incorrectThings = incorrectThings .. "Missing file: " .. thingdata[1] .. "\n"
        missingFiles = true
        versionForMissingFiles = thingdata[1]:split("/")[1]
      else
        local localChecksum = g_resources.fileChecksum("/things/" .. thingdata[1]):lower()
        if localChecksum ~= thingdata[2]:lower() and #thingdata[2] > 1 then
          if g_resources.isLoadedFromArchive() then -- ignore checksum if it's test/debug version
            incorrectThings = incorrectThings .. "Invalid checksum of file: " .. thingdata[1] .. " (is " .. localChecksum .. ", should be " .. thingdata[2]:lower() .. ")\n"
          end
        end
      end
    end
    g_settings.setNode("things", thingsNode)
  else
    g_settings.setNode("things", {})
  end
  if missingFiles then
    incorrectThings = incorrectThings .. "\nYou should open data/things and create directory " .. versionForMissingFiles .. 
    ".\nIn this directory (data/things/" .. versionForMissingFiles .. ") you should put missing\nfiles (Tibia.dat and Tibia.spr/Tibia.cwm) " ..
    "from correct Tibia version."
  end
  return incorrectThings
end

local function onTibia12HTTPResult(session, playdata)
  local characters = {}
  local worlds = {}
  local account = {
    status = 0,
    subStatus = 0,
    premDays = 0
  }
  if session["status"] ~= "active" then
    account.status = 1
  end
  if session["ispremium"] then
    account.subStatus = 1 -- premium
  end
  if session["premiumuntil"] > g_clock.seconds() then
    account.subStatus = math.floor((session["premiumuntil"] - g_clock.seconds()) / 86400)
  end
    
  local things = {
    data = {G.clientVersion .. "/Tibia.dat", ""},
    sprites = {G.clientVersion .. "/Tibia.cwm", ""},
  }

  local incorrectThings = validateThings(things)
  if #incorrectThings > 0 then
    things = {
      data = {G.clientVersion .. "/Tibia.dat", ""},
      sprites = {G.clientVersion .. "/Tibia.spr", ""},
    }  
    incorrectThings = validateThings(things)
  end
  
  if #incorrectThings > 0 then
    g_logger.error(incorrectThings)
    if Updater and not checkedByUpdater[G.clientVersion] then
      checkedByUpdater[G.clientVersion] = true
      return Updater.check({
        version = G.clientVersion,
        host = G.host
      })
    else
      return EnterGame.onError(incorrectThings)
    end
  end
  
  onSessionKey(nil, session["sessionkey"])
  
  for _, world in pairs(playdata["worlds"]) do
    worlds[world.id] = {
      name = world.name,
      port = world.externalportunprotected or world.externalportprotected or world.externaladdress,
      address = world.externaladdressunprotected or world.externaladdressprotected or world.externalport
    }
  end
  
  for _, character in pairs(playdata["characters"]) do
    local world = worlds[character.worldid]
    if world then
      table.insert(characters, {
        name = character.name,
        worldName = world.name,
        worldIp = world.address,
        worldPort = world.port
      })
    end
  end
  
  -- proxies
  if g_proxy then
    g_proxy.clear()
    if playdata["proxies"] then
      for i, proxy in ipairs(playdata["proxies"]) do
        g_proxy.addProxy(proxy["host"], tonumber(proxy["port"]), tonumber(proxy["priority"]))
      end
    end
  end
  
  g_game.setCustomProtocolVersion(0)
  g_game.chooseRsa(G.host)
  g_game.setClientVersion(G.clientVersion)
  g_game.setProtocolVersion(g_game.getClientProtocolVersion(G.clientVersion))
  g_game.setCustomOs(-1) -- disable
  if not g_game.getFeature(GameExtendedOpcode) then
    g_game.setCustomOs(5) -- set os to windows if opcodes are disabled
  end
  
  onCharacterList(nil, characters, account, nil)  
end

local function onHTTPResult(data, err)
  if waitingForHttpResults == 0 then
    return
  end
  
  waitingForHttpResults = waitingForHttpResults - 1
  if err and waitingForHttpResults > 0 then
    return -- ignore, wait for other requests
  end

  if err then
    return EnterGame.onError(err)
  end
  waitingForHttpResults = 0 
  if data['error'] and data['error']:len() > 0 then
    return EnterGame.onLoginError(data['error'])
  elseif data['errorMessage'] and data['errorMessage']:len() > 0 then
    return EnterGame.onLoginError(data['errorMessage'])
  end
  
  if type(data["session"]) == "table" and type(data["playdata"]) == "table" then
    return onTibia12HTTPResult(data["session"], data["playdata"])
  end  
  
  local characters = data["characters"]
  local account = data["account"]
  local session = data["session"]
 
  local version = data["version"]
  local things = data["things"]
  local customProtocol = data["customProtocol"]

  local features = data["features"]
  local settings = data["settings"]
  local rsa = data["rsa"]
  local proxies = data["proxies"]

  local incorrectThings = validateThings(things)
  if #incorrectThings > 0 then
    g_logger.info(incorrectThings)
    return EnterGame.onError(incorrectThings)
  end
  
  -- custom protocol
  g_game.setCustomProtocolVersion(0)
  if customProtocol ~= nil then
    customProtocol = tonumber(customProtocol)
    if customProtocol ~= nil and customProtocol > 0 then
      g_game.setCustomProtocolVersion(customProtocol)
    end
  end
  
  -- force player settings
  if settings ~= nil then
    for option, value in pairs(settings) do
      modules.client_options.setOption(option, value, true)
    end
  end
    
  -- version
  G.clientVersion = version
  g_game.setClientVersion(version)
  g_game.setProtocolVersion(g_game.getClientProtocolVersion(version))  
  g_game.setCustomOs(-1) -- disable
  
  if rsa ~= nil then
    g_game.setRsa(rsa)
  end

  if features ~= nil then
    parseFeatures(features)
  end

  if session ~= nil and session:len() > 0 then
    onSessionKey(nil, session)
  end
  
  -- proxies
  if g_proxy then
    g_proxy.clear()
    if proxies then
      for i, proxy in ipairs(proxies) do
        g_proxy.addProxy(proxy["host"], tonumber(proxy["port"]), tonumber(proxy["priority"]))
      end
    end
  end
  
  onCharacterList(nil, characters, account, nil)  
end


-- public functions
function EnterGame.init()
  if USE_NEW_ENERGAME then return end
  enterGame = g_ui.displayUI('entergame')
  
  serverSelectorPanel = enterGame:getChildById('serverSelectorPanel')
  customServerSelectorPanel = enterGame:getChildById('customServerSelectorPanel')
  
  serverSelector = serverSelectorPanel:getChildById('serverSelector')
  rememberPasswordBox = enterGame:getChildById('rememberPasswordBox')
  serverHostTextEdit = customServerSelectorPanel:getChildById('serverHostTextEdit')
  clientVersionSelector = customServerSelectorPanel:getChildById('clientVersionSelector')

  local versionLabel = enterGame:getChildById('clientAppVersionLabel')
  if versionLabel then
    local gameVer = (type(GAME_VERSION_STR) == 'string' and GAME_VERSION_STR:len() > 0) and GAME_VERSION_STR or '11.71'
    local appVer = (type(APP_VERSION_STR) == 'string' and APP_VERSION_STR:len() > 0) and APP_VERSION_STR or tostring(APP_VERSION or '1.0.0')
    versionLabel:setText('Jogo ' .. gameVer .. ' | Cliente v' .. appVer)
  end
  
  if Servers ~= nil then 
    for name,server in pairs(Servers) do
      serverSelector:addOption(name)
    end
  end
  if serverSelector:getOptionsCount() == 0 or ALLOW_CUSTOM_SERVERS then
    serverSelector:addOption(tr("Another"))    
  end  
  for i,proto in pairs(protos) do
    clientVersionSelector:addOption(proto)
  end

  if serverSelector:getOptionsCount() == 1 then
    enterGame:setHeight(enterGame:getHeight() - serverSelectorPanel:getHeight())
    serverSelectorPanel:setOn(false)
  end
  
  local account = g_crypt.decrypt(g_settings.get('account'))
  local password = g_crypt.decrypt(g_settings.get('password'))
  local server = g_settings.get('server')
  local host = g_settings.get('host')
  local clientVersion = g_settings.get('client-version')

  if serverSelector:isOption(server) then
    serverSelector:setCurrentOption(server, false)
    if Servers == nil or Servers[server] == nil then
      serverHostTextEdit:setText(host)
    end
    clientVersionSelector:setOption(clientVersion)
  else
    server = ""
    host = ""
  end
  
  enterGame:getChildById('accountPasswordTextEdit'):setText(password)
  enterGame:getChildById('accountNameTextEdit'):setText(account)
  rememberPasswordBox:setChecked(#account > 0)
    
  g_keyboard.bindKeyDown('Ctrl+G', EnterGame.openWindow)

  if g_game.isOnline() then
    return EnterGame.hide()
  end

  scheduleEvent(function()
    EnterGame.show()
  end, 100)
end

function EnterGame.terminate()
  if not enterGame then return end
  g_keyboard.unbindKeyDown('Ctrl+G')
  cancelPendingVersionCheck()
  
  enterGame:destroy()
  if loadBox then
    loadBox:destroy()
    loadBox = nil
  end
  if protocolLogin then
    protocolLogin:cancelLogin()
    protocolLogin = nil
  end
  EnterGame = nil
end

function EnterGame.show()
  if not enterGame then return end
  enterGame:show()
  enterGame:raise()
  enterGame:focus()
  enterGame:getChildById('accountNameTextEdit'):focus()
end

function EnterGame.hide()
  if not enterGame then return end
  enterGame:hide()
end

function EnterGame.openWindow()
  if g_game.isOnline() then
    CharacterList.show()
  elseif not g_game.isLogging() and not CharacterList.isVisible() then
    EnterGame.show()
  end
end

function EnterGame.clearAccountFields()
  enterGame:getChildById('accountNameTextEdit'):clearText()
  enterGame:getChildById('accountPasswordTextEdit'):clearText()
  enterGame:getChildById('accountTokenTextEdit'):clearText()
  enterGame:getChildById('accountNameTextEdit'):focus()
  g_settings.remove('account')
  g_settings.remove('password')
end

function EnterGame.onServerChange()
  server = serverSelector:getText()
  if server == tr("Another") then
    if not customServerSelectorPanel:isOn() then
      serverHostTextEdit:setText("")
      customServerSelectorPanel:setOn(true)  
      enterGame:setHeight(enterGame:getHeight() + customServerSelectorPanel:getHeight())
    end
  elseif customServerSelectorPanel:isOn() then
    enterGame:setHeight(enterGame:getHeight() - customServerSelectorPanel:getHeight())
    customServerSelectorPanel:setOn(false)
  end
  if Servers and Servers[server] ~= nil then
    if type(Servers[server]) == "table" then
      serverHostTextEdit:setText(Servers[server][1])
    else
      serverHostTextEdit:setText(Servers[server])
    end
  end
end

function EnterGame.verifyClientVersion(opts)
  opts = opts or {}
  local onAllowed = opts.onAllowed
  local onRestore = opts.onRestore
  local onError = opts.onError
  local onCheckComplete = opts.onCheckComplete

  if not Services or type(Services.updater) ~= 'string' or Services.updater:len() <= 4 then
    if onCheckComplete then
      onCheckComplete()
    end
    if onAllowed then
      onAllowed()
    end
    return nil
  end

  if not Updater and g_modules and g_modules.getModule("updater") then
    g_modules.ensureModuleLoaded("updater")
  end

  if not Updater or not Updater.verifyVersion or not Updater.startUpdate then
    if onCheckComplete then
      onCheckComplete()
    end
    if onError then
      onError('Modulo de atualizacao indisponivel. Baixe o cliente atualizado no site.')
    elseif onRestore then
      onRestore()
    end
    return nil
  end

  local cancelled = false
  local checkCancelFn = nil
  local box = nil
  local function cleanupBox()
    if box then
      box:destroy()
      box = nil
    end
  end

  if not opts.silent then
    box = displayCancelBox(tr('Please wait'), 'Verificando versao do cliente...')
    connect(box, {
      onCancel = function()
        cancelled = true
        box = nil
        if checkCancelFn then
          local fn = checkCancelFn
          checkCancelFn = nil
          fn()
        end
        if onCheckComplete then
          onCheckComplete()
        end
        if onRestore then
          onRestore()
        end
      end
    })
  end

  checkCancelFn = Updater.verifyVersion({
    source = opts.source or 'login',
    character = opts.character
  }, function(result)
    checkCancelFn = nil
    if cancelled then
      return
    end
    cleanupBox()
    if onCheckComplete then
      onCheckComplete()
    end

    if result.status == 'ok' then
      if onAllowed then
        onAllowed()
      end
      return
    end

    if result.status == 'outdated' then
      if g_resources and g_resources.isLoadedFromArchive and g_resources.isLoadedFromArchive() then
        Updater.startUpdate(result.data, onRestore)
      else
        local siteUrl = (result.plan and result.plan.downloadUrl) or (Services and Services.website or '')
        local msg = Updater.buildOutdatedMessage(result.plan and result.plan.remoteVersion, siteUrl)
        local errBox = displayErrorBox('Atualizacao Obrigatoria', msg)
        connect(errBox, {
          onOk = function()
            if siteUrl and siteUrl:len() > 4 and g_platform and g_platform.openUrl then
              g_platform.openUrl(siteUrl)
            end
            if onRestore then
              onRestore()
            end
          end
        })
      end
      return
    end

    if result.transient and opts.allowOnTransientError ~= false then
      g_logger.warning('Updater.verifyVersion transient failure, falling back to game server validation: ' .. tostring(result.error))
      if onAllowed then
        onAllowed()
      end
      return
    end

    if onError then
      onError(result.error or 'Nao foi possivel verificar a versao do cliente.')
    elseif onRestore then
      onRestore()
    end
  end)

  return function()
    if cancelled then
      return
    end
    cancelled = true
    cleanupBox()
    if checkCancelFn then
      local fn = checkCancelFn
      checkCancelFn = nil
      fn()
    end
  end
end

local function configureTcpLogin(hostStr, defaultVersion)
  if type(hostStr) ~= 'string' or hostStr:len() == 0 or hostStr:lower():find('http') ~= nil then
    return nil
  end
  local server_params = hostStr:split(':')
  local server_ip = server_params[1]
  local server_port = 7171
  local clientVer = tonumber(defaultVersion)
  if #server_params >= 2 then
    server_port = tonumber(server_params[2])
  end
  if #server_params >= 3 then
    clientVer = tonumber(server_params[3])
  end
  if type(server_ip) ~= 'string' or server_ip:len() <= 3 or not server_port or not clientVer then
    return nil
  end
  if clientVer == 1000 then
    clientVer = 1100
  end
  G.clientVersion = clientVer
  g_game.setClientVersion(clientVer)
  g_game.setProtocolVersion(g_game.getClientProtocolVersion(clientVer))
  g_game.setCustomProtocolVersion(0)
  g_game.setCustomOs(-1)
  g_game.chooseRsa(hostStr)
  if #server_params <= 3 and not g_game.getFeature(GameExtendedOpcode) then
    g_game.setCustomOs(2)
  end
  for i = 4, #server_params do
    local feat = tonumber(server_params[i])
    if feat then
      g_game.enableFeature(feat)
    end
  end
  if g_proxy then
    g_proxy.clear()
  end
  return server_ip, server_port
end

function EnterGame.refreshLoginSession(opts)
  opts = opts or {}
  local onSuccess = opts.onSuccess
  local onError = opts.onError

  if not G or type(G.account) ~= 'string' or G.account:len() == 0
     or type(G.password) ~= 'string' or G.password:len() == 0
     or type(G.host) ~= 'string' or G.host:len() == 0 then
    local ev = scheduleEvent(function()
      if onError then
        onError('Sessao expirada. Faca login novamente.', false)
      end
    end, 0)
    return function()
      removeEvent(ev)
    end
  end

  local server_ip, server_port = configureTcpLogin(G.host, G.clientVersion)
  if not server_ip or not modules.game_things.isLoaded() then
    local ev = scheduleEvent(function()
      if onError then
        onError('Nao foi possivel renovar a sessao de login.', false)
      end
    end, 0)
    return function()
      removeEvent(ev)
    end
  end

  local cancelled = false
  local refreshProto = ProtocolLogin.create()

  refreshProto.onLoginError = function(protocol, message, errorCode)
    if cancelled then return end
    if onError then
      onError(message, errorCode)
    end
  end
  refreshProto.onSessionKey = function(protocol, sessionKey)
    if cancelled then return end
    G.sessionKey = sessionKey
  end
  refreshProto.onProxyList = onProxyList
  refreshProto.onUpdateNeeded = function(protocol, signature)
    if cancelled then return end
    if onError then
      onError(tr('Your client needs updating, try redownloading it.'), false)
    end
  end
  refreshProto.onCharacterList = function(protocol, characters, account, otui)
    if cancelled then return end
    G.characters = characters
    G.characterAccount = account
    if onSuccess then
      onSuccess()
    end
  end

  g_logger.info('Refreshing login session on: ' .. server_ip .. ':' .. server_port)
  refreshProto:login(server_ip, server_port, G.account, G.password, G.authenticatorToken, G.stayLogged)

  return function()
    if cancelled then return end
    cancelled = true
    if refreshProto then
      refreshProto:cancelLogin()
      refreshProto = nil
    end
  end
end

function EnterGame.doLogin(account, password, token, host)
  if g_game.isOnline() then
    local errorBox = displayErrorBox(tr('Login Error'), tr('Cannot login while already in game.'))
    connect(errorBox, { onOk = EnterGame.show })
    return
  end

  if loadBox or versionCheckCancel then
    return
  end

  local loginAccount = account or enterGame:getChildById('accountNameTextEdit'):getText()
  local loginPassword = password or enterGame:getChildById('accountPasswordTextEdit'):getText()
  local loginToken = token or enterGame:getChildById('accountTokenTextEdit'):getText()
  local loginServer = serverSelector:getText():trim()
  local loginHost = host or serverHostTextEdit:getText()
  local loginClientVersion = tonumber(clientVersionSelector:getText())

  local function proceedLogin()
    G.account = loginAccount
    G.password = loginPassword
    G.authenticatorToken = loginToken
    G.stayLogged = true
    G.server = loginServer
    G.host = loginHost
    G.clientVersion = loginClientVersion

    if not rememberPasswordBox:isChecked() then
      g_settings.set('account', G.account)
      g_settings.set('password', G.password)
    end
    g_settings.set('host', G.host)
    g_settings.set('server', G.server)
    g_settings.set('client-version', G.clientVersion)
    g_settings.save()

    local server_params = G.host:split(":")
    if G.host:lower():find("http") ~= nil then
      if #server_params >= 4 then
        G.host = server_params[1] .. ":" .. server_params[2] .. ":" .. server_params[3]
        G.clientVersion = tonumber(server_params[4])
      elseif #server_params >= 3 then
        if tostring(tonumber(server_params[3])) == server_params[3] then
          G.host = server_params[1] .. ":" .. server_params[2]
          G.clientVersion = tonumber(server_params[3])
        end
      end
      return EnterGame.doLoginHttp()
    end

    local server_ip, server_port = configureTcpLogin(G.host, G.clientVersion)
    if not server_ip then
      return EnterGame.onError("Invalid server, it should be in format IP:PORT or it should be http url to login script")
    end

    local things = {
      data = {G.clientVersion .. "/Tibia.dat", ""},
      sprites = {G.clientVersion .. "/Tibia.cwm", ""},
    }

    local incorrectThings = validateThings(things)
    if #incorrectThings > 0 then
      things = {
        data = {G.clientVersion .. "/Tibia.dat", ""},
        sprites = {G.clientVersion .. "/Tibia.spr", ""},
      }
      incorrectThings = validateThings(things)
    end
    if #incorrectThings > 0 then
      g_logger.error(incorrectThings)
      if Updater and not checkedByUpdater[G.clientVersion] then
        checkedByUpdater[G.clientVersion] = true
        return Updater.check({
          version = G.clientVersion,
          host = G.host
        }, EnterGame.show)
      else
        return EnterGame.onError(incorrectThings)
      end
    end

    protocolLogin = ProtocolLogin.create()
    protocolLogin.onLoginError = onProtocolError
    protocolLogin.onSessionKey = onSessionKey
    protocolLogin.onCharacterList = onCharacterList
    protocolLogin.onUpdateNeeded = onUpdateNeeded
    protocolLogin.onProxyList = onProxyList

    EnterGame.hide()
    loadBox = displayCancelBox(tr('Please wait'), tr('Connecting to login server...'))
    connect(loadBox, { onCancel = function(msgbox)
                                    loadBox = nil
                                    protocolLogin:cancelLogin()
                                    EnterGame.show()
                                  end })

    if modules.game_things.isLoaded() then
      g_logger.info("Connecting to: " .. server_ip .. ":" .. server_port)
      protocolLogin:login(server_ip, server_port, G.account, G.password, G.authenticatorToken, G.stayLogged)
    else
      loadBox:destroy()
      loadBox = nil
      EnterGame.show()
    end
  end

  if Services and type(Services.updater) == 'string' and Services.updater:len() > 4 then
    EnterGame.hide()
    versionCheckCancel = EnterGame.verifyClientVersion({
      source = 'entergame',
      onCheckComplete = function()
        versionCheckCancel = nil
      end,
      onAllowed = proceedLogin,
      onRestore = EnterGame.show,
      onError = EnterGame.onError
    })
    return
  end

  proceedLogin()
end

function EnterGame.doLoginHttp()
  if G.host == nil or G.host:len() < 10 then
    return EnterGame.onError("Invalid server url: " .. G.host)    
  end

  loadBox = displayCancelBox(tr('Please wait'), tr('Connecting to login server...'))
  connect(loadBox, { onCancel = function(msgbox)
                                  loadBox = nil
                                  EnterGame.show()
                                end })                                
                              
  local data = {
    type = "login",
    account = G.account,
    accountname = G.account,
    email = G.account,
    password = G.password,
    accountpassword = G.password,
    token = G.authenticatorToken,
    version = APP_VERSION,
    uid = G.UUID,
    stayloggedin = true
  }
  
  local server = serverSelector:getText()
  if Servers and Servers[server] ~= nil then
    if type(Servers[server]) == "table" then
      local urls = Servers[server]      
      waitingForHttpResults = #urls
      for _, url in ipairs(urls) do
        HTTP.postJSON(url, data, onHTTPResult)
      end
    else
      waitingForHttpResults = 1
      HTTP.postJSON(G.host, data, onHTTPResult)    
    end
  end
  EnterGame.hide()
end

function EnterGame.onError(err)
  if loadBox then
    loadBox:destroy()
    loadBox = nil
  end
  local errorBox = displayErrorBox(tr('Login Error'), err)
  errorBox.onOk = EnterGame.show
end

function EnterGame.onLoginError(err)
  if loadBox then
    loadBox:destroy()
    loadBox = nil
  end
  local errorBox = displayErrorBox(tr('Login Error'), err)
  errorBox.onOk = EnterGame.show
  if err:lower():find("invalid") or err:lower():find("not correct") or err:lower():find("or password") then
    EnterGame.clearAccountFields()
  end
end
