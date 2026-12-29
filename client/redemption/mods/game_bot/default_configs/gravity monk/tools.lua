-- Gravity Monk: Rotacao Dinamica & Kite
setDefaultTab("Tools")

UI.Label("Gravity Monk - Rotacao & Kite")

local globalCdUntil = 0
local lastStepAt = 0
local lastGotoPos = nil
local harmonyCount = 0
local detectedSuperVoc = 0
local spellCdUntil = {}
local attemptThrottleUntil = {}

local SPELL_TIMERS = {
  -- Monk Base / Exalted (spells.xml)
  ["exori monk"]           = { cd = 2000,   gcd = 2000, h = 1 },
  ["exori gran monk"]      = { cd = 4000,   gcd = 2000, h = 1 },
  ["exori tiger"]          = { cd = 4000,   gcd = 2000, h = 1 },
  ["exevo monk hur"]       = { cd = 4000,   gcd = 2000, h = 1 },
  ["utura harmonia"]       = { cd = 10000,  gcd = 2000 },
  ["exori zen"]            = { cd = 6000,   gcd = 2000, h = 1 },
  ["exori mas monk"]       = { cd = 6000,   gcd = 2000, h = 1 },
  ["exori ico monk"]       = { cd = 6000,   gcd = 2000, h = 1 },
  ["exevo mas monk"]       = { cd = 6000,   gcd = 2000, spend = true },
  ["utito harmonia"]       = { cd = 2000,   gcd = 2000 },
  ["utito justica"]        = { cd = 2000,   gcd = 2000 },
  ["utamo sustento"]       = { cd = 2000,   gcd = 2000 },
  ["exevo gran monk hur"]  = { cd = 6000,   gcd = 2000, h = 1 },
  ["utito mas monk"]       = { cd = 8000,   gcd = 2000 },
  ["exori ultimas monk"]   = { cd = 8000,   gcd = 2000, spend = true },
  ["exori gran tiger"]     = { cd = 6000,   gcd = 2000, h = 1 },
  ["utura serena"]         = { cd = 45000,  gcd = 2000, setMaxH = true },
  ["exevo gran mas monk"]  = { cd = 16000,  gcd = 4000, spend = true },
  ["uteta avatar zen"]     = { cd = 600000, gcd = 2000, setMaxH = true },
  -- Storm Monk (Voc 22)
  ["exori storm"]          = { cd = 2000,   gcd = 2000, voc = 22, h = 1 },
  ["exevo max storm"]      = { cd = 5000,   gcd = 2000, voc = 22, spend = true },
  ["utamo storm"]          = { cd = 22000,  gcd = 2000, voc = 22 },
  ["exevo storm lux"]      = { cd = 6000,   gcd = 2000, voc = 22, spend = true },
  ["exori gran storm"]     = { cd = 6000,   gcd = 2000, voc = 22, h = 1 },
  ["utito gran storm"]     = { cd = 30000,  gcd = 2000, voc = 22 },
  ["exevo ultimas storm"]  = { cd = 36000,  gcd = 4000, voc = 22, spend = true },
  -- Jade Monk (Voc 23)
  ["exori jade"]           = { cd = 2000,   gcd = 2000, voc = 23, h = 1 },
  ["exori gran jade"]      = { cd = 4000,   gcd = 2000, voc = 23, h = 1 },
  ["exevo jade hur"]       = { cd = 5000,   gcd = 2000, voc = 23, spend = true },
  ["utamo jade"]           = { cd = 24000,  gcd = 2000, voc = 23 },
  ["exeta jade res"]       = { cd = 8000,   gcd = 2000, voc = 23 },
  ["utura gran jade"]      = { cd = 35000,  gcd = 2000, voc = 23 },
  ["exevo ultimas jade"]   = { cd = 36000,  gcd = 4000, voc = 23, spend = true }
}

local function getMonkVocId()
  if player and player.getSuperVocationId then
    local sid = tonumber(player:getSuperVocationId()) or 0
    if sid >= 20 then return sid end
  end
  if player and player.getSuperVocationName then
    local sname = tostring(player:getSuperVocationName() or ""):lower()
    if sname:find("storm") then return 22 end
    if sname:find("jade") then return 23 end
  end
  if detectedSuperVoc >= 20 then
    return detectedSuperVoc
  end
  return 20
