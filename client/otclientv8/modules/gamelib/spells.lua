SpelllistSettings = {
  ['Default'] = {
    iconFile = '/images/game/spells/defaultspells',
    iconSize = {width = 32, height = 32},
    spellListWidth = 210,
    spellWindowWidth = 550,
    spellOrder = {'Absolute Borealis', 'Abyssal Singularity', 'Aegis Bash', 'Aegis Benediction', 'Aegis of the Void', 'Animate Dead', 'Annihilation', 'Archangel Valor', 'Avalanche', 'Berserk', 'Blood Rage', 'Bloodlust Ascendant', 'Bramble Wave', 'Brutal Strike', 'Bulwark Cannon', 'Cancel Invisibility', 'Carnage Apocalypse', 'Cataclysmic Cleave', 'Challenge', 'Chameleon', 'Charge', 'Cinder Meteor', 'Colossus Judgement', 'Conjure Arrow', 'Conjure Bolt', 'Conjure Explosive Arrow', 'Conjure Piercing Bolt', 'Conjure Poisoned Arrow', 'Conjure Power Bolt', 'Conjure Sniper Arrow', 'Consecrated Recovery', 'Convince Creature', 'Cosmic Eclipse', 'Creature Illusion', 'Crimson Guillotine', 'Cryo Lance', 'Cure Bleeding', 'Cure Burning', 'Cure Curse', 'Cure Electrification', 'Cure Poison', 'Cure Poison Rune', 'Curse', 'Death Strike', 'Desintegrate', 'Destroy Field', 'Divine Caldera', 'Divine Healing', 'Divine Lance', 'Divine Missile', 'Electrify', 'Enchant Party', 'Enchant Spear', 'Enchant Staff', 'Energy Beam', 'Energy Field', 'Energy Strike', 'Energy Wall', 'Energy Wave', 'Energybomb', 'Entropic Beam', 'Envenom', 'Eternal Winter', 'Ethereal Spear', 'Explosion', 'Fierce Berserk', 'Find Person', 'Fire Field', 'Fire Wall', 'Fire Wave', 'Fireball', 'Firebomb', 'Flame Strike', 'Food', 'Front Sweep', 'Gaia Wrath', 'Glacial Cone', 'Glacial Shatter', 'Great Energy Beam', 'Great Fireball', 'Great Light', 'Groundshaker', 'Hailstone Barrage', 'Haste', 'Heal Friend', 'Heal Party', 'Heartwood Sanctuary', 'Heaven Decree', 'Heavy Magic Missile', 'Hells Core', 'Hemorrhage Strike', 'Holy Flash', 'Holy Missile', 'Ice Strike', 'Ice Wave', 'Icicle', 'Ignite', 'Infernal Cataclysm', 'Inflict Wound', 'Intense Healing', 'Intense Healing Rune', 'Intense Recovery', 'Intense Wound Cleansing', 'Invisibility', 'Iron Bastion', 'Ironwarden Stance', 'Judgement Volley', 'Justiciar Hammer', 'Levitate', 'Light', 'Light Healing', 'Light Magic Missile', 'Lightning', 'Luminous Cascade', 'Magic Rope', 'Magic Shield', 'Magic Wall', 'Magma Fissure', 'Mass Healing', 'Neural Shatter', 'Paralyze', 'Permafrost Armor', 'Permafrost Surge', 'Phoenix Mantle', 'Physical Strike', 'Poison Bomb', 'Poison Field', 'Poison Wall', 'Protect Party', 'Protector', 'Pyre Overdrive', 'Radiant Citadel', 'Radiant Focus', 'Rage of the Skies', 'Reaver Whirlwind', 'Recovery', 'Rift Bolt', 'Rime Cascade', 'Salvation', 'Sanctified Spearstorm', 'Sanctified Wall', 'Sanctuary Bloom', 'Savage Leap', 'Scorching Lance', 'Sentinel Javelin', 'Seraphic Arrow', 'Sharpshooter', 'Solar Flare Wave', 'Solar Judgement', 'Soul Devourer', 'Soulfire', 'Sovereign Crusade', 'Sovereign Retribution', 'Stalagmite', 'Stone Shower', 'Strong Energy Strike', 'Strong Ethereal Spear', 'Strong Flame Strike', 'Strong Haste', 'Strong Ice Strike', 'Strong Ice Wave', 'Strong Terra Strike', 'Sudden Death', 'Summon Creature', 'Supernova Apocalypse', 'Swift Foot', 'Templar Decree', 'Terra Strike', 'Terra Wave', 'Thorn Pierce', 'Thunderstorm', 'Train Party', 'Ultimate Energy Strike', 'Ultimate Flame Strike', 'Ultimate Healing', 'Ultimate Healing Rune', 'Ultimate Ice Strike', 'Ultimate Light', 'Ultimate Terra Strike', 'Umbral Pact', 'Vanguard Purification', 'Verdant Renewal', 'Verdant Tempest', 'Warlord Frenzy', 'Whirlwind Throw', 'Wild Growth', 'Worldtree Cataclysm', 'Wound Cleansing', 'Wrath of Nature'}
  }--[[,

  ['Sample'] =  {
    iconFile = '/images/game/spells/sample',
    iconSize = {width = 64, height = 64},
    spellOrder = {'Critical Strike', 'Firefly', 'Fire Breath', 'Moonglaives', 'Wind Walk'}
  }]]
}

