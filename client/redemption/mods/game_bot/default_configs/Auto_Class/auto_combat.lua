-- AUTO_CLASS_ROT_V2
-- Macro Unificada Auto-Classe: Base + Monk + 11 Super Promocoes (Classe, Level e Posicionamento em Tempo Real)
setDefaultTab("Main")

if storage._autoClassInitV1 == nil then
  storage._autoClassInitV1 = true
  storage._macros = storage._macros or {}
  storage._macros["Auto: Classe & Rotacao"] = true
  storage.acAutoPos = true
  storage.acUseUE = true
  storage.acAutoBuffs = true
  storage.acAutoAvatar = true
end
if type(storage.acAutoPos) ~= "boolean" then storage.acAutoPos = true end
if type(storage.acUseUE) ~= "boolean" then storage.acUseUE = true end
if type(storage.acAutoBuffs) ~= "boolean" then storage.acAutoBuffs = true end
if type(storage.acAutoAvatar) ~= "boolean" then storage.acAutoAvatar = true end

UI.Label("Auto Classe & Rotacao")
local lblClass = UI.Label("Classe: Detectando...")
local lblState = UI.Label("Nivel: -- | Luta: --")

local posBtn = UI.Button(storage.acAutoPos and "Auto Posicionamento: ON" or "Auto Posicionamento: OFF", function(widget)
  storage.acAutoPos = not storage.acAutoPos
  widget:setText(storage.acAutoPos and "Auto Posicionamento: ON" or "Auto Posicionamento: OFF")
  widget:setColor(storage.acAutoPos and "#34d399" or "#f87171")
end)
posBtn:setColor(storage.acAutoPos and "#34d399" or "#f87171")

local ueBtn = UI.Button(storage.acUseUE and "Usar UE / Ultimates: ON" or "Usar UE / Ultimates: OFF", function(widget)
  storage.acUseUE = not storage.acUseUE
  widget:setText(storage.acUseUE and "Usar UE / Ultimates: ON" or "Usar UE / Ultimates: OFF")
  widget:setColor(storage.acUseUE and "#34d399" or "#f87171")
end)
ueBtn:setColor(storage.acUseUE and "#34d399" or "#f87171")

local buffBtn = UI.Button(storage.acAutoBuffs and "Auto Buffs (Utito/Utamo): ON" or "Auto Buffs (Utito/Utamo): OFF", function(widget)
  storage.acAutoBuffs = not storage.acAutoBuffs
  widget:setText(storage.acAutoBuffs and "Auto Buffs (Utito/Utamo): ON" or "Auto Buffs (Utito/Utamo): OFF")
  widget:setColor(storage.acAutoBuffs and "#34d399" or "#f87171")
end)
buffBtn:setColor(storage.acAutoBuffs and "#34d399" or "#f87171")

local gCd, lGlob, hCd, lHeal, pCd, lPot, lSov, aBase = 2000, 0, 1000, 0, 1000, 0, 0, nil
local sCd = {}
local groupCdUntil = { [1] = 0, [2] = 0, [3] = 0 }
local groupPendingUntil = { [1] = 0, [2] = 0, [3] = 0 }
local spellCdUntil = {}
local spellPendingUntil = {}
local buffActiveUntil = {}
local lastSentAt = {}
local blockedVocSpells = {}
local warUeBlockedUntil = 0
local lastSyncReqAt = 0
local lastStepAt = 0
local lastGotoPos = nil
local lastTargetId = 0
local lastVocKey = nil
local lastVocId = -1
local lastLblClass, lastLblState = "", ""

-- Estado dinamico de Monk / Super Promocoes via Opcode 54
local detectedSuperVoc = 0
local detectedServerVoc = 0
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

local function hasVal(t, v)
  if not t then return true end
  for i = 1, #t do
    if t[i] == v then return true end
  end
  return false
end

local KNOWN_FAMILIAR_NAMES = {
  ["emberwing"] = true,
  ["skullfrost"] = true,
  ["thundergiant"] = true,
  ["grovebeast"] = true,
  ["omniphant"] = true,
  ["moonhunter"] = true,
  ["astral"] = true,
  ["monk familiar"] = true
}

local function isSafeProtectedSummon(creature)
  if not creature then return false end
  if type(isProtectedSummon) == "function" then
    local ok, res = pcall(isProtectedSummon, creature)
    if ok then return res == true end
  end
  if creature.isPlayer and creature:isPlayer() then return false end
  if creature.isFamiliarOrSummon and creature:isFamiliarOrSummon() then return true end
  if creature.isFriendlySummon and creature:isFriendlySummon() then return true end
  if creature.isOwnSummon and creature:isOwnSummon() then return true end
  if creature.isFamiliar and creature:isFamiliar() then return true end
  if creature.isAlly and creature:isAlly() then return true end
  if creature.getType then
    local ct = creature:getType()
    if ct == CreatureTypeSummonOwn or ct == CreatureTypeSummonOther or ct == 3 or ct == 4 then
      return true
    end
  end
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

local function chkSt(fn, b)
  if type(fn) == "function" then
    local ok, r = pcall(fn)
    if ok and r then return true end
  end
  if player and b then
    if type(player.hasState) == "function" then
      local ok, r = pcall(function() return player:hasState(b) end)
      if ok and r then return true end
    end
    if type(player.getStates) == "function" and math.floor((player:getStates() or 0) / b) % 2 == 1 then
      return true
    end
  end
  return false
end

local function cntM(rng)
  local c, p = 0, player:getPosition()
  local specs = (g_map and g_map.getSpectatorsInRange)
    and g_map.getSpectatorsInRange(p, false, rng, rng)
    or getSpectators(false)
  for _, s in ipairs(specs) do
    if s:isMonster() and not s:isDead() and not isSafeProtectedSummon(s) then
      local sp = s:getPosition()
      if sp and sp.z == p.z and math.max(math.abs(p.x - sp.x), math.abs(p.y - sp.y)) <= rng then
        c = c + 1
      end
    end
  end
  return c
end

local function getSpellsLib()
  if Spells and Spells.getEffectivePrimaryVocationId then return Spells end
  if modules and modules.gamelib and modules.gamelib.Spells then return modules.gamelib.Spells end
  return nil
end

local SUPER_NAME_TO_VOC = {
  ["inferno sorcerer"] = 11, ["void sorcerer"] = 12, ["terra druid"] = 13, ["frost druid"] = 14,
  ["holy paladin"] = 15, ["iron paladin"] = 16, ["blood knight"] = 17, ["templar knight"] = 18,
  ["tempest sorcerer"] = 19, ["exalted monk"] = 21, ["storm monk"] = 22, ["jade monk"] = 23,
  ["the others"] = 24
}

local VOC_PROFILE = {
  [0]  = { key = "rook",         base = "rook",     label = "Rookgaard" },
  [9]  = { key = "rook",         base = "rook",     label = "Rook Guard" },
  [10] = { key = "rook",         base = "rook",     label = "Rook Recruiter" },
  [1]  = { key = "sorcerer",     base = "sorcerer", label = "Sorcerer" },
  [5]  = { key = "sorcerer",     base = "sorcerer", label = "Master Sorcerer" },
  [2]  = { key = "druid",        base = "druid",    label = "Druid" },
  [6]  = { key = "druid",        base = "druid",    label = "Elder Druid" },
  [3]  = { key = "paladin",      base = "paladin",  label = "Paladin" },
  [7]  = { key = "paladin",      base = "paladin",  label = "Royal Paladin" },
  [4]  = { key = "knight",       base = "knight",   label = "Knight" },
  [8]  = { key = "knight",       base = "knight",   label = "Elite Knight" },
  [20] = { key = "monk",         base = "monk",     label = "Monk" },
  [21] = { key = "exalted_monk", base = "monk",     label = "Exalted Monk" },
  [11] = { key = "inferno_ms",   base = "sorcerer", label = "Inferno Sorcerer", super = true },
  [12] = { key = "void_ms",      base = "sorcerer", label = "Void Sorcerer",    super = true },
  [19] = { key = "tempest_ms",   base = "sorcerer", label = "Tempest Sorcerer", super = true },
  [13] = { key = "terra_ed",     base = "druid",    label = "Terra Druid",      super = true },
  [14] = { key = "frost_ed",     base = "druid",    label = "Frost Druid",      super = true },
  [15] = { key = "holy_rp",      base = "paladin",  label = "Holy Paladin",     super = true },
  [16] = { key = "iron_rp",      base = "paladin",  label = "Iron Paladin",     super = true },
  [17] = { key = "blood_ek",     base = "knight",   label = "Blood Knight",     super = true },
  [18] = { key = "templar_ek",   base = "knight",   label = "Templar Knight",   super = true },
  [22] = { key = "storm_monk",   base = "monk",     label = "Storm Monk",       super = true },
  [23] = { key = "jade_monk",    base = "monk",     label = "Jade Monk",        super = true },
  [24] = { key = "the_others",   base = "knight",   label = "The Others",       super = true }
}

local RAW_FALLBACK = {
  [0] = 0,
  [1] = 8,  -- Knight
  [2] = 7,  -- Paladin
  [3] = 5,  -- Sorcerer
  [4] = 6,  -- Druid
  [5] = 20  -- Monk
}

local function requestVocSyncIfNeeded()
  if not g_game or not g_game.isOnline or not g_game.isOnline() then return end
  if (now - lastSyncReqAt) < 5000 then return end
  lastSyncReqAt = now
  local mod = modules and modules.game_superpromotion
  if mod and mod.sendHandshake then
    pcall(mod.sendHandshake)
  end
  local pg = g_game.getProtocolGame and g_game.getProtocolGame()
  if pg and pg.sendExtendedOpcode then
    pcall(pg.sendExtendedOpcode, pg, 54, '{"action":"sync","hasUi":true}')
  end
end

local function resolveClassInfo()
  local vocId = 0
  local spLib = getSpellsLib()
  local spState = (spLib and spLib.getSuperPromotionState) and spLib.getSuperPromotionState() or nil
  local sid = spState and tonumber(spState.superId) or 0
  local svid = spState and tonumber(spState.vocationId) or 0
  local sname = spState and tostring(spState.name or ""):lower() or ""

  if sid >= 11 and sid <= 24 then
    vocId = sid
  elseif svid >= 1 and svid <= 24 then
    vocId = svid
  end

  if vocId == 0 and player and player.getSuperVocationId then
    local psid = tonumber(player:getSuperVocationId()) or 0
    if psid >= 11 and psid <= 24 then vocId = psid end
  end
  if vocId == 0 and player and player.getSuperVocationName then
    local psname = tostring(player:getSuperVocationName() or ""):lower()
    if SUPER_NAME_TO_VOC[psname] then vocId = SUPER_NAME_TO_VOC[psname] end
  end
  if vocId == 0 and SUPER_NAME_TO_VOC[sname] then
    vocId = SUPER_NAME_TO_VOC[sname]
  end
  if vocId == 0 then
    if detectedSuperVoc >= 11 then
      vocId = detectedSuperVoc
    elseif detectedServerVoc >= 1 then
      vocId = detectedServerVoc
    end
  end

  local rawClientVoc = (player and player.getVocation) and (tonumber(player:getVocation()) or 0) or 0
  if vocId == 0 then
    if rawClientVoc > 0 then
      requestVocSyncIfNeeded()
      vocId = RAW_FALLBACK[rawClientVoc] or 0
    elseif spLib and spLib.getEffectivePrimaryVocationId then
      vocId = tonumber(spLib.getEffectivePrimaryVocationId(player)) or 0
    end
  end

  -- Garante coerencia caso player troque para classe completamente diferente antes do sync Opcode 54
  local expectedRaw = {
    rook = 0, knight = 1, blood_ek = 1, templar_ek = 1,
    paladin = 2, holy_rp = 2, iron_rp = 2,
    sorcerer = 3, inferno_ms = 3, void_ms = 3, tempest_ms = 3,
    druid = 4, terra_ed = 4, frost_ed = 4,
    monk = 5, exalted_monk = 5, storm_monk = 5, jade_monk = 5, the_others = 5
  }
  local prof = VOC_PROFILE[vocId] or VOC_PROFILE[0]
  if vocId ~= 24 and rawClientVoc ~= (expectedRaw[prof.key] or rawClientVoc) then
    detectedSuperVoc = 0
    detectedServerVoc = 0
    vocId = RAW_FALLBACK[rawClientVoc] or 0
    prof = VOC_PROFILE[vocId] or VOC_PROFILE[0]
  end

  return vocId, prof
end