end

onTalk(function(name, level, mode, text)
  if not player or name ~= player:getName() then return end
  local w = tostring(text or ""):lower()
  local info = SPELL_TIMERS[w]
  if not info then return end
  spellCdUntil[w] = now + info.cd
  globalCdUntil = now + (info.gcd or 2000)
  if info.voc then detectedSuperVoc = info.voc end
  if info.setMaxH then
    harmonyCount = 5
  elseif info.spend then
    harmonyCount = 0
  elseif info.h then
    harmonyCount = math.min(5, harmonyCount + info.h)
  end
end)

onTextMessage(function(mode, text)
  local tx = tostring(text or "")
  if tx:find("Harmonia") then
    harmonyCount = 5
  elseif tx:find("Storm Monk") then
    detectedSuperVoc = 22
  elseif tx:find("Jade Monk") then
    detectedSuperVoc = 23
  elseif tx:find("War Anti%-Entrosa") then
    spellCdUntil["exevo gran mas monk"] = now + 30000
    spellCdUntil["exevo ultimas storm"] = now + 30000
    spellCdUntil["exevo ultimas jade"] = now + 30000
    spellCdUntil["uteta avatar zen"] = now + 30000
  end
end)

-- Leitura segura do proximo goto selecionado na CaveBot.actionList (sem autoWalkDestination/stopAutoWalk)
local function getCaveBotNextGoto(pPos)
  if not CaveBot or not CaveBot.isOn or not CaveBot.isOn() then return nil end
  if not CaveBot.actionList then return nil end

  local function extractPos(child)
    if not child then return nil end
    local act = tostring(child.action or "")
    local raw = (child.value and tostring(child.value)) or (child.getText and tostring(child:getText())) or ""
    if act == "goto" or raw:lower():find("^goto") or raw:match("^%s*%d+%s*,%s*%d+%s*,%s*%d+") then
      local wx, wy, wz = raw:match("(%d+)%s*,%s*(%d+)%s*,%s*(%d+)")
      if wx and wy and wz and tonumber(wz) == pPos.z then
        return { x = tonumber(wx), y = tonumber(wy), z = tonumber(wz) }
      end
    end
    return nil
  end

  if CaveBot.actionList.getFocusedChild then
    local focused = CaveBot.actionList:getFocusedChild()
    local pos = extractPos(focused)
    if pos then
      lastGotoPos = pos
      return pos
    end
    if CaveBot.actionList.getChildren and focused then
      local children = CaveBot.actionList:getChildren()
      local foundFocused = false
      for _, child in ipairs(children) do
        if child == focused then
          foundFocused = true
        elseif foundFocused then
          local nxt = extractPos(child)
          if nxt then
            lastGotoPos = nxt
            return nxt
          end
        end
      end
    end
  end

  if lastGotoPos and lastGotoPos.z == pPos.z then
    if math.max(math.abs(pPos.x - lastGotoPos.x), math.abs(pPos.y - lastGotoPos.y)) > 2 then
      return lastGotoPos
    end
    lastGotoPos = nil
  end

  return nil
end

local STEP_DIRS = {
  { dx = 0,  dy = -1, dir = 0 },
  { dx = 1,  dy = 0,  dir = 1 },
  { dx = 0,  dy = 1,  dir = 2 },
  { dx = -1, dy = 0,  dir = 3 },
  { dx = 1,  dy = -1, dir = 4 },
  { dx = 1,  dy = 1,  dir = 5 },
  { dx = -1, dy = 1,  dir = 6 },
  { dx = -1, dy = -1, dir = 7 }
}

local function transformDir(dx, dy, dir)
  if dir == 0 then
    return -dy, dx
  elseif dir == 1 then
    return dx, dy
  elseif dir == 2 then
    return dy, -dx
  else
    return -dx, -dy
  end
end

