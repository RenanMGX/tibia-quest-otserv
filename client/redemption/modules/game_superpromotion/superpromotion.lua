local OPCODE_SUPER_PROMO = 54

local spWindow = nil
local currentBranches = nil
local selectedVocId = nil
local activeTab = 'compare'
local isConfirmMode = false
local lastConfirmAt = 0

local PT_SPELL_DESCS = {
  -- Inferno Sorcerer (11) - Substitutions + Endgame
  ['Solar Spark'] = 'Faísca solar rápida contra fogo puro (substitui magias Energy/Ice iniciais).',
  ['Solar Scorch'] = 'Descarga solar direcionada (substitui Death/Energy Strike).',
  ['Solar Beam'] = 'Feixe de plasma solar 5-tile (substitui Energy Beam).',
  ['Magma Beam'] = 'Feixe longo 7-tile de magma concentrado (substitui Great Energy Beam).',
  ['Pyroclastic Wave'] = 'Onda piroclástica ampla de fogo (substitui Energy Wave).',
  ['Solar Flare'] = 'Clarão solar de longo alcance (substitui Lightning).',
  ['Plasma Cataclysm'] = 'Cataclismo ígneo de área média (substitui Rage of the Skies).',
  ['Ember Brand'] = 'Marca o alvo com brasa solar prolongada (substitui Curse/Electrify).',
  ['Pyre Burst'] = 'Explosão concentrada de pira em área (cobertura extra Fogo puro).',
  ['Ignis Lance'] = 'Lança solar 4-tile que aplica Queimadura e +1 Calor Arcano.',
  ['Blazing Tether'] = 'Elo Solar puro: amplia Queimadura, gera +1-2 Calor e converte contra imunes.',
  ['Infernal Cataclysm'] = 'Explosão 3x3 de Fogo (+5% por Calor Arcano) + Queimadura Solar.',
  ['Solar Overdrive'] = 'Postura 12s: +9 ML, +8% Crit, +12% Crit Dmg, 2x Calor Arcano (-8% def).',
  ['Cinder Meteor'] = 'Meteoro 2x2 no alvo criando Rastro de Brasas pulsante no chão.',
  ['Thermal Rupture'] = 'Consome Calor Arcano (0-5): detona plasma 3x3, Escaldar e Rastro de Brasas.',
  ['Supernova Apocalypse'] = 'Cataclismo solar 5x5 em dupla onda Fire pura + Rastro de Brasas.',

  -- Void Sorcerer (12) - Substitutions + Endgame
  ['Shadow Spark'] = 'Centelha sombria inicial de Death puro (substitui Flame/Energy iniciais).',
  ['Shadow Wave'] = 'Onda frontal sombria (substitui Fire Wave).',
  ['Void Beam'] = 'Feixe do Vazio 5-tile (substitui Energy Beam).',
  ['Great Void Beam'] = 'Feixe abissal 7-tile de Death (substitui Great Energy Beam).',
  ['Abyssal Wave'] = 'Onda ampla do abismo (substitui Great Fire Wave e Energy Wave).',
  ['Shadow Blast'] = 'Explosão 2x2 de sombra no alvo (cobertura de área Death).',
  ['Shadow Lash'] = 'Chicote de Death de longo alcance (substitui Lightning).',
  ['Abyssal Oblivion'] = 'Colapso 5x5 de Death puro (substitui Hells Core e Rage of the Skies).',
  ['Strong Death Strike'] = 'Golpe Death concentrado (substitui Strong Flame/Energy Strike).',
  ['Ultimate Death Strike'] = 'Finalizador Death supremo (substitui Ultimate Flame/Energy Strike).',
  ['Rift Bolt'] = 'Projétil Death puro gerando +1 Entropia, Selo Entrópico e retorno de mana.',
  ['Void Step'] = 'Salto dimensional com pulso Death (-25% slow PvP / -35% PvE), +1 Entropia e Haste.',
  ['Abyssal Singularity'] = 'Vórtice 3x3 que puxa monstros, aplica Selos e acumula Entropia.',
  ['Aegis of the Void'] = 'Postura 12s: -15% dano sofrido, +7% Mana Leech, Speed e Barreira.',
  ['Entropic Collapse'] = 'Feixe 7-tile Death que consome Entropia (até 5) para detonar Selos e mana.',
  ['Soul Devourer'] = 'Implosão 2x2 drenando até 5 alvos para restaurar Mana e HP com teto seguro.',
  ['Cosmic Eclipse'] = 'Eclipse 5x5 duplo de Death puro (-25% slow PvP / -35% PvE) + choque abissal.',

  -- Tempest Sorcerer (19) - Substitutions + Endgame
  ['Arc Strike'] = 'Descarga voltaica instantânea (substitui Flame/Death Strike).',
  ['Stormsurge Wave'] = 'Onda elétrica de alta tensão (substitui Great Fire Wave).',
  ['Static Coil'] = 'Bobina estática 5x5 de Energy puro (substitui Hells Core).',
  ['Arcana Tempest'] = 'Golpe tempestuoso concentrado (substitui Ultimate Flame Strike).',
  ['Volt Bolt'] = 'Raio de precisão que gera +1 Carga Tempestade (máx 4) e Cadeia Voltaica.',
  ['Gale Step'] = 'Arranque elétrico que libera pulso -25% slow, Haste e +1 Carga Tempestade.',
  ['Thunderstorm Vortex'] = 'Vórtice 3x3 de trovões que estaca Cargas Tempestade e atinge em área.',
  ['Static Barrier'] = 'Postura 12s: +9 ML, +80 Speed, +7% Crit Dmg, Barreira e escudo estático.',
  ['Ion Railbeam'] = 'Feixe iônico 7-tile que consome Cargas Tempestade para arcos voltaicos extras.',
  ['Arc Overload'] = 'Salta em Cadeia Voltaica por até 4 inimigos próximos e perfura imunidades.',
  ['Maelstrom Apocalypse'] = 'Maelstrom 5x5 duplo de tempestade com descarga de arco em cadeias.',

  -- Terra Druid (13) - Substitutions + Endgame
  ['Verdant Spark'] = 'Fagulha silvestre de Terra pura (substitui Chill Out / Ice inicial).',
  ['Verdant Surge'] = 'Onda direcional de raízes e terra (substitui Ice Wave).',
  ['Rootbind Wave'] = 'Onda pesada de vinhas cortantes (substitui Strong Ice Wave).',
  ['Pollen Tempest'] = 'Tempestade 5x5 de pólen e esporos (substitui Eternal Winter).',
  ['Briar Strike'] = 'Disparo concentrado de espinhos (substitui Ice/Strong Ice Strike).',
  ['Thorn Pierce'] = 'Espinhos Earth + Esporos Corrosivos (perfura imunes) e autocura.',
  ['Sanctuary Bloom'] = 'Cura 3x3 em grupo (purifica debuffs, 6s regen) e converte excesso em Refluxo.',
  ['Bramble Wave'] = 'Onda frontal de espinhos com -45% slow em monstros e Esporos.',
  ['Grove Totem'] = 'Invoca Broto de Gaia (8s) pulsando cura 3x3, limpeza e dano de área.',
  ['Barkskin Aegis'] = 'Postura 12s: +7 ML, +500 HP, +12% Cura, +10% Earth, regen e Barreira.',
  ['Gaia Wrath'] = 'Erupção 3x3 Earth consumindo Refluxo de Sobrecura em escudo + burst.',
  ['Worldtree Cataclysm'] = 'Cataclismo 5x5 Earth + Esporos, conversão anti-imune e onda de cura aliada.',

  -- Frost Druid (14) - Substitutions + Endgame
  ['Frost Spark'] = 'Estilhaço gélido inicial (substitui Mud Attack).',
  ['Frostbite Strike'] = 'Golpe rápido de queimadura gélida (substitui Terra Strike).',
  ['Blizzard Wave'] = 'Onda congelante ampla (substitui Terra Wave).',
  ['Frostburn'] = 'Queimadura criogênica contínua no alvo (substitui Envenom).',
  ['Permafrost Wrath'] = 'Ira 5x5 de permafrost (substitui Wrath of Nature).',
  ['Shatter Spike'] = 'Espeto de gelo concentrado (substitui Strong Terra Strike).',
  ['Glacial Rupture'] = 'Ruptura glacial suprema (substitui Ultimate Terra Strike).',
  ['Cryo Lance'] = 'Lança gélida que acumula Cristalização (Estilhaço ao 3º) e -25%/-30% slow.',
  ['Permafrost Mirror'] = 'Espelho de Gelo (2 cargas / 5s): -25% dano sofrido, Barreira e frio reativo.',
  ['Glacial Cone'] = 'Cone amplo congelante aplicando Cristalização e lentidão severa.',
  ['Permafrost Surge'] = 'Postura 12s: +8 ML, +6% Crit, +10% Crit Dmg, +85 Speed e limpa fogo.',
  ['Glacial Shatter'] = 'Explosão 3x3 que estilhaça Cristalizados em ondas Físicas (+70 mana).',
  ['Rime Cascade'] = 'Feixe glacial 7-tile aplicando Cristalização e -35% slow.',
  ['Absolute Borealis'] = 'Nevasca 5x5 dupla (-25% slow PvP / -50% PvE) com Estilhaço Cinético.',

  -- Holy Paladin (15) - Substitutions + Endgame
  ['Hallowed Shot'] = 'Disparo sagrado abençoado (substitui Ethereal Spear física).',
  ['Conjure Sanctified Arrow'] = 'Conjura 20 Flechas Santificadas de precisão Holy pura.',
  ['Piercing Seraph'] = 'Lança perfurante de luz pura (substitui Strong Ethereal Spear).',
  ['Seraphic Arrow'] = 'Flecha híbrida (Dist+Arma+ML) que aplica +1 Selo Seráfico (máx 3).',
  ['Judgement Volley'] = 'Saraivada 3x3 Holy que detona 3 Selos com Chuva Seráfica e cura.',
  ['Celestial Quiver'] = 'Repõe munição santificada (ou +75 mana), +8% Pen. Armadura e +6% Crit.',
  ['Radiant Focus'] = 'Postura 10s: +16% Dist, +8% Crit, +14% Crit Dmg, Speed (-15% Shield).',
  ['Luminous Cascade'] = 'Onda direcional sagrada que aplica Selos Seráficos e cura o paladino.',
  ['Divine Lance'] = 'Lança de luz range 6 que detona 3 Selos em Chuva Seráfica focalizada.',
  ['Heaven Decree'] = 'Decreto 5x5 sagrado detonando Selos (Chuva Seráfica) e curando aliados.',

  -- Iron Paladin (16) - Substitutions + Endgame
  ['Iron March'] = 'Marcha blindada inabalável (substitui Swift Foot).',
  ['Conjure Bastion Bolt'] = 'Conjura 15 Virotes do Bastião para combo Besta + Escudo.',
  ['Bastion Overload'] = 'Sobrecarga defensiva de cerco (substitui Sharpshooter).',
  ['Aegis Benediction'] = 'Cura forte + 100 mana, limpa debuffs, Barreira 6% e +1 Bastião (máx 4).',
  ['Sanctified Spearstorm'] = 'Lança adaptativa Shield+Dist, autocura, Concussão de Bastião e +1 carga.',
  ['Sanctified Guard'] = 'Puxa inimigos à box 2x2, provoca (Exeta), +140 mana e +1 Bastião.',
  ['Ironwarden Stance'] = 'Postura 9s: +12% Dist, +28% Shield, +600 HP, Barreira 9% e +1 Bastião.',
  ['Bulwark Cannon'] = 'Feixe 5-tile (Dist+Shield) consumindo Bastião (+12%/carga + Concussão).',
  ['Colossus Judgement'] = 'Impacto sísmico 3x3 (-35% slow), Barreira 9%, Warden Ward e +1 Bastião.',

  -- Blood Knight (17) - Substitutions + Endgame
  ['Crimson Frenzy'] = 'Frenesi ofensor carmesim (substitui Protector defensivo).',
  ['Hemorrhage Strike'] = 'Golpe brutal 1x1 que aplica Hemorragia real escalada por Melee+Level.',
  ['Cataclysmic Cleave'] = 'Giro 2x2 (5% sacrifício) que explode sangramentos e feridos (<=40% HP).',
  ['Blood Chains'] = 'Correntes de Sangue: puxa alvos à distância para o melee, provoca e sangra.',
  ['Bloodlust Ascendant'] = 'Postura 9s: +26% Melee, +8% Crit, +5% Leech (risco: +10% dano sofrido).',
  ['Savage Leap'] = 'Investida frontal esmagadora com +55 Speed por 3,5s.',
  ['Carnage Apocalypse'] = 'Corte 3x3 duplo (5% sacrifício) com drenagem segura limitada.',

  -- Templar Knight (18) - Substitutions + Endgame
  ['Sacred Censure'] = 'Censura sagrada contínua com dano Holy (substitui Inflict Wound).',
  ['Crusader Zeal'] = 'Zelo cruzado equilibrado de escudo e fé (substitui Blood Rage).',
  ['Aegis Bash'] = 'Escudada Weapon+Shield sem penalidade que provoca 1x1 e gera +1 Fervor.',
  ['Templar Decree'] = 'Onda 3x3 sagrada que puxa e provoca monstros (-30% slow) e gera +1 Fervor.',
  ['Radiant Citadel'] = 'Postura 9s: +30% Shield, +650 HP, aura 3x3 de Barreira aliada e +1 Fervor.',
  ['Consecrated Recovery'] = 'Cura emergencial com teto seguro de HP + limpeza total de debuffs.',
  ['Justiciar Hammer'] = 'Onda frontal consumindo Fervor (dano extra + cura aliada).',
  ['Sovereign Crusade'] = 'Domo 3x3 duplo com taunt, Barreira de grupo, Reflexo Universal e +1 Fervor.',
  -- Storm Monk (22) - Super Class
  ['Storm Palm'] = 'Golpe Energy+Physical com Carga da Tormenta (0-5) e Arco Voltaico em cadeia.',
  ['Storm Step'] = 'Arranque cinético instantâneo de 3 SQMs com pulso elétrico e +55 Speed.',
  ['Tempest Cyclone'] = 'Ciclone 2x2 de relâmpagos que consome Harmonia (+8-10%/carga).',
  ['Voltaic Mantra'] = 'Postura 10s: +6% Crit, +12% Crit Dmg, Barreira 10% e reflexo Energy.',
  ['Gale Pierce'] = 'Feixe de ki elétrico de 7 SQMs que consome Harmonia e Cargas da Tormenta.',
  ['Thunder Kick'] = 'Chute trovejante com +2 Harmonia, lentidão PvE e explosão secundária.',
  ['Lightning Ascension'] = 'Sobrecarga 10s: 5/5 Harmonia, Serenidade, +8% Crit Chance e +65 Speed.',
  ['Cataclysm Tempest'] = 'Ultimate 5x5 Energy+Physical com conversão total contra monstros imunes.',

  -- Jade Monk (23) - Super Class
  ['Jade Palm'] = 'Palma Earth+Physical que rompe imunidade a Terra (+1 Harmonia, +1 Selo de Jade).',
  ['Tranquil Strike'] = 'Golpe marcial sereno que restaura 3% HP Máx + ML ao acertar (+1 Harmonia).',
  ['Lotus Wave'] = 'Onda frontal de lótus que fere inimigos enquanto cura o monge e o grupo.',
  ['Iron Bamboo Shield'] = 'Postura 10s: consome Selos de Jade para Barreira 12-15%, +12% Mitigação e Taunt.',
  ['Jade Mantra'] = 'Pulso protetor 3x3 que provoca inimigos e aplica Barreira aos aliados.',
  ['Verdant Sanctuary'] = 'Explosão curativa 3x3 para si e aliados que remove debuffs elementais.',
  ['Serenity Bloom'] = 'Desperta Serenidade 10s, 4 Selos de Jade e regeneração intensa de HP/MP.',
  ['Emerald Cataclysm'] = 'Ultimate 5x5 Earth+Physical quebrando imunidades e erguendo Barreira de 10%.',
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
    summary = 'Pura maestria de Fogo: acumula Calor Arcano (0-5), deixa Rastro de Brasas no solo e rompe imunidades com Plasma Solar.',
    passive = 'Passiva Inata: +10% Fire, 9 magias solares substitutas (sem Energy base), Rastro de Brasas e Plasma Solar anti-imunes.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Sua chama solar superaquece relíquias clássicas compatíveis, extraindo poder ígneo puro, crítico e calor arcano.',
    bars = { offense = 96, defense = 50, mobility = 74, utility = 66 }
  },
  [12] = {
    id = 12,
    name = 'Void Sorcerer',
    parentName = 'Master Sorcerer',
    archetype = 'Tecelão do Vazio',
    accent = '#9e48e8',
    image = '/images/superpromotion/class_12',
    gains = 'HP +9 | Mana +34 | Cap +12/lvl\nAtkSpeed 1400ms | Speed 235 | Def 1.10x',
    summary = 'Maestria pura em Death: acúmulo de Entropia (0-5), 10 magias abissais substitutas, Salto Dimensional e conversão anti-imune.',
    passive = 'Passiva Inata: +10% Death, Entropia Sombria (+dano e retorno de mana), Mana Shield +12% e Sifão anti-imunes.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Afinado exclusivamente ao Death e ao Vazio, extrai sifão vital, barreira de mana e ruptura entrópica.',
    bars = { offense = 86, defense = 78, mobility = 78, utility = 88 }
  },
  [19] = {
    id = 19,
    name = 'Tempest Sorcerer',
    parentName = 'Master Sorcerer',
    archetype = 'Senhor da Tormenta',
    accent = '#38bdf8',
    image = '/images/superpromotion/class_19',
    gains = 'HP +7 | Mana +36 | Cap +12/lvl\nAtkSpeed 1340ms | Speed 248 | Def 1.05x',
    summary = 'Especialista em Energy/Tempestade: acumula Cargas Tempestade (0-4), dispara Cadeia Voltaica entre alvos e ignora imunidades via Plasma.',
    passive = 'Passiva Inata: +10% Energy, Cadeia Voltaica em saltos, +10 Speed base e sobrecarga que rompe imunidade Energy.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Canaliza relâmpagos em varinhas, spellbooks e relíquias clássicas para acelerar conjurações, crítico e recarga de mana.',
    bars = { offense = 92, defense = 58, mobility = 94, utility = 76 }
  },
  [13] = {
    id = 13,
    name = 'Terra Druid',
    parentName = 'Elder Druid',
    archetype = 'Guardião Simbiótico',
    accent = '#2eaf56',
    image = '/images/superpromotion/class_13',
    gains = 'HP +9 | Mana +34 | Cap +13/lvl\nAtkSpeed 1420ms | Speed 235 | Def 1.12x',
    summary = 'Healer Supremo e autossuficiente: converte sobrecura em Refluxo Vital/Escudo, Esporos Corrosivos anti-imunes e Broto de Gaia.',
    passive = 'Passiva Inata: +14% Curas, Espinhos de Sobrecura (dano solo sustentável sem perder foco healer), +8% Earth e 5 magias silvestres.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Desperta a seiva primordial de relíquias antigas para sustentar grupo, refletir espinhos e purificar maldições.',
    bars = { offense = 74, defense = 80, mobility = 68, utility = 99 }
  },
  [14] = {
    id = 14,
    name = 'Frost Druid',
    parentName = 'Elder Druid',
    archetype = 'Soberano Criogênico',
    accent = '#2db6e6',
    image = '/images/superpromotion/class_14',
    gains = 'HP +7 | Mana +35 | Cap +12/lvl\nAtkSpeed 1360ms | Speed 245 | Def 1.05x',
    summary = 'Gelo puro: 7 magias criogênicas substitutas, Cristalização (Estilhaço Físico ao 3º) e Espelho Permafrost (2 cargas reativas).',
    passive = 'Passiva Inata: +10% Ice, +10 Speed, +7% dano vs lentos, Espelho Permafrost 2 cargas e Estilhaço Cinético anti-imune.',
    potions = 'Poções: Ascended Arcane Phial (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Cristaliza a têmpera latente de equipamentos clássicos sob frio absoluto, ampliando mobilidade e impacto glacial.',
    bars = { offense = 92, defense = 58, mobility = 92, utility = 74 }
  },
  [15] = {
    id = 15,
    name = 'Holy Paladin',
    parentName = 'Royal Paladin',
    archetype = 'Atirador Seráfico',
    accent = '#ebc33a',
    image = '/images/superpromotion/class_15',
    gains = 'HP +12 | Mana +19 | Cap +24/lvl\nAtkSpeed 1320ms | Speed 245 | Dist 1.22x',
    summary = 'Precisão híbrida pura (Dist+Arma+ML): Conjura Flecha Santificada e detona 3 Selos Seráficos em Chuva de Luz.',
    passive = 'Passiva Inata: +8% proc Holy físico, Chuva Seráfica ao estourar 3 Selos e Luz Cauterizante (+5% Dano vs alvos com Selo).',
    potions = 'Poções: Ascended Spirit Draught (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Extrai centelhas sagradas adormecidas em arcos, armaduras e amuletos clássicos sem depender de armas físicas.',
    bars = { offense = 93, defense = 60, mobility = 88, utility = 76 }
  },
  [16] = {
    id = 16,
    name = 'Iron Paladin',
    parentName = 'Royal Paladin',
    archetype = 'Sentinela do Bastião',
    accent = '#ba7e4e',
    image = '/images/superpromotion/class_16',
    gains = 'HP +14 | Mana +17 | Cap +26/lvl\nAtkSpeed 1380ms | Dist 1.15x | Def 1.18x',
    summary = 'Cerco e defesa: Conjura Virote do Bastião, Concussão Física/Holy escalada por Shield e Cargas de Bastião (0-4).',
    passive = 'Passiva Inata: -8% dano recebido, +10% autocura, Concussão de Bastião escalada por Shielding e Canhão de Bastião (+48%).',
    potions = 'Poções: Ascended Spirit Draught (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Desperta a têmpera de escudos, bestas e lanças clássicas para ampliar mitigação, provocação e firmeza de bastião.',
    bars = { offense = 76, defense = 90, mobility = 66, utility = 84 }
  },
  [17] = {
    id = 17,
    name = 'Blood Knight',
    parentName = 'Elite Knight',
    archetype = 'Carrasco Carmesim',
    accent = '#d73838',
    image = '/images/superpromotion/class_17',
    gains = 'HP +18 | Mana +8 | Cap +28/lvl\nAtkSpeed 1290ms | Speed 240 | Melee 1.25x',
    summary = 'Berserker de alto risco controlado (5% HP): Correntes de Sangue, Frenesi Carmesim e Execução com Lâmina Espectral.',
    passive = 'Passiva Inata: +10% Execução (<40% HP), +5% Life Leech físico, Hemorragia escalada e dreno seguro em área.',
    potions = 'Poções: Ascended Crimson Elixir (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Canaliza a fúria carmesim contra armas pesadas e relíquias antigas para amplificar sangramento e execução.',
    bars = { offense = 95, defense = 62, mobility = 84, utility = 58 }
  },
  [18] = {
    id = 18,
    name = 'Templar Knight',
    parentName = 'Elite Knight',
    archetype = 'Muralha da Cruzada',
    accent = '#d4a834',
    image = '/images/superpromotion/class_18',
    gains = 'HP +21 | Mana +8 | Cap +30/lvl\nAtkSpeed 1380ms | Def 1.25x | Armor 1.14x',
    summary = 'Super Tank sem penalidade de ataque: Reflexo Sagrado Universal (ICD 450ms, teto PvP), Fervor (0-5) e aura protetora.',
    passive = 'Passiva Inata: -10% dano sofrido, Reflexo Sagrado Universal (escalado por Shield), Zelo Cruzado e Censura Sagrada.',
    potions = 'Poções: Ascended Crimson Elixir (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Pelo juramento da Égide, desperta escudos e armaduras clássicas para refletir impactos e amparar aliados.',
    bars = { offense = 70, defense = 98, mobility = 62, utility = 92 }
  },
  [22] = {
    id = 22,
    name = 'Storm Monk',
    parentName = 'Exalted Monk',
    archetype = 'Punho da Tormenta Voltaica',
    accent = '#38bdf8',
    image = '/images/superpromotion/class_22',
    gains = 'HP +11 | Mana +13 | Cap +26/lvl\nAtkSpeed 1280ms | Speed 248 | Melee 1.25x',
    summary = 'Energia + Físico em combos críticos velozes: acumula Harmonia e Cargas da Tormenta (0-5) com Arco Voltaico e mobilidade cinética.',
    passive = 'Passiva Inata: +8% Energy, +4% Crit, +6% Crit Dmg, +15 Speed, +2 Fist Fighting e reflexo elétrico em Mantra Voltaico.',
    potions = 'Poções: Ascended Spirit Draught (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Infunde garras, bastões, botas e relíquias com centelhas voltaicas para acelerar críticos e combos de Harmonia.',
    bars = { offense = 94, defense = 66, mobility = 96, utility = 76 }
  },
  [23] = {
    id = 23,
    name = 'Jade Monk',
    parentName = 'Exalted Monk',
    archetype = 'Guardião do Santuário de Jade',
    accent = '#34d399',
    image = '/images/superpromotion/class_23',
    gains = 'HP +14 | Mana +12 | Cap +28/lvl\nAtkSpeed 1360ms | Def 1.22x | Armor 1.12x',
    summary = 'Terra + Físico de linha de frente: ergue Escudo de Bambu, cura o grupo dentro das Ondas de Lótus e reflete ataques próximos.',
    passive = 'Passiva Inata: -7% dano recebido, +8% Earth, +12% eficácia cura, +5% reflexão, +2 Fist e Selos de Jade defensivos.',
    potions = 'Poções: Ascended Spirit Draught (400+) & Sovereign Elixir (450+).',
    extraction = 'Extração Oculta: Desperta a resiliência ancestral de equipamentos para ampliar barreiras, sustento espiritual e cura de equipe.',
    bars = { offense = 78, defense = 92, mobility = 78, utility = 94 }
  }
}

