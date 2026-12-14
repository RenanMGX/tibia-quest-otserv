local OPCODE_SUPER_PROMO = 54

local spWindow = nil
local pendingVocId = nil
local currentBranches = nil

local CLASS_CATALOG = {
  [11] = {
    id = 11,
    name = 'Inferno Sorcerer',
    parentName = 'Master Sorcerer',
    archetype = 'Piromante Explosivo',
    accent = '#e65822',
    image = '/images/superpromotion/class_11',
    gains = 'HP +10/lvl | Mana +35/lvl | Cap +10/lvl\nAtkSpeed 1550ms | Magic 1.25x',
    summary = 'Mestre do fogo e energia em rajadas explosivas. Ideal para bursts altíssimos em hunts e PvP.',
    passive = 'Passiva Inata: +8% de dano mágico Fire/Energy e chance de combustão arcana.',
    spell1Title = 'exevo max flam - Infernal Cataclysm (Lvl 400 | 1100 Mana)',
    spell1Desc = 'Explosão massiva de fogo em grande área com dano crítico incendiário.',
    spell2Title = 'utamo gran flam - Pyre Overdrive (Lvl 420 | 320 Mana)',
    spell2Desc = 'Sobrecarga arcana: +20 Magic Level, +10% Crit e regeneração de mana por 12s.'
  },
  [12] = {
    id = 12,
    name = 'Void Sorcerer',
    parentName = 'Master Sorcerer',
    archetype = 'Arcanista Sombrio',
    accent = '#9e48e8',
    image = '/images/superpromotion/class_12',
    gains = 'HP +11/lvl | Mana +34/lvl | Cap +11/lvl\nAtkSpeed 1500ms | Magic 1.22x | Def 1.08x',
    summary = 'Especialista em dano Death/Energy, drenagem constante de mana e escudo sombrio de sobrevivência.',
    passive = 'Passiva Inata: +6% Mana Leech em acertos mágicos e -8% dano recebido por Death/Energy.',
    spell1Title = 'exevo max mort - Abyssal Singularity (Lvl 400 | 980 Mana)',
    spell1Desc = 'Vórtice do vazio em área que causa dano Death elevado e drena mana.',
    spell2Title = 'utamo gran vita - Aegis of the Void (Lvl 420 | 350 Mana)',
    spell2Desc = 'Barreira sombria: reduz 22% do dano sofrido e restaura mana ao ser atacado.'
  },
  [13] = {
    id = 13,
    name = 'Terra Druid',
    parentName = 'Elder Druid',
    archetype = 'Guardião Vital',
    accent = '#2eaf56',
    image = '/images/superpromotion/class_13',
    gains = 'HP +11/lvl | Mana +34/lvl | Cap +12/lvl\nAtkSpeed 1550ms | Magic 1.20x | Def 1.08x',
    summary = 'Curandeiro supremo de grupo e controlador da natureza, unindo cura massiva e dano Earth.',
    passive = 'Passiva Inata: +12% de eficiência em todas as magias de cura e +10% vida máxima.',
    spell1Title = 'exura max sio - Sanctuary Bloom (Lvl 400 | 450 Mana)',
    spell1Desc = 'Cura intensa em área para aliados, removendo veneno/paralisia com pulso vital.',
    spell2Title = 'exevo max tera - Verdant Tempest (Lvl 420 | 950 Mana)',
    spell2Desc = 'Tempestade de terra que causa dano alto, reduz velocidade de inimigos e regenera aliados.'
  },
  [14] = {
    id = 14,
    name = 'Frost Druid',
    parentName = 'Elder Druid',
    archetype = 'Soberano Criogênico',
    accent = '#2db6e6',
    image = '/images/superpromotion/class_14',
    gains = 'HP +10/lvl | Mana +35/lvl | Cap +10/lvl\nAtkSpeed 1500ms | Magic 1.26x',
    summary = 'Mago ofensivo de gelo puro com altíssimo DPS em área, controle glacial e mobilidade superior.',
    passive = 'Passiva Inata: +10% dano Ice e efeito de lentidão glacial cumulativa nos alvos.',
    spell1Title = 'exevo max frigo - Glacial Shatter (Lvl 400 | 1080 Mana)',
    spell1Desc = 'Ruptura glacial devastadora em área grande com multiplicador elevado de Ice.',
    spell2Title = 'utani gran frigo - Permafrost Surge (Lvl 420 | 260 Mana)',
    spell2Desc = 'Impulso criogênico: aumenta fortemente a velocidade, +15 Magic Level e dano Ice por 10s.'
  },
  [15] = {
    id = 15,
    name = 'Holy Paladin',
    parentName = 'Royal Paladin',
    archetype = 'Atirador Sagrado',
    accent = '#ebc33a',
    image = '/images/superpromotion/class_15',
    gains = 'HP +12/lvl | Mana +18/lvl | Cap +22/lvl\nAtkSpeed 1250ms | Dist 1.28x',
    summary = 'Arqueiro de precisão letal à distância, cadência veloz, críticos altos e rajadas sagradas.',
    passive = 'Passiva Inata: +10% distância crítica e +8% dano adicional Holy nos disparos.',
    spell1Title = 'exevo max san - Judgement Volley (Lvl 400 | 520 Mana)',
    spell1Desc = 'Chuva sagrada em área combinando dano Holy + Physical em múltiplos alvos.',
    spell2Title = 'utito gran san - Radiant Focus (Lvl 420 | 320 Mana)',
    spell2Desc = 'Foco divino: +25% Distance Skill, +12% Crit Chance e +15% Crit Damage por 12s.'
  },
  [16] = {
    id = 16,
    name = 'Iron Paladin',
    parentName = 'Royal Paladin',
    archetype = 'Sentinela Blindada',
    accent = '#ba7e4e',
    image = '/images/superpromotion/class_16',
    gains = 'HP +14/lvl | Mana +17/lvl | Cap +26/lvl\nAtkSpeed 1380ms | Def 1.18x',
    summary = 'Paladino off-tank projetado para segurar boxes pesadas com mitigação natural e cura em combate.',
    passive = 'Passiva Inata: -8% de todo dano recebido e +8% de potência em curas próprias.',
    spell1Title = 'exura max san - Aegis Benediction (Lvl 400 | 320 Mana)',
    spell1Desc = 'Cura poderosa de HP + 120 de Mana + remove sangramento/paralisia e reduz dano por 5s.',
    spell2Title = 'exori max con - Sanctified Spearstorm (Lvl 420 | 220 Mana)',
    spell2Desc = 'Arremesso duplo Physical + Holy à distância com cura instantânea garantida no impacto.'
  },
  [17] = {
    id = 17,
    name = 'Blood Knight',
    parentName = 'Elite Knight',
    archetype = 'Brutamontes de Execução',
    accent = '#d73838',
    image = '/images/superpromotion/class_17',
    gains = 'HP +18/lvl | Mana +8/lvl | Cap +28/lvl\nAtkSpeed 1280ms | Melee 1.28x',
    summary = 'Cavaleiro de dano físico avassalador, golpes rápidos em área e bônus de execução em alvos feridos.',
    passive = 'Passiva Inata: +12% de dano bônus contra inimigos abaixo de 40% de HP (Execução).',
    spell1Title = 'exori max - Cataclysmic Cleave (Lvl 400 | 380 Mana)',
    spell1Desc = 'Golpe giratório 2x2 devastador com multiplicador alto de arma/skill e sangramento.',
    spell2Title = 'utito gran tempo - Warlord Frenzy (Lvl 420 | 340 Mana)',
    spell2Desc = 'Frenesi: +30% Melee Skill, +10% Crit (+20% Crit Dmg) e +6% Life Leech sem zerar defesa.'
  },
  [18] = {
    id = 18,
    name = 'Templar Knight',
    parentName = 'Elite Knight',
    archetype = 'Muralha Sagrada',
    accent = '#d4a834',
    image = '/images/superpromotion/class_18',
    gains = 'HP +22/lvl | Mana +9/lvl | Cap +32/lvl\nAtkSpeed 1420ms | Def 1.32x',
    summary = 'Tanque supremo de grupo com vida massiva, provocação em área, escudo sagrado e contra-ataque.',
    passive = 'Passiva Inata: -12% de dano físico/mágico sofrido e reflexão passiva ao defender.',
    spell1Title = 'exeta gran res - Iron Bastion (Lvl 400 | 240 Mana)',
    spell1Desc = 'Provocação ampliada (3x3), reduz dano recebido em 20% e concede escudo sagrado por 6s.',
    spell2Title = 'exori max shield - Sovereign Retribution (Lvl 420 | 320 Mana)',
    spell2Desc = 'Impacto de escudo (Shielding + Melee) que escala com sua defesa e causa dano Holy + Physical.'
  }
}

