local OPCODE_SUPER_PROMO = 54

local spWindow = nil
local currentBranches = nil
local selectedVocId = nil
local activeTab = 'compare'
local isConfirmMode = false

local PT_SPELL_DESCS = {
  ['Infernal Cataclysm']    = 'Explosão de fogo em área 3x3 com queimadura contínua.',
  ['Pyre Overdrive']        = '+12 ML, +10% Crit Chance e +15% Crit Damage por 12s.',
  ['Scorching Lance']       = 'Lança solar de Fogo com queimadura intensa de 4 ticks.',
  ['Solar Flare Wave']      = 'Cone de fogo expondo alvos a +10% dano Fire por 5s.',
  ['Phoenix Mantle']        = '+10 ML, +8% Crit, +12% Fire e cura inicial por 10s.',
  ['Cinder Meteor']         = 'Meteoro 2x2 no alvo seguido de segunda explosão (320ms).',
  ['Magma Fissure']         = 'Feixe perfurante de magma em 7 tiles com queimadura alta.',
  ['Supernova Apocalypse']  = 'Cataclismo supremo 5x5 em dupla onda solar.',

  ['Abyssal Singularity']   = 'Implosão 2x2 Death + Energy que amaldiçoa e drena mana.',
  ['Aegis of the Void']     = '-18% dano sofrido, +8% Mana Leech e +35 Speed por 12s.',
  ['Rift Bolt']             = 'Projétil híbrido Death + Energy restaurando 45 mana.',
  ['Entropic Beam']         = 'Feixe 7-tile que amaldiçoa e aplica +10% vuln Death/Energy.',
  ['Umbral Pact']           = '+12 ML, +6% Mana Leech, +10% Death/Energy (+10% dano sofrido).',
  ['Neural Shatter']        = 'Onda Energy que atordoa e reduz velocidade de monstros (-35%).',
  ['Soul Devourer']         = 'Implosão 2x2 drenando até 5 alvos (+2% max mana por acerto).',
  ['Cosmic Eclipse']        = 'Eclipse 5x5: implosão Death seguida de choque Energy.',

  ['Sanctuary Bloom']       = 'Cura 3x3 em grupo que limpa debuffs e concede regeneração.',
  ['Verdant Tempest']       = 'Tempestade Earth 3x3 com veneno e 50% slow em monstros.',
  ['Thorn Pierce']          = 'Espinho Earth com veneno que cura o druida ao acertar.',
  ['Bramble Wave']          = 'Onda frontal de espinhos aplicando -45% slow em monstros.',
  ['Heartwood Sanctuary']   = '+8 ML, +600 HP, alta regen, +15% Cura e +10% Earth (10s).',
  ['Verdant Renewal']       = 'Cura poderosa 3x3 removendo todos os debuffs de aliados.',
  ['Gaia Wrath']            = 'Erupção 3x3 de Terra restaurando 10% do HP máximo.',
  ['Worldtree Cataclysm']   = 'Cataclismo 5x5: dano + veneno massivo e cura de aliados.',

  ['Glacial Shatter']       = 'Explosão glacial 3x3 com retardo criogênico (-40% slow).',
  ['Permafrost Surge']      = '+10 ML, +8% Crit, +12% Crit Dmg e grande velocidade por 12s.',
  ['Cryo Lance']            = 'Lança criogênica focada aplicando -30% slow em monstros.',
  ['Glacial Cone']          = 'Cone congelante amplo aplicando -45% slow em monstros.',
  ['Permafrost Armor']      = '+6 ML, +500 HP, -15% dano sofrido e remove queimadura (8s).',
  ['Hailstone Barrage']     = 'Tempestade de granizo 2x2 no alvo em dupla onda gélida.',
  ['Rime Cascade']          = 'Feixe glacial 7-tile com dano bônus contra alvos sob slow.',
  ['Absolute Borealis']     = 'Borealis 5x5 em dupla ruptura aplicando -50% slow.',

  ['Judgement Volley']      = 'Saraivada sagrada em área 3x3 de alto dano Holy.',
  ['Radiant Focus']         = '+18% Distance, +10% Crit, +15% Crit Dmg e Speed sem travar cura.',
  ['Seraphic Arrow']        = 'Flecha Physical + Holy aplicando +8% vulnerabilidade sagrada.',
  ['Luminous Cascade']      = 'Cascata direcional sagrada que fere inimigos e cura você.',
  ['Archangel Valor']       = '+20% Distance, +12% Crit, +18% Crit Dmg e +8% Holy proc (10s).',
  ['Divine Lance']          = 'Lança radiante veloz ignorando mitigação física de armadura.',
  ['Solar Judgement']       = 'Julgamento 3x3 seguido de rajada celestial secundária.',
  ['Heaven Decree']         = 'Decreto 5x5 sagrado smitando inimigos e curando aliados.',

  ['Aegis Benediction']       = 'Cura forte + 120 mana, limpa debuffs e -15% dano por 5s.',
  ['Sanctified Spearstorm'] = 'Ataque duplo Physical + Holy com cura instantânea no impacto.',
  ['Sentinel Javelin']      = 'Dardo blindado com -35% slow em monstros e cura no impacto.',
  ['Sanctified Wall']       = 'Onda 2x2 que provoca monstros (Exeta) e restaura 180 mana.',
  ['Ironwarden Stance']     = '+15% Dist, +25% Shield, +600 HP, -18% dano e +8% Reflect (8s).',
  ['Vanguard Purification'] = 'Cura 2x2 em grupo limpando debuffs e +200 mana ao conjurador.',
  ['Bulwark Cannon']        = 'Disparo em feixe 5-tile escalando com Distance + Shielding.',
  ['Colossus Judgement']    = 'Impacto sísmico 3x3 concedendo 4s de Warden Ward (-15% dano).',

  ['Cataclysmic Cleave']    = 'Golpe giratório 2x2 de arma com sangramento contínuo.',
  ['Warlord Frenzy']        = '+30% Melee, +10% Crit, +20% Crit Dmg e +6% Life Leech (10s).',
  ['Hemorrhage Strike']     = 'Golpe feroz com sangramento severo e dreno de vida.',
  ['Reaver Whirlwind']      = 'Redemoinho 2x2 com corte extra de Execução (alvo <40% HP).',
  ['Bloodlust Ascendant']   = '+22% Melee, +12% Crit, +8% Leech, +14% Exec (+12% dano sofrido).',
  ['Savage Leap']           = 'Investida frontal esmagadora concedendo +40 Speed por 3s.',
  ['Crimson Guillotine']    = 'Corte executor escalado pelo HP perdido do alvo.',
  ['Carnage Apocalypse']    = 'Devastação 3x3 em dupla onda drenando vida por alvo atingido.',

  ['Iron Bastion']          = 'Provoca em 2x2, +15% Shield, regen e -20% dano por 6s.',
  ['Sovereign Retribution'] = 'Onda sagrada escalando com Shielding + HP Máximo + slow.',
  ['Aegis Bash']            = 'Escudada com arma escalando por Shielding e forçando aggro.',
  ['Templar Decree']        = 'Onda sagrada 3x3 provocando todos os monstros + -30% slow.',
  ['Radiant Citadel']       = '+30% Shield, +750 HP, -18% dano e +12% Reflexão por 8s.',
  ['Consecrated Recovery']  = 'Recuperação emergencial por HP Máx + limpeza de debuffs.',
  ['Justiciar Hammer']      = 'Onda frontal Physical + Holy curando aliados próximos.',
  ['Sovereign Crusade']     = 'Domo sagrado 3x3 (HP + Shield) garantindo 5s de Templar Bastion.'
}