local function hasBaseVocation(vocs)
  if type(vocs) ~= 'table' then return false end
  for _, v in ipairs(vocs) do
    if (v >= 1 and v <= 8) or v == 20 or v == 21 then
      return true
    end
  end
  return false
end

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
      if info.vocations and table.find(info.vocations, vocId) and not hasBaseVocation(info.vocations) then
        local iconEntry = spellIconsRoot and spellIconsRoot[info.icon]
        local iconId = iconEntry and iconEntry[1] or (tonumber(info.icon) or 1)
        local clip = nil
        if spellsLib and spellsLib.getImageClip then
          local ok, res = pcall(spellsLib.getImageClip, iconId, 'Default')
          if ok then clip = res end
        end
        local cdSec = math.max(1, math.floor((tonumber(info.exhaustion) or 2000) / 1000))
        local soul = tonumber(info.soul) or 0
        local lvl = tonumber(info.level) or 400
        list[#list + 1] = {
          name = spellName,
          words = info.words or '',
          level = lvl,
          mana = tonumber(info.mana) or 0,
          soul = soul,
          cooldownSec = cdSec,
          isEndgame = (lvl >= 400),
          desc = PT_SPELL_DESCS[spellName] or info.description or '',
          iconSource = iconFile,
          iconClip = clip
        }
      end
    end
  end

  table.sort(list, function(a, b)
    if a.isEndgame ~= b.isEndgame then
      return a.isEndgame
    end
    if a.level ~= b.level then
      return a.level < b.level
    end
    return a.name < b.name
  end)
  return list