local function sendHandshake()
  if not g_game or not g_game.isOnline() then
    return
  end
  local pg = g_game.getProtocolGame()
  if pg and pg.sendExtendedOpcode then
    pg:sendExtendedOpcode(OPCODE_SUPER_PROMO, '{"action":"sync","hasUi":true}')
  end
end

local function populateCard(cardWidget, vocId)
  if not cardWidget then return end
  local info = CLASS_CATALOG[vocId]
  if not info then return end

  cardWidget:setBorderColor(info.accent)
  cardWidget:getChildById('headerRow'):getChildById('classImage'):setImageSource(info.image)
  local metaCol = cardWidget:getChildById('headerRow'):getChildById('metaCol')
  metaCol:getChildById('className'):setText(info.name)
  metaCol:getChildById('classArchetype'):setText('[' .. info.archetype .. ']')
  metaCol:getChildById('classGains'):setText(info.gains)

  cardWidget:getChildById('classSummary'):setText(info.summary)
  cardWidget:getChildById('passiveBox'):getChildById('classPassive'):setText(info.passive)

  local sb = cardWidget:getChildById('spellsBox')
  sb:getChildById('spell1Title'):setText(info.spell1Title)
  sb:getChildById('spell1Desc'):setText(info.spell1Desc)
  sb:getChildById('spell2Title'):setText(info.spell2Title)
  sb:getChildById('spell2Desc'):setText(info.spell2Desc)

  local btn = cardWidget:getChildById('chooseBtn')
  btn.onClick = function()
    showConfirmStep(vocId)
  end