local CLASS_CATALOG = {
  [11] = {
    id = 11,
    name = 'Inferno Sorcerer',
    parentName = 'Master Sorcerer',
    archetype = 'Piromante Explosivo',
    accent = '#e65822',
    image = '/images/superpromotion/class_11',
    gains = 'HP +10 | Mana +35 | Cap +10/lvl\nAtkSpeed 1550ms | Magic 1.25x',
    summary = 'Especialista em rajadas massivas de Fogo, queimaduras cumulativas e dano crítico explosivo.',
    passive = 'Passiva Inata: +8% Dano de Fogo e +4% Dano de Energia permanentes.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    bars = { offense = 96, defense = 44, mobility = 68, utility = 58 }
  },
  [12] = {
    id = 12,
    name = 'Void Sorcerer',
    parentName = 'Master Sorcerer',
    archetype = 'Arcanista Sombrio',
    accent = '#9e48e8',
    image = '/images/superpromotion/class_12',
    gains = 'HP +11 | Mana +34 | Cap +11/lvl\nAtkSpeed 1500ms | Magic 1.22x | Def 1.08x',
    summary = 'Mestre em dano Death/Energy, sifão contínuo de mana e pactos sombrios de alto sustento.',
    passive = 'Passiva Inata: +7% Death, +4% Energia e +2% Sifão de Mana nos golpes.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    bars = { offense = 86, defense = 72, mobility = 76, utility = 82 }
  },
  [13] = {
    id = 13,
    name = 'Terra Druid',
    parentName = 'Elder Druid',
    archetype = 'Guardião Vital',
    accent = '#2eaf56',
    image = '/images/superpromotion/class_13',
    gains = 'HP +11 | Mana +34 | Cap +12/lvl\nAtkSpeed 1550ms | Magic 1.20x | Def 1.08x',
    summary = 'Curandeiro supremo de grupo e controlador da natureza com venenos, raízes e purificação.',
    passive = 'Passiva Inata: +15% potência em magias de Cura e +6% Dano Earth.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    bars = { offense = 74, defense = 76, mobility = 64, utility = 98 }
  },
  [14] = {
    id = 14,
    name = 'Frost Druid',
    parentName = 'Elder Druid',
    archetype = 'Soberano Criogênico',
    accent = '#2db6e6',
    image = '/images/superpromotion/class_14',
    gains = 'HP +10 | Mana +35 | Cap +10/lvl\nAtkSpeed 1500ms | Magic 1.26x',
    summary = 'Conjurador glacial ofensivo de altíssimo DPS em área, controle de velocidade e agilidade.',
    passive = 'Passiva Inata: +10% Dano de Gelo permanente em todas as magias.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    bars = { offense = 92, defense = 60, mobility = 88, utility = 74 }
  },
  [15] = {
    id = 15,
    name = 'Holy Paladin',
    parentName = 'Royal Paladin',
    archetype = 'Atirador Sagrado',
    accent = '#ebc33a',
    image = '/images/superpromotion/class_15',
    gains = 'HP +12 | Mana +18 | Cap +22/lvl\nAtkSpeed 1250ms | Dist 1.28x',
    summary = 'Arqueiro de precisão letal à distância, cadência veloz, críticos altos e dano sagrado.',
    passive = 'Passiva Inata: +6% de dano bônus Holy automático em acertos físicos.',
    potions = 'Poções: Ascended Spirit Draught (400+) & Sovereign Elixir (450+).',
    bars = { offense = 92, defense = 58, mobility = 86, utility = 72 }
  },
  [16] = {
    id = 16,
    name = 'Iron Paladin',
    parentName = 'Royal Paladin',
    archetype = 'Sentinela Blindada',
    accent = '#ba7e4e',
    image = '/images/superpromotion/class_16',
    gains = 'HP +14 | Mana +17 | Cap +26/lvl\nAtkSpeed 1380ms | Def 1.18x',
    summary = 'Paladino off-tank projetado para sustentar boxes pesadas com mitigação e cura em combate.',
    passive = 'Passiva Inata: -8% de dano recebido e +8% potência em curas próprias.',
    potions = 'Poções: Ascended Spirit Draught (400+) & Sovereign Elixir (450+).',
    bars = { offense = 70, defense = 88, mobility = 66, utility = 84 }
  },
  [17] = {
    id = 17,
    name = 'Blood Knight',
    parentName = 'Elite Knight',
    archetype = 'Brutamontes de Execução',
    accent = '#d73838',
    image = '/images/superpromotion/class_17',
    gains = 'HP +18 | Mana +8 | Cap +28/lvl\nAtkSpeed 1280ms | Melee 1.28x',
    summary = 'Cavaleiro de dano físico avassalador, sangramentos brutais e finalização implacável.',
    passive = 'Passiva Inata: +12% Dano de Execução em alvos abaixo de 40% HP.',
    potions = 'Poções: Ascended Crimson Elixir (400+) & Sovereign Elixir (450+).',
    bars = { offense = 95, defense = 66, mobility = 80, utility = 54 }
  },
  [18] = {
    id = 18,
    name = 'Templar Knight',
    parentName = 'Elite Knight',
    archetype = 'Muralha Sagrada',
    accent = '#d4a834',
    image = '/images/superpromotion/class_18',
    gains = 'HP +22 | Mana +9 | Cap +32/lvl\nAtkSpeed 1420ms | Def 1.32x',
    summary = 'Tanque supremo de grupo com vida massiva, provocação em área, escudo sagrado e reflexão.',
    passive = 'Passiva Inata: -10% de todo dano sofrido e +6% Reflexão Física Sagrada.',
    potions = 'Poções: Ascended Crimson Elixir (400+) & Sovereign Elixir (450+).',
    bars = { offense = 64, defense = 98, mobility = 60, utility = 86 }
  }
}