SpellInfo = {
  ['Default'] = {
    ['Death Strike'] =             {id = 87,  words = 'exori mort',            exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'deathstrike',            mana = 20,     level = 16, soul = 0, group = {[1] = 2000},               vocations = {1, 5}},
    ['Flame Strike'] =             {id = 89,  words = 'exori flam',            exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'flamestrike',            mana = 20,     level = 14, soul = 0, group = {[1] = 2000},               vocations = {1, 2, 5, 6}},
    ['Strong Flame Strike'] =      {id = 150, words = 'exori gran flam',       exhaustion = 8000,  premium = true,  type = 'Instant', icon = 'strongflamestrike',      mana = 60,     level = 70, soul = 0, group = {[1] = 2000, [4] = 8000},   vocations = {1, 5}},
    ['Ultimate Flame Strike'] =    {id = 154, words = 'exori max flam',        exhaustion = 30000, premium = true,  type = 'Instant', icon = 'ultimateflamestrike',    mana = 100,    level = 90, soul = 0, group = {[1] = 4000},               vocations = {1, 5}},
    ['Energy Strike'] =            {id = 88,  words = 'exori vis',             exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'energystrike',           mana = 20,     level = 12, soul = 0, group = {[1] = 2000},               vocations = {1, 2, 5, 6}},
    ['Strong Energy Strike'] =     {id = 151, words = 'exori gran vis',        exhaustion = 8000,  premium = true,  type = 'Instant', icon = 'strongenergystrike',     mana = 60,     level = 80, soul = 0, group = {[1] = 2000, [4] = 8000},   vocations = {1, 5}},
    ['Ultimate Energy Strike'] =   {id = 155, words = 'exori max vis',         exhaustion = 30000, premium = true,  type = 'Instant', icon = 'ultimateenergystrike',   mana = 100,    level = 100,soul = 0, group = {[1] = 4000},               vocations = {1, 5}},
    ['Whirlwind Throw'] =          {id = 107, words = 'exori hur',             exhaustion = 6000,  premium = true,  type = 'Instant', icon = 'whirlwindthrow',         mana = 40,     level = 28, soul = 0, group = {[1] = 2000},               vocations = {4, 8}},
    ['Fire Wave'] =                {id = 19,  words = 'exevo flam hur',        exhaustion = 4000,  premium = false, type = 'Instant', icon = 'firewave',               mana = 25,     level = 18, soul = 0, group = {[1] = 2000},               vocations = {1, 5}},
    ['Ethereal Spear'] =           {id = 111, words = 'exori con',             exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'etherealspear',          mana = 25,     level = 23, soul = 0, group = {[1] = 2000},               vocations = {3, 7}},
    ['Strong Ethereal Spear'] =    {id = 57,  words = 'exori gran con',        exhaustion = 8000,  premium = true,  type = 'Instant', icon = 'strongetherealspear',    mana = 55,     level = 90, soul = 0, group = {[1] = 2000},               vocations = {3, 7}},
    ['Energy Beam'] =              {id = 22,  words = 'exevo vis lux',         exhaustion = 4000,  premium = false, type = 'Instant', icon = 'energybeam',             mana = 40,     level = 23, soul = 0, group = {[1] = 2000},               vocations = {1, 5}},
    ['Great Energy Beam'] =        {id = 23,  words = 'exevo gran vis lux',    exhaustion = 6000,  premium = false, type = 'Instant', icon = 'greatenergybeam',        mana = 110,    level = 29, soul = 0, group = {[1] = 2000},               vocations = {1, 5}},
    ['Groundshaker'] =             {id = 106, words = 'exori mas',             exhaustion = 8000,  premium = true,  type = 'Instant', icon = 'groundshaker',           mana = 160,    level = 33, soul = 0, group = {[1] = 2000},               vocations = {4, 8}},
    ['Berserk'] =                  {id = 80,  words = 'exori',                 exhaustion = 4000,  premium = true,  type = 'Instant', icon = 'berserk',                mana = 115,    level = 35, soul = 0, group = {[1] = 2000},               vocations = {4, 8}},
    ['Annihilation'] =             {id = 62,  words = 'exori gran ico',        exhaustion = 30000, premium = true,  type = 'Instant', icon = 'annihilation',           mana = 300,    level = 110,soul = 0, group = {[1] = 4000},               vocations = {4, 8}},
    ['Brutal Strike'] =            {id = 61,  words = 'exori ico',             exhaustion = 6000,  premium = true,  type = 'Instant', icon = 'brutalstrike',           mana = 30,     level = 16, soul = 0, group = {[1] = 2000},               vocations = {4, 8}},
    ['Front Sweep'] =              {id = 59,  words = 'exori min',             exhaustion = 6000,  premium = true,  type = 'Instant', icon = 'frontsweep',             mana = 200,    level = 70, soul = 0, group = {[1] = 2000},               vocations = {4, 8}},
    ['Inflict Wound'] =            {id = 141, words = 'utori kor',             exhaustion = 30000, premium = true,  type = 'Instant', icon = 'inflictwound',           mana = 30,     level = 40, soul = 0, group = {[1] = 2000},               vocations = {4, 8}},
    ['Ignite'] =                   {id = 138, words = 'utori flam',            exhaustion = 30000, premium = true,  type = 'Instant', icon = 'ignite',                 mana = 30,     level = 26, soul = 0, group = {[1] = 2000},               vocations = {1, 5}},
    ['Lightning'] =                {id = 149, words = 'exori amp vis',         exhaustion = 8000,  premium = true,  type = 'Instant', icon = 'lightning',              mana = 60,     level = 55, soul = 0, group = {[1] = 2000, [4] = 8000},   vocations = {1, 5}},
    ['Curse'] =                    {id = 139, words = 'utori mort',            exhaustion = 50000, premium = true,  type = 'Instant', icon = 'curse',                  mana = 30,     level = 75, soul = 0, group = {[1] = 2000},               vocations = {1, 5}},
    ['Electrify'] =                {id = 140, words = 'utori vis',             exhaustion = 30000, premium = true,  type = 'Instant', icon = 'electrify',              mana = 30,     level = 34, soul = 0, group = {[1] = 2000},               vocations = {1, 5}},
    ['Energy Wave'] =              {id = 13,  words = 'exevo vis hur',         exhaustion = 8000,  premium = false, type = 'Instant', icon = 'energywave',             mana = 170,    level = 38, soul = 0, group = {[1] = 2000},               vocations = {1, 5}},
    ['Rage of the Skies'] =        {id = 119, words = 'exevo gran mas vis',    exhaustion = 40000, premium = true,  type = 'Instant', icon = 'rageoftheskies',         mana = 600,    level = 55, soul = 0, group = {[1] = 4000},               vocations = {1, 5}},
    ['Fierce Berserk'] =           {id = 105, words = 'exori gran',            exhaustion = 6000,  premium = true,  type = 'Instant', icon = 'fierceberserk',          mana = 340,    level = 90, soul = 0, group = {[1] = 2000},               vocations = {4, 8}},
    ['Hells Core'] =               {id = 24,  words = 'exevo gran mas flam',   exhaustion = 40000, premium = true,  type = 'Instant', icon = 'hellscore',              mana = 1100,   level = 60, soul = 0, group = {[1] = 4000},               vocations = {1, 5}},
    ['Holy Flash'] =               {id = 143, words = 'utori san',             exhaustion = 40000, premium = true,  type = 'Instant', icon = 'holyflash',              mana = 30,     level = 70, soul = 0, group = {[1] = 2000},               vocations = {3, 7}},
    ['Divine Missile'] =           {id = 122, words = 'exori san',             exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'divinemissile',          mana = 20,     level = 40, soul = 0, group = {[1] = 2000},               vocations = {3, 7}},
    ['Divine Caldera'] =           {id = 124, words = 'exevo mas san',         exhaustion = 4000,  premium = true,  type = 'Instant', icon = 'divinecaldera',          mana = 160,    level = 50, soul = 0, group = {[1] = 2000},               vocations = {3, 7}},
    ['Physical Strike'] =          {id = 148, words = 'exori moe ico',         exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'physicalstrike',         mana = 20,     level = 16, soul = 0, group = {[1] = 2000},               vocations = {2, 6}},
    ['Eternal Winter'] =           {id = 118, words = 'exevo gran mas frigo',  exhaustion = 40000, premium = true,  type = 'Instant', icon = 'eternalwinter',          mana = 1050,   level = 60, soul = 0, group = {[1] = 4000},               vocations = {2, 6}},
    ['Ice Strike'] =               {id = 112, words = 'exori frigo',           exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'icestrike',              mana = 20,     level = 15, soul = 0, group = {[1] = 2000},               vocations = {1, 5, 2, 6}},
    ['Strong Ice Strike'] =        {id = 152, words = 'exori gran frigo',      exhaustion = 8000,  premium = true,  type = 'Instant', icon = 'strongicestrike',        mana = 60,     level = 80, soul = 0, group = {[1] = 2000, [4] = 8000},   vocations = {2, 6}},
    ['Ultimate Ice Strike'] =      {id = 156, words = 'exori max frigo',       exhaustion = 30000, premium = true,  type = 'Instant', icon = 'ultimateicestrike',      mana = 100,    level = 100,soul = 0, group = {[1] = 4000},               vocations = {2, 6}},
    ['Ice Wave'] =                 {id = 121, words = 'exevo frigo hur',       exhaustion = 4000,  premium = false, type = 'Instant', icon = 'icewave',                mana = 25,     level = 18, soul = 0, group = {[1] = 2000},               vocations = {2, 6}},
    ['Strong Ice Wave'] =          {id = 43,  words = 'exevo gran frigo hur',  exhaustion = 8000,  premium = true,  type = 'Instant', icon = 'strongicewave',          mana = 170,    level = 40, soul = 0, group = {[1] = 2000},               vocations = {2, 6}},
    ['Envenom'] =                  {id = 142, words = 'utori pox',             exhaustion = 40000, premium = true,  type = 'Instant', icon = 'envenom',                mana = 30,     level = 50, soul = 0, group = {[1] = 2000},               vocations = {2, 6}},
    ['Terra Strike'] =             {id = 113, words = 'exori tera',            exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'terrastrike',            mana = 20,     level = 13, soul = 0, group = {[1] = 2000},               vocations = {1, 5, 2, 6}},
    ['Strong Terra Strike'] =      {id = 153, words = 'exori gran tera',       exhaustion = 8000,  premium = true,  type = 'Instant', icon = 'strongterrastrike',      mana = 60,     level = 70, soul = 0, group = {[1] = 2000, [4] = 8000},   vocations = {2, 6}},
    ['Ultimate Terra Strike'] =    {id = 157, words = 'exori max tera',        exhaustion = 30000, premium = true,  type = 'Instant', icon = 'ultimateterrastrike',    mana = 100,    level = 90, soul = 0, group = {[1] = 4000},               vocations = {2, 6}},
    ['Terra Wave'] =               {id = 120, words = 'exevo tera hur',        exhaustion = 4000,  premium = false, type = 'Instant', icon = 'terrawave',              mana = 210,    level = 38, soul = 0, group = {[1] = 2000},               vocations = {2, 6}},
    ['Wrath of Nature'] =          {id = 56,  words = 'exevo gran mas tera',   exhaustion = 40000, premium = true,  type = 'Instant', icon = 'wrathofnature',          mana = 700,    level = 55, soul = 0, group = {[1] = 4000},               vocations = {2, 6}},
    ['Light Healing'] =            {id = 1,   words = 'exura',                 exhaustion = 1000,  premium = false, type = 'Instant', icon = 'lighthealing',           mana = 20,     level = 9,  soul = 0, group = {[2] = 1000},               vocations = {1, 2, 3, 5, 6, 7}},
    ['Wound Cleansing'] =          {id = 123, words = 'exura ico',             exhaustion = 1000,  premium = false, type = 'Instant', icon = 'woundcleansing',         mana = 40,     level = 10, soul = 0, group = {[2] = 1000},               vocations = {4, 8}},
    ['Intense Wound Cleansing'] =  {id = 158, words = 'exura gran ico',        exhaustion = 600000,premium = true,  type = 'Instant', icon = 'intensewoundcleansing',  mana = 200,    level = 80, soul = 0, group = {[2] = 1000},               vocations = {4, 8}},
    ['Cure Bleeding'] =            {id = 144, words = 'exana kor',             exhaustion = 6000,  premium = true,  type = 'Instant', icon = 'curebleeding',           mana = 30,     level = 30, soul = 0, group = {[2] = 1000},               vocations = {4, 8}},
    ['Cure Electrification'] =     {id = 146, words = 'exana vis',             exhaustion = 6000,  premium = true,  type = 'Instant', icon = 'curseelectrification',   mana = 30,     level = 22, soul = 0, group = {[2] = 1000},               vocations = {2, 6}},
    ['Cure Poison'] =              {id = 29,  words = 'exana pox',             exhaustion = 6000,  premium = false, type = 'Instant', icon = 'curepoison',             mana = 30,     level = 10, soul = 0, group = {[2] = 1000},               vocations = {1, 2, 3, 4, 5, 6, 7, 8}},
    ['Cure Burning'] =             {id = 145, words = 'exana flam',            exhaustion = 6000,  premium = true,  type = 'Instant', icon = 'cureburning',            mana = 30,     level = 30, soul = 0, group = {[2] = 1000},               vocations = {2, 6}},
    ['Cure Curse'] =               {id = 147, words = 'exana mort',            exhaustion = 6000,  premium = true,  type = 'Instant', icon = 'curecurse',              mana = 40,     level = 80, soul = 0, group = {[2] = 1000},               vocations = {3, 7}},
    ['Recovery'] =                 {id = 159, words = 'utura',                 exhaustion = 60000, premium = true,  type = 'Instant', icon = 'recovery',               mana = 75,     level = 50, soul = 0, group = {[2] = 1000},               vocations = {4, 8, 3, 7}},
    ['Intense Recovery'] =         {id = 160, words = 'utura gran',            exhaustion = 60000, premium = true,  type = 'Instant', icon = 'intenserecovery',        mana = 165,    level = 100,soul = 0, group = {[2] = 1000},               vocations = {4, 8, 3, 7}},
    ['Salvation'] =                {id = 36,  words = 'exura gran san',        exhaustion = 1000,  premium = true,  type = 'Instant', icon = 'salvation',              mana = 210,    level = 60, soul = 0, group = {[2] = 1000},               vocations = {3, 7}},
    ['Intense Healing'] =          {id = 2,   words = 'exura gran',            exhaustion = 1000,  premium = false, type = 'Instant', icon = 'intensehealing',         mana = 70,     level = 20, soul = 0, group = {[2] = 1000},               vocations = {1, 2, 3, 5, 6, 7}},
    ['Heal Friend'] =              {id = 84,  words = 'exura sio',             exhaustion = 1000,  premium = true,  type = 'Instant', icon = 'healfriend',             mana = 140,    level = 18, soul = 0, group = {[2] = 1000},               vocations = {2, 6}, parameter = true},
    ['Ultimate Healing'] =         {id = 3,   words = 'exura vita',            exhaustion = 1000,  premium = false, type = 'Instant', icon = 'ultimatehealing',        mana = 160,    level = 30, soul = 0, group = {[2] = 1000},               vocations = {1, 2, 5, 6}},
    ['Mass Healing'] =             {id = 82,  words = 'exura gran mas res',    exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'masshealing',            mana = 150,    level = 36, soul = 0, group = {[2] = 1000},               vocations = {2, 6}},
    ['Divine Healing'] =           {id = 125, words = 'exura san',             exhaustion = 1000,  premium = false, type = 'Instant', icon = 'divinehealing',          mana = 160,    level = 35, soul = 0, group = {[2] = 1000},               vocations = {3, 7}},
    ['Light'] =                    {id = 10,  words = 'utevo lux',             exhaustion = 2000,  premium = false, type = 'Instant', icon = 'light',                  mana = 20,     level = 8,  soul = 0, group = {[3] = 2000},               vocations = {1, 2, 3, 4, 5, 6, 7, 8}},
    ['Find Person'] =              {id = 20,  words = 'exiva',                 exhaustion = 2000,  premium = false, type = 'Instant', icon = 'findperson',             mana = 20,     level = 8,  soul = 0, group = {[3] = 2000},               vocations = {1, 2, 3, 4, 5, 6, 7, 8}, parameter = true},
    ['Magic Rope'] =               {id = 76,  words = 'exani tera',            exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'magicrope',              mana = 20,     level = 9,  soul = 0, group = {[3] = 2000},               vocations = {1, 2, 3, 4, 5, 6, 7, 8}},
    ['Levitate'] =                 {id = 81,  words = 'exani hur',             exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'levitate',               mana = 50,     level = 12, soul = 0, group = {[3] = 2000},               vocations = {1, 2, 3, 4, 5, 6, 7, 8}, parameter = true},
    ['Great Light'] =              {id = 11,  words = 'utevo gran lux',        exhaustion = 2000,  premium = false, type = 'Instant', icon = 'greatlight',             mana = 60,     level = 13, soul = 0, group = {[3] = 2000},               vocations = {1, 2, 3, 4, 5, 6, 7, 8}},
    ['Magic Shield'] =             {id = 44,  words = 'utamo vita',            exhaustion = 2000,  premium = false, type = 'Instant', icon = 'magicshield',            mana = 50,     level = 14, soul = 0, group = {[3] = 2000},               vocations = {1, 2, 5, 6}},
    ['Haste'] =                    {id = 6,   words = 'utani hur',             exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'haste',                  mana = 60,     level = 14, soul = 0, group = {[3] = 2000},               vocations = {1, 2, 3, 4, 5, 6, 7, 8}},
    ['Charge'] =                   {id = 131, words = 'utani tempo hur',       exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'charge',                 mana = 100,    level = 25, soul = 0, group = {[3] = 2000},               vocations = {4, 8}},
    ['Swift Foot'] =               {id = 134, words = 'utamo tempo san',       exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'swiftfoot',              mana = 400,    level = 55, soul = 0, group = {[1] = 10000, [3] = 2000},  vocations = {3, 7}},
    ['Challenge'] =                {id = 93,  words = 'exeta res',             exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'challenge',              mana = 30,     level = 20, soul = 0, group = {[3] = 2000},               vocations = {8}},
    ['Strong Haste'] =             {id = 39,  words = 'utani gran hur',        exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'stronghaste',            mana = 100,    level = 20, soul = 0, group = {[3] = 2000},               vocations = {1, 2, 5, 6}},
    ['Creature Illusion'] =        {id = 38,  words = 'utevo res ina',         exhaustion = 2000,  premium = false, type = 'Instant', icon = 'creatureillusion',       mana = 100,    level = 23, soul = 0, group = {[3] = 2000},               vocations = {1, 2, 5, 6}, parameter = true},
    ['Ultimate Light'] =           {id = 75,  words = 'utevo vis lux',         exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'ultimatelight',          mana = 140,    level = 26, soul = 0, group = {[3] = 2000},               vocations = {1, 2, 5, 6}},
    ['Cancel Invisibility'] =      {id = 90,  words = 'exana ina',             exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'cancelinvisibility',     mana = 200,    level = 26, soul = 0, group = {[3] = 2000},               vocations = {3, 7}},
    ['Invisibility'] =             {id = 45,  words = 'utana vid',             exhaustion = 2000,  premium = false, type = 'Instant', icon = 'invisible',              mana = 440,    level = 35, soul = 0, group = {[3] = 2000},               vocations = {1, 2, 5, 6}},
    ['Sharpshooter'] =             {id = 135, words = 'utito tempo san',       exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'sharpshooter',           mana = 450,    level = 60, soul = 0, group = {[2] = 10000, [3] = 10000}, vocations = {3, 7}},
    ['Protector'] =                {id = 132, words = 'utamo tempo',           exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'protector',              mana = 200,    level = 55, soul = 0, group = {[1] = 10000, [3] = 2000},  vocations = {4, 8}},
    ['Blood Rage'] =               {id = 133, words = 'utito tempo',           exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'bloodrage',              mana = 290,    level = 60, soul = 0, group = {[3] = 2000},               vocations = {4, 8}},
    ['Train Party'] =              {id = 126, words = 'utito mas sio',         exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'trainparty',             mana = 'Var.', level = 32, soul = 0, group = {[3] = 2000},               vocations = {8}},
    ['Protect Party'] =            {id = 127, words = 'utamo mas sio',         exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'protectparty',           mana = 'Var.', level = 32, soul = 0, group = {[3] = 2000},               vocations = {7}},
    ['Heal Party'] =               {id = 128, words = 'utura mas sio',         exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'healparty',              mana = 'Var.', level = 32, soul = 0, group = {[3] = 2000},               vocations = {6}},
    ['Enchant Party'] =            {id = 129, words = 'utori mas sio',         exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'enchantparty',           mana = 'Var.', level = 32, soul = 0, group = {[3] = 2000},               vocations = {5}},
    ['Summon Creature'] =          {id = 9,   words = 'utevo res',             exhaustion = 2000,  premium = false, type = 'Instant', icon = 'summoncreature',         mana = 'Var.', level = 25, soul = 0, group = {[3] = 2000},               vocations = {1, 2, 5, 6}, parameter = true},
    ['Conjure Arrow'] =            {id = 51,  words = 'exevo con',             exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'conjurearrow',           mana = 100,    level = 13, soul = 1, group = {[3] = 2000},               vocations = {3, 7}},
    ['Food'] =                     {id = 42,  words = 'exevo pan',             exhaustion = 2000,  premium = false, type = 'Instant', icon = 'food',                   mana = 120,    level = 14, soul = 1, group = {[3] = 2000},               vocations = {2, 6}},
    ['Conjure Poisoned Arrow'] =   {id = 48,  words = 'exevo con pox',         exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'poisonedarrow',          mana = 130,    level = 16, soul = 2, group = {[3] = 2000},               vocations = {3, 7}},
    ['Conjure Bolt'] =             {id = 79,  words = 'exevo con mort',        exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'conjurebolt',            mana = 140,    level = 17, soul = 2, group = {[3] = 2000},               vocations = {3, 7}},
    ['Conjure Sniper Arrow'] =     {id = 108, words = 'exevo con hur',         exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'sniperarrow',            mana = 160,    level = 24, soul = 3, group = {[3] = 2000},               vocations = {3, 7}},
    ['Conjure Explosive Arrow'] =  {id = 49,  words = 'exevo con flam',        exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'explosivearrow',         mana = 290,    level = 25, soul = 3, group = {[3] = 2000},               vocations = {3, 7}},
    ['Conjure Piercing Bolt'] =    {id = 109, words = 'exevo con grav',        exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'piercingbolt',           mana = 180,    level = 33, soul = 3, group = {[3] = 2000},               vocations = {3, 7}},
    ['Enchant Staff'] =            {id = 92,  words = 'exeta vis',             exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'enchantstaff',           mana = 80,     level = 41, soul = 0, group = {[3] = 2000},               vocations = {5}},
    ['Enchant Spear'] =            {id = 110, words = 'exeta con',             exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'enchantspear',           mana = 350,    level = 45, soul = 3, group = {[3] = 2000},               vocations = {3, 7}},
    ['Conjure Power Bolt'] =       {id = 95,  words = 'exevo con vis',         exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'powerbolt',              mana = 800,    level = 59, soul = 3, group = {[3] = 2000},               vocations = {7}},
    ['Poison Field'] =             {id = 26,  words = 'adevo grav pox',        exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'poisonfield',            mana = 200,    level = 14, soul = 1, group = {[3] = 2000},               vocations = {1, 2, 5, 6}},
    ['Light Magic Missile'] =      {id = 7,   words = 'adori min vis',         exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'lightmagicmissile',      mana = 120,    level = 15, soul = 1, group = {[3] = 2000},               vocations = {1, 2, 5, 6}},
    ['Fire Field'] =               {id = 25,  words = 'adevo grav flam',       exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'firefield',              mana = 240,    level = 15, soul = 1, group = {[3] = 2000},               vocations = {1, 2, 5, 6}},
    ['Fireball'] =                 {id = 15,  words = 'adori flam',            exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'fireball',               mana = 460,    level = 27, soul = 3, group = {[3] = 2000},               vocations = {1, 5}},
    ['Energy Field'] =             {id = 27,  words = 'adevo grav vis',        exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'energyfield',            mana = 320,    level = 18, soul = 2, group = {[3] = 2000},               vocations = {1, 2, 5, 6}},
    ['Stalagmite'] =               {id = 77,  words = 'adori tera',            exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'stalagmite',             mana = 400,    level = 24, soul = 2, group = {[3] = 2000},               vocations = {1, 5, 2, 6}},
    ['Great Fireball'] =           {id = 16,  words = 'adori mas flam',        exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'greatfireball',          mana = 530,    level = 30, soul = 3, group = {[3] = 2000},               vocations = {1, 5}},
    ['Heavy Magic Missile'] =      {id = 8,   words = 'adori vis',             exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'heavymagicmissile',      mana = 350,    level = 25, soul = 2, group = {[3] = 2000},               vocations = {1, 5, 2, 6}},
    ['Poison Bomb'] =              {id = 91,  words = 'adevo mas pox',         exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'poisonbomb',             mana = 520,    level = 25, soul = 2, group = {[3] = 2000},               vocations = {2, 6}},
    ['Firebomb'] =                 {id = 17,  words = 'adevo mas flam',        exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'firebomb',               mana = 600,    level = 27, soul = 3, group = {[3] = 2000},               vocations = {1, 2, 5, 6}},
    ['Soulfire'] =                 {id = 50,  words = 'adevo res flam',        exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'soulfire',               mana = 600,    level = 27, soul = 3, group = {[3] = 2000},               vocations = {1, 2, 5, 6}},
    ['Poison Wall'] =              {id = 32,  words = 'adevo mas grav pox',    exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'poisonwall',             mana = 640,    level = 29, soul = 3, group = {[3] = 2000},               vocations = {1, 2, 5, 6}},
    ['Explosion'] =                {id = 18,  words = 'adevo mas hur',         exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'explosion',              mana = 570,    level = 31, soul = 3, group = {[3] = 2000},               vocations = {1, 2, 5, 6}},
    ['Fire Wall'] =                {id = 28,  words = 'adevo mas grav flam',   exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'firewall',               mana = 780,    level = 33, soul = 3, group = {[3] = 2000},               vocations = {1, 2, 5, 6}},
    ['Energybomb'] =               {id = 55,  words = 'adevo mas vis',         exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'energybomb',             mana = 880,    level = 37, soul = 5, group = {[3] = 2000},               vocations = {1, 5}},
    ['Energy Wall'] =              {id = 33,  words = 'adevo mas grav vis',    exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'energywall',             mana = 1000,   level = 41, soul = 5, group = {[3] = 2000},               vocations = {1, 2, 5, 6}},
    ['Sudden Death'] =             {id = 21,  words = 'adori gran mort',       exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'suddendeath',            mana = 985,    level = 45, soul = 5, group = {[3] = 2000},               vocations = {1, 5}},
    ['Cure Poison Rune'] =         {id = 31,  words = 'adana pox',             exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'antidote',               mana = 200,    level = 15, soul = 1, group = {[3] = 2000},               vocations = {2, 6}},
    ['Intense Healing Rune'] =     {id = 4,   words = 'adura gran',            exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'intensehealingrune',     mana = 240,    level = 15, soul = 2, group = {[3] = 2000},               vocations = {2, 6}},
    ['Ultimate Healing Rune'] =    {id = 5,   words = 'adura vita',            exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'ultimatehealingrune',    mana = 400,    level = 24, soul = 3, group = {[3] = 2000},               vocations = {2, 6}},
    ['Convince Creature'] =        {id = 12,  words = 'adeta sio',             exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'convincecreature',       mana = 200,    level = 16, soul = 3, group = {[3] = 2000},               vocations = {2, 6}},
    ['Animate Dead'] =             {id = 83,  words = 'adana mort',            exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'animatedead',            mana = 600,    level = 27, soul = 5, group = {[3] = 2000},               vocations = {1, 2, 5, 6}},
    ['Chameleon'] =                {id = 14,  words = 'adevo ina',             exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'chameleon',              mana = 600,    level = 27, soul = 2, group = {[3] = 2000},               vocations = {2, 6}},
    ['Destroy Field'] =            {id = 30,  words = 'adito grav',            exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'destroyfield',           mana = 120,    level = 17, soul = 2, group = {[3] = 2000},               vocations = {1, 2, 3, 5, 6, 7}},
    ['Desintegrate'] =             {id = 78,  words = 'adito tera',            exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'desintegrate',           mana = 200,    level = 21, soul = 3, group = {[3] = 2000},               vocations = {1, 2, 3, 5, 6, 7}},
    ['Magic Wall'] =               {id = 86,  words = 'adevo grav tera',       exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'magicwall',              mana = 750,    level = 32, soul = 5, group = {[3] = 2000},               vocations = {1, 5}},
    ['Wild Growth'] =              {id = 94,  words = 'adevo grav vita',       exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'wildgrowth',             mana = 600,    level = 27, soul = 5, group = {[3] = 2000},               vocations = {2, 6}},
    ['Paralyze'] =                 {id = 54,  words = 'adana ani',             exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'paralyze',               mana = 1400,   level = 54, soul = 3, group = {[3] = 2000},               vocations = {2, 6}},
    ['Icicle'] =                   {id = 114, words = 'adori frigo',           exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'icicle',                 mana = 460,    level = 28, soul = 3, group = {[3] = 2000},               vocations = {2, 6}},
    ['Avalanche'] =                {id = 115, words = 'adori mas frigo',       exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'avalanche',              mana = 530,    level = 30, soul = 3, group = {[3] = 2000},               vocations = {2, 6}},
    ['Stone Shower'] =             {id = 116, words = 'adori mas tera',        exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'stoneshower',            mana = 430,    level = 28, soul = 3, group = {[3] = 2000},               vocations = {2, 6}},
    ['Thunderstorm'] =             {id = 117, words = 'adori mas vis',         exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'thunderstorm',           mana = 430,    level = 28, soul = 3, group = {[3] = 2000},               vocations = {1, 5}},
    ['Holy Missile'] =             {id = 130, words = 'adori san',             exhaustion = 2000,  premium = false, type = 'Conjure', icon = 'holymissile',            mana = 350,    level = 27, soul = 3, group = {[3] = 2000},               vocations = {3, 7}},
    -- newest tibia spells
    ['Summon Paladin Familiar'] =  {id = 171, words = 'utevo gran res sac',    exhaustion = 1800000,premium = true, type = 'Instant', icon = 'summonpaladinfamiliar',  mana = 2000,   level = 200,soul = 0, group = {[3] = 2000},               vocations = {7}},
    ['Summon Knight Familiar'] =   {id = 170, words = 'utevo gran res eq',     exhaustion = 1800000,premium = true, type = 'Instant', icon = 'summonknightfamiliar',   mana = 1000,   level = 200,soul = 0, group = {[3] = 2000},               vocations = {8}},
    ['Summon Druid Familiar'] =    {id = 172, words = 'utevo gran res dru',    exhaustion = 1800000,premium = true, type = 'Instant', icon = 'summondruidfamiliar',    mana = 3000,   level = 200,soul = 0, group = {[3] = 2000},              vocations = {6}},
    ['Summon Sorcerer Familiar'] = {id = 173, words = 'utevo gran res eq',     exhaustion = 1800000,premium = true, type = 'Instant', icon = 'summonsorcererfamiliar', mana = 3000,   level = 200,soul = 0, group = {[3] = 2000},                vocations = {5}},
    ['Chivalrous Challenge'] =     {id = 101, words = "exeta amp res",         exhaustion = 2000,  premium = true,  type = 'Instant', icon = 'chivalrouschallange',    mana = 80,     level = 150,soul = 0, group = {[3] = 2000},               vocations = {8}},
    ['Fair Wound Cleansing'] =     {id = 102, words = 'exura med ico',         exhaustion = 1000,  premium = true,  type = 'Instant', icon = 'fairwoundcleansing',     mana = 90,     level = 300,soul = 0, group = {[2] = 1000},               vocations = {8}},
    ['Conjure Wand of Darkness'] = {id = 92, words = 'exevo gran mort',        exhaustion = 1800000,premium = true, type = 'Conjure', icon = 'conjurewandofdarkness',  mana = 250,    level = 41, soul = 0, group = {[3] = 2000},               vocations = {1, 5}},
    ['Expose Weakness'] =          {id = 106, words = 'exori moe',             exhaustion = 12000, premium = true,  type = 'Instant', icon = 'exposeweakness',        mana = 400,    level = 275,soul = 0, group = {[5] = 12000, [3] = 2000},  vocations = {1, 5}},
    ['Sap Strenght'] =             {id = 105, words = 'exori kor',             exhaustion = 12000, premium = true,  type = 'Instant', icon = 'sapstrenght',           mana = 300,    level = 175,soul = 0, group = {[5] = 12000, [3] = 2000},  vocations = {1, 5}},
    ['Great Fire Wave'] =          {id = 163, words = 'exevo gran flam hur',   exhaustion = 4000,  premium = true,  type = 'Instant', icon = 'greatfirewave',         mana = 120,    level = 38, soul = 0, group = {[1] = 2000},               vocations = {1, 5}},
    ['Restoration'] =              {id = 103, words = "exura max vita",        exhaustion = 6000,  premium = true,  type = 'Instant', icon = 'restoration',            mana = 260,    level = 300,soul = 0, group = {[2] = 1000},               vocations = {1, 2, 5, 6}},
    ["Nature's Embrace"] =         {id = 101, words = 'exura gran sio',        exhaustion = 60000, premium = true,  type = 'Instant', icon = 'naturesembrace',         mana = 400,    level = 300,soul = 0, group = {[2] = 1000},               vocations = {2, 6}, parameter = true},
    ['Divine Dazzle'] =            {id = 101, words = 'exana amp res',         exhaustion = 16000, premium = true,  type = 'Instant', icon = 'divinedazzle',           mana = 80,     level = 250,soul = 0, group = {[3] = 2000},               vocations = {3, 7}},
    -- Super Promotions (Level 400+)
    ['Infernal Cataclysm'] =       {id = 198, words = 'exevo max flam',        exhaustion = 16000, premium = true,  type = 'Instant', icon = 'infernalcataclysm',      mana = 950,    level = 400,soul = 0, group = {[1] = 2000},               vocations = {11}, description = 'Super Promotion (Inferno Sorcerer): Explosive 3x3 fire burst with heavy burn.'},
    ['Pyre Overdrive'] =           {id = 199, words = 'utamo gran flam',       exhaustion = 45000, premium = true,  type = 'Instant', icon = 'pyreoverdrive',          mana = 450,    level = 420,soul = 0, group = {[3] = 2000},               vocations = {11}, description = 'Super Promotion (Inferno Sorcerer): +12 Magic Level, +10% Crit Chance and +15% Crit Damage for 12s.'},
    ['Abyssal Singularity'] =      {id = 200, words = 'exevo max mort',        exhaustion = 14000, premium = true,  type = 'Instant', icon = 'abyssalsingularity',     mana = 900,    level = 400,soul = 0, group = {[1] = 2000},               vocations = {12}, description = 'Super Promotion (Void Sorcerer): Death + Energy implosion that curses targets and siphons mana.'},
    ['Aegis of the Void'] =        {id = 201, words = 'utamo gran vita',       exhaustion = 45000, premium = true,  type = 'Instant', icon = 'aegisofthevoid',         mana = 500,    level = 420,soul = 0, group = {[3] = 2000},               vocations = {12}, description = 'Super Promotion (Void Sorcerer): -18% incoming damage, +8% Mana Leech and haste for 12s.'},
    ['Sanctuary Bloom'] =          {id = 202, words = 'exura max sio',         exhaustion = 14000, premium = true,  type = 'Instant', icon = 'sanctuarybloom',         mana = 650,    level = 400,soul = 0, group = {[2] = 1000},               vocations = {13}, description = 'Super Promotion (Terra Druid): 3x3 mass heal that cleanses debuffs and grants regeneration.'},
    ['Verdant Tempest'] =          {id = 203, words = 'exevo max tera',        exhaustion = 16000, premium = true,  type = 'Instant', icon = 'verdanttempest',         mana = 880,    level = 420,soul = 0, group = {[1] = 2000},               vocations = {13}, description = 'Super Promotion (Terra Druid): 3x3 earth tempest with poison and 50% monster slow.'},
    ['Glacial Shatter'] =          {id = 204, words = 'exevo max frigo',       exhaustion = 18000, premium = true,  type = 'Instant', icon = 'glacialshatter',         mana = 950,    level = 400,soul = 0, group = {[1] = 2000},               vocations = {14}, description = 'Super Promotion (Frost Druid): 3x3 cryogenic nuke with 40% monster chill slow.'},
    ['Permafrost Surge'] =         {id = 205, words = 'utani gran frigo',      exhaustion = 40000, premium = true,  type = 'Instant', icon = 'permafrostsurge',        mana = 420,    level = 420,soul = 0, group = {[3] = 2000},               vocations = {14}, description = 'Super Promotion (Frost Druid): +10 Magic Level, +8% Crit Chance, +12% Crit Damage and high haste.'},
    ['Judgement Volley'] =         {id = 206, words = 'exevo max san',         exhaustion = 10000, premium = true,  type = 'Instant', icon = 'judgementvolley',        mana = 420,    level = 400,soul = 0, group = {[1] = 2000},               vocations = {15}, description = 'Super Promotion (Holy Paladin): Empowered 3x3 holy barrage.'},
    ['Radiant Focus'] =            {id = 207, words = 'utito gran san',        exhaustion = 45000, premium = true,  type = 'Instant', icon = 'radiantfocus',           mana = 380,    level = 420,soul = 0, group = {[3] = 2000},               vocations = {15}, description = 'Super Promotion (Holy Paladin): +18% Distance, +10% Crit Chance, +15% Crit Damage and haste without healing lock.'},
    ['Aegis Benediction'] =        {id = 208, words = 'exura max san',         exhaustion = 8000,  premium = true,  type = 'Instant', icon = 'aegisbenediction',       mana = 320,    level = 400,soul = 0, group = {[2] = 1000},               vocations = {16}, description = 'Super Promotion (Iron Paladin): Strong heal, mana restore, cleanse and -15% damage taken for 5s.'},
    ['Sanctified Spearstorm'] =    {id = 209, words = 'exori max con',         exhaustion = 8000,  premium = true,  type = 'Instant', icon = 'sanctifiedspearstorm',   mana = 220,    level = 420,soul = 0, group = {[1] = 2000},               vocations = {16}, description = 'Super Promotion (Iron Paladin): Hybrid Physical + Holy spear strike that heals the caster.'},
    ['Cataclysmic Cleave'] =       {id = 210, words = 'exori max',             exhaustion = 10000, premium = true,  type = 'Instant', icon = 'cataclysmiccleave',      mana = 380,    level = 400,soul = 0, group = {[1] = 2000},               vocations = {17}, description = 'Super Promotion (Blood Knight): Massive 2x2 cleave inflicting bleeding.'},
    ['Warlord Frenzy'] =           {id = 211, words = 'utito gran tempo',      exhaustion = 45000, premium = true,  type = 'Instant', icon = 'warlordfrenzy',          mana = 340,    level = 420,soul = 0, group = {[3] = 2000},               vocations = {17}, description = 'Super Promotion (Blood Knight): +30% Melee, +10% Crit Chance, +20% Crit Damage and +6% Life Leech for 10s.'},
    ['Iron Bastion'] =             {id = 212, words = 'exeta gran res',        exhaustion = 12000, premium = true,  type = 'Instant', icon = 'ironbastion',            mana = 280,    level = 400,soul = 0, group = {[3] = 2000},               vocations = {18}, description = 'Super Promotion (Templar Knight): 2x2 taunt, +15% Shielding, regeneration and -20% damage taken for 6s.'},
    ['Sovereign Retribution'] =    {id = 213, words = 'exori max shield',      exhaustion = 10000, premium = true,  type = 'Instant', icon = 'sovereignretribution',   mana = 260,    level = 420,soul = 0, group = {[1] = 2000},               vocations = {18}, description = 'Super Promotion (Templar Knight): Holy shockwave scaling with Shielding + Max HP and slowing monsters.'},
    -- Super Promotions Expansion (Level 440-620)
    ['Scorching Lance'] = {id = 179, words = 'exori ignis', exhaustion = 6000, premium = true, type = 'Instant', icon = 'scorchinglance', mana = 240, level = 440, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {11}, description = 'Super Promotion (Inferno Sorcerer): Focused solar lance dealing heavy fire damage and 4s intense burn.'},
    ['Solar Flare Wave'] = {id = 180, words = 'exevo ignis hur', exhaustion = 10000, premium = true, type = 'Instant', icon = 'solarflarewave', mana = 420, level = 475, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {11}, description = 'Super Promotion (Inferno Sorcerer): Wide cone of fire scorching enemies and exposing them to +10% Fire damage for 5s.'},
    ['Phoenix Mantle'] = {id = 181, words = 'utamo ignis', exhaustion = 38000, premium = true, type = 'Instant', icon = 'phoenixmantle', mana = 520, level = 510, soul = 4, group = {[3] = 2000}, parameter = false, vocations = {11}, description = 'Super Promotion (Inferno Sorcerer): +10 ML, +8% Crit Chance, +12% Fire damage and ember burst heal for 10s.'},
    ['Cinder Meteor'] = {id = 182, words = 'exevo meteor flam', exhaustion = 16000, premium = true, type = 'Instant', icon = 'cindermeteor', mana = 780, level = 545, soul = 4, group = {[1] = 2000}, parameter = false, vocations = {11}, description = 'Super Promotion (Inferno Sorcerer): Calls a blazing meteor onto the target area with a delayed secondary blast.'},
    ['Magma Fissure'] = {id = 183, words = 'exevo gran ignis lux', exhaustion = 20000, premium = true, type = 'Instant', icon = 'magmafissure', mana = 920, level = 580, soul = 6, group = {[1] = 2000}, parameter = false, vocations = {11}, description = 'Super Promotion (Inferno Sorcerer): Piercing 7-tile magma beam igniting everything in its path.'},
    ['Supernova Apocalypse'] = {id = 184, words = 'exevo ultimas flam', exhaustion = 36000, premium = true, type = 'Instant', icon = 'supernovaapocalypse', mana = 1450, level = 620, soul = 10, group = {[1] = 2000}, parameter = false, vocations = {11}, description = 'Super Promotion (Inferno Sorcerer): Ultimate 5x5 twin-ring solar cataclysm.'},
    ['Rift Bolt'] = {id = 185, words = 'exori umbra', exhaustion = 6000, premium = true, type = 'Instant', icon = 'riftbolt', mana = 230, level = 440, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {12}, description = 'Super Promotion (Void Sorcerer): Hybrid Death + Energy bolt restoring 45 mana on impact.'},
    ['Entropic Beam'] = {id = 186, words = 'exevo umbra lux', exhaustion = 10000, premium = true, type = 'Instant', icon = 'entropicbeam', mana = 430, level = 475, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {12}, description = 'Super Promotion (Void Sorcerer): Void beam cursing foes and exposing them to +10% Death/Energy damage for 5s.'},
    ['Umbral Pact'] = {id = 187, words = 'utamo umbra', exhaustion = 40000, premium = true, type = 'Instant', icon = 'umbralpact', mana = 480, level = 510, soul = 5, group = {[3] = 2000}, parameter = false, vocations = {12}, description = 'Super Promotion (Void Sorcerer): +12 ML, +6% Mana Leech and +10% Death/Energy for 10s (risk: +10% damage taken).'},
    ['Neural Shatter'] = {id = 188, words = 'exori storm mort', exhaustion = 14000, premium = true, type = 'Instant', icon = 'neuralshatter', mana = 690, level = 545, soul = 4, group = {[1] = 2000}, parameter = false, vocations = {12}, description = 'Super Promotion (Void Sorcerer): Psychokinetic energy wave rattling foes and slowing monsters by 35%.'},
    ['Soul Devourer'] = {id = 189, words = 'exevo drain mort', exhaustion = 22000, premium = true, type = 'Instant', icon = 'souldevourer', mana = 860, level = 580, soul = 6, group = {[1] = 2000}, parameter = false, vocations = {12}, description = 'Super Promotion (Void Sorcerer): 2x2 void implosion draining up to 5 targets to restore 2% max mana per hit.'},
    ['Cosmic Eclipse'] = {id = 190, words = 'exevo ultimas mort', exhaustion = 38000, premium = true, type = 'Instant', icon = 'cosmiceclipse', mana = 1400, level = 620, soul = 10, group = {[1] = 2000}, parameter = false, vocations = {12}, description = 'Super Promotion (Void Sorcerer): Ultimate 5x5 cosmic Death implosion followed by an Energy shockwave.'},
    ['Thorn Pierce'] = {id = 214, words = 'exori silva', exhaustion = 6000, premium = true, type = 'Instant', icon = 'thornpierce', mana = 210, level = 440, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {13}, description = 'Super Promotion (Terra Druid): Living thorns inflicting Earth damage, Poison and siphoning vital heal.'},
    ['Bramble Wave'] = {id = 215, words = 'exevo silva hur', exhaustion = 10000, premium = true, type = 'Instant', icon = 'bramblewave', mana = 390, level = 475, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {13}, description = 'Super Promotion (Terra Druid): Thorny earth wave rooting and slowing monsters by 45% for 3s.'},
    ['Heartwood Sanctuary'] = {id = 216, words = 'utamo silva', exhaustion = 40000, premium = true, type = 'Instant', icon = 'heartwoodsanctuary', mana = 540, level = 510, soul = 4, group = {[3] = 2000}, parameter = false, vocations = {13}, description = 'Super Promotion (Terra Druid): +8 ML, +600 Max HP, high regeneration, +15% Healing and +10% Earth for 10s.'},
    ['Verdant Renewal'] = {id = 217, words = 'exura silva mas', exhaustion = 16000, premium = true, type = 'Instant', icon = 'verdantrenewal', mana = 680, level = 545, soul = 4, group = {[2] = 1000}, parameter = false, vocations = {13}, description = 'Super Promotion (Terra Druid): Powerful 3x3 nature surge healing allies and purging all harmful statuses.'},
    ['Gaia Wrath'] = {id = 218, words = 'exevo gran silva', exhaustion = 22000, premium = true, type = 'Instant', icon = 'gaiawrath', mana = 900, level = 580, soul = 6, group = {[1] = 2000}, parameter = false, vocations = {13}, description = 'Super Promotion (Terra Druid): Violent 3x3 earth eruption restoring 10% of the casters max HP.'},
    ['Worldtree Cataclysm'] = {id = 219, words = 'exevo ultimas tera', exhaustion = 36000, premium = true, type = 'Instant', icon = 'worldtreecataclysm', mana = 1380, level = 620, soul = 10, group = {[1] = 2000}, parameter = false, vocations = {13}, description = 'Super Promotion (Terra Druid): Ultimate 5x5 nature upheaval damaging and poisoning enemies while healing nearby allies.'},
    ['Cryo Lance'] = {id = 220, words = 'exori glacies', exhaustion = 6000, premium = true, type = 'Instant', icon = 'cryolance', mana = 220, level = 440, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {14}, description = 'Super Promotion (Frost Druid): Piercing ice lance dealing focused Ice damage and chilling monsters (-30% speed).'},
    ['Glacial Cone'] = {id = 221, words = 'exevo glacies hur', exhaustion = 10000, premium = true, type = 'Instant', icon = 'glacialcone', mana = 410, level = 475, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {14}, description = 'Super Promotion (Frost Druid): Sweeping ice cone heavily damaging and chilling monsters by 45%.'},
    ['Permafrost Armor'] = {id = 222, words = 'utamo glacies', exhaustion = 40000, premium = true, type = 'Instant', icon = 'permafrostarmor', mana = 490, level = 510, soul = 4, group = {[3] = 2000}, parameter = false, vocations = {14}, description = 'Super Promotion (Frost Druid): Crystalline armor granting +6 ML, +500 Max HP and -15% damage taken for 8s.'},
    ['Hailstone Barrage'] = {id = 223, words = 'exevo hail frigo', exhaustion = 14000, premium = true, type = 'Instant', icon = 'hailstonebarrage', mana = 740, level = 545, soul = 4, group = {[1] = 2000}, parameter = false, vocations = {14}, description = 'Super Promotion (Frost Druid): Twin-wave 2x2 hailstorm striking the target location twice.'},
    ['Rime Cascade'] = {id = 224, words = 'exevo gran glacies', exhaustion = 20000, premium = true, type = 'Instant', icon = 'rimecascade', mana = 890, level = 580, soul = 6, group = {[1] = 2000}, parameter = false, vocations = {14}, description = 'Super Promotion (Frost Druid): 7-tile glacial beam dealing +12% shatter bonus damage to chilled targets.'},
    ['Absolute Borealis'] = {id = 225, words = 'exevo ultimas frigo', exhaustion = 36000, premium = true, type = 'Instant', icon = 'absoluteborealis', mana = 1420, level = 620, soul = 10, group = {[1] = 2000}, parameter = false, vocations = {14}, description = 'Super Promotion (Frost Druid): Ultimate 5x5 double-wave blizzard freezing monsters (-50% speed).'},
    ['Seraphic Arrow'] = {id = 226, words = 'exori seraph con', exhaustion = 5000, premium = true, type = 'Instant', icon = 'seraphicarrow', mana = 160, level = 440, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {15}, description = 'Super Promotion (Holy Paladin): Precision radiant bolt dealing Physical + Holy damage and applying +8% Holy/Phys vulnerability for 5s.'},
    ['Luminous Cascade'] = {id = 227, words = 'exevo lux san', exhaustion = 10000, premium = true, type = 'Instant', icon = 'luminouscascade', mana = 310, level = 475, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {15}, description = 'Super Promotion (Holy Paladin): Directional sacred light wave blasting foes and healing the caster.'},
    ['Archangel Valor'] = {id = 228, words = 'utito seraph san', exhaustion = 42000, premium = true, type = 'Instant', icon = 'archangelvalor', mana = 420, level = 510, soul = 4, group = {[3] = 2000}, parameter = false, vocations = {15}, description = 'Super Promotion (Holy Paladin): +20% Distance, +12% Crit Chance, +18% Crit Damage and +8% Holy proc for 10s without healing lock.'},
    ['Divine Lance'] = {id = 229, words = 'exori gran san', exhaustion = 12000, premium = true, type = 'Instant', icon = 'divinelance', mana = 360, level = 545, soul = 4, group = {[1] = 2000}, parameter = false, vocations = {15}, description = 'Super Promotion (Holy Paladin): High-velocity radiant lance piercing physical armor cleanly.'},
    ['Solar Judgement'] = {id = 230, words = 'exevo gran seraph san', exhaustion = 20000, premium = true, type = 'Instant', icon = 'solarjudgement', mana = 580, level = 580, soul = 6, group = {[1] = 2000}, parameter = false, vocations = {15}, description = 'Super Promotion (Holy Paladin): Celestial 3x3 holy barrage followed by a secondary sunburst.'},
    ['Heaven Decree'] = {id = 231, words = 'exevo ultimas san', exhaustion = 34000, premium = true, type = 'Instant', icon = 'heavendecree', mana = 880, level = 620, soul = 8, group = {[1] = 2000}, parameter = false, vocations = {15}, description = 'Super Promotion (Holy Paladin): Ultimate 5x5 sacred judgement smiting all foes and healing nearby allies.'},
    ['Sentinel Javelin'] = {id = 232, words = 'exori sentinel con', exhaustion = 5000, premium = true, type = 'Instant', icon = 'sentineljavelin', mana = 150, level = 440, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {16}, description = 'Super Promotion (Iron Paladin): Armored spear strike slowing monsters by 35% and healing the caster.'},
    ['Sanctified Wall'] = {id = 233, words = 'exeta sentinel res', exhaustion = 12000, premium = true, type = 'Instant', icon = 'sanctifiedwall', mana = 260, level = 475, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {16}, description = 'Super Promotion (Iron Paladin): 2x2 shockwave challenging surrounding monsters and restoring 180 mana.'},
    ['Ironwarden Stance'] = {id = 234, words = 'utamo sentinel', exhaustion = 42000, premium = true, type = 'Instant', icon = 'ironwardenstance', mana = 390, level = 510, soul = 4, group = {[3] = 2000}, parameter = false, vocations = {16}, description = 'Super Promotion (Iron Paladin): +15% Distance, +25% Shielding, +600 Max HP, -18% damage taken and +8% Reflect for 8s (-15 speed).'},
    ['Vanguard Purification'] = {id = 235, words = 'exura sentinel san', exhaustion = 14000, premium = true, type = 'Instant', icon = 'vanguardpurification', mana = 360, level = 545, soul = 4, group = {[2] = 1000}, parameter = false, vocations = {16}, description = 'Super Promotion (Iron Paladin): 2x2 group heal cleansing debuffs and restoring +200 mana to the caster.'},
    ['Bulwark Cannon'] = {id = 236, words = 'exori bastion con', exhaustion = 18000, premium = true, type = 'Instant', icon = 'bulwarkcannon', mana = 460, level = 580, soul = 5, group = {[1] = 2000}, parameter = false, vocations = {16}, description = 'Super Promotion (Iron Paladin): 5-tile heavy beam scaling with Shielding + Distance and holy impact.'},
    ['Colossus Judgement'] = {id = 237, words = 'exevo ultimas warden', exhaustion = 32000, premium = true, type = 'Instant', icon = 'colossusjudgement', mana = 720, level = 620, soul = 8, group = {[1] = 2000}, parameter = false, vocations = {16}, description = 'Super Promotion (Iron Paladin): 3x3 seismic Holy + Physical shockwave granting 4s Warden Ward (-15% damage taken).'},
    ['Hemorrhage Strike'] = {id = 238, words = 'exori sanguis', exhaustion = 5000, premium = true, type = 'Instant', icon = 'hemorrhagestrike', mana = 170, level = 440, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {17}, description = 'Super Promotion (Blood Knight): Savage weapon strike inflicting deep bleeding and draining 5% HP on hit.'},
    ['Reaver Whirlwind'] = {id = 239, words = 'exori gran sanguis', exhaustion = 9000, premium = true, type = 'Instant', icon = 'reaverwhirlwind', mana = 290, level = 475, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {17}, description = 'Super Promotion (Blood Knight): Spinning 2x2 cleave dealing +18% bonus execution slash against foes below 40% HP.'},
    ['Bloodlust Ascendant'] = {id = 240, words = 'utito sanguis', exhaustion = 42000, premium = true, type = 'Instant', icon = 'bloodlustascendant', mana = 360, level = 510, soul = 5, group = {[3] = 2000}, parameter = false, vocations = {17}, description = 'Super Promotion (Blood Knight): +22% Melee, +12% Crit, +8% Life Leech and +14% Execute for 8s (risk: +12% damage taken).'},
    ['Savage Leap'] = {id = 241, words = 'exori rush', exhaustion = 12000, premium = true, type = 'Instant', icon = 'savageleap', mana = 260, level = 545, soul = 3, group = {[1] = 2000}, parameter = false, vocations = {17}, description = 'Super Promotion (Blood Knight): Brutal forward sweep crushing enemies in front while surging +40 speed for 3s.'},
    ['Crimson Guillotine'] = {id = 242, words = 'exori decimate', exhaustion = 18000, premium = true, type = 'Instant', icon = 'crimsonguillotine', mana = 450, level = 580, soul = 6, group = {[1] = 2000}, parameter = false, vocations = {17}, description = 'Super Promotion (Blood Knight): Executioner blow dealing massive extra Physical cleave vs wounded foes.'},
    ['Carnage Apocalypse'] = {id = 243, words = 'exori ultimas gore', exhaustion = 34000, premium = true, type = 'Instant', icon = 'carnageapocalypse', mana = 680, level = 620, soul = 8, group = {[1] = 2000}, parameter = false, vocations = {17}, description = 'Super Promotion (Blood Knight): Twin-wave 3x3 crimson devastation draining life per target struck.'},
    ['Aegis Bash'] = {id = 244, words = 'exori aegis', exhaustion = 5000, premium = true, type = 'Instant', icon = 'aegisbash', mana = 140, level = 440, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {18}, description = 'Super Promotion (Templar Knight): Shield + weapon strike scaling with Shielding and forcing monster aggro.'},
    ['Templar Decree'] = {id = 245, words = 'exeta max res', exhaustion = 10000, premium = true, type = 'Instant', icon = 'templardecree', mana = 240, level = 475, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {18}, description = 'Super Promotion (Templar Knight): 3x3 sacred shockwave taunting all monsters and chilling them (-30% speed).'},
    ['Radiant Citadel'] = {id = 246, words = 'utamo citadel', exhaustion = 42000, premium = true, type = 'Instant', icon = 'radiantcitadel', mana = 340, level = 510, soul = 4, group = {[3] = 2000}, parameter = false, vocations = {18}, description = 'Super Promotion (Templar Knight): +30% Shielding, +750 Max HP, -18% damage taken and +12% Physical Reflect for 8s.'},
    ['Consecrated Recovery'] = {id = 247, words = 'exura citadel ico', exhaustion = 14000, premium = true, type = 'Instant', icon = 'consecratedrecovery', mana = 300, level = 545, soul = 4, group = {[2] = 1000}, parameter = false, vocations = {18}, description = 'Super Promotion (Templar Knight): Knight emergency recovery scaling with Max HP and cleansing Bleed/Poison/Paralyze.'},
    ['Justiciar Hammer'] = {id = 248, words = 'exori justiciar', exhaustion = 16000, premium = true, type = 'Instant', icon = 'justiciarhammer', mana = 390, level = 580, soul = 6, group = {[1] = 2000}, parameter = false, vocations = {18}, description = 'Super Promotion (Templar Knight): Directional crusade shockwave smashing enemies and healing nearby allies.'},
    ['Sovereign Crusade'] = {id = 249, words = 'exori ultimas aegis', exhaustion = 34000, premium = true, type = 'Instant', icon = 'sovereigncrusade', mana = 640, level = 620, soul = 8, group = {[1] = 2000}, parameter = false, vocations = {18}, description = 'Super Promotion (Templar Knight): Ultimate 3x3 holy dome scaling with Max HP + Shielding and granting 5s Templar Bastion.'},

  }--[[,

  ['Sample'] = {
    ['Wind Walk'] =                {id = 1, words = 'windwalk',        description = 'Run at enormous speed.',          exhaustion = 2000,  premium = false, type = 'Instant', icon = 1,  mana = 50,     level = 10, soul = 0, group = {[3] = 2000}, vocations = {1, 2}},
    ['Fire Breath'] =              {id = 2, words = 'firebreath',      description = 'A strong firewave.',              exhaustion = 2000,  premium = false, type = 'Instant', icon = 2,  mana = 350,    level = 27, soul = 0, group = {[1] = 2000}, vocations = {4, 8}},
    ['Moonglaives'] =              {id = 3, words = 'moonglaives',     description = 'Throw moonglaives around you.',   exhaustion = 2000,  premium = false, type = 'Instant', icon = 3,  mana = 90,     level = 55, soul = 0, group = {[1] = 2000}, vocations = {3, 7}},
    ['Critical Strike'] =          {id = 4, words = 'criticalstrike',  description = 'Land a critical strike.',         exhaustion = 2000,  premium = false, type = 'Instant', icon = 4,  mana = 350,    level = 27, soul = 0, group = {[1] = 2000}, vocations = {3, 4, 7, 8}},
    ['Firefly'] =                  {id = 5, words = 'firefly',         description = 'Summon a angry firefly',          exhaustion = 2000,  premium = false, type = 'Instant', icon = 5,  mana = 350,    level = 27, soul = 0, group = {[1] = 2000}, vocations = {1, 2, 5, 6}}
  }]]
}

