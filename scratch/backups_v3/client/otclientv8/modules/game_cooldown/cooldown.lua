local ProgressCallback = {
  update = 1,
  finish = 2
}

cooldownWindow = nil
cooldownButton = nil
contentsPanel = nil
cooldownPanel = nil
lastPlayer = nil

cooldown = {}
cooldowns = {}
groupCooldown = {}

function init()
  connect(g_game, { onGameStart = online,
                    onGameEnd = offline,
                    onSpellGroupCooldown = onSpellGroupCooldown,
                    onSpellCooldown = onSpellCooldown })

  cooldownButton = modules.client_topmenu.addRightGameToggleButton('cooldownButton',
    tr('Cooldowns'), '/images/topbuttons/cooldowns', toggle, false, 5)
  cooldownButton:setOn(true)
  cooldownButton:hide()

  cooldownWindow = g_ui.loadUI('cooldown', modules.game_interface.getRightPanel())
  cooldownWindow:disableResize()
  cooldownWindow:setup()

  contentsPanel = cooldownWindow:getChildById('contentsPanel')
  cooldownPanel = contentsPanel:getChildById('cooldownPanel')

  -- preload cooldown images
  for k,v in pairs(SpelllistSettings) do
    g_textures.preload(v.iconFile)
  end

  if g_game.isOnline() then
    online()
  end
end

function offline()
  for key, _ in pairs(cooldowns) do
    if key and not key:isDestroyed() then
      if key.isGroup then
        turnOffCooldown(key)
      else
        removeCooldown(key)
      end
    elseif key then
      removeEvent(key.event)
    end
  end
  cooldowns = {}
  cooldown = {}
  groupCooldown = {}
  lastPlayer = nil
end

function terminate()
  offline()
  disconnect(g_game, { onGameStart = online,
                       onGameEnd = offline,
                       onSpellGroupCooldown = onSpellGroupCooldown,
                       onSpellCooldown = onSpellCooldown })

  cooldownWindow:destroy()
  cooldownButton:destroy()
end

function loadIcon(iconId)
  local spell, profile, spellName = Spells.getSpellByIcon(iconId)
  if not spellName then return end
  if not profile then return end

  local clientIconId = Spells.getClientId(spellName)
  if not clientIconId then return end

  local icon = cooldownPanel:getChildById(iconId)
  if not icon then
    icon = g_ui.createWidget('SpellIcon')
    icon:setId(iconId)
  end

  local spellSettings = SpelllistSettings[profile]
  if spellSettings then
    icon:setImageSource(spellSettings.iconFile)
    icon:setImageClip(Spells.getImageClip(clientIconId, profile))
  else
    icon = nil
  end
  return icon
end

function onMiniWindowClose()
  cooldownButton:setOn(false)
end

function toggle()
  if cooldownButton:isOn() then
    cooldownWindow:close()
    cooldownButton:setOn(false)
  else
    cooldownWindow:open()
    cooldownButton:setOn(true)
  end
end

function online()
  if g_game.getFeature(GameSpellList) then
    cooldownButton:show()
  else
    cooldownButton:hide()
    cooldownWindow:close()
  end

  if not lastPlayer or lastPlayer ~= g_game.getCharacterName() then
    refresh()
    lastPlayer = g_game.getCharacterName()
  end
end

function refresh()
  cooldownPanel:destroyChildren()
end

local function formatCooldownText(msLeft)
  if msLeft >= 60000 then
    return math.ceil(msLeft / 60000) .. 'm'
  elseif msLeft >= 10000 then
    return math.ceil(msLeft / 1000) .. 's'
  else
    return string.format('%.1f', math.max(0.1, msLeft / 1000))
  end
end

function removeCooldown(progressRect)
  if not progressRect then return end
  if progressRect.event then
    removeEvent(progressRect.event)
    progressRect.event = nil
  end
  if not progressRect:isDestroyed() then
    progressRect:setText('')
  end
  if progressRect.icon and not progressRect.icon:isDestroyed() then
    progressRect.icon:destroy()
  end
  progressRect.icon = nil
  cooldowns[progressRect] = nil
end