local function getSpellsForVocation(vocId)
  local spellInfoRoot = SpellInfo or (modules.gamelib and modules.gamelib.SpellInfo)
  local spellIconsRoot = SpellIcons or (modules.gamelib and modules.gamelib.SpellIcons)
  local spellSettingsRoot = SpelllistSettings or (modules.gamelib and modules.gamelib.SpelllistSettings)
  local spellsLib = Spells or (modules.gamelib and modules.gamelib.Spells)

  local defaultSpells = spellInfoRoot and spellInfoRoot['Default']
  local iconFile = spellSettingsRoot and spellSettingsRoot['Default'] and spellSettingsRoot['Default'].iconFile or '/images/game/spells/defaultspells'
  local list = {}

  if defaultSpells then
    for spellName, info in pairs(defaultSpells) do
      if info.vocations and table.find(info.vocations, vocId) then
        local iconEntry = spellIconsRoot and spellIconsRoot[info.icon]
        local iconId = iconEntry and iconEntry[1] or (tonumber(info.icon) or 1)
        local clip = nil
        if spellsLib and spellsLib.getImageClip then
          local ok, res = pcall(spellsLib.getImageClip, iconId, 'Default')
          if ok then clip = res end
        end
        local cdSec = math.max(1, math.floor((tonumber(info.exhaustion) or 2000) / 1000))
        local soul = tonumber(info.soul) or 0
        list[#list + 1] = {
          name = spellName,
          words = info.words or '',
          level = tonumber(info.level) or 400,
          mana = tonumber(info.mana) or 0,
          soul = soul,
          cooldownSec = cdSec,
          desc = PT_SPELL_DESCS[spellName] or info.description or '',
          iconSource = iconFile,
          iconClip = clip
        }
      end
    end
  end

  table.sort(list, function(a, b)
    if a.level ~= b.level then
      return a.level < b.level
    end
    return a.name < b.name
  end)
  return list
