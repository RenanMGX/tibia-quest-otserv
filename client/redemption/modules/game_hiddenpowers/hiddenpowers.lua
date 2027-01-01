local OPCODE_HIDDEN_POWERS = 55
local TICK_INTERVAL_MS = 100
local PULSE_INTERVAL_MS = 120
local PULSE_PERIOD_MS = 2600
local LORE_TOOLTIP = 'Poderes Ocultos (3 Tiers):\n- Tier 1 (< Nv. 300): Despertar Inicial automático na Super Classe.\n- Tier 2 (Lv. 300-400): Requer Super Classe + Nível 550+ + Despertar Primordial ({primordial}).\n- Tier 3 (Lv. 401+: Crypt, Sanguine & Moonsilver): Requer Tier 2 + Nível 700+ + Despertar Astral ({astral}) com Archon Aurelius em Thais.'

local hudWindow = nil
local contentsPanel = nil
local topMenuButton = nil
local tickEvent = nil
local currentTab = 'all'
local currentTierFilter = 'all'
local chunkBuffers = {}
local activeListDirty = false
local lastActiveOrderSig = nil
local lastActiveOrderedCount = -1

local isSuperPromoted = false
local state = {
  vocId = 0,
  vocName = '',
  playerLevel = 0,
  tier2Unlocked = false,
  tier2Stage = 0,
  tier2Kills = 0,
  tier2ReqKills = 30,
  tier2ReqLevel = 550,
  tier2BossKilled = false,
  tier2LevelOk = false,
  tier3Unlocked = false,
  tier3Stage = 0,
  tier3Kills = 0,
  tier3ReqKills = 40,
  tier3ReqLevel = 700,
  tier3BossKilled = false,
  tier3LevelOk = false,
  items = {},
  stats = {},
  activeBuffs = {},
  buffOrder = {}
}

local buffWidgets = {}
local condWidgets = {}
local tierCatalog = {}
local framedWidgets = {}
local pulseEvent = nil
local origUIItemOnItemChange = nil
local origUIItemOnDestroy = nil

local CAT_COLORS = {
  kill = '#f59e0b',
  def = '#38bdf8',
  off = '#f87171',
  charge = '#c084fc',
  proc = '#fbbf24',
  heal = '#4ade80',
  util = '#60a5fa'
}

local STAT_GROUPS = {
  {
    title = 'Ofensivo & Crítico',
    color = '#fca5a5',
    entries = {
      { key = 'ml', label = 'Magic Level', fmt = '+%d' },
      { key = 'sword', label = 'Sword Fighting', fmt = '+%d' },
      { key = 'axe', label = 'Axe Fighting', fmt = '+%d' },
      { key = 'club', label = 'Club Fighting', fmt = '+%d' },
      { key = 'fist', label = 'Fist Fighting', fmt = '+%d' },
      { key = 'distance', label = 'Distance Fighting', fmt = '+%d' },
      { key = 'critChance', label = 'Chance Crítica', fmt = '+%d%%' },
      { key = 'critDamage', label = 'Dano Crítico', fmt = '+%d%%' },
      { key = 'lifeLeech', label = 'Life Leech', fmt = '+%d%%' },
      { key = 'manaLeech', label = 'Mana Leech', fmt = '+%d%%' },
      { key = 'siphonManaPct', label = 'Sifão de Mana', fmt = '+%d%%' },
      { key = 'armorPenPct', label = 'Pen. Armadura', fmt = '+%d%%' },
      { key = 'executePct', label = 'Execução (<=40%)', fmt = '+%d%%' },
      { key = 'holyProcPct', label = 'Proc Sagrado', fmt = '+%d%%' },
      { key = 'dotAmpPct', label = 'Dano vs DoT', fmt = '+%d%%' },
      { key = 'ccAmpPct', label = 'Dano vs Slow', fmt = '+%d%%' },
      { key = 'highManaDmgPct', label = 'Dano Mana >=70%', fmt = '+%d%%' },
      { key = 'lowHpOffPct', label = 'Dano HP <=50%', fmt = '+%d%%' },
      { key = 'sniperPct', label = 'Sniper (>=4 SQM)', fmt = '+%d%%' },
      { key = 'closeRangePct', label = 'Curta Dist. (<=1)', fmt = '+%d%%' }
    }
  },
  {
    title = 'Elemental & Cura',
    color = '#fbbf24',
    entries = {
      { key = 'firePct', label = 'Dano de Fogo', fmt = '+%d%%' },
      { key = 'energyPct', label = 'Dano de Energia', fmt = '+%d%%' },
      { key = 'deathPct', label = 'Dano de Death', fmt = '+%d%%' },
      { key = 'earthPct', label = 'Dano de Terra', fmt = '+%d%%' },
      { key = 'icePct', label = 'Dano de Gelo', fmt = '+%d%%' },
      { key = 'holyPct', label = 'Dano Sagrado', fmt = '+%d%%' },
      { key = 'physicalPct', label = 'Dano Físico', fmt = '+%d%%' },
      { key = 'healAmpPct', label = 'Eficácia Cura', fmt = '+%d%%' }
    }
  },
  {
    title = 'Defesa & Resistências',
    color = '#7dd3fc',
    entries = {
      { key = 'maxHp', label = 'HP Máximo', fmt = '+%d' },
      { key = 'maxMana', label = 'MP Máximo', fmt = '+%d' },
      { key = 'shielding', label = 'Shielding', fmt = '+%d' },
      { key = 'reductionPct', label = 'Redução de Dano', fmt = '-%d%%' },
      { key = 'lowHpDefPct', label = 'Def. HP <=45%', fmt = '-%d%%' },
      { key = 'boxDefPct', label = 'Def. Melee', fmt = '-%d%%' },
      { key = 'manaShieldEffPct', label = 'Def. Utamo Vita', fmt = '-%d%%' },
      { key = 'dodgePct', label = 'Esquiva', fmt = '+%d%%' },
      { key = 'reflectPct', label = 'Reflexão', fmt = '+%d%%' },
      { key = 'berserkTakenPct', label = 'Dano Sofrido', fmt = '+%d%%', color = '#f87171' },
      { key = 'fireResPct', label = 'Res. Fogo', fmt = '+%d%%' },
      { key = 'iceResPct', label = 'Res. Gelo', fmt = '+%d%%' },
      { key = 'energyResPct', label = 'Res. Energia', fmt = '+%d%%' },
      { key = 'earthResPct', label = 'Res. Terra', fmt = '+%d%%' },
      { key = 'deathResPct', label = 'Res. Death', fmt = '+%d%%' },
      { key = 'holyResPct', label = 'Res. Holy', fmt = '+%d%%' },
      { key = 'physResPct', label = 'Res. Física', fmt = '+%d%%' }
    }
  },
  {
    title = 'Utilidade, Poções & Abate',
    color = '#86efac',
    entries = {
      { key = 'speed', label = 'Velocidade', fmt = '+%d' },
      { key = 'hpRegen', label = 'Regen. Vida', fmt = '+%d/s' },
      { key = 'manaRegen', label = 'Regen. Mana', fmt = '+%d/s' },
      { key = 'soulRegen', label = 'Regen. Soul', fmt = '+%d/12s' },
      { key = 'bagWeightReductionPct', label = 'Peso Backpack', fmt = '-%d%%' },
      { key = 'potionAmpPct', label = 'Eficácia Poções', fmt = '+%d%%' },
      { key = 'potionExtraMana', label = 'Poção +Mana', fmt = '+%d' },
      { key = 'potionExtraHp', label = 'Poção +HP', fmt = '+%d' },
      { key = 'potionSpeed', label = 'Poção Velocidade', fmt = '+%d' },
      { key = 'potionBarrierPct', label = 'Poção Barreira', fmt = '%d%% HP' },
      { key = 'potionFuryPct', label = 'Poção Fúria', fmt = '+%d%%' },
      { key = 'potionCleanse', label = 'Poção Purificar', boolText = 'Ativo' },
      { key = 'capSpeedThreshold', label = 'Bônus Cap', fmt = '%d oz' },
      { key = 'killHealHp', label = 'Abate +HP', fmt = '+%d' },
      { key = 'killHealMana', label = 'Abate +Mana', fmt = '+%d' },
      { key = 'killHasteSpeed', label = 'Abate +Vel.', fmt = '+%d' },
      { key = 'killSoulChance', label = 'Abate Soul', fmt = '%d%%' },
      { key = 'bleedChance', label = 'Chance Sangrar', fmt = '%d%%' },
      { key = 'burnChance', label = 'Chance Queimar', fmt = '%d%%' },
      { key = 'poisonChance', label = 'Chance Veneno', fmt = '%d%%' },
      { key = 'curseChance', label = 'Chance Maldição', fmt = '%d%%' },
      { key = 'frostSlowChance', label = 'Chance Slow Gelo', fmt = '%d%%' },
      { key = 'chainShockChance', label = 'Chance Choque', fmt = '%d%%' }
    }
  }
}

local function nowMillis()
  if g_clock and g_clock.millis then
    return g_clock.millis()
  end
  return math.floor(os.time() * 1000)
end

local function sendPayload(tbl)
  if not g_game or not g_game.isOnline() then
    return
  end
  local pg = g_game.getProtocolGame()
  if pg and pg.sendExtendedOpcode then
    if type(tbl) == 'table' and (tbl.action == 'hello' or tbl.action == 'sync') and tbl.batch == nil then
      tbl.batch = true
    end
    pg:sendExtendedOpcode(OPCODE_HIDDEN_POWERS, json.encode(tbl))
  end
