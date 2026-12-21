-- Combat settings
-- NOTE: valid values for worldType are: "pvp", "no-pvp" and "pvp-enforced"
worldType = os.getenv("GAME_WORLD_TYPE") or "pvp"
hotkeyAimbotEnabled = (os.getenv("GAME_HOTKEY_AIMBOT_ENABLED") or "true") == "true"
protectionLevel = tonumber(os.getenv("GAME_PROTECTION_LEVEL")) or 100
killsToRedSkull = tonumber(os.getenv("GAME_KILLS_TO_RED_SKULL")) or 5
killsToBlackSkull = tonumber(os.getenv("GAME_KILLS_TO_BLACK_SKULL")) or 10
pzLocked = tonumber(os.getenv("GAME_PZ_LOCKED")) or 60000
removeChargesFromRunes = (os.getenv("GAME_REMOVE_CHARGES_FROM_RUNES") or "false") == "true"
timeToDecreaseFrags = tonumber(os.getenv("GAME_TIME_TO_DECREASE_FRAGS")) or 4 * 60 * 60 * 1000
whiteSkullTime = tonumber(os.getenv("GAME_WHITE_SKULL_TIME")) or 7 * 60 * 1000
stairJumpExhaustion = tonumber(os.getenv("GAME_STAIR_JUMP_EXHAUSTION")) or 500
experienceByKillingPlayers = (os.getenv("GAME_EXPERIENCE_BY_KILLING_PLAYERS") or "false") == "true"
expFromPlayersLevelRange = tonumber(os.getenv("GAME_EXP_FROM_PLAYERS_LEVEL_RANGE")) or 75

freeDepotLimit = tonumber(os.getenv("GAME_FREE_DEPOT_LIMIT")) or 2000
premiumDepotLimit = tonumber(os.getenv("GAME_PREMIUM_DEPOT_LIMIT")) or 10000
depotBoxes = tonumber(os.getenv("GAME_DEPOT_BOXES")) or 17

storeImagesUrl = os.getenv("GAME_STORE_IMAGES_URL") or "http://127.0.0.1"
storeCoinsPacketSize = tonumber(os.getenv("GAME_STORE_COINS_PACKET_SIZE")) or 5200

-- Connection Config
-- NOTE: maxPlayers set to 0 means no limit
ip = os.getenv("GAME_IP") or "0.0.0.0"
publicHost = os.getenv("GAME_PUBLIC_HOST") or "127.0.0.1"
bindOnlyGlobalAddress = (os.getenv("GAME_BIND_ONLY_GLOBAL_ADDRESS") or "false") == "true"
loginProtocolPort = tonumber(os.getenv("GAME_LOGIN_PORT")) or 7171
gameProtocolPort = tonumber(os.getenv("GAME_PROTOCOL_PORT")) or 7172
statusProtocolPort = tonumber(os.getenv("GAME_STATUS_PORT")) or 7171
maxPlayers = tonumber(os.getenv("GAME_MAX_PLAYERS")) or 2100
clientVersionMin = tonumber(os.getenv("GAME_CLIENT_VERSION_MIN")) or 1100
clientVersionMax = tonumber(os.getenv("GAME_CLIENT_VERSION_MAX")) or 1171
clientVersionStr = os.getenv("GAME_CLIENT_VERSION_STR") or "14.12"
clientAppVersion = os.getenv("GAME_CLIENT_APP_VERSION") or "1.0.0"
clientAppVersionMin = os.getenv("GAME_CLIENT_APP_VERSION_MIN") or ""
motd = os.getenv("GAME_MOTD") or "Bem vindo ao OTServer!"
onePlayerOnlinePerAccount = (os.getenv("GAME_ONE_PLAYER_ONLINE_PER_ACCOUNT") or "true") == "true"
allowClones = (os.getenv("GAME_ALLOW_CLONES") or "false") == "true"
serverName = os.getenv("GAME_SERVER_NAME") or "OTServer"
statusTimeout = tonumber(os.getenv("GAME_STATUS_TIMEOUT")) or 5000
replaceKickOnLogin = (os.getenv("GAME_REPLACE_KICK_ON_LOGIN") or "true") == "true"
maxPacketsPerSecond = tonumber(os.getenv("GAME_MAX_PACKETS_PER_SECOND")) or 1000

enableLiveCasting = (os.getenv("GAME_ENABLE_LIVE_CASTING") or "true") == "true"
liveCastPort = tonumber(os.getenv("GAME_CAST_PORT")) or 7173
-- Deaths
-- NOTE: Leave deathLosePercent as -1 if you want to use the default
-- death penalty formula. For the old formula, set it to 10. For
-- no skill/experience loss, set it to 0.
deathLosePercent = tonumber(os.getenv("GAME_DEATH_LOSE_PERCENT")) or -1