end

local function applyBarRow(rowWidget, labelText, pct, accentColor, fallbackTrackWidth)
  if not rowWidget then return end
  rowWidget:getChildById('barLabel'):setText(labelText)
  rowWidget:getChildById('barValue'):setText(tostring(pct))
  local track = rowWidget:getChildById('barTrack')
  local fill = track and track:getChildById('barFill')
  if not track or not fill then return end
  fill:setBackgroundColor(accentColor)

  local function resizeFill()
    local tw = track:getWidth()
    if not tw or tw <= 6 then
      tw = fallbackTrackWidth
    end
    local usable = math.max(0, tw - 2)
    fill:setWidth(math.max(4, math.floor(usable * math.max(0, math.min(100, pct)) / 100)))
  end

  track.onGeometryChange = resizeFill
  resizeFill()
end

local function applySpellIcon(iconWidget, sp)
  if not iconWidget or not sp then return end
  if sp.iconSource and sp.iconClip then
    pcall(function() iconWidget:setImageSource(sp.iconSource) end)
    local okClip = pcall(function() iconWidget:setImageClip(sp.iconClip) end)
    if not okClip and torect and type(sp.iconClip) == 'string' then
      pcall(function() iconWidget:setImageClip(torect(sp.iconClip)) end)
    end
  end
end

local function buildSpellMetaString(sp)
  if sp.soul > 0 then
    return string.format('Lvl %d | Mana %d | Soul %d | CD %ds', sp.level, sp.mana, sp.soul, sp.cooldownSec)
  end
  return string.format('Lvl %d | Mana %d | CD %ds', sp.level, sp.mana, sp.cooldownSec)
end

local function populateCompactSpells(scrollWidget, scrollBar, vocId)
  if not scrollWidget then return end
  scrollWidget:destroyChildren()
  local spells = getSpellsForVocation(vocId)
  for _, sp in ipairs(spells) do
    local row = g_ui.createWidget('SuperPromoCompactSpellRow', scrollWidget)
    applySpellIcon(row:getChildById('spellIcon'), sp)
    row:getChildById('spellTitle'):setText(sp.name)
    row:getChildById('spellLevelTag'):setText('Lvl ' .. sp.level)
    row:getChildById('spellSub'):setText(string.format('%s | %d mana | %ds', sp.words, sp.mana, sp.cooldownSec))
    if row.setTooltip then
      pcall(function()
        row:setTooltip(string.format('%s (%s)\n%s\n\n%s', sp.name, sp.words, buildSpellMetaString(sp), sp.desc))
      end)
    end
  end
  if scrollBar then pcall(scrollBar.setValue, scrollBar, 0) end
end

local function populateDetailSpells(scrollWidget, scrollBar, vocId)
  if not scrollWidget then return end
  scrollWidget:destroyChildren()
  local spells = getSpellsForVocation(vocId)
  for _, sp in ipairs(spells) do
    local row = g_ui.createWidget('SuperPromoDetailSpellRow', scrollWidget)
    applySpellIcon(row:getChildById('spellIcon'), sp)
    row:getChildById('spellTitle'):setText(string.format('%s  (%s)', sp.name, sp.words))
    row:getChildById('spellMeta'):setText(buildSpellMetaString(sp))
    row:getChildById('spellDesc'):setText(sp.desc)
  end
  if scrollBar then pcall(scrollBar.setValue, scrollBar, 0) end