-- ['const_name'] =       {client_id, TFS_id}
-- Conversion from TFS icon id to the id used by client (icons.png order)  
SpellIcons = {
  -- Super Promotion spells (using verified sprites 1..139 in defaultspells.png)
  ['infernalcataclysm']         = {49, 198},
  ['pyreoverdrive']             = {55, 199},
  ['abyssalsingularity']        = {54, 200},
  ['aegisofthevoid']            = {124, 201},
  ['sanctuarybloom']            = {9, 202},
  ['verdanttempest']            = {48, 203},
  ['glacialshatter']            = {50, 204},
  ['permafrostsurge']           = {102, 205},
  ['judgementvolley']           = {40, 206},
  ['radiantfocus']              = {121, 207},
  ['aegisbenediction']          = {60, 208},
  ['sanctifiedspearstorm']      = {59, 209},
  ['cataclysmiccleave']         = {22, 210},
  ['warlordfrenzy']             = {96, 211},
  ['ironbastion']               = {97, 212},
  ['sovereignretribution']      = {122, 213},
  ['scorchinglance'] = {28, 179},
  ['solarflarewave'] = {136, 180},
  ['phoenixmantle'] = {55, 181},
  ['cindermeteor'] = {67, 182},
  ['magmafissure'] = {27, 183},
  ['supernovaapocalypse'] = {49, 184},
  ['riftbolt'] = {38, 185},
  ['entropicbeam'] = {51, 186},
  ['umbralpact'] = {133, 187},
  ['neuralshatter'] = {56, 188},
  ['souldevourer'] = {54, 189},
  ['cosmiceclipse'] = {52, 190},
  ['thornpierce'] = {37, 214},
  ['bramblewave'] = {47, 215},
  ['heartwoodsanctuary'] = {138, 216},
  ['verdantrenewal'] = {9, 217},
  ['gaiawrath'] = {61, 218},
  ['worldtreecataclysm'] = {48, 219},
  ['cryolance'] = {34, 220},
  ['glacialcone'] = {46, 221},
  ['permafrostarmor'] = {124, 222},
  ['hailstonebarrage'] = {92, 223},
  ['rimecascade'] = {45, 224},
  ['absoluteborealis'] = {50, 225},
  ['seraphicarrow'] = {76, 226},
  ['luminouscascade'] = {53, 227},
  ['archangelvalor'] = {121, 228},
  ['divinelance'] = {39, 229},
  ['solarjudgement'] = {139, 230},
  ['heavendecree'] = {40, 231},
  ['sentineljavelin'] = {104, 232},
  ['sanctifiedwall'] = {131, 233},
  ['ironwardenstance'] = {122, 234},
  ['vanguardpurification'] = {60, 235},
  ['bulwarkcannon'] = {123, 236},
  ['colossusjudgement'] = {59, 237},
  ['hemorrhagestrike'] = {23, 238},
  ['reaverwhirlwind'] = {21, 239},
  ['bloodlustascendant'] = {96, 240},
  ['savageleap'] = {98, 241},
  ['crimsonguillotine'] = {24, 242},
  ['carnageapocalypse'] = {22, 243},
  ['aegisbash'] = {25, 244},
  ['templardecree'] = {97, 245},
  ['radiantcitadel'] = {122, 246},
  ['consecratedrecovery'] = {132, 247},
  ['justiciarhammer'] = {20, 248},
  ['sovereigncrusade'] = {131, 249},
  -- new tibia spells, server owners - you will probably need to adjust TFS_id
  ['summonsorcererfamiliar']    = {130, 173},
  ['summondruidfamiliar']       = {129, 172},
  ['summonpaladinfamiliar']     = {127, 171},
  ['summonknightfamiliar']      = {128, 170},
  ['exposeweakness']            = {134, 106},
  ['sapstrenght']               = {135, 105},
  ['restoration']               = {137, 103},
  ['fairwoundcleansing']        = {132, 102},
  ['chivalrouschallange']       = {131, 101},
  ["naturesembrace"]            = {138, 101},
  ['divinedazzle']              = {139, 101},
  ['greatfirewave']             = {136, 100},
  ['conjurewandofdarkness']     = {133, 92},
  -- old spells
  ['intenserecovery']           = {16, 160},
  ['recovery']                  = {15, 159},
  ['intensewoundcleansing']     = {4, 158},
  ['ultimateterrastrike']       = {37, 157},
  ['ultimateicestrike']         = {34, 156},
  ['ultimateenergystrike']      = {31, 155},
  ['ultimateflamestrike']       = {28, 154},
  ['strongterrastrike']         = {36, 153},
  ['strongicestrike']           = {33, 152},
  ['strongenergystrike']        = {30, 151},
  ['strongflamestrike']         = {27, 150},
  ['lightning']                 = {51, 149},
  ['physicalstrike']            = {17, 148},
  ['curecurse']                 = {11, 147},
  ['curseelectrification']      = {14, 146},
  ['cureburning']               = {13, 145},
  ['curebleeding']              = {12, 144},
  ['holyflash']                 = {53, 143},
  ['envenom']                   = {58, 142},
  ['inflictwound']              = {57, 141},
  ['electrify']                 = {56, 140},
  ['curse']                     = {54, 139},
  ['ignite']                    = {55, 138},
  -- [[ 136 / 137 Unknown ]]
  ['sharpshooter']              = {121, 135},
  ['swiftfoot']                 = {119, 134},
  ['bloodrage']                 = {96, 133},
  ['protector']                 = {122, 132},
  ['charge']                    = {98, 131},
  ['holymissile']               = {76, 130},
  ['enchantparty']              = {113, 129},
  ['healparty']                 = {126, 128},
  ['protectparty']              = {123, 127},
  ['trainparty']                = {120, 126},
  ['divinehealing']             = {2, 125},
  ['divinecaldera']             = {40, 124},
  ['woundcleansing']            = {3, 123},
  ['divinemissile']             = {39, 122},
  ['icewave']                   = {45, 121},
  ['terrawave']                 = {47, 120},
  ['rageoftheskies']            = {52, 119},
  ['eternalwinter']             = {50, 118},
  ['thunderstorm']              = {63, 117},
  ['stoneshower']               = {65, 116},
  ['avalanche']                 = {92, 115},
  ['icicle']                    = {75, 114},
  ['terrastrike']               = {35, 113},
  ['icestrike']                 = {32, 112},
  ['etherealspear']             = {18, 111},
  ['enchantspear']              = {104, 110},
  ['piercingbolt']              = {110, 109},
  ['sniperarrow']               = {112, 108},
  ['whirlwindthrow']            = {19, 107},
  ['groundshaker']              = {25, 106},
  ['fierceberserk']             = {22, 105},
  -- [[ 96 - 104 Unknown ]]
  ['powerbolt']                 = {108, 95},
  ['wildgrowth']                = {61, 94},
  ['challenge']                 = {97, 93},
  ['enchantstaff']              = {103, 92},
  ['poisonbomb']                = {70, 91},
  ['cancelinvisibility']        = {95, 90},
  ['flamestrike']               = {26, 89},
  ['energystrike']              = {29, 88},
  ['deathstrike']               = {38, 87},
  ['magicwall']                 = {72, 86},
  ['healfriend']                = {8, 84},
  ['animatedead']               = {93, 83},
  ['masshealing']               = {9, 82},
  ['levitate']                  = {125, 81},
  ['berserk']                   = {21, 80},
  ['conjurebolt']               = {107, 79},
  ['desintegrate']              = {88, 78},
  ['stalagmite']                = {66, 77},
  ['magicrope']                 = {105, 76},
  ['ultimatelight']             = {115, 75},
  -- [[ 71 - 64 TFS House Commands ]]
  -- [[ 63 - 70 Unknown ]]
  ['annihilation']              = {24, 62},
  ['brutalstrike']              = {23, 61},
  -- [[ 60 Unknown ]]
  ['frontsweep']                = {20, 59},
  -- [[ 58 Unknown ]]
  ['strongetherealspear']       = {59, 57},
  ['wrathofnature']             = {48, 56},
  ['energybomb']                = {86, 55},
  ['paralyze']                  = {71, 54},
  --  [[ 53 Unknown ]]
  --  [[ 52 TFS Retrieve Friend ]]
  ['conjurearrow']              = {106, 51},
  ['soulfire']                  = {67, 50},
  ['explosivearrow']            = {109, 49},
  ['poisonedarrow']             = {111, 48},
  -- [[ 46 / 47 Unknown ]]
  ['invisible']                 = {94, 45},
  ['magicshield']               = {124, 44},
  ['strongicewave']             = {46, 43},
  ['food']                      = {99, 42},
  -- [[ 40 / 41 Unknown ]]
  ['stronghaste']               = {102, 39},
  ['creatureillusion']          = {100, 38},
  -- [[ 37 TFS Move ]]
  ['salvation']                 = {60, 36},
  -- [[ 34 / 35 Unknown ]]
  ['energywall']                = {84, 33},
  ['poisonwall']                = {68, 32},
  ['antidote']                  = {10, 31},
  ['destroyfield']              = {87, 30},
  ['curepoison']                = {10, 29},
  ['firewall']                  = {80, 28},
  ['energyfield']               = {85, 27},
  ['poisonfield']               = {69, 26},
  ['firefield']                 = {81, 25},
  ['hellscore']                 = {49, 24},
  ['greatenergybeam']           = {42, 23},
  ['energybeam']                = {41, 22},
  ['suddendeath']               = {64, 21},
  ['findperson']                = {114, 20},
  ['firewave']                  = {44, 19},
  ['explosion']                 = {83, 18},
  ['firebomb']                  = {82, 17},
  ['greatfireball']             = {78, 16},
  ['fireball']                  = {79, 15},
  ['chameleon']                 = {91, 14},
  ['energywave']                = {43, 13},
  ['convincecreature']          = {90, 12},
  ['greatlight']                = {116, 11},
  ['light']                     = {117, 10},
  ['summoncreature']            = {118, 9},
  ['heavymagicmissile']         = {77, 8},
  ['lightmagicmissile']         = {73, 7},
  ['haste']                     = {101, 6},
  ['ultimatehealingrune']       = {62, 5},
  ['intensehealingrune']        = {74, 4},
  ['ultimatehealing']           = {1, 3},
  ['intensehealing']            = {7, 2},
  ['lighthealing']              = {6, 1},
}

