-- GRAVITY_MONK_ROT_V2
-- Gravity Monk: Combo Dinamico Max-DPS & Kite/Static (Monk / Exalted / Storm / Jade / The Others)
setDefaultTab("Tools")

UI.Label("Gravity Monk - Rotacao & Kite")

if type(storage.gmAutoAvatar) ~= "boolean" then
  storage.gmAutoAvatar = true
end
local avatarBtn = UI.Button(storage.gmAutoAvatar and "Auto Avatar (uteta): ON" or "Auto Avatar (uteta): OFF", function(widget)
  storage.gmAutoAvatar = not storage.gmAutoAvatar
  widget:setText(storage.gmAutoAvatar and "Auto Avatar (uteta): ON" or "Auto Avatar (uteta): OFF")
  widget:setColor(storage.gmAutoAvatar and "#34d399" or "#f87171")
end)
avatarBtn:setColor(storage.gmAutoAvatar and "#34d399" or "#f87171")

-- Timers independentes por SpellGroup do servidor (1 = Attack, 3 = Support)
local groupCdUntil = { [1] = 0, [3] = 0 }
local groupPendingUntil = { [1] = 0, [3] = 0 }
local spellCdUntil = {}
local spellPendingUntil = {}
local lastSentAt = {}
local blockedVocSpells = {}

local rttLeadMs = 8
local rttLeadBackoffUntil = 0

local lastStepAt = 0
local lastGotoPos = nil

local harmonyCount = 0
local harmonyKnown = false
local optimisticHarmony = 0
local optimisticHarmonyUntil = 0
local stormChiCount = 0
local serenityUntil = 0
local avatarUntil = 0
local brawlUntil = 0
local mantraUntil = 0
local bambooUntil = 0
local virtueId = 0
local virtueKnown = false
local lastVirtueTryAt = 0
local detectedSuperVoc = 0