end

local function updateSelectionVisuals()
  if not spWindow then return end
  local topBar = spWindow:getChildById('topInfoBar')
  local choiceStatus = topBar:getChildById('choiceStatusLabel')
  local bottomBar = spWindow:getChildById('bottomBar')
  local proceedBtn = bottomBar:getChildById('proceedBtn')
  local footerHint = bottomBar:getChildById('footerHint')
  local tabContent = spWindow:getChildById('tabContent')

  local selInfo = selectedVocId and CLASS_CATALOG[selectedVocId] or nil
  if selInfo then
    choiceStatus:setText('Selecionada: ' .. selInfo.name .. ' [Pronta]')
    choiceStatus:setColor('#fbbf24')
    proceedBtn:setEnabled(true)
    proceedBtn:setColor('#fbbf24')
    if not isConfirmMode then
      footerHint:setText('Classe destacada: ' .. selInfo.name .. '. Clique em "Revisar e Confirmar".')
      footerHint:setColor('#fde68a')
    end
  else
    choiceStatus:setText('Selecione 1 caminho (Irreversível)')
    choiceStatus:setColor('#cbd5e1')
    proceedBtn:setEnabled(false)
    proceedBtn:setColor('#dfdfdf88')
    if not isConfirmMode then
      footerHint:setText('Clique em um card para selecionar ou use as abas acima para inspecionar.')
      footerHint:setColor('#9aa4b2')
    end
  end

  local panelCompare = tabContent:getChildById('panelCompare')
  for _, cardId in ipairs({ 'leftCard', 'rightCard' }) do
    local card = panelCompare:getChildById(cardId)
    local cvoc = card and card.vocId
    local cinfo = cvoc and CLASS_CATALOG[cvoc]
    if card and cinfo then
      local isSelected = (selectedVocId == cvoc)
      card:setOn(isSelected)
      card:setBorderColor(isSelected and cinfo.accent or '#2d3138')

      local badge = card:getChildById('headerRow'):getChildById('metaCol'):getChildById('selectedBadge')
      if badge then
        badge:setText(isSelected and '[SELECIONADA]' or '')
      end
      local sbtn = card:getChildById('cardActions'):getChildById('selectBtn')
      if sbtn then
        sbtn:setOn(isSelected)
        sbtn:setText(isSelected and 'Selecionada' or 'Selecionar Classe')
      end
    end
  end

  local panelDetail = tabContent:getChildById('panelDetail')
  if panelDetail and panelDetail.currentVocId then
    local isDetailSelected = (selectedVocId == panelDetail.currentVocId)
    local dBtn = panelDetail:getChildById('detailSpellsBox'):getChildById('detailSelectBtn')
    if dBtn then
      dBtn:setOn(isDetailSelected)
      dBtn:setText(isDetailSelected and 'Classe Selecionada' or 'Selecionar Classe')
    end
  end
end

local function updateModeVisibility()
  if not spWindow then return end
  local tabBar = spWindow:getChildById('tabBar')
  local tabContent = spWindow:getChildById('tabContent')
  local bottomBar = spWindow:getChildById('bottomBar')

  local panelCompare = tabContent:getChildById('panelCompare')
  local panelDetail = tabContent:getChildById('panelDetail')
  local panelConfirm = tabContent:getChildById('panelConfirm')

  tabBar:getChildById('tabCompareBtn'):setOn(not isConfirmMode and activeTab == 'compare')
  tabBar:getChildById('tabClassABtn'):setOn(not isConfirmMode and activeTab == 'classA')
  tabBar:getChildById('tabClassBBtn'):setOn(not isConfirmMode and activeTab == 'classB')
  tabBar:getChildById('tabCompareBtn'):setEnabled(not isConfirmMode)
  tabBar:getChildById('tabClassABtn'):setEnabled(not isConfirmMode)
  tabBar:getChildById('tabClassBBtn'):setEnabled(not isConfirmMode)

  panelCompare:setVisible(not isConfirmMode and activeTab == 'compare')
  panelDetail:setVisible(not isConfirmMode and (activeTab == 'classA' or activeTab == 'classB'))
  panelConfirm:setVisible(isConfirmMode)

  bottomBar:getChildById('cancelBtn'):setVisible(not isConfirmMode)
  bottomBar:getChildById('proceedBtn'):setVisible(not isConfirmMode)
  bottomBar:getChildById('backBtn'):setVisible(isConfirmMode)
  bottomBar:getChildById('confirmFinalBtn'):setVisible(isConfirmMode)

  local feedbackLabel = spWindow:getChildById('feedbackLabel')
  if isConfirmMode and selectedVocId and CLASS_CATALOG[selectedVocId] then
    feedbackLabel:setText('Revisão final do Juramento: confirme abaixo para ascender em definitivo.')
    feedbackLabel:setColor('#fbbf24')
    bottomBar:getChildById('footerHint'):setText('Ao confirmar, a escolha não poderá ser revertida.')
    bottomBar:getChildById('footerHint'):setColor('#fca5a5')
  elseif activeTab == 'compare' then
    feedbackLabel:setText('Compare os atributos, passivas e as 8 magias exclusivas antes de firmar seu juramento.')
    feedbackLabel:setColor('#93c5fd')
  else
    feedbackLabel:setText('Ficha detalhada: analise cada magia do Nv. 400 ao 620 e as poções exclusivas.')
    feedbackLabel:setColor('#93c5fd')
  end

  updateSelectionVisuals()