local function registerSuperPromoSync()
  local spLib = getSpellsLib()
  if spLib and spLib.registerSuperPromoListener then
    spLib.registerSuperPromoListener("auto_class_rot_v1", function(state, data)
      if type(state) == "table" then
        local sid = tonumber(state.superId) or 0
        local vid = tonumber(state.vocationId) or 0
        if sid >= 11 then
          detectedSuperVoc = sid
        end
        if vid >= 1 then
          detectedServerVoc = vid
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
  end
end
registerSuperPromoSync()

-- CURAS E DEBUFFS (alinhados com spells.xml; getHM preserva custo padrao para autoPot)
local heals = {
  knight   = { {"exura med ico", 80, 90, 300}, {"exura ico", 88, 40, 10}, {"exura infir ico", 92, 10, 1} },
  paladin  = { {"exura gran san", 70, 210, 60}, {"exura san", 85, 135, 35}, {"exura gran", 88, 70, 20}, {"exura", 90, 20, 8}, {"exura infir", 94, 6, 1} },
  sorcerer = { {"exura vita", 72, 160, 30}, {"exura gran", 85, 70, 20}, {"exura", 92, 20, 8}, {"exura infir", 94, 6, 1} },
  druid    = { {"exura vita", 72, 160, 30}, {"exura gran", 85, 70, 20}, {"exura", 92, 20, 8}, {"exura infir", 94, 6, 1} },
  monk     = { {"exura balance", 68, 220, 130, 4, 21}, {"exura gran mas monk", 80, 190, 85, 2, 21}, {"exura monk", 90, 45, 18, 1, 20}, {"exura", 90, 20, 8, 1, 20}, {"exura infir", 94, 6, 1, 1, 20} },
  rook     = { {"exura dis", 88, 5, 1, 1, 0, true} }
}

local eHeals = {
  knight   = { {"exura gran ico", 35, 200, 80, 300} },
  sorcerer = { {"exura max vita", 58, 260, 300, 6} },
  druid    = { {"exura max vita", 58, 260, 300, 6} }
}

local rHeals = {
  knight  = { {"utura gran", 93, 165, 100, 60}, {"utura", 92, 75, 50, 60} },
  paladin = { {"utura gran", 93, 165, 100, 60}, {"utura", 92, 75, 50, 60} }
}

local sHeals = {
  templar_ek = { {"exura citadel ico", 74, 290, 525, 14} },
  iron_rp    = { {"exura max san", 76, 290, 400, 7} },
  terra_ed   = { {"exura max sio", 78, 560, 425, 11} },
  jade_monk  = { {"exura gran mas jade", 78, 540, 545, 14} }
}

local function getHM(b)
  local l = player:getLevel()
  for _, s in ipairs(heals[b] or {}) do
    if l >= s[4] then return s[3] end
  end
  return 0
end

local function castHealWords(w)
  lastSentAt[w] = now
  spellPendingUntil[w] = now + 180
  groupPendingUntil[2] = now + 140
  say(w)
  sCd[w] = now
  lHeal = now
  return true
end

local function canCastHealEntry(s, l, mp, hp, vocId)
  if hp > s[2] or l < s[4] or mp < s[3] then return false end
  if blockedVocSpells[s[1]] then return false end
  if s[6] and vocId < s[6] then return false end
  if s[7] and vocId ~= 0 then return false end
  if (spellPendingUntil[s[1]] or 0) > now then return false end
  if (spellCdUntil[s[1]] or 0) > now then return false end
  if s[5] and (now - (sCd[s[1]] or 0)) < s[5] * 1000 then return false end
  return true
end

local function autoHeal(b, sub, vocId)
  if (now - lHeal) < hCd or now < groupCdUntil[2] or now < groupPendingUntil[2] then return false end
  local hp, mp, l = player:getHealthPercent(), player:getMana(), player:getLevel()
  for _, s in ipairs(sHeals[sub] or {}) do
    if canCastHealEntry(s, l, mp, hp, vocId) then return castHealWords(s[1]) end
  end
  for _, s in ipairs(eHeals[b] or {}) do
    if canCastHealEntry(s, l, mp, hp, vocId) then return castHealWords(s[1]) end
  end
  if b == "monk" and vocId >= 21 and hp <= 82 and hp > 56 then
    local gmm = heals.monk[2]
    if canCastHealEntry(gmm, l, mp, hp, vocId) then return castHealWords(gmm[1]) end
  end
  for _, s in ipairs(heals[b] or {}) do
    if canCastHealEntry(s, l, mp, hp, vocId) then return castHealWords(s[1]) end
  end
  for _, s in ipairs(rHeals[b] or {}) do
    if canCastHealEntry(s, l, mp, hp, vocId) then return castHealWords(s[1]) end
  end
  return false
end

local debuffs = {
  knight   = { {"paralyze","exura ico",40,10,1,1}, {"paralyze","exura infir ico",10,1,1,1}, {"bleed","exana kor",30,45,6}, {"poison","exana pox",30,10,6} },
  paladin  = { {"paralyze","exura",20,8,1,1}, {"paralyze","exura infir",6,1,1,1}, {"curse","exana mort",40,80,6}, {"poison","exana pox",30,10,6} },
  sorcerer = { {"paralyze","exura",20,8,1,1}, {"paralyze","exura infir",6,1,1,1}, {"poison","exana pox",30,10,6} },
  druid    = { {"paralyze","exura",20,8,1,1}, {"paralyze","exura infir",6,1,1,1}, {"bleed","exana kor",30,45,6}, {"burn","exana flam",30,30,6}, {"energy","exana vis",30,22,6}, {"poison","exana pox",30,10,6} },
  monk     = { {"paralyze","exura monk",45,18,1,1}, {"paralyze","exura",20,8,1,1}, {"paralyze","exura infir",6,1,1,1}, {"poison","exana pox",30,10,6} }
}

local function hasDeb(t)
  if t == "poison" then return chkSt(isPoisoned or isPoisioned, 1)
  elseif t == "burn" then return chkSt(isBurning, 2)
  elseif t == "energy" then return chkSt(isEnergized, 4)
  elseif t == "paralyze" then return chkSt(isParalyzed, 32)
  elseif t == "curse" then return chkSt(isCursed, 2048)
  elseif t == "bleed" then return chkSt(isBleeding, 32768) end
  return false
end

local function autoDebuff(b)
  if b == "rook" then
    if hasDeb("poison") and (now - lPot) >= pCd and findItem(7644) then
      useWith(7644, player)
      lPot = now
      return true
    end
    return false
  end
  if (now - lHeal) < hCd or now < groupCdUntil[2] or now < groupPendingUntil[2] then return false end
  local l, mp, hp = player:getLevel(), player:getMana(), player:getHealthPercent()
  for _, s in ipairs(debuffs[b] or {}) do
    if (s[6] or hp > 80) and l >= s[4] and mp >= s[3] and not blockedVocSpells[s[2]] and (now - (sCd[s[2]] or 0)) >= s[5] * 1000 and (spellCdUntil[s[2]] or 0) <= now and hasDeb(s[1]) then
      return castHealWords(s[2])
    end
  end
  return false
end

-- POCOES: {id,lvl,avg,classes,flag(1=sov,2=lr)} -- PRESERVADO INTEGRALMENTE DO SCRIPT ORIGINAL
local AC, AR = {"knight","paladin","sorcerer","druid","monk"}, {"knight","paladin","sorcerer","druid","monk","rook"}
local hpT = {{31227,400,1400,{"knight"}},{31230,450,1175,AC,1},{23375,200,950,{"knight"}},{7643,130,715,{"knight"}},{31229,400,700,{"paladin","monk"}},{23374,130,475,{"paladin","monk"}},{239,80,500,{"knight"}},{7642,80,300,{"paladin","monk"}},{236,50,300,{"knight","paladin","monk"}},{266,1,165,AR},{7876,1,72,AR}}
local mpT = {{31228,400,760,{"sorcerer","druid"}},{31229,400,310,{"paladin","monk"}},{31227,400,230,{"knight"},2},{23373,130,490,{"sorcerer","druid"}},{23374,130,195,{"paladin","monk"}},{238,80,195,{"sorcerer","druid"}},{7642,80,150,{"paladin","monk"}},{237,50,150,AC},{268,1,105,AR}}
local pR = {knight={60,82,5,45,30},paladin={65,82,3,55,40},sorcerer={65,82,2,65,50},druid={65,82,2,65,50},monk={65,82,3,55,40},rook={60,75,3,30,20}}
local function canP(p,b,l) if l<p[2] or not hasVal(p[4],b) then return false end if p[5]==1 and (now-lSov)<12000 then return false end return findItem(p[1])~=nil end
local function drk(p) useWith(p[1],player);lPot=now;if p[5]==1 then lSov=now end return true end
local function findHP(b,l,miss,minH)
 local best,fit=nil,nil
 for _,p in ipairs(hpT) do if p[5]~=1 and p[3]>=minH and canP(p,b,l) then if not best or p[3]>best[3] then best=p end if p[3]>=miss*0.8 and (not fit or p[3]<fit[3]) then fit=p end end end
 return best,fit or best
end
local function drkMP(b,l,miss,f)
 local fb,lr=nil,nil
 for _,p in ipairs(mpT) do if canP(p,b,l) then if p[5]==2 then lr=p else if miss>=p[3]*0.8 then return drk(p) end if not fb then fb=p end end end end
 if f then local p=fb or lr if p then return drk(p) end end return false
end
local function autoPot(b)
 aBase=b;if (now-lPot)<pCd then return false end
 local r=pR[b];if not r then return false end
 local mHp,mp,mMp=math.max(1,player:getMaxHealth()),player:getMana(),math.max(1,player:getMaxMana())
 local missHp,hpP,mpP,missMp=mHp-player:getHealth(),player:getHealthPercent(),math.floor((mp/mMp)*100),mMp-mp
 local l,hm,isM=player:getLevel(),getHM(b),(b=="sorcerer" or b=="druid")
 local minH,sov=isM and (mHp*0.10) or 0,nil
 for _,p in ipairs(hpT) do if p[5]==1 and canP(p,b,l) then sov=p break end end
 if hpP<=r[1] or (hpP<=r[2] and cntM(1)>=r[3]) then
  local best=findHP(b,l,missHp,minH)
  if sov and (not best or sov[3]>best[3]) then return drk(sov) end
  if isM and mp<hm*2 and drkMP(b,l,missMp,true) then return true end
  if best then return drk(best) end return drkMP(b,l,missMp,true)
 end
 if hpP<=r[2] then
  if mp<hm*2 and drkMP(b,l,missMp,true) then return true end
  if sov and mpP<=55 and missHp>=800 then return drk(sov) end
  if isM and mpP<=r[4] and drkMP(b,l,missMp,false) then return true end
  local _,pot=findHP(b,l,missHp,minH);if pot and (missHp>=pot[3]*0.6 or hpP<=75) then return drk(pot) end
 end
 local mpLim=(g_game.isAttacking() or cntM(5)>0) and r[4] or r[5]
 if mpP<=mpLim or mp<hm*2 then return drkMP(b,l,missMp,mpP<=30 or mp<hm) end
 return false
end

-- ROTACAO COMPLETA POR CLASSE, SUPER CLASSE E LEVEL (alinhada com spells.xml)
local function getTgt()
  if not g_game.isAttacking() then return nil end
  local tg = g_game.getAttackingCreature()
  if not tg or tg:isDead() then return nil end
  if isSafeProtectedSummon(tg) then
    g_game.cancelAttack()
    return nil
  end
  local p, tp = player:getPosition(), tg:getPosition()
  if not p or not tp or tp.z ~= p.z then return nil end
  return tg, math.max(math.abs(p.x - tp.x), math.abs(p.y - tp.y)), p, tp
end

local function hasM(c, pct)
  local mp, mMp = player:getMana(), math.max(1, player:getMaxMana())
  return mp >= c and (mp - c) >= math.max(math.floor(mMp * (pct / 100)), getHM(aBase))
end

local function hasSight(pPos, dstPos)
  if g_map and g_map.isSightClear then
    return g_map.isSightClear(pPos, dstPos)
  end
  return true
end

local CLASS_SPELLS = {
  rook = {
    mp = 10,
    buffs = {},
    attacks = {
      { w = "exevo dis flam hur", mp = 5, cd = 4000, gcd = 2000, lvl = 1, shape = "wave4", rng = 3, minMobs = 1, pwr = 15, vocEq = 0 }
    }
  },

  knight = {
    mp = 15,
    buffs = {
      { w = "utito tempo", mp = 290, cd = 2000, dur = 10000, lvl = 60, hpMin = 85, mobs = 3, rng = 2 },
      { w = "exeta amp res", mp = 80, cd = 4000, dur = 4000, lvl = 150, mobs = 1, rng = 3, minDist = 2, maxDist = 3 }
    },
    attacks = {
      { w = "exori gran",     mp = 270, cd = 6000,  gcd = 2000, lvl = 90,  shape = "self_s1", rng = 1, minMobs = 2, pwr = 110, skipTwoLow = 25 },
      { w = "exori min",      mp = 200, cd = 6000,  gcd = 2000, lvl = 70,  shape = "wave6",   rng = 1, minMobs = 2, pwr = 92 },
      { w = "exori",          mp = 105, cd = 4000,  gcd = 2000, lvl = 35,  shape = "self_s1", rng = 1, minMobs = 2, pwr = 86 },
      { w = "exori mas",      mp = 160, cd = 8000,  gcd = 2000, lvl = 33,  shape = "self_c3", rng = 3, minMobs = 3, pwr = 76 },
      { w = "exori gran ico", mp = 300, cd = 30000, gcd = 4000, lvl = 110, shape = "target",  rng = 1, minMobs = 1, pwr = 104, minTgHp = 25 },
      { w = "exori ico",      mp = 30,  cd = 6000,  gcd = 2000, lvl = 16,  shape = "target",  rng = 1, minMobs = 1, pwr = 60 },
      { w = "exori hur",      mp = 40,  cd = 6000,  gcd = 2000, lvl = 28,  shape = "target",  rng = 5, minMobs = 1, pwr = 48 }
    }
  },

  blood_ek = {
    mp = 15,
    buffs = {
      { w = "utito sanguis",       mp = 330, cd = 40000, dur = 9000,  lvl = 495, soul = 4, hpMin = 72, mobs = 2, rng = 3 },
      { w = "utito sanguis tempo", mp = 260, cd = 2000,  dur = 10000, lvl = 55,  hpMin = 65, mobs = 1, rng = 3 },
      { w = "utito tempo",         mp = 290, cd = 2000,  dur = 10000, lvl = 60,  hpMin = 88, mobs = 4, rng = 2 },
      { w = "exeta amp res",       mp = 80,  cd = 4000,  dur = 4000,  lvl = 150, mobs = 1, rng = 3, minDist = 2, maxDist = 3 }
    },
    attacks = {
      { w = "exori ultimas gore", mp = 580, cd = 32000, gcd = 2000, lvl = 600, soul = 7, shape = "self_c3",    rng = 3, minMobs = 3, pwr = 220, isUE = true },
      { w = "exori rush",         mp = 240, cd = 11000, gcd = 2000, lvl = 540, soul = 3, shape = "shortwave3", rng = 2, minMobs = 2, pwr = 185 },
      { w = "exori sanguis res",  mp = 210, cd = 12000, gcd = 2000, lvl = 465, shape = "self_c2",    rng = 2, minMobs = 2, pwr = 168 },
      { w = "exori max",          mp = 300, cd = 8000,  gcd = 2000, lvl = 440, shape = "self_c2",    rng = 2, minMobs = 2, pwr = 156 },
      { w = "exori gran",         mp = 270, cd = 6000,  gcd = 2000, lvl = 90,  shape = "self_s1",    rng = 1, minMobs = 2, pwr = 110, skipTwoLow = 25 },
      { w = "exori min",          mp = 200, cd = 6000,  gcd = 2000, lvl = 70,  shape = "wave6",      rng = 1, minMobs = 2, pwr = 92 },
      { w = "exori",              mp = 105, cd = 4000,  gcd = 2000, lvl = 35,  shape = "self_s1",    rng = 1, minMobs = 2, pwr = 86 },
      { w = "exori mas",          mp = 160, cd = 8000,  gcd = 2000, lvl = 33,  shape = "self_c3",    rng = 3, minMobs = 3, pwr = 76 },
      { w = "exori sanguis",      mp = 150, cd = 4500,  gcd = 2000, lvl = 400, shape = "target",     rng = 1, minMobs = 1, pwr = 142 },
      { w = "exori rush",         mp = 240, cd = 11000, gcd = 2000, lvl = 540, soul = 3, shape = "shortwave3", rng = 2, minMobs = 1, pwr = 128, minTgHp = 28 },
      { w = "exori gran ico",     mp = 300, cd = 30000, gcd = 4000, lvl = 110, shape = "target",     rng = 1, minMobs = 1, pwr = 104, minTgHp = 25 },
      { w = "exori ico",          mp = 30,  cd = 6000,  gcd = 2000, lvl = 16,  shape = "target",     rng = 1, minMobs = 1, pwr = 60 },
      { w = "exori hur",          mp = 40,  cd = 6000,  gcd = 2000, lvl = 28,  shape = "target",     rng = 5, minMobs = 1, pwr = 48 }
    }
  },

  templar_ek = {
    mp = 15,
    buffs = {
      { w = "utamo citadel",     mp = 320, cd = 40000, dur = 9000,  lvl = 480, soul = 4, hpMax = 92, mobs = 1, rng = 3 },
      { w = "utito aegis tempo", mp = 280, cd = 2000,  dur = 10000, lvl = 60,  hpMin = 65, mobs = 1, rng = 3 },
      { w = "exeta amp res",     mp = 80,  cd = 4000,  dur = 4000,  lvl = 150, mobs = 1, rng = 3, minDist = 2, maxDist = 3 }
    },
    attacks = {
      { w = "exori ultimas aegis", mp = 580, cd = 32000, gcd = 2000, lvl = 610, soul = 7, shape = "self_c3", rng = 3, minMobs = 3, pwr = 215, isUE = true },
      { w = "exori justiciar",     mp = 340, cd = 13000, gcd = 2000, lvl = 565, soul = 3, shape = "wave4",   rng = 3, minMobs = 2, pwr = 180 },
      { w = "exeta max res",       mp = 225, cd = 9000,  gcd = 2000, lvl = 435, shape = "self_c3", rng = 3, minMobs = 2, pwr = 160 },
      { w = "exori gran",          mp = 270, cd = 6000,  gcd = 2000, lvl = 90,  shape = "self_s1", rng = 1, minMobs = 2, pwr = 110, skipTwoLow = 25 },
      { w = "exori min",           mp = 200, cd = 6000,  gcd = 2000, lvl = 70,  shape = "wave6",   rng = 1, minMobs = 2, pwr = 92 },
      { w = "exori",               mp = 105, cd = 4000,  gcd = 2000, lvl = 35,  shape = "self_s1", rng = 1, minMobs = 2, pwr = 86 },
      { w = "exori mas",           mp = 160, cd = 8000,  gcd = 2000, lvl = 33,  shape = "self_c3", rng = 3, minMobs = 3, pwr = 76 },
      { w = "exori aegis",         mp = 145, cd = 5000,  gcd = 2000, lvl = 400, shape = "target",  rng = 1, minMobs = 1, pwr = 138 },
      { w = "exori justiciar",     mp = 340, cd = 13000, gcd = 2000, lvl = 565, soul = 3, shape = "wave4",   rng = 3, minMobs = 1, pwr = 122, minTgHp = 28 },
      { w = "exori gran ico",      mp = 300, cd = 30000, gcd = 4000, lvl = 110, shape = "target",  rng = 1, minMobs = 1, pwr = 104, minTgHp = 25 },
      { w = "exori ico",           mp = 30,  cd = 6000,  gcd = 2000, lvl = 16,  shape = "target",  rng = 1, minMobs = 1, pwr = 60 },
      { w = "exori hur",           mp = 40,  cd = 6000,  gcd = 2000, lvl = 28,  shape = "target",  rng = 5, minMobs = 1, pwr = 48 },
      { w = "utori aegis",         mp = 45,  cd = 30000, gcd = 2000, lvl = 50,  shape = "target",  rng = 2, minMobs = 1, pwr = 32, minTgHp = 45 }
    }
  },

  paladin = {
    mp = 15,
    buffs = {},
    attacks = {
      { w = "exevo mas san",  mp = 160, cd = 4000, gcd = 2000, lvl = 50, shape = "self_c3", rng = 3, minMobs = 2, pwr = 115 },
      { w = "exori gran con", mp = 55,  cd = 8000, gcd = 2000, lvl = 90, shape = "target",  rng = 7, minMobs = 1, pwr = 98 },
      { w = "exori san",      mp = 20,  cd = 2000, gcd = 2000, lvl = 40, shape = "target",  rng = 4, minMobs = 1, pwr = 76 },
      { w = "exori con",      mp = 25,  cd = 2000, gcd = 2000, lvl = 23, shape = "target",  rng = 7, minMobs = 1, pwr = 65 }
    }
  },

  holy_rp = {
    mp = 15,
    buffs = {
      { w = "utito gran san", mp = 340, cd = 40000, dur = 10000, lvl = 480, hpMin = 72, mobs = 2, rng = 5 },
      { w = "exeta gran con", mp = 220, cd = 24000, dur = 12000, lvl = 455, mobs = 1, rng = 6 }
    },
    attacks = {
      { w = "exevo ultimas san", mp = 780, cd = 32000, gcd = 2000, lvl = 610, soul = 7, shape = "self_x5", rng = 5, minMobs = 4, pwr = 225, isUE = true },
      { w = "exevo lux san",     mp = 290, cd = 9000,  gcd = 2000, lvl = 515, shape = "wave4",   rng = 3, minMobs = 2, pwr = 185 },
      { w = "exevo max san",     mp = 360, cd = 9000,  gcd = 2000, lvl = 430, shape = "self_c3", rng = 3, minMobs = 2, pwr = 170 },
      { w = "exevo mas san",     mp = 160, cd = 4000,  gcd = 2000, lvl = 50,  shape = "self_c3", rng = 3, minMobs = 2, pwr = 115 },
      { w = "exori gran san",    mp = 330, cd = 11000, gcd = 2000, lvl = 560, soul = 3, shape = "target",  rng = 6, minMobs = 1, pwr = 152 },
      { w = "exori seraph con",  mp = 145, cd = 4000,  gcd = 2000, lvl = 400, shape = "target",  rng = 6, minMobs = 1, pwr = 138 },
      { w = "exori gran lux",    mp = 55,  cd = 8000,  gcd = 2000, lvl = 90,  shape = "target",  rng = 7, minMobs = 1, pwr = 98 },
      { w = "exori san",         mp = 20,  cd = 2000,  gcd = 2000, lvl = 40,  shape = "target",  rng = 4, minMobs = 1, pwr = 76 },
      { w = "exori seraph",      mp = 25,  cd = 2000,  gcd = 2000, lvl = 23,  shape = "target",  rng = 7, minMobs = 1, pwr = 65 }
    }
  },

  iron_rp = {
    mp = 15,
    buffs = {
      { w = "utamo sentinel",    mp = 350, cd = 40000, dur = 9000,  lvl = 510, soul = 4, hpMax = 90, mobs = 1, rng = 4 },
      { w = "utito bastion san", mp = 420, cd = 2000,  dur = 10000, lvl = 60,  hpMin = 65, mobs = 1, rng = 4 },
      { w = "utamo bastion hur", mp = 220, cd = 2000,  dur = 14000, lvl = 55,  mobs = 1, rng = 5 }
    },
    attacks = {
      { w = "exevo ultimas warden", mp = 650, cd = 30000, gcd = 2000, lvl = 605, soul = 7, shape = "self_c3", rng = 3, minMobs = 3, pwr = 210, isUE = true },
      { w = "exori bastion con",    mp = 390, cd = 14000, gcd = 2000, lvl = 555, soul = 4, shape = "beam5",   rng = 4, minMobs = 2, pwr = 182 },
      { w = "exeta sentinel res",   mp = 220, cd = 11000, gcd = 2000, lvl = 470, shape = "self_c2", rng = 2, minMobs = 2, pwr = 158 },
      { w = "exevo mas san",        mp = 160, cd = 4000,  gcd = 2000, lvl = 50,  shape = "self_c3", rng = 3, minMobs = 2, pwr = 115 },
      { w = "exori max con",        mp = 195, cd = 5000,  gcd = 2000, lvl = 435, shape = "target",  rng = 5, minMobs = 1, pwr = 145 },
      { w = "exori bastion con",    mp = 390, cd = 14000, gcd = 2000, lvl = 555, soul = 4, shape = "beam5",   rng = 4, minMobs = 1, pwr = 132, minTgHp = 28 },
      { w = "exori gran con",       mp = 55,  cd = 8000,  gcd = 2000, lvl = 90,  shape = "target",  rng = 7, minMobs = 1, pwr = 98 },
      { w = "exori san",            mp = 20,  cd = 2000,  gcd = 2000, lvl = 40,  shape = "target",  rng = 4, minMobs = 1, pwr = 76 },
      { w = "exori con",            mp = 25,  cd = 2000,  gcd = 2000, lvl = 23,  shape = "target",  rng = 7, minMobs = 1, pwr = 65 }
    }
  },

  sorcerer = {
    mp = 20,
    buffs = {},
    attacks = {
      { w = "exevo gran mas flam", mp = 1100, cd = 40000, gcd = 4000, lvl = 60,  shape = "self_x5",     rng = 5, minMobs = 4, pwr = 175, isUE = true },
      { w = "exevo gran mas vis",  mp = 700,  cd = 40000, gcd = 4000, lvl = 55,  shape = "self_x6",     rng = 6, minMobs = 4, pwr = 165, isUE = true },
      { w = "exevo vis hur",       mp = 170,  cd = 8000,  gcd = 2000, lvl = 38,  shape = "squarewave5", rng = 4, minMobs = 2, pwr = 128 },
      { w = "exevo gran flam hur", mp = 120,  cd = 4000,  gcd = 2000, lvl = 38,  shape = "wave4",       rng = 3, minMobs = 2, pwr = 120 },
      { w = "exevo gran vis lux",  mp = 110,  cd = 6000,  gcd = 2000, lvl = 29,  shape = "beam7",       rng = 6, minMobs = 2, pwr = 112 },
      { w = "exori moe",           mp = 400,  cd = 12000, gcd = 2000, lvl = 275, shape = "self_c3",     rng = 3, minMobs = 3, pwr = 102, minTgHp = 45 },
      { w = "exevo flam hur",      mp = 25,   cd = 4000,  gcd = 2000, lvl = 18,  shape = "wave4",       rng = 3, minMobs = 2, pwr = 88 },
      { w = "exevo vis lux",       mp = 40,   cd = 4000,  gcd = 2000, lvl = 23,  shape = "beam5",       rng = 4, minMobs = 2, pwr = 84 },
      { w = "exevo infir flam hur",mp = 8,    cd = 4000,  gcd = 2000, lvl = 1,   shape = "wave4",       rng = 3, minMobs = 1, pwr = 28 },
      { w = "exori max vis",       mp = 100,  cd = 30000, gcd = 2000, lvl = 100, shape = "target",      rng = 3, minMobs = 1, pwr = 108, minTgHp = 35 },
      { w = "exori max flam",      mp = 100,  cd = 30000, gcd = 2000, lvl = 90,  shape = "target",      rng = 3, minMobs = 1, pwr = 105, minTgHp = 35 },
      { w = "exori gran vis",      mp = 60,   cd = 8000,  gcd = 2000, lvl = 80,  shape = "target",      rng = 3, minMobs = 1, pwr = 92 },
      { w = "exori gran flam",     mp = 60,   cd = 8000,  gcd = 2000, lvl = 70,  shape = "target",      rng = 3, minMobs = 1, pwr = 88 },
      { w = "exori amp vis",       mp = 60,   cd = 8000,  gcd = 2000, lvl = 55,  shape = "target",      rng = 4, minMobs = 1, pwr = 84 },
      { w = "exori mort",          mp = 20,   cd = 2000,  gcd = 2000, lvl = 16,  shape = "target",      rng = 3, minMobs = 1, pwr = 66 },
      { w = "exori flam",          mp = 20,   cd = 2000,  gcd = 2000, lvl = 14,  shape = "target",      rng = 3, minMobs = 1, pwr = 64 },
      { w = "exori vis",           mp = 20,   cd = 2000,  gcd = 2000, lvl = 12,  shape = "target",      rng = 3, minMobs = 1, pwr = 62 },
      { w = "exori min flam",      mp = 6,    cd = 2000,  gcd = 2000, lvl = 8,   shape = "target",      rng = 3, minMobs = 1, pwr = 35 },
      { w = "exori infir vis",     mp = 6,    cd = 2000,  gcd = 2000, lvl = 1,   shape = "target",      rng = 3, minMobs = 1, pwr = 30 }
    }
  },

  inferno_ms = {
    mp = 20,
    buffs = {
      { w = "utamo gran flam", mp = 400, cd = 40000, dur = 12000, lvl = 470, hpMin = 70, mobs = 1, rng = 6 }
    },
    attacks = {
      { w = "exevo ultimas flam", mp = 1260, cd = 32000, gcd = 2000, lvl = 610, soul = 8, shape = "self_x5",     rng = 5, minMobs = 4, pwr = 240, isUE = true },
      { w = "exori detonate flam",mp = 500,  cd = 12000, gcd = 2000, lvl = 560, soul = 3, shape = "self_c3",     rng = 3, minMobs = 2, pwr = 205 },
      { w = "exevo meteor flam",  mp = 680,  cd = 14000, gcd = 2000, lvl = 515, soul = 3, shape = "target_c2",   rng = 6, minMobs = 2, pwr = 195 },
      { w = "exevo max flam",     mp = 720,  cd = 12000, gcd = 2000, lvl = 440, shape = "self_c3",     rng = 3, minMobs = 2, pwr = 180 },
      { w = "exevo gran mas sol", mp = 720,  cd = 40000, gcd = 4000, lvl = 55,  shape = "self_x6",     rng = 6, minMobs = 4, pwr = 165, isUE = true },
      { w = "exevo gran mas flam",mp = 1100, cd = 40000, gcd = 4000, lvl = 60,  shape = "self_x5",     rng = 5, minMobs = 4, pwr = 160, isUE = true },
      { w = "exevo pyro hur",     mp = 170,  cd = 4000,  gcd = 2000, lvl = 38,  shape = "squarewave5", rng = 4, minMobs = 2, pwr = 140 },
      { w = "exevo gran flam hur",mp = 120,  cd = 4000,  gcd = 2000, lvl = 38,  shape = "wave4",       rng = 3, minMobs = 2, pwr = 130 },
      { w = "exevo gran sol lux", mp = 110,  cd = 6000,  gcd = 2000, lvl = 29,  shape = "beam7",       rng = 6, minMobs = 2, pwr = 120 },
      { w = "exori moe",          mp = 400,  cd = 12000, gcd = 2000, lvl = 275, shape = "self_c3",     rng = 3, minMobs = 3, pwr = 104, minTgHp = 45 },
      { w = "exevo sol lux",      mp = 40,   cd = 4000,  gcd = 2000, lvl = 23,  shape = "beam5",       rng = 4, minMobs = 2, pwr = 100 },
      { w = "exevo flam hur",     mp = 25,   cd = 4000,  gcd = 2000, lvl = 18,  shape = "wave4",       rng = 3, minMobs = 2, pwr = 88 },
      { w = "exevo infir flam hur",mp = 8,   cd = 4000,  gcd = 2000, lvl = 1,   shape = "wave4",       rng = 3, minMobs = 1, pwr = 28 },
      { w = "exori gran ignis",   mp = 280,  cd = 6000,  gcd = 2000, lvl = 420, shape = "target",      rng = 6, minMobs = 1, pwr = 158 },
      { w = "exevo ignis",        mp = 210,  cd = 4000,  gcd = 2000, lvl = 400, shape = "beam3",       rng = 3, minMobs = 1, pwr = 148 },
      { w = "exori max flam",     mp = 100,  cd = 30000, gcd = 2000, lvl = 90,  shape = "target",      rng = 3, minMobs = 1, pwr = 108, minTgHp = 35 },
      { w = "exori mas sol",      mp = 100,  cd = 30000, gcd = 2000, lvl = 85,  shape = "target",      rng = 3, minMobs = 1, pwr = 104, minTgHp = 35 },
      { w = "exori gran flam",    mp = 60,   cd = 8000,  gcd = 2000, lvl = 70,  shape = "target",      rng = 3, minMobs = 1, pwr = 92 },
      { w = "exori amp sol",      mp = 60,   cd = 8000,  gcd = 2000, lvl = 55,  shape = "target",      rng = 4, minMobs = 1, pwr = 86 },
      { w = "exori sol",          mp = 20,   cd = 2000,  gcd = 2000, lvl = 16,  shape = "target",      rng = 3, minMobs = 1, pwr = 70 },
      { w = "exori flam",         mp = 20,   cd = 2000,  gcd = 2000, lvl = 14,  shape = "target",      rng = 3, minMobs = 1, pwr = 64 },
      { w = "exori infir sol",    mp = 6,    cd = 2000,  gcd = 2000, lvl = 8,   shape = "target",      rng = 3, minMobs = 1, pwr = 35 },
      { w = "exori min flam",     mp = 6,    cd = 2000,  gcd = 2000, lvl = 8,   shape = "target",      rng = 3, minMobs = 1, pwr = 32 }
    }
  },

  void_ms = {
    mp = 20,
    buffs = {
      { w = "utamo gran vita", mp = 420, cd = 40000, dur = 12000, lvl = 475, hpMax = 90, mobs = 1, rng = 6 }
    },
    attacks = {
      { w = "exevo ultimas mort",  mp = 1260, cd = 34000, gcd = 2000, lvl = 610, soul = 8, shape = "self_x5",     rng = 5, minMobs = 4, pwr = 240, isUE = true },
      { w = "exevo drain mort",    mp = 740,  cd = 16000, gcd = 2000, lvl = 560, soul = 4, shape = "target_c2",   rng = 6, minMobs = 2, pwr = 205 },
      { w = "exevo umbra lux",     mp = 440,  cd = 10000, gcd = 2000, lvl = 515, soul = 3, shape = "beam7",       rng = 6, minMobs = 2, pwr = 192 },
      { w = "exevo max mort",      mp = 700,  cd = 12000, gcd = 2000, lvl = 445, shape = "target_c3",   rng = 6, minMobs = 2, pwr = 180 },
      { w = "exevo gran mas umbra",mp = 1050, cd = 40000, gcd = 4000, lvl = 60,  shape = "self_x6",     rng = 6, minMobs = 4, pwr = 165, isUE = true },
      { w = "exevo gran mort hur", mp = 150,  cd = 4000,  gcd = 2000, lvl = 38,  shape = "squarewave5", rng = 4, minMobs = 2, pwr = 138 },
      { w = "exori umbra mas",     mp = 180,  cd = 8000,  gcd = 2000, lvl = 45,  shape = "target_c2",   rng = 4, minMobs = 2, pwr = 128 },
      { w = "exevo gran mort lux", mp = 110,  cd = 6000,  gcd = 2000, lvl = 29,  shape = "beam7",       rng = 6, minMobs = 2, pwr = 116 },
      { w = "exori moe",           mp = 400,  cd = 12000, gcd = 2000, lvl = 275, shape = "self_c3",     rng = 3, minMobs = 3, pwr = 104, minTgHp = 45 },
      { w = "exevo mort lux",      mp = 40,   cd = 4000,  gcd = 2000, lvl = 23,  shape = "beam5",       rng = 4, minMobs = 2, pwr = 98 },
      { w = "exevo mort hur",      mp = 25,   cd = 4000,  gcd = 2000, lvl = 18,  shape = "wave4",       rng = 3, minMobs = 2, pwr = 88 },
      { w = "exori umbra",         mp = 195,  cd = 4000,  gcd = 2000, lvl = 400, shape = "target",      rng = 6, minMobs = 1, pwr = 152 },
      { w = "exori max mort",      mp = 100,  cd = 30000, gcd = 2000, lvl = 90,  shape = "target",      rng = 3, minMobs = 1, pwr = 108, minTgHp = 35 },
      { w = "exori gran mort",     mp = 60,   cd = 8000,  gcd = 2000, lvl = 70,  shape = "target",      rng = 3, minMobs = 1, pwr = 92 },
      { w = "exori amp mort",      mp = 60,   cd = 8000,  gcd = 2000, lvl = 55,  shape = "target",      rng = 4, minMobs = 1, pwr = 86 },
      { w = "exori mort",          mp = 20,   cd = 2000,  gcd = 2000, lvl = 16,  shape = "target",      rng = 3, minMobs = 1, pwr = 68 },
      { w = "exori infir umbra",   mp = 6,    cd = 2000,  gcd = 2000, lvl = 8,   shape = "target",      rng = 3, minMobs = 1, pwr = 35 }
    }
  },

  tempest_ms = {
    mp = 20,
    buffs = {
      { w = "utamo gran vis", mp = 410, cd = 40000, dur = 12000, lvl = 475, hpMax = 90, mobs = 1, rng = 6 }
    },
    attacks = {
      { w = "exevo ultimas vis",    mp = 1260, cd = 34000, gcd = 2000, lvl = 610, soul = 8, shape = "self_x5",     rng = 5, minMobs = 4, pwr = 240, isUE = true },
      { w = "exevo chain vis",      mp = 750,  cd = 16000, gcd = 2000, lvl = 560, soul = 4, shape = "target_c2",   rng = 6, minMobs = 2, pwr = 205 },
      { w = "exevo fulgur lux",     mp = 460,  cd = 10000, gcd = 2000, lvl = 515, shape = "beam7",       rng = 6, minMobs = 2, pwr = 192 },
      { w = "exevo max vis",        mp = 700,  cd = 12000, gcd = 2000, lvl = 445, shape = "target_c3",   rng = 6, minMobs = 2, pwr = 180 },
      { w = "exevo fulgur mas",     mp = 1050, cd = 40000, gcd = 4000, lvl = 60,  shape = "self_x5",     rng = 5, minMobs = 4, pwr = 168, isUE = true },
      { w = "exevo gran mas vis",   mp = 700,  cd = 40000, gcd = 4000, lvl = 55,  shape = "self_x6",     rng = 6, minMobs = 4, pwr = 160, isUE = true },
      { w = "exevo gran storm hur", mp = 120,  cd = 4000,  gcd = 2000, lvl = 38,  shape = "wave4",       rng = 3, minMobs = 2, pwr = 136 },
      { w = "exevo vis hur",        mp = 170,  cd = 8000,  gcd = 2000, lvl = 38,  shape = "squarewave5", rng = 4, minMobs = 2, pwr = 128 },
      { w = "exevo gran vis lux",   mp = 110,  cd = 6000,  gcd = 2000, lvl = 29,  shape = "beam7",       rng = 6, minMobs = 2, pwr = 116 },
      { w = "exori moe",            mp = 400,  cd = 12000, gcd = 2000, lvl = 275, shape = "self_c3",     rng = 3, minMobs = 3, pwr = 104, minTgHp = 45 },
      { w = "exevo vis lux",        mp = 40,   cd = 4000,  gcd = 2000, lvl = 23,  shape = "beam5",       rng = 4, minMobs = 2, pwr = 98 },
      { w = "exori fulgur",         mp = 190,  cd = 4000,  gcd = 2000, lvl = 400, shape = "target",      rng = 6, minMobs = 1, pwr = 152 },
      { w = "exori max vis",        mp = 100,  cd = 30000, gcd = 2000, lvl = 100, shape = "target",      rng = 3, minMobs = 1, pwr = 108, minTgHp = 35 },
      { w = "exori tempest",        mp = 95,   cd = 8000,  gcd = 2000, lvl = 80,  shape = "target",      rng = 4, minMobs = 1, pwr = 98 },
      { w = "exori gran vis",       mp = 60,   cd = 8000,  gcd = 2000, lvl = 80,  shape = "target",      rng = 3, minMobs = 1, pwr = 90 },
      { w = "exori amp vis",        mp = 60,   cd = 8000,  gcd = 2000, lvl = 55,  shape = "target",      rng = 4, minMobs = 1, pwr = 84 },
      { w = "exori fulgur vis",     mp = 20,   cd = 2000,  gcd = 2000, lvl = 16,  shape = "target",      rng = 3, minMobs = 1, pwr = 70 },
      { w = "exori vis",            mp = 20,   cd = 2000,  gcd = 2000, lvl = 12,  shape = "target",      rng = 3, minMobs = 1, pwr = 64 },
      { w = "exori infir vis",      mp = 6,    cd = 2000,  gcd = 2000, lvl = 1,   shape = "target",      rng = 3, minMobs = 1, pwr = 32 }
    }
  },

  druid = {
    mp = 20,
    buffs = {},
    attacks = {
      { w = "exevo gran mas frigo", mp = 1050, cd = 40000, gcd = 4000, lvl = 60,  shape = "self_x5",     rng = 5, minMobs = 4, pwr = 175, isUE = true },
      { w = "exevo gran mas tera",  mp = 700,  cd = 40000, gcd = 4000, lvl = 55,  shape = "self_x6",     rng = 6, minMobs = 4, pwr = 165, isUE = true },
      { w = "exevo tera hur",       mp = 170,  cd = 4000,  gcd = 2000, lvl = 38,  shape = "squarewave5", rng = 4, minMobs = 2, pwr = 128 },
      { w = "exevo gran frigo hur", mp = 170,  cd = 8000,  gcd = 2000, lvl = 40,  shape = "shortwave3",  rng = 2, minMobs = 2, pwr = 122 },
      { w = "exevo frigo hur",      mp = 25,   cd = 4000,  gcd = 2000, lvl = 18,  shape = "wave4",       rng = 3, minMobs = 2, pwr = 88 },
      { w = "exevo infir frigo hur",mp = 8,    cd = 4000,  gcd = 2000, lvl = 1,   shape = "wave4",       rng = 3, minMobs = 1, pwr = 28 },
      { w = "exori max frigo",      mp = 100,  cd = 30000, gcd = 2000, lvl = 100, shape = "target",      rng = 3, minMobs = 1, pwr = 108, minTgHp = 35 },
      { w = "exori max tera",       mp = 100,  cd = 30000, gcd = 2000, lvl = 90,  shape = "target",      rng = 3, minMobs = 1, pwr = 105, minTgHp = 35 },
      { w = "exori gran frigo",     mp = 60,   cd = 8000,  gcd = 2000, lvl = 80,  shape = "target",      rng = 3, minMobs = 1, pwr = 92 },
      { w = "exori gran tera",      mp = 60,   cd = 8000,  gcd = 2000, lvl = 70,  shape = "target",      rng = 3, minMobs = 1, pwr = 88 },
      { w = "exori moe ico",        mp = 20,   cd = 2000,  gcd = 2000, lvl = 16,  shape = "target",      rng = 3, minMobs = 1, pwr = 68 },
      { w = "exori frigo",          mp = 20,   cd = 2000,  gcd = 2000, lvl = 15,  shape = "target",      rng = 3, minMobs = 1, pwr = 64 },
      { w = "exori tera",           mp = 20,   cd = 2000,  gcd = 2000, lvl = 13,  shape = "target",      rng = 3, minMobs = 1, pwr = 62 },
      { w = "exori infir tera",     mp = 6,    cd = 2000,  gcd = 2000, lvl = 1,   shape = "target",      rng = 3, minMobs = 1, pwr = 30 }
    }
  },

  terra_ed = {
    mp = 20,
    buffs = {
      { w = "utamo silva", mp = 460, cd = 40000, dur = 12000, lvl = 530, soul = 4, hpMax = 88, mobs = 1, rng = 5 },
      { w = "utevo silva", mp = 520, cd = 22000, dur = 10000, lvl = 495, soul = 4, hpMax = 92, mobs = 1, rng = 5 }
    },
    attacks = {
      { w = "exevo ultimas tera",  mp = 1250, cd = 34000, gcd = 2000, lvl = 610, soul = 8, shape = "self_x5",     rng = 5, minMobs = 4, pwr = 235, isUE = true },
      { w = "exevo gran silva",    mp = 780,  cd = 16000, gcd = 2000, lvl = 570, soul = 5, shape = "self_c3",     rng = 3, minMobs = 2, pwr = 200 },
      { w = "exevo gran mas silva",mp = 1050, cd = 40000, gcd = 4000, lvl = 60,  shape = "self_x5",     rng = 5, minMobs = 4, pwr = 172, isUE = true },
      { w = "exevo gran mas tera", mp = 700,  cd = 40000, gcd = 4000, lvl = 55,  shape = "self_x6",     rng = 6, minMobs = 4, pwr = 164, isUE = true },
      { w = "exevo silva hur",     mp = 370,  cd = 9000,  gcd = 2000, lvl = 460, shape = "squarewave5", rng = 4, minMobs = 2, pwr = 176 },
      { w = "exevo tera hur",      mp = 170,  cd = 4000,  gcd = 2000, lvl = 38,  shape = "squarewave5", rng = 4, minMobs = 2, pwr = 128 },
      { w = "exevo gran silva hur",mp = 170,  cd = 8000,  gcd = 2000, lvl = 40,  shape = "shortwave3",  rng = 2, minMobs = 2, pwr = 122 },
      { w = "exevo silva lux",     mp = 25,   cd = 4000,  gcd = 2000, lvl = 18,  shape = "wave4",       rng = 3, minMobs = 2, pwr = 88 },
      { w = "exori infir silva",   mp = 8,    cd = 2000,  gcd = 2000, lvl = 8,   shape = "wave4",       rng = 3, minMobs = 1, pwr = 32 },
      { w = "exori silva",         mp = 190,  cd = 4000,  gcd = 2000, lvl = 400, shape = "target",      rng = 6, minMobs = 1, pwr = 150 },
      { w = "exori max tera",      mp = 100,  cd = 30000, gcd = 2000, lvl = 90,  shape = "target",      rng = 3, minMobs = 1, pwr = 108, minTgHp = 35 },
      { w = "exori gran tera",     mp = 60,   cd = 8000,  gcd = 2000, lvl = 70,  shape = "target",      rng = 3, minMobs = 1, pwr = 92 },
      { w = "exori silva con",     mp = 60,   cd = 8000,  gcd = 2000, lvl = 70,  shape = "target",      rng = 3, minMobs = 1, pwr = 90 },
      { w = "exori moe ico",       mp = 20,   cd = 2000,  gcd = 2000, lvl = 16,  shape = "target",      rng = 3, minMobs = 1, pwr = 68 },
      { w = "exori tera",          mp = 20,   cd = 2000,  gcd = 2000, lvl = 13,  shape = "target",      rng = 3, minMobs = 1, pwr = 64 },
      { w = "exori infir tera",    mp = 6,    cd = 2000,  gcd = 2000, lvl = 1,   shape = "target",      rng = 3, minMobs = 1, pwr = 30 }
    }
  },

  frost_ed = {
    mp = 20,
    buffs = {
      { w = "utamo glacies",    mp = 340, cd = 18000, dur = 7000,  lvl = 425, hpMax = 90, mobs = 1, rng = 6 },
      { w = "utani gran frigo", mp = 390, cd = 38000, dur = 12000, lvl = 480, hpMin = 68, mobs = 1, rng = 6 }
    },
    attacks = {
      { w = "exevo ultimas frigo",  mp = 1280, cd = 34000, gcd = 2000, lvl = 610, soul = 8, shape = "self_x5",     rng = 5, minMobs = 4, pwr = 240, isUE = true },
      { w = "exevo gran glacies",   mp = 790,  cd = 15000, gcd = 2000, lvl = 565, soul = 5, shape = "beam7",       rng = 6, minMobs = 2, pwr = 205 },
      { w = "exevo max frigo",      mp = 740,  cd = 13000, gcd = 2000, lvl = 520, soul = 4, shape = "self_c3",     rng = 3, minMobs = 2, pwr = 192 },
      { w = "exevo glacies hur",    mp = 380,  cd = 9000,  gcd = 2000, lvl = 450, shape = "wave4",       rng = 3, minMobs = 2, pwr = 175 },
      { w = "exevo gran mas frost", mp = 700,  cd = 40000, gcd = 4000, lvl = 55,  shape = "self_x6",     rng = 6, minMobs = 4, pwr = 166, isUE = true },
      { w = "exevo gran mas frigo", mp = 1050, cd = 40000, gcd = 4000, lvl = 60,  shape = "self_x5",     rng = 5, minMobs = 4, pwr = 162, isUE = true },
      { w = "exevo frost hur",      mp = 170,  cd = 4000,  gcd = 2000, lvl = 38,  shape = "squarewave5", rng = 4, minMobs = 2, pwr = 136 },
      { w = "exevo gran frigo hur", mp = 170,  cd = 8000,  gcd = 2000, lvl = 40,  shape = "shortwave3",  rng = 2, minMobs = 2, pwr = 122 },
      { w = "exevo frigo hur",      mp = 25,   cd = 4000,  gcd = 2000, lvl = 18,  shape = "wave4",       rng = 3, minMobs = 2, pwr = 88 },
      { w = "exevo infir frigo hur",mp = 8,    cd = 4000,  gcd = 2000, lvl = 1,   shape = "wave4",       rng = 3, minMobs = 1, pwr = 28 },
      { w = "exori glacies",        mp = 185,  cd = 4000,  gcd = 2000, lvl = 400, shape = "target",      rng = 6, minMobs = 1, pwr = 150 },
      { w = "exori max frost",      mp = 100,  cd = 30000, gcd = 2000, lvl = 90,  shape = "target",      rng = 3, minMobs = 1, pwr = 108, minTgHp = 35 },
      { w = "exori max frigo",      mp = 100,  cd = 30000, gcd = 2000, lvl = 100, shape = "target",      rng = 3, minMobs = 1, pwr = 105, minTgHp = 35 },
      { w = "exori gran frost",     mp = 60,   cd = 8000,  gcd = 2000, lvl = 70,  shape = "target",      rng = 3, minMobs = 1, pwr = 92 },
      { w = "exori gran frigo",     mp = 60,   cd = 8000,  gcd = 2000, lvl = 80,  shape = "target",      rng = 3, minMobs = 1, pwr = 90 },
      { w = "exori moe ico",        mp = 20,   cd = 2000,  gcd = 2000, lvl = 16,  shape = "target",      rng = 3, minMobs = 1, pwr = 68 },
      { w = "exori frigo",          mp = 20,   cd = 2000,  gcd = 2000, lvl = 15,  shape = "target",      rng = 3, minMobs = 1, pwr = 64 },
      { w = "exori frost",          mp = 20,   cd = 2000,  gcd = 2000, lvl = 13,  shape = "target",      rng = 3, minMobs = 1, pwr = 62 },
      { w = "exori infir glacies",  mp = 6,    cd = 2000,  gcd = 2000, lvl = 8,   shape = "target",      rng = 3, minMobs = 1, pwr = 35 }
    }
  }
}

-- Spells de Monk / Exalted / Storm / Jade com calculo real de Harmonia + Fist
local MONK_SPELLS = {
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

  { id = 288, w = "exevo ultimas storm", grp = 1, lvl = 610, mp = 980, cd = 36000, gcd = 4000, voc = 22, isUE = true,
    shape = "self_x5", rng = 5, blockWalls = false, coeff = 0.2085, base = 107.5, lvlDiv = 3.5, mlCoeff = 3.4, secBase = 82.5, secFist = 1.705, secMl = 0, spend = true },
  { id = 296, w = "exevo ultimas jade",  grp = 1, lvl = 610, mp = 960, cd = 36000, gcd = 4000, voc = 23, isUE = true,
    shape = "self_x5", rng = 5, blockWalls = false, coeff = 0.1900, base = 99.0,  lvlDiv = 3.6, mlCoeff = 3.2, secBase = 77.0, secFist = 1.595, secMl = 0, spend = true },
  { id = 286, w = "exori gran storm",    grp = 1, lvl = 550, mp = 540, cd = 6000,  gcd = 2000, voc = 22,
    shape = "target",  rng = 1, blockWalls = true,  coeff = 0.1935, base = 81.5,  lvlDiv = 3.6, mlCoeff = 2.8, secBase = 66.0, secFist = 1.595, secMl = 1.32, addH = 2 },
  { id = 285, w = "exevo storm lux",     grp = 1, lvl = 515, mp = 480, cd = 6000,  gcd = 2000, voc = 22,
    shape = "beam7",   rng = 6, blockWalls = true,  coeff = 0.1765, base = 73.0,  lvlDiv = 3.7, mlCoeff = 2.8, secBase = 0, secFist = 0, secMl = 0, spend = true, maxChiBonus = true },
  { id = 283, w = "exevo max storm",     grp = 1, lvl = 445, mp = 390, cd = 5000,  gcd = 2000, voc = 22,
    shape = "self_c2", rng = 2, blockWalls = false, coeff = 0.1680, base = 67.0,  lvlDiv = 3.8, mlCoeff = 2.6, secBase = 0, secFist = 0, secMl = 0, spend = true },
  { id = 281, w = "exori storm",         grp = 1, lvl = 400, mp = 220, cd = 2000,  gcd = 2000, voc = 22,
    shape = "target",  rng = 3, blockWalls = true,  coeff = 0.1650, base = 55.0,  lvlDiv = 3.8, mlCoeff = 2.4, secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 290, w = "exori gran jade",     grp = 1, lvl = 425, mp = 280, cd = 4000,  gcd = 2000, voc = 23,
    shape = "target",  rng = 1, blockWalls = true,  coeff = 0.1635, base = 59.0,  lvlDiv = 3.9, mlCoeff = 2.2, secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 291, w = "exevo jade hur",      grp = 1, lvl = 455, mp = 380, cd = 5000,  gcd = 2000, voc = 23,
    shape = "wave4",   rng = 3, blockWalls = true,  coeff = 0.1540, base = 62.0,  lvlDiv = 3.9, mlCoeff = 2.6, secBase = 0, secFist = 0, secMl = 0, spend = true },
  { id = 289, w = "exori jade",          grp = 1, lvl = 400, mp = 210, cd = 2000,  gcd = 2000, voc = 23,
    shape = "target",  rng = 3, blockWalls = true,  coeff = 0.1500, base = 49.0,  lvlDiv = 4.0, mlCoeff = 2.3, secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 275, w = "exori ultimas monk",  grp = 1, lvl = 140, mp = 240, cd = 8000,  gcd = 2000, minVoc = 21,
    shape = "target",  rng = 1, blockWalls = true,  coeff = 0.1415, base = 49.0,  lvlDiv = 4.2, mlCoeff = 1.8, secBase = 0, secFist = 0, secMl = 0, spend = true },
  { id = 279, w = "exevo gran mas monk", grp = 1, lvl = 220, mp = 550, cd = 16000, gcd = 4000, minVoc = 21, isUE = true,
    shape = "self_x5", rng = 5, blockWalls = false, coeff = 0.1340, base = 62.0,  lvlDiv = 4.2, mlCoeff = 2.4, secBase = 0, secFist = 0, secMl = 0, spend = true },
  { id = 264, w = "exori ico monk",      grp = 1, lvl = 80,  mp = 120, cd = 6000,  gcd = 2000, minVoc = 20,
    shape = "target",  rng = 1, blockWalls = true,  coeff = 0.1270, base = 36.0,  lvlDiv = 4.5, mlCoeff = 1.6, secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 276, w = "exori gran tiger",    grp = 1, lvl = 150, mp = 230, cd = 6000,  gcd = 2000, minVoc = 21,
    shape = "target_c2", rng = 3, blockWalls = true, coeff = 0.1205, base = 40.0, lvlDiv = 4.4, mlCoeff = 1.7, secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 272, w = "exevo gran monk hur", grp = 1, lvl = 110, mp = 170, cd = 6000,  gcd = 2000, minVoc = 21,
    shape = "wave4",   rng = 3, blockWalls = true,  coeff = 0.1090, base = 33.0,  lvlDiv = 4.5, mlCoeff = 1.5, secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 258, w = "exori tiger",         grp = 1, lvl = 30,  mp = 55,  cd = 4000,  gcd = 2000, minVoc = 20,
    shape = "target",  rng = 3, blockWalls = true,  coeff = 0.1075, base = 28.0,  lvlDiv = 4.8, mlCoeff = 1.4, secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 266, w = "exevo mas monk",      grp = 1, lvl = 90,  mp = 160, cd = 6000,  gcd = 2000, minVoc = 21,
    shape = "self_c3", rng = 3, blockWalls = false, coeff = 0.1050, base = 36.0,  lvlDiv = 4.5, mlCoeff = 1.6, secBase = 0, secFist = 0, secMl = 0, spend = true },
  { id = 257, w = "exori gran monk",     grp = 1, lvl = 20,  mp = 45,  cd = 4000,  gcd = 2000, minVoc = 20,
    shape = "target",  rng = 1, blockWalls = true,  coeff = 0.1000, base = 23.0,  lvlDiv = 5.0, mlCoeff = 1.3, secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 262, w = "exori mas monk",      grp = 1, lvl = 65,  mp = 110, cd = 6000,  gcd = 2000, minVoc = 20,
    shape = "target_c2", rng = 3, blockWalls = true, coeff = 0.0960, base = 29.0, lvlDiv = 4.8, mlCoeff = 1.8, secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 261, w = "exevo monk hur",      grp = 1, lvl = 45,  mp = 75,  cd = 4000,  gcd = 2000, minVoc = 20,
    shape = "shortwave3", rng = 2, blockWalls = true, coeff = 0.0900, base = 21.0, lvlDiv = 5.0, mlCoeff = 1.2, secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 260, w = "exori zen",           grp = 1, lvl = 55,  mp = 95,  cd = 6000,  gcd = 2000, minVoc = 20,
    shape = "self_c2", rng = 2, blockWalls = false, coeff = 0.0870, base = 26.0,  lvlDiv = 5.0, mlCoeff = 1.8, secBase = 0, secFist = 0, secMl = 0, addH = 1 },
  { id = 256, w = "exori monk",          grp = 1, lvl = 8,   mp = 25,  cd = 2000,  gcd = 2000, minVoc = 20,
    shape = "target",  rng = 1, blockWalls = true,  coeff = 0.0790, base = 16.0,  lvlDiv = 5.0, mlCoeff = 1.1, secBase = 0, secFist = 0, secMl = 0, addH = 1 }
}

local SPELL_BY_WORDS = {}
local SPELL_BY_ID = {}
local MONK_ATTACK_SPELLS = {}
for _, sp in ipairs(MONK_SPELLS) do
  SPELL_BY_ID[sp.id] = sp
  SPELL_BY_WORDS[sp.w] = sp
  if sp.grp == 1 then
    table.insert(MONK_ATTACK_SPELLS, sp)
  end
end

local KNOWN_CLASS_WORDS = {}
for _, cfg in pairs(CLASS_SPELLS) do
  for _, b in ipairs(cfg.buffs or {}) do
    KNOWN_CLASS_WORDS[b.w] = { cd = b.cd, gcd = 2000, grp = 3, dur = b.dur }
  end
  for _, a in ipairs(cfg.attacks or {}) do
    KNOWN_CLASS_WORDS[a.w] = { cd = a.cd, gcd = a.gcd or 2000, grp = 1 }
  end
end

if onGroupSpellCooldown then
  onGroupSpellCooldown(function(groupId, duration)
    if (groupId == 1 or groupId == 2 or groupId == 3) and duration and duration > 0 then
      groupCdUntil[groupId] = now + math.max(0, duration - 12)
      groupPendingUntil[groupId] = 0
    end
  end)
end

if onSpellCooldown then
  onSpellCooldown(function(iconId, duration)
    local msp = SPELL_BY_ID[iconId]
    if msp and duration and duration > 0 then
      spellCdUntil[msp.w] = now + math.max(0, duration - 12)
      spellPendingUntil[msp.w] = 0
      lastSentAt[msp.w] = nil
      return
    end
    local spLib = getSpellsLib()
    if spLib and spLib.getSpellByIcon then
      local spInfo = spLib.getSpellByIcon(iconId)
      if spInfo and spInfo.words and duration and duration > 0 then
        local w = spInfo.words:lower()
        spellCdUntil[w] = now + math.max(0, duration - 12)
        spellPendingUntil[w] = 0
        lastSentAt[w] = nil
      end
    end
  end)
end

onTalk(function(name, level, mode, text)
  if not player or name ~= player:getName() then return end
  local w = tostring(text or ""):lower()
  local msp = SPELL_BY_WORDS[w]
  if msp then
    if (spellCdUntil[w] or 0) <= now then spellCdUntil[w] = now + msp.cd - 10 end
    if (groupCdUntil[msp.grp] or 0) <= now then groupCdUntil[msp.grp] = now + msp.gcd - 10 end
    sCd[w] = now
    if msp.grp == 1 then lGlob = now end
    spellPendingUntil[w] = 0
    groupPendingUntil[msp.grp] = 0
    lastSentAt[w] = nil
    if msp.voc then detectedSuperVoc = msp.voc end
    if msp.role == "dps_buff" and msp.dur then mantraUntil = math.max(mantraUntil, now + msp.dur)
    elseif msp.role == "def_buff" and msp.dur then bambooUntil = math.max(bambooUntil, now + msp.dur)
    elseif msp.role == "brawl" and msp.dur then brawlUntil = math.max(brawlUntil, now + msp.dur) end
    if not harmonyKnown then
      if msp.setMaxH then harmonyCount = 5
      elseif msp.spend then harmonyCount = 0
      elseif msp.addH then harmonyCount = math.min(5, harmonyCount + msp.addH) end
    end
    optimisticHarmonyUntil = 0
    if msp.setSerenity then serenityUntil = math.max(serenityUntil, now + msp.setSerenity) end
    if msp.setAvatar then avatarUntil = math.max(avatarUntil, now + msp.setAvatar) end
    return
  end

  local kw = KNOWN_CLASS_WORDS[w]
  if kw then
    if (spellCdUntil[w] or 0) <= now then spellCdUntil[w] = now + kw.cd - 10 end
    if (groupCdUntil[kw.grp] or 0) <= now then groupCdUntil[kw.grp] = now + kw.gcd - 10 end
    sCd[w] = now
    if kw.grp == 1 then lGlob = now end
    if kw.dur then buffActiveUntil[w] = now + kw.dur end
    spellPendingUntil[w] = 0
    groupPendingUntil[kw.grp] = 0
    lastSentAt[w] = nil
  end
end)

onTextMessage(function(mode, text)
  local tx = tostring(text or "")
  if tx:find("War Anti%-Entrosa") then
    warUeBlockedUntil = now + 30000
    groupPendingUntil[1] = 0
    lGlob = 0
  elseif tx:find("You are exhausted") then
    groupPendingUntil[1] = 0
    groupPendingUntil[2] = 0
    groupPendingUntil[3] = 0
    lGlob = 0
  elseif tx:find("cannot use this spell") or tx:find("must be promoted") or tx:find("need a promotion") or tx:find("higher magic level") or tx:find("need to equip a weapon") then
    for w, t in pairs(lastSentAt) do
      if t and (now - t) <= 600 then
        blockedVocSpells[w] = true
        spellPendingUntil[w] = 0
        groupPendingUntil[1] = 0
        groupPendingUntil[3] = 0
        lGlob = 0
      end
    end
  elseif tx:find("do not have enough soul") then
    for w, t in pairs(lastSentAt) do
      if t and (now - t) <= 600 then
        spellPendingUntil[w] = now + 3000
        groupPendingUntil[1] = 0
        lGlob = 0
      end
    end
  elseif tx:find("Sorry, not possible") or tx:find("There is no way") or tx:find("You cannot") then
    for w, t in pairs(lastSentAt) do
      if t and (now - t) <= 450 then
        spellPendingUntil[w] = now + 250
        groupPendingUntil[1] = 0
        lGlob = 0
      end
    end
  end
end)

-- GEOMETRIA DE AREAS E AUTO-AIM PARA WAVES / BEAMS
local function transformDir(dx, dy, dir)
  if dir == 0 then return -dy, dx
  elseif dir == 1 then return dx, dy
  elseif dir == 2 then return dy, -dx
  else return -dx, -dy end
end

local function inAreaSquare1x1(dx, dy)
  return math.abs(dx) <= 1 and math.abs(dy) <= 1 and (dx ~= 0 or dy ~= 0)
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
local function inAreaCross6x6(dx, dy)
  return (math.abs(dx) + math.abs(dy)) <= 6
end

local function inShapeDir(fwd, lat, shape)
  local absLat = math.abs(lat)
  if shape == "shortwave3" then
    return fwd >= 1 and fwd <= 2 and absLat <= 1
  elseif shape == "wave4" then
    return ((fwd == 1 or fwd == 2) and absLat <= 1) or (fwd == 3 and absLat <= 2)
  elseif shape == "wave6" then
    return fwd == 0 and absLat == 1
  elseif shape == "squarewave5" then
    return (fwd == 1 and lat == 0) or (fwd >= 2 and fwd <= 4 and absLat <= 1)
  elseif shape == "beam3" then
    return fwd >= 1 and fwd <= 3 and lat == 0
  elseif shape == "beam5" then
    return fwd >= 1 and fwd <= 4 and lat == 0
  elseif shape == "beam7" then
    return fwd >= 1 and fwd <= 6 and lat == 0
  end
  return false
end

local DIR_SHAPES = { "shortwave3", "wave4", "wave6", "squarewave5", "beam3", "beam5", "beam7" }

local function collectNearbyMonsters(pPos)
  local monsters = {}
  local specs = (g_map and g_map.getSpectatorsInRange)
    and g_map.getSpectatorsInRange(pPos, false, 7, 7)
    or getSpectators(false)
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

local function computeSpatial(pPos, tPos, monsters)
  local clearTarget = hasSight(pPos, tPos)
  local curDir = player:getDirection()
  local s1, c2, c3, x5, x6 = 0, 0, 0, 0, 0
  local tc2, tc3 = 0, 0

  local tdx, tdy = tPos.x - pPos.x, tPos.y - pPos.y
  local s1HitsTg = inAreaSquare1x1(tdx, tdy)
  local c2HitsTg = inAreaCircle2x2(tdx, tdy) and clearTarget
  local c3HitsTg = inAreaCircle3x3(tdx, tdy) and clearTarget
  local x5HitsTg = inAreaCross5x5(tdx, tdy) and clearTarget
  local x6HitsTg = inAreaCross6x6(tdx, tdy) and clearTarget

  local shapes = {}
  for _, sn in ipairs(DIR_SHAPES) do
    shapes[sn] = { hits = { [0]=0, [1]=0, [2]=0, [3]=0 }, tgHit = { [0]=false, [1]=false, [2]=false, [3]=false } }
    for d = 0, 3 do
      local tfwd, tlat = transformDir(tdx, tdy, d)
      if clearTarget and inShapeDir(tfwd, tlat, sn) then
        shapes[sn].tgHit[d] = true
      end
    end
  end

  for _, m in ipairs(monsters) do
    local dx, dy = m.x - pPos.x, m.y - pPos.y
    local cb = math.max(math.abs(dx), math.abs(dy))
    if cb <= 6 then
      local inAny = (cb <= 1) or inAreaCross6x6(dx, dy) or (dx == 0 or dy == 0) or (math.abs(dx) <= 4 and math.abs(dy) <= 4)
      local sightOk = (cb <= 1) or (inAny and hasSight(pPos, m))
      if sightOk then
        if inAreaSquare1x1(dx, dy) then s1 = s1 + 1 end
        if inAreaCircle2x2(dx, dy) then c2 = c2 + 1 end
        if inAreaCircle3x3(dx, dy) then c3 = c3 + 1 end
        if inAreaCross5x5(dx, dy) then x5 = x5 + 1 end
        if inAreaCross6x6(dx, dy) then x6 = x6 + 1 end
        if clearTarget then
          local mdx, mdy = m.x - tPos.x, m.y - tPos.y
          if inAreaCircle2x2(mdx, mdy) then tc2 = tc2 + 1 end
          if inAreaCircle3x3(mdx, mdy) then tc3 = tc3 + 1 end
        end
        for _, sn in ipairs(DIR_SHAPES) do
          for d = 0, 3 do
            local fwd, lat = transformDir(dx, dy, d)
            if inShapeDir(fwd, lat, sn) then
              shapes[sn].hits[d] = shapes[sn].hits[d] + 1
            end
          end
        end
      end
    end
  end

  local bestShape = {}
  for sn, sd in pairs(shapes) do
    local bestD, bestH, bestScore = curDir, 0, -1
    for d = 0, 3 do
      local h = sd.hits[d]
      if h > 0 then
        local sc = h * 100 + (sd.tgHit[d] and 30 or 0) + (d == curDir and 5 or 0)
        if sc > bestScore then
          bestScore = sc
          bestD = d
          bestH = h
        end
      end
    end
    bestShape[sn] = { dir = bestD, hits = bestH, tgHit = sd.tgHit[bestD] }
  end

  return {
    clearTarget = clearTarget,
    s1 = s1,
    c2 = math.max(c2, c2HitsTg and 1 or 0),
    c3 = math.max(c3, c3HitsTg and 1 or 0),
    x5 = math.max(x5, x5HitsTg and 1 or 0),
    x6 = math.max(x6, x6HitsTg and 1 or 0),
    tc2 = math.max(tc2, clearTarget and 1 or 0),
    tc3 = math.max(tc3, clearTarget and 1 or 0),
    s1HitsTg = s1HitsTg,
    c2HitsTg = c2HitsTg,
    c3HitsTg = c3HitsTg,
    x5HitsTg = x5HitsTg,
    x6HitsTg = x6HitsTg,
    dirShapes = bestShape,
    totalNear = math.max(1, x6)
  }
end

-- POSICIONAMENTO INTELIGENTE DE LUTA POR CLASSE, SUPER CLASSE E LEVEL
local function getCombatPosture(prof, vocId, lvl, hpPct, td, sen)
  local k = prof.key
  local base = prof.base

  if k == "knight" or k == "blood_ek" or k == "templar_ek" or k == "the_others" or base == "rook" then
    return { mode = "melee", label = "Corpo-a-Corpo (Chase)" }
  end

  if base == "monk" then
    if lvl < 30 then
      return { mode = "melee", label = "Monge Inicial (Melee)" }
    end
    if k == "jade_monk" then
      if hpPct >= 70 and (sen and sen.s1 or 0) <= 2 then
        return { mode = "kite", min = 1, max = 2, avoid = (sen and sen.s1 or 0) >= 3, label = "Jade Bruiser (1-2 sqm)" }
      end
      return { mode = "kite", min = 2, max = 3, avoid = true, label = "Jade Kite (2-3 sqm)" }
    end
    return { mode = "kite", min = 2, max = 3, avoid = true, label = "Kite Medio (2-3 sqm)" }
  end

  if k == "iron_rp" then
    if hpPct < 55 then
      return { mode = "kite", min = 3, max = 4, avoid = true, label = "Iron Kite Def (3-4 sqm)" }
    end
    return { mode = "kite", min = 2, max = 3, avoid = true, label = "Bastion Mid (2-3 sqm)" }
  end

  if base == "paladin" then
    if lvl < 23 then
      return { mode = "kite", min = 2, max = 3, avoid = true, label = "Kite Inicial (2-3 sqm)" }
    elseif lvl >= 50 and sen and sen.c3 >= 2 then
      return { mode = "kite", min = 3, max = 3, avoid = true, label = "Kite AoE (3 sqm)" }
    end
    return { mode = "kite", min = 4, max = 5, avoid = true, label = "Kite Ranged (4-5 sqm)" }
  end

  -- Sorcerer / Druid (base e super classes)
  if k == "void_ms" or k == "tempest_ms" then
    if lvl >= 400 then
      return { mode = "kite", min = 3, max = 4, avoid = true, label = "Kite Arcano (3-4 sqm)" }
    end
    return { mode = "kite", min = 3, max = 3, avoid = true, label = "Kite Mage (3 sqm)" }
  elseif k == "inferno_ms" or k == "terra_ed" or k == "frost_ed" then
    if hpPct < 50 and lvl >= 400 then
      return { mode = "kite", min = 3, max = 4, avoid = true, label = "Kite Defensivo (3-4 sqm)" }
    end
    return { mode = "kite", min = 3, max = 3, avoid = true, label = "Kite Elemental (3 sqm)" }
  end

  return { mode = "kite", min = 3, max = 3, avoid = true, label = "Kite Mage (3 sqm)" }
end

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
    if pos then lastGotoPos = pos; return pos end
    if CaveBot.actionList.getChildren and focused then
      local foundFocused = false
      for _, child in ipairs(CaveBot.actionList:getChildren()) do
        if child == focused then
          foundFocused = true
        elseif foundFocused then
          local nxt = extractPos(child)
          if nxt then lastGotoPos = nxt; return nxt end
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

local function tileHasCreature(tile)
  if not tile then return true end
  if tile.hasCreatures then return tile:hasCreatures()
  elseif tile.hasCreature then return tile:hasCreature()
  elseif tile.getCreatures then
    local c = tile:getCreatures()
    return c and #c > 0 or false
  end
  return false
end

local function countWalkableExits(x, y, z)
  local ex = 0
  for _, s in ipairs(STEP_DIRS) do
    local t = g_map.getTile({ x = x + s.dx, y = y + s.dy, z = z })
    if t and t:isWalkable(false) and not tileHasCreature(t) then
      ex = ex + 1
    end
  end
  return ex
end

local function applyCombatPositioning(posture, pPos, tPos, td, tg, monsters)
  if not storage.acAutoPos then return end
  if isInPz and isInPz() then return end

  if TargetBot and TargetBot.isOn and TargetBot.isOn() then
    if TargetBot.isCaveBotActionAllowed and TargetBot.isCaveBotActionAllowed() then return end
    if TargetBot.Looting and TargetBot.Looting.getStatus then
      local lSt = tostring(TargetBot.Looting.getStatus() or "")
      if lSt:find("Looting") or lSt:find("Travelling") then return end
    end
  end

  local tgId = tg.getId and tg:getId() or 0
  local targetChanged = (tgId ~= 0 and tgId ~= lastTargetId)
  if tgId ~= 0 then lastTargetId = tgId end

  if posture.mode == "melee" then
    if g_game.getChaseMode() ~= 1 and (targetChanged or td > 1) then
      g_game.setChaseMode(1)
    end
    if td > 1 and (now - lastStepAt) >= 260 and not (player.isWalking and player:isWalking()) then
      local path = getPath and getPath(pPos, tPos, 10, { ignoreNonPathable = true, precision = 1 }) or nil
      if path and path[1] ~= nil then
        if g_game.walk then
          g_game.walk(path[1], false)
        elseif walk then
          walk(path[1])
        end
        lastStepAt = now
      end
    end
    return
  end

  if g_game.getChaseMode() ~= 0 then
    g_game.setChaseMode(0)
  end
  if (now - lastStepAt) < 220 or (player.isWalking and player:isWalking()) then
    return
  end

  local minR, maxR = posture.min or 3, posture.max or 4
  local avoidMelee = (posture.avoid ~= false)
  local gotoPos = getCaveBotNextGoto(pPos)
  local curGotoDist = gotoPos and math.max(math.abs(pPos.x - gotoPos.x), math.abs(pPos.y - gotoPos.y)) or 0

  local function evalTile(nx, ny, isStay)
    local tdx, tdy = tPos.x - nx, tPos.y - ny
    local nt = math.max(math.abs(tdx), math.abs(tdy))
    local nm = 99
    for _, m in ipairs(monsters) do
      local d = math.max(math.abs(nx - m.x), math.abs(ny - m.y))
      if d < nm then nm = d end
    end

    local sight = hasSight({ x = nx, y = ny, z = pPos.z }, tPos)
    local sc = 0

    if avoidMelee then
      if nm == 0 then
        sc = sc - 3000
      elseif nm == 1 then
        sc = sc - 2200
      elseif nm >= minR and nm <= maxR then
        sc = sc + 540
      elseif nm == maxR + 1 then
        sc = sc + 260
      elseif nm > maxR + 1 then
        sc = sc - 140
      else
        sc = sc + 160
      end
    end

    if not sight then
      sc = sc - 1600
    end

    if nt < minR then
      sc = sc - ((minR - nt) * 720)
    elseif nt > maxR then
      sc = sc - ((nt - maxR) * 860)
    else
      sc = sc + 420
      if nt == minR then sc = sc + 40 end
    end

    local exits = countWalkableExits(nx, ny, pPos.z)
    if exits <= 1 then
      sc = sc - 450
    elseif exits >= 4 then
      sc = sc + 60
    end

    if gotoPos then
      local ng = math.max(math.abs(nx - gotoPos.x), math.abs(ny - gotoPos.y))
      sc = sc + ((curGotoDist - ng) * 320)
    end

    if isStay then
      sc = sc + 115
    end
    return sc, nm, nt, sight
  end

  local stayScore, curNm, curNt, staySight = evalTile(pPos.x, pPos.y, true)
  if staySight and (not avoidMelee or curNm >= 2) and curNt >= minR and curNt <= maxR and not gotoPos then
    return
  end

  local bestDir, bestScore = nil, stayScore
  for _, step in ipairs(STEP_DIRS) do
    local nx, ny = pPos.x + step.dx, pPos.y + step.dy
    local tile = g_map.getTile({ x = nx, y = ny, z = pPos.z })
    if tile and tile:isWalkable(false) and not tileHasCreature(tile) then
      local sc = evalTile(nx, ny, false)
      if sc > bestScore then
        bestScore = sc
        bestDir = step.dir
      end
    end
  end

  if bestDir ~= nil and bestScore > stayScore then
    if g_game.walk then
      g_game.walk(bestDir, false)
    elseif walk then
      walk(bestDir)
    end
    lastStepAt = now
  end
end

-- EXECUCAO DE SPELLS (GERAL + MONK HARMONIA)
local function isGroupReady(grp)
  return now >= (groupCdUntil[grp] or 0) and now >= (groupPendingUntil[grp] or 0)
end

local function effectiveHarmony()
  if now < optimisticHarmonyUntil then
    return math.max(harmonyCount, optimisticHarmony)
  end
  return harmonyCount
end

local function isMonkSpellAllowed(sp, vocId, lvl)
  if vocId == 24 then return true end
  if sp.voc then return vocId == sp.voc end
  local reqMin = sp.minVoc or 20
  if vocId >= reqMin then return true end
  if reqMin == 21 and vocId == 20 and lvl >= 90 and not blockedVocSpells[sp.w] then
    return true
  end
  return false
end

local function isMonkSpellReady(sp, curLvl, curMana, vocId)
  if curLvl < sp.lvl or curMana < sp.mp then return false end
  if sp.isUE and (not storage.acUseUE or now < warUeBlockedUntil) then return false end
  if blockedVocSpells[sp.w] then return false end
  if not isMonkSpellAllowed(sp, vocId, curLvl) then return false end
  if (spellCdUntil[sp.w] or 0) > now or (now - (sCd[sp.w] or 0)) < sp.cd then return false end
  if (spellPendingUntil[sp.w] or 0) > now then return false end
  return true
end

local function castMonkSpell(sp, dir)
  if dir ~= nil and player:getDirection() ~= dir then
    turn(dir)
  end
  lastSentAt[sp.w] = now
  spellPendingUntil[sp.w] = now + 200
  groupPendingUntil[sp.grp] = now + 180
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

local function estimateMonkSpell(sp, lvl, fist, atk, ml, td, tgHpPct, sen)
  local hits, hitsPrimary, castDir = 0, false, nil
  if sp.shape == "target" then
    if td <= sp.rng and (not sp.blockWalls or sen.clearTarget) then
      hits, hitsPrimary = 1, true
    end
  elseif sp.shape == "target_c2" then
    if td <= sp.rng and sen.clearTarget then
      hits, hitsPrimary = sen.tc2, true
    end
  elseif sp.shape == "self_c2" then
    hits, hitsPrimary = sen.c2, sen.c2HitsTg
  elseif sp.shape == "self_c3" then
    hits, hitsPrimary = sen.c3, sen.c3HitsTg
  elseif sp.shape == "self_x5" then
    hits, hitsPrimary = sen.x5, sen.x5HitsTg
  else
    local sh = sen.dirShapes[sp.shape]
    if sh and sh.hits > 0 then
      hits, hitsPrimary, castDir = sh.hits, sh.tgHit, sh.dir
    end
  end
  if hits <= 0 then return nil end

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

  if sp.gcd >= 4000 and hits == 1 and tgHpPct <= 22 then
    totalDmg = totalDmg * 0.28
  end
  local turnDiv = (sp.gcd >= 4000) and ((hits >= 2) and 1.18 or 1.45) or 1.0
  local score = (totalDmg / turnDiv) * (hitsPrimary and 1.12 or 1.0)

  if sp.addH and sp.addH > 0 and curH < 5 then
    score = score * (1.0 + 0.03 * sp.addH)
  elseif sp.spend and curH == 0 and hits == 1 then
    score = score * 0.88
  end
  if sp.w == "exori gran jade" and player:getHealthPercent() <= 90 then
    score = score * 1.06
  end

  return { sp = sp, score = score, hits = hits, dir = castDir }
end

local function pickReadyHarmonyBuff(lvl, curMana, vocId, sen, tgHpPct)
  local curH = effectiveHarmony()
  local wantHarmony = (curH <= 3) or (now >= serenityUntil + 400)
  if wantHarmony and isMonkSpellReady(SPELL_BY_WORDS["utito gran storm"], lvl, curMana, vocId) and sen.totalNear >= 1 then
    return SPELL_BY_WORDS["utito gran storm"]
  end
  if wantHarmony and isMonkSpellReady(SPELL_BY_WORDS["utura gran jade"], lvl, curMana, vocId) and sen.totalNear >= 1 then
    return SPELL_BY_WORDS["utura gran jade"]
  end
  if wantHarmony and isMonkSpellReady(SPELL_BY_WORDS["utura serena"], lvl, curMana, vocId) and sen.totalNear >= 1 then
    return SPELL_BY_WORDS["utura serena"]
  end
  if storage.acAutoAvatar and (sen.totalNear >= 2 or tgHpPct >= 45) and now >= avatarUntil then
    if isMonkSpellReady(SPELL_BY_WORDS["uteta avatar zen"], lvl, curMana, vocId) then
      return SPELL_BY_WORDS["uteta avatar zen"]
    end
  end
  if curH <= 3 and isMonkSpellReady(SPELL_BY_WORDS["utura harmonia"], lvl, curMana, vocId) then
    return SPELL_BY_WORDS["utura harmonia"]
  end
  return nil
end

local function runMonkOffense(vocId, lvl, curMana, hpPct, td, tgHpPct, sen, isKite)
  if storage.acAutoBuffs and isGroupReady(3) then
    local hBuff = pickReadyHarmonyBuff(lvl, curMana, vocId, sen, tgHpPct)
    if hBuff then return castMonkSpell(hBuff) end
    if now >= mantraUntil - 300 and isMonkSpellReady(SPELL_BY_WORDS["utamo storm"], lvl, curMana, vocId) and sen.totalNear >= 1 then
      return castMonkSpell(SPELL_BY_WORDS["utamo storm"])
    end
    if now >= bambooUntil - 300 and isMonkSpellReady(SPELL_BY_WORDS["utamo jade"], lvl, curMana, vocId) and sen.totalNear >= 1 then
      return castMonkSpell(SPELL_BY_WORDS["utamo jade"])
    end
    if now >= brawlUntil - 300 and (sen.s1 >= 1 or (vocId == 23 and sen.totalNear >= 1)) and isMonkSpellReady(SPELL_BY_WORDS["utito mas monk"], lvl, curMana, vocId) then
      return castMonkSpell(SPELL_BY_WORDS["utito mas monk"])
    end
    if ((not isKite and sen.c3 >= 2) or (sen.c3 >= 1 and hpPct <= 70) or (sen.c2 >= 2 and hpPct <= 85)) and isMonkSpellReady(SPELL_BY_WORDS["exeta jade res"], lvl, curMana, vocId) then
      return castMonkSpell(SPELL_BY_WORDS["exeta jade res"])
    end
    if virtueKnown and virtueId == 0 and (now - lastVirtueTryAt) >= 4000 and isMonkSpellReady(SPELL_BY_WORDS["utito justica"], lvl, curMana, vocId) then
      lastVirtueTryAt = now
      return castMonkSpell(SPELL_BY_WORDS["utito justica"])
    end
  end

  if not isGroupReady(1) then return false end

  local ml = (player.getMagicLevel and player:getMagicLevel()) or 10
  local fist = (player.getSkillLevel and Skill and Skill.Fist and player:getSkillLevel(Skill.Fist))
    or (player.getSkillLevel and player:getSkillLevel(0))
    or (30 + math.min(90, math.floor(lvl * 0.25)))
  local atk = math.max(18, math.min(62, 14 + math.floor(lvl / 12)))

  local best = nil
  for _, sp in ipairs(MONK_ATTACK_SPELLS) do
    if isMonkSpellReady(sp, lvl, curMana, vocId) and hasM(sp.mp, 15) then
      local eval = estimateMonkSpell(sp, lvl, fist, atk, ml, td, tgHpPct, sen)
      if eval and (not best or eval.score > best.score) then
        best = eval
      end
    end
  end

  if best then
    if best.sp.spend and effectiveHarmony() <= 2 and storage.acAutoBuffs and isGroupReady(3) then
      local prep = pickReadyHarmonyBuff(lvl, curMana, vocId, sen, tgHpPct)
      if prep then return castMonkSpell(prep) end
    end
    return castMonkSpell(best.sp, best.dir)
  end
  return false
end

local function castClassBuff(b)
  lastSentAt[b.w] = now
  spellPendingUntil[b.w] = now + 200
  if b.atkTurn then
    groupPendingUntil[1] = now + 180
  else
    groupPendingUntil[3] = now + 180
  end
  say(b.w)
  return true
end

local function tryClassBuffs(list, l, soul, hpP, td, pct, sen)
  if not storage.acAutoBuffs or not list then return false end
  for _, b in ipairs(list) do
    local grp = b.atkTurn and 1 or 3
    if isGroupReady(grp) and l >= (b.lvl or 1) and soul >= (b.soul or 0) and not blockedVocSpells[b.w] then
      if (spellPendingUntil[b.w] or 0) <= now and (spellCdUntil[b.w] or 0) <= now and (now - (sCd[b.w] or 0)) >= b.cd and now >= (buffActiveUntil[b.w] or 0) - 350 then
        if (not b.hpMin or hpP >= b.hpMin) and (not b.hpMax or hpP <= b.hpMax) then
          if (not b.minDist or td >= b.minDist) and (not b.maxDist or td <= b.maxDist) then
            local mobsOk = true
            if b.mobs then
              local near = (b.rng == 2 and sen.c2) or (b.rng == 3 and sen.c3) or (b.rng == 5 and sen.x5) or cntM(b.rng or 3)
              mobsOk = near >= b.mobs
            end
            if mobsOk and hasM(b.mp, pct) then
              return castClassBuff(b)
            end
          end
        end
      end
    end
  end
  return false
end

local function evalClassAttack(a, l, soul, vocId, pct, td, tgHp, sen)
  if l < (a.lvl or 1) or soul < (a.soul or 0) then return nil end
  if a.vocEq ~= nil and vocId ~= a.vocEq then return nil end
  if a.isUE and (not storage.acUseUE or now < warUeBlockedUntil) then return nil end
  if a.minTgHp and tgHp < a.minTgHp then return nil end
  if blockedVocSpells[a.w] then return nil end
  if (spellPendingUntil[a.w] or 0) > now or (spellCdUntil[a.w] or 0) > now or (now - (sCd[a.w] or 0)) < (a.cd or 2000) then return nil end
  if not hasM(a.mp, pct) then return nil end

  local hits, hitsPrimary, castDir = 0, false, nil
  local sh = a.shape
  if sh == "target" then
    if td <= a.rng and sen.clearTarget then hits, hitsPrimary = 1, true end
  elseif sh == "target_c2" then
    if td <= a.rng and sen.clearTarget then hits, hitsPrimary = sen.tc2, true end
  elseif sh == "target_c3" then
    if td <= a.rng and sen.clearTarget then hits, hitsPrimary = sen.tc3, true end
  elseif sh == "self_s1" then
    hits, hitsPrimary = sen.s1, sen.s1HitsTg
  elseif sh == "self_c2" then
    hits, hitsPrimary = sen.c2, sen.c2HitsTg
  elseif sh == "self_c3" then
    hits, hitsPrimary = sen.c3, sen.c3HitsTg
  elseif sh == "self_x5" then
    hits, hitsPrimary = sen.x5, sen.x5HitsTg
  elseif sh == "self_x6" then
    hits, hitsPrimary = sen.x6, sen.x6HitsTg
  else
    local ds = sen.dirShapes[sh]
    if ds and ds.hits > 0 then
      hits, hitsPrimary, castDir = ds.hits, ds.tgHit, ds.dir
    end
  end

  local reqMobs = a.minMobs or 1
  if hits < reqMobs then return nil end
  if a.skipTwoLow and hits == 2 and tgHp < a.skipTwoLow then return nil end

  local effHits = (reqMobs >= 2 or hits >= 2) and (1 + (hits - 1) * 0.72) or 1
  local sc = (a.pwr or 50) * effHits * (hitsPrimary and 1.12 or 1.0)
  if a.gcd >= 4000 and hits == 1 and tgHp <= 25 then
    sc = sc * 0.35
  end
  return { a = a, score = sc, dir = castDir }
end

local function castClassAttack(best)
  local a = best.a
  if best.dir ~= nil and player:getDirection() ~= best.dir then
    turn(best.dir)
  end
  lastSentAt[a.w] = now
  spellPendingUntil[a.w] = now + 200
  groupPendingUntil[1] = now + 180
  say(a.w)
  return true
end

local function updateStatusHud(prof, lvl, posture)
  local clsTxt = "Classe: " .. tostring(prof.label or "?") .. (prof.super and " [Super]" or "")
  local stTxt = "Nivel: " .. tostring(lvl) .. " | " .. (storage.acAutoPos and posture.label or "Posicionamento OFF")
  if clsTxt ~= lastLblClass then
    lastLblClass = clsTxt
    lblClass:setText(clsTxt)
  end
  if stTxt ~= lastLblState then
    lastLblState = stTxt
    lblState:setText(stTxt)
  end
end

local autoRotMacro = macro(100, "Auto: Classe & Rotacao", function()
  if not player then return end
  local vocId, prof = resolveClassInfo()
  if vocId ~= lastVocId or prof.key ~= lastVocKey then
    blockedVocSpells = {}
    lastVocId = vocId
    lastVocKey = prof.key
  end

  local lvl = player:getLevel()
  local base = prof.base

  -- 1) Potions, Cura e Debuffs
  autoPot(base)
  autoHeal(base, prof.super and prof.key or nil, vocId)
  autoDebuff(base)

  local tg, td, pPos, tPos = getTgt()
  if not tg then
    local idlePosture = getCombatPosture(prof, vocId, lvl, player:getHealthPercent(), 0, nil)
    updateStatusHud(prof, lvl, idlePosture)
    return
  end

  local monsters = collectNearbyMonsters(pPos)
  local sen = computeSpatial(pPos, tPos, monsters)
  local hpP = player:getHealthPercent()
  local posture = getCombatPosture(prof, vocId, lvl, hpP, td, sen)
  updateStatusHud(prof, lvl, posture)

  -- 2) Ajuste de luta / posicionamento dinamico de acordo com a classe e level
  applyCombatPositioning(posture, pPos, tPos, td, tg, monsters)

  -- 3) Rotacao de Buffs e Spells de Ataque para a classe/super-classe/level atual
  if prof.key == "rook" and vocId ~= 0 then return end
  local curMana = mana and mana() or player:getMana()
  local tgHp = (tg.getHealthPercent and tg:getHealthPercent()) or 100

  if base == "monk" and prof.key ~= "the_others" then
    runMonkOffense(vocId, lvl, curMana, hpP, td, tgHp, sen, posture.mode == "kite")
    return
  end

  local cfgKey = (prof.key == "the_others") and "blood_ek" or prof.key
  local rot = CLASS_SPELLS[cfgKey]
  if not rot then return end

  local soul = (player.getSoul and player:getSoul()) or 0
  if tryClassBuffs(rot.buffs, lvl, soul, hpP, td, rot.mp, sen) then
    return
  end

  if not isGroupReady(1) or (now - lGlob) < gCd then return end

  local best = nil
  for _, a in ipairs(rot.attacks) do
    local eval = evalClassAttack(a, lvl, soul, vocId, rot.mp, td, tgHp, sen)
    if eval and (not best or eval.score > best.score) then
      best = eval
    end
  end
  if best then
    castClassAttack(best)
  end
end)

local function registerPosOverride(fn)
  _autoClassPosOverride = fn
  if modules and modules.game_bot then
    modules.game_bot._autoClassPosOverride = fn
  end
  if type(G) == "table" then
    G._autoClassPosOverride = fn
  end
end

registerPosOverride(function()
  if not storage.acAutoPos or not autoRotMacro or not autoRotMacro.isOn() then
    return false
  end
  local cfgWidget = modules and modules.game_bot and modules.game_bot.contentsPanel and modules.game_bot.contentsPanel.config
  local opt = cfgWidget and cfgWidget.getCurrentOption and cfgWidget:getCurrentOption()
  if opt and opt.text ~= "Auto_Class" then
    return false
  end
  if isInPz and isInPz() then
    return false
  end
  return true
end)
