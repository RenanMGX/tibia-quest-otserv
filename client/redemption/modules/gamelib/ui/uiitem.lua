function UIItem:onDragEnter(mousePos)
  if self:isVirtual() then return false end

  local item = self:getItem()
  if not item then return false end

  self:setBorderWidth(1)
  self.currentDragThing = item
  self.pushedDragCursor = true
  g_mouse.pushCursor('target')
  return true
end

function UIItem:onDragLeave(droppedWidget, mousePos)
  if self:isVirtual() then return false end
  self.currentDragThing = nil
  if self.pushedDragCursor then
    g_mouse.popCursor('target')
    self.pushedDragCursor = nil
  end
  self:setBorderWidth(0)
  if self.hoveredWho and not self.hoveredWho:isDestroyed() then
    self.hoveredWho:setBorderWidth(0)
  end
  self.hoveredWho = nil
  return true
end

function UIItem:onDrop(widget, mousePos, forced)
  if not self:canAcceptDrop(widget, mousePos) and not forced then return false end

  local item = widget and widget.currentDragThing or nil
  if not item or not item.isItem or not item:isItem() then return false end

  if self.selectable then
    if item:isPickupable() then
      self:setItem(Item.create(item:getId(), item:getCountOrSubType()))
      return true
    end
    return false
  end

  local toPos = self.position
  if not toPos and self:getParent() and self:getParent().slotPosition then
    toPos = self:getParent().slotPosition
  end

  local itemPos = item:getPosition()
  if not itemPos or not toPos then return false end
  if itemPos.x == toPos.x and itemPos.y == toPos.y and itemPos.z == toPos.z then return false end

  if item:getCount() > 1 then
    modules.game_interface.moveStackableItem(item, toPos)
  else
    g_game.move(item, toPos, 1)
  end

  self:setBorderWidth(0)
  return true
end

function UIItem:onDestroy()
  if self == g_ui.getDraggingWidget() then
    if self.hoveredWho and not self.hoveredWho:isDestroyed() then
      self.hoveredWho:setBorderWidth(0)
    end
    if self.pushedDragCursor then
      g_mouse.popCursor('target')
      self.pushedDragCursor = nil
    end
  end

  self.currentDragThing = nil
  self.hoveredWho = nil
end

function UIItem:onHoverChange(hovered)
  if UIWidget and UIWidget.onHoverChange then
    if type(UIWidget.onHoverChange) == 'function' then
      UIWidget.onHoverChange(self, hovered)
    elseif signalcall then
      signalcall(UIWidget.onHoverChange, self, hovered)
    end
  end

  if self:isVirtual() or not self:isDraggable() then return end

  local draggingWidget = g_ui.getDraggingWidget()
  if draggingWidget and self ~= draggingWidget then
    local gotMap = draggingWidget:getClassName() == 'UIGameMap'
    local gotItem = draggingWidget:getClassName() == 'UIItem' and not draggingWidget:isVirtual()
    if hovered and (gotItem or gotMap) then
      self:setBorderWidth(1)
      draggingWidget.hoveredWho = self
    else
      self:setBorderWidth(0)
      if draggingWidget.hoveredWho == self then
        draggingWidget.hoveredWho = nil
      end
    end
  end
end

function UIItem:onMouseRelease(mousePosition, mouseButton)
  if self.cancelNextRelease then
    self.cancelNextRelease = false
    return true
  end

  if self:isVirtual() then return false end

  local item = self:getItem()
  if not item or not self:containsPoint(mousePosition) then return false end

  if modules.client_options.getOption('classicControl') and not g_platform.isMobile() and
      ((g_mouse.isPressed(MouseLeftButton) and mouseButton == MouseRightButton) or
        (g_mouse.isPressed(MouseRightButton) and mouseButton == MouseLeftButton)) then
    g_game.look(item)
    self.cancelNextRelease = true
    return true
  elseif modules.game_interface.processMouseAction(mousePosition, mouseButton, nil, item, item, nil, nil) then
    return true
  end
  return false
end

function UIItem:canAcceptDrop(widget, mousePos)
  if not self.selectable and (self:isVirtual() or not self:isDraggable()) then return false end
  if not widget or not widget.currentDragThing then return false end

  local rw = rootWidget or (g_ui and g_ui.getRootWidget and g_ui.getRootWidget())
  if not rw or rw:isDestroyed() then return false end

  local children = rw:recursiveGetChildrenByPos(mousePos)
  for i = 1, #children do
    local child = children[i]
    if child == self then
      return true
    elseif not child:isPhantom() then
      return false
    end
  end

  return false
end

function UIItem:onClick(mousePos)
  if not self.selectable or not self.editable then
    return
  end

  if modules.game_itemselector then
    modules.game_itemselector.show(self)
  end
end

function UIItem:onItemChange()
  local tooltip = nil
  local item = self:getItem()
  if item and g_game and g_game.getFeature and g_game.getFeature(GameItemTooltipV8) and item.getTooltip then
    local rawTooltip = item:getTooltip()
    if rawTooltip and rawTooltip:len() > 0 then
      tooltip = rawTooltip
    end
  end
  self:setTooltip(tooltip)
end