end

function selectClass(vocId)
  local id = tonumber(vocId)
  if not id or not CLASS_CATALOG[id] then return end
  selectedVocId = id
  updateSelectionVisuals()
end

local function populateCompareCard(cardWidget, vocId, tabTarget)
  if not cardWidget then return end
  local info = CLASS_CATALOG[vocId]
  if not info then return end

  cardWidget.vocId = vocId
  local header = cardWidget:getChildById('headerRow')
  header:getChildById('portraitFrame'):getChildById('classImage'):setImageSource(info.image)

  local meta = header:getChildById('metaCol')
  meta:getChildById('className'):setText(info.name)
  meta:getChildById('classArchetype'):setText('[' .. info.archetype .. ']')
  meta:getChildById('classGains'):setText(info.gains)

  local barsBox = cardWidget:getChildById('barsBox')
  local leftCol = barsBox:getChildById('barsLeftCol')
  local rightCol = barsBox:getChildById('barsRightCol')
  applyBarRow(leftCol:getChildById('barOffense'), 'Ofensiva', info.bars.offense, info.accent, 52)
  applyBarRow(rightCol:getChildById('barDefense'), 'Defesa', info.bars.defense, info.accent, 52)
  applyBarRow(leftCol:getChildById('barMobility'), 'Mobilidade', info.bars.mobility, info.accent, 52)
  applyBarRow(rightCol:getChildById('barUtility'), 'Utilidade', info.bars.utility, info.accent, 52)

  cardWidget:getChildById('passiveBox'):getChildById('classPassive'):setText(info.passive)

  local spellsPreview = cardWidget:getChildById('spellsPreviewBox')
  populateCompactSpells(spellsPreview:getChildById('cardSpellScroll'), spellsPreview:getChildById('cardSpellScrollBar'), vocId)

  cardWidget.onClick = function()
    selectClass(vocId)
  end

  local actions = cardWidget:getChildById('cardActions')
  actions:getChildById('inspectBtn').onClick = function()
    selectClass(vocId)
    selectTab(tabTarget)
  end
  actions:getChildById('selectBtn').onClick = function()
    selectClass(vocId)
  end
end

local function populateDetailTab(vocId)
  if not spWindow then return end
  local info = CLASS_CATALOG[vocId]
  if not info then return end

  local panelDetail = spWindow:getChildById('tabContent'):getChildById('panelDetail')
  panelDetail.currentVocId = vocId

  local topCard = panelDetail:getChildById('detailTopCard')
  topCard:getChildById('detailPortraitFrame'):getChildById('detailImage'):setImageSource(info.image)

  local meta = topCard:getChildById('detailMeta')
  meta:getChildById('detailName'):setText(info.name .. '  (' .. info.parentName .. ')')
  meta:getChildById('detailArchetype'):setText('Arquétipo: ' .. info.archetype)
  meta:getChildById('detailSummary'):setText(info.summary)
  meta:getChildById('detailGains'):setText('Escala/Lvl: ' .. info.gains:gsub('\n', ' | '))

  local barsBox = topCard:getChildById('detailBarsBox')
  applyBarRow(barsBox:getChildById('detailBarOffense'), 'Ofensiva', info.bars.offense, info.accent, 80)
  applyBarRow(barsBox:getChildById('detailBarDefense'), 'Defesa', info.bars.defense, info.accent, 80)
  applyBarRow(barsBox:getChildById('detailBarMobility'), 'Mobilidade', info.bars.mobility, info.accent, 80)
  applyBarRow(barsBox:getChildById('detailBarUtility'), 'Utilidade', info.bars.utility, info.accent, 80)

  local infoRow = panelDetail:getChildById('detailInfoRow')
  infoRow:getChildById('detailPassiveBox'):getChildById('detailPassive'):setText(info.passive)
  infoRow:getChildById('detailPotionsBox'):getChildById('detailPotions'):setText(info.potions)

  local spellsBox = panelDetail:getChildById('detailSpellsBox')
  spellsBox:getChildById('detailSelectBtn').onClick = function()
    selectClass(vocId)
  end
  populateDetailSpells(spellsBox:getChildById('detailSpellScroll'), spellsBox:getChildById('detailSpellScrollBar'), vocId)