VocationNames = {
  [1] = 'Sorcerer',
  [2] = 'Druid',
  [3] = 'Paladin',
  [4] = 'Knight',
  [5] = 'Master Sorcerer',
  [6] = 'Elder Druid',
  [7] = 'Royal Paladin',
  [8] = 'Elite Knight',
  [11] = 'Inferno Sorcerer',
  [12] = 'Void Sorcerer',
  [13] = 'Terra Druid',
  [14] = 'Frost Druid',
  [15] = 'Holy Paladin',
  [16] = 'Iron Paladin',
  [17] = 'Blood Knight',
  [18] = 'Templar Knight'
}

SpellGroups = {
  [1] = 'Attack',
  [2] = 'Healing',
  [3] = 'Support',
  [4] = 'Special',
  [5] = 'Cripple'
}

Spells = {}

function Spells.getClientId(spellName)
  local profile = Spells.getSpellProfileByName(spellName)

  local id = SpellInfo[profile][spellName].icon
  if not tonumber(id) and SpellIcons[id] then
    return SpellIcons[id][1]
  end
  return tonumber(id)
end

function Spells.getServerId(spellName)
  local profile = Spells.getSpellProfileByName(spellName)

  local id = SpellInfo[profile][spellName].icon
  if not tonumber(id) and SpellIcons[id] then
    return SpellIcons[id][2]
  end
  return tonumber(id)