local function computeSpatialSensor(pPos, monsters)
  local curDir = player:getDirection()
  local shortwave3 = { [0]=0, [1]=0, [2]=0, [3]=0 }
  local wave4      = { [0]=0, [1]=0, [2]=0, [3]=0 }
  local beam7      = { [0]=0, [1]=0, [2]=0, [3]=0 }
  local circle1, circle2, circle3, cross5 = 0, 0, 0, 0

  for _, m in ipairs(monsters) do
    local dx, dy = m.x - pPos.x, m.y - pPos.y
    local cb = math.max(math.abs(dx), math.abs(dy))
    if cb <= 1 then circle1 = circle1 + 1 end
    if cb <= 2 then circle2 = circle2 + 1 end
    if cb <= 3 then circle3 = circle3 + 1 end
    if cb <= 4 then cross5  = cross5  + 1 end

    for d = 0, 3 do
      local fwd, lat = transformDir(dx, dy, d)
      local absLat = math.abs(lat)
      if fwd >= 1 and fwd <= 2 and absLat <= 1 then
        shortwave3[d] = shortwave3[d] + 1
      end
      if ((fwd == 1 or fwd == 2) and absLat <= 1) or (fwd == 3 and absLat <= 2) then
        wave4[d] = wave4[d] + 1
      end
      if fwd >= 1 and fwd <= 6 and lat == 0 then
        beam7[d] = beam7[d] + 1
      end
    end
  end

  local function pickBestDir(counts)
    local bestD = curDir
    local bestH = counts[curDir] or 0
    for d = 0, 3 do
      if counts[d] > bestH then
        bestH = counts[d]
        bestD = d
      end
    end
    return bestD, bestH
  end

  local swDir, swHits = pickBestDir(shortwave3)
  local w4Dir, w4Hits = pickBestDir(wave4)
  local bmDir, bmHits = pickBestDir(beam7)

  return {
    c1 = circle1,
    c2 = circle2,
    c3 = circle3,
    cross5 = cross5,
    swDir = swDir, swHits = swHits,
    w4Dir = w4Dir, w4Hits = w4Hits,
    bmDir = bmDir, bmHits = bmHits
  }
end

local function tileHasCreature(tile)
  if not tile then return true end
  if tile.hasCreatures then
    return tile:hasCreatures()
  elseif tile.hasCreature then
    return tile:hasCreature()
  elseif tile.getCreatures then
    local creatures = tile:getCreatures()
    return creatures and #creatures > 0 or false
  end
  return false
end

local function stepKite(pPos, targetPos, monsters, td)
  if now - lastStepAt < 240 or player:isWalking() then return end

  local md = 99
  for _, m in ipairs(monsters) do
    local d = math.max(math.abs(pPos.x - m.x), math.abs(pPos.y - m.y))
    if d < md then md = d end
  end

  local gotoPos = getCaveBotNextGoto(pPos)
  if md > 1 and td <= 3 and not gotoPos then
    return
  end

  local curGotoDist = gotoPos and math.max(math.abs(pPos.x - gotoPos.x), math.abs(pPos.y - gotoPos.y)) or 0
  local bestDir, bestScore = nil, -99999

  for _, step in ipairs(STEP_DIRS) do
    local nx, ny = pPos.x + step.dx, pPos.y + step.dy
    local tile = g_map.getTile({ x = nx, y = ny, z = pPos.z })
    if tile and tile:isWalkable(false) and not tileHasCreature(tile) then
      local nm = 99
      for _, m in ipairs(monsters) do
        local d = math.max(math.abs(nx - m.x), math.abs(ny - m.y))
        if d < nm then nm = d end
      end
      local nt = math.max(math.abs(nx - targetPos.x), math.abs(ny - targetPos.y))
      local sc = 0

      if nm <= 1 then
        sc = sc - 2000
      elseif nm == 2 or nm == 3 then
        sc = sc + 500
      elseif nm == 4 then
        sc = sc + 120
      else
        sc = sc - 150
      end

      if td > 3 then
        sc = sc + ((td - nt) * 850)
        if nt <= 3 and nt >= 2 then sc = sc + 350 end
        if gotoPos then
          local ng = math.max(math.abs(nx - gotoPos.x), math.abs(ny - gotoPos.y))
          sc = sc + ((curGotoDist - ng) * 180)
        end
      else
        if nt > 3 then
          sc = sc - 900
        elseif nt == 3 then
          sc = sc + 320
        elseif nt == 2 then
          sc = sc + 280
        else
          sc = sc - 600
        end
        if gotoPos then
          local ng = math.max(math.abs(nx - gotoPos.x), math.abs(ny - gotoPos.y))
          sc = sc + ((curGotoDist - ng) * 480)
        end
      end

      if sc > bestScore then
        bestScore = sc
        bestDir = step.dir
      end
    end
  end

  if bestDir ~= nil and bestScore > -1500 then
    g_game.walk(bestDir)
    lastStepAt = now
  end