-- Tabela exata alinhada com server/data/spells/spells.xml e scripts/monk/* + super_promotions/{storm,jade}_*
local MONK_SPELLS = {
  -- Group 3: Support / Buffs (nao atrasam Group 1 Attack)
  { id = 287, w = "utito gran storm",   grp = 3, lvl = 575, mp = 680, cd = 30000,  gcd = 2000, voc = 22, role = "buff_h", setMaxH = true, setSerenity = 10000 },
  { id = 295, w = "utura gran jade",    grp = 3, lvl = 575, mp = 620, cd = 35000,  gcd = 2000, voc = 23, role = "buff_h", setMaxH = true, setSerenity = 10000 },
  { id = 277, w = "utura serena",       grp = 3, lvl = 175, mp = 250, cd = 45000,  gcd = 2000, minVoc = 21, role = "buff_h", setMaxH = true, setSerenity = 8000 },
  { id = 280, w = "uteta avatar zen",   grp = 3, lvl = 300, mp = 800, cd = 600000, gcd = 2000, minVoc = 21, role = "avatar", setMaxH = true, setAvatar = 15000 },
  { id = 284, w = "utamo storm",        grp = 3, lvl = 475, mp = 420, cd = 22000,  gcd = 2000, voc = 22, role = "dps_buff", dur = 10000 },
  { id = 292, w = "utamo jade",         grp = 3, lvl = 485, mp = 440, cd = 24000,  gcd = 2000, voc = 23, role = "def_buff", dur = 10000 },
  { id = 263, w = "utura harmonia",     grp = 3, lvl = 50,  mp = 80,  cd = 10000,  gcd = 2000, minVoc = 20, role = "harm_add", addH = 3 },
  { id = 273, w = "utito mas monk",     grp = 3, lvl = 120, mp = 180, cd = 8000,   gcd = 2000, minVoc = 21, role = "brawl", dur = 6000 },
  { id = 293, w = "exeta jade res",     grp = 3, lvl = 515, mp = 460, cd = 8000,   gcd = 2000, voc = 23, role = "taunt" },
  { id = 268, w = "utito justica",      grp = 3, lvl = 100, mp = 120, cd = 2000,   gcd = 2000, minVoc = 21, role = "virtue" },

  -- Group 1: Ataque Ofensivo (formulas reais de MonkSystem.calcFistFormula + bonus secundarios)
  { id = 288, w = "exevo ultimas storm", grp = 1, lvl = 610, mp = 980, cd = 36000, gcd = 4000, voc = 22,
    shape = "self_x5", range = 5, blockWalls = false, coeff = 0.2085, base = 107.5, lvlDiv = 3.5, mlCoeff = 3.4,
    secBase = 82.5, secFist = 1.705, secMl = 0, spend = true },
  { id = 296, w = "exevo ultimas jade",  grp = 1, lvl = 610, mp = 960, cd = 36000, gcd = 4000, voc = 23,
    shape = "self_x5", range = 5, blockWalls = false, coeff = 0.1900, base = 99.0,  lvlDiv = 3.6, mlCoeff = 3.2,
    secBase = 77.0, secFist = 1.595, secMl = 0, spend = true },
  { id = 286, w = "exori gran storm",    grp = 1, lvl = 550, mp = 540, cd = 6000,  gcd = 2000, voc = 22,
    shape = "target", range = 1, blockWalls = true,  coeff = 0.1935, base = 81.5,  lvlDiv = 3.6, mlCoeff = 2.8,
    secBase = 66.0, secFist = 1.595, secMl = 1.32, addH = 2 },
  { id = 285, w = "exevo storm lux",     grp = 1, lvl = 515, mp = 480, cd = 6000,  gcd = 2000, voc = 22,
    shape = "beam7",  range = 6, blockWalls = true,  coeff = 0.1765, base = 73.0,  lvlDiv = 3.7, mlCoeff = 2.8,
    secBase = 0, secFist = 0, secMl = 0, spend = true, maxChiBonus = true },
  { id = 283, w = "exevo max storm",     grp = 1, lvl = 445, mp = 390, cd = 5000,  gcd = 2000, voc = 22,
    shape = "self_c2", range = 2, blockWalls = false, coeff = 0.1680, base = 67.0, lvlDiv = 3.8, mlCoeff = 2.6,
    secBase = 0, secFist = 0, secMl = 0, spend = true },
  { id = 281, w = "exori storm",         grp = 1, lvl = 400, mp = 220, cd = 2000,  gcd = 2000, voc = 22,
    shape = "target", range = 3, blockWalls = true,  coeff = 0.1650, base = 55.0,  lvlDiv = 3.8, mlCoeff = 2.4,
    secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 290, w = "exori gran jade",     grp = 1, lvl = 425, mp = 280, cd = 4000,  gcd = 2000, voc = 23,
    shape = "target", range = 1, blockWalls = true,  coeff = 0.1635, base = 59.0,  lvlDiv = 3.9, mlCoeff = 2.2,
    secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 291, w = "exevo jade hur",      grp = 1, lvl = 455, mp = 380, cd = 5000,  gcd = 2000, voc = 23,
    shape = "wave4",  range = 3, blockWalls = true,  coeff = 0.1540, base = 62.0,  lvlDiv = 3.9, mlCoeff = 2.6,
    secBase = 0, secFist = 0, secMl = 0, spend = true },
  { id = 289, w = "exori jade",          grp = 1, lvl = 400, mp = 210, cd = 2000,  gcd = 2000, voc = 23,
    shape = "target", range = 3, blockWalls = true,  coeff = 0.1500, base = 49.0,  lvlDiv = 4.0, mlCoeff = 2.3,
    secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 275, w = "exori ultimas monk",  grp = 1, lvl = 140, mp = 240, cd = 8000,  gcd = 2000, minVoc = 21,
    shape = "target", range = 1, blockWalls = true,  coeff = 0.1415, base = 49.0,  lvlDiv = 4.2, mlCoeff = 1.8,
    secBase = 0, secFist = 0, secMl = 0, spend = true },
  { id = 278, w = "exevo gran mas monk", grp = 1, lvl = 220, mp = 550, cd = 16000, gcd = 4000, minVoc = 21,
    shape = "self_x5", range = 5, blockWalls = false, coeff = 0.1340, base = 62.0, lvlDiv = 4.2, mlCoeff = 2.4,
    secBase = 0, secFist = 0, secMl = 0, spend = true },
  { id = 264, w = "exori ico monk",      grp = 1, lvl = 80,  mp = 120, cd = 6000,  gcd = 2000, minVoc = 20,
    shape = "target", range = 1, blockWalls = true,  coeff = 0.1270, base = 36.0,  lvlDiv = 4.5, mlCoeff = 1.6,
    secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 276, w = "exori gran tiger",    grp = 1, lvl = 150, mp = 230, cd = 6000,  gcd = 2000, minVoc = 21,
    shape = "target_c2", range = 3, blockWalls = true, coeff = 0.1205, base = 40.0, lvlDiv = 4.4, mlCoeff = 1.7,
    secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 272, w = "exevo gran monk hur", grp = 1, lvl = 110, mp = 170, cd = 6000,  gcd = 2000, minVoc = 21,
    shape = "wave4",  range = 3, blockWalls = true,  coeff = 0.1090, base = 33.0,  lvlDiv = 4.5, mlCoeff = 1.5,
    secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 258, w = "exori tiger",         grp = 1, lvl = 30,  mp = 55,  cd = 4000,  gcd = 2000, minVoc = 20,
    shape = "target", range = 3, blockWalls = true,  coeff = 0.1075, base = 28.0,  lvlDiv = 4.8, mlCoeff = 1.4,
    secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 266, w = "exevo mas monk",      grp = 1, lvl = 90,  mp = 160, cd = 6000,  gcd = 2000, minVoc = 21,
    shape = "self_c3", range = 3, blockWalls = false, coeff = 0.1050, base = 36.0, lvlDiv = 4.5, mlCoeff = 1.6,
    secBase = 0, secFist = 0, secMl = 0, spend = true },
  { id = 257, w = "exori gran monk",     grp = 1, lvl = 20,  mp = 45,  cd = 4000,  gcd = 2000, minVoc = 20,
    shape = "target", range = 1, blockWalls = true,  coeff = 0.1000, base = 23.0,  lvlDiv = 5.0, mlCoeff = 1.3,
    secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 262, w = "exori mas monk",      grp = 1, lvl = 65,  mp = 110, cd = 6000,  gcd = 2000, minVoc = 20,
    shape = "target_c2", range = 3, blockWalls = true, coeff = 0.0960, base = 29.0, lvlDiv = 4.8, mlCoeff = 1.8,
    secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 261, w = "exevo monk hur",      grp = 1, lvl = 45,  mp = 75,  cd = 4000,  gcd = 2000, minVoc = 20,
    shape = "shortwave3", range = 2, blockWalls = true, coeff = 0.0900, base = 21.0, lvlDiv = 5.0, mlCoeff = 1.2,
    secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 260, w = "exori zen",           grp = 1, lvl = 55,  mp = 95,  cd = 6000,  gcd = 2000, minVoc = 20,
    shape = "self_c2", range = 2, blockWalls = false, coeff = 0.0870, base = 26.0, lvlDiv = 5.0, mlCoeff = 1.8,
    secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 256, w = "exori monk",          grp = 1, lvl = 8,   mp = 25,  cd = 2000,  gcd = 2000, minVoc = 20,
    shape = "target", range = 1, blockWalls = true,  coeff = 0.0790, base = 16.0,  lvlDiv = 5.0, mlCoeff = 1.1,
    secBase = 0, secFist = 0, secMl = 0, addH = 1 }
}

local SPELL_BY_ID = {}
local SPELL_BY_WORDS = {}
local ATTACK_SPELLS = {}
for _, sp in ipairs(MONK_SPELLS) do
  SPELL_BY_ID[sp.id] = sp
  SPELL_BY_WORDS[sp.w] = sp
  if sp.grp == 1 then
    table.insert(ATTACK_SPELLS, sp)
  end
end

local function getSpellsLib()
  if Spells and Spells.getEffectivePrimaryVocationId then return Spells end
  if modules and modules.gamelib and modules.gamelib.Spells then return modules.gamelib.Spells end
  return nil
end

local function getMonkVocId()
  local spLib = getSpellsLib()
  if spLib and spLib.getEffectivePrimaryVocationId then
    local eff = tonumber(spLib.getEffectivePrimaryVocationId(player)) or 0
    if eff >= 20 then return eff end
  end
  if player and player.getSuperVocationId then
    local sid = tonumber(player:getSuperVocationId()) or 0
    if sid >= 20 then return sid end
  end
  if player and player.getSuperVocationName then
    local sname = tostring(player:getSuperVocationName() or ""):lower()
    if sname:find("storm") then return 22 end
    if sname:find("jade") then return 23 end
    if sname:find("exalted") then return 21 end
  end
  if detectedSuperVoc >= 20 then
    return detectedSuperVoc
  end
  local rawVoc = (player and player.getVocation) and (tonumber(player:getVocation()) or 0) or 0
  if rawVoc >= 20 then return rawVoc end
  return 20
end

local KNOWN_FAMILIAR_NAMES = {
  ["emberwing"] = true,
  ["skullfrost"] = true,
  ["thundergiant"] = true,
  ["grovebeast"] = true,
  ["astral"] = true,
  ["monk familiar"] = true,
}

local function isSafeProtectedSummon(creature)
  if not creature then return false end
  if type(isProtectedSummon) == "function" then
    local ok, res = pcall(isProtectedSummon, creature)
    if ok then return res == true end
  end
  if creature.isOwnSummon and creature:isOwnSummon() then return true end
  if creature.isFamiliar and creature:isFamiliar() then return true end
  if creature.isMonster and not creature:isMonster() then return false end
  local cname = creature.getName and tostring(creature:getName() or ""):lower() or ""
  if KNOWN_FAMILIAR_NAMES[cname] then return true end
  if player and player.getName then
    local pname = tostring(player:getName() or ""):lower()
    if pname ~= "" and cname:find(pname, 1, true) and cname:find("familiar", 1, true) then
      return true
    end
  end
  return false
end

local function registerSuperPromoSync()
  local spLib = getSpellsLib()
  if spLib and spLib.registerSuperPromoListener then
    spLib.registerSuperPromoListener("gravity_monk_rot_v2", function(state, data)
      if type(state) == "table" then
        local sid = tonumber(state.superId) or 0
        local vid = tonumber(state.vocationId) or 0
        if sid >= 20 then
          detectedSuperVoc = sid
        elseif vid >= 20 and detectedSuperVoc < vid then
          detectedSuperVoc = vid
        end
      end
      if type(data) == "table" and data.action == "classBuff" then
        local bid = tostring(data.id or "")
        local stacks = tonumber(data.stacks) or 0
        local rem = tonumber(data.remainingMs) or 0
        if bid == "monk_harmony" then
          harmonyCount = math.max(0, math.min(5, stacks))
          harmonyKnown = true
          optimisticHarmonyUntil = 0
        elseif bid == "monk_serenity" then
          serenityUntil = (rem > 0 and stacks > 0) and (now + rem) or 0
        elseif bid == "monk_avatar" then
          avatarUntil = (rem > 0 and stacks > 0) and (now + rem) or 0
        elseif bid == "monk_brawl" then
          brawlUntil = (rem > 0 and stacks > 0) and (now + rem) or 0
        elseif bid == "monk_virtue" then
          virtueId = math.max(0, math.min(3, stacks))
          virtueKnown = true
        elseif bid == "cls:storm_mantra" then
          mantraUntil = (rem > 0) and (now + rem) or 0
        elseif bid == "cls:storm_chi" then
          stormChiCount = math.max(0, stacks)
        elseif bid == "cls:jade_bamboo" then
          bambooUntil = (rem > 0) and (now + rem) or 0
        end
      end
    end)
    if spLib.requestSuperPromoSync and g_game and g_game.isOnline and g_game.isOnline() then
      pcall(spLib.requestSuperPromoSync)
    end
  end
end
registerSuperPromoSync()

local function currentLead()
  if now < rttLeadBackoffUntil then
    return 0
  end
  return rttLeadMs
end

local function updateRttEstimate(sentAt)
  if not sentAt or sentAt <= 0 then return end
  local rtt = now - sentAt
  if rtt >= 4 and rtt <= 220 then
    local sample = math.max(4, math.min(38, math.floor(rtt * 0.45)))
    rttLeadMs = math.floor((rttLeadMs * 0.7) + (sample * 0.3))
  end
end

if onGroupSpellCooldown then
  onGroupSpellCooldown(function(groupId, duration)
    if (groupId == 1 or groupId == 3) and duration and duration > 0 then
      local lead = math.min(currentLead(), math.floor(duration * 0.03))
      groupCdUntil[groupId] = now + math.max(0, duration - lead)
      groupPendingUntil[groupId] = 0
    end
  end)
end

if onSpellCooldown then
  onSpellCooldown(function(iconId, duration)
    local sp = SPELL_BY_ID[iconId]
    if sp and duration and duration > 0 then
      updateRttEstimate(lastSentAt[sp.w])
      local lead = math.min(currentLead(), math.floor(duration * 0.03))
      spellCdUntil[sp.w] = now + math.max(0, duration - lead)
      spellPendingUntil[sp.w] = 0
      lastSentAt[sp.w] = nil
    end
  end)
end

onTalk(function(name, level, mode, text)
  if not player or name ~= player:getName() then return end
  local w = tostring(text or ""):lower()
  local sp = SPELL_BY_WORDS[w]
  if not sp then return end

  local sentAt = lastSentAt[w]
  updateRttEstimate(sentAt)
  lastSentAt[w] = nil

  local castOrigin = (sentAt and (now - sentAt) <= 250) and math.floor((sentAt + now) * 0.5) or now
  local lead = currentLead()
  if (spellCdUntil[w] or 0) <= now then
    spellCdUntil[w] = castOrigin + sp.cd - lead
  end
  if (groupCdUntil[sp.grp] or 0) <= now then
    groupCdUntil[sp.grp] = castOrigin + sp.gcd - lead
  end
  spellPendingUntil[w] = 0
  groupPendingUntil[sp.grp] = 0

  if sp.voc then detectedSuperVoc = sp.voc end
  if sp.role == "dps_buff" and sp.dur then
    mantraUntil = math.max(mantraUntil, now + sp.dur)
  elseif sp.role == "def_buff" and sp.dur then
    bambooUntil = math.max(bambooUntil, now + sp.dur)
  elseif sp.role == "brawl" and sp.dur then
    brawlUntil = math.max(brawlUntil, now + sp.dur)
  end

  if not harmonyKnown then
    if sp.setMaxH then
      harmonyCount = 5
    elseif sp.spend then
      harmonyCount = 0
    elseif sp.addH then
      harmonyCount = math.min(5, harmonyCount + sp.addH)
    end
  end
  optimisticHarmonyUntil = 0
  if sp.setSerenity then
    serenityUntil = math.max(serenityUntil, now + sp.setSerenity)
  end
  if sp.setAvatar then
    avatarUntil = math.max(avatarUntil, now + sp.setAvatar)
  end
end)

onTextMessage(function(mode, text)
  local tx = tostring(text or "")
  if tx:find("Storm Monk") then
    detectedSuperVoc = 22
    blockedVocSpells = {}
  elseif tx:find("Jade Monk") then
    detectedSuperVoc = 23
    blockedVocSpells = {}
  elseif tx:find("Exalted Monk") then
    if detectedSuperVoc < 21 then detectedSuperVoc = 21 end
    blockedVocSpells = {}
  elseif tx:find("Harmonia focada") or tx:find("Serenidade") or tx:find("Avatar do Equil") then
    if tx:find("5/5") or tx:find("Serenidade") or tx:find("Avatar") then
      harmonyCount = 5
    end
  elseif tx:find("War Anti%-Entrosa") then
    spellCdUntil["exevo gran mas monk"] = now + 30000
    spellCdUntil["exevo ultimas storm"] = now + 30000
    spellCdUntil["exevo ultimas jade"] = now + 30000
    spellCdUntil["uteta avatar zen"] = now + 30000
  elseif tx:find("You are exhausted") then
    rttLeadBackoffUntil = now + 10000
    rttLeadMs = 0
    groupPendingUntil[1] = 0
    groupPendingUntil[3] = 0
    groupCdUntil[1] = math.min(groupCdUntil[1], now + 90)
  elseif tx:find("cannot use this spell") then
    for w, t in pairs(lastSentAt) do
      if t and (now - t) <= 450 then
        blockedVocSpells[w] = true
        spellPendingUntil[w] = 0
        groupPendingUntil[1] = 0
        groupPendingUntil[3] = 0
      end
    end
  elseif tx:find("Sorry, not possible") or tx:find("There is no way") or tx:find("You cannot") then
    for w, t in pairs(lastSentAt) do
      if t and (now - t) <= 400 then
        spellPendingUntil[w] = now + 180
        groupPendingUntil[1] = 0
      end
    end
  end
end)

local function hasSight(pPos, dstPos)
  if g_map and g_map.isSightClear then
    return g_map.isSightClear(pPos, dstPos)
  end
  return true
end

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

local function inAreaCircle2x2(dx, dy)
  local ax, ay = math.abs(dx), math.abs(dy)
  return ax <= 2 and ay <= 2 and (ax + ay) <= 3
end

local function inAreaCircle3x3(dx, dy)
  local ax, ay = math.abs(dx), math.abs(dy)
  return ax <= 3 and ay <= 3 and (ax + ay) <= 4
end

local function inAreaCross5x5(dx, dy)
  return (math.abs(dx) + math.abs(dy)) <= 5
end

local function inShapeDir(fwd, lat, shape)
  local absLat = math.abs(lat)
  if shape == "shortwave3" then
    return fwd >= 1 and fwd <= 2 and absLat <= 1
  elseif shape == "wave4" then
    return ((fwd == 1 or fwd == 2) and absLat <= 1) or (fwd == 3 and absLat <= 2)
  elseif shape == "beam7" then
    return fwd >= 1 and fwd <= 6 and lat == 0
  end
  return false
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
  if now - lastStepAt < 220 or player:isWalking() then return end

  local md = 99
  for _, m in ipairs(monsters) do
    local d = math.max(math.abs(pPos.x - m.x), math.abs(pPos.y - m.y))
    if d < md then md = d end
  end

  local gotoPos = getCaveBotNextGoto(pPos)
  local inCircle2Target = inAreaCircle2x2(targetPos.x - pPos.x, targetPos.y - pPos.y)
  if md > 1 and td <= 3 and inCircle2Target and not gotoPos then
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
      local tdx, tdy = targetPos.x - nx, targetPos.y - ny
      local nt = math.max(math.abs(tdx), math.abs(tdy))
      local sc = 0

      if nm <= 1 then
        sc = sc - 2200
      elseif nm == 2 or nm == 3 then
        sc = sc + 520
      elseif nm == 4 then
        sc = sc + 120
      else
        sc = sc - 180
      end

      if td > 3 then
        sc = sc + ((td - nt) * 880)
        if nt >= 2 and nt <= 3 then sc = sc + 360 end
        if inAreaCircle2x2(tdx, tdy) then sc = sc + 90 end
        if (math.abs(tdx) == 2 and math.abs(tdy) <= 1) or (math.abs(tdy) == 2 and math.abs(tdx) <= 1) or (math.abs(tdx) == 3 and math.abs(tdy) <= 2) or (math.abs(tdy) == 3 and math.abs(tdx) <= 2) then
          sc = sc + 75
        end
        if gotoPos then
          local ng = math.max(math.abs(nx - gotoPos.x), math.abs(ny - gotoPos.y))
          sc = sc + ((curGotoDist - ng) * 180)
        end
      else
        if nt > 3 then
          sc = sc - 950
        elseif nt == 3 then
          sc = sc + 300
        elseif nt == 2 then
          sc = sc + 320
          -- Prefere posicoes 2-tile que tambem acertam exevo max storm / exori zen (CIRCLE2X2)
          if inAreaCircle2x2(tdx, tdy) then
            sc = sc + 140
          end
        else
          sc = sc - 620
        end
        -- Favorece alinhamento de Wave4 (exevo jade hur / exevo gran monk hur) na distancia 2..3
        if (math.abs(tdx) == 2 and math.abs(tdy) <= 1) or (math.abs(tdy) == 2 and math.abs(tdx) <= 1) or (math.abs(tdx) == 3 and math.abs(tdy) <= 2) or (math.abs(tdy) == 3 and math.abs(tdx) <= 2) then
          sc = sc + 85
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

local function isVocAllowedForSpell(sp, vocId, lvl)
  if vocId == 24 then return true end
  if sp.voc then
    return vocId == sp.voc
  end
  local reqMin = sp.minVoc or 20
  if vocId >= reqMin then
    return true
  end
  -- Antes do sync do Opcode 54 concluir, permite testar spells Exalted no level adequado a menos que servidor bloqueie
  if reqMin == 21 and vocId == 20 and lvl >= 90 and not blockedVocSpells[sp.w] then
    return true
  end
  return false
end

local function isSpellIndividuallyReady(sp, curLvl, curMana, vocId)
  if curLvl < sp.lvl or curMana < sp.mp then return false end
  if blockedVocSpells[sp.w] then return false end
  if not isVocAllowedForSpell(sp, vocId, curLvl) then return false end
  if (spellCdUntil[sp.w] or 0) > now then return false end
  if (spellPendingUntil[sp.w] or 0) > now then return false end
  return true
end

local function isGroupReady(grp)
  return now >= (groupCdUntil[grp] or 0) and now >= (groupPendingUntil[grp] or 0)
end

local function effectiveHarmony()
  if now < optimisticHarmonyUntil then
    return math.max(harmonyCount, optimisticHarmony)
  end
  return harmonyCount
end

local function castSpellObj(sp, dir)
  if dir ~= nil and player:getDirection() ~= dir then
    turn(dir)
  end
  lastSentAt[sp.w] = now
  spellPendingUntil[sp.w] = now + 180
  groupPendingUntil[sp.grp] = now + 130
  if sp.setMaxH then
    optimisticHarmony = 5
    optimisticHarmonyUntil = now + 180
  elseif sp.addH and sp.addH > 0 then
    optimisticHarmony = math.min(5, effectiveHarmony() + sp.addH)
    optimisticHarmonyUntil = now + 180
  elseif sp.spend then
    optimisticHarmony = 0
    optimisticHarmonyUntil = now + 180
  end
  say(sp.w)
  return true
end

local function computeSpatial(pPos, tPos, tg, monsters)
  local clearTarget = hasSight(pPos, tPos)
  local curDir = player:getDirection()
  local c1, c2, c3, x5 = 0, 0, 0, 0
  local tc2 = 0

  local c2HitsTg = inAreaCircle2x2(tPos.x - pPos.x, tPos.y - pPos.y) and clearTarget
  local c3HitsTg = inAreaCircle3x3(tPos.x - pPos.x, tPos.y - pPos.y) and clearTarget
  local x5HitsTg = inAreaCross5x5(tPos.x - pPos.x, tPos.y - pPos.y) and clearTarget

  local shapes = {
    shortwave3 = { hits = { [0]=0, [1]=0, [2]=0, [3]=0 }, tgHit = { [0]=false, [1]=false, [2]=false, [3]=false } },
    wave4      = { hits = { [0]=0, [1]=0, [2]=0, [3]=0 }, tgHit = { [0]=false, [1]=false, [2]=false, [3]=false } },
    beam7      = { hits = { [0]=0, [1]=0, [2]=0, [3]=0 }, tgHit = { [0]=false, [1]=false, [2]=false, [3]=false } }
  }

  local tdx, tdy = tPos.x - pPos.x, tPos.y - pPos.y
  for d = 0, 3 do
    local tfwd, tlat = transformDir(tdx, tdy, d)
    if clearTarget then
      if inShapeDir(tfwd, tlat, "shortwave3") then shapes.shortwave3.tgHit[d] = true end
      if inShapeDir(tfwd, tlat, "wave4") then shapes.wave4.tgHit[d] = true end
      if inShapeDir(tfwd, tlat, "beam7") then shapes.beam7.tgHit[d] = true end
    end
  end

  for _, m in ipairs(monsters) do
    local dx, dy = m.x - pPos.x, m.y - pPos.y
    local cb = math.max(math.abs(dx), math.abs(dy))
    if cb <= 6 then
      if cb <= 1 then c1 = c1 + 1 end
      local inAnyAoe = (cb <= 5) and (
        inAreaCross5x5(dx, dy)
        or (dx == 0 or dy == 0)
        or (math.abs(dx) <= 3 and math.abs(dy) <= 3)
      )
      local sightOk = (cb <= 1) or (inAnyAoe and hasSight(pPos, m))
      if sightOk then
        if inAreaCircle2x2(dx, dy) then c2 = c2 + 1 end
        if inAreaCircle3x3(dx, dy) then c3 = c3 + 1 end
        if inAreaCross5x5(dx, dy) then x5 = x5 + 1 end
        if clearTarget and inAreaCircle2x2(m.x - tPos.x, m.y - tPos.y) then
          tc2 = tc2 + 1
        end
        for d = 0, 3 do
          local fwd, lat = transformDir(dx, dy, d)
          if inShapeDir(fwd, lat, "shortwave3") then shapes.shortwave3.hits[d] = shapes.shortwave3.hits[d] + 1 end
          if inShapeDir(fwd, lat, "wave4") then shapes.wave4.hits[d] = shapes.wave4.hits[d] + 1 end
          if inShapeDir(fwd, lat, "beam7") then shapes.beam7.hits[d] = shapes.beam7.hits[d] + 1 end
        end
      end
    end
  end

  local bestShape = {}
  for sName, sd in pairs(shapes) do
    local bestD, bestH, bestScore = curDir, 0, -1
    for d = 0, 3 do
      local h = sd.hits[d]
      if h > 0 then
        local sc = h * 100 + (sd.tgHit[d] and 25 or 0) + (d == curDir and 5 or 0)
        if sc > bestScore then
          bestScore = sc
          bestD = d
          bestH = h
        end
      end
    end
    bestShape[sName] = { dir = bestD, hits = bestH, tgHit = sd.tgHit[bestD] }
  end

  return {
    clearTarget = clearTarget,
    c1 = c1,
    c2 = math.max(c2, c2HitsTg and 1 or 0),
    c3 = math.max(c3, c3HitsTg and 1 or 0),
    x5 = math.max(x5, x5HitsTg and 1 or 0),
    tc2 = math.max(tc2, clearTarget and 1 or 0),
    c2HitsTg = c2HitsTg,
    c3HitsTg = c3HitsTg,
    x5HitsTg = x5HitsTg,
    dirShapes = bestShape,
    totalNear = math.max(1, x5)
  }
end

local function estimateSpellMetrics(sp, lvl, fist, atk, ml, td, tgHpPct, sen)
  local hits = 0
  local hitsPrimary = false
  local castDir = nil

  if sp.shape == "target" then
    if td <= sp.range and (not sp.blockWalls or sen.clearTarget) then
      hits = 1
      hitsPrimary = true
    end
  elseif sp.shape == "target_c2" then
    if td <= sp.range and sen.clearTarget then
      hits = sen.tc2
      hitsPrimary = true
    end
  elseif sp.shape == "self_c2" then
    hits = sen.c2
    hitsPrimary = sen.c2HitsTg
  elseif sp.shape == "self_c3" then
    hits = sen.c3
    hitsPrimary = sen.c3HitsTg
  elseif sp.shape == "self_x5" then
    hits = sen.x5
    hitsPrimary = sen.x5HitsTg
  else
    local sh = sen.dirShapes[sp.shape]
    if sh and sh.hits > 0 then
      hits = sh.hits
      hitsPrimary = sh.tgHit
      castDir = sh.dir
    end
  end

  if hits <= 0 then
    return nil
  end

  local curH = effectiveHarmony()
  local hMult = 1.0
  if sp.spend then
    local used = sp.maxChiBonus and math.min(7, curH + math.floor(stormChiCount / 2)) or curH
    local perCharge = (virtueId == 1) and 0.10 or 0.08
    hMult = 1.0 + (used * perCharge)
  end

  local rawBase = (fist * atk) * sp.coeff + sp.base + (lvl / sp.lvlDiv) + (ml * sp.mlCoeff * 1.125)
  local secDmg = (sp.secBase or 0) + ((sp.secFist or 0) * fist) + ((sp.secMl or 0) * ml)
  local perTargetDmg = (rawBase * hMult) + secDmg
  local totalDmg = perTargetDmg * hits

  -- Evita desperdiar Ultimate (gcd 4000ms) em 1 monstro quase morto
  if sp.gcd >= 4000 and hits == 1 and tgHpPct <= 22 then
    totalDmg = totalDmg * 0.28
  end

  -- Normaliza pelo numero de janelas de 2s preservando o burst do maior nuke de Harmonia
  local turnDiv = 1.0
  if sp.gcd >= 4000 then
    turnDiv = (hits >= 2) and 1.18 or 1.45
  end

  local score = totalDmg / turnDiv
  if hitsPrimary then
    score = score * 1.12
  end

  -- Desempate / sinergia de Harmonia e cura gratuita (exori gran jade / exevo jade hur)
  if sp.addH and sp.addH > 0 and curH < 5 then
    score = score * (1.0 + 0.03 * sp.addH)
  elseif sp.spend and curH == 0 and hits == 1 then
    score = score * 0.88
  end
  if sp.w == "exori gran jade" and player and player.getHealthPercent and player:getHealthPercent() <= 90 then
    score = score * 1.06
  end

  return {
    sp = sp,
    score = score,
    perTargetDmg = perTargetDmg,
    hits = hits,
    hitsPrimary = hitsPrimary,
    dir = castDir
  }
end

local function pickReadyHarmonySupportBuff(lvl, curMana, vocId, sen, tgHpPct, isKite)
  local curH = effectiveHarmony()
  local wantHarmony = (curH <= 3) or (now >= serenityUntil + 400)
  if wantHarmony and isSpellIndividuallyReady(SPELL_BY_WORDS["utito gran storm"], lvl, curMana, vocId) and sen.totalNear >= 1 then
    return SPELL_BY_WORDS["utito gran storm"]
  end
  if wantHarmony and isSpellIndividuallyReady(SPELL_BY_WORDS["utura gran jade"], lvl, curMana, vocId) and sen.totalNear >= 1 then
    return SPELL_BY_WORDS["utura gran jade"]
  end
  if wantHarmony and isSpellIndividuallyReady(SPELL_BY_WORDS["utura serena"], lvl, curMana, vocId) and sen.totalNear >= 1 then
    return SPELL_BY_WORDS["utura serena"]
  end
  if storage.gmAutoAvatar and (sen.totalNear >= 2 or tgHpPct >= 45) and now >= avatarUntil then
    if isSpellIndividuallyReady(SPELL_BY_WORDS["uteta avatar zen"], lvl, curMana, vocId) then
      return SPELL_BY_WORDS["uteta avatar zen"]
    end
  end
  if curH <= 3 and isSpellIndividuallyReady(SPELL_BY_WORDS["utura harmonia"], lvl, curMana, vocId) then
    return SPELL_BY_WORDS["utura harmonia"]
  end
  return nil
end

local function hasAnySupportToConsider(lvl, curMana, vocId, playerHpPct, isKite)
  if not isGroupReady(3) then return false end
  local curH = effectiveHarmony()
  if (curH <= 3 or now >= serenityUntil + 400) then
    if isSpellIndividuallyReady(SPELL_BY_WORDS["utito gran storm"], lvl, curMana, vocId) then return true end
    if isSpellIndividuallyReady(SPELL_BY_WORDS["utura gran jade"], lvl, curMana, vocId) then return true end
    if isSpellIndividuallyReady(SPELL_BY_WORDS["utura serena"], lvl, curMana, vocId) then return true end
  end
  if curH <= 3 and isSpellIndividuallyReady(SPELL_BY_WORDS["utura harmonia"], lvl, curMana, vocId) then
    return true
  end
  if storage.gmAutoAvatar and now >= avatarUntil and isSpellIndividuallyReady(SPELL_BY_WORDS["uteta avatar zen"], lvl, curMana, vocId) then
    return true
  end
  if now >= mantraUntil - 300 and isSpellIndividuallyReady(SPELL_BY_WORDS["utamo storm"], lvl, curMana, vocId) then
    return true
  end
  if now >= bambooUntil - 300 and isSpellIndividuallyReady(SPELL_BY_WORDS["utamo jade"], lvl, curMana, vocId) then
    return true
  end
  if now >= brawlUntil - 300 and isSpellIndividuallyReady(SPELL_BY_WORDS["utito mas monk"], lvl, curMana, vocId) then
    return true
  end
  if (not isKite or playerHpPct <= 85) and isSpellIndividuallyReady(SPELL_BY_WORDS["exeta jade res"], lvl, curMana, vocId) then
    return true
  end
  if virtueKnown and virtueId == 0 and (now - lastVirtueTryAt) >= 4000 and isSpellIndividuallyReady(SPELL_BY_WORDS["utito justica"], lvl, curMana, vocId) then
    return true
  end
  return false
end

local function tryCastSupportBuff(lvl, curMana, vocId, sen, td, tgHpPct, isKite)
  if not isGroupReady(3) then return false end

  local hBuff = pickReadyHarmonySupportBuff(lvl, curMana, vocId, sen, tgHpPct, isKite)
  if hBuff then
    return castSpellObj(hBuff)
  end

  if now >= mantraUntil - 300 and isSpellIndividuallyReady(SPELL_BY_WORDS["utamo storm"], lvl, curMana, vocId) and sen.totalNear >= 1 then
    return castSpellObj(SPELL_BY_WORDS["utamo storm"])
  end

  if now >= bambooUntil - 300 and sen.totalNear >= 1 then
    if isSpellIndividuallyReady(SPELL_BY_WORDS["utamo jade"], lvl, curMana, vocId) then
      return castSpellObj(SPELL_BY_WORDS["utamo jade"])
    end
  end

  if now >= brawlUntil - 300 and (sen.c1 >= 1 or (vocId == 23 and sen.totalNear >= 1)) then
    if isSpellIndividuallyReady(SPELL_BY_WORDS["utito mas monk"], lvl, curMana, vocId) then
      return castSpellObj(SPELL_BY_WORDS["utito mas monk"])
    end
  end

  local hpPct = player:getHealthPercent()
  if ((not isKite and sen.c3 >= 2) or (sen.c3 >= 1 and hpPct <= 70) or (sen.c2 >= 2 and hpPct <= 85)) and isSpellIndividuallyReady(SPELL_BY_WORDS["exeta jade res"], lvl, curMana, vocId) then
    return castSpellObj(SPELL_BY_WORDS["exeta jade res"])
  end

  if virtueKnown and virtueId == 0 and (now - lastVirtueTryAt) >= 4000 then
    if isSpellIndividuallyReady(SPELL_BY_WORDS["utito justica"], lvl, curMana, vocId) then
      lastVirtueTryAt = now
      return castSpellObj(SPELL_BY_WORDS["utito justica"])
    end
  end

  return false
end

local function collectNearbyMonsters(pPos)
  local monsters = {}
  local specs = (g_map and g_map.getSpectatorsInRange)
    and g_map.getSpectatorsInRange(pPos, false, 6, 6)
    or getSpectators()
  for _, sp in ipairs(specs) do
    if sp:isMonster() and not (sp.isDead and sp:isDead()) and not isSafeProtectedSummon(sp) then
      local s = sp:getPosition()
      if s and s.z == pPos.z then
        table.insert(monsters, s)
      end
    end
  end
  return monsters
end

local function runMonkRotation(isKite)
  if not player or (isInPz and isInPz()) then return end
  local tg = g_game.getAttackingCreature()
  if not tg or (tg.isDead and tg:isDead()) then return end
  if isSafeProtectedSummon(tg) then
    g_game.cancelAttack()
    return
  end

  local pPos, tPos = player:getPosition(), tg:getPosition()
  if not pPos or not tPos or pPos.z ~= tPos.z then return end

  local lvl = player:getLevel()
  local curMana = mana and mana() or player:getMana()
  local vocId = getMonkVocId()
  local playerHpPct = player:getHealthPercent()

  local attackReady = isGroupReady(1)
  local supportReady = hasAnySupportToConsider(lvl, curMana, vocId, playerHpPct, isKite)
  local needKiteStep = isKite and (now - lastStepAt >= 220) and not (player.isWalking and player:isWalking())

  if not attackReady and not supportReady and not needKiteStep then
    return
  end

  local monsters = collectNearbyMonsters(pPos)
  local td = math.max(math.abs(pPos.x - tPos.x), math.abs(pPos.y - tPos.y))
  if isKite then
    if g_game.getChaseMode() ~= 0 then
      g_game.setChaseMode(0)
    end
    if needKiteStep then
      stepKite(pPos, tPos, monsters, td)
    end
  end

  if not attackReady and not supportReady then
    return
  end

  local ml = (player.getMagicLevel and player:getMagicLevel()) or 10
  local fist = (player.getSkillLevel and Skill and Skill.Fist and player:getSkillLevel(Skill.Fist))
    or (player.getSkillLevel and player:getSkillLevel(0))
    or (30 + math.min(90, math.floor(lvl * 0.25)))
  local atk = math.max(18, math.min(62, 14 + math.floor(lvl / 12)))
  local tgHpPct = (tg.getHealthPercent and tg:getHealthPercent()) or 100
  local sen = computeSpatial(pPos, tPos, tg, monsters)

  if attackReady then
    local best = nil
    for _, sp in ipairs(ATTACK_SPELLS) do
      if isSpellIndividuallyReady(sp, lvl, curMana, vocId) then
        local eval = estimateSpellMetrics(sp, lvl, fist, atk, ml, td, tgHpPct, sen)
        if eval and (not best or eval.score > best.score) then
          best = eval
        end
      end
    end

    if best then
      -- Se a melhor magia consome Harmonia e temos pouca Harmonia, tenta encher com Support (Group 3, nao gasta turno de ataque) antes de gastar!
      if best.sp.spend and effectiveHarmony() <= 2 and isGroupReady(3) then
        local prepBuff = pickReadyHarmonySupportBuff(lvl, curMana, vocId, sen, tgHpPct, isKite)
        if prepBuff then
          return castSpellObj(prepBuff)
        end
      end
      return castSpellObj(best.sp, best.dir)
    end
  end

  if supportReady then
    return tryCastSupportBuff(lvl, curMana, vocId, sen, td, tgHpPct, isKite)
  end
end

-- PERF_OPT_V1
local staticMacro, kiteMacro
staticMacro = macro(100, "Monk Rot: Static", function()
  if kiteMacro and kiteMacro.isOn() then
    kiteMacro.setOff()
  end
  runMonkRotation(false)
end)

kiteMacro = macro(100, "Monk Rot: Kite", function()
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