end

function Spells.getSpellByName(name)
  return SpellInfo[Spells.getSpellProfileByName(name)][name]
end

function Spells.getSpellByWords(words)
  local words = words:lower():trim()
  for profile,data in pairs(SpellInfo) do
    for k,spell in pairs(data) do
      if spell.words == words then
        return spell, profile, k
      end
    end
  end
  return nil
end

function Spells.getSpellByIcon(iconId)
  for profile,data in pairs(SpellInfo) do
    for k,spell in pairs(data) do
      if spell.id == iconId then
        return spell, profile, k
      end
    end
  end
  return nil
end

function Spells.getSpellIconIds()
  local ids = {}
  for profile,data in pairs(SpellInfo) do
    for k,spell in pairs(data) do
      table.insert(ids, spell.id)
    end
  end
  return ids
end

function Spells.getSpellProfileById(id)
  for profile,data in pairs(SpellInfo) do
    for k,spell in pairs(data) do
      if spell.id == id then
        return profile
      end
    end
  end
  return nil
end

function Spells.getSpellProfileByWords(words)
  for profile,data in pairs(SpellInfo) do
    for k,spell in pairs(data) do
      if spell.words == words then
        return profile
      end
    end
  end
  return nil
end

function Spells.getSpellProfileByName(spellName)
  for profile,data in pairs(SpellInfo) do
    if table.findbykey(data, spellName:trim(), true) then
      return profile
    end
  end
  return nil
