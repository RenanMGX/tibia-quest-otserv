local OPCODE_SUPER_PROMO = 54

local spWindow = nil
local currentBranches = nil
local selectedVocId = nil
local activeTab = 'compare'
local isConfirmMode = false

local PT_SPELL_DESCS = {
  ['Ignis Lance'] = 'Lanca de fogo em linha (3 tiles) que aplica Queimadura e +1 Calor Arcano.',
  ['Infernal Cataclysm'] = 'Explosao 3x3 de Fogo (+4% dano por carga de Calor) + Queimadura.',
  ['Solar Overdrive'] = 'Postura 10s: +9 ML, +7% Crit, +12% Crit Dmg, dobra Calor (-8% def fisica).',
  ['Cinder Meteor'] = 'Meteoro 2x2 no alvo criando Campo de Brasas pulsante por 3s.',
  ['Thermal Rupture'] = 'Consome todo Calor Arcano e explode queimaduras em area 3x3.',
  ['Supernova Apocalypse'] = 'Cataclismo solar 5x5 em dupla onda incandescente.',
  ['Rift Bolt'] = 'Projetil Death+Energy que aplica Selo Entropico e restaura mana.',
  ['Abyssal Singularity'] = 'Vortice 3x3 que atrai monstros ao centro e aplica Selo Entropico.',
  ['Aegis of the Void'] = 'Postura 10s: -15% dano sofrido, +7% Mana Leech, Speed e Barreira.',
  ['Entropic Collapse'] = 'Feixe 7-tile Energy que detona Selos Entropicos e recupera mana.',
  ['Soul Devourer'] = 'Implosao 2x2 drenando ate 5 alvos para restaurar Mana e HP.',
  ['Cosmic Eclipse'] = 'Eclipse 5x5: implosao Death com -35% slow seguida de choque Energy.',
  ['Thorn Pierce'] = 'Espinho Earth + veneno escalado por ML que cura o druida.',
  ['Sanctuary Bloom'] = 'Cura 3x3 que limpa todos os debuffs e aplica regeneracao (5s).',
  ['Bramble Wave'] = 'Onda frontal de espinhos aplicando -45% slow em monstros.',
  ['Grove Totem'] = 'Invoca Broto de Gaia (6s) pulsando cura 3x3 e dano Earth em monstros.',
  ['Barkskin Aegis'] = 'Postura 10s: +7 ML, +450 HP, +12% Cura, +10% Earth e Barreira.',
  ['Gaia Wrath'] = 'Erupcao 3x3 Earth que explode venenos ativos e cura 8% Max HP.',
  ['Worldtree Cataclysm'] = 'Cataclismo 5x5 Earth + veneno e onda de cura em aliados.',
  ['Cryo Lance'] = 'Lanca rapida Ice que aplica Cristalizacao (5s) e -30% slow.',
  ['Glacial Cone'] = 'Cone amplo congelante que cristaliza alvos (-45% slow).',
  ['Permafrost Surge'] = 'Postura 10s: +8 ML, +6% Crit, +10% Crit Dmg, +85 Speed e dispel.',
  ['Glacial Shatter'] = 'Explosao 3x3 que estilhaca alvos Cristalizados em ondas 2x2.',
  ['Rime Cascade'] = 'Feixe glacial 7-tile que cristaliza e desacelera (-35% slow).',
  ['Absolute Borealis'] = 'Nevasca 5x5 dupla que congela (-50% slow) e estilhaca marcas.',
  ['Seraphic Arrow'] = 'Flecha Physical+Holy que aplica +1 Selo Serafico (max 3).',
  ['Judgement Volley'] = 'Saraivada 3x3 Holy que detona Selos Seraficos e cura leve.',
  ['Radiant Focus'] = 'Postura 10s: +16% Dist, +8% Crit, +12% Crit Dmg, Speed (-15% Shield).',
  ['Luminous Cascade'] = 'Onda direcional sagrada que fere inimigos e cura o paladino.',
  ['Divine Lance'] = 'Lanca de luz range 6 que ignora armor e detona Selos Seraficos.',
  ['Heaven Decree'] = 'Decreto 5x5 sagrado que consome Selos e cura aliados proximos.',
  ['Aegis Benediction'] = 'Cura forte + 100 mana, limpa debuffs, Barreira e +1 Bastiao.',
  ['Sanctified Spearstorm'] = 'Lanca Physical+Holy com cura no impacto e +1 Carga de Bastiao.',
  ['Sanctified Guard'] = 'Onda 2x2 de resgate que provoca monstros (Exeta) e +150 mana.',
  ['Ironwarden Stance'] = 'Postura 8s: +12% Dist, +25% Shield, +500 HP, -16% dano, +6% Reflect.',
  ['Bulwark Cannon'] = 'Feixe 5-tile (Dist+Shield) que consome Bastiao (+10%/carga).',
  ['Colossus Judgement'] = 'Impacto sismico 3x3 com -35% slow, Warden Ward e Barreira.',
  ['Hemorrhage Strike'] = 'Golpe 1x1 com arma aplicando sangramento escalado por Level.',
  ['Cataclysmic Cleave'] = 'Giro 2x2 sacrificando 5% HP para estourar sangramentos/feridos.',
  ['Bloodlust Ascendant'] = 'Postura 8s: +28% Melee, +8% Crit, +14% Crit Dmg, +6% Leech (+12% dano sofrido).',
  ['Savage Leap'] = 'Investida frontal esmagadora concedendo +45 Speed por 3s.',
  ['Carnage Apocalypse'] = 'Corte 3x3 duplo sacrificando 8% HP com drenagem limitada por cast.',
  ['Aegis Bash'] = 'Escudada Physical+Holy por Shielding que forca aggro 1x1.',
  ['Templar Decree'] = 'Onda 3x3 sagrada (Shield+Melee) provocando monstros e -30% slow.',
  ['Radiant Citadel'] = 'Postura 8s: +30% Shield, +650 HP, -16% dano, aura 3x3 (-15% dano causado).',
  ['Consecrated Recovery'] = 'Cura emergencial por Max HP + limpeza de Bleed/Poison/Paralyze/Curse.',
  ['Justiciar Hammer'] = 'Onda frontal Physical+Holy que cura aliados proximos.',
  ['Sovereign Crusade'] = 'Domo 3x3 sagrado com taunt, aura de Barreira e 5s Bastion Ward.',
}

