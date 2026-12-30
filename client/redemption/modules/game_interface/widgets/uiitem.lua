function UIItem:onDragEnter(mousePos)
    if self:isVirtual() then
        return false
    end

    local item = self:getItem()
    if not item then
        return false
    end

    local parent = self.getParent and self:getParent() or nil
    local isInvDrag = (parent and parent.slotPosition ~= nil) or false
    self._isInventoryDrag = isInvDrag
    if dragTraceLog then
        dragTraceLog('UIItem:onDragEnter:start', string.format('widget=%s item=%s count=%s pos=%s inv=%s',
            dragTraceFormatWidget(self), tostring(item.getId and item:getId() or '?'),
            tostring(item.getCount and item:getCount() or '?'), dragTraceFormatPos(item.getPosition and item:getPosition() or nil),
            tostring(isInvDrag)))
    end

    self:setBorderWidth(1)
    self.currentDragThing = item
    self.pushedDragCursor = true
    g_mouse.pushCursor('target')
    if dragTraceLog then
        dragTraceLog('UIItem:onDragEnter:done', string.format('widget=%s', dragTraceFormatWidget(self)))
    end
    return true
end

function UIItem:onDragLeave(droppedWidget, mousePos)
    if self:isVirtual() then
        return false
    end
    if dragTraceLog then
        dragTraceLog('UIItem:onDragLeave:start', string.format('widget=%s dropped=%s inv=%s',
            dragTraceFormatWidget(self), dragTraceFormatWidget(droppedWidget), tostring(self._isInventoryDrag)))
    end
    self.currentDragThing = nil
    self._isInventoryDrag = nil
    if self.pushedDragCursor then
        g_mouse.popCursor('target')
        self.pushedDragCursor = nil
    end
    self:setBorderWidth(0)
    if self.hoveredWho and not self.hoveredWho:isDestroyed() then
        self.hoveredWho:setBorderWidth(0)
    end
    self.hoveredWho = nil
    if dragTraceLog then
        dragTraceLog('UIItem:onDragLeave:done', string.format('widget=%s', dragTraceFormatWidget(self)))
    end
    return true
end

function UIItem:onDrop(widget, mousePos)
    local isInvDrag = (widget and widget._isInventoryDrag) or (self:getParent() and self:getParent().slotPosition ~= nil) or false
    if dragTraceLog then
        dragTraceLog('UIItem:onDrop:enter', string.format('src=%s target=%s inv=%s',
            dragTraceFormatWidget(widget), dragTraceFormatWidget(self), tostring(isInvDrag)))
    end
    self:setBorderWidth(0)

    if not self:canAcceptDrop(widget, mousePos) then
        if isInvDrag and dragTraceLog then
            dragTraceLog('UIItem:onDrop:reject', 'reason=canAcceptDrop_false')
        end
        return false
    end

    local item = widget and widget.currentDragThing or nil
    if not item or not item.isItem or not item:isItem() then
        if isInvDrag and dragTraceLog then
            dragTraceLog('UIItem:onDrop:reject', 'reason=invalid_drag_item')
        end
        return false
    end

    local itemPos = item:getPosition()
    local itemTile = item:getTile()
    local toPos = self.position
    if not (toPos) and self:getParent() and self:getParent().slotPosition then
        toPos = self:getParent().slotPosition
    end

    if self.selectable then
        if item:isPickupable() then
            self:setItem(Item.create(item:getId(), item:getCountOrSubType()))
            return true
        end
        return false
    end

    if not itemPos or not toPos then
        local pressedWidget = g_ui.getPressedWidget()
        local rw = rootWidget or (g_ui and g_ui.getRootWidget and g_ui.getRootWidget())
        if pressedWidget and rw and not pressedWidget:isDestroyed() and not rw:isDestroyed() then
            local parentWidget = pressedWidget:getParent()
            local mousePosWidget = rw:recursiveGetChildByPos(mousePos, false)
            if parentWidget and mousePosWidget then
                local mousePosWidgetParent = mousePosWidget:getParent()
                local isActionBarDrop = mousePosWidgetParent and mousePosWidgetParent:getId() == 'actionBarPanel'
                if not isActionBarDrop and mousePosWidget.getId and mousePosWidget:getId() == 'actionBarPanel' then
                    isActionBarDrop = true
                end
                local fromContainerOrInventory = parentWidget:getId() == 'contentsPanel' or parentWidget.slotPosition ~= nil
                if isActionBarDrop then
                    if not itemPos and parentWidget:getId() == 'actionBarPanel' then
                        modules.game_actionbar.onDragReassign(widget, item)
                    elseif not toPos and fromContainerOrInventory then
                        if dragTraceLog then
                            dragTraceLog('UIItem:onDrop:actionbar', string.format('src=%s item=%s',
                                dragTraceFormatWidget(pressedWidget), tostring(item.getId and item:getId() or '?')))
                        end
                        modules.game_actionbar.onChooseItemByDrag(self, mousePos, item)
                    end
                end
            end
        end
        if isInvDrag and dragTraceLog then
            dragTraceLog('UIItem:onDrop:reject', string.format('reason=missing_pos itemPos=%s toPos=%s',
                dragTraceFormatPos(itemPos), dragTraceFormatPos(toPos)))
        end
        return false
    end
    if itemPos.x ~= 65535 and not itemTile then
        if isInvDrag and dragTraceLog then
            dragTraceLog('UIItem:onDrop:reject', 'reason=no_item_tile')
        end
        return false
    end

    if itemPos.x == toPos.x and itemPos.y == toPos.y and itemPos.z == toPos.z then
        if isInvDrag and dragTraceLog then
            dragTraceLog('UIItem:onDrop:reject', 'reason=same_pos pos=' .. dragTraceFormatPos(toPos))
        end
        return false
    end

    if dragTraceLog then
        dragTraceLog('UIItem:onDrop:beforeMove', string.format('item=%s count=%s from=%s to=%s',
            tostring(item.getId and item:getId() or '?'), tostring(item.getCount and item:getCount() or '?'),
            dragTraceFormatPos(itemPos), dragTraceFormatPos(toPos)))
    end
    if item:getCount() > 1 then
        modules.game_interface.moveStackableItem(item, toPos)
    else
        g_game.move(item, toPos, 1)
    end
    if dragTraceLog then
        dragTraceLog('UIItem:onDrop:afterMove', 'target=' .. dragTraceFormatWidget(self))
    end

    return true