end

function Spells.getSpellsByVocationId(vocId)
  local spells = {}
  for profile,data in pairs(SpellInfo) do
    for k,spell in pairs(data) do
      if table.contains(spell.vocations, vocId) then
        table.insert(spells, spell)
      end
    end
  end
  return spells
end

function Spells.filterSpellsByGroups(spells, groups)
  local filtered = {}
  for v,spell in pairs(spells) do
    local spellGroups = Spells.getGroupIds(spell)
    if table.equals(spellGroups, groups) then
      table.insert(filtered, spell)
    end
  end
  return filtered
end

function Spells.getGroupIds(spell)
  local groups = {}
  for k,_ in pairs(spell.group) do
    table.insert(groups, k)
  end
  return groups
end

function Spells.getImageClip(id, profile)
  return (((id-1)%12)*SpelllistSettings[profile].iconSize.width) .. ' ' 
    .. ((math.ceil(id/12)-1)*SpelllistSettings[profile].iconSize.height) .. ' ' 
    .. SpelllistSettings[profile].iconSize.width .. ' ' 
    .. SpelllistSettings[profile].iconSize.height
end

-- ============================================================================
-- Super Promotions Client Sync (ExtendedOpcode 54)
-- ============================================================================
local OPCODE_SUPER_PROMO = 54
local superPromoState = {
  vocationId = 0,
  superId = 0,
  name = ''
}
local superPromoListeners = {}