end

function showConfirmStep(vocId)
  if not spWindow then return end
  local info = CLASS_CATALOG[vocId]
  if not info then return end
  pendingVocId = vocId

  spWindow:getChildById('selectPanel'):setVisible(false)
  local confirmPanel = spWindow:getChildById('confirmPanel')
  confirmPanel:setVisible(true)

  local card = confirmPanel:getChildById('confirmCard')
  card:setBorderColor(info.accent)
  card:getChildById('confirmImage'):setImageSource(info.image)

  local meta = card:getChildById('confirmMeta')
  meta:getChildById('confirmName'):setText(info.name .. ' (' .. info.parentName .. ')')
  meta:getChildById('confirmArchetype'):setText('Arquétipo: ' .. info.archetype)
  meta:getChildById('confirmSummary'):setText(info.summary)

  local details = table.concat({
    'Atributos & Escala: ' .. info.gains:gsub('\n', ' | '),
    '',
    info.passive,
    '',
    'Magia 1: ' .. info.spell1Title,
    '  -> ' .. info.spell1Desc,
    'Magia 2: ' .. info.spell2Title,
    '  -> ' .. info.spell2Desc
  }, '\n')
  card:getChildById('confirmDetailsBox'):getChildById('confirmDetails'):setText(details)
end

function backToSelection()
  if not spWindow then return end
  pendingVocId = nil
  spWindow:getChildById('confirmPanel'):setVisible(false)
  spWindow:getChildById('selectPanel'):setVisible(true)
end

function confirmSelection()
  if not pendingVocId or not g_game or not g_game.isOnline() then
    return
  end
  local pg = g_game.getProtocolGame()
  if pg and pg.sendExtendedOpcode then
    pg:sendExtendedOpcode(OPCODE_SUPER_PROMO, string.format('{"action":"choose","vocId":%d,"hasUi":true}', pendingVocId))
  end
  hide()
end

function showSelection(branches)
  if type(branches) ~= 'table' or #branches < 2 then
    return
  end
  currentBranches = branches
  pendingVocId = nil

  if not spWindow then
    spWindow = g_ui.displayUI('superpromotion')
  end
  spWindow:getChildById('confirmPanel'):setVisible(false)
  local selectPanel = spWindow:getChildById('selectPanel')
  selectPanel:setVisible(true)

  local cardsPanel = selectPanel:getChildById('cardsPanel')
  populateCard(cardsPanel:getChildById('leftCard'), tonumber(branches[1]))
  populateCard(cardsPanel:getChildById('rightCard'), tonumber(branches[2]))

  spWindow:show()
  spWindow:raise()
  spWindow:focus()
end

function hide()
  pendingVocId = nil
  if spWindow then
    spWindow:hide()
  end
end

local function onSuperPromoEvent(state, data)
  if type(data) ~= 'table' then
    return
  end
  if data.action == 'open_selection' and type(data.branches) == 'table' then
    showSelection(data.branches)
  elseif data.action == 'sync' and tonumber(data.superId) and tonumber(data.superId) > 0 then
    hide()
  end
end

function init()
  if Spells and Spells.registerSuperPromoListener then
    Spells.registerSuperPromoListener('game_superpromotion', onSuperPromoEvent)
  end
  connect(g_game, {
    onGameStart = function()
      scheduleEvent(sendHandshake, 150)
      scheduleEvent(sendHandshake, 600)
    end,
    onGameEnd = function()
      hide()
    end
  })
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