-- Houses
-- NOTE: set housePriceEachSQM to -1 to disable the ingame buy house functionality
housePriceEachSQM = tonumber(os.getenv("GAME_HOUSE_PRICE_EACH_SQM")) or 1000
houseRentPeriod = os.getenv("GAME_HOUSE_RENT_PERIOD") or "never"

-- Item Usage
timeBetweenActions = tonumber(os.getenv("GAME_TIME_BETWEEN_ACTIONS")) or 200
timeBetweenExActions = tonumber(os.getenv("GAME_TIME_BETWEEN_EX_ACTIONS")) or 1000

-- Map
-- NOTE: set mapName WITHOUT .otbm at the end
mapName = os.getenv("GAME_MAP_NAME") or "map1"
mapAuthor = os.getenv("GAME_MAP_AUTHOR") or "Elera"

-- Market
marketOfferDuration = tonumber(os.getenv("GAME_MARKET_OFFER_DURATION")) or 30 * 24 * 60 * 60
premiumToCreateMarketOffer = (os.getenv("GAME_PREMIUM_TO_CREATE_MARKET_OFFER") or "true") == "true"
checkExpiredMarketOffersEachMinutes = tonumber(os.getenv("GAME_CHECK_EXPIRED_MARKET_OFFERS_EACH_MINUTES")) or 60
maxMarketOffersAtATimePerPlayer = tonumber(os.getenv("GAME_MAX_MARKET_OFFERS_AT_A_TIME_PER_PLAYER")) or 100

-- MySQL
mysqlHost = os.getenv("MYSQL_HOST") or "otserver-db"
mysqlUser = os.getenv("MYSQL_USER") or "otserver"
mysqlPass = os.getenv("MYSQL_PASSWORD") or ""
mysqlDatabase = os.getenv("MYSQL_DATABASE") or "otserv"
mysqlPort = os.getenv("MYSQL_PORT") or "3306"
passwordType = os.getenv("GAME_PASSWORD_TYPE") or "sha1"
mysqlSock = os.getenv("GAME_MYSQL_SOCKET") or ""

-- Misc.
allowChangeOutfit = (os.getenv("GAME_ALLOW_CHANGE_OUTFIT") or "true") == "true"
freePremium = (os.getenv("GAME_FREE_PREMIUM") or "true") == "true"
kickIdlePlayerAfterMinutes = tonumber(os.getenv("GAME_KICK_IDLE_PLAYER_AFTER_MINUTES")) or 15
maxMessageBuffer = tonumber(os.getenv("GAME_MAX_MESSAGE_BUFFER")) or 4
emoteSpells = (os.getenv("GAME_EMOTE_SPELLS") or "true") == "true"
classicEquipmentSlots = (os.getenv("GAME_CLASSIC_EQUIPMENT_SLOTS") or "false") == "true"
freeBlessMaxLevel = tonumber(os.getenv("GAME_FREE_BLESS_LEVEL")) or 150
buyHouseLevel = tonumber(os.getenv("GAME_LEVEL_TO_BUY_HOUSE")) or 150

-- Rates
-- NOTE: rateExp is not used if you have enabled stages in data/XML/stages.xml
rateExp = tonumber(os.getenv("GAME_RATE_EXP")) or 100
rateRookExp = tonumber(os.getenv("GAME_RATE_ROOK_EXP")) or 50
rateSkill = tonumber(os.getenv("GAME_RATE_SKILL")) or 5
rateLoot = tonumber(os.getenv("GAME_RATE_LOOT")) or 2
rateMagic = tonumber(os.getenv("GAME_RATE_MAGIC")) or 4
rateSpawn = tonumber(os.getenv("GAME_RATE_SPAWN")) or 1

-- Monsters
deSpawnRange = tonumber(os.getenv("GAME_DE_SPAWN_RANGE")) or 2
deSpawnRadius = tonumber(os.getenv("GAME_DE_SPAWN_RADIUS")) or 50

-- Stamina
staminaSystem = (os.getenv("GAME_STAMINA_SYSTEM") or "true") == "true"

-- Scripts
warnUnsafeScripts = (os.getenv("GAME_WARN_UNSAFE_SCRIPTS") or "true") == "true"
convertUnsafeScripts = (os.getenv("GAME_CONVERT_UNSAFE_SCRIPTS") or "true") == "true"

-- Startup
-- NOTE: defaultPriority only works on Windows and sets process
-- priority, valid values are: "normal", "above-normal", "high"
defaultPriority = os.getenv("GAME_DEFAULT_PRIORITY") or "high"
startupDatabaseOptimization = (os.getenv("GAME_STARTUP_DATABASE_OPTIMIZATION") or "false") == "true"

-- Status server information
ownerName = os.getenv("GAME_OWNER_NAME") or "OTServer"
ownerEmail = os.getenv("GAME_OWNER_EMAIL") or ""
url = os.getenv("GAME_URL") or "http://www.example.com"
location = os.getenv("GAME_LOCATION") or "Your Location"