local LINEAGE_VOC_SETS = {
  [1] = {1, 5, 11, 12}, -- Sorcerer
  [2] = {2, 6, 13, 14}, -- Druid
  [3] = {3, 7, 15, 16}, -- Paladin
  [4] = {4, 8, 17, 18}, -- Knight
}

local SUPER_ALLOWED_VOCS = {
  [11] = {1, 5, 11},
  [12] = {1, 5, 12},
  [13] = {2, 6, 13},
  [14] = {2, 6, 14},
  [15] = {3, 7, 15},
  [16] = {3, 7, 16},
  [17] = {4, 8, 17},
  [18] = {4, 8, 18},
}

local CLIENT_VOC_ALLOWED = {
  [1] = {4, 8},  [11] = {4, 8},
  [2] = {3, 7},  [12] = {3, 7},
  [3] = {1, 5},  [13] = {1, 5},
  [4] = {2, 6},  [14] = {2, 6},
}

function Spells.getSuperPromotionState()
  return superPromoState
end

function Spells.getEffectivePrimaryVocationId(player)
  local sid = tonumber(superPromoState.superId) or 0
  if sid >= 11 and sid <= 18 then
    return sid
  end
  local sv = tonumber(superPromoState.vocationId) or 0
  if sv >= 1 and sv <= 18 then
    return sv
  end
  local p = player or (g_game and g_game.getLocalPlayer and g_game.getLocalPlayer())
  local raw = p and p:getVocation() or 0
  if raw == 1 or raw == 11 then return 8
  elseif raw == 2 or raw == 12 then return 7
  elseif raw == 3 or raw == 13 then return 5
  elseif raw == 4 or raw == 14 then return 6
  end
  return 0
