-- Combat settings
-- NOTE: valid values for worldType are: "pvp", "no-pvp" and "pvp-enforced"
worldType = "${GAME_WORLD_TYPE}"
hotkeyAimbotEnabled = "${GAME_HOTKEY_AIMBOT_ENABLED}" == "true"
protectionLevel = tonumber("${GAME_PROTECTION_LEVEL}")
killsToRedSkull = tonumber("${GAME_KILLS_TO_RED_SKULL}")
killsToBlackSkull = tonumber("${GAME_KILLS_TO_BLACK_SKULL}")
pzLocked = tonumber("${GAME_PZ_LOCKED}")
removeChargesFromRunes = "${GAME_REMOVE_CHARGES_FROM_RUNES}" == "true"
timeToDecreaseFrags = tonumber("${GAME_TIME_TO_DECREASE_FRAGS}")
whiteSkullTime = tonumber("${GAME_WHITE_SKULL_TIME}")
stairJumpExhaustion = tonumber("${GAME_STAIR_JUMP_EXHAUSTION}")
experienceByKillingPlayers = "${GAME_EXPERIENCE_BY_KILLING_PLAYERS}" == "true"
expFromPlayersLevelRange = tonumber("${GAME_EXP_FROM_PLAYERS_LEVEL_RANGE}")

freeDepotLimit = tonumber("${GAME_FREE_DEPOT_LIMIT}")
premiumDepotLimit = tonumber("${GAME_PREMIUM_DEPOT_LIMIT}")
depotBoxes = tonumber("${GAME_DEPOT_BOXES}")

storeImagesUrl = "${GAME_STORE_IMAGES_URL}"
storeCoinsPacketSize = tonumber("${GAME_STORE_COINS_PACKET_SIZE}")

-- Connection Config
-- NOTE: maxPlayers set to 0 means no limit
ip = "${GAME_IP}"
publicHost = "${GAME_PUBLIC_HOST}"
bindOnlyGlobalAddress = "${GAME_BIND_ONLY_GLOBAL_ADDRESS}" == "true"
loginProtocolPort = tonumber("${GAME_LOGIN_PORT}")
gameProtocolPort = tonumber("${GAME_PROTOCOL_PORT}")
statusProtocolPort = tonumber("${GAME_STATUS_PORT}")
maxPlayers = tonumber("${GAME_MAX_PLAYERS}")
clientVersionMin = tonumber("${GAME_CLIENT_VERSION_MIN}")
clientVersionMax = tonumber("${GAME_CLIENT_VERSION_MAX}")
clientAppVersion = "${GAME_CLIENT_APP_VERSION}"
clientAppVersionMin = "${GAME_CLIENT_APP_VERSION_MIN}"
motd = "${GAME_MOTD}"
onePlayerOnlinePerAccount = "${GAME_ONE_PLAYER_ONLINE_PER_ACCOUNT}" == "true"
allowClones = "${GAME_ALLOW_CLONES}" == "true"
serverName = "${GAME_SERVER_NAME}"
statusTimeout = tonumber("${GAME_STATUS_TIMEOUT}")
replaceKickOnLogin = "${GAME_REPLACE_KICK_ON_LOGIN}" == "true"
maxPacketsPerSecond = tonumber("${GAME_MAX_PACKETS_PER_SECOND}")

enableLiveCasting = "${GAME_ENABLE_LIVE_CASTING}" == "true"
liveCastPort = tonumber("${GAME_CAST_PORT}")

-- Deaths
-- NOTE: Leave deathLosePercent as -1 if you want to use the default
-- death penalty formula. For the old formula, set it to 10. For
-- no skill/experience loss, set it to 0.
deathLosePercent = tonumber("${GAME_DEATH_LOSE_PERCENT}")

-- Houses
-- NOTE: set housePriceEachSQM to -1 to disable the ingame buy house functionality
housePriceEachSQM = tonumber("${GAME_HOUSE_PRICE_EACH_SQM}")
houseRentPeriod = "${GAME_HOUSE_RENT_PERIOD}"