end

local function isSpellReady(words, reqLvl, reqMana, reqVoc, curLvl, curMana, vocId)
  if curLvl < reqLvl or curMana < reqMana then return false end
  if reqVoc and vocId ~= reqVoc then return false end
  if (spellCdUntil[words] or 0) > now then return false end
  if (attemptThrottleUntil[words] or 0) > now then return false end
  if getSpellCoolDown and getSpellCoolDown(words) then return false end
  return true
end

local function tryCast(words, dir)
  if dir ~= nil and player:getDirection() ~= dir then
    turn(dir)
  end
  attemptThrottleUntil[words] = now + 450
  say(words)
  return true
end

local function runMonkRotation(isKite)
  if not player or (isInPz and isInPz()) then return end
  local tg = g_game.getAttackingCreature()
  if not tg or (tg.isDead and tg:isDead()) then return end
  if isProtectedSummon(tg) then
    g_game.cancelAttack()
    return
  end

  local pPos, tPos = player:getPosition(), tg:getPosition()
  if not pPos or not tPos or pPos.z ~= tPos.z then return end

  local monsters = {}
  for _, sp in ipairs(getSpectators()) do
    if sp:isMonster() and not (sp.isDead and sp:isDead()) and not isProtectedSummon(sp) then
      local s = sp:getPosition()
      if s and s.z == pPos.z then
        table.insert(monsters, s)
      end
    end
  end

  local td = math.max(math.abs(pPos.x - tPos.x), math.abs(pPos.y - tPos.y))

  if isKite then
    if g_game.getChaseMode() ~= 0 then
      g_game.setChaseMode(0)
    end
    stepKite(pPos, tPos, monsters, td)
  end

  if now < globalCdUntil then return end

  local lvl = player:getLevel()
  local curMana = mana and mana() or player:getMana()
  local vocId = getMonkVocId()
  local sen = computeSpatialSensor(pPos, monsters)

  -- Buffs dinamicos conforme level e especializacao
  if isSpellReady("utamo storm", 475, 420, 22, lvl, curMana, vocId) then
    return tryCast("utamo storm")
  end
  if isSpellReady("utamo jade", 485, 440, 23, lvl, curMana, vocId) and sen.c3 >= 1 then
    return tryCast("utamo jade")
  end
  if isSpellReady("utito gran storm", 575, 680, 22, lvl, curMana, vocId) and sen.c3 >= 1 then
    return tryCast("utito gran storm")
  end
  if isSpellReady("utura gran jade", 575, 620, 23, lvl, curMana, vocId) and sen.c3 >= 1 then
    return tryCast("utura gran jade")
  end
  if isSpellReady("utura serena", 175, 250, nil, lvl, curMana, vocId) and sen.c3 >= 2 then
    return tryCast("utura serena")
  end
  if harmonyCount < 5 and isSpellReady("utura harmonia", 50, 80, nil, lvl, curMana, vocId) then
    return tryCast("utura harmonia")
  end
  if (not isKite or vocId == 23) and sen.c3 >= 2 and isSpellReady("exeta jade res", 515, 460, 23, lvl, curMana, vocId) then
    return tryCast("exeta jade res")
  end
  if not isKite and sen.c1 >= 1 and isSpellReady("utito mas monk", 120, 180, nil, lvl, curMana, vocId) then
    return tryCast("utito mas monk")
  end

  local queue = {}
  local isAoeBucket = (sen.c3 >= 2 or sen.cross5 >= 2)

  if isAoeBucket then
    -- Prioridade AoE estrita: somente com 2+ monstros no alcance real da magia
    if vocId == 22 then
      table.insert(queue, { w = "exevo ultimas storm", lvl = 610, mp = 980, voc = 22, ok = (sen.cross5 >= 2) })
      table.insert(queue, { w = "exevo storm lux",     lvl = 515, mp = 480, voc = 22, ok = (sen.bmHits >= 2), dir = sen.bmDir })
      table.insert(queue, { w = "exevo max storm",     lvl = 445, mp = 390, voc = 22, ok = (sen.c2 >= 2) })
    elseif vocId == 23 then
      table.insert(queue, { w = "exevo ultimas jade",  lvl = 610, mp = 960, voc = 23, ok = (sen.cross5 >= 2) })
      table.insert(queue, { w = "exevo jade hur",      lvl = 455, mp = 380, voc = 23, ok = (sen.w4Hits >= 2), dir = sen.w4Dir })
    end
    table.insert(queue, { w = "exevo gran mas monk", lvl = 220, mp = 550, ok = (sen.cross5 >= 2) })
    table.insert(queue, { w = "exevo mas monk",      lvl = 90,  mp = 160, ok = (sen.c3 >= 2) })
    table.insert(queue, { w = "exevo gran monk hur", lvl = 110, mp = 170, ok = (sen.w4Hits >= 2), dir = sen.w4Dir })
    table.insert(queue, { w = "exori mas monk",      lvl = 65,  mp = 110, ok = (sen.c2 >= 2) })
    table.insert(queue, { w = "exori zen",           lvl = 55,  mp = 95,  ok = (sen.c2 >= 2) })
    table.insert(queue, { w = "exevo monk hur",      lvl = 45,  mp = 75,  ok = (sen.swHits >= 2), dir = sen.swDir })
  end

  -- Single-target dinamico (unico usado com 1 monstro, ou preenchimento quando AoEs estao em CD)
  if vocId == 22 then
    table.insert(queue, { w = "exori gran storm", lvl = 550, mp = 540, voc = 22, ok = (td <= 1) })
    table.insert(queue, { w = "exori storm",      lvl = 400, mp = 220, voc = 22, ok = (td <= 3) })
  elseif vocId == 23 then
    table.insert(queue, { w = "exori gran jade",  lvl = 425, mp = 280, voc = 23, ok = (td <= 1) })
    table.insert(queue, { w = "exori jade",       lvl = 400, mp = 210, voc = 23, ok = (td <= 3) })
  end
  table.insert(queue, { w = "exori gran tiger",   lvl = 150, mp = 230, ok = (td <= 3) })
  table.insert(queue, { w = "exori ultimas monk", lvl = 140, mp = 240, ok = (td <= 1) })
  table.insert(queue, { w = "exori ico monk",     lvl = 80,  mp = 120, ok = (td <= 1) })
  table.insert(queue, { w = "exori tiger",        lvl = 30,  mp = 55,  ok = (td <= 3) })
  table.insert(queue, { w = "exori gran monk",    lvl = 20,  mp = 45,  ok = (td <= 1) })
  table.insert(queue, { w = "exori monk",         lvl = 8,   mp = 25,  ok = (td <= 1) })

  for _, sp in ipairs(queue) do
    if sp.ok and isSpellReady(sp.w, sp.lvl, sp.mp, sp.voc, lvl, curMana, vocId) then
      return tryCast(sp.w, sp.dir)
    end
  end
