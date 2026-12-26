local OPCODE_SUPER_PROMO = 54

local spWindow = nil
local currentBranches = nil
local selectedVocId = nil
local activeTab = 'compare'
local isConfirmMode = false

local PT_SPELL_DESCS = {
  ['Ignis Lance'] = 'Lança solar em linha (4 tiles) aplicando Queimadura e +1 Calor Arcano.',
  ['Blazing Tether'] = 'Elo de Plasma Fogo+Energy que gera +1-2 Calor e converte contra imunes.',
  ['Infernal Cataclysm'] = 'Explosão 3x3 de Fogo (+5% por Calor Arcano) + Queimadura Solar.',
  ['Solar Overdrive'] = 'Postura 12s: +9 ML, +8% Crit, +12% Crit Dmg, 2x Calor Arcano (-8% def).',
  ['Cinder Meteor'] = 'Meteoro 2x2 no alvo criando Campo de Brasas pulsante por 3s.',
  ['Thermal Rupture'] = 'Consome Calor Arcano (0-5), detona plasma em 3x3 e aplica Escaldar.',
  ['Supernova Apocalypse'] = 'Cataclismo solar 5x5 em dupla onda (Fire + descarga Energy 3x3).',
  ['Rift Bolt'] = 'Projétil Death+Energy que aplica Selo Entrópico, Ressonância e recupera mana.',
  ['Void Step'] = 'Salto dimensional que libera pulso Energy (-25% slow) + Haste.',
  ['Abyssal Singularity'] = 'Vórtice 3x3 que puxa monstros ao centro e aplica Selos Entrópicos.',
  ['Aegis of the Void'] = 'Postura 12s: -15% dano sofrido, +7% Mana Leech, Speed e Barreira.',
  ['Entropic Collapse'] = 'Feixe 7-tile Energy que detona Selos Entrópicos e restaura mana.',
  ['Soul Devourer'] = 'Implosão 2x2 drenando até 5 alvos para restaurar Mana e HP.',
  ['Cosmic Eclipse'] = 'Eclipse 5x5: implosão Death (-35% slow) seguida de choque Energy.',
  ['Thorn Pierce'] = 'Espinhos Earth + Esporos Corrosivos (perfura imunes) e autocura.',
  ['Sanctuary Bloom'] = 'Cura 3x3 em grupo que purifica debuffs e regenera por 6s.',
  ['Bramble Wave'] = 'Onda frontal de espinhos com -45% slow em monstros e Esporos.',
  ['Grove Totem'] = 'Invoca Broto de Gaia (8s) pulsando cura 3x3, limpeza e dano em monstros.',
  ['Barkskin Aegis'] = 'Postura 12s: +7 ML, +500 HP, +12% Cura, +10% Earth, regen e Barreira.',
  ['Gaia Wrath'] = 'Erupção 3x3 Earth que explode venenos/esporos e cura 8% Max HP.',
  ['Worldtree Cataclysm'] = 'Cataclismo 5x5 Earth + veneno, Esporos e grande onda de cura aliada.',
  ['Cryo Lance'] = 'Lança gélida que acumula Cristalização (estoura ao 3º acúmulo) e -30% slow.',
  ['Permafrost Mirror'] = 'Espelho Permafrost (5s): -25% dano sofrido, Barreira e frio reativo em atacantes.',
  ['Glacial Cone'] = 'Cone amplo congelante aplicando Cristalização e -45% slow.',
  ['Permafrost Surge'] = 'Postura 12s: +8 ML, +6% Crit, +10% Crit Dmg, +85 Speed e limpa fogo.',
  ['Glacial Shatter'] = 'Explosão 3x3 que estilhaça Cristalizados em ondas Físicas (+70 mana).',
  ['Rime Cascade'] = 'Feixe glacial 7-tile aplicando Cristalização e -35% slow.',
  ['Absolute Borealis'] = 'Nevasca 5x5 dupla (-50% slow) com Estilhaço Cinético 3x3.',
  ['Seraphic Arrow'] = 'Flecha híbrida (Dist+Arma+ML) que aplica +1 Selo Seráfico (máx 3).',
  ['Judgement Volley'] = 'Saraivada 3x3 Holy (Dist+Arma+ML) que detona Selos Seráficos e cura.',
  ['Celestial Quiver'] = 'Aljava Celestial: repõe munição (ou +75 mana) e dá +8% Pen. Armadura e +6% Crit.',
  ['Radiant Focus'] = 'Postura 10s: +16% Dist, +8% Crit, +14% Crit Dmg, Speed (-15% Shield).',
  ['Luminous Cascade'] = 'Onda direcional sagrada que aplica Selos Seráficos e cura o paladino.',
  ['Divine Lance'] = 'Lança de luz range 6 (Dist+Arma+ML) que detona Selos Seráficos.',
  ['Heaven Decree'] = 'Decreto 5x5 sagrado que consome Selos e cura aliados próximos.',
  ['Aegis Benediction'] = 'Cura forte + 100 mana, limpa debuffs, Barreira 6% e +1 Bastião (máx 4).',
  ['Sanctified Spearstorm'] = 'Lança adaptativa Physical+Holy com autocura e +1 Carga de Bastião (máx 4).',
  ['Sanctified Guard'] = 'Puxa inimigos à box 2x2, provoca (Exeta), +140 mana e +1 Bastião.',
  ['Ironwarden Stance'] = 'Postura 9s: +12% Dist, +28% Shield, +600 HP, Barreira 9% e +1 Bastião.',
  ['Bulwark Cannon'] = 'Feixe 5-tile (Dist+Shield) que consome Bastião (+12%/carga, até +48%).',
  ['Colossus Judgement'] = 'Impacto sísmico 3x3 (-35% slow), Barreira 9%, Warden Ward e +1 Bastião.',
  ['Hemorrhage Strike'] = 'Golpe brutal 1x1 que aplica sangramento escalado por Melee+Level.',
  ['Cataclysmic Cleave'] = 'Giro 2x2 sacrificando 4% HP para estourar sangramentos e feridos (<=40% HP).',
  ['Blood Chains'] = 'Correntes de Sangue: puxa alvos à distância para o melee, provoca e sangra.',
  ['Bloodlust Ascendant'] = 'Postura 9s: +26% Melee, +8% Crit, +5% Leech (risco: +10% dano sofrido).',
  ['Savage Leap'] = 'Investida frontal esmagadora com +55 Speed por 3,5s.',
  ['Carnage Apocalypse'] = 'Corte 3x3 duplo sacrificando 7% HP com drenagem limitada (máx 420 HP).',
  ['Aegis Bash'] = 'Escudada Física+Holy que provoca 1x1 e gera +1 Fervor Templário (máx 5).',
  ['Templar Decree'] = 'Onda 3x3 sagrada que puxa e provoca monstros (-30% slow) e gera +1 Fervor.',
  ['Radiant Citadel'] = 'Postura 9s: +30% Shield, +650 HP, aura 3x3 de Barreira aliada e +1 Fervor.',
  ['Consecrated Recovery'] = 'Cura emergencial com teto seguro de HP + limpeza de debuffs.',
  ['Justiciar Hammer'] = 'Onda frontal que consome Fervor em dano Holy extra, aplica -35% slow e cura aliados.',
  ['Sovereign Crusade'] = 'Domo 3x3 duplo com taunt, aura de Barreira em grupo, 5s Ward e +1 Fervor.',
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
    summary = 'Acumula Calor Arcano (0-5) com magias solares e rompe imunidades a Fogo via Plasma Solar (+Escaldar).',
    passive = 'Passiva Inata: +8% Fire, +4% Energy, Elo de Plasma (Fire+Energy) e Plasma Solar anti-imunes.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Sua chama solar superaquece relíquias clássicas compatíveis, extraindo poder ígneo, crítico e calor arcano adormecidos.',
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
    summary = 'Dualidade Death/Energy (Ressonância), Salto Dimensional e conversão automática contra monstros imunes.',
    passive = 'Passiva Inata: +7% Death, +5% Energy, Oscilação Death<->Energy (+6% dano / 2,5% mana) e Mana Shield +12%.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Afinado às fendas entre Death e Energy, extrai sifão, defesa de mana e ressonância sombria de equipamentos antigos.',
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
    summary = 'Esporos Corrosivos que perfuram imunes a Terra, Broto de Gaia (8s) e cura de grupo suprema.',
    passive = 'Passiva Inata: +12% Curas, +8% Earth, +15% DoTs e Esporos Corrosivos contra monstros imunes.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Pela simbiose com Gaia, desperta a seiva primordial de relíquias antigas, extraindo vigor, cura e esporos corrosivos.',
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
    summary = 'Cristalização (1-3) com Estilhaço Cinético (rompe imunes a Gelo), barreira reativa e lentidão letal.',
    passive = 'Passiva Inata: +8% Ice, +10 Speed, +7% dano vs lentos e Estilhaço Cinético ao 3º acúmulo.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Cristaliza a têmpera latente de equipamentos clássicos sob frio absoluto, extraindo velocidade e impacto glacial.',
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
    summary = 'Escala híbrida real (Dist+Arma+ML), Selos Seráficos (1-3) e Aljava Celestial com penetração de armadura.',
    passive = 'Passiva Inata: +8% proc Holy físico, +6% dano Holy e Luz Cauterizante (+5% Dano vs alvos com Selo).',
    potions = 'Poções: Ascended Spirit Draught (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Com fé e precisão híbrida, extrai centelhas sagradas adormecidas em arcos, armaduras e amuletos compatíveis.',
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
    summary = 'Armamento adaptativo (Arco/Shield), Cargas de Bastião (0-4) e munição rúnica contra imunidades.',
    passive = 'Passiva Inata: -8% dano recebido, +10% autocura, puxão 2x2 e Canhão de Bastião (+48% em 4 cargas).',
    potions = 'Poções: Ascended Spirit Draught (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Sua disciplina de cerco desperta a têmpera de escudos e armas clássicas, extraindo mitigação e firmeza de bastião.',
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
    summary = 'Correntes de Sangue, sacrifício de HP com Hemorragia real e Lâmina Espectral contra imunes físicos.',
    passive = 'Passiva Inata: +10% Execução (<40% HP), +5% Life Leech físico e Hemorragia escalada por Level.',
    potions = 'Poções: Ascended Crimson Elixir (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Canaliza a fúria carmesim contra relíquias clássicas, extraindo letalidade, execução e drenagem vital seladas na forja.',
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
    summary = 'Fervor Templário (0-5) ao defender/provocar, Contragolpe Sacro, aura de Barreira e cura com teto seguro.',
    passive = 'Passiva Inata: -10% dano sofrido, +6% Reflexão Sagrada, Fervor Templário e aura protetora em grupo.',
    potions = 'Poções: Ascended Crimson Elixir (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Pelo juramento da Égide, extrai a aura protetora adormecida em armas e escudos clássicos para ampliar fervor e amparo.',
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
    feedbackLabel:setText('Compare atributos, passivas, magias e a extração de Poderes Ocultos antes de firmar seu juramento.')
    feedbackLabel:setColor('#93c5fd')
  else
    feedbackLabel:setText('Ficha detalhada: analise magias exclusivas, poções e como esta classe extrai Poderes Ocultos.')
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

  local extractionBox = panelDetail:getChildById('detailExtractionBox')
  if extractionBox and extractionBox:getChildById('detailExtraction') then
    extractionBox:getChildById('detailExtraction'):setText(info.extraction or '')
  end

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
    info.extraction or '',
    '',
    string.format('Arsenal Exclusivo Liberado (%d Magias):', #spellLines),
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
    local loreBanner = spWindow:getChildById('loreBanner')
    if loreBanner and loreBanner.setTooltip then
      loreBanner:setTooltip('Equipamentos clássicos (abaixo do Nv. 400) guardam um potencial adormecido em sua forja.\nVocações comuns usam apenas o poder superficial; somente sua Super Classe consegue despertar e extrair esses Poderes Ocultos no Look.')
    end

    local tabBar = spWindow:getChildById('tabBar')
    tabBar:getChildById('tabClassABtn'):setText('Ficha: ' .. (infoA and infoA.name or 'Opção A'))
    tabBar:getChildById('tabClassBBtn'):setText('Ficha: ' .. (infoB and infoB.name or 'Opção B'))

    local panelCompare = spWindow:getChildById('tabContent'):getChildById('panelCompare')
    populateCompareCard(panelCompare:getChildById('leftCard'), currentBranches[1], 'classA')
    populateCompareCard(panelCompare:getChildById('rightCard'), currentBranches[2], 'classB')

    updateModeVisibility()

    spWindow:show()
    spWindow:raise()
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