end

function selectTab(tabKey)
  if not spWindow or isConfirmMode then return end
  if tabKey == 'classA' and currentBranches and currentBranches[1] then
    activeTab = 'classA'
    populateDetailTab(tonumber(currentBranches[1]))
  elseif tabKey == 'classB' and currentBranches and currentBranches[2] then
    activeTab = 'classB'
    populateDetailTab(tonumber(currentBranches[2]))
  else
    activeTab = 'compare'
  end
  updateModeVisibility()
end

function showConfirmStep(vocId)
  if not spWindow then return end
  local id = tonumber(vocId) or selectedVocId
  local info = id and CLASS_CATALOG[id]
  if not info then return end

  selectedVocId = id
  isConfirmMode = true

  local confirmPanel = spWindow:getChildById('tabContent'):getChildById('panelConfirm')
  local card = confirmPanel:getChildById('confirmCard')
  card:setBorderColor(info.accent)
  card:getChildById('confirmPortraitFrame'):getChildById('confirmImage'):setImageSource(info.image)

  local meta = card:getChildById('confirmMeta')
  meta:getChildById('confirmName'):setText(info.name .. ' (' .. info.parentName .. ')')
  meta:getChildById('confirmArchetype'):setText('Arquétipo: ' .. info.archetype)
  meta:getChildById('confirmSummary'):setText(info.summary)

  local spellLines = {}
  for _, sp in ipairs(getSpellsForVocation(id)) do
    spellLines[#spellLines + 1] = string.format('  - [Lvl %d] %s (%s) - %s', sp.level, sp.name, sp.words, sp.desc)
  end

  local details = table.concat({
    'Atributos & Escala: ' .. info.gains:gsub('\n', ' | '),
    info.passive,
    info.potions,
    '',
    'Arsenal Exclusivo Liberado (8 Magias):',
    table.concat(spellLines, '\n')
  }, '\n')

  local detailsBox = card:getChildById('confirmDetailsBox')
  local detailsLabel = detailsBox:getChildById('confirmDetailsScroll'):getChildById('confirmDetails')
  detailsLabel:setText(details)
  local sb = detailsBox:getChildById('confirmDetailsScrollBar')
  if sb then pcall(sb.setValue, sb, 0) end

  updateModeVisibility()
end

function openConfirmStep()
  if not selectedVocId then return end
  showConfirmStep(selectedVocId)
end

function backToSelection()
  if not spWindow then return end
  isConfirmMode = false
  updateModeVisibility()
end

function confirmSelection()
  if not selectedVocId or not g_game or not g_game.isOnline() then
    return
  end
  local pg = g_game.getProtocolGame()
  if pg and pg.sendExtendedOpcode then
    pg:sendExtendedOpcode(OPCODE_SUPER_PROMO, string.format('{"action":"choose","vocId":%d,"hasUi":true}', selectedVocId))
  end
  hide()
end

local function logSuperPromoError(msg)
  local text = '[SuperPromotion] ' .. tostring(msg)
  if print then
    pcall(print, 'ERROR: ' .. text)
  end
  if g_logger and g_logger.error then
    pcall(g_logger.error, text)
  end
end

function ensureWindowCreated()
  if spWindow then
    return true
  end

  local okImport, importErr = pcall(function()
    g_ui.importStyle('superpromotion')
  end)
  if not okImport then
    okImport, importErr = pcall(function()
      g_ui.importStyle('/modules/game_superpromotion/superpromotion')
    end)
  end
  if not okImport then
    logSuperPromoError('Failed to import superpromotion.otui: ' .. tostring(importErr))
  end

  local parent = (modules and modules.game_interface and modules.game_interface.getRootPanel and modules.game_interface.getRootPanel()) or g_ui.getRootWidget()
  local okCreate, winOrErr = pcall(function()
    return g_ui.createWidget('SuperPromotionWindow', parent)
  end)
  if okCreate and winOrErr then
    spWindow = winOrErr
    spWindow:hide()
    return true
  end

  local okDisp, dispOrErr = pcall(function()
    return g_ui.displayUI('superpromotion')
  end)
  if not okDisp or not dispOrErr then
    okDisp, dispOrErr = pcall(function()
      return g_ui.displayUI('/modules/game_superpromotion/superpromotion')
    end)
  end
  if okDisp and dispOrErr then
    spWindow = dispOrErr
    spWindow:hide()
    return true
  end

  logSuperPromoError('Failed to create SuperPromotionWindow: ' .. tostring(winOrErr or dispOrErr))
  spWindow = nil
  return false
end

function isUiReady()
  return ensureWindowCreated()
end

local function sendFallbackModalRequest()
  if not g_game or not g_game.isOnline() then
    return
  end
  local pg = g_game.getProtocolGame()
  if pg and pg.sendExtendedOpcode then
    pg:sendExtendedOpcode(OPCODE_SUPER_PROMO, '{"action":"fallback_modal","hasUi":false}')
  end
end

function showSelection(branches)
  if type(branches) ~= 'table' or #branches < 2 then
    return
  end
  currentBranches = { tonumber(branches[1]), tonumber(branches[2]) }
  selectedVocId = nil
  activeTab = 'compare'
  isConfirmMode = false

  if not ensureWindowCreated() then
    sendFallbackModalRequest()
    return
  end

  local okRender, renderErr = pcall(function()
    local infoA = CLASS_CATALOG[currentBranches[1]]
    local infoB = CLASS_CATALOG[currentBranches[2]]
    local baseName = infoA and infoA.parentName or 'Vocação Base'

    local topBar = spWindow:getChildById('topInfoBar')
    topBar:getChildById('statusLabel'):setText('Ascensão Disponível: ' .. baseName .. ' (Nv. 400+)')

    local tabBar = spWindow:getChildById('tabBar')
    tabBar:getChildById('tabClassABtn'):setText('Ficha: ' .. (infoA and infoA.name or 'Opção A'))
    tabBar:getChildById('tabClassBBtn'):setText('Ficha: ' .. (infoB and infoB.name or 'Opção B'))

    local panelCompare = spWindow:getChildById('tabContent'):getChildById('panelCompare')
    populateCompareCard(panelCompare:getChildById('leftCard'), currentBranches[1], 'classA')
    populateCompareCard(panelCompare:getChildById('rightCard'), currentBranches[2], 'classB')

    updateModeVisibility()

    spWindow:show()
    spWindow:raise()
    spWindow:focus()
  end)

  if not okRender then
    logSuperPromoError('Error rendering selection window: ' .. tostring(renderErr))
    hide()
    sendFallbackModalRequest()
  end
end

function hide()
  selectedVocId = nil
  isConfirmMode = false
  if spWindow then
    spWindow:hide()
  end
end

local function getSpellsLib()
  if Spells and (Spells.registerSuperPromoListener or Spells.requestSuperPromoSync) then
    return Spells
  end
  if modules and modules.gamelib and modules.gamelib.Spells then
    return modules.gamelib.Spells
  end
  return nil
end

_spHandshakeDone = false

function sendHandshake()
  if not g_game or not g_game.isOnline() then
    return
  end
  if _spHandshakeDone then
    return
  end
  local ready = ensureWindowCreated()
  local pg = g_game.getProtocolGame()
  if pg and pg.sendExtendedOpcode then
    local ok = pcall(function()
      pg:sendExtendedOpcode(OPCODE_SUPER_PROMO, '{"action":"sync","hasUi":' .. (ready and 'true' or 'false') .. '}')
    end)
    if ok then
      _spHandshakeDone = true
    end
  end
end

function onSuperPromoEvent(state, data)
  if type(data) ~= 'table' then
    return
  end
  if data.action == 'open_selection' and type(data.branches) == 'table' then
    ensureWindowCreated()
    showSelection(data.branches)
  elseif data.action == 'sync' and tonumber(data.superId) and tonumber(data.superId) > 0 then
    hide()
  end
end

local _spGameEventsConnected = false

local function registerPromoListener()
  local sp = getSpellsLib()
  if sp and sp.registerSuperPromoListener then
    sp.registerSuperPromoListener('game_superpromotion', onSuperPromoEvent)
    return true
  end
  return false
end

function init()
  ensureWindowCreated()
  registerPromoListener()
  if g_game and not _spGameEventsConnected then
    _spGameEventsConnected = true
    connect(g_game, {
      onGameStart = function()
        ensureWindowCreated()
        registerPromoListener()
        _spHandshakeDone = false
        scheduleEvent(sendHandshake, 1000)
      end,
      onGameEnd = function()
        _spHandshakeDone = true
        hide()
      end
    })
  end
  if g_game and g_game.isOnline() then
    sendHandshake()
  end
end

function terminate()
  hide()
  if spWindow then
    spWindow:destroy()
    spWindow = nil
  end
end