end

local staticMacro, kiteMacro
staticMacro = macro(120, "Monk Rot: Static", function()
  if kiteMacro and kiteMacro.isOn() then
    kiteMacro.setOff()
  end
  runMonkRotation(false)
end)

kiteMacro = macro(120, "Monk Rot: Kite", function()
  if staticMacro and staticMacro.isOn() then
    staticMacro.setOff()
  end
  runMonkRotation(true)
end)

local origStaticSetOn = staticMacro.setOn
staticMacro.setOn = function(val)
  origStaticSetOn(val)
  if staticMacro.isOn() and kiteMacro and kiteMacro.isOn() then
    kiteMacro.setOff()
  end
end

local origKiteSetOn = kiteMacro.setOn
kiteMacro.setOn = function(val)
  origKiteSetOn(val)
  if kiteMacro.isOn() and staticMacro and staticMacro.isOn() then
    staticMacro.setOff()
  end
end

UI.Separator()

-- Utilitarios preservados de CaveBot_1.3
UI.Button("Ingame macro editor", function(newText)
  UI.MultilineEditorWindow(storage.ingame_macros or "", {title="Macro editor", description="You can add your custom macros (or any other lua code) here"}, function(text)
    storage.ingame_macros = text
    reload()
  end)
end)
UI.Button("Ingame hotkey editor", function(newText)
  UI.MultilineEditorWindow(storage.ingame_hotkeys or "", {title="Hotkeys editor", description="You can add your custom hotkeys/singlehotkeys here"}, function(text)
    storage.ingame_hotkeys = text
    reload()
  end)
end)