function turnOffCooldown(progressRect)
  if not progressRect then return end
  if progressRect.event then
    removeEvent(progressRect.event)
    progressRect.event = nil
  end
  if not progressRect:isDestroyed() then
    progressRect:setPercent(100)
    progressRect:setText('')
    if progressRect.groupBaseTitle then
      progressRect:setTooltip(progressRect.groupBaseTitle)
    end
  end
  if progressRect.icon and not progressRect.icon:isDestroyed() then
    progressRect.icon:setOn(false)
  end
  progressRect.icon = nil
  cooldowns[progressRect] = nil
end

function initCooldown(progressRect, duration, updateCallback, finishCallback)
  if not progressRect or progressRect:isDestroyed() then return end
  removeEvent(progressRect.event)
  progressRect.event = nil
  local now = g_clock.millis()
  progressRect.startTime = now
  progressRect.duration = math.max(1, tonumber(duration) or 1)
  progressRect.endTime = now + progressRect.duration
  progressRect:setPercent(0)

  progressRect.callback = {}
  progressRect.callback[ProgressCallback.update] = updateCallback
  progressRect.callback[ProgressCallback.finish] = finishCallback

  updateCallback()
end

function updateCooldown(progressRect)
  if not progressRect or progressRect:isDestroyed() then
    return
  end
  local now = g_clock.millis()
  local timeleft = (progressRect.endTime or 0) - now
  if timeleft <= 30 then
    if progressRect.callback and progressRect.callback[ProgressCallback.finish] then
      progressRect.callback[ProgressCallback.finish]()
    end
    return
  end

  local duration = math.max(1, progressRect.duration or 1)
  local elapsed = now - (progressRect.startTime or now)
  local pct = math.min(99, math.max(0, math.floor(100 * elapsed / duration)))
  local text = formatCooldownText(timeleft)

  progressRect:setPercent(pct)
  progressRect:setText(text)
  if progressRect.groupBaseTitle then
    progressRect:setTooltip(progressRect.groupBaseTitle .. ': ' .. text .. 's')
  end

  local stepDelay = (timeleft > 10000) and 150 or 33
  removeEvent(progressRect.event)
  progressRect.event = scheduleEvent(function()
    if not progressRect or progressRect:isDestroyed() or not progressRect.callback then return end
    progressRect.callback[ProgressCallback.update]()
  end, stepDelay)
end

function isGroupCooldownIconActive(groupId)
  return groupCooldown[groupId]
end

function isCooldownIconActive(iconId)
  return cooldown[iconId]
end

function onSpellCooldown(iconId, duration)
  local icon = loadIcon(iconId)
  if not icon then
    return
  end
  icon:setParent(cooldownPanel)

  local progressRect = icon:getChildById(iconId)
  if not progressRect then
    progressRect = g_ui.createWidget('SpellProgressRect', icon)
    progressRect:setId(iconId)
    progressRect:fill('parent')
  end
  progressRect.icon = icon
  progressRect.isGroup = false
  local _, _, spellName = Spells.getSpellByIcon(iconId)
  progressRect:setTooltip(string.format('%s (%.1fs)', tostring(spellName or iconId), (duration or 0) / 1000))

  removeEvent(progressRect.event)
  local updateFunc = function()
    updateCooldown(progressRect)
  end
  local finishFunc = function()
    removeCooldown(progressRect)
    cooldown[iconId] = false
  end
  cooldown[iconId] = true
  cooldowns[progressRect] = true
  initCooldown(progressRect, duration, updateFunc, finishFunc)
end

function onSpellGroupCooldown(groupId, duration)
  local groupName = SpellGroups[groupId]
  if not groupName then return end

  local icon = contentsPanel:getChildById('groupIcon' .. groupName)
  local progressRect = contentsPanel:getChildById('progressRect' .. groupName)
  if icon then
    icon:setOn(true)
    removeEvent(icon.event)
  end

  if progressRect then
    progressRect.icon = icon
    progressRect.isGroup = true
    progressRect.groupBaseTitle = tr(groupName)
    removeEvent(progressRect.event)
    local updateFunc = function()
      updateCooldown(progressRect)
    end
    local finishFunc = function()
      turnOffCooldown(progressRect)
      groupCooldown[groupId] = false
    end
    groupCooldown[groupId] = true
    cooldowns[progressRect] = true
    initCooldown(progressRect, duration, updateFunc, finishFunc)
  end
end