end

local function applyBarRow(rowWidget, labelText, pct, accentColor, fallbackTrackWidth, compactMode)
  if not rowWidget then return end
  local lbl = rowWidget:getChildById('barLabel')
  lbl:setText(labelText)
  if compactMode then
    lbl:setWidth(56)
  else
    lbl:setWidth(68)
  end
  local val = rowWidget:getChildById('barValue')
  val:setText(tostring(pct))
  if compactMode then
    val:setWidth(20)
  else
    val:setWidth(24)
  end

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

local function populateCompactSpells(scrollWidget, scrollBar, vocId, headerLabel)
  if not scrollWidget then return end
  scrollWidget:destroyChildren()
  local spells = getSpellsForVocation(vocId)
  if headerLabel then
    headerLabel:setText(string.format('Arsenal Exclusivo (%d Magias)', #spells))
  end
  for _, sp in ipairs(spells) do
    local row = g_ui.createWidget('SuperPromoCompactSpellRow', scrollWidget)
    applySpellIcon(row:getChildById('spellIcon'), sp)
    row:getChildById('spellTitle'):setText(sp.name)
    row:getChildById('spellLevelTag'):setText((sp.level >= 400 and 'End ' or 'Sub ') .. sp.level)
    row:getChildById('spellSub'):setText(string.format('%s | %d mana | %ds', sp.words, sp.mana, sp.cooldownSec))
    if row.setTooltip then
      pcall(function()
        row:setTooltip(string.format('%s (%s)\n%s\n\n%s', sp.name, sp.words, buildSpellMetaString(sp), sp.desc))
      end)
    end
  end
  if scrollBar then pcall(scrollBar.setValue, scrollBar, 0) end
end

local function populateDetailSpells(scrollWidget, scrollBar, vocId, headerLabel)
  if not scrollWidget then return end
  scrollWidget:destroyChildren()
  local spells = getSpellsForVocation(vocId)
  if headerLabel then
    headerLabel:setText(string.format('Arsenal Exclusivo (%d Magias - Endgame 400+ & Substituições Temáticas)', #spells))
  end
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
  local isThreeCard = (currentBranches and #currentBranches >= 3)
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
      footerHint:setText('Selecionada: ' .. selInfo.name .. '. Clique em "Revisar e Confirmar".')
      footerHint:setColor('#fde68a')
    end
  else
    choiceStatus:setText('Selecione 1 caminho (Irreversível)')
    choiceStatus:setColor('#cbd5e1')
    proceedBtn:setEnabled(false)
    proceedBtn:setColor('#dfdfdf88')
    if not isConfirmMode then
      footerHint:setText('Clique em um card ou use as abas para comparar.')
      footerHint:setColor('#9aa4b2')
    end
  end

  local panelCompare = tabContent:getChildById('panelCompare')
  for _, cardId in ipairs({ 'leftCard', 'midCard', 'rightCard' }) do
    local card = panelCompare:getChildById(cardId)
    local cvoc = card and card.vocId
    local cinfo = cvoc and CLASS_CATALOG[cvoc]
    if card and card:isVisible() and cinfo then
      local isSelected = (selectedVocId == cvoc)
      card:setOn(isSelected)
      card:setBorderColor(isSelected and cinfo.accent or '#2d3138')

      local badge = card:getChildById('headerRow'):getChildById('metaCol'):getChildById('selectedBadge')
      if badge then
        if isSelected then
          badge:setText(isThreeCard and '[ATIVA]' or '[SELECIONADA]')
        else
          badge:setText('')
        end
      end
      local sbtn = card:getChildById('cardActions'):getChildById('selectBtn')
      if sbtn then
        sbtn:setOn(isSelected)
        if isThreeCard then
          sbtn:setText(isSelected and 'Selecionada' or 'Selecionar')
        else
          sbtn:setText(isSelected and 'Selecionada' or 'Selecionar Classe')
        end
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

  local hasThree = (currentBranches and #currentBranches >= 3)
  local tabC = tabBar:getChildById('tabClassCBtn')
  if tabC then
    tabC:setVisible(hasThree and true or false)
    tabC:setOn(hasThree and not isConfirmMode and activeTab == 'classC')
    tabC:setEnabled(hasThree and not isConfirmMode)
  end

  tabBar:getChildById('tabCompareBtn'):setOn(not isConfirmMode and activeTab == 'compare')
  tabBar:getChildById('tabClassABtn'):setOn(not isConfirmMode and activeTab == 'classA')
  tabBar:getChildById('tabClassBBtn'):setOn(not isConfirmMode and activeTab == 'classB')
  tabBar:getChildById('tabCompareBtn'):setEnabled(not isConfirmMode)
  tabBar:getChildById('tabClassABtn'):setEnabled(not isConfirmMode)
  tabBar:getChildById('tabClassBBtn'):setEnabled(not isConfirmMode)

  local isDetailTab = (activeTab == 'classA' or activeTab == 'classB' or (hasThree and activeTab == 'classC'))
  panelCompare:setVisible(not isConfirmMode and activeTab == 'compare')
  panelDetail:setVisible(not isConfirmMode and isDetailTab)
  panelConfirm:setVisible(isConfirmMode)

  bottomBar:getChildById('cancelBtn'):setVisible(not isConfirmMode)
  -- backBtn e mais largo que cancelBtn: afasta o aviso para nao ficar por cima
  bottomBar:getChildById('footerHint'):setMarginLeft(isConfirmMode and 78 or 10)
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
    feedbackLabel:setText('Compare atributos, passivas, magias exclusivas e a extração de Poderes Ocultos antes de firmar seu juramento.')
    feedbackLabel:setColor('#93c5fd')
  else
    feedbackLabel:setText('Ficha detalhada: analise magias exclusivas, substituições temáticas, poções e extração Oculta.')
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

local function configureCompareCardGeometry(cardWidget, isThreeCard)
  if not cardWidget then return end
  cardWidget:setWidth(isThreeCard and 270 or 338)
  local header = cardWidget:getChildById('headerRow')
  local pFrame = header:getChildById('portraitFrame')
  if isThreeCard then
    header:setHeight(70)
    pFrame:setSize({ width = 66, height = 66 })
  else
    header:setHeight(82)
    pFrame:setSize({ width = 82, height = 82 })
  end
  local badge = header:getChildById('metaCol'):getChildById('selectedBadge')
  if badge then
    badge:setWidth(isThreeCard and 54 or 88)
  end

  local barsBox = cardWidget:getChildById('barsBox')
  barsBox:getChildById('barsLeftCol'):setWidth(isThreeCard and 118 or 150)
  barsBox:getChildById('barsRightCol'):setWidth(isThreeCard and 118 or 150)

  local passiveBox = cardWidget:getChildById('passiveBox')
  passiveBox:setHeight(isThreeCard and 54 or 44)

  local spellsBox = cardWidget:getChildById('spellsPreviewBox')
  local sHint = spellsBox:getChildById('spellsHint')
  if sHint then
    sHint:setWidth(isThreeCard and 74 or 112)
  end

  local actions = cardWidget:getChildById('cardActions')
  local iBtn = actions:getChildById('inspectBtn')
  if iBtn then
    iBtn:setWidth(isThreeCard and 114 or 146)
    iBtn:setText(isThreeCard and 'Ver Ficha' or 'Ver Ficha Completa')
  end
end

local function populateCompareCard(cardWidget, vocId, tabTarget, isThreeCard)
  if not cardWidget then return end
  local info = CLASS_CATALOG[vocId]
  if not info then return end

  cardWidget:setVisible(true)
  cardWidget.vocId = vocId
  configureCompareCardGeometry(cardWidget, isThreeCard)

  local header = cardWidget:getChildById('headerRow')
  header:getChildById('portraitFrame'):getChildById('classImage'):setImageSource(info.image)

  local meta = header:getChildById('metaCol')
  meta:getChildById('className'):setText(info.name)
  meta:getChildById('classArchetype'):setText('[' .. info.archetype .. ']')
  meta:getChildById('classGains'):setText(info.gains)

  local barsBox = cardWidget:getChildById('barsBox')
  local leftCol = barsBox:getChildById('barsLeftCol')
  local rightCol = barsBox:getChildById('barsRightCol')
  local fbWidth = isThreeCard and 36 or 52
  applyBarRow(leftCol:getChildById('barOffense'), isThreeCard and 'Ofens.' or 'Ofensiva', info.bars.offense, info.accent, fbWidth, isThreeCard)
  applyBarRow(rightCol:getChildById('barDefense'), 'Defesa', info.bars.defense, info.accent, fbWidth, isThreeCard)
  applyBarRow(leftCol:getChildById('barMobility'), isThreeCard and 'Mobil.' or 'Mobilidade', info.bars.mobility, info.accent, fbWidth, isThreeCard)
  applyBarRow(rightCol:getChildById('barUtility'), isThreeCard and 'Utilid.' or 'Utilidade', info.bars.utility, info.accent, fbWidth, isThreeCard)

  cardWidget:getChildById('passiveBox'):getChildById('classPassive'):setText(info.passive)

  local spellsPreview = cardWidget:getChildById('spellsPreviewBox')
  populateCompactSpells(
    spellsPreview:getChildById('cardSpellScroll'),
    spellsPreview:getChildById('cardSpellScrollBar'),
    vocId,
    spellsPreview:getChildById('spellsHeader')
  )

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
  applyBarRow(barsBox:getChildById('detailBarOffense'), 'Ofensiva', info.bars.offense, info.accent, 80, false)
  applyBarRow(barsBox:getChildById('detailBarDefense'), 'Defesa', info.bars.defense, info.accent, 80, false)
  applyBarRow(barsBox:getChildById('detailBarMobility'), 'Mobilidade', info.bars.mobility, info.accent, 80, false)
  applyBarRow(barsBox:getChildById('detailBarUtility'), 'Utilidade', info.bars.utility, info.accent, 80, false)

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
  populateDetailSpells(
    spellsBox:getChildById('detailSpellScroll'),
    spellsBox:getChildById('detailSpellScrollBar'),
    vocId,
    spellsBox:getChildById('detailSpellsHeader')
  )
end

function selectTab(tabKey)
  if not spWindow or isConfirmMode then return end
  if tabKey == 'classA' and currentBranches and currentBranches[1] then
    activeTab = 'classA'
    populateDetailTab(tonumber(currentBranches[1]))
  elseif tabKey == 'classB' and currentBranches and currentBranches[2] then
    activeTab = 'classB'
    populateDetailTab(tonumber(currentBranches[2]))
  elseif tabKey == 'classC' and currentBranches and currentBranches[3] then
    activeTab = 'classC'
    populateDetailTab(tonumber(currentBranches[3]))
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
    local tag = (sp.level >= 400) and ('Lvl ' .. sp.level) or ('Sub ' .. sp.level)
    spellLines[#spellLines + 1] = string.format('  - [%s] %s (%s) - %s', tag, sp.name, sp.words, sp.desc)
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
  local now = (g_clock and g_clock.millis) and g_clock.millis() or 0
  if now > 0 and (now - lastConfirmAt) < 1200 then
    return
  end
  lastConfirmAt = now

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
  local function send()
    local pg = g_game.isOnline() and g_game.getProtocolGame()
    if pg and pg.sendExtendedOpcode then
      pg:sendExtendedOpcode(OPCODE_SUPER_PROMO, '{"action":"fallback_modal","hasUi":false}')
    end
  end
  -- WebClient: o motor cancela envios fora de um clique/tecla do jogador
  if g_game.isEnabledBotProtection and g_game.isEnabledBotProtection() and displayGeneralBox then
    local box
    local function onOk()
      send()
      if box then
        box:destroy()
        box = nil
      end
    end
    box = displayGeneralBox('Super Promoção', 'A janela de escolha não abriu. Clique em Ok para usar o menu simples.',
      { { text = 'Ok', callback = onOk }, anchor = AnchorHorizontalCenter }, onOk, onOk)
    return
  end
  send()
end

function showSelection(branches)
  if type(branches) ~= 'table' or #branches < 2 then
    return
  end

  currentBranches = {}
  for i = 1, #branches do
    local vid = tonumber(branches[i])
    if vid and CLASS_CATALOG[vid] then
      currentBranches[#currentBranches + 1] = vid
    end
  end
  if #currentBranches < 2 then
    return
  end

  local isThreeCard = (#currentBranches >= 3)
  selectedVocId = nil
  activeTab = 'compare'
  isConfirmMode = false

  if not ensureWindowCreated() then
    sendFallbackModalRequest()
    return
  end

  local okRender, renderErr = pcall(function()
    spWindow:setSize(isThreeCard and { width = 860, height = 588 } or { width = 720, height = 572 })

    local infoA = CLASS_CATALOG[currentBranches[1]]
    local infoB = CLASS_CATALOG[currentBranches[2]]
    local infoC = isThreeCard and CLASS_CATALOG[currentBranches[3]] or nil
    local baseName = infoA and infoA.parentName or 'Vocação Base'

    local topBar = spWindow:getChildById('topInfoBar')
    topBar:getChildById('statusLabel'):setText('Ascensão Disponível: ' .. baseName .. ' (Nv. 400+)')
    local loreBanner = spWindow:getChildById('loreBanner')
    if loreBanner and loreBanner.setTooltip then
      loreBanner:setTooltip('Equipamentos clássicos (abaixo do Nv. 400) guardam um potencial adormecido em sua forja.\nVocações comuns usam apenas o poder superficial; somente sua Super Classe consegue despertar e extrair esses Poderes Ocultos no Look.')
    end

    local tabBar = spWindow:getChildById('tabBar')
    local tabCompare = tabBar:getChildById('tabCompareBtn')
    local tabA = tabBar:getChildById('tabClassABtn')
    local tabB = tabBar:getChildById('tabClassBBtn')
    local tabC = tabBar:getChildById('tabClassCBtn')

    tabCompare:setText(isThreeCard and 'Comparar (3 Opções)' or 'Comparar (2 Opções)')
    tabA:setText('Ficha: ' .. (infoA and infoA.name or 'Opção A'))
    tabB:setText('Ficha: ' .. (infoB and infoB.name or 'Opção B'))
    if tabC then
      tabC:setText('Ficha: ' .. (infoC and infoC.name or 'Opção C'))
    end

    local tabW = isThreeCard and 166 or 176
    tabCompare:setWidth(tabW)
    tabA:setWidth(tabW)
    tabB:setWidth(tabW)
    if tabC then tabC:setWidth(tabW) end

    local panelCompare = spWindow:getChildById('tabContent'):getChildById('panelCompare')
    local leftCard = panelCompare:getChildById('leftCard')
    local midCard = panelCompare:getChildById('midCard')
    local rightCard = panelCompare:getChildById('rightCard')

    if isThreeCard then
      populateCompareCard(leftCard, currentBranches[1], 'classA', true)
      populateCompareCard(midCard, currentBranches[2], 'classB', true)
      populateCompareCard(rightCard, currentBranches[3], 'classC', true)
    else
      populateCompareCard(leftCard, currentBranches[1], 'classA', false)
      if midCard then
        midCard.vocId = nil
        midCard:setVisible(false)
      end
      populateCompareCard(rightCard, currentBranches[2], 'classB', false)
    end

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

local _spHandshakeEvent = nil
local _spGameCallbacks = nil

local function cancelHandshakeEvent()
  if _spHandshakeEvent then
    removeEvent(_spHandshakeEvent)
    _spHandshakeEvent = nil
  end
end

function init()
  ensureWindowCreated()
  registerPromoListener()
  if g_game and not _spGameEventsConnected then
    _spGameEventsConnected = true
    _spGameCallbacks = {
      onGameStart = function()
        ensureWindowCreated()
        registerPromoListener()
        _spHandshakeDone = false
        -- Envia ja: no WebClient o motor so aceita envio automatico durante o onGameStart
        sendHandshake()
        cancelHandshakeEvent()
        if not _spHandshakeDone then
          _spHandshakeEvent = scheduleEvent(function()
            _spHandshakeEvent = nil
            sendHandshake()
          end, 1000)
        end
      end,
      onGameEnd = function()
        _spHandshakeDone = true
        cancelHandshakeEvent()
        hide()
      end
    }
    connect(g_game, _spGameCallbacks)
  end
  if g_game and g_game.isOnline() then
    sendHandshake()
  end
end

function terminate()
  cancelHandshakeEvent()
  if g_game and _spGameEventsConnected and _spGameCallbacks then
    disconnect(g_game, _spGameCallbacks)
    _spGameCallbacks = nil
    _spGameEventsConnected = false
  end
  hide()
  if spWindow then
    spWindow:destroy()
    spWindow = nil
  end
end