-- Item Usage
timeBetweenActions = tonumber("${GAME_TIME_BETWEEN_ACTIONS}")
timeBetweenExActions = tonumber("${GAME_TIME_BETWEEN_EX_ACTIONS}")

-- Map
-- NOTE: set mapName WITHOUT .otbm at the end
mapName = "${GAME_MAP_NAME}"
mapAuthor = "${GAME_MAP_AUTHOR}"

-- Market
marketOfferDuration = tonumber("${GAME_MARKET_OFFER_DURATION}")
premiumToCreateMarketOffer = "${GAME_PREMIUM_TO_CREATE_MARKET_OFFER}" == "true"
checkExpiredMarketOffersEachMinutes = tonumber("${GAME_CHECK_EXPIRED_MARKET_OFFERS_EACH_MINUTES}")
maxMarketOffersAtATimePerPlayer = tonumber("${GAME_MAX_MARKET_OFFERS_AT_A_TIME_PER_PLAYER}")

-- MySQL
-- Docker uses hostname to connect to services
mysqlHost = "${MYSQL_HOST}"
mysqlUser = "${MYSQL_USER}"
mysqlPass = "${MYSQL_PASSWORD}"
mysqlDatabase = "${MYSQL_DATABASE}"
mysqlPort = "${MYSQL_PORT}"
passwordType = "${GAME_PASSWORD_TYPE}"
mysqlSock = "${GAME_MYSQL_SOCKET}"

-- Misc.
allowChangeOutfit = "${GAME_ALLOW_CHANGE_OUTFIT}" == "true"
freePremium = "${GAME_FREE_PREMIUM}" == "true"
kickIdlePlayerAfterMinutes = tonumber("${GAME_KICK_IDLE_PLAYER_AFTER_MINUTES}")
maxMessageBuffer = tonumber("${GAME_MAX_MESSAGE_BUFFER}")
emoteSpells = "${GAME_EMOTE_SPELLS}" == "true"
classicEquipmentSlots = "${GAME_CLASSIC_EQUIPMENT_SLOTS}" == "true"

-- Rates
-- NOTE: rateExp is not used if you have enabled stages in data/XML/stages.xml
---@diagnostic disable-next-line: lowercase-global
rateExp = tonumber("${GAME_RATE_EXP}")
rateRookExp = tonumber("${GAME_RATE_ROOK_EXP}")
rateSkill = tonumber("${GAME_RATE_SKILL}")
rateLoot = tonumber("${GAME_RATE_LOOT}")
rateMagic = tonumber("${GAME_RATE_MAGIC}")
rateSpawn = tonumber("${GAME_RATE_SPAWN}")

-- Monsters
deSpawnRange = tonumber("${GAME_DE_SPAWN_RANGE}")
---@diagnostic disable-next-line: lowercase-global
deSpawnRadius = tonumber("${GAME_DE_SPAWN_RADIUS}")

-- Stamina
staminaSystem = "${GAME_STAMINA_SYSTEM}" == "true"

-- Scripts
warnUnsafeScripts = "${GAME_WARN_UNSAFE_SCRIPTS}" == "true"
convertUnsafeScripts = "${GAME_CONVERT_UNSAFE_SCRIPTS}" == "true"

-- Startup
-- NOTE: defaultPriority only works on Windows and sets process
-- priority, valid values are: "normal", "above-normal", "high"
defaultPriority = "${GAME_DEFAULT_PRIORITY}"
startupDatabaseOptimization = "${GAME_STARTUP_DATABASE_OPTIMIZATION}" == "true"

-- Status server information
ownerName = "${GAME_OWNER_NAME}"
ownerEmail = "${GAME_OWNER_EMAIL}"
url = "${GAME_URL}"
location = "${GAME_LOCATION}"
