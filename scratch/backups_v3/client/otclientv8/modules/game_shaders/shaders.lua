-- Gerenciador de shaders de mapa e outfit com registro seguro e fallback para GPU.

MAP_SHADER_PRESETS = {
  { id = 'map_default', label = 'None (Original)', frag = '/shaders/map_default_fragment' },
  { id = 'map_crisp_hd', label = 'HD Sharpness (Pixel Art)', frag = '/shaders/map_crisp_hd_fragment' },
  { id = 'map_atmospheric_bloom', label = 'Bloom + Dynamic Light', frag = '/shaders/map_atmospheric_bloom_fragment' },
  { id = 'map_water_caustics', label = 'Animated Water + Bloom', frag = '/shaders/map_water_caustics_fragment' },
  { id = 'map_night_atmosphere', label = 'Night Atmosphere', frag = '/shaders/map_night_atmosphere_fragment' },
}

OUTFIT_SHADER_PRESETS = {
  { id = 'outfit_default', label = 'None (Original)', frag = '/shaders/outfit_default_fragment' },
  { id = 'outfit_solar_gold', label = 'Solar Gold Glow', frag = '/shaders/outfit_solar_gold_fragment' },
  { id = 'outfit_arcane_pulse', label = 'Arcane Pulse', frag = '/shaders/outfit_arcane_pulse_fragment' },
  { id = 'outfit_rainbow', label = 'Rainbow', frag = '/shaders/outfit_rainbow_fragment', vert = '/shaders/outfit_rainbow_vertex', texture = '/images/shaders/rainbow.png' },
}

local registeredMapShaders = {}
local registeredOutfitShaders = {}

local function hasFragFile(basePath)
  if not basePath then return false end
  local rel = basePath .. '.frag'
  return g_resources.fileExists(rel) or g_resources.fileExists('/data' .. rel)
end

local function registerMapShader(name, vert, frag, texture)
  if not g_shaders or not g_shaders.createShader then return false end
  if not hasFragFile(vert) or not hasFragFile(frag) then
    g_logger.warning('[Shaders] Arquivo de shader ausente: ' .. tostring(frag))
    return false
  end
  local ok, err = pcall(function()
    g_shaders.createShader(name, vert, frag)
    if texture and g_resources.fileExists(texture) and g_shaders.addTexture then
      g_shaders.addTexture(name, texture)
    end
  end)
  if not ok then
    g_logger.warning('[Shaders] Fallback ativo - falha ao compilar ' .. tostring(name) .. ': ' .. tostring(err))
    registeredMapShaders[name] = false
    return false
  end
  registeredMapShaders[name] = true
  return true
end

local function registerOutfitShader(name, vert, frag, texture)
  if not g_shaders or not g_shaders.createOutfitShader then return false end
  if not hasFragFile(vert) or not hasFragFile(frag) then
    g_logger.warning('[Shaders] Arquivo de shader de outfit ausente: ' .. tostring(frag))
    return false
  end
  local ok, err = pcall(function()
    g_shaders.createOutfitShader(name, vert, frag)
    if texture and g_resources.fileExists(texture) and g_shaders.addTexture then
      g_shaders.addTexture(name, texture)
    end
  end)
  if not ok then
    g_logger.warning('[Shaders] Fallback ativo em outfit shader ' .. tostring(name) .. ': ' .. tostring(err))
    registeredOutfitShaders[name] = false
    return false
  end
  registeredOutfitShaders[name] = true
  return true
end

function isMapShaderReady(name)
  return registeredMapShaders[name] == true
end

function isOutfitShaderReady(name)
  return registeredOutfitShaders[name] == true
end

function applyMapShader(shaderName)
  if not modules.game_interface then return false end
  local mapPanel = modules.game_interface.getMapPanel and modules.game_interface.getMapPanel()
  if not mapPanel or not mapPanel.setShader then return false end
  local target = (type(shaderName) == 'string' and #shaderName > 0) and shaderName or 'map_default'
  if target == 'map_default' or not isMapShaderReady(target) then
    local ok = pcall(function()
      if isMapShaderReady('map_default') then
        mapPanel:setShader('map_default')
      else
        mapPanel:setShader('')
      end
    end)
    return ok
  end
  local ok, err = pcall(function()
    mapPanel:setShader(target)
  end)
  if not ok then
    g_logger.warning('[Shaders] Revertendo map shader para padrão após erro: ' .. tostring(err))
    pcall(function() mapPanel:setShader('') end)
    return false
  end
  return true
end

function applyLocalPlayerShader(shaderName)
  local player = g_game.isOnline() and g_game.getLocalPlayer()
  if not player or not player.setOutfitShader then return false end
  local target = (type(shaderName) == 'string' and #shaderName > 0) and shaderName or 'outfit_default'
  if not isOutfitShaderReady(target) then
    target = isOutfitShaderReady('outfit_default') and 'outfit_default' or ''
  end
  local ok = pcall(function()
    local outfit = player:getOutfit()
    if outfit and outfit.shader ~= target then
      player:setOutfitShader(target)
    end
  end)
  return ok
end

function applyConfiguredShaders()
  if not g_game.isOnline() then return end
  local mapShader = g_settings.getString('mapShader')
  if not mapShader or #mapShader == 0 then mapShader = 'map_crisp_hd' end
  applyMapShader(mapShader)

  local outfitShader = g_settings.getString('outfitShader')
  if not outfitShader or #outfitShader == 0 then outfitShader = 'outfit_default' end
  if outfitShader ~= 'outfit_default' then
    applyLocalPlayerShader(outfitShader)
  end
end

local function onGameStart()
  addEvent(applyConfiguredShaders)
end

local function onGameEnd()
  if modules.game_interface then
    local mapPanel = modules.game_interface.getMapPanel and modules.game_interface.getMapPanel()
    if mapPanel and mapPanel.setShader then
      pcall(function() mapPanel:setShader('') end)
    end
  end
end

local function onLocalOutfitChange(creature)
  local outfitShader = g_settings.getString('outfitShader')
  if outfitShader and #outfitShader > 0 and outfitShader ~= 'outfit_default' then
    addEvent(function() applyLocalPlayerShader(outfitShader) end)
  end
end

function init()
  registeredMapShaders = {}
  registeredOutfitShaders = {}

  for _, preset in ipairs(MAP_SHADER_PRESETS) do
    registerMapShader(preset.id, preset.vert or '/shaders/map_default_vertex', preset.frag, preset.texture)
  end
  registerMapShader('map_rainbow', '/shaders/map_rainbow_vertex', '/shaders/map_rainbow_fragment', '/images/shaders/rainbow.png')

  for _, preset in ipairs(OUTFIT_SHADER_PRESETS) do
    registerOutfitShader(preset.id, preset.vert or '/shaders/outfit_default_vertex', preset.frag, preset.texture)
  end

  connect(g_game, {
    onGameStart = onGameStart,
    onGameEnd = onGameEnd,
  })
  connect(LocalPlayer, {
    onOutfitChange = onLocalOutfitChange,
  })

  if g_game.isOnline() then
    applyConfiguredShaders()
  end
end

function terminate()
  disconnect(g_game, {
    onGameStart = onGameStart,
    onGameEnd = onGameEnd,
  })
  disconnect(LocalPlayer, {
    onOutfitChange = onLocalOutfitChange,
  })
  onGameEnd()
end
