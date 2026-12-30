questLogButton = nil
questLineWindow = nil

function toggle()
    if (questLogWindow and questLogWindow:isVisible()) or (questLineWindow and questLineWindow:isVisible()) then
        destroyWindows()
        return
    end
    g_game.requestQuestLog()
end

function init()
    g_ui.importStyle('questlogwindow')
    g_ui.importStyle('questlinewindow')

    questLogButton = modules.game_mainpanel.addToggleButton('questLogButton', tr('Quest Log'),
                                                              '/images/options/button_questlog', toggle, false, 17)
    if questLogButton then
        questLogButton:setOn(false)
    end

    connect(g_game, {
        onQuestLog = onGameQuestLog,
        onQuestLine = onGameQuestLine,
        onGameEnd = destroyWindows
    })

    Keybind.new("Windows", "Show/hide quest Log", "", "")
    Keybind.bind("Windows", "Show/hide quest Log", {
      {
        type = KEY_DOWN,
        callback =  function()
            g_game.requestQuestLog()
        end,
      }
    })
end

function terminate()
    disconnect(g_game, {
        onQuestLog = onGameQuestLog,
        onQuestLine = onGameQuestLine,
        onGameEnd = destroyWindows
    })

    destroyWindows()
    questLogButton:destroy()
    questLogButton = nil
    Keybind.delete("Windows", "Show/hide quest Log")
end

function destroyWindows()
    if questLogWindow then
        questLogWindow:destroy()
        questLogWindow = nil
    end

    if questLineWindow then
        questLineWindow:destroy()
        questLineWindow = nil
    end
    if questLogButton then
        questLogButton:setOn(false)
    end
end

function onGameQuestLog(quests)
    local prevScroll = 0
    if questLogWindow and not questLogWindow:isDestroyed() then
        local ql = questLogWindow:getChildById('questList')
        if ql and ql.verticalScrollBar then
            prevScroll = tonumber(ql.verticalScrollBar:getValue()) or 0
        end
    end
    destroyWindows()

    questLogWindow = g_ui.createWidget('QuestLogWindow', rootWidget)
    if questLogButton then
        questLogButton:setOn(true)
    end
    local questList = questLogWindow:getChildById('questList')

    for i, questEntry in pairs(quests) do
        local id, name, completed = unpack(questEntry)

        local questLabel = g_ui.createWidget('QuestLabel', questList)
        questLabel:setOn(completed)
        questLabel:setText(name)
        questLabel.onDoubleClick = function()
            questLogWindow:hide()
            g_game.requestQuestLine(id)
        end
    end

    questLogWindow.onDestroy = function()
        questLogWindow = nil
        if questLogButton and not questLineWindow then
            questLogButton:setOn(false)
        end
    end

    local firstChild = questList:getFirstChild()
    if firstChild then
        questList:focusChild(firstChild)
    end
    if prevScroll > 0 and questList.verticalScrollBar then
        local scrollTarget = prevScroll
        local targetList = questList
        scheduleEvent(function()
            if not targetList or targetList:isDestroyed() or not targetList.verticalScrollBar then
                return
            end
            if targetList.updateScrollBars then pcall(function() targetList:updateScrollBars() end) end
            targetList.verticalScrollBar:setValue(math.min(scrollTarget, tonumber(targetList.verticalScrollBar:getMaximum()) or 0))
        end, 1)
    end
end

function onGameQuestLine(questId, questMissions)
    local prevScroll = 0
    if questLineWindow and not questLineWindow:isDestroyed() then
        local ml = questLineWindow:getChildById('missionList')
        if ml and ml.verticalScrollBar then
            prevScroll = tonumber(ml.verticalScrollBar:getValue()) or 0
        end
    end
    if questLogWindow then
        questLogWindow:hide()
    end
    if questLineWindow then
        questLineWindow:destroy()
        questLineWindow = nil
    end

    questLineWindow = g_ui.createWidget('QuestLineWindow', rootWidget)
    local missionList = questLineWindow:getChildById('missionList')
    local missionDescription = questLineWindow:getChildById('missionDescription')

    connect(missionList, {
        onChildFocusChange = function(self, focusedChild)
            if focusedChild == nil then
                return
            end
            missionDescription:setText(focusedChild.description)
        end
    })

    for i, questMission in pairs(questMissions) do
        local name, description, missionId = unpack(questMission)

        local missionLabel = g_ui.createWidget('MissionLabel')
        missionLabel:setText(name)
        missionLabel.description = description
        missionList:addChild(missionLabel)
    end

    questLineWindow.onDestroy = function()
        if questLogWindow then
            questLogWindow:show(true)
        end
        questLineWindow = nil
    end

    local firstMission = missionList:getFirstChild()
    if firstMission then
        missionList:focusChild(firstMission)
    end
    if prevScroll > 0 and missionList.verticalScrollBar then
        local scrollTarget = prevScroll
        local targetList = missionList
        scheduleEvent(function()
            if not targetList or targetList:isDestroyed() or not targetList.verticalScrollBar then
                return
            end
            if targetList.updateScrollBars then pcall(function() targetList:updateScrollBars() end) end
            targetList.verticalScrollBar:setValue(math.min(scrollTarget, tonumber(targetList.verticalScrollBar:getMaximum()) or 0))
        end, 1)
    end
end