end

function UIItem:onDestroy()
    if self == g_ui.getDraggingWidget() or self._isInventoryDrag then
        if dragTraceLog then
            dragTraceLog('UIItem:onDestroy', 'widget=' .. dragTraceFormatWidget(self))
        end
    end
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
    self._isInventoryDrag = nil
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

    if self:isVirtual() or not self:isDraggable() then
        return
    end

    local draggingWidget = g_ui.getDraggingWidget()
    local invHoverTrace = draggingWidget and (draggingWidget._isInventoryDrag or (self:getParent() and self:getParent().slotPosition ~= nil))
    if invHoverTrace and dragTraceLog then
        dragTraceLog('UIItem:onHoverChange:start', string.format('widget=%s hovered=%s dragging=%s',
            dragTraceFormatWidget(self), tostring(hovered), dragTraceFormatWidget(draggingWidget)))
    end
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

    if g_game.getFeature(GameItemTooltipV8) then
        local function splitTextIntoLines(text, maxLineLength)
            local words = {}
            for word in text:gmatch("%S+") do
                table.insert(words, word)
            end
            if #words == 0 then
                return ""
            end

            local lines = {}
            local currentLine = words[1]
            for i = 2, #words do
                if currentLine:len() + 1 + words[i]:len() > maxLineLength then
                    table.insert(lines, currentLine)
                    currentLine = words[i]
                else
                    currentLine = currentLine .. " " .. words[i]
                end
            end
            table.insert(lines, currentLine)

            return table.concat(lines, "\n")
        end

        local item = self:getItem()
        local rawTooltip = item and item.getTooltip and item:getTooltip() or ""
        if rawTooltip:len() > 0 then
            local tooltip = splitTextIntoLines(rawTooltip, 80)
            if tooltip and tooltip:len() > 0 then
                self:setTooltip(tooltip)
            end
        end
    end
end

function UIItem:onMouseRelease(mousePosition, mouseButton)
    if self.cancelNextRelease then
        self.cancelNextRelease = false
        return true
    end

    if self:isVirtual() then
        return false
    end

    local item = self:getItem()
    if not item or not self:containsPoint(mousePosition) then
        return false
    end

    if modules.client_options.getOption('classicControl') and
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
    if not self.selectable and (self:isVirtual() or not self:isDraggable()) then
        return false
    end

    if not widget or not widget.currentDragThing then
        return false
    end

    local rw = rootWidget or (g_ui and g_ui.getRootWidget and g_ui.getRootWidget())
    if not rw or rw:isDestroyed() then
        return false
    end

    local children = rw:recursiveGetChildrenByPos(mousePos)
    for i = 1, #children do
        local child = children[i]
        if child == self then
            if widget._isInventoryDrag and dragTraceLog then
                dragTraceLog('UIItem:canAcceptDrop', 'target=' .. dragTraceFormatWidget(self) .. ' result=true')
            end
            return true
        elseif not child:isPhantom() then
            if widget._isInventoryDrag and dragTraceLog then
                dragTraceLog('UIItem:canAcceptDrop', string.format('target=%s result=false blockedBy=%s',
                    dragTraceFormatWidget(self), dragTraceFormatWidget(child)))
            end
            return false
        end
    end

    return false
end
