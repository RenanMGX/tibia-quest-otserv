SpelllistSettings = {
  ['Default'] = {
    iconFile = '/images/game/spells/defaultspells',
    iconSize = {width = 32, height = 32},
    spellListWidth = 210,
    spellWindowWidth = 550,
    spellOrder = {'Absolute Borealis', 'Abyssal Singularity', 'Aegis Bash', 'Aegis Benediction', 'Aegis of the Void', 'Animate Dead', 'Annihilation', 'Avalanche', 'Barkskin Aegis', 'Berserk', 'Blood Rage', 'Bloodlust Ascendant', 'Bramble Wave', 'Brutal Strike', 'Bulwark Cannon', 'Cancel Invisibility', 'Carnage Apocalypse', 'Cataclysmic Cleave', 'Challenge', 'Chameleon', 'Charge', 'Cinder Meteor', 'Colossus Judgement', 'Conjure Arrow', 'Conjure Bolt', 'Conjure Explosive Arrow', 'Conjure Piercing Bolt', 'Conjure Poisoned Arrow', 'Conjure Power Bolt', 'Conjure Sniper Arrow', 'Consecrated Recovery', 'Convince Creature', 'Cosmic Eclipse', 'Creature Illusion', 'Cryo Lance', 'Cure Bleeding', 'Cure Burning', 'Cure Curse', 'Cure Electrification', 'Cure Poison', 'Cure Poison Rune', 'Curse', 'Death Strike', 'Desintegrate', 'Destroy Field', 'Divine Caldera', 'Divine Healing', 'Divine Lance', 'Divine Missile', 'Electrify', 'Enchant Party', 'Enchant Spear', 'Enchant Staff', 'Energy Beam', 'Energy Field', 'Energy Strike', 'Energy Wall', 'Energy Wave', 'Energybomb', 'Entropic Collapse', 'Envenom', 'Eternal Winter', 'Ethereal Spear', 'Explosion', 'Fierce Berserk', 'Find Person', 'Fire Field', 'Fire Wall', 'Fire Wave', 'Fireball', 'Firebomb', 'Flame Strike', 'Food', 'Front Sweep', 'Gaia Wrath', 'Glacial Cone', 'Glacial Shatter', 'Great Energy Beam', 'Great Fireball', 'Great Light', 'Groundshaker', 'Grove Totem', 'Haste', 'Heal Friend', 'Heal Party', 'Heaven Decree', 'Heavy Magic Missile', 'Hells Core', 'Hemorrhage Strike', 'Holy Flash', 'Holy Missile', 'Ice Strike', 'Ice Wave', 'Icicle', 'Ignis Lance', 'Ignite', 'Infernal Cataclysm', 'Inflict Wound', 'Intense Healing', 'Intense Healing Rune', 'Intense Recovery', 'Intense Wound Cleansing', 'Invisibility', 'Ironwarden Stance', 'Judgement Volley', 'Justiciar Hammer', 'Levitate', 'Light', 'Light Healing', 'Light Magic Missile', 'Lightning', 'Luminous Cascade', 'Magic Rope', 'Magic Shield', 'Magic Wall', 'Mass Healing', 'Paralyze', 'Permafrost Surge', 'Physical Strike', 'Poison Bomb', 'Poison Field', 'Poison Wall', 'Protect Party', 'Protector', 'Radiant Citadel', 'Radiant Focus', 'Rage of the Skies', 'Recovery', 'Rift Bolt', 'Rime Cascade', 'Salvation', 'Sanctified Guard', 'Sanctified Spearstorm', 'Sanctuary Bloom', 'Savage Leap', 'Seraphic Arrow', 'Sharpshooter', 'Solar Overdrive', 'Soul Devourer', 'Soulfire', 'Sovereign Crusade', 'Stalagmite', 'Stone Shower', 'Strong Energy Strike', 'Strong Ethereal Spear', 'Strong Flame Strike', 'Strong Haste', 'Strong Ice Strike', 'Strong Ice Wave', 'Strong Terra Strike', 'Sudden Death', 'Summon Creature', 'Supernova Apocalypse', 'Swift Foot', 'Templar Decree', 'Terra Strike', 'Terra Wave', 'Thermal Rupture', 'Thorn Pierce', 'Thunderstorm', 'Train Party', 'Ultimate Energy Strike', 'Ultimate Flame Strike', 'Ultimate Healing', 'Ultimate Healing Rune', 'Ultimate Ice Strike', 'Ultimate Light', 'Ultimate Terra Strike', 'Whirlwind Throw', 'Wild Growth', 'Worldtree Cataclysm', 'Wound Cleansing', 'Wrath of Nature'}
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
    -- Super Promotions (Level 400+ - 48 Reformulated Spells)
    ['Ignis Lance'] = {id = 198, words = 'exevo ignis', exhaustion = 5000, premium = true, type = 'Instant', icon = 'ignislance', mana = 220, level = 400, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {11}, description = 'Super Promotion (Inferno Sorcerer): 3-tile fire lance applying Burn and +1 Arcane Heat.'},
    ['Infernal Cataclysm'] = {id = 199, words = 'exevo max flam', exhaustion = 14000, premium = true, type = 'Instant', icon = 'infernalcataclysm', mana = 780, level = 430, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {11}, description = 'Super Promotion (Inferno Sorcerer): 3x3 fire burst (+4% per Heat stack) with Burn.'},
    ['Solar Overdrive'] = {id = 200, words = 'utamo gran flam', exhaustion = 40000, premium = true, type = 'Instant', icon = 'solaroverdrive', mana = 420, level = 470, soul = 0, group = {[3] = 2000}, parameter = false, vocations = {11}, description = 'Super Promotion (Inferno Sorcerer): Stance (+9 ML, +7% Crit, +12% Crit Dmg, 2x Heat, -8% phys def).'},
    ['Cinder Meteor'] = {id = 201, words = 'exevo meteor flam', exhaustion = 16000, premium = true, type = 'Instant', icon = 'cindermeteor', mana = 720, level = 515, soul = 4, group = {[1] = 2000}, parameter = false, vocations = {11}, description = 'Super Promotion (Inferno Sorcerer): 2x2 meteor leaving a pulsing 3s Ember Field.'},
    ['Thermal Rupture'] = {id = 202, words = 'exori detonate flam', exhaustion = 12000, premium = true, type = 'Instant', icon = 'thermalrupture', mana = 540, level = 560, soul = 4, group = {[1] = 2000}, parameter = false, vocations = {11}, description = 'Super Promotion (Inferno Sorcerer): Consumes all Arcane Heat to detonate active burns in 3x3.'},
    ['Supernova Apocalypse'] = {id = 203, words = 'exevo ultimas flam', exhaustion = 34000, premium = true, type = 'Instant', icon = 'supernovaapocalypse', mana = 1350, level = 610, soul = 10, group = {[1] = 2000}, parameter = false, vocations = {11}, description = 'Super Promotion (Inferno Sorcerer): Ultimate 5x5 twin-ring solar cataclysm.'},
    ['Rift Bolt'] = {id = 204, words = 'exori umbra', exhaustion = 5000, premium = true, type = 'Instant', icon = 'riftbolt', mana = 210, level = 400, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {12}, description = 'Super Promotion (Void Sorcerer): Death+Energy bolt applying Entropic Seal and restoring mana.'},
    ['Abyssal Singularity'] = {id = 205, words = 'exevo max mort', exhaustion = 14000, premium = true, type = 'Instant', icon = 'abyssalsingularity', mana = 760, level = 430, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {12}, description = 'Super Promotion (Void Sorcerer): 3x3 vortex pulling nearby monsters inward and applying Entropy.'},
    ['Aegis of the Void'] = {id = 206, words = 'utamo gran vita', exhaustion = 40000, premium = true, type = 'Instant', icon = 'aegisofthevoid', mana = 450, level = 470, soul = 0, group = {[3] = 2000}, parameter = false, vocations = {12}, description = 'Super Promotion (Void Sorcerer): Stance (-15% damage taken, +7% Mana Leech, haste, Mana Barrier).'},
    ['Entropic Collapse'] = {id = 207, words = 'exevo umbra lux', exhaustion = 10000, premium = true, type = 'Instant', icon = 'entropiccollapse', mana = 460, level = 515, soul = 3, group = {[1] = 2000}, parameter = false, vocations = {12}, description = 'Super Promotion (Void Sorcerer): 7-tile beam detonating Entropic Seals and restoring mana.'},
    ['Soul Devourer'] = {id = 208, words = 'exevo drain mort', exhaustion = 18000, premium = true, type = 'Instant', icon = 'souldevourer', mana = 780, level = 560, soul = 5, group = {[1] = 2000}, parameter = false, vocations = {12}, description = 'Super Promotion (Void Sorcerer): 2x2 void implosion draining up to 5 targets for Mana and HP.'},
    ['Cosmic Eclipse'] = {id = 209, words = 'exevo ultimas mort', exhaustion = 36000, premium = true, type = 'Instant', icon = 'cosmiceclipse', mana = 1320, level = 610, soul = 10, group = {[1] = 2000}, parameter = false, vocations = {12}, description = 'Super Promotion (Void Sorcerer): Ultimate 5x5 Death implosion (-35% slow) + Energy shockwave.'},
    ['Thorn Pierce'] = {id = 210, words = 'exori silva', exhaustion = 5000, premium = true, type = 'Instant', icon = 'thornpierce', mana = 200, level = 400, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {13}, description = 'Super Promotion (Terra Druid): Earth thorns with ML-scaling poison and self-heal.'},
    ['Sanctuary Bloom'] = {id = 211, words = 'exura max sio', exhaustion = 12000, premium = true, type = 'Instant', icon = 'sanctuarybloom', mana = 600, level = 425, soul = 0, group = {[2] = 1000}, parameter = false, vocations = {13}, description = 'Super Promotion (Terra Druid): 3x3 mass heal purging debuffs and granting regeneration.'},
    ['Bramble Wave'] = {id = 212, words = 'exevo silva hur', exhaustion = 10000, premium = true, type = 'Instant', icon = 'bramblewave', mana = 390, level = 460, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {13}, description = 'Super Promotion (Terra Druid): Thorny earth wave applying -45% monster slow.'},
    ['Grove Totem'] = {id = 213, words = 'utevo silva', exhaustion = 22000, premium = true, type = 'Instant', icon = 'grovetotem', mana = 540, level = 495, soul = 4, group = {[3] = 2000}, parameter = false, vocations = {13}, description = 'Super Promotion (Terra Druid): Plants a 6s Grove Totem pulsing 3x3 ally healing and Earth damage.'},
    ['Barkskin Aegis'] = {id = 214, words = 'utamo silva', exhaustion = 42000, premium = true, type = 'Instant', icon = 'barkskinaegis', mana = 480, level = 530, soul = 4, group = {[3] = 2000}, parameter = false, vocations = {13}, description = 'Super Promotion (Terra Druid): Stance (+7 ML, +450 Max HP, +12% Heal, +10% Earth, Barrier).'},
    ['Gaia Wrath'] = {id = 215, words = 'exevo gran silva', exhaustion = 18000, premium = true, type = 'Instant', icon = 'gaiawrath', mana = 820, level = 570, soul = 6, group = {[1] = 2000}, parameter = false, vocations = {13}, description = 'Super Promotion (Terra Druid): 3x3 Earth eruption bursting active poisons and healing 8% Max HP.'},
    ['Worldtree Cataclysm'] = {id = 216, words = 'exevo ultimas tera', exhaustion = 36000, premium = true, type = 'Instant', icon = 'worldtreecataclysm', mana = 1300, level = 610, soul = 10, group = {[1] = 2000}, parameter = false, vocations = {13}, description = 'Super Promotion (Terra Druid): Ultimate 5x5 Earth upheaval damaging foes and healing allies.'},
    ['Cryo Lance'] = {id = 217, words = 'exori glacies', exhaustion = 4500, premium = true, type = 'Instant', icon = 'cryolance', mana = 195, level = 400, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {14}, description = 'Super Promotion (Frost Druid): Fast Ice lance applying Crystallization and -30% slow.'},
    ['Glacial Cone'] = {id = 218, words = 'exevo glacies hur', exhaustion = 10000, premium = true, type = 'Instant', icon = 'glacialcone', mana = 400, level = 440, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {14}, description = 'Super Promotion (Frost Druid): Sweeping ice cone crystallizing targets (-45% slow).'},
    ['Permafrost Surge'] = {id = 219, words = 'utani gran frigo', exhaustion = 38000, premium = true, type = 'Instant', icon = 'permafrostsurge', mana = 400, level = 475, soul = 0, group = {[3] = 2000}, parameter = false, vocations = {14}, description = 'Super Promotion (Frost Druid): Stance (+8 ML, +6% Crit, +10% Crit Dmg, +85 Speed, dispel).'},
    ['Glacial Shatter'] = {id = 220, words = 'exevo max frigo', exhaustion = 14000, premium = true, type = 'Instant', icon = 'glacialshatter', mana = 820, level = 515, soul = 4, group = {[1] = 2000}, parameter = false, vocations = {14}, description = 'Super Promotion (Frost Druid): 3x3 blast shattering Crystallized foes into 2x2 ice bursts.'},
    ['Rime Cascade'] = {id = 221, words = 'exevo gran glacies', exhaustion = 16000, premium = true, type = 'Instant', icon = 'rimecascade', mana = 840, level = 560, soul = 6, group = {[1] = 2000}, parameter = false, vocations = {14}, description = 'Super Promotion (Frost Druid): 7-tile glacial beam applying Crystallization and -35% slow.'},
    ['Absolute Borealis'] = {id = 222, words = 'exevo ultimas frigo', exhaustion = 34000, premium = true, type = 'Instant', icon = 'absoluteborealis', mana = 1340, level = 610, soul = 10, group = {[1] = 2000}, parameter = false, vocations = {14}, description = 'Super Promotion (Frost Druid): Ultimate 5x5 twin blizzard freezing (-50%) and shattering.'},
    ['Seraphic Arrow'] = {id = 223, words = 'exori seraph con', exhaustion = 5000, premium = true, type = 'Instant', icon = 'seraphicarrow', mana = 155, level = 400, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {15}, description = 'Super Promotion (Holy Paladin): Physical+Holy shot applying +1 Seraphic Seal (max 3).'},
    ['Judgement Volley'] = {id = 224, words = 'exevo max san', exhaustion = 10000, premium = true, type = 'Instant', icon = 'judgementvolley', mana = 390, level = 435, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {15}, description = 'Super Promotion (Holy Paladin): 3x3 holy volley detonating Seraphic Seals with light heal.'},
    ['Radiant Focus'] = {id = 225, words = 'utito gran san', exhaustion = 42000, premium = true, type = 'Instant', icon = 'radiantfocus', mana = 360, level = 475, soul = 0, group = {[3] = 2000}, parameter = false, vocations = {15}, description = 'Super Promotion (Holy Paladin): Stance (+16% Dist, +8% Crit, +12% Crit Dmg, -15% Shield).'},
    ['Luminous Cascade'] = {id = 226, words = 'exevo lux san', exhaustion = 10000, premium = true, type = 'Instant', icon = 'luminouscascade', mana = 310, level = 515, soul = 3, group = {[1] = 2000}, parameter = false, vocations = {15}, description = 'Super Promotion (Holy Paladin): Directional holy wave blasting foes and healing caster.'},
    ['Divine Lance'] = {id = 227, words = 'exori gran san', exhaustion = 12000, premium = true, type = 'Instant', icon = 'divinelance', mana = 350, level = 560, soul = 4, group = {[1] = 2000}, parameter = false, vocations = {15}, description = 'Super Promotion (Holy Paladin): Long-range lance piercing armor and detonating Seraphic Seals.'},
    ['Heaven Decree'] = {id = 228, words = 'exevo ultimas san', exhaustion = 34000, premium = true, type = 'Instant', icon = 'heavendecree', mana = 840, level = 610, soul = 8, group = {[1] = 2000}, parameter = false, vocations = {15}, description = 'Super Promotion (Holy Paladin): Ultimate 5x5 decree consuming Seals and healing allies.'},
    ['Aegis Benediction'] = {id = 229, words = 'exura max san', exhaustion = 8000, premium = true, type = 'Instant', icon = 'aegisbenediction', mana = 310, level = 400, soul = 0, group = {[2] = 1000}, parameter = false, vocations = {16}, description = 'Super Promotion (Iron Paladin): Strong heal, +100 mana, cleanse, Barrier and +1 Bastion.'},
    ['Sanctified Spearstorm'] = {id = 230, words = 'exori max con', exhaustion = 7000, premium = true, type = 'Instant', icon = 'sanctifiedspearstorm', mana = 210, level = 435, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {16}, description = 'Super Promotion (Iron Paladin): Physical+Holy strike healing caster and granting +1 Bastion.'},
    ['Sanctified Guard'] = {id = 231, words = 'exeta sentinel res', exhaustion = 12000, premium = true, type = 'Instant', icon = 'sanctifiedguard', mana = 240, level = 475, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {16}, description = 'Super Promotion (Iron Paladin): 2x2 rescue shockwave challenging monsters and +150 mana.'},
    ['Ironwarden Stance'] = {id = 232, words = 'utamo sentinel', exhaustion = 40000, premium = true, type = 'Instant', icon = 'ironwardenstance', mana = 370, level = 510, soul = 4, group = {[3] = 2000}, parameter = false, vocations = {16}, description = 'Super Promotion (Iron Paladin): Stance (+12% Dist, +25% Shield, +500 HP, -16% dmg, +6% Reflect).'},
    ['Bulwark Cannon'] = {id = 233, words = 'exori bastion con', exhaustion = 16000, premium = true, type = 'Instant', icon = 'bulwarkcannon', mana = 430, level = 555, soul = 5, group = {[1] = 2000}, parameter = false, vocations = {16}, description = 'Super Promotion (Iron Paladin): 5-tile beam (Dist+Shield) consuming Bastion (+10%/stack).'},
    ['Colossus Judgement'] = {id = 234, words = 'exevo ultimas warden', exhaustion = 32000, premium = true, type = 'Instant', icon = 'colossusjudgement', mana = 680, level = 605, soul = 8, group = {[1] = 2000}, parameter = false, vocations = {16}, description = 'Super Promotion (Iron Paladin): 3x3 seismic slam with -35% slow, Warden Ward and Barrier.'},
    ['Hemorrhage Strike'] = {id = 235, words = 'exori sanguis', exhaustion = 5000, premium = true, type = 'Instant', icon = 'hemorrhagestrike', mana = 160, level = 400, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {17}, description = 'Super Promotion (Blood Knight): Weapon strike inflicting heavy level-scaled bleeding.'},
    ['Cataclysmic Cleave'] = {id = 236, words = 'exori max', exhaustion = 9000, premium = true, type = 'Instant', icon = 'cataclysmiccleave', mana = 320, level = 445, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {17}, description = 'Super Promotion (Blood Knight): 2x2 cleave sacrificing 5% HP to rupture bleeding/low-HP foes.'},
    ['Bloodlust Ascendant'] = {id = 237, words = 'utito sanguis', exhaustion = 40000, premium = true, type = 'Instant', icon = 'bloodlustascendant', mana = 340, level = 490, soul = 5, group = {[3] = 2000}, parameter = false, vocations = {17}, description = 'Super Promotion (Blood Knight): Stance (+28% Melee, +8% Crit, +6% Leech, risk: +12% dmg taken).'},
    ['Savage Leap'] = {id = 238, words = 'exori rush', exhaustion = 12000, premium = true, type = 'Instant', icon = 'savageleap', mana = 250, level = 540, soul = 3, group = {[1] = 2000}, parameter = false, vocations = {17}, description = 'Super Promotion (Blood Knight): Forward sweep crushing enemies and granting +45 Speed for 3s.'},
    ['Carnage Apocalypse'] = {id = 239, words = 'exori ultimas gore', exhaustion = 32000, premium = true, type = 'Instant', icon = 'carnageapocalypse', mana = 620, level = 600, soul = 8, group = {[1] = 2000}, parameter = false, vocations = {17}, description = 'Super Promotion (Blood Knight): Twin 3x3 crimson devastation sacrificing 8% HP and draining life.'},
    ['Aegis Bash'] = {id = 240, words = 'exori aegis', exhaustion = 5000, premium = true, type = 'Instant', icon = 'aegisbash', mana = 140, level = 400, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {18}, description = 'Super Promotion (Templar Knight): Shield+weapon strike scaling with Shielding and taunting.'},
    ['Templar Decree'] = {id = 241, words = 'exeta max res', exhaustion = 10000, premium = true, type = 'Instant', icon = 'templardecree', mana = 230, level = 435, soul = 0, group = {[1] = 2000}, parameter = false, vocations = {18}, description = 'Super Promotion (Templar Knight): 3x3 holy shockwave taunting monsters and applying -30% slow.'},
    ['Radiant Citadel'] = {id = 242, words = 'utamo citadel', exhaustion = 40000, premium = true, type = 'Instant', icon = 'radiantcitadel', mana = 330, level = 480, soul = 4, group = {[3] = 2000}, parameter = false, vocations = {18}, description = 'Super Promotion (Templar Knight): Stance (+30% Shield, +650 HP, -16% dmg taken, 3x3 aura, -15% dmg).'},
    ['Consecrated Recovery'] = {id = 243, words = 'exura citadel ico', exhaustion = 14000, premium = true, type = 'Instant', icon = 'consecratedrecovery', mana = 290, level = 525, soul = 4, group = {[2] = 1000}, parameter = false, vocations = {18}, description = 'Super Promotion (Templar Knight): Emergency heal scaling with Max HP + debuff cleanse.'},
    ['Justiciar Hammer'] = {id = 244, words = 'exori justiciar', exhaustion = 14000, premium = true, type = 'Instant', icon = 'justiciarhammer', mana = 360, level = 565, soul = 5, group = {[1] = 2000}, parameter = false, vocations = {18}, description = 'Super Promotion (Templar Knight): Directional crusade strike healing nearby party allies.'},
    ['Sovereign Crusade'] = {id = 245, words = 'exori ultimas aegis', exhaustion = 32000, premium = true, type = 'Instant', icon = 'sovereigncrusade', mana = 600, level = 610, soul = 8, group = {[1] = 2000}, parameter = false, vocations = {18}, description = 'Super Promotion (Templar Knight): 3x3 holy dome taunting foes, pulsing ally Barrier and 5s Ward.'},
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
  -- Super Promotion spells (48 reformulated spells, icons 1..160 in defaultspells.png)
  ['ignislance'] = {146, 198},
  ['infernalcataclysm'] = {49, 199},
  ['solaroverdrive'] = {55, 200},
  ['cindermeteor'] = {147, 201},
  ['thermalrupture'] = {145, 202},
  ['supernovaapocalypse'] = {49, 203},
  ['riftbolt'] = {38, 204},
  ['abyssalsingularity'] = {148, 205},
  ['aegisofthevoid'] = {124, 206},
  ['entropiccollapse'] = {149, 207},
  ['souldevourer'] = {54, 208},
  ['cosmiceclipse'] = {52, 209},
  ['thornpierce'] = {37, 210},
  ['sanctuarybloom'] = {9, 211},
  ['bramblewave'] = {47, 212},
  ['grovetotem'] = {150, 213},
  ['barkskinaegis'] = {151, 214},
  ['gaiawrath'] = {61, 215},
  ['worldtreecataclysm'] = {48, 216},
  ['cryolance'] = {153, 217},
  ['glacialcone'] = {46, 218},
  ['permafrostsurge'] = {102, 219},
  ['glacialshatter'] = {152, 220},
  ['rimecascade'] = {45, 221},
  ['absoluteborealis'] = {50, 222},
  ['seraphicarrow'] = {154, 223},
  ['judgementvolley'] = {40, 224},
  ['radiantfocus'] = {121, 225},
  ['luminouscascade'] = {53, 226},
  ['divinelance'] = {39, 227},
  ['heavendecree'] = {155, 228},
  ['aegisbenediction'] = {60, 229},
  ['sanctifiedspearstorm'] = {59, 230},
  ['sanctifiedguard'] = {157, 231},
  ['ironwardenstance'] = {122, 232},
  ['bulwarkcannon'] = {156, 233},
  ['colossusjudgement'] = {59, 234},
  ['hemorrhagestrike'] = {23, 235},
  ['cataclysmiccleave'] = {158, 236},
  ['bloodlustascendant'] = {96, 237},
  ['savageleap'] = {98, 238},
  ['carnageapocalypse'] = {159, 239},
  ['aegisbash'] = {25, 240},
  ['templardecree'] = {97, 241},
  ['radiantcitadel'] = {160, 242},
  ['consecratedrecovery'] = {132, 243},
  ['justiciarhammer'] = {20, 244},
  ['sovereigncrusade'] = {131, 245},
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
  if type(spellName) ~= 'string' then return nil end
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
  if not g_game.getLocalPlayer() then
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
      end, 2500)
    end,
    onGameEnd = function()
      superPromoState = { vocationId = 0, superId = 0, name = '' }
    end
  })
end