end

local function utf8ToLatin1(str)
  if type(str) ~= 'string' or #str == 0 then
    return ''
  end
  local out = {}
  local i = 1
  local n = #str
  while i <= n do
    local b1 = str:byte(i)
    if (b1 == 0xC2 or b1 == 0xC3) and i < n then
      local b2 = str:byte(i + 1)
      if b2 >= 0x80 and b2 <= 0xBF then
        local cp = (b1 - 0xC0) * 64 + (b2 - 0x80)
        if cp <= 255 then
          out[#out + 1] = string.char(cp)
          i = i + 2
        else
          out[#out + 1] = string.char(b1)
          i = i + 1
        end
      else
        out[#out + 1] = string.char(b1)
        i = i + 1
      end
    else
      out[#out + 1] = string.char(b1)
      i = i + 1
    end
  end
  return table.concat(out)
end

local function preserveScrollDuring(scrollPanel, scrollBar, rebuildFn)
  if not scrollPanel or scrollPanel:isDestroyed() then
    rebuildFn()
    return
  end
  local sb = scrollBar or scrollPanel.verticalScrollBar
  if not sb and scrollPanel.getParent then
    local p = scrollPanel:getParent()
    if p then
      for _, child in ipairs(p:getChildren() or {}) do
        if child.getClassName and child:getClassName() == 'UIScrollBar' then
          sb = child
          break
        end
      end
    end
  end
  local savedVal = (sb and not sb:isDestroyed()) and (tonumber(sb:getValue()) or 0) or 0
  rebuildFn()
  if not scrollPanel or scrollPanel:isDestroyed() then return end
  local layout = scrollPanel.getLayout and scrollPanel:getLayout() or nil
  if layout and layout.update then
    pcall(function() layout:update() end)
  end
  if scrollPanel.updateScrollBars then
    pcall(function() scrollPanel:updateScrollBars() end)
  end
  if sb and not sb:isDestroyed() and savedVal > 0 then
    local minV = tonumber(sb:getMinimum()) or 0
    local maxV = tonumber(sb:getMaximum()) or 0
    sb:setValue(math.max(minV, math.min(savedVal, maxV)))
    local gen = (scrollPanel._scrollPreserveGen or 0) + 1
    scrollPanel._scrollPreserveGen = gen
    scheduleEvent(function()
      if scrollPanel and not scrollPanel:isDestroyed()
        and scrollPanel._scrollPreserveGen == gen
        and sb and not sb:isDestroyed() then
        if scrollPanel.updateScrollBars then
          pcall(function() scrollPanel:updateScrollBars() end)
        end
        local min2 = tonumber(sb:getMinimum()) or 0
        local max2 = tonumber(sb:getMaximum()) or 0
        sb:setValue(math.max(min2, math.min(savedVal, max2)))
      end
    end, 1)
  end
end

local function safeUpdateButtonsOrder()
  if modules and modules.game_mainpanel and modules.game_mainpanel.refreshButtonsLayout then
    pcall(modules.game_mainpanel.refreshButtonsLayout)
  end
end

local function matchesTierFilter(tier)
  local t = tonumber(tier) or 1
  if currentTierFilter == 't1' then
    return t == 1
  elseif currentTierFilter == 't2' then
    return t == 2
  elseif currentTierFilter == 't3' then
    return t == 3
  end
  return true
end

local function countActiveBuffs()
  local n = 0
  for _, b in pairs(state.activeBuffs) do
    if matchesTierFilter(b and b.tier) then
      n = n + 1
    end
  end
  return n
end

local function formatSeconds(ms)
  local sec = math.max(0, ms) / 1000
  if sec >= 10 then
    return string.format('%ds', math.ceil(sec))
  end
  return string.format('%.1fs', sec)
end

local function updateBuffCardVisual(widget, buff, nowMs)
  if not widget or not buff then return end
  local remMs = math.max(0, buff.expiresAt - nowMs)
  local dur = math.max(1, buff.dur or 1)
  local ratio = math.max(0, math.min(1, remMs / dur))

  local bTier = tonumber(buff.tier) or 1
  local tPrefix = (bTier == 3) and '[T3] ' or ((bTier == 2) and '[T2] ' or '')
  local titleText = tPrefix .. tostring(buff.name or buff.k)
  if buff.stacks and buff.stacks > 0 and buff.maxStacks and buff.maxStacks > 0 then
    titleText = string.format('%s [%d/%d]', titleText, buff.stacks, buff.maxStacks)
  end
  local titleLbl = widget:getChildById('buffTitle')
  if titleLbl then
    titleLbl:setText(titleText)
    local tCol = (bTier == 3) and '#ffb703' or ((bTier == 2) and '#c084fc' or '#4ade80')
    titleLbl:setColor(tCol)
  end

  local timerText = formatSeconds(remMs)
  local timerLbl = widget:getChildById('buffTimer')
  if timerLbl then
    timerLbl:setText(timerText)
  end
  local infoText = (buff.info and #buff.info > 0) and buff.info or 'Efeito ativo'
  local infoLbl = widget:getChildById('buffInfo')
  if infoLbl then
    infoLbl:setText(infoText)
  end
  if widget.setTooltip then
    widget:setTooltip(titleText .. '\n' .. infoText .. ' (' .. timerText .. ')')
  end

  local track = widget:getChildById('timerTrack')
  local fill = track and track:getChildById('timerFill')
  if track and fill then
    local color = CAT_COLORS[buff.cat] or '#fbbf24'
    fill:setBackgroundColor(color)
    local tw = track:getWidth()
    if not tw or tw <= 6 then
      tw = 152
    end
    local usable = math.max(0, tw - 2)
    fill:setWidth(math.max(2, math.floor(usable * ratio)))
  end
end

local function getConditionalSnapshots()
  local list = {}
  local st = state.stats or {}
  local player = g_game and g_game.getLocalPlayer and g_game.getLocalPlayer() or nil

  if (tonumber(st.capSpeedThreshold) or 0) > 0 then
    local active = st.capBonusActive == true
    local bonusParts = {}
    if (tonumber(st.capSpeedBonus) or 0) > 0 then
      bonusParts[#bonusParts + 1] = '+' .. tostring(st.capSpeedBonus) .. ' Vel'
    end
    if (tonumber(st.capDodgeBonus) or 0) > 0 then
      bonusParts[#bonusParts + 1] = '+' .. tostring(st.capDodgeBonus) .. '% Esq'
    end
    list[#list + 1] = {
      id = 'cap',
      label = string.format('Cap >= %d oz', tonumber(st.capSpeedThreshold) or 0),
      active = active,
      activeText = #bonusParts > 0 and table.concat(bonusParts, ' ') or 'ATIVO',
      inactiveText = 'Inativo',
      color = '#86efac'
    }
  end

  if (tonumber(st.lowHpDefPct) or 0) > 0 then
    local active = false
    if player and player:getMaxHealth() > 0 then
      active = player:getHealth() <= math.floor(player:getMaxHealth() * 0.45)
    end
    list[#list + 1] = {
      id = 'lowHpDef',
      label = 'HP <= 45% (Def.)',
      active = active,
      activeText = '-' .. tostring(st.lowHpDefPct) .. '% Dano',
      inactiveText = 'Inativo',
      color = '#38bdf8'
    }
  end

  if (tonumber(st.lowHpOffPct) or 0) > 0 then
    local active = false
    if player and player:getMaxHealth() > 0 then
      active = player:getHealth() <= math.floor(player:getMaxHealth() * 0.50)
    end
    list[#list + 1] = {
      id = 'lowHpOff',
      label = 'HP <= 50% (Ofens.)',
      active = active,
      activeText = '+' .. tostring(st.lowHpOffPct) .. '% Dano',
      inactiveText = 'Inativo',
      color = '#f87171'
    }
  end

  if (tonumber(st.highManaDmgPct) or 0) > 0 then
    local active = false
    if player and player:getMaxMana() > 0 then
      active = player:getMana() >= math.floor(player:getMaxMana() * 0.70)
    end
    list[#list + 1] = {
      id = 'highMana',
      label = 'Mana >= 70%',
      active = active,
      activeText = '+' .. tostring(st.highManaDmgPct) .. '% Dano',
      inactiveText = 'Inativo',
      color = '#60a5fa'
    }
  end

  if (tonumber(st.manaShieldEffPct) or 0) > 0 then
    local active = false
    if player and PlayerStates and PlayerStates.ManaShield then
      active = player:hasState(PlayerStates.ManaShield)
    end
    list[#list + 1] = {
      id = 'manaShield',
      label = 'Utamo Vita',
      active = active,
      activeText = '-' .. tostring(st.manaShieldEffPct) .. '% Dano',
      inactiveText = 'Inativo',
      color = '#c084fc'
    }
  end

  return list
end

local function updateConditionalsOnly()
  if not contentsPanel then return end
  local conds = getConditionalSnapshots()
  for _, c in ipairs(conds) do
    local row = condWidgets[c.id]
    if row then
      local val = row:getChildById('value')
      if val then
        val:setText(c.active and c.activeText or c.inactiveText)
        val:setColor(c.active and c.color or '#6b7280')
      end
    end
  end
end

local function updateLayoutGeometry()
  if not contentsPanel then return end
  local tabBar = contentsPanel and contentsPanel:getChildById('tabBar')
  local statsBtn = tabBar and tabBar:getChildById('tabStatsBtn')
  if statsBtn then
    statsBtn:setText('Bônus')
  end
  local tabContent = contentsPanel:getChildById('tabContent')
  local activePanel = tabContent:getChildById('activePanel')
  local statsPanel = tabContent:getChildById('statsPanel')

  local activeCount = countActiveBuffs()
  local condCount = #getConditionalSnapshots()

  if currentTab == 'active' then
    statsPanel:hide()
    activePanel:show()
    local totalH = tabContent:getHeight()
    if not totalH or totalH < 80 then totalH = 180 end
    activePanel:setHeight(totalH)
  elseif currentTab == 'stats' then
    activePanel:hide()
    activePanel:setHeight(0)
    statsPanel:setMarginTop(0)
    statsPanel:show()
  else
    statsPanel:setMarginTop(4)
    statsPanel:show()
    activePanel:show()
    local contentH = 22
    if activeCount > 0 then
      contentH = contentH + (activeCount * 39)
    else
      contentH = contentH + 18
    end
    if condCount > 0 then
      contentH = contentH + (condCount * 19) + 4
    end
    local maxH = math.max(96, math.floor((tabContent:getHeight() or 210) * 0.52))
    activePanel:setHeight(math.min(maxH, math.max(44, contentH)))
  end
end

local function updateTabButtons()
  if not contentsPanel then return end
  local tabBar = contentsPanel:getChildById('tabBar')
  local activeBtn = tabBar:getChildById('tabActiveBtn')
  local cnt = countActiveBuffs()
  if activeBtn then
    activeBtn:setText(cnt > 0 and string.format('Ativos (%d)', cnt) or tr('Ativos'))
  end
  local map = {
    all = 'tabAllBtn',
    active = 'tabActiveBtn',
    stats = 'tabStatsBtn'
  }
  for k, id in pairs(map) do
    local b = tabBar:getChildById(id)
    if b then
      b:setOn(currentTab == k)
    end
  end

  local filterBar = contentsPanel:getChildById('tierFilterBar')
  if filterBar then
    local fMap = {
      all = 'filterAllBtn',
      t1 = 'filterT1Btn',
      t2 = 'filterT2Btn',
      t3 = 'filterT3Btn'
    }
    for k, id in pairs(fMap) do
      local fb = filterBar:getChildById(id)
      if fb then
        fb:setOn(currentTierFilter == k)
      end
    end
  end
end

local function rebuildActiveList(resetScroll)
  if not contentsPanel then return end
  local nowMs = nowMillis()
  local ordered = {}
  for k, buff in pairs(state.activeBuffs) do
    if buff.expiresAt > nowMs then
      if matchesTierFilter(buff.tier) then
        ordered[#ordered + 1] = buff
      end
    else
      state.activeBuffs[k] = nil
    end
  end
  table.sort(ordered, function(a, b)
    if a.startedAt ~= b.startedAt then
      return (a.startedAt or 0) > (b.startedAt or 0)
    end
    return tostring(a.k) < tostring(b.k)
  end)

  local conds = getConditionalSnapshots()
  if not hudWindow or not hudWindow:isVisible() then
    activeListDirty = true
    lastActiveOrderSig = nil
    return
  end
  activeListDirty = false

  local sigParts = {}
  for i = 1, #ordered do
    sigParts[i] = tostring(ordered[i].k)
  end
  local orderSig = table.concat(sigParts, '|') .. '#' .. tostring(#conds)

  local tabContent = contentsPanel:getChildById('tabContent')
  local activePanel = tabContent:getChildById('activePanel')
  local activeScroll = activePanel:getChildById('activeScroll')

  if not resetScroll and orderSig == lastActiveOrderSig and #ordered == lastActiveOrderedCount then
    local canInPlace = true
    for i = 1, #ordered do
      if not buffWidgets[ordered[i].k] then
        canInPlace = false
        break
      end
    end
    if canInPlace then
      local firstChild = activeScroll:getChildByIndex(1)
      if firstChild and not firstChild:isDestroyed() and firstChild.setText then
        firstChild:setText('PROCS & BUFFS (' .. #ordered .. ')')
      end
      for i = 1, #ordered do
        local b = ordered[i]
        updateBuffCardVisual(buffWidgets[b.k], b, nowMs)
      end
      updateConditionalsOnly()
      updateTabButtons()
      updateLayoutGeometry()
      return
    end
  end

  lastActiveOrderSig = orderSig
  lastActiveOrderedCount = #ordered

  local statsPanel = tabContent:getChildById('statsPanel')
  local activeSB = activePanel:getChildById('activeScrollBar')
  local statsScroll = statsPanel:getChildById('statsScroll')
  local statsSB = statsPanel:getChildById('statsScrollBar')
  local savedActive = resetScroll and 0 or (activeSB and tonumber(activeSB:getValue()) or 0)
  local savedStats = resetScroll and 0 or (statsSB and tonumber(statsSB:getValue()) or 0)

  activeScroll:destroyChildren()
  buffWidgets = {}
  condWidgets = {}

  local title = g_ui.createWidget('HiddenPowerSectionTitle', activeScroll)
  title:setText('PROCS & BUFFS (' .. #ordered .. ')')

  if #ordered == 0 then
    local empty = g_ui.createWidget('Label', activeScroll)
    empty:setText('Sem procs ativos no momento.')
    empty:setColor('#9aa4b2')
    empty:setFont('verdana-11px-rounded')
    empty:setHeight(16)
  else
    for _, buff in ipairs(ordered) do
      local card = g_ui.createWidget('HiddenPowerBuffCard', activeScroll)
      local track = card:getChildById('timerTrack')
      if track then
        track.onGeometryChange = function()
          if state.activeBuffs[buff.k] then
            updateBuffCardVisual(card, state.activeBuffs[buff.k], nowMillis())
          end
        end
      end
      updateBuffCardVisual(card, buff, nowMs)
      buffWidgets[buff.k] = card
    end
  end

  if #conds > 0 then
    local cTitle = g_ui.createWidget('HiddenPowerSectionTitle', activeScroll)
    cTitle:setText('CONDIÇÕES PASSIVAS')
    cTitle:setColor('#93c5fd')
    for _, c in ipairs(conds) do
      local row = g_ui.createWidget('HiddenPowerCondRow', activeScroll)
      row:getChildById('label'):setText(c.label)
      local val = row:getChildById('value')
      val:setText(c.active and c.activeText or c.inactiveText)
      val:setColor(c.active and c.color or '#6b7280')
      condWidgets[c.id] = row
    end
  end

  updateTabButtons()
  updateLayoutGeometry()

  local aLayout = activeScroll.getLayout and activeScroll:getLayout() or nil
  if aLayout and aLayout.update then pcall(function() aLayout:update() end) end
  if activeScroll.updateScrollBars then pcall(function() activeScroll:updateScrollBars() end) end
  if activeSB and not activeSB:isDestroyed() then
    if resetScroll then
      activeSB:setValue(0)
    elseif savedActive > 0 then
      activeSB:setValue(math.min(savedActive, tonumber(activeSB:getMaximum()) or 0))
    end
  end
  if statsSB and not statsSB:isDestroyed() and not resetScroll and savedStats > 0 then
    local gen = (statsScroll._scrollPreserveGen or 0) + 1
    statsScroll._scrollPreserveGen = gen
    scheduleEvent(function()
      if activeScroll and not activeScroll:isDestroyed() and activeSB and not activeSB:isDestroyed() and savedActive > 0 then
        if activeScroll.updateScrollBars then pcall(function() activeScroll:updateScrollBars() end) end
        activeSB:setValue(math.min(savedActive, tonumber(activeSB:getMaximum()) or 0))
      end
      if statsScroll and not statsScroll:isDestroyed() and statsScroll._scrollPreserveGen == gen and statsSB and not statsSB:isDestroyed() then
        if statsScroll.updateScrollBars then pcall(function() statsScroll:updateScrollBars() end) end
        statsSB:setValue(math.min(savedStats, tonumber(statsSB:getMaximum()) or 0))
      end
    end, 1)
  elseif activeSB and not activeSB:isDestroyed() and not resetScroll and savedActive > 0 then
    local aGen = (activeScroll._scrollPreserveGen or 0) + 1
    activeScroll._scrollPreserveGen = aGen
    scheduleEvent(function()
      if activeScroll and not activeScroll:isDestroyed() and activeScroll._scrollPreserveGen == aGen and activeSB and not activeSB:isDestroyed() then
        if activeScroll.updateScrollBars then pcall(function() activeScroll:updateScrollBars() end) end
        activeSB:setValue(math.min(savedActive, tonumber(activeSB:getMaximum()) or 0))
      end
    end, 1)
  end
end

local function rebuildStatsList(resetScroll)
  if not contentsPanel then return end
  local statusBar = contentsPanel:getChildById('statusBar')
  local classLbl = statusBar:getChildById('classLabel')
  local countLbl = statusBar:getChildById('itemCountLabel')

  local items = state.items or {}
  local tier1Items = {}
  local tier2Items = {}
  local tier3Items = {}
  for _, it in ipairs(items) do
    local t = tonumber(it.tier) or 1
    if t == 3 then
      tier3Items[#tier3Items + 1] = it
    elseif t == 2 then
      tier2Items[#tier2Items + 1] = it
    else
      tier1Items[#tier1Items + 1] = it
    end
  end

  classLbl:setText((state.vocName and #state.vocName > 0) and state.vocName or 'Super Classe')
  countLbl:setText(string.format('T1:%d | T2:%d | T3:%d', #tier1Items, #tier2Items, #tier3Items))

  local clsDisplay = (state.vocName and #state.vocName > 0) and state.vocName or 'Super Classe'
  if #items > 0 then
    local tipLines = { 'Relíquias compatíveis com ' .. clsDisplay .. ' (' .. #items .. '):' }
    for _, it in ipairs(items) do
      local t = tonumber(it.tier) or 1
      local tag = (t == 3) and '[T3]' or ((t == 2) and '[T2]' or '[T1]')
      local nextT = tonumber(it.nextTier)
      local nextTag = (nextT and nextT > t) and string.format(' (+T%d adormecido)', nextT) or ''
      tipLines[#tipLines + 1] = string.format('- %s %s: %s%s', tag, tostring(it.name or it.id), tostring(it.power or ''), nextTag)
    end
    tipLines[#tipLines + 1] = LORE_TOOLTIP
    statusBar:setTooltip(table.concat(tipLines, '\n'))
  else
    statusBar:setTooltip('Nenhum poder extraído no momento.\n' .. LORE_TOOLTIP)
  end

  local pLvl = tonumber(state.playerLevel) or 0
  local t2Bar = contentsPanel:getChildById('tier2StatusBar')
  local t2Lbl = t2Bar and t2Bar:getChildById('tier2StatusLabel')
  if t2Bar and t2Lbl then
    local reqLvl = tonumber(state.tier2ReqLevel) or 550
    local reqKills = tonumber(state.tier2ReqKills) or 30
    if state.tier2Unlocked then
      t2Lbl:setText('T2 Primordial (300-400): ATIVO')
      t2Lbl:setColor('#c084fc')
      t2Bar:setBorderColor('#7e22ce')
    elseif pLvl > 0 and pLvl < reqLvl then
      t2Lbl:setText(string.format('T2 Primordial: Nv. %d+', reqLvl))
      t2Lbl:setColor('#fca5a5')
      t2Bar:setBorderColor('#5c2828')
    elseif state.tier2BossKilled or tonumber(state.tier2Stage) == 3 then
      t2Lbl:setText('T2 Núcleo: Fale {primordial}')
      t2Lbl:setColor('#93c5fd')
      t2Bar:setBorderColor('#2b4c7e')
    elseif tonumber(state.tier2Stage) == 1 and tonumber(state.tier2Kills) < reqKills then
      t2Lbl:setText(string.format('T2 Sintonização: %d/%d', tonumber(state.tier2Kills) or 0, reqKills))
      t2Lbl:setColor('#fbbf24')
      t2Bar:setBorderColor('#5c481c')
    elseif tonumber(state.tier2Stage) == 2 or tonumber(state.tier2Kills) >= reqKills then
      t2Lbl:setText('T2 Catalisador: Santuário Solo!')
      t2Lbl:setColor('#fbbf24')
      t2Bar:setBorderColor('#5c481c')
    else
      t2Lbl:setText(string.format('T2 Primordial: Quest Lv %d+', reqLvl))
      t2Lbl:setColor('#fca5a5')
      t2Bar:setBorderColor('#5c2828')
    end
    t2Bar:setTooltip(LORE_TOOLTIP)
  end

  local t3Bar = contentsPanel:getChildById('tier3StatusBar')
  local t3Lbl = t3Bar and t3Bar:getChildById('tier3StatusLabel')
  if t3Bar and t3Lbl then
    local req3Lvl = tonumber(state.tier3ReqLevel) or 700
    local req3Kills = tonumber(state.tier3ReqKills) or 40
    if state.tier3Unlocked then
      t3Lbl:setText('T3 Astral (401+): ATIVO')
      t3Lbl:setColor('#ffb703')
      t3Bar:setBorderColor('#d97706')
    elseif not state.tier2Unlocked then
      t3Lbl:setText(string.format('T3 Astral: Requer T2 + Nv.%d+', req3Lvl))
      t3Lbl:setColor('#9aa4b2')
      t3Bar:setBorderColor('#2a303a')
    elseif pLvl > 0 and pLvl < req3Lvl then
      t3Lbl:setText(string.format('T3 Astral: Nv. %d+', req3Lvl))
      t3Lbl:setColor('#fca5a5')
      t3Bar:setBorderColor('#5c2828')
    elseif state.tier3BossKilled or tonumber(state.tier3Stage) == 3 then
      t3Lbl:setText('T3 Núcleo: Fale {astral}')
      t3Lbl:setColor('#93c5fd')
      t3Bar:setBorderColor('#2b4c7e')
    elseif tonumber(state.tier3Stage) == 1 and tonumber(state.tier3Kills) < req3Kills then
      t3Lbl:setText(string.format('T3 Sintonização: %d/%d', tonumber(state.tier3Kills) or 0, req3Kills))
      t3Lbl:setColor('#fbbf24')
      t3Bar:setBorderColor('#5c481c')
    elseif tonumber(state.tier3Stage) == 2 or tonumber(state.tier3Kills) >= req3Kills then
      t3Lbl:setText('T3 Catalisador: Santuário Astral!')
      t3Lbl:setColor('#fbbf24')
      t3Bar:setBorderColor('#5c481c')
    else
      t3Lbl:setText(string.format('T3 Astral: Quest Lv %d+', req3Lvl))
      t3Lbl:setColor('#fca5a5')
      t3Bar:setBorderColor('#5c2828')
    end
    t3Bar:setTooltip(LORE_TOOLTIP)
  end

  local statsPanel = contentsPanel:getChildById('tabContent'):getChildById('statsPanel')
  local statsScroll = statsPanel:getChildById('statsScroll')
  local statsSB = statsPanel:getChildById('statsScrollBar')

  local function buildStatsBody()
    statsScroll:destroyChildren()

  local st = state.stats or {}
  local anyStat = false

  for _, grp in ipairs(STAT_GROUPS) do
    local rows = {}
    for _, ent in ipairs(grp.entries) do
      local val = st[ent.key]
      if ent.boolText then
        if val == true then
          rows[#rows + 1] = { label = ent.label, text = ent.boolText, color = ent.color or grp.color }
        end
      elseif type(val) == 'number' and val ~= 0 then
        local txt = string.format(ent.fmt, val)
        if ent.key == 'speed' and st.capBonusActive and (tonumber(st.capSpeedBonus) or 0) > 0 then
          txt = string.format('+%d (+%d)', val, tonumber(st.capSpeedBonus) or 0)
        elseif ent.key == 'dodgePct' and st.capBonusActive and (tonumber(st.capDodgeBonus) or 0) > 0 then
          txt = string.format('+%d%% (+%d%%)', val, tonumber(st.capDodgeBonus) or 0)
        end
        rows[#rows + 1] = { label = ent.label, text = txt, color = ent.color or grp.color }
      end
    end
    if #rows > 0 then
      anyStat = true
      local sec = g_ui.createWidget('HiddenPowerSectionTitle', statsScroll)
      sec:setText(grp.title)
      sec:setColor(grp.color)
      for _, r in ipairs(rows) do
        local row = g_ui.createWidget('HiddenPowerStatRow', statsScroll)
        row:getChildById('label'):setText(r.label)
        local valW = row:getChildById('value')
        valW:setText(r.text)
        valW:setColor(r.color)
      end
    end
  end

    if not anyStat then
      local empty = g_ui.createWidget('Label', statsScroll)
      empty:setText('Nenhum poder extraído.\nEquipe relíquias compatíveis.')
      empty:setColor('#9aa4b2')
      empty:setFont('verdana-11px-rounded')
      empty:setTextWrap(true)
      empty:setHeight(28)
    end

    local function renderItemSection(titleText, titleColor, list, defaultPowerColor)
      if #list == 0 then return end
      local itemTitle = g_ui.createWidget('HiddenPowerSectionTitle', statsScroll)
      itemTitle:setText(titleText .. ' (' .. #list .. ')')
      itemTitle:setColor(titleColor)
      for _, it in ipairs(list) do
        local row = g_ui.createWidget('HiddenPowerItemRow', statsScroll)
        local icon = row:getChildById('itemIcon')
        if icon then
          icon:setItemId(tonumber(it.cid) or tonumber(it.id) or 0)
        end
        local powerLbl = row:getChildById('itemPower')
        local nameLbl = row:getChildById('itemName')
        local nextT = tonumber(it.nextTier)
        local curT = tonumber(it.tier) or 1
        if it.locked then
          row:setBackgroundColor('#241416')
          row:setBorderColor('#5c2828')
          powerLbl:setColor('#fca5a5')
          powerLbl:setText('[BLOQUEADO] ' .. tostring(it.power or 'Requer Despertar'))
        else
          powerLbl:setColor(defaultPowerColor)
          local pText = tostring(it.power or 'Poder Oculto')
          if nextT and nextT > curT then
            pText = string.format('%s [+T%d adorm.]', pText, nextT)
          end
          powerLbl:setText(pText)
        end
        nameLbl:setText(tostring(it.name or ('ID ' .. tostring(it.id))))
        if row.setTooltip then
          local tip = string.format('%s\nTier ativo: T%d - %s', tostring(it.name or ''), curT, tostring(it.power or ''))
          if nextT and nextT > curT then
            local reqDesc = (nextT == 3) and 'Quest Despertar Astral ({astral} | Requer Quest T2 + Nv. 700+)' or 'Quest Despertar Primordial ({primordial} | Requer Nv. 550+)'
            tip = tip .. string.format('\nEvolução disponível: Tier %d (%s)', nextT, reqDesc)
          end
          row:setTooltip(tip)
        end
      end
    end

    if currentTierFilter == 'all' or currentTierFilter == 't1' then
      if #tier1Items > 0 then
        renderItemSection('RELÍQUIAS TIER 1 (< 300)', '#4ade80', tier1Items, '#86efac')
      elseif currentTierFilter == 't1' then
        local e1 = g_ui.createWidget('Label', statsScroll)
        e1:setText('Nenhuma relíquia Tier 1 (< 300) equipada.')
        e1:setColor('#9aa4b2')
        e1:setFont('verdana-11px-rounded')
        e1:setTextWrap(true)
        e1:setHeight(18)
      end
    end
    if currentTierFilter == 'all' or currentTierFilter == 't2' then
      local t2Color = state.tier2Unlocked and '#c084fc' or '#fca5a5'
      if #tier2Items > 0 then
        renderItemSection('RELÍQUIAS TIER 2 (300-400)', t2Color, tier2Items, '#e9d5ff')
      elseif currentTierFilter == 't2' then
        local e2 = g_ui.createWidget('Label', statsScroll)
        e2:setText('Nenhuma relíquia Tier 2 (300-400) equipada.')
        e2:setColor('#9aa4b2')
        e2:setFont('verdana-11px-rounded')
        e2:setTextWrap(true)
        e2:setHeight(18)
      end
    end
    if currentTierFilter == 'all' or currentTierFilter == 't3' then
      local t3Color = state.tier3Unlocked and '#ffb703' or '#fca5a5'
      if #tier3Items > 0 then
        renderItemSection('RELÍQUIAS TIER 3 (401+)', t3Color, tier3Items, '#fde68a')
      elseif currentTierFilter == 't3' then
        local e3 = g_ui.createWidget('Label', statsScroll)
        e3:setText('Nenhuma relíquia Tier 3 (401+) equipada.')
        e3:setColor('#9aa4b2')
        e3:setFont('verdana-11px-rounded')
        e3:setTextWrap(true)
        e3:setHeight(18)
      end
    end
  end

  if resetScroll then
    buildStatsBody()
    if statsSB and not statsSB:isDestroyed() then statsSB:setValue(0) end
  else
    preserveScrollDuring(statsScroll, statsSB, buildStatsBody)
  end
end

local TIER_PULSE_PALETTE = {
  [1] = {
    bMin = { 22, 163, 74, 132 },   -- #16a34a
    bMax = { 74, 222, 128, 255 },  -- #4ade80
    gMin = { 34, 197, 94, 12 },
    gMax = { 34, 197, 94, 42 }
  },
  [2] = {
    bMin = { 147, 51, 234, 136 },  -- #9333ea
    bMax = { 192, 132, 252, 255 }, -- #c084fc
    gMin = { 168, 85, 247, 14 },
    gMax = { 168, 85, 247, 44 }
  },
  [3] = {
    bMin = { 234, 88, 12, 144 },   -- #ea580c
    bMax = { 255, 183, 3, 255 },   -- #ffb703
    gMin = { 245, 158, 11, 16 },
    gMax = { 245, 158, 11, 50 }
  }
}

local function lerpColorHex(c1, c2, t)
  local r = math.floor(c1[1] + (c2[1] - c1[1]) * t + 0.5)
  local g = math.floor(c1[2] + (c2[2] - c1[2]) * t + 0.5)
  local b = math.floor(c1[3] + (c2[3] - c1[3]) * t + 0.5)
  local a = math.floor(c1[4] + (c2[4] - c1[4]) * t + 0.5)
  return string.format('#%02x%02x%02x%02x', r, g, b, a)
end

local function computePulseColors(t)
  local out = {}
  for tier, pal in pairs(TIER_PULSE_PALETTE) do
    out[tier] = {
      border = lerpColorHex(pal.bMin, pal.bMax, t),
      bg = lerpColorHex(pal.gMin, pal.gMax, t)
    }
  end
  return out
end

local function getCurrentPulseFactor()
  local phase = (nowMillis() % PULSE_PERIOD_MS) / PULSE_PERIOD_MS
  return 0.5 - 0.5 * math.cos(phase * 2 * math.pi)
end

local function stopPulseTick()
  if pulseEvent then
    removeEvent(pulseEvent)
    pulseEvent = nil
  end
end

local function destroyHiddenPowerFrames(widget)
  if not widget or widget:isDestroyed() then
    return
  end
  if widget.getChildren then
    local children = widget:getChildren()
    if type(children) == 'table' then
      for i = #children, 1, -1 do
        local ch = children[i]
        if ch and not ch:isDestroyed() and ch.getId and ch:getId() == 'hiddenPowerFrame' then
          ch:hide()
          ch:destroy()
        end
      end
      return
    end
  end
  if widget.getChildById then
    for _ = 1, 4 do
      local ch = widget:getChildById('hiddenPowerFrame')
      if not ch or ch:isDestroyed() then
        break
      end
      ch:setId('hiddenPowerFrame_removed')
      ch:hide()
      ch:destroy()
    end
  end
end

local function getActiveTierForClientId(cid)
  if not isSuperPromoted or not cid or cid <= 0 then
    return nil
  end
  local tiers = tierCatalog[cid]
  if not tiers then
    return nil
  end
  if type(tiers) == 'table' then
    -- Sempre prioriza o maior Tier efetivamente desbloqueado no personagem
    if tiers[3] and state.tier2Unlocked and state.tier3Unlocked then
      return 3
    elseif tiers[2] and state.tier2Unlocked then
      return 2
    elseif tiers[1] then
      return 1
    end
    return nil
  end
  if tiers == 1 then
    return 1
  elseif tiers == 2 then
    return state.tier2Unlocked and 2 or nil
  elseif tiers == 3 then
    return (state.tier2Unlocked and state.tier3Unlocked) and 3 or nil
  end
  return nil
end

local function onPulseTick()
  if not isSuperPromoted or next(framedWidgets) == nil then
    stopPulseTick()
    return
  end
  local colors = computePulseColors(getCurrentPulseFactor())
  local toRemove = nil
  for widget, info in pairs(framedWidgets) do
    local frame = info and info.frame
    if not widget or widget:isDestroyed() or not frame or frame:isDestroyed() then
      if widget and not widget:isDestroyed() then
        destroyHiddenPowerFrames(widget)
      elseif frame and not frame:isDestroyed() then
        frame:hide()
        frame:destroy()
      end
      toRemove = toRemove or {}
      toRemove[#toRemove + 1] = widget
    else
      local item = widget.getItem and widget:getItem() or nil
      local cid = item and item.getId and tonumber(item:getId()) or 0
      local liveTier = getActiveTierForClientId(cid)
      if not liveTier then
        destroyHiddenPowerFrames(widget)
        toRemove = toRemove or {}
        toRemove[#toRemove + 1] = widget
      else
        if liveTier ~= info.tier then
          info.tier = liveTier
        end
        if widget:isVisible() then
          if not frame:isVisible() then
            frame:show()
          end
          local c = colors[liveTier]
          if c then
            if info.lastBorder ~= c.border then
              info.lastBorder = c.border
              frame:setBorderColor(c.border)
            end
            if info.lastBg ~= c.bg then
              info.lastBg = c.bg
              frame:setBackgroundColor(c.bg)
            end
          end
        end
      end
    end
  end
  if toRemove then
    for _, w in ipairs(toRemove) do
      framedWidgets[w] = nil
    end
    if next(framedWidgets) == nil then
      stopPulseTick()
    end
  end
end

local function ensurePulseTickRunning()
  if pulseEvent or not isSuperPromoted or next(framedWidgets) == nil then
    return
  end
  pulseEvent = cycleEvent(onPulseTick, PULSE_INTERVAL_MS)
end

local WEB_INVENTORY_SLOT_NAMES = {
  'helmet', 'amulet', 'backpack', 'armor', 'shield',
  'sword', 'legs', 'boots', 'ring', 'tools'
}
local WEB_INVENTORY_SLOT_SET = {}
for _, slotName in ipairs(WEB_INVENTORY_SLOT_NAMES) do
  WEB_INVENTORY_SLOT_SET[slotName] = true
end

local function isEligibleItemWidget(widget)
  if not widget or widget:isDestroyed() or (widget.isVirtual and widget:isVirtual()) then
    return false
  end
  local p = widget.getParent and widget:getParent() or nil
  if not p or p:isDestroyed() then
    return false
  end
  local pid = p.getId and p:getId() or nil
  if pid == 'inventoryPanel' then
    return true
  end
  local wid = widget.getId and widget:getId() or nil
  if wid == 'item' and pid and WEB_INVENTORY_SLOT_SET[pid] then
    local gp = p.getParent and p:getParent() or nil
    if gp and not gp:isDestroyed() and gp.getId and gp:getId() == 'onPanel' then
      return true
    end
  end
  local gp = p.getParent and p:getParent() or nil
  if gp and not gp:isDestroyed() then
    if gp.containerWindow then
      return true
    end
    if pid == 'contentsPanel' then
      local gpid = gp.getId and gp:getId() or nil
      if type(gpid) == 'string' and gpid:match('^container%d+$') then
        return true
      end
      local hasStyle = not gp.getStyle or gp:getStyle() ~= nil
      local gpStyle = (hasStyle and gp.getStyleName) and gp:getStyleName() or nil
      if gpStyle == 'ContainerWindow' then
        return true
      end
    end
  end
  return false
end

local function updateItemWidgetFrame(widget)
  if not widget or widget:isDestroyed() then
    if widget then
      framedWidgets[widget] = nil
    end
    return
  end
  if not isEligibleItemWidget(widget) then
    if framedWidgets[widget] then
      destroyHiddenPowerFrames(widget)
      framedWidgets[widget] = nil
      if next(framedWidgets) == nil then
        stopPulseTick()
      end
    end
    return
  end
  local item = widget.getItem and widget:getItem() or nil
  local cid = item and item.getId and tonumber(item:getId()) or 0
  local tier = getActiveTierForClientId(cid)

  if not tier then
    if framedWidgets[widget] or (widget.getChildById and widget:getChildById('hiddenPowerFrame')) then
      destroyHiddenPowerFrames(widget)
    end
    framedWidgets[widget] = nil
    if next(framedWidgets) == nil then
      stopPulseTick()
    end
    return
  end

  local frame = widget.getChildById and widget:getChildById('hiddenPowerFrame') or nil
  local existing = framedWidgets[widget]
  if existing and existing.tier == tier and frame and not frame:isDestroyed() and existing.frame == frame then
    ensurePulseTickRunning()
    return
  end
  if not frame or frame:isDestroyed() then
    destroyHiddenPowerFrames(widget)
    frame = g_ui.createWidget('HiddenPowerItemFrame', widget)
    frame:setId('hiddenPowerFrame')
  end
  local pal = TIER_PULSE_PALETTE[tier]
  local factor = getCurrentPulseFactor()
  frame:setBorderColor(lerpColorHex(pal.bMin, pal.bMax, factor))
  frame:setBackgroundColor(lerpColorHex(pal.gMin, pal.gMax, factor))
  frame:show()
  framedWidgets[widget] = { frame = frame, tier = tier }
  ensurePulseTickRunning()
end

local function clearAllItemFrames()
  for widget, info in pairs(framedWidgets) do
    local frame = info and info.frame
    if frame and not frame:isDestroyed() then
      frame:hide()
      frame:destroy()
    end
    if widget and not widget:isDestroyed() then
      destroyHiddenPowerFrames(widget)
    end
  end
  if g_game and g_game.getContainers then
    for _, cont in pairs(g_game.getContainers() or {}) do
      local panel = cont and cont.itemsPanel
      if panel and not panel:isDestroyed() and panel.getChildren then
        for _, child in ipairs(panel:getChildren() or {}) do
          destroyHiddenPowerFrames(child)
        end
      end
    end
  end
  framedWidgets = {}
  stopPulseTick()
end

local function refreshAllItemFrames()
  if not isSuperPromoted then
    clearAllItemFrames()
    return
  end

  local seen = {}
  for widget, _ in pairs(framedWidgets) do
    seen[widget] = true
  end

  local invMod = modules and modules.game_inventory
  local invPanel = invMod and invMod.inventoryPanel
  if not invPanel and modules and modules.game_interface and modules.game_interface.getRootPanel then
    local rp = modules.game_interface.getRootPanel()
    if rp and not rp:isDestroyed() and rp.recursiveGetChildById then
      invPanel = rp:recursiveGetChildById('inventoryPanel')
    end
  end
  if invPanel and not invPanel:isDestroyed() then
    for slot = 1, 10 do
      local w = invPanel:getChildById('slot' .. slot)
      if w then
        seen[w] = true
      end
    end
  end

  local onPanel = invMod and invMod.inventoryController and invMod.inventoryController.ui and invMod.inventoryController.ui.onPanel
  if not onPanel and modules and modules.game_interface and modules.game_interface.getMainRightPanel then
    local mrp = modules.game_interface.getMainRightPanel()
    if mrp and not mrp:isDestroyed() and mrp.recursiveGetChildById then
      onPanel = mrp:recursiveGetChildById('onPanel')
    end
  end
  if onPanel and not onPanel:isDestroyed() then
    for _, slotName in ipairs(WEB_INVENTORY_SLOT_NAMES) do
      local slotBox = onPanel:getChildById(slotName)
      if slotBox and not slotBox:isDestroyed() and slotBox.getChildById then
        local w = slotBox:getChildById('item')
        if w then
          seen[w] = true
        end
      end
    end
  end

  if g_game and g_game.getContainers then
    for _, cont in pairs(g_game.getContainers() or {}) do
      local panel = cont and cont.itemsPanel
      if panel and not panel:isDestroyed() and panel.getChildren then
        for _, child in ipairs(panel:getChildren() or {}) do
          seen[child] = true
        end
      end
    end
  end

  for widget, _ in pairs(seen) do
    if widget and not widget:isDestroyed() then
      updateItemWidgetFrame(widget)
    else
      framedWidgets[widget] = nil
    end
  end
end

local containerRefreshEvent = nil
local containerDelayedSweepEvent = nil
local pendingDirtyContainers = {}
local pendingFullFrameRefresh = false

local function stopContainerRefreshEvents()
  if containerRefreshEvent then
    removeEvent(containerRefreshEvent)
    containerRefreshEvent = nil
  end
  if containerDelayedSweepEvent then
    removeEvent(containerDelayedSweepEvent)
    containerDelayedSweepEvent = nil
  end
  pendingDirtyContainers = {}
  pendingFullFrameRefresh = false
end

local function refreshContainerWidgetFrames(cont)
  if not cont then
    return
  end
  local panel = cont.itemsPanel
  if panel and not panel:isDestroyed() and panel.getChildren then
    for _, child in ipairs(panel:getChildren() or {}) do
      if child and not child:isDestroyed() then
        updateItemWidgetFrame(child)
      else
        framedWidgets[child] = nil
      end
    end
  end
end

local function scheduleContainerRefresh(container)
  if not isSuperPromoted then
    return
  end
  if container then
    pendingDirtyContainers[container] = true
  else
    pendingFullFrameRefresh = true
  end
  if not containerRefreshEvent then
    containerRefreshEvent = scheduleEvent(function()
      containerRefreshEvent = nil
      if not isSuperPromoted then
        pendingDirtyContainers = {}
        pendingFullFrameRefresh = false
        return
      end
      if pendingFullFrameRefresh then
        pendingDirtyContainers = {}
        pendingFullFrameRefresh = false
        refreshAllItemFrames()
      else
        local dirty = pendingDirtyContainers
        pendingDirtyContainers = {}
        for cont in pairs(dirty) do
          refreshContainerWidgetFrames(cont)
        end
      end
    end, 90)
  end
end

local function onAnyContainerOpen(container)
  scheduleContainerRefresh(container)
end

local function onAnyContainerChanged(container)
  scheduleContainerRefresh(container)
end

local function onAnyContainerUpdated(container, slot, item, oldItem)
  if item and oldItem and item.getId and oldItem.getId and item:getId() == oldItem:getId() then
    return
  end
  scheduleContainerRefresh(container)
end

local function onAnyContainerClosed(container)
  if container then
    pendingDirtyContainers[container] = nil
  end
  if container and container.itemsPanel and not container.itemsPanel:isDestroyed() and container.itemsPanel.getChildren then
    for _, child in ipairs(container.itemsPanel:getChildren() or {}) do
      framedWidgets[child] = nil
      destroyHiddenPowerFrames(child)
    end
  end
  if next(framedWidgets) == nil then
    stopPulseTick()
  end
end

local function onLocalInventoryChange(player, slot, item, oldItem)
  if item and oldItem and item.getId and oldItem.getId and item:getId() == oldItem:getId() then
    return
  end
  scheduleContainerRefresh(nil)
end

local function stopTick()
  if tickEvent then
    removeEvent(tickEvent)
    tickEvent = nil
  end
end

local function onTick()
  if not isSuperPromoted then
    stopTick()
    return
  end

  local nowMs = nowMillis()
  local expiredAny = false
  for k, buff in pairs(state.activeBuffs) do
    if nowMs >= buff.expiresAt then
      state.activeBuffs[k] = nil
      expiredAny = true
    elseif hudWindow and hudWindow:isVisible() and buffWidgets[k] then
      updateBuffCardVisual(buffWidgets[k], buff, nowMs)
    end
  end

  if expiredAny then
    rebuildActiveList()
  end

  if next(state.activeBuffs) == nil then
    stopTick()
  end
end

local function ensureTickRunning()
  if tickEvent or not isSuperPromoted or next(state.activeBuffs) == nil then
    return
  end
  tickEvent = cycleEvent(onTick, TICK_INTERVAL_MS)
end

local function applySuperVisibility(enable)
  isSuperPromoted = (enable == true)
  if not topMenuButton or not hudWindow then return end

  if isSuperPromoted then
    topMenuButton:show()
    safeUpdateButtonsOrder()
    local wasClosed = hudWindow:getSettings('closed')
    if wasClosed ~= true then
      hudWindow:open(true)
      topMenuButton:setOn(true)
    else
      hudWindow:close(true)
      topMenuButton:setOn(false)
    end
  else
    stopTick()
    tierCatalog = {}
    clearAllItemFrames()
    currentTierFilter = 'all'
    state.playerLevel = 0
    state.tier2Unlocked = false
    state.tier2Stage = 0
    state.tier2Kills = 0
    state.tier2BossKilled = false
    state.tier2LevelOk = false
    state.tier3Unlocked = false
    state.tier3Stage = 0
    state.tier3Kills = 0
    state.tier3BossKilled = false
    state.tier3LevelOk = false
    state.activeBuffs = {}
    state.items = {}
    state.stats = {}
    hudWindow:close(true)
    topMenuButton:setOn(false)
    topMenuButton:hide()
    safeUpdateButtonsOrder()
  end
end

local function upsertBuff(evt, skipRebuild)
  if type(evt) ~= 'table' or not evt.k then
    return false
  end
  local k = tostring(evt.k)
  local dur = math.max(0, tonumber(evt.dur) or 0)
  local rem = (evt.rem ~= nil) and math.max(0, tonumber(evt.rem) or 0) or dur
  if dur <= 0 or rem <= 0 then
    local existed = state.activeBuffs[k] ~= nil
    state.activeBuffs[k] = nil
    if not skipRebuild and existed then
      rebuildActiveList()
    end
    return existed
  end

  local nowMs = nowMillis()
  local existing = state.activeBuffs[k]
  local needRebuild = (existing == nil)
  state.activeBuffs[k] = {
    k = k,
    name = utf8ToLatin1(tostring(evt.name or (existing and existing.name) or k)),
    info = utf8ToLatin1(tostring(evt.info or '')),
    cat = tostring(evt.cat or (existing and existing.cat) or 'proc'),
    dur = dur,
    startedAt = existing and existing.startedAt or nowMs,
    expiresAt = nowMs + rem,
    tier = tonumber(evt.tier) or (existing and existing.tier) or 1,
    stacks = tonumber(evt.stacks) or 0,
    maxStacks = tonumber(evt.maxStacks) or 0,
    val = tonumber(evt.val)
  }

  ensureTickRunning()
  if not skipRebuild then
    if needRebuild or not buffWidgets[k] then
      rebuildActiveList()
    else
      updateBuffCardVisual(buffWidgets[k], state.activeBuffs[k], nowMs)
    end
  end
  return true
end

local function handleDecodedMessage(data)
  if type(data) ~= 'table' then
    return
  end

  if data.t == 's' then
    if data.super ~= true then
      applySuperVisibility(false)
      return
    end
    state.vocId = tonumber(data.vocId) or 0
    state.vocName = utf8ToLatin1(tostring(data.vocName or ''))
    state.playerLevel = tonumber(data.playerLevel) or 0
    state.tier2Unlocked = (data.tier2Unlocked == true)
    state.tier2Stage = tonumber(data.tier2Stage) or 0
    state.tier2Kills = tonumber(data.tier2Kills) or 0
    state.tier2ReqKills = tonumber(data.tier2ReqKills) or 30
    state.tier2ReqLevel = tonumber(data.tier2ReqLevel) or 550
    state.tier2BossKilled = (data.tier2BossKilled == true)
    state.tier2LevelOk = (data.tier2LevelOk == true)
    state.tier3Unlocked = (data.tier3Unlocked == true)
    state.tier3Stage = tonumber(data.tier3Stage) or 0
    state.tier3Kills = tonumber(data.tier3Kills) or 0
    state.tier3ReqKills = tonumber(data.tier3ReqKills) or 40
    state.tier3ReqLevel = tonumber(data.tier3ReqLevel) or 700
    state.tier3BossKilled = (data.tier3BossKilled == true)
    state.tier3LevelOk = (data.tier3LevelOk == true)
    state.items = {}
    if type(data.items) == 'table' then
      for _, it in ipairs(data.items) do
        if type(it) == 'table' then
          state.items[#state.items + 1] = {
            id = tonumber(it.id) or 0,
            cid = tonumber(it.cid) or 0,
            name = utf8ToLatin1(tostring(it.name or '')),
            power = utf8ToLatin1(tostring(it.power or '')),
            tier = tonumber(it.tier) or 1,
            locked = (it.locked == true)
          }
        end
      end
    end
    state.stats = type(data.stats) == 'table' and data.stats or {}

    local nowMs = nowMillis()
    local nextBuffs = {}
    -- Preserva buffs locais ainda vivos se nao houver conflito, e concilia os recebidos do servidor
    for k, b in pairs(state.activeBuffs) do
      if b.expiresAt > nowMs and k:sub(1, 7) ~= 'charge:' and k ~= 'barrier' and k ~= 'potion_fury' and k ~= 'last_stand' then
        nextBuffs[k] = b
      end
    end
    state.activeBuffs = nextBuffs
    if type(data.buffs) == 'table' then
      for _, b in ipairs(data.buffs) do
        upsertBuff(b, true)
      end
    end

    if type(data.tierMap) == 'table' then
      local nextCat = {}
      local function addTierBucket(arr, tNum)
        if type(arr) ~= 'table' then return end
        for _, cid in ipairs(arr) do
          local n = tonumber(cid)
          if n and n > 0 then
            local ent = nextCat[n]
            if not ent then
              ent = {}
              nextCat[n] = ent
            end
            ent[tNum] = true
          end
        end
      end
      addTierBucket(data.tierMap.t1, 1)
      addTierBucket(data.tierMap.t2, 2)
      addTierBucket(data.tierMap.t3, 3)
      tierCatalog = nextCat
    end

    applySuperVisibility(true)
    refreshAllItemFrames()
    rebuildStatsList()
    rebuildActiveList()
    ensureTickRunning()
  elseif data.t == 'b' then
    if not isSuperPromoted then
      return
    end
    upsertBuff(data, false)
  elseif data.t == 'u' then
    if not isSuperPromoted or not data.k then
      return
    end
    local k = tostring(data.k)
    local existing = state.activeBuffs[k]
    if existing then
      local rem = tonumber(data.rem)
      if rem ~= nil then
        if rem <= 0 then
          state.activeBuffs[k] = nil
          rebuildActiveList()
          return
        end
        existing.expiresAt = nowMillis() + rem
      end
      if data.info ~= nil then
        existing.info = utf8ToLatin1(tostring(data.info))
      end
      if data.val ~= nil then
        existing.val = tonumber(data.val)
      end
      if hudWindow and hudWindow:isVisible() and buffWidgets[k] then
        updateBuffCardVisual(buffWidgets[k], existing, nowMillis())
      end
    end
  elseif data.t == 'batch' then
    if not isSuperPromoted or type(data.evts) ~= 'table' then
      return
    end
    local needRebuild = false
    for i = 1, #data.evts do
      local evt = data.evts[i]
      if type(evt) == 'table' then
        if evt.t == 'b' then
          local had = (evt.k ~= nil) and (state.activeBuffs[tostring(evt.k)] ~= nil)
          upsertBuff(evt, true)
          if not had or not buffWidgets[tostring(evt.k or '')] then
            needRebuild = true
          end
        elseif evt.t == 'u' and evt.k then
          local k = tostring(evt.k)
          local existing = state.activeBuffs[k]
          if existing then
            local rem = tonumber(evt.rem)
            if rem ~= nil then
              if rem <= 0 then
                state.activeBuffs[k] = nil
                needRebuild = true
              else
                existing.expiresAt = nowMillis() + rem
              end
            end
            if evt.info ~= nil then
              existing.info = utf8ToLatin1(tostring(evt.info))
            end
            if evt.val ~= nil then
              existing.val = tonumber(evt.val)
            end
          end
        end
      end
    end
    if needRebuild or activeListDirty then
      rebuildActiveList()
    elseif hudWindow and hudWindow:isVisible() then
      local nowMs = nowMillis()
      for i = 1, #data.evts do
        local evt = data.evts[i]
        local k = evt and evt.k and tostring(evt.k)
        if k and state.activeBuffs[k] and buffWidgets[k] then
          updateBuffCardVisual(buffWidgets[k], state.activeBuffs[k], nowMs)
        end
      end
    end
  elseif data.t == 'c' then
    if not isSuperPromoted then
      return
    end
    state.stats = state.stats or {}
    state.stats.capBonusActive = (data.capActive == true)
    rebuildStatsList()
    updateConditionalsOnly()
  elseif data.t == 'clear' then
    state.activeBuffs = {}
    stopTick()
    if isSuperPromoted then
      rebuildActiveList()
    end
  end
end

local function reassembleChunk(buffer)
  if type(buffer) ~= 'string' or buffer:sub(1, 2) ~= 'C|' then
    return buffer
  end
  local seqStr, idxStr, totalStr, part = buffer:match('^C|(%d+)|(%d+)|(%d+)|(.*)$')
  local seq = tonumber(seqStr)
  local idx = tonumber(idxStr)
  local total = tonumber(totalStr)
  if not seq or not idx or not total or total < 1 or idx < 1 or idx > total then
    return nil
  end
  local entry = chunkBuffers[seq]
  if not entry then
    local count = 0
    for _ in pairs(chunkBuffers) do count = count + 1 end
    if count >= 4 then chunkBuffers = {} end
    entry = { total = total, received = 0, parts = {} }
    chunkBuffers[seq] = entry
  end
  if entry.parts[idx] == nil then
    entry.parts[idx] = part
    entry.received = entry.received + 1
  end
  if entry.received >= entry.total then
    chunkBuffers[seq] = nil
    local merged = {}
    for i = 1, entry.total do
      merged[#merged + 1] = entry.parts[i] or ''
    end
    return table.concat(merged)
  end
  return nil
end

local function onExtendedOpcode(protocol, opcode, buffer)
  if opcode ~= OPCODE_HIDDEN_POWERS then
    return
  end
  local fullBuffer = reassembleChunk(buffer)
  if not fullBuffer then
    return
  end
  local ok, data = pcall(json.decode, fullBuffer)
  if ok and type(data) == 'table' then
    handleDecodedMessage(data)
  end
end

local function onSuperPromoSync(spState, rawData)
  if type(spState) ~= 'table' then return end
  local sid = tonumber(spState.superId) or 0
  local vid = tonumber(spState.vocationId) or 0
  if (sid >= 11 and sid <= 19) or sid == 22 or sid == 23 or sid == 24 or vid == 24 then
    local effVoc = (vid == 24 or sid == 24) and 24 or sid
    if not isSuperPromoted or (effVoc > 0 and effVoc ~= state.vocId and state.vocId ~= 24) then
      sendPayload({ action = 'hello' })
    end
  elseif isSuperPromoted then
    applySuperVisibility(false)
  end
end

local function onLocalConditionCheck()
  if isSuperPromoted and hudWindow and hudWindow:isVisible() then
    updateConditionalsOnly()
  end
end

local function onGameStart()
  stopContainerRefreshEvents()
  chunkBuffers = {}
  tierCatalog = {}
  clearAllItemFrames()
  state.activeBuffs = {}
  state.items = {}
  state.stats = {}
  activeListDirty = false
  lastActiveOrderSig = nil
  lastActiveOrderedCount = -1
  applySuperVisibility(false)
  local sp = Spells or (modules.gamelib and modules.gamelib.Spells)
  local vocId = 0
  if sp and sp.getSuperPromotionState then
    local st = sp.getSuperPromotionState()
    vocId = st and tonumber(st.superId) or 0
  elseif sp and sp.getEffectivePrimaryVocationId then
    vocId = tonumber(sp.getEffectivePrimaryVocationId()) or 0
  end
  if (vocId >= 11 and vocId <= 19) or vocId == 22 or vocId == 23 or vocId == 24 then
    sendPayload({ action = 'hello' })
  end
end

local function onGameEnd()
  stopContainerRefreshEvents()
  chunkBuffers = {}
  tierCatalog = {}
  applySuperVisibility(false)
end

function init()
  ProtocolGame.registerExtendedOpcode(OPCODE_HIDDEN_POWERS, onExtendedOpcode)
  local function logHookErr(hookName, err)
    if g_logger and g_logger.error then
      g_logger.error('[HiddenPowers] ' .. hookName .. ' error: ' .. tostring(err))
    end
  end
  local function isInvSlotWidget(w)
    if not w or (w.isDestroyed and w:isDestroyed()) then return false end
    local parent = w.getParent and w:getParent() or nil
    local pid = (parent and parent.getId) and parent:getId() or nil
    return pid == 'inventoryPanel' or (pid ~= nil and WEB_INVENTORY_SLOT_SET[pid] == true)
  end
  if UIItem then
    origUIItemOnItemChange = UIItem.onItemChange
    UIItem.onItemChange = function(self, ...)
      local invTrace = g_dragTraceEnabled and isInvSlotWidget(self) and dragTraceLog
      if invTrace then dragTraceLog('hiddenpowers.onItemChange:start', dragTraceFormatWidget(self)) end
      if origUIItemOnItemChange then
        local ok, err = pcall(origUIItemOnItemChange, self, ...)
        if not ok then logHookErr('UIItem.onItemChange', err) end
      end
      local okF, errF = pcall(updateItemWidgetFrame, self)
      if not okF then logHookErr('updateItemWidgetFrame', errF) end
      if invTrace then dragTraceLog('hiddenpowers.onItemChange:done', dragTraceFormatWidget(self)) end
    end
    origUIItemOnDestroy = UIItem.onDestroy
    UIItem.onDestroy = function(self, ...)
      local invTrace = g_dragTraceEnabled and (self and (self._isInventoryDrag or isInvSlotWidget(self))) and dragTraceLog
      if invTrace then dragTraceLog('hiddenpowers.onDestroy:start', dragTraceFormatWidget(self)) end
      framedWidgets[self] = nil
      if next(framedWidgets) == nil then
        stopPulseTick()
      end
      if origUIItemOnDestroy then
        local ok, err = pcall(origUIItemOnDestroy, self, ...)
        if not ok then logHookErr('UIItem.onDestroy', err) end
      end
      if invTrace then dragTraceLog('hiddenpowers.onDestroy:done', dragTraceFormatWidget(self)) end
    end
  end
  if Container then
    connect(Container, {
      onOpen = onAnyContainerOpen,
      onClose = onAnyContainerClosed,
      onSizeChange = onAnyContainerChanged,
      onUpdateItem = onAnyContainerUpdated,
      onAddItem = onAnyContainerChanged,
      onRemoveItem = onAnyContainerChanged
    })
  end
  connect(g_game, { onGameStart = onGameStart, onGameEnd = onGameEnd })
  connect(LocalPlayer, {
    onHealthChange = onLocalConditionCheck,
    onManaChange = onLocalConditionCheck,
    onStatesChange = onLocalConditionCheck,
    onInventoryChange = onLocalInventoryChange
  })

  if modules.client_topmenu and modules.client_topmenu.addRightGameToggleButton then
    local okBtn, btn = pcall(
      modules.client_topmenu.addRightGameToggleButton,
      'hiddenPowersButton',
      'Poderes Ocultos',
      '/images/options/button_hiddenpowers',
      toggle,
      false,
      12
    )
    if okBtn and btn then
      topMenuButton = btn
      if topMenuButton.setTooltip then
        pcall(topMenuButton.setTooltip, topMenuButton, 'Poderes Ocultos - Maestria da Super Classe em extrair potencial adormecido de relíquias.')
      end
      topMenuButton:setOn(false)
      topMenuButton:hide()
    end
  end

  hudWindow = g_ui.loadUI('hiddenpowers', modules.game_interface.getRightPanel())
  hudWindow:setup()
  hudWindow:close(true)

  contentsPanel = hudWindow:getChildById('contentsPanel')
  local t2Bar = contentsPanel:getChildById('tier2StatusBar')
  if t2Bar and t2Bar.setTooltip then
    t2Bar:setTooltip(LORE_TOOLTIP)
  end
  local tabContent = contentsPanel:getChildById('tabContent')
  if tabContent then
    tabContent.onGeometryChange = function()
      updateLayoutGeometry()
    end
  end

  local sp = Spells or (modules.gamelib and modules.gamelib.Spells)
  if sp and sp.registerSuperPromoListener then
    sp.registerSuperPromoListener('game_hiddenpowers', onSuperPromoSync)
  end

  if g_game.isOnline() then
    onGameStart()
  end
end

function terminate()
  stopTick()
  stopContainerRefreshEvents()
  clearAllItemFrames()
  for widget, _ in pairs(framedWidgets) do
    framedWidgets[widget] = nil
  end
  if UIItem then
    if origUIItemOnItemChange then
      UIItem.onItemChange = origUIItemOnItemChange
      origUIItemOnItemChange = nil
    end
    if origUIItemOnDestroy then
      UIItem.onDestroy = origUIItemOnDestroy
      origUIItemOnDestroy = nil
    end
  end
  if Container then
    disconnect(Container, {
      onOpen = onAnyContainerOpen,
      onClose = onAnyContainerClosed,
      onSizeChange = onAnyContainerChanged,
      onUpdateItem = onAnyContainerUpdated,
      onAddItem = onAnyContainerChanged,
      onRemoveItem = onAnyContainerChanged
    })
  end
  disconnect(g_game, { onGameStart = onGameStart, onGameEnd = onGameEnd })
  disconnect(LocalPlayer, {
    onHealthChange = onLocalConditionCheck,
    onManaChange = onLocalConditionCheck,
    onStatesChange = onLocalConditionCheck,
    onInventoryChange = onLocalInventoryChange
  })
  pcall(ProtocolGame.unregisterExtendedOpcode, OPCODE_HIDDEN_POWERS)

  if hudWindow then
    hudWindow:destroy()
    hudWindow = nil
  end
  if topMenuButton then
    topMenuButton:destroy()
    topMenuButton = nil
  end
  buffWidgets = {}
  condWidgets = {}
end

function onMiniWindowClose()
  if topMenuButton then
    topMenuButton:setOn(false)
  end
end

function toggle()
  if not isSuperPromoted or not hudWindow or not topMenuButton then
    return
  end
  if hudWindow:isVisible() then
    hudWindow:close()
    topMenuButton:setOn(false)
  else
    if hudWindow.ensureVisibleParent then
      hudWindow:ensureVisibleParent()
    end
    hudWindow:open()
    if hudWindow:isOn() and hudWindow.maximize then
      hudWindow:maximize(true)
    end
    topMenuButton:setOn(hudWindow:isVisible())
    sendPayload({ action = 'sync' })
    lastActiveOrderSig = nil
    rebuildActiveList()
    rebuildStatsList()
  end
end

function selectTab(tabName)
  currentTab = tabName or 'all'
  updateTabButtons()
  updateLayoutGeometry()
end

function selectTierFilter(filterName)
  currentTierFilter = filterName or 'all'
  rebuildStatsList(true)
  rebuildActiveList(true)
end
