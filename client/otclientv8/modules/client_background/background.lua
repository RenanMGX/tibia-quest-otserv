-- private variables
local background
local clientVersionLabel

-- public functions
function init()
  background = g_ui.displayUI('background')
  background:lower()

  clientVersionLabel = background:getChildById('clientVersionLabel')
  local gameVer = (type(GAME_VERSION_STR) == 'string' and GAME_VERSION_STR:len() > 0) and GAME_VERSION_STR or '11.71'
  local appVer = (type(APP_VERSION_STR) == 'string' and APP_VERSION_STR:len() > 0) and APP_VERSION_STR or tostring(APP_VERSION or '1.0.0')
  clientVersionLabel:setText(g_app.getName() .. '\nJogo: ' .. gameVer .. '\nCliente: v' .. appVer .. '\nOTClientV8 ' .. g_app.getVersion())
  
  if not g_game.isOnline() then
    addEvent(function() g_effects.fadeIn(clientVersionLabel, 1500) end)
  end

  connect(g_game, { onGameStart = hide })
  connect(g_game, { onGameEnd = show })
end

function terminate()
  disconnect(g_game, { onGameStart = hide })
  disconnect(g_game, { onGameEnd = show })

  g_effects.cancelFade(background:getChildById('clientVersionLabel'))
  background:destroy()

  Background = nil
end

function hide()
  background:hide()
end

function show()
  background:show()
end

function hideVersionLabel()
  background:getChildById('clientVersionLabel'):hide()
end

function setVersionText(text)
  clientVersionLabel:setText(text)
end

function getBackground()
  return background
end