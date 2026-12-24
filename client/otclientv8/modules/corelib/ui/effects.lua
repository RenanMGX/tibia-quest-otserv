-- @docclass
g_effects = {}

local function smoothstep01(t)
  if t <= 0 then return 0 end
  if t >= 1 then return 1 end
  return t * t * (3 - 2 * t)
end

function g_effects.fadeIn(widget, time, elapsed)
  if not widget or widget:isDestroyed() then return end
  time = math.max(1, time or 300)
  removeEvent(widget.fadeEvent)
  widget.fadeEvent = nil

  local now = g_clock.millis()
  local startOpacity = elapsed and math.min(math.max(elapsed / time, 0), 1) or 0
  if not elapsed and (widget:getOpacity() or 0) > 0 and (widget:getOpacity() or 0) < 1 then
    startOpacity = widget:getOpacity()
  end
  local startTime = now - math.floor(startOpacity * time)
  widget:setOpacity(startOpacity)

  local function step()
    if not widget or widget:isDestroyed() then return end
    local progress = (g_clock.millis() - startTime) / time
    if progress >= 1 then
      widget:setOpacity(1)
      widget.fadeEvent = nil
      return
    end
    widget:setOpacity(smoothstep01(progress))
    widget.fadeEvent = scheduleEvent(step, 16)
  end

  widget.fadeEvent = scheduleEvent(step, 16)
end

function g_effects.fadeOut(widget, time, elapsed)
  if not widget or widget:isDestroyed() then return end
  time = math.max(1, time or 300)
  removeEvent(widget.fadeEvent)
  widget.fadeEvent = nil

  local curOpacity = widget:getOpacity()
  if type(curOpacity) ~= 'number' then curOpacity = 1 end
  local already = math.max((1 - curOpacity) * time, elapsed or 0)
  local startTime = g_clock.millis() - math.floor(already)
  widget:setOpacity(math.max(1 - (already / time), 0))

  local function step()
    if not widget or widget:isDestroyed() then return end
    local progress = (g_clock.millis() - startTime) / time
    if progress >= 1 then
      widget:setOpacity(0)
      widget.fadeEvent = nil
      return
    end
    widget:setOpacity(1 - smoothstep01(progress))
    widget.fadeEvent = scheduleEvent(step, 16)
  end

  widget.fadeEvent = scheduleEvent(step, 16)
end

function g_effects.cancelFade(widget)
  if not widget then return end
  removeEvent(widget.fadeEvent)
  widget.fadeEvent = nil
end

function g_effects.startBlink(widget, duration, interval, clickCancel)
  if not widget or widget:isDestroyed() then return end
  duration = duration or 0 -- until stop is called
  interval = interval or 500
  if clickCancel == nil then
    clickCancel = true
  end

  removeEvent(widget.blinkEvent)
  removeEvent(widget.blinkStopEvent)
  disconnect(widget, { onClick = g_effects.stopBlink })

  widget.blinkEvent = cycleEvent(function()
    if not widget or widget:isDestroyed() then return end
    widget:setOn(not widget:isOn())
  end, interval)

  if duration > 0 then
    widget.blinkStopEvent = scheduleEvent(function()
      g_effects.stopBlink(widget)
    end, duration)
  end

  if clickCancel then
    connect(widget, { onClick = g_effects.stopBlink })
  end
end

function g_effects.stopBlink(widget)
  if not widget then return end
  disconnect(widget, { onClick = g_effects.stopBlink })
  removeEvent(widget.blinkEvent)
  removeEvent(widget.blinkStopEvent)
  widget.blinkEvent = nil
  widget.blinkStopEvent = nil
  if not widget:isDestroyed() then
    widget:setOn(false)
  end
end