UI.Separator()

for _, scripts in ipairs({storage.ingame_macros, storage.ingame_hotkeys}) do
  if type(scripts) == "string" and scripts:len() > 3 then
    local loader = loadstring or load
    local status, result = pcall(function()
      assert(loader(scripts, "ingame_editor"))()
    end)
    if not status then
      error("Ingame editor error:\n" .. tostring(result))
    end
  end
end

UI.Separator()

UI.Button("Zoom In map [ctrl + =]", function() zoomIn() end)
UI.Button("Zoom Out map [ctrl + -]", function() zoomOut() end)

UI.Separator()

local moneyIds = {3031, 3035}
macro(1000, "Exchange money", function()
  local containers = g_game.getContainers()
  for _, container in pairs(containers) do
    if not container.lootContainer then
      for _, item in ipairs(container:getItems()) do
        if item:getCount() == 100 then
          for _, moneyId in ipairs(moneyIds) do
            if item:getId() == moneyId then
              return g_game.use(item)
            end
          end
        end
      end
    end
  end
end)

macro(1000, "Stack items", function()
  local containers = g_game.getContainers()
  local toStack = {}
  for _, container in pairs(containers) do
    if not container.lootContainer then
      for i, item in ipairs(container:getItems()) do
        if item:isStackable() and item:getCount() < 100 then
          local stackWith = toStack[item:getId()]
          if stackWith then
            g_game.move(item, stackWith[1], math.min(stackWith[2], item:getCount()))
            return
          end
          toStack[item:getId()] = {container:getSlotPosition(i - 1), 100 - item:getCount()}
        end
      end
    end
  end
end)

macro(10000, "Anti Kick", function()
  local dir = player:getDirection()
  turn((dir + 1) % 4)
  turn(dir)
end)

UI.Separator()
UI.Label("Drop items:")
if type(storage.dropItems) ~= "table" then
  storage.dropItems = {283, 284, 285}
end

local dropContainer = UI.Container(function(widget, items)
  storage.dropItems = items
end, true)
dropContainer:setHeight(35)
dropContainer:setItems(storage.dropItems)

macro(5000, "drop items", function()
  if not storage.dropItems[1] then return end
  if TargetBot and TargetBot.isActive() then return end
  for _, container in pairs(g_game.getContainers()) do
    for _, item in ipairs(container:getItems()) do
      for _, dropItem in ipairs(storage.dropItems) do
        if item:getId() == dropItem.id then
          if item:isStackable() then
            return g_game.move(item, player:getPosition(), item:getCount())
          else
            return g_game.move(item, player:getPosition(), dropItem.count)
          end
        end
      end
    end
  end
end)

UI.Separator()

UI.Label("Mana training")
if type(storage.manaTrain) ~= "table" then
  storage.manaTrain = {on=false, title="MP%", text="utevo lux", min=80, max=100}
end

local manatrainmacro = macro(1000, function()
  if TargetBot and TargetBot.isActive() then return end
  local curMana = mana and mana() or player:getMana()
  local maxMana = math.max(1, player:getMaxMana())
  local manaPct = math.min(100, math.floor(100 * (curMana / maxMana)))
  if storage.manaTrain.max >= manaPct and manaPct >= storage.manaTrain.min then
    say(storage.manaTrain.text)
  end
end)
manatrainmacro.setOn(storage.manaTrain.on)

UI.DualScrollPanel(storage.manaTrain, function(widget, newParams)
  storage.manaTrain = newParams
  manatrainmacro.setOn(storage.manaTrain.on)
end)

UI.Separator()

macro(60000, "Send message on trade", function()
  local trade = getChannelId("advertising")
  if not trade then
    trade = getChannelId("trade")
  end
  if trade and storage.autoTradeMessage and storage.autoTradeMessage:len() > 0 then
    sayChannel(trade, storage.autoTradeMessage)
  end
end)
UI.TextEdit(storage.autoTradeMessage or "I'm using OTClientV8!", function(widget, text)
  storage.autoTradeMessage = text
end)

UI.Separator()