local CLASS_CATALOG = {
  [11] = {
    id = 11,
    name = 'Inferno Sorcerer',
    parentName = 'Master Sorcerer',
    archetype = 'Piromante da Forja Solar',
    accent = '#e65822',
    image = '/images/superpromotion/class_11',
    gains = 'HP +7 | Mana +35 | Cap +12/lvl\nAtkSpeed 1380ms | Speed 240 | Def 1.04x',
    summary = 'Acumula Calor Arcano (0-5) com magias de Fogo e explode queimaduras com Thermal Rupture.',
    passive = 'Passiva Inata: +7% Fire, +3% Energy e +6% dano bônus contra alvos incendiados.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    bars = { offense = 95, defense = 50, mobility = 74, utility = 66 }
  },
  [12] = {
    id = 12,
    name = 'Void Sorcerer',
    parentName = 'Master Sorcerer',
    archetype = 'Tecelão do Vazio',
    accent = '#9e48e8',
    image = '/images/superpromotion/class_12',
    gains = 'HP +9 | Mana +34 | Cap +12/lvl\nAtkSpeed 1400ms | Speed 235 | Def 1.10x',
    summary = 'Atrai monstros ao centro de singularidades, aplica Selos Entrópicos e fortalece Mana Shield.',
    passive = 'Passiva Inata: +6% Death, +4% Energy, +3% Sifão de Mana e +12% efic. Mana Shield.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    bars = { offense = 84, defense = 78, mobility = 76, utility = 88 }
  },
  [13] = {
    id = 13,
    name = 'Terra Druid',
    parentName = 'Elder Druid',
    archetype = 'Guardião Simbiótico',
    accent = '#2eaf56',
    image = '/images/superpromotion/class_13',
    gains = 'HP +9 | Mana +34 | Cap +13/lvl\nAtkSpeed 1420ms | Speed 235 | Def 1.12x',
    summary = 'Invoca Broto de Gaia pulsante em área, purifica debuffs e escala venenos naturais por ML.',
    passive = 'Passiva Inata: +12% potência em Curas, +8% Earth e +15% dano em DoTs.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    bars = { offense = 74, defense = 78, mobility = 66, utility = 98 }
  },
  [14] = {
    id = 14,
    name = 'Frost Druid',
    parentName = 'Elder Druid',
    archetype = 'Soberano Criogênico',
    accent = '#2db6e6',
    image = '/images/superpromotion/class_14',
    gains = 'HP +7 | Mana +35 | Cap +12/lvl\nAtkSpeed 1360ms | Speed 245 | Def 1.05x',
    summary = 'Aplica Cristalização glacial e estilhaça inimigos congelados em cadeia (sem cura de grupo).',
    passive = 'Passiva Inata: +8% Dano Ice, +10 Speed base e +7% dano contra alvos lentos.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    bars = { offense = 92, defense = 56, mobility = 92, utility = 72 }
  },
  [15] = {
    id = 15,
    name = 'Holy Paladin',
    parentName = 'Royal Paladin',
    archetype = 'Atirador Seráfico',
    accent = '#ebc33a',
    image = '/images/superpromotion/class_15',
    gains = 'HP +12 | Mana +19 | Cap +24/lvl\nAtkSpeed 1320ms | Speed 245 | Dist 1.22x',
    summary = 'Acumula até 3 Selos Seráficos à distância e detona em dano Holy que ignora armadura.',
    passive = 'Passiva Inata: +7% proc Holy em disparos físicos e +5% dano em magias Holy.',
    potions = 'Poções: Ascended Spirit Draught (400+) & Sovereign Elixir (450+).',
    bars = { offense = 92, defense = 60, mobility = 88, utility = 74 }
  },
  [16] = {
    id = 16,
    name = 'Iron Paladin',
    parentName = 'Royal Paladin',
    archetype = 'Sentinela do Bastião',
    accent = '#ba7e4e',
    image = '/images/superpromotion/class_16',
    gains = 'HP +14 | Mana +17 | Cap +26/lvl\nAtkSpeed 1380ms | Dist 1.15x | Def 1.18x',
    summary = 'Off-tank de box que gera Cargas de Bastião e Barreira Rúnica para disparar o Canhão.',
    passive = 'Passiva Inata: -8% de dano recebido e +10% potência em curas próprias.',
    potions = 'Poções: Ascended Spirit Draught (400+) & Sovereign Elixir (450+).',
    bars = { offense = 74, defense = 88, mobility = 66, utility = 84 }
  },
  [17] = {
    id = 17,
    name = 'Blood Knight',
    parentName = 'Elite Knight',
    archetype = 'Carrasco Carmesim',
    accent = '#d73838',
    image = '/images/superpromotion/class_17',
    gains = 'HP +18 | Mana +8 | Cap +28/lvl\nAtkSpeed 1290ms | Speed 240 | Melee 1.25x',
    summary = 'Sacrifica % do HP atual em golpes de risco para estourar sangramentos e executar feridos.',
    passive = 'Passiva Inata: +10% Execução (<40% HP) e +4% Life Leech físico natural.',
    potions = 'Poções: Ascended Crimson Elixir (400+) & Sovereign Elixir (450+).',
    bars = { offense = 94, defense = 62, mobility = 82, utility = 58 }
  },
  [18] = {
    id = 18,
    name = 'Templar Knight',
    parentName = 'Elite Knight',
    archetype = 'Muralha da Cruzada',
    accent = '#d4a834',
    image = '/images/superpromotion/class_18',
    gains = 'HP +21 | Mana +8 | Cap +30/lvl\nAtkSpeed 1380ms | Def 1.25x | Armor 1.14x',
    summary = 'Âncora de grupo com taunt 3x3, aura protetora de barreira para aliados e golpes de escudo.',
    passive = 'Passiva Inata: -10% de todo dano sofrido e +5% Reflexão Sagrada corpo-a-corpo.',
    potions = 'Poções: Ascended Crimson Elixir (400+) & Sovereign Elixir (450+).',
    bars = { offense = 66, defense = 96, mobility = 60, utility = 90 }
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