end

function Spells.getPlayerAllowedVocations(player)
  local sid = tonumber(superPromoState.superId) or 0
  if sid >= 11 and sid <= 18 and SUPER_ALLOWED_VOCS[sid] then
    return SUPER_ALLOWED_VOCS[sid]
  end
  local sv = tonumber(superPromoState.vocationId) or 0
  if sv == 1 or sv == 5 then return {1, 5}
  elseif sv == 2 or sv == 6 then return {2, 6}
  elseif sv == 3 or sv == 7 then return {3, 7}
  elseif sv == 4 or sv == 8 then return {4, 8}
  end
  local p = player or (g_game and g_game.getLocalPlayer and g_game.getLocalPlayer())
  local raw = p and p:getVocation() or 0
  return CLIENT_VOC_ALLOWED[raw] or {}
end

function Spells.isSpellAllowedForPlayer(spellVocs, player)
  if type(spellVocs) ~= 'table' then
    return false
  end
  local allowed = Spells.getPlayerAllowedVocations(player)
  for _, v in ipairs(allowed) do
    if table.find(spellVocs, v) then
      return true
    end
  end
  return false
end

function Spells.matchesVocationFilter(spellVocs, filterVocId)
  local set = LINEAGE_VOC_SETS[filterVocId]
  if not set or type(spellVocs) ~= 'table' then
    return false
  end
  for _, v in ipairs(set) do
    if table.find(spellVocs, v) then
      return true
    end
  end
  return false
end

function Spells.registerSuperPromoListener(id, cb)
  if type(id) == 'function' then
    cb = id
    id = #superPromoListeners + 1
  end
  if type(cb) == 'function' then
    superPromoListeners[id] = cb
  end
end

local function notifySuperPromoListeners(rawData)
  local notifiedSp = false
  for id, cb in pairs(superPromoListeners) do
    if id == 'game_superpromotion' then
      notifiedSp = true
    end
    local ok, err = pcall(cb, superPromoState, rawData)
    if not ok and g_logger and g_logger.error then
      g_logger.error('[SuperPromo] Listener error: ' .. tostring(err))
    end
  end
  if not notifiedSp and modules and modules.game_superpromotion and modules.game_superpromotion.onSuperPromoEvent then
    local ok, err = pcall(modules.game_superpromotion.onSuperPromoEvent, superPromoState, rawData)
    if not ok and g_logger and g_logger.error then
      g_logger.error('[SuperPromo] Direct dispatch error: ' .. tostring(err))
    end
  end
end

function Spells.requestSuperPromoSync()
  if not g_game or not g_game.isOnline() then
    return
  end
  local protocolGame = g_game.getProtocolGame()
  if protocolGame and protocolGame.sendExtendedOpcode then
    local mod = modules and modules.game_superpromotion
    if mod and mod.ensureWindowCreated then
      pcall(mod.ensureWindowCreated)
    end
    local hasUi = (mod and (not mod.isUiReady or mod.isUiReady())) and 'true' or 'false'
    protocolGame:sendExtendedOpcode(OPCODE_SUPER_PROMO, '{"action":"sync","hasUi":' .. hasUi .. '}')
  end
end

if Player then
  function Player:getSuperVocationId()
    if self == g_game.getLocalPlayer() then
      return tonumber(superPromoState.superId) or 0
    end
    return 0
  end

  function Player:getSuperVocationName()
    if self == g_game.getLocalPlayer() and superPromoState.name and #superPromoState.name > 0 then
      return superPromoState.name
    end
    return nil
  end
end

if ProtocolGame and ProtocolGame.registerExtendedOpcode then
  pcall(ProtocolGame.unregisterExtendedOpcode, OPCODE_SUPER_PROMO)
  ProtocolGame.registerExtendedOpcode(OPCODE_SUPER_PROMO, function(protocol, opcode, buffer)
    if type(buffer) ~= 'string' or #buffer == 0 then
      return
    end
    local ok, data = pcall(function() return json.decode(buffer) end)
    if ok and type(data) == 'table' then
      if data.action == 'sync' or data.vocationId ~= nil then
        superPromoState.vocationId = tonumber(data.vocationId) or 0
        superPromoState.superId = tonumber(data.superId) or 0
        superPromoState.name = tostring(data.name or '')
      end
      notifySuperPromoListeners(data)
    end
  end)
end

if g_game then
  connect(g_game, {
    onGameStart = function()
      superPromoState = { vocationId = 0, superId = 0, name = '' }
      scheduleEvent(function()
        Spells.requestSuperPromoSync()
      end, 250)
      scheduleEvent(function()
        Spells.requestSuperPromoSync()
      end, 1200)
    end,
    onGameEnd = function()
      superPromoState = { vocationId = 0, superId = 0, name = '' }
    end
  })